---
name: plan-record-integrity
description: Use when creating or amending plan documents, decision logs, run logs, resume notes or retrospective records by script or by hand, including verbatim rule extraction, placeholders, commit-hash columns and lessons recorded after a review.
---

# Plan record integrity

Plan records are copied, scripted and amended many times; the damage (a wrong rule quoted, a duplicated decision, a placeholder hash) is silent until a cold read.

## Rules
1. Anchor every verbatim extraction at its section heading and print the first line of each extracted block for comparison with the rule's title before committing.
2. After any scripted insertion into a structured document, assert that every heading ID occurs exactly once and that no line contains two headings (`grep -n '^### D-' plan/DECISIONS.md | sort | uniq -d` is empty). Make the edit replace exactly one occurrence and fail when the anchor occurs more than once.
3. In a log, the commit column holds the hash of the previous commit plus a note, never a placeholder; each row carries the time it is written; a script checks the column count of every table row before committing.
4. Resolve every placeholder in a plan by substitution and check each resulting branch or file name exists (`git ls-remote`), so `gen-` is not doubled.
5. After applying a review finding that corrects your own work, write its lesson in the same commit as the fix: one lesson per fixed finding class, or state which clause excludes it.
6. At the start of each turn compare the resume note's last commit with `git log -1`; if the note is behind, rebuild it from the log first.

## Detection
- `git grep -n 'TBD\|<commit>\|<run-id>'` over plan records is empty; the duplicate-heading command prints nothing.
- Each review commit has a lesson file in the same commit or a stated exclusion.

Sources: L-20261204T210000Z-verbatim-rule-extraction-matched-the-wrong-numbered-list, L-20261204T235900Z-anchor-text-duplicated-by-insert-edit, L-20261204T234100Z-run-records-written-with-placeholders-and-back-dated-times, L-20261204T234300Z-run-id-placeholder-doubled-the-gen-prefix, L-20261204T210900Z-planning-lessons-recorded-late, L-20261204T233600Z-review-caught-defects-not-recorded-as-lessons, L-20261204T234700Z-protocol-self-referencing-log-fields, L-20261204T234800Z-protocol-review-step-lesson-clause, L-20261130T165504Z-stale-resume-note-after-many-commits.
