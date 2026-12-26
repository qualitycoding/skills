# Skills

AI skills: folders of instructions, reference material and scripts that teach an AI assistant to do a particular
kind of task well and consistently. Each skill follows the Agent Skills format used by Claude: a `SKILL.md` file
with YAML front matter (a `name` and a `description` that says when to use it), plus any supporting files it
needs.

## Skills

| Skill | What it does |
|---|---|
| [android-first-use-checks](skills/android-first-use-checks) | Android apps: window insets on every screen, production-factory tests for every network method, off-main-thread work on unbounded collections, allowBackup with Keystore data and tolerant payload parsing. |
| [generated-output-surface-tests](skills/generated-output-surface-tests) | Pages and generators whose output is printed, cut or built from: a test per output surface, physical instructions on the output, rendered-text measurement, output-size bounds, resource release on failure and bundled licence notices. |
| [java-code-review](skills/java-code-review) | Opinionated Java code review: immutability with every reference `final`, no `if`/`for`/`while`/`switch` without a justifying comment, SOLID with single responsibility first, functional style with vavr, AssertJ, and near-100% coverage where every test asserts something. Includes a scanner for the mechanical checks. |
| [plan-record-integrity](skills/plan-record-integrity) | Plan and log records: anchored verbatim extraction, unique heading IDs after scripted edits, no placeholder hashes, resolved placeholders checked on the remote, lessons written in the fix commit and resume notes matched to git log, amendments propagated to every plan file and extraction sliced at the section heading. |
| [tsan-unexpected-memory-mapping](skills/tsan-unexpected-memory-mapping) | Fixes ThreadSanitizer's "unexpected memory mapping" startup failure: checks `vm.mmap_rnd_bits` (above 28 on x86_64 breaks TSan) and reruns under `setarch -R`. |
| [timeless-skill-writing](skills/timeless-skill-writing) | Rewrites time-relative wording (newer, recent, current, higher) in skills and runbooks into fixed baselines, explicit version bounds and runtime checks. |
| [mutation-testing-in-ci](skills/mutation-testing-in-ci) | How to run mutation testing in CI: price the job first, three tiers (incremental pull-request runs on changed files, scheduled full run, on-demand dispatch) behind one always-running required check, a score gate computed from the report with post-conditions, runtime control, and working the survivors. Includes a score gate script, an incremental-scope script and a workflow template. |
| [mutation-sharding](skills/mutation-sharding) | Splits an over-budget mutation-testing job into a deterministic per-file or per-module CI matrix with CPU, memory, parallelism and step limits; bounds flaky tool installation to three timed attempts; gates every shard from its report; and makes one aggregate job verify completeness before scoring. Includes a structural matrix workflow. |
| [create-plan](skills/create-plan) | Trigger for the instruction "create a plan": loads `protocols/planning-protocol.md` from this repository, follows it from Phase 0 to the push, and stops without executing plan steps. |
| [publish-skills-to-repo](skills/publish-skills-to-repo) | Standing rule: every skill, instruction or protocol created or modified, including this one, is committed and pushed to this repo. |
| [proper-english](skills/proper-english) | Grammatically correct British English for anything a person will read: -ise/-yse spelling, single quotation marks, complete correlative pairs (neither … nor, either … or), "or" after "no/not", parallel structure, agreement, dangling participles, fewer/less. Sources are British (Oxford and Cambridge dictionaries and grammars, university style guides), each marked read, excerpt or consult; unverified rules are flagged. Evals include acceptable variants that must be left alone. |
| [audio-blind-listening-validation](skills/audio-blind-listening-validation) | Human listening validation for anything that generates audio or audio tooling: seeded blind A/B pairs against reference recordings (onset-preserving cuts, loudness-matched, base64 key), headless-rendered demos, CI evidence bundle on an orphan branch for phone listening, a gate with fixed questions and responses, scoring against chance, and iterating on what the listener heard. Includes a pair builder and a scorer. |
| [learning-exercise-site](skills/learning-exercise-site) | Scored, retryable learning exercises on GitHub Pages (reading, listening, writing, speaking): dated and sourced content with slang/colloquial/idiom labels, 10-item scoring with partial credit, browser speech with a self-assessment fallback, `localStorage` scores with export/import, a data validator and Playwright tests with a fake speech API, hosting preflight, a learner-trial gate and a scheduled append-only content refresh. The `courseware` pathway of the planning protocol. |
| [planning-protocol-addendum-rollout](skills/planning-protocol-addendum-rollout) | Repeatable cross-repository planning upgrades: inventory all branches, audit each repository's protocol baseline, create per-repository addendum plans and a central implementation controller, publish safely, and verify remote artifacts. Includes an artifact contract and structural checker. |
| [generated-skills-finder](skills/generated-skills-finder) | Finds lesson-derived skills on the `generated-skills` branch of the private Lessons repository: shortlists entries from the generated `index/by-trigger.md` and `index/by-topic.md` against the task, fetches the chosen `SKILL.md` runbooks, and applies their Do/Avoid items at task intake. |
| [verify-before-reporting](skills/verify-before-reporting) | Before reporting that anything is changed, committed, pushed or ready: stop shell chains on the first failure (never `&&` followed by `;`), read the artefact back instead of trusting the tool's message, check every file that records the same state, verify the commit with `git show` and the push from the remote ref, and report only what was checked. Includes `verify_remote.sh`, which checks that the remote branch is at `HEAD` and that named files contain (or lack) given patterns. |
| [audio-dsp-verification](skills/audio-dsp-verification) | Rules for audio DSP, synthesis and physical-model work: gain staging asserted through the shipped path, feedback-loop decay per pass with a hostile finiteness sweep, measurement helpers validated on known signals, zero-padded FFT filtering, pitch-tracker checks, attainable loudness thresholds, spikes before frozen tests, oracle validation, filter-corner stability and listening-bundle checks. |
| [ci-gate-must-be-able-to-fail](skills/ci-gate-must-be-able-to-fail) | GitHub Actions workflows and CI gates (tests, mutation score, performance thresholds, secret scanners, lint): every gate must be able to fail, with attention to pipes, `|| true`, `continue-on-error` and committed baselines, plus per-runner results for added commands, rehearsal of scripts and repeated functions with the job's real arguments, and a named endpoint for every CI result read. |
| [claims-need-evidence](skills/claims-need-evidence) | Every number, cause, behaviour, coverage or source claim cites a test, log line or `file:line`, or is marked UNVERIFIED; corroboration needs independent publishers; status summaries come from a requirement-by-requirement table. Also: stated properties are probed at their boundaries, generated documents are reproducible by the command beside them, and causes named from reading are profiled before they enter the records. |
| [tests-must-detect-realistic-defects](skills/tests-must-detect-realistic-defects) | Tests that can fail for realistic defects: golden comparison with a reference implementation, statistical, performance and parity bounds derived from standard errors or measurements and proved by mutation, resume guards that fingerprint everything that fixes the output, and reference runtimes tried through every allowed install route before being written off, checks demonstrated on inputs as close as the real ones, premises measured before long builds, accuracy limits tied to their input class and simulator comparisons that share a starting state. |
| [frozen-test-integrity](skills/frozen-test-integrity) | Writing, freezing, hash-manifesting and running frozen tests (`FROZEN.sha256`, red verification, stubs, expected-value constants), handling a frozen test that fails during implementation, Done-when traces and first-use flow tests, manifests built from tracked files and Done-when tests traced to ancestor steps. |
| [git-push-access-and-credentials](skills/git-push-access-and-credentials) | Pushing to and reading from GitHub: probe push access at intake, never put credentials in commands, read proxy errors instead of retrying with tokens, and plan any PAT use, plus probes for branch deletion, tags and REST pull requests, deepening shallow clones before merge pushes and CI routes for third-party builds. |
| [upstream-claims-need-pinned-citations](skills/upstream-claims-need-pinned-citations) | Porting, importing or forking upstream code: trace every writer of live state, list every name-matching site, and cite `file:line` at a pinned commit for each upstream behaviour or "same settings" claim. |
| [plugin-host-contract](skills/plugin-host-contract) | Audio plug-in export or release: write the host contract (sample rates, IDs, parameter meanings, channel layout, shared state, threading, callback limits) as decisions with a test for each. |
| [boundary-input-validation](skills/boundary-input-validation) | Code that accepts outside values (host, file, text, server request): list NaN, infinities, range, underflow and size at the boundary, write clamps as the negation of the accepted range, and reuse the command-line guards in server operations. |
| [juce-plugin-glue-checks](skills/juce-plugin-glue-checks) | JUCE plugin code: build the glue before delivering it, read helper parameter names (`juce::Decibels`), define user-visible tables once, and trace UI values to the write site before diagnosing. |
| [plan-external-dependency-probe](skills/plan-external-dependency-probe) | Planning that relies on external hosts, services, APIs, platform or package facts or browser model sessions: probe each dependency and record verified or unverified assumptions before dependent steps are frozen. |

