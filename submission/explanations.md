# Task 2: Three current grades

These are current percentages as of **20 November 2026, 12:00 UTC**, not final course grades. Quiz 6 and assignment 4 are still upcoming and do not count.

## s1004 — 73.27%

Your counted quizzes are quiz 1, 2, 4 and 5: 8 points each, or **32/40**. Quiz 3 earned 10/10 before lateness. It was submitted on 13 October at 02:34:47, after the 9 October 23:59 deadline. That is three days plus part of a fourth day, so the deduction is 4 points. Its resulting 6/10 is your lowest quiz and is dropped.

Your assignments count as **69 + 54 + 80 = 203/300**. Assignment 2 originally earned 64, but lost 10 points for one day late (`sub00815`). Your midterm is **37/50** after question 7 was raised from 4 to 5 (`r000896`, `r001877`, `rg006`). These two response rows describe one answer, so it counts once.

Your grade is `30 × 32/40 + 40 × 203/300 + 30 × 37/50 = 73.27%`.

## s1012 — 72.71%

Quiz 5 has no submission. Because its deadline has passed, it first counts as 0/10, then becomes your dropped quiz. Your other quizzes total **6 + 8 + 6 + 10 = 30/40**. Your assignments total **76 + 69 + 68 = 213/300**, with no late deductions.

Your midterm was submitted, but question 9 (`r000978`) has no grade yet. The other nine questions currently total 38 points. The syllabus excludes the **whole midterm** until all parts are graded; those 38 points are not used yet.

Only the quiz and assignment categories count, so their weights become 30/70 and 40/70. Your grade is `(30 × 30/40 + 40 × 213/300) / 0.70 = 72.71%`.

## s1007 — 87.27%

Your quiz scores are **10, 8, 6, 8, 6**, all out of 10. Quizzes 3 and 5 tie for lowest. The syllabus does not specify a tie-breaker, so this implementation drops the earlier one, quiz 3. Either choice gives the same quiz total, **32/40**.

Your assignments total **100 + 81 + 100 = 281/300**. Your midterm is **43/50**. There are no late deductions, regrades or pending submissions for you.

Your grade is `30 × 32/40 + 40 × 281/300 + 30 × 43/50 = 87.27%`.

Run `python scripts/gradebook.py --student s1004` (or either other ID) to see every assessment and its source IDs.
