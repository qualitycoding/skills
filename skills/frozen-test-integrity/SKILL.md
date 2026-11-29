---
name: frozen-test-integrity
description: Use when writing, freezing, hash-manifesting or running frozen tests (FROZEN.sha256, red-verification, stubs, expected-value constants), or when a frozen test fails during implementation.
---

# Frozen test integrity

Frozen tests are the plan's contract; a defective one wastes a whole implementation round.

## Before freezing
1. Run the whole suite against stubs; every test that passes must be meant to pass before implementation. Compare the failing count with the plan's stated count.
2. The runner needs a reachable zero-exit all-green path as well as the expected red exit.
3. Evaluate each assertion on a known-good reference or analytic case; an assertion no correct implementation can pass is a defect.
4. Generate every numeric expected value with a committed script and cite it in the test comment; never hand-type constants.
5. Run `find tests/ -type f` and account for every file before writing the manifest (no stray superseded files).
6. Hash manifests need a `.gitattributes` pinning those paths to LF; run the verifier on Windows in CI.

## After freezing
7. When a frozen test fails, never edit it or regenerate the manifest. Record the failure and diagnosis in DEVIATIONS.md and halt for a ruling, unless the change is compile-only and leaves every executed statement unchanged.

## Detection
- `git diff <plan-commit>..HEAD -- tests/` shows only include/namespace hunks; the implementer has no commit touching the manifest.
- `sha256sum -c` passes in the Windows job.

Sources: L-20261105T220000Z-frozen-tests-must-fail-against-stubs, L-20261009T160100Z-frozen-test-edited-and-hash-manifest-regenerated-by-implementer, L-20261004T162212Z-unsatisfiable-frozen-assertions, L-20261106T120000Z-red-runner-green-path, L-20261004T150100Z-stray-superseded-test-files, L-20261007T150300Z-hand-typed-frozen-constant, L-20261028T210000Z-crlf-breaks-hash-manifests-on-windows, L-20261122T127000Z-crlf-freeze-manifest-recurrence.
