-- 1. One score per student/question. The six duplicate pairs are score versions.
CREATE OR REPLACE TEMP VIEW latest_responses AS
SELECT *, string_agg(response_id, '|' ORDER BY response_id)
          OVER (PARTITION BY student_id, question_id) response_ids
FROM responses WHERE submitted_at <= getvariable('cutoff')
QUALIFY row_number() OVER (PARTITION BY student_id, question_id
    ORDER BY graded_at DESC NULLS LAST, response_id DESC) = 1;

CREATE OR REPLACE TEMP VIEW latest_regrades AS
SELECT * FROM regrades WHERE regraded_at <= getvariable('cutoff')
QUALIFY row_number() OVER (PARTITION BY student_id, question_id
    ORDER BY regraded_at DESC, regrade_id DESC) = 1;

CREATE OR REPLACE TEMP VIEW question_scores AS
SELECT r.student_id, q.*, r.response_ids, r.response_id, r.answer, r.submitted_at,
       g.regrade_id,
       CASE WHEN g.regraded_at >= r.graded_at OR (r.graded_at IS NULL AND g.regrade_id IS NOT NULL)
            THEN g.new_score
            WHEN r.graded_at <= getvariable('cutoff') THEN r.score END score
FROM latest_responses r JOIN questions q USING (question_id)
LEFT JOIN latest_regrades g USING (student_id, question_id);

CREATE OR REPLACE TEMP VIEW item_scores AS
SELECT student_id, assessment_id, max(submitted_at) submitted_at,
       sum(score) known_points,
       count(score) < (SELECT count(*) FROM questions q WHERE q.assessment_id = s.assessment_id) pending,
       string_agg(response_ids, '|' ORDER BY number) response_ids,
       NULL::VARCHAR submission_id, string_agg(regrade_id, '|' ORDER BY number) regrade_ids
FROM question_scores s GROUP BY student_id, assessment_id
UNION ALL
SELECT student_id, assessment_id, submitted_at, score,
       score IS NULL OR graded_at IS NULL OR graded_at > getvariable('cutoff'),
       NULL, submission_id, NULL
FROM assignment_submissions WHERE submitted_at <= getvariable('cutoff');

-- 2-4. Active roster x assessments makes missing and upcoming items visible.
CREATE OR REPLACE TEMP VIEW item_status AS
SELECT e.student_id, e.section, a.*, s.* EXCLUDE (student_id, assessment_id),
       CASE WHEN s.submitted_at IS NULL AND a.due_at < getvariable('cutoff') THEN 'missing'
            WHEN s.submitted_at IS NULL THEN 'upcoming'
            WHEN s.pending THEN 'pending' ELSE 'graded' END status,
       CASE WHEN s.submitted_at IS NULL THEN 0
            ELSE greatest(0, ceil(epoch(s.submitted_at - a.due_at) / 86400))::INTEGER END late_days
FROM enrollments e JOIN students USING (student_id) CROSS JOIN assessments a
LEFT JOIN item_scores s ON s.student_id = e.student_id AND s.assessment_id = a.assessment_id
WHERE e.course_id = 'cs115-f26' AND e.status = 'active' AND e.enrolled_at <= getvariable('cutoff');

CREATE OR REPLACE TEMP VIEW item_points AS
WITH points AS (
    SELECT *, CASE WHEN status = 'missing' THEN 0 WHEN status = 'graded' THEN known_points END raw_points
    FROM item_status
)
SELECT *, CASE WHEN raw_points IS NOT NULL THEN
       least(raw_points, least(0.5, late_days * getvariable('late_rate')) * points_possible) END deduction,
       CASE WHEN raw_points IS NOT NULL THEN greatest(0, raw_points -
            least(0.5, late_days * getvariable('late_rate')) * points_possible) END final_points
FROM points;

-- 5. Drop by percentage AFTER penalties. Resolve ties by due date then ID.
CREATE OR REPLACE TEMP VIEW quiz_order AS
SELECT student_id, assessment_id,
       row_number() OVER (PARTITION BY student_id ORDER BY final_points / points_possible, due_at, assessment_id) position,
       count(*) OVER (PARTITION BY student_id) eligible_quizzes
FROM item_points WHERE category = 'quiz' AND status IN ('graded', 'missing');

CREATE OR REPLACE TEMP VIEW assessment_audit AS
SELECT p.*, CASE WHEN q.position = 1 AND q.eligible_quizzes >= 2 THEN 'dropped_quiz'
                WHEN status = 'graded' THEN 'counted'
                WHEN status = 'missing' THEN 'missing_zero' ELSE status END reason
FROM item_points p LEFT JOIN quiz_order q USING (student_id, assessment_id);

-- 6. Pool points within each category, rather than averaging item percentages.
CREATE OR REPLACE TEMP VIEW category_scores AS
SELECT student_id, category, sum(final_points) earned, sum(points_possible) possible,
       CASE category WHEN 'quiz' THEN 0.3 WHEN 'assignment' THEN 0.4 WHEN 'midterm' THEN 0.3 END weight
FROM assessment_audit WHERE reason IN ('counted', 'missing_zero') GROUP BY student_id, category;

-- 7. Divide by included weights so a pending midterm does not become a zero.
CREATE OR REPLACE TEMP VIEW grades AS
SELECT e.student_id, round(100 * sum(c.weight * c.earned / c.possible) / sum(c.weight), 2) grade,
       e.section, sum(c.weight) included_weight,
       max(c.earned) FILTER (WHERE category = 'quiz') quiz_earned,
       max(c.possible) FILTER (WHERE category = 'quiz') quiz_possible,
       max(c.earned) FILTER (WHERE category = 'assignment') assignment_earned,
       max(c.possible) FILTER (WHERE category = 'assignment') assignment_possible,
       max(c.earned) FILTER (WHERE category = 'midterm') midterm_earned,
       max(c.possible) FILTER (WHERE category = 'midterm') midterm_possible
FROM enrollments e LEFT JOIN category_scores c USING (student_id)
WHERE e.course_id = 'cs115-f26' AND e.status = 'active' AND e.enrolled_at <= getvariable('cutoff')
GROUP BY e.student_id, e.section;
