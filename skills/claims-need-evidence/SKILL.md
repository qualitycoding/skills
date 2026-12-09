---
name: claims-need-evidence
description: Use when writing a reply, README, code comment, research note, claims table, manuscript or script text that states a number, cause, behaviour, parity, coverage, source attribution, "corroborated" label or a fact about a real person; or when writing an end-of-run status summary.
---

# Claims need evidence

Recurred 6+6+5+4+3 times across runs; the failure is silent (a wrong claim reads like a right one).

## Rules
1. A figure, causal claim or behaviour claim cites the test, log line, measurement or code location (`file:line`) in the same turn, or carries the word UNVERIFIED.
2. Say "I read the source" only if a fetch in the same turn returned that text; give the URL or locator. Recalled citations, years, venues and constants are retrieved from the primary source or marked "recalled, unchecked".
3. Coverage is written `k of N` (for example `6 of 15 voices checked`). Parity claims between two implementations name the comparing test.
4. Label a claim corroborated only with two or more independent publishers (count registrable domains; one vendor is one source). Record the count beside the label.
5. Every sentence naming a real person needs a source locator; otherwise remove it or move it into an unnamed, invented frame.
6. Write the final status from a requirement-by-requirement table (done / partly / not done / untested), never from memory. Counts in status text come from a command, not typing.
7. A property stated in a docstring or document (continuous, smooth, exact, monotonic, valid for a threshold) is probed at its boundaries (duplicates, coincident values, tolerances) before it is written, and a test or probe sits beside it. A threshold derived under one configuration is re-derived, or caveated, for every other configuration that uses it.
8. A generated document is reproducible by the command written beside it: script defaults equal the settings used, or the command sets them explicitly.
9. A cause named from reading code is a hypothesis; profile before changing code, re-time afterwards, and write it into records only when a measurement agrees.
10. An absence-of-evidence claim follows at least two searches phrased around the specific comparison, listed in the round log, and is worded "none found in the searches listed".
11. Every figure a plan or review record cites is written to a committed output file by the command that produces it, with the command and exit status, and re-run after its inputs change. A review step commits its scripts and outputs under `reviews/evidence/`, or the report says the numbers are single-source and not reproducible.

## Detection
- `grep -nE '[0-9]+ ?(ms|dB|Hz|%|x)|because|likely|identical|validated|complete|glide'` over the diff and reply: each hit has evidence or UNVERIFIED beside it.
- Every row of a research table has a locator and a checked-on date.
- Each of the words `continuous`, `smooth`, `exactly` in docstrings has a test or probe beside it; the documented command, run into a temporary directory, produces a file identical to the committed one; each performance claim points to a profile or before/after timing.
- The final reply has a "not done / untested" list checked against the plan's step list.

Sources: L-20261004T162218Z-unmeasured-claims-stated-as-fact, L-20261009T092004Z-claims-attributed-to-sources-not-read, L-20261004T102001Z-recalled-literature-facts-wrong, L-20261009T120015Z-research-note-stated-recalled-details-as-cited-facts, L-20261009T123005Z-corroborated-label-without-independent-sources, L-20261009T193611Z-manuscript-overstated-verified-scope, L-20261009T120017Z-status-summary-under-reported-open-gaps, L-20261102T231800Z-invented-statements-attributed-to-real-athlete, L-20261008T173532Z-untested-claims-stated-as-fact-four-times, L-20261009T191100Z-supplied-plan-stated-package-and-browser-facts-its-own-sources-contradicted, L-20261129T221506Z-property-claims-in-prose-never-exercised, L-20261129T221504Z-documented-command-did-not-reproduce-committed-table, L-20261129T221503Z-reviewer-diagnosis-from-reading-was-wrong, L-20261119T160200Z-absence-of-evidence-without-targeted-search, L-20261204T213000Z-evidence-cited-but-not-committed, L-20261204T234400Z-review-evidence-kept-in-scratch-outside-the-repository, L-20261130T203014Z-source-register-counts-typed-not-computed.
