---
name: upstream-claims-need-pinned-citations
description: Use when planning or deciding the scope of a port, import, fork or wrapper of upstream code, or when a decision says one component behaves "the same as" another, a name or matching rule is changed, or a step relies on an upstream project's CI, defaults or generated code.
---

# Upstream claims need pinned citations

Scope decisions made from one file, a README or memory were wrong in five lessons (three Critical or High), each found only after build work had started.

## Rules
1. Before deciding what a port must contain, trace every call and every array the main function reads back to the code that writes it at run time. The decision lists each writer by name.
2. Before changing how a name is formed, grep for every comparison against that name (equality, prefix, group, case-insensitive) and list each site in the decision or the upstream-changes file.
3. Write every "X uses the same settings as Y" statement with two `file:line` citations at the pinned commit, one where X reads its settings and one where Y does.
4. Every step that depends on upstream behaviour (CI scope, defaults, triggers, generated output) cites the upstream `file:line` at the pinned SHA in the step or its decision.
5. Before planning an import, list every upstream file that a frozen test, a CI trigger or a publishing path would touch (every `.github/` file included) and decide the fate of each in the import step.

## Detection
- Each "same settings" or upstream-behaviour statement in `DECISIONS.md` or `PLAN.md` carries a `file:line` at a pinned SHA.
- `grep -rn "<name or group pattern>"` over the upstream source has every hit listed in the decision.
- The import step names every upstream `.github` file with its fate.

Sources: L-20261210T194600Z-engine-scope-read-from-one-file, L-20261210T194700Z-control-matching-rules-not-traced, L-20261211T091500Z-preview-defaults-not-read, L-20261211T120100Z-upstream-ci-scope-assumed, L-20261210T211200Z-imported-upstream-files-not-audited.
