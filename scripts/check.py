"""Small checks, including a separate Python calculation from raw rows."""
import csv
import math
from datetime import datetime
from gradebook import ROOT, connect

con = connect()
cutoff = datetime(2026, 11, 20, 12)


def calculate_from_raw(student):
    # Python independently sums raw scores, applies penalties, drops, then weights.
    items = []
    for aid, category, due, possible in con.execute(
            'SELECT assessment_id, category, due_at, points_possible FROM assessments ORDER BY due_at').fetchall():
        if category == 'assignment':
            rows = con.execute('SELECT submitted_at, score FROM assignment_submissions WHERE student_id=? AND assessment_id=?', [student, aid]).fetchall()
            submitted, score = rows[0] if rows else (None, None)
        else:
            rows = con.execute('''SELECT r.question_id, r.submitted_at, r.score, r.graded_at
                FROM responses r JOIN questions q USING(question_id)
                WHERE student_id=? AND assessment_id=? ORDER BY graded_at NULLS FIRST, response_id''', [student, aid]).fetchall()
            submitted = rows[0][1] if rows else None
            scores = {}
            for question, _, value, _ in rows:
                scores[question] = value  # Later grading replaces the older version.
            for question, value in con.execute('''SELECT g.question_id, new_score FROM regrades g
                JOIN questions q USING(question_id) WHERE student_id=? AND assessment_id=?
                AND regraded_at<=? ORDER BY regraded_at''', [student, aid, cutoff]).fetchall():
                scores[question] = value
            score = sum(scores.values()) if scores and None not in scores.values() else None
        if submitted is None:
            if due >= cutoff:
                continue
            score = 0
        elif score is None:
            continue
        days = max(0, math.ceil((submitted - due).total_seconds() / 86400)) if submitted else 0
        final = max(0, score - min(0.5, days * 0.1) * possible)
        items.append((aid, category, final, possible, due))
    quizzes = [item for item in items if item[1] == 'quiz']
    if len(quizzes) >= 2:
        items.remove(min(quizzes, key=lambda item: (item[2] / item[3], item[4], item[0])))
    weighted = total_weight = 0
    for category, weight in [('quiz', .3), ('assignment', .4), ('midterm', .3)]:
        counted = [item for item in items if item[1] == category]
        if counted:
            earned = sum(item[2] for item in counted)
            possible = sum(item[3] for item in counted)
            weighted += weight * earned / possible
            total_weight += weight
    return round(100 * weighted / total_weight, 2)


# Validate the simplified implementation's assumptions about THIS export.
assert con.execute('''SELECT count(*) FROM (SELECT student_id, q.assessment_id FROM responses
    JOIN questions q USING(question_id) GROUP BY ALL HAVING count(DISTINCT submitted_at)>1)''').fetchone()[0] == 0
assert con.execute('''SELECT count(*) FROM (SELECT student_id,assessment_id FROM assignment_submissions
    GROUP BY ALL HAVING count(*)>1)''').fetchone()[0] == 0
assert con.execute('''SELECT count(*) FROM responses WHERE submitted_at>? OR graded_at>?''', [cutoff, cutoff]).fetchone()[0] == 0
assert con.execute('''SELECT count(*) FROM assignment_submissions WHERE submitted_at>? OR graded_at>?''', [cutoff, cutoff]).fetchone()[0] == 0
assert con.execute('SELECT count(*) FROM grades').fetchone()[0] == 49
assert con.execute('SELECT count(*) FROM assessment_audit').fetchone()[0] == 539
assert con.execute("SELECT count(*) FROM grades WHERE student_id IN ('s1100','s1101','s1102')").fetchone()[0] == 0

with (ROOT / 'submission/grades.csv').open(newline='', encoding='utf-8') as file:
    saved = {r['student_id']: float(r['grade']) for r in csv.DictReader(file)}
for student, sql_grade in con.execute('SELECT student_id, grade FROM grades ORDER BY student_id').fetchall():
    assert calculate_from_raw(student) == sql_grade == saved[student], student
    if student in ('s1004', 's1012', 's1007'):
        print(f'{student}: raw Python = SQL = grades.csv = {sql_grade:.2f}')

assert con.execute("SELECT late_days, final_points FROM assessment_audit WHERE student_id='s1004' AND assessment_id='quiz3'").fetchone() == (4, 6)
assert con.execute("SELECT reason FROM assessment_audit WHERE student_id='s1012' AND assessment_id='midterm'").fetchone()[0] == 'pending'
assert con.execute("SELECT reason FROM assessment_audit WHERE student_id='s1012' AND assessment_id='quiz5'").fetchone()[0] == 'dropped_quiz'
assert math.isclose(float(con.execute("SELECT included_weight FROM grades WHERE student_id='s1012'").fetchone()[0]), .7)
assert con.execute("SELECT assessment_id FROM assessment_audit WHERE student_id='s1007' AND reason='dropped_quiz'").fetchone()[0] == 'quiz3'
assert con.execute("SELECT raw_points FROM assessment_audit WHERE student_id='s1004' AND assessment_id='midterm'").fetchone()[0] == 37
assert con.execute("SELECT count(*) FROM assessment_audit WHERE status='pending'").fetchone()[0] == 12
assert con.execute("SELECT count(*) FROM assessment_audit WHERE status='upcoming'").fetchone()[0] == 98
with (ROOT / 'submission/assessment_audit.csv').open(newline='', encoding='utf-8') as file:
    audit = list(csv.DictReader(file))
assert len(audit) == len({(r['student_id'], r['assessment_id']) for r in audit}) == 539
print('PASS: all 49 grades independently reconstructed; 539 audit rows; regrades, late penalty, pending, missing, tie and dropped-roster checks.')
con.close()
