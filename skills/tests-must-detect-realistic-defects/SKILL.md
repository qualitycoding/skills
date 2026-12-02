---
name: tests-must-detect-realistic-defects
description: Use when writing or reviewing tests for a re-implementation of a published model, a statistical (seeded sampler) or performance assertion, a numeric parity bound, or a resumable job with a checkpoint or resume guard; use it when a test bound was chosen to be "safely loose".
---

# Tests must detect realistic defects

A test that passes for a wrong implementation is a silent failure. Each rule below pairs a test with the defect it must catch.

## Rules
1. **Reference exists, compare with it.** For a re-implementation of a model that has a reference implementation, generate golden outputs from the real reference on a fixed input set (at least 30 inputs, not one pure tone or mono clip) and freeze the comparison as a test. Record package versions and commit hashes beside the data. Orderings and exact identities pass while rank-preserving errors stay in the code (one model passed 42 tests, then differed from the reference by up to 0.084 in its composite score).
2. **Derive every bound.** A statistical bound is a few standard errors wide (about 6 or fewer), with the derivation in a comment. A performance or parity bound comes from a measured run, with a stated margin of about 3 to 5 times for performance. A bound chosen to be "safely loose" is a defect: a spread of 8 to 12 around 10 with standard error 0.13 passed a 15% error.
3. **Mutate to prove it can fail.** For each new bound, change the quantity under test by 10 to 15% (or undo the fix) and confirm the test turns red. Keep the mutation result in the commit or report.
4. **Resume guards cover everything that fixes the output.** The stored configuration of a resumable job includes every model, timbre, weight and reference parameter, not only the sampling arguments. Fingerprint arrays by hash (SHA-256 of the bytes), not by count and sum. Test each field by changing it between interruption and resume and expecting a refusal.
5. **Reference runtime unavailable is a finding, not a default.** Before recording that a reference runtime cannot be used, try apt, GitHub and any mirror the sandbox allows, and list the routes and errors beside the open item.

## Detection
- `grep -n 'golden\|reference' tests/*.py`: one file loads reference outputs, with provenance.
- For each statistical assertion: bound divided by standard error is under about 6, and a 10 to 15% mutation fails it.
- For each constructor field and generator argument of a resumable job: a test changes it and expects an error (`grep -n 'refused\|raises'`).

Sources: L-20261129T221500Z-orderings-and-identities-miss-reference-departures, L-20261129T221505Z-statistical-test-bound-ten-standard-errors-wide, L-20261129T221502Z-resume-guard-ignored-the-model, L-20261004T102002Z-perf-test-budget-not-derived, L-20261009T123006Z-performance-budget-docstring-wrong-multiple, L-20261009T191200Z-parity-bound-set-in-review-before-measurement-and-golden-fixture-was-degenerate, L-20261129T221501Z-reference-runtime-declared-unavailable-without-probing.
