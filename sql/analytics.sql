-- Student page: available question points before penalties and quiz drops.
SELECT topic, sum(score) earned, sum(points) possible, count(*) questions,
       count(DISTINCT assessment_id) assessments, round(100.0 * sum(score) / sum(points), 2) percent
FROM question_scores WHERE student_id='s1018' AND score IS NOT NULL GROUP BY topic ORDER BY percent;

-- Professor page: 47 active accounts after provisionally excluding test/sandbox accounts.
SELECT topic, sum(score) earned, sum(points) possible, count(*) questions,
       count(DISTINCT s.student_id) students, round(100.0 * sum(score) / sum(points), 2) percent
FROM question_scores s JOIN enrollments e USING(student_id)
WHERE e.status='active' AND s.student_id NOT IN ('s9001','s9002') AND score IS NOT NULL GROUP BY topic ORDER BY percent;

-- Compare suspect question with its neighbour, plus the recursion midterm questions.
SELECT question_id, sum(score) earned, sum(points) possible, count(*) students
FROM question_scores s JOIN enrollments e USING(student_id)
WHERE e.status='active' AND s.student_id NOT IN ('s9001','s9002') AND score IS NOT NULL
AND question_id IN ('quiz3_q4','quiz3_q5','midterm_q6','midterm_q9') GROUP BY question_id ORDER BY question_id;

-- Private outreach: current grade below 65%, missing work, or repeated lateness (2+).
SELECT g.student_id, g.grade,
       count(*) FILTER(WHERE a.status='missing') missing_items,
       count(*) FILTER(WHERE a.late_days>0) late_items,
       string_agg(a.assessment_id, '|' ORDER BY a.due_at) FILTER(WHERE a.status='pending') pending_items
FROM grades g JOIN assessment_audit a USING(student_id) WHERE g.student_id NOT IN ('s9001','s9002')
GROUP BY g.student_id,g.grade HAVING g.grade<65 OR missing_items>0 OR late_items>=2 ORDER BY g.student_id;

-- Private section sensitivity: arithmetic means of unrounded category-weighted grades.
WITH totals AS (
    SELECT student_id, 100*sum(weight*earned/possible)/sum(weight) grade FROM category_scores GROUP BY student_id
)
SELECT e.section, count(*) active_accounts, round(avg(t.grade),2) all_active_mean,
       count(*) FILTER(WHERE e.student_id NOT IN ('s9001','s9002')) provisional_students,
       round(avg(t.grade) FILTER(WHERE e.student_id NOT IN ('s9001','s9002')),2) provisional_mean
FROM totals t JOIN enrollments e USING(student_id) GROUP BY e.section ORDER BY e.section;

-- Pending, missing and late items are separate from knowledge scores.
SELECT status, count(*) items, count(DISTINCT student_id) students FROM assessment_audit GROUP BY status ORDER BY status;
SELECT student_id, assessment_id, submission_id, response_ids FROM assessment_audit WHERE status='missing' ORDER BY student_id;
