---
name: plan-external-dependency-probe
description: Use when planning or freezing a plan that relies on external hosts, third-party services or APIs (access tiers, quotas, schedules), platform or package facts, or model sessions in the browser, before steps that depend on them are frozen.
---

# Plan external dependency probe

1. Probe every external host a step, test or gate names from the sandbox; record the dated result in `plan/ENVIRONMENT.md` and re-plan dependent steps before freezing.
2. For each external service read the current access policy first: account type, cost, quota tier, what a lapse does, which endpoints the tier allows. Record each as verified or unverified in assumptions; ask the owner for answers only they know.
3. Before fixing a schedule compute items to write, cost per item, daily budget and days to drain the backlog; record it in the decision and test the budget.
4. Before a step relies on a package API, artifact size or browser API, open the published package or MDN page in the same run and record file and locator; state worker-scope availability.
5. For large ONNX Runtime Web models (>100 MB) spike session creation with default options and `graphOptimizationLevel: 'disabled'` and record memory.
6. Label every sandbox fact in the plan "planning sandbox only". Each step that depends on one carries a written fallback (install from the registry, bundled browser, pip install), and the first environment step compares its probe with the planning record and logs differences instead of halting when a fallback exists.
7. Run the registry lookup first and paste package versions from its committed output; never type a version into a plan file before the lookup output exists. Each `==` pin appears verbatim in a lookup output under `research/spikes/`.

Detection: every host named in `plan/PLAN.md` has a probe row; every verified claim has a file, line or page locator.

Sources: L-20261009T193601Z-plan-assumed-hosts-reachable, L-20261107T201001Z-provider-access-rules-were-not-checked-until-round-six-so-the-plan-dep, L-20261107T213402Z-quota-and-cadence-arithmetic-was-not-done-before-choosing-a-weekly-job, L-20261009T191100Z-supplied-plan-stated-package-and-browser-facts-its-own-sources-contradicted, L-20261009T191000Z-ort-web-session-defaults-never-loaded-the-real-model-until-spike, L-20261204T233500Z-implementation-sandbox-differed-from-planning-sandbox, L-20261204T234600Z-protocol-sandbox-facts-and-s000-fallbacks, L-20261210T185000Z-package-pins-typed-from-memory.
