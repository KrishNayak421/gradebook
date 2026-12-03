-- Six response-version pairs, with the source IDs to inspect.
SELECT student_id, question_id, count(*) rows, string_agg(response_id, '|' ORDER BY response_id) response_ids
FROM responses GROUP BY student_id, question_id HAVING count(*) > 1 ORDER BY student_id;

-- Actual original and revised rows for s1004, then its regrade log.
SELECT * FROM responses WHERE response_id IN ('r000896', 'r001877') ORDER BY graded_at;
SELECT * FROM regrades WHERE regrade_id = 'rg006';

-- Pending parts and submissions: null is not zero.
SELECT response_id, student_id, question_id, score, submitted_at FROM responses WHERE score IS NULL ORDER BY response_id;
SELECT * FROM assignment_submissions WHERE score IS NULL ORDER BY student_id;

-- No competing sittings or assignment attempts in this export.
SELECT r.student_id, q.assessment_id, count(DISTINCT submitted_at) sittings
FROM responses r JOIN questions q USING(question_id) GROUP BY ALL HAVING sittings > 1;
SELECT student_id, assessment_id, count(*) attempts FROM assignment_submissions GROUP BY ALL HAVING attempts > 1;

-- No orphan responses or submissions, invalid scores, or inconsistent timestamps.
SELECT r.* FROM responses r LEFT JOIN students s USING(student_id) LEFT JOIN questions q USING(question_id)
WHERE s.student_id IS NULL OR q.question_id IS NULL OR r.score < 0 OR r.score > q.points
   OR r.graded_at < r.submitted_at OR (r.score IS NULL) != (r.graded_at IS NULL);
SELECT x.* FROM assignment_submissions x LEFT JOIN students s USING(student_id) LEFT JOIN assessments a USING(assessment_id)
WHERE s.student_id IS NULL OR a.assessment_id IS NULL OR x.score < 0 OR x.score > a.points_possible
   OR x.graded_at < x.submitted_at OR (x.score IS NULL) != (x.graded_at IS NULL);

-- Test-looking accounts: retain administrative grades, flag for roster review.
SELECT * FROM students WHERE student_id IN ('s9001', 's9002');

-- Suspicious question: inspect the key and answer distribution, without changing scores.
SELECT * FROM questions WHERE question_id = 'quiz3_q4';
SELECT answer, count(*) students FROM question_scores JOIN enrollments USING(student_id)
WHERE question_id='quiz3_q4' AND status='active' AND student_id NOT IN ('s9001','s9002') GROUP BY answer ORDER BY answer;

-- Join cardinality: six regrades become twelve rows if both response versions survive.
EXPLAIN ANALYZE SELECT r.response_id, g.regrade_id FROM responses r JOIN regrades g USING(student_id, question_id);
EXPLAIN ANALYZE SELECT r.response_id, g.regrade_id FROM latest_responses r JOIN latest_regrades g USING(student_id, question_id);