## Protocols

Longer operating procedures that an AI agent follows end to end, rather than skills it reaches for on demand.

| Protocol | What it does |
|---|---|
| [planning-protocol](protocols/planning-protocol.md) | The core (v4.1) of hardened planning: research, test-first specification and freeze, a zero-question plan, recursive pre-mortem, and a push to a generation branch for a separate implementing agent. Profiles select the parts that apply (`software`, `math`, `computational`, `publication`); the `audio` flag adds a blind-listening and demo-listening phase; the `courseware` flag adds the learning-exercise pathway (sourced content, frozen scoring, browser tests, learner trial, scheduled content refresh). It states that it builds hobby projects: reference material is chosen redistributable first, and restrictive material may be used only as a linked private reference that is never republished. It learns across tasks: corrections become classified lessons that are ultimately pushed to the `Lessons` repo, findings become knowledge items pushed to the knowledge repo, and both are loaded at the start of later research. At the end of the research rounds, every external source checked is listed with its content and licence as a source-register knowledge item, pushed with the rest. Each agent maintains a concurrency-safe decision-and-rationale journal as immutable project artefacts (Global Rule 17). Change history and review record: [planning-protocol-review](protocols/planning-protocol-review.md). |
| [planning-protocol modules](protocols/modules) | Sections of the planning protocol read only when their condition holds (core Rule 0.7): `math`, `computational`, `figures`, `publication`, `software-ci`, `audio`, `courseware` and `ephemeral`, each versioned separately. |
| [planning-v3.9-addendum-control](protocols/planning-v3.9-addendum-control.md) | Cross-repository controller for upgrading the 33 qualitycoding code repositories it lists to planning protocol v3.9. Includes exact source branches/commits, execution and recovery rules, a resumable JSON status ledger (`protocols/planning-v3.9-addendum-status.json`), and a mechanical verifier (`protocols/v39_addendum_verify.py`). |
| [blind-listening-test-execution-plan](protocols/blind-listening-test-execution-plan.md) | Execution plan for running repeatable blind listening gates in `oildrumkit`, `sitar`, `chinese-strings` and `oildrumkit-vcvrack`, so that a fresh agent can resume from the committed records. Based on the `audio-blind-listening-validation` skill. |
| [oildrumkit-vcvrack-plan](protocols/oildrumkit-vcvrack-plan.md) | Execution plan (protocol v3.3) for fixing known defects in and hardening the Oil Drum Kit VCV Rack 2 module in `oildrumkit-vcvrack`. |
| [machine-recovery](protocols/machine-recovery.md) | Rebuilds the owner's Claude Code setup after the loss of the machine: what is stored where, the weekly unsaved-work audit, ordered recovery steps with a check after each, what cannot be recovered, and three scripts in `protocols/scripts/` (`bootstrap-machine.sh`, `sync-skills.sh`, `unsaved-work-audit.sh`). |
| [lessons-index](skills/lessons-index) | Finds and loads lessons from the generated tag index in the private qualitycoding/Lessons repository: tags the task from the controlled vocabulary, matches `domain:`/`tech:` tags plus `applies:all`, ranks by severity then newest first, skips non-active lessons. Includes the lookup script and the taxonomy reference. |

## Layout

```
protocols/          operating procedures followed end to end
skills/
  <skill-name>/
    SKILL.md        instructions and front matter (required)
    references/     detail loaded only when needed
    scripts/        tools the skill runs
    evals/          example prompts with expected outcomes
```

## Using a skill

- **Claude apps (claude.ai, desktop, mobile):** zip the skill's folder and upload it as a skill in Settings.
  For example: `cd skills && zip -r java-code-review.zip java-code-review`.
- **Claude Code:** copy the skill's folder into `~/.claude/skills/` to use it everywhere, or into a project's
  `.claude/skills/` to share it with that project.

Once installed, the skill is used automatically when a request matches its description, e.g. "review this
Java class".

## The Java review scanner

`java-code-review` includes a heuristic pre-scan the skill runs before reading the code. It can also be run
directly:

```
python skills/java-code-review/scripts/java_review_scan.py path/to/repo [--jacoco target/site/jacoco/jacoco.xml] [--json]
```

It reports leads to confirm by reading the code (assertion-less tests, non-final references, unjustified
control-flow statements, mutable collections and more), plus per-class coverage from a JaCoCo report.

## Licence

[Apache License 2.0](LICENSE)
