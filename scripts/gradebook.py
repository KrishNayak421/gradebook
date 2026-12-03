"""Run: python scripts/gradebook.py. All grade calculations are in grading.sql."""
import argparse
import csv
import sys
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parent.parent


def connect(late_rate=0.10):
    con = duckdb.connect(str(ROOT / 'data/gradebook.duckdb'), read_only=True)
    con.execute("SET VARIABLE cutoff = TIMESTAMP '2026-11-20 12:00:00'")
    con.execute('SET VARIABLE late_rate = ?', [late_rate])
    con.execute((ROOT / 'sql/grading.sql').read_text(encoding='utf-8'))
    return con


def save(con, table, filename):
    result = con.execute(f'SELECT * FROM {table} ORDER BY ALL')
    with (ROOT / 'submission' / filename).open('w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow([column[0] for column in result.description])
        writer.writerows(result.fetchall())


def show(con, sql, parameters=None):
    result = con.execute(sql, parameters or [])
    print(' | '.join(column[0] for column in result.description))
    for row in result.fetchall():
        print(' | '.join('-' if value is None else str(value) for value in row))


def main():
    sys.stdout.reconfigure(encoding='utf-8')  # DuckDB query plans use box-drawing characters.
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--student', help='Trace one student without writing files')
    parser.add_argument('--query', help='Run a SQL file and print each result')
    parser.add_argument('--late-rate', type=float, default=0.10)
    args = parser.parse_args()
    if not 0 <= args.late_rate <= 1:
        parser.error('--late-rate must be between 0 and 1')
    con = connect(args.late_rate)
    if args.student:
        show(con, 'SELECT * FROM grades WHERE student_id = ?', [args.student])
        show(con, '''SELECT assessment_id, raw_points, late_days, deduction, final_points,
                     points_possible, reason, response_ids, submission_id, regrade_ids
                     FROM assessment_audit WHERE student_id = ? ORDER BY due_at''', [args.student])
    elif args.query:
        for sql in (ROOT / args.query).read_text(encoding='utf-8').split(';'):
            if sql.strip():
                print('\n' + sql.strip().splitlines()[0])
                show(con, sql)
    elif args.late_rate == 0.10:
        save(con, 'grades', 'grades.csv')
        save(con, 'assessment_audit', 'assessment_audit.csv')
        print('Saved grades.csv and assessment_audit.csv (baseline: 10% per day).')
    else:
        save(con, 'grades', 'grades_comparison.csv')
        baseline = connect()
        old = dict(baseline.execute('SELECT student_id, grade FROM grades').fetchall())
        changed = 0
        for student, grade in con.execute('SELECT student_id, grade FROM grades ORDER BY student_id').fetchall():
            if grade != old[student]:
                print(f'{student}: {old[student]:.2f} -> {grade:.2f}')
                changed += 1
        print(f'{changed} of {len(old)} grades moved. Saved grades_comparison.csv; baseline preserved.')
        baseline.close()
    con.close()


if __name__ == '__main__':
    main()
