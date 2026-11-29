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

## Detection
`grep -n '|| true\|continue-on-error\|allow-' .github/workflows/*.yml` has no unexplained hit; a deliberately broken input turns the job red.

Sources: L-20261029T000000Z-green-ci-gate-never-ran, L-20261031T100000Z-actions-run-steps-have-no-pipefail, L-20261128T014500Z-planted-secret-in-negative-control, L-20261122T123000Z-committed-rtf-baselines-flake, L-20261122T122000Z-windows-2025-carries-vs2026.
