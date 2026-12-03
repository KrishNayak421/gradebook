# Gradebook report

**Scope:** CS 115, fixed cutoff **20 November 2026, 12:00 UTC**. The runner opens the supplied database directly with `read_only=True`. It uses temporary SQL views, writes two baseline CSVs, and leaves source data unchanged. No web app, charts, warehouse or additional evidence folders.

## Findings and effects

**Confirmed score versions:** six student/question pairs have two response rows from the same sitting. Each matches a regrade. Select the latest score rather than summing both.

| Student | Original / revised response | Regrade | Extra points if both raw scores are summed |
|---|---|---|---:|
| s1004 | r000896 / r001877 | rg006 | 4 |
| s1011 | r000968 / r001876 | rg005 | 1 |
| s1013 | r000987 / r001874 | rg003 | 4 |
| s1028 | r001139 / r001875 | rg004 | 4 |
| s1036 | r001217 / r001873 | rg002 | 4 |
| s1039 | r001246 / r001872 | rg001 | 1 |

For the five counted midterms, these errors would inflate the course grade by **2.4, 0.6, 2.4, 2.4 and 0.6 percentage points**, respectively (skipping s1028). s1028's midterm remains pending, so the extra points currently have no grade effect. Ignoring all revisions instead would lower each of those five grades by 0.6 points.

**Confirmed incomplete grading:** five midterm question-9 rows (`r000868`, `r000948`, `r000978`, `r001128`, `r001138`) and seven hw3 submissions have null scores. `profile.sql` prints all IDs. These are pending states, not evidence of student failure. Counting s1012's partly graded midterm as 38/50 would give **73.70% instead of 72.71%**. Treating s1018's pending `sub01601` as zero would give **44.77% instead of 52.90%**.

**Missing work:** nine active students have a due item without a submission. Four missing quizzes become the dropped quiz; four assignments and one midterm remain counted zeros. There is no response ID for an absent row: trace the student/assessment pair. s1044's missing midterm produces **66.13%**; wrongly excluding it would give **94.48%**.

**Suspicions, not automatic corrections:** `quiz3_q4` has a B key but 36/46 analytical-cohort answers are C. Review the question text/rubric; do not invent a new key. `s9001` and `s9002` have test/sandbox names and vendor emails but active enrollments. Retain their grades; provisionally exclude them from learning analytics. This lowers section A/B means by approximately **0.94/0.91 points**. Section C's three-person group needs disclosure caution.

Profiling found no orphan rows, duplicate primary IDs, competing attempts, out-of-range scores, incomplete sittings, post-cutoff events, or inconsistent timestamps. Three dropped students (`s1100`–`s1102`) receive no grade. These checks describe this export, not a guarantee about future exports.

## Verification and choices

`python scripts/check.py` independently reconstructs **all 49 grades from raw rows in Python**, including **s1004 73.27%, s1012 72.71%, s1007 87.27%**, and compares them to SQL and `grades.csv`. It checks the 539-row audit, pending/missing distinctions, regrade, elapsed-time penalty, quiz tie and roster exclusion. `profile.sql` uses **EXPLAIN ANALYZE**: the unreduced response/regrade join returns **12 rows**; the selected-version join returns **6**. The documented commands passed in a freshly recreated Python 3.12 environment with the pinned dependency. Git comparison confirmed the original staged database, schema and starter were unchanged.

Choices: earliest due quiz wins a lowest-score tie; item points cannot fall below zero; display grades round only at the end. Topic feedback includes graded questions from dropped quizzes and partly pending items, before lateness. The compact implementation assumes the observed single sitting per student/assessment and single assignment submission. `check.py` asserts those assumptions; handling future retakes would require a stated selection policy.

The live 5% daily-penalty comparison changes **15/49 grades** and saves `grades_comparison.csv`, preserving the 10% baseline. s1004 moves **73.27 → 73.93**. Account roles and the suspect answer key remain instructor review decisions.

**Actual AI mistake:** I initially chose DuckDB **1.4.3**. Opening the real file failed: “version number 999 … only read versions between 64 and 67.” Inspecting the file header independently identified **v2.0.1**. `requirements.txt` now pins 2.0.1, and the real database opens successfully. This was an observed compatibility error, not a staged example.
