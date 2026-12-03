# Task 4: Professor review

**Snapshot: 20 November 2026, 12:00 UTC. Private instructor audience.** There are 49 active accounts and 3 dropped accounts. Learning analytics provisionally exclude `s9001` (Test Student) and `s9002` (Sandbox TA), whose names and vendor emails suggest nonstudent accounts. Please confirm their roles. The gradebook retains both because enrollment marks them active and there is no role field. The analytical cohort is therefore **47**.

## Topics to revisit

Metric: sum of available question points earned divided by their possible points, after regrades but before late deductions and quiz drops. Graded questions on partly pending assessments are included as learning evidence. Missing submissions and ungraded questions are excluded, so this is performance among observed responses, not a class mastery rate. Assignments lack topic mappings. Flag a topic below **70%** with evidence from at least 10 students.

| Topic | Earned / possible | Score | Graded questions | Students |
|---|---:|---:|---:|---:|
| Recursion | 484/803 | **60.27%** | 271 | 47 |
| Trees | 445/644 | **69.10%** | 184 | 47 |
| Heaps | 72/92 | 78.26% | 46 | 46 |
| Arrays | 398/508 | 78.35% | 185 | 47 |
| Stacks and queues | 579/736 | 78.67% | 230 | 47 |
| Linked lists | 652/820 | 79.51% | 272 | 47 |
| Hashing | 493/606 | 81.35% | 234 | 47 |
| Big-O | 312/376 | 82.98% | 188 | 47 |

Recursion is weak across assessments: midterm question 6 earned **140/230** from 46 students; written question 9 earned **110/205** from 41 graded students. Prioritize guided practice and review the written rubric. Heaps has only one graded question per student; sorting has no graded evidence.

## Course and assessment issues

- **Review quiz3_q4 before concluding that trees are broadly weak.** Only 8/46 students received credit (**16/92 points**), versus **78/92** on quiz3_q5. The stored key is B, but 36/46 answered C. Answer concentration alone cannot establish a wrong key without the question text. Removing q4 for a diagnostic comparison gives trees **429/552 = 77.72%**; this does not change any official grade.
- **Grading backlog:** 5 midterms each await question 9; 7 assignment-3 submissions await grading. These 12 students have incomplete grade coverage. Pending work is excluded, not treated as student failure.
- **Versioned scores:** six regrades also appear as extra response rows. Counting both inflates scores. The calculation selects one current score while retaining all source IDs.
- **Roster hygiene:** confirm the two test-looking accounts before sharing cohort statistics. Their inclusion raises section A's mean from **75.87% (24)** to **76.81% (25)** and B's from **76.15% (20)** to **77.06% (21)**. Means use unrounded current grades and unequal assessment coverage; they do not establish a section teaching effect. Section C has only **3** accounts; withhold its mean from wider circulation.

## Outreach, without a leaderboard

Use three separate flags: current grade **below 65%**, **any overdue missing item**, or **at least two late submissions**, including dropped/pending items. These are triage rules, not judgments about effort.

- **Low current grade (10/47):** s1010 52.30%, s1017 55.97%, s1018 52.90%, s1021 63.07%, s1022 63.17%, s1028 59.38%, s1038 64.90%, s1041 62.90%, s1042 62.50%, s1045 64.07%.
- **Missing work (9/47):** s1005 hw3; s1012 quiz5; s1013 hw2; s1020 hw1; s1022 hw3; s1026 quiz2; s1033 quiz3; s1039 quiz2; s1044 midterm. The four missing quizzes are dropped from grades, but still merit a private check-in.
- **Repeated lateness (3/47):** s1004 (2 items), s1034 (2), s1041 (3). Discuss submission barriers separately from understanding the material.

For example, s1018's low result has no missing work or late penalty, and its low topic scores support targeted tutoring. s1044's 66.13% includes a missing midterm; that needs a submission check rather than a claim of weak midterm knowledge. s1028 has a pending midterm, so its 59.38% remains provisional. Prioritize returning pending feedback, then contact students privately.

Reproduce the tables and outreach flags with `python scripts/gradebook.py --query sql/analytics.sql`.
