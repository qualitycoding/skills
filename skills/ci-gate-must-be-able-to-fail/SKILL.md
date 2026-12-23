---
name: ci-gate-must-be-able-to-fail
description: Use when writing or editing GitHub Actions workflows or CI gates (tests, mutation score, performance thresholds, secret scanners, lint), including steps with pipes, `|| true`, `continue-on-error` or committed baselines.
---

# CI gates must be able to fail

A green job that never evaluated its gate is a silent failure.

## Rules
1. Confirm each gate once by feeding it a failing input, or read the produced number and compare it to the threshold yourself.
2. `|| true`, `continue-on-error`, `--allow-*` flags and "informational" steps do not gate; each needs a stated reason and a separate enforcing step.
3. Any `run:` block with a pipe starts with `set -o pipefail` or uses `shell: bash`; lint for it.
4. Never commit machine-calibrated performance numbers. Key baselines per machine, or compare against a same-run comparator.
5. Never write a literal matching a secret scanner's pattern into a tracked file; assemble planted violations at run time and re-run the full suite after adding a negative control.
6. Pin runner images deliberately (a `windows-2025` image can carry a different Visual Studio than the toolchain expects).
7. Before a check command enters a plan or workflow, run it once on an input that must fail and once on an input that must pass, and commit both outputs. A guard written while everything is red is re-checked on the first green run, with its non-zero output cited. Never carry state between lines of an action's multi-line script.
8. Every job that runs tests asserts the executed-test count is greater than zero; read a red run for counts, not only colours.
9. Job names are unique across workflows. Run the tests inside the deploying workflow itself, and name each expected check-run in the step's Done-when.
10. Report a CI result only with the head SHA it belongs to; poll until a run for that SHA exists and has completed.
11. After the freeze, list every numeric target of the intake block and name for each the test or CI step that fails when it is missed, or the human observation that replaces it and its gate.
12. Check the rollback against the first release separately: when the release adds the deploy mechanism (a Pages workflow), reverting removes it, so the rollback must unpublish instead.
13. For every command added to a step that runs on more than one runner, write its result on each runner (path forms, quoting, exit codes) before committing. Code that runs git on several runners is first run on each, with the failure message showing git's own output; compare commits, not working trees, to check a pinned checkout.
14. When a step reads a variable from `GITHUB_ENV`, find where it is written and on which systems; prefer a variable every system writes.
15. Run a script that a long job calls with exactly the arguments the job passes (relative paths, same working directory) before starting the job, and make a long job upload its expensive intermediate results even when a later stage fails.
16. Run a function called more than once in a workflow at least twice against a local bare repository (new, unchanged, changed) before committing the workflow; a syntax check is not a rehearsal.
17. For every Done-when that reads CI output, name the exact endpoint and the credential it needs, and give an unauthenticated route where no credential is guaranteed.

## Detection
`grep -n '|| true\|continue-on-error\|allow-' .github/workflows/*.yml` has no unexplained hit; a deliberately broken input turns the job red. Each test job log shows a count above 0; the check-run list for the head SHA matches the names in Done-when.

Sources: L-20261029T000000Z-green-ci-gate-never-ran, L-20261031T100000Z-actions-run-steps-have-no-pipefail, L-20261128T014500Z-planted-secret-in-negative-control, L-20261122T123000Z-committed-rtf-baselines-flake, L-20261122T122000Z-windows-2025-carries-vs2026, L-20261204T210100Z-plan-checks-that-cannot-fail, L-20261130T175845Z-ci-guard-written-inline-never-run-against-a-pass, L-20261130T203007Z-protocol-show-a-guard-passing-as-well-as-failing, L-20261130T165505Z-test-sources-one-directory-off-ci-green-with-no-tests, L-20261204T210600Z-release-checks-did-not-prove-what-they-named, L-20261203T101700Z-ci-run-must-be-matched-to-the-head-sha, L-20261130T165503Z-intake-performance-targets-without-a-gate, L-20261204T210700Z-first-release-revert-removes-the-deploy-workflow, L-20261210T214000Z-amendment-introduced-windows-regression, L-20261216T200000Z-windows-git-status-of-a-fresh-sdk-clone-is-not-clean, L-20261211T182900Z-ci-variable-set-on-one-os-only, L-20261217T001500Z-test-scripts-with-the-relative-paths-the-ci-run-uses, L-20261217T123000Z-rehearse-the-publish-job-with-two-branches-before-the-first-run, L-20261210T211000Z-ci-result-reading-not-designed.
