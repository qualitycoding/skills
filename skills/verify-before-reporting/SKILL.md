---
name: verify-before-reporting
description: Use before telling anyone that a change is made, committed, pushed or ready (file edits, status or checkpoint updates, commits, pushes); stop shell chains on the first failure, read the result back, and report only what was checked.
---

# Verify before reporting

## Why this skill exists
A plan was reported READY when nothing had changed. The edit script ran after a `&&` chain whose first command
failed, so the edit never happened; the commit and push came after a `;` and ran anyway; and success was judged
from the push output, not from the files. The checkpoint still said BLOCKED, and the implementing agent found it
first. Each step below closes one of those gaps.

It happened again in the same run, an hour after this skill was written. A pre-push check was written as
`test "$(git rev-parse origin/<branch>)" = <sha> && echo "remote unchanged"` inside a `set -euo pipefail`
script. The ref did not exist locally, so `git rev-parse` echoed its argument, the test failed, nothing was
printed, and `set -e` did not stop the script: the push ran without its precondition. The skill had not been
loaded; it was being followed from memory.

The next day it happened a third way, with the skill loaded and the gate written correctly. The "has `main`
moved?" check and the push were sent as two parallel tool calls in one batch. The check failed (`main` had moved),
but parallel calls all run, so the push went ahead anyway.

## When this applies
Load this file before the first state-changing command of the task, even if you wrote it or used it recently:
following it from memory is how a rule gets skipped.

Any time Claude is about to say that something is done: a file written or edited, a status, checkpoint or
version field changed, a commit made, a branch pushed, a remote record updated, or a plan or release declared
ready. A tool's success message (exit code 0, "Everything up-to-date", "1 file changed") is not evidence that the
intended content is in place.

## 1. Run state-changing commands so that a failure stops them
- Put each state-changing action (edit, commit, push) in its own command, or start a multi-line script with
  `set -euo pipefail`.
- Never follow a `&&` chain with `;`. After any failure in the chain, `;` runs the next command regardless, so a
  failed edit is followed by a successful commit and push of nothing.
- Read every command's exit status and error output before the next action. On any `fatal:`, `error:`,
  `Traceback` or non-zero exit, stop and deal with it; do not carry on to commit or push.
- In a pipeline, a failure on the left is hidden unless `pipefail` is set or `PIPESTATUS` is checked.
- `set -e` does not stop on a failure inside an `&&` or `||` list (except the list's last command), an `if`,
  `while` or `until` condition, or a command negated with `!`. A check written as `check && echo ok` that fails
  prints nothing, and the script carries on.
- A precondition for a state change (the remote is where you expect, the tree is clean, a file says what you
  think) is a hard gate: write it as `if ! check; then echo "precondition failed: ..." >&2; exit 1; fi`, or run it
  as its own command and read its output before running the next one.
- Never send a gate and the command it guards in the same batch of parallel tool calls. Every call in a batch runs,
  whatever the others return, so a failed gate stops nothing. Send the gate on its own, read its result, and only
  then send the guarded command; or put both in one script in which the gate exits non-zero. Parallel calls are
  for independent reads only, never for a read and a write that depends on it.
- Resolve git refs with `git rev-parse --verify --quiet <ref>`. Plain `git rev-parse` on a missing ref echoes the
  argument to stdout and only reports the error on stderr, so a comparison with its output fails silently.

## 2. Read the artefact back, not the tool's message
After writing, open the file itself and check the specific claim you are about to make:
- a status or field: parse it (`python3 -c 'import json; print(json.load(open(p))["status"])'`) or `grep -n`
  the exact expected line;
- a removed item: confirm that it is absent, not only that something new is present;
- derived data (hashes, manifests, indexes): regenerate it, then run the checker that validates it.

## 3. Check every place that records the same state
When one fact is recorded in several files (a status in `state.json`, the plan header and a resume note), list
all of them before editing, change each, and read each back. One file saying READY while another says BLOCKED is
a failure, not partial success.

## 4. Verify the commit
- `git show --stat HEAD` lists exactly the files you meant to change.
- `git show HEAD -- <path>` contains the change you are about to describe.
- "nothing to commit" or an empty diff after an intended edit means the edit did not happen.

## 5. Verify the push on the remote
- Fetch with an explicit refspec, `git fetch origin "+refs/heads/<branch>:refs/remotes/origin/<branch>"`: in a
  clone with no fetch refspec (common in shallow or single-branch clones), `git fetch origin <branch>` updates only
  `FETCH_HEAD` and leaves `origin/<branch>` missing or stale.
- Then `git rev-parse --verify --quiet HEAD` equals `git rev-parse --verify --quiet origin/<branch>`.
- Read the claimed content from the remote ref: `git show origin/<branch>:<path>`.
- `scripts/verify_remote.sh` does both: give it the branch and one or more `path=regex` pairs; it exits non-zero
  if the remote differs from `HEAD` or any pattern is missing.
- If the push was rejected because someone else pushed first, fetch and read their commit before rebasing; then
  repeat steps 2 to 5 on the rebased result.

## 6. Report only what was verified
- State the claim with its evidence: the commit hash, and the line read back from the remote.
- If a check failed or was not run, say so plainly; do not report success. "Pushed" and "the content is
  correct" are separate claims, and each needs its own check.
- If a success report turns out to be wrong, say so as soon as it is known, fix it, verify again, and record a
  lesson where the task has a lessons process (for example the planning protocol's `lessons/`).

## Do not
- Treat a later command's success as proof that an earlier command succeeded.
- Describe the content of a commit from what you intended to write rather than from what `git show` prints.
- Skip the read-back because the change was small or the report is urgent.
- Guard a state change with `check && echo ok`, or with any check whose failure the shell does not stop on.
- Send a state change in the same parallel batch as the check that is meant to allow it.

## Keeping this skill current
Any edit to this skill is pushed to `qualitycoding/skills` (see `publish-skills-to-repo`).
