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
8. For every test named in a step's Done-when, trace each production symbol it calls to the step that implements it; that step is the named step or one of its dependencies. A mid-plan step's check names tests (a per-test result), never a whole job.
9. Before stating that a frozen test survives an amendment, grep every hashed test file for each constant, count and identifier the amendment changes (including derived counts and literal tool output such as `Ran 30 tests`), classify every hit, and run the oracle on each affected test's exact configuration.
10. Quote, for every assertion in a frozen test, the DECISIONS sentence that requires it; a passing prototype does not show the decisions are complete.
11. For software with a user interface and an external service, list the first-use flow step by step, give each external call a test through the production client configuration, and write the test before relying on a manual smoke test for any path every first-time user takes.
12. Run a new test once against correct code and read every failure; a failure there is a test defect until shown otherwise. A test that passes against the stub is shown to exercise production code or rewritten before the freeze.
13. Build hash manifests from `git ls-files` (tracked files only), never from `find` over a directory a tool has run in (`grep -c pycache <manifest>` prints 0).
14. For any Done-when that names "all tests except X", compute the set of owning steps from TRACEABILITY.md and check that each is an ancestor of the step.

## Detection
- `git diff <plan-commit>..HEAD -- tests/` shows only include/namespace hunks; the implementer has no commit touching the manifest.
- `sha256sum -c` passes- Each Done-when test maps to an owning step in a committed trace table.
- `sha256sum -c` passes in the Windows job.

Sources: L-20261105T220000Z-frozen-tests-must-fail-against-stubs, L-20261009T160100Z-frozen-test-edited-and-hash-manifest-regenerated-by-implementer, L-20261004T162212Z-unsatisfiable-frozen-assertions, L-20261106T120000Z-red-runner-green-path, L-20261004T150100Z-stray-superseded-test-files, L-20261007T150300Z-hand-typed-frozen-constant, L-20261028T210000Z-crlf-breaks-hash-manifests-on-windows, L-20261122T127000Z-crlf-freeze-manifest-recurrence, L-20261130T172523Z-done-when-tests-need-later-steps-stubs, L-20261130T203006Z-protocol-trace-done-when-tests-to-owning-steps, L-20261119T130000Z-test-validity-asserted-before-prediction, L-20261204T210200Z-decisions-did-not-state-what-the-frozen-tests-assert, L-20261130T203002Z-accepted-untested-path-was-the-first-use-flow, L-20261130T203008Z-protocol-frozen-suite-covers-the-first-use-flow, L-20261204T220300Z-new-test-written-with-an-unchecked-helper, L-20261130T165501Z-frozen-test-passed-on-stub-tested-a-fake, L-20261210T211100Z-manifest-hashed-bytecode, L-20261210T215000Z-review-step-missing-test-owner-dependency.
