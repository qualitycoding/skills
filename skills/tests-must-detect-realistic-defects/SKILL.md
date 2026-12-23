---
name: tests-must-detect-realistic-defects
description: Use when writing or reviewing tests for a re-implementation of a published model, a statistical (seeded sampler) or performance assertion, a numeric parity bound, a resumable job with a checkpoint or resume guard, a frozen check that judges real data (clips, windows, simulator output), or an accuracy limit; use it when a test bound was chosen to be "safely loose".
---

# Tests must detect realistic defects

A test that passes for a wrong implementation is a silent failure. Each rule below pairs a test with the defect it must catch.

## Rules
1. **Reference exists, compare with it.** For a re-implementation of a model that has a reference implementation, generate golden outputs from the real reference on a fixed input set (at least 30 inputs, not one pure tone or mono clip) and freeze the comparison as a test. Record package versions and commit hashes beside the data. Orderings and exact identities pass while rank-preserving errors stay in the code (one model passed 42 tests, then differed from the reference by up to 0.084 in its composite score).
2. **Derive every bound.** A statistical bound is a few standard errors wide (about 6 or fewer), with the derivation in a comment. A performance or parity bound comes from a measured run, with a stated margin of about 3 to 5 times for performance. A bound chosen to be "safely loose" is a defect: a spread of 8 to 12 around 10 with standard error 0.13 passed a 15% error.
3. **Mutate to prove it can fail.** For each new bound, change the quantity under test by 10 to 15% (or undo the fix) and confirm the test turns red. Keep the mutation result in the commit or report.
4. **Resume guards cover everything that fixes the output.** The stored configuration of a resumable job includes every model, timbre, weight and reference parameter, not only the sampling arguments. Fingerprint arrays by hash (SHA-256 of the bytes), not by count and sum. Test each field by changing it between interruption and resume and expecting a refusal.
5. **Reference runtime unavailable is a finding, not a default.** Before recording that a reference runtime cannot be used, try apt, GitHub and any mirror the sandbox allows, and list the routes and errors beside the open item.
6. **Show a check failing on close inputs.** Demonstrate a check failing on inputs as close together as the real inputs will be (no further apart than the run's own acceptance threshold), not on an easy contrast. Rehearse a frozen check with the smallest difference the real data can show, measured on the same derived signal (clip, window) the check judges, and state its skip rule on that signal.
7. **Predict before a long build.** Before a build that tests a fix, compute from data already held whether the fix can reach the threshold. Where a check stops at its first failure, report every case before the run, so that one long run answers all of them.
8. **State the input class of an accuracy limit.** Quote an accuracy limit with the class of input it was measured on. When it is applied to a new class, run a cheap model of the method's error on that class first (a script, not a build) and write the prediction beside the limit.
9. **Measure a premise before testing it.** Before writing a test that expects a measured quantity above or below a threshold, run the measurement once and put the figure in the test's docstring. When the plan's expectation is contradicted, record a deviation instead of bending the threshold or the fixture.
10. **Same starting state.** A comparison of two simulators on a circuit with memory starts both from the same initial state (input at 0, or explicit initial conditions); estimate the size of a suspected cause from the circuit before spending a long run on a fix.

## Detection
- `grep -n 'golden\|reference' tests/*.py`: one file loads reference outputs, with provenance.
- For each statistical assertion: bound divided by standard error is under about 6, and a 10 to 15% mutation fails it.
- For each constructor field and generator argument of a resumable job: a test changes it and expects an error (`grep -n 'refused\|raises'`).
- A failing demonstration of each check uses inputs that differ by no more than the acceptance threshold; the measured figure sits in the test docstring; a comparison of two simulators starts both from the same state (first sample 0.0).

Sources: L-20261129T221500Z-orderings-and-identities-miss-reference-departures, L-20261129T221505Z-statistical-test-bound-ten-standard-errors-wide, L-20261129T221502Z-resume-guard-ignored-the-model, L-20261004T102002Z-perf-test-budget-not-derived, L-20261009T123006Z-performance-budget-docstring-wrong-multiple, L-20261009T191200Z-parity-bound-set-in-review-before-measurement-and-golden-fixture-was-degenerate, L-20261129T221501Z-reference-runtime-declared-unavailable-without-probing, L-20261211T082600Z-integrity-check-shown-failing-on-unrepresentative-input, L-20261217T114500Z-run-the-frozen-bundle-check-on-realistic-clips-before-a-long-build, L-20261217T160400Z-frozen-bundle-check-not-rehearsed-at-the-measured-gap, L-20261217T160300Z-accuracy-limit-quoted-for-one-input-applied-to-all, L-20261216T200100Z-measure-a-plan-premise-before-writing-its-test, L-20261217T010000Z-references-and-engine-must-start-from-the-same-state.
