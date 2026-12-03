# Scholera gradebook

A small Python 3.12 runner and SQL following the seven syllabus steps. No extra service or UI.

| Task | Main deliverable |
|---|---|
| 1. Calculate grades | [grades.csv](submission/grades.csv), [grading.sql](sql/grading.sql), [gradebook.py](scripts/gradebook.py) |
| 2. Explain three grades | [explanations.md](submission/explanations.md) |
| 3. Student page | [student_view.md](submission/student_view.md) |
| 4. Professor page | [professor_view.md](submission/professor_view.md) |
| 5. Reply to professor | [reply_to_professor.md](submission/reply_to_professor.md) |

[REPORT.md](submission/REPORT.md) covers data issues, checks and choices. [assessment_audit.csv](submission/assessment_audit.csv) connects every active student/assessment to source IDs, points, penalties and inclusion reasons. Blank points mean pending/upcoming; a missing due item has zero points.

## Folders

- `scripts/` ? Python runner, checks, and original starter.
- `sql/` ? grading, profiling, and analytics queries.
- `submission/` ? required Markdown deliverables and grade CSVs.
- `docs/` ? syllabus and recording script.
- `data/` ? unchanged source database and schema.

Run all commands below from the repository root. Submission files are linked above.

## Install on Windows

From this repository in PowerShell, using your Python 3.12 installation:

```powershell
& "$env:LOCALAPPDATA\Programs\Python\Python312\python.exe" -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

If Python is installed elsewhere, replace the first executable path. DuckDB **2.0.1** is required by the supplied database. No environment activation is needed.

## Run, check, and trace

```powershell
.\.venv\Scripts\python.exe scripts/gradebook.py
.\.venv\Scripts\python.exe scripts/check.py
.\.venv\Scripts\python.exe scripts/gradebook.py --student s1004
.\.venv\Scripts\python.exe scripts/gradebook.py --query sql/profile.sql
.\.venv\Scripts\python.exe scripts/gradebook.py --query sql/analytics.sql
```

The first command writes `submission/grades.csv` and `submission/assessment_audit.csv`. The check independently calculates all 49 grades in Python and checks important real-data cases. `sql/profile.sql` prints raw problems and actual join plans. `sql/analytics.sql` reproduces the numbers in the two pages. Everything connects directly to `data/gradebook.duckdb` in read-only mode; SQL views are temporary.

To change the daily penalty for the demo:

```powershell
.\.venv\Scripts\python.exe scripts/gradebook.py --late-rate 0.05
```

This writes only `submission/grades_comparison.csv` and prints the 15 students whose grades move. The baseline files remain untouched. The export cutoff stays **2026-11-20 12:00 UTC**, even when running later.

## Assignment and handoff

Original instructions: [assignment README](https://github.com/Scholera-Inc/data-engineering-take-home), [SYLLABUS.md](docs/SYLLABUS.md), [data/SCHEMA.md](data/SCHEMA.md). These and the [job description](https://www.scholera-inc.com/work-with-us/d8d58ae3-2217-4f0b-a1e8-289a54ade744) were read before implementation. The role's focus on SQL, validation, explainability and privacy guided this work.

The local origin is `KrishNayak421/gradebook`; its public API lookup returned 404, so visibility and template provenance are unverified. Source data is unchanged; the original starter is now in `scripts/starter.py`. There were no initial commits; no commits or pushes were made during this work.

Before submitting, confirm your copy was created with **Use this template**. If necessary, create that copy, clone it, and copy these solution files into it while preserving its original data. Review and commit the work with honest history, make the repository public, record [DEMO.md](docs/DEMO.md), and upload the video with access requiring no sign-in. Email the repo, report and video links to **patelharshil@scholera-inc.com**, subject **Data Engineering take-home: <your name>**. Publishing, video upload and email remain your steps.
