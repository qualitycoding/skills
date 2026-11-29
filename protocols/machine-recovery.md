# Machine recovery protocol

How to rebuild the owner's Claude Code setup after the loss of the machine or its disk. It covers what is stored where, what to check before a loss, the recovery steps in order, and what cannot be recovered. Facts about the machine were verified on 2026-11-29: Linux, user `claude`, home `/home/claude`, hostname `claude-the-butler`.

Use this protocol when the machine is replaced, the disk is wiped or corrupted, or `~/.claude` is lost. Follow the steps in order and run the check after each one. If a check fails, stop and say which one failed, as `verify-before-reporting` requires.

## 1. What is stored where

| Item | Location on the machine | Source of truth | After a total loss |
|---|---|---|---|
| Skills (21 on 2026-11-29) | `~/skills` (git clone), symlinked into `~/.claude/skills/<name>` | `github.com/qualitycoding/skills` | Recovered by the bootstrap script |
| Weekly skills sync | `~/.claude/scripts/sync-skills.sh` and one `crontab` entry | `protocols/scripts/` in the skills repository | Recovered by the bootstrap script |
| Unsaved-work audit | `~/.claude/scripts/unsaved-work-audit.sh` | `protocols/scripts/` in the skills repository | Recovered by the bootstrap script |
| Settings | `~/.claude/settings.json` | This file, section 3 step 6 | Rewritten by the bootstrap script when absent |
| Skills and plugins synced from the Claude account | `~/.claude/skills/synced`, `~/.claude/plugins/synced` | The claude.ai account | Return after signing in to Claude |
| Project repositories (50 under `qualitycoding` on 2026-11-29) | `~/projects/<name>` | `github.com/qualitycoding/<name>` | Cloned again, but only what was pushed |
| Lessons and knowledge | `qualitycoding/Lessons` and `qualitycoding/knowledge` (private) | GitHub | Cloned again |
| GitHub sign-in | `gh` keyring token, scopes `repo`, `workflow`, `read:org`, `gist` | GitHub account | Sign in again; the token cannot be restored |
| Claude sign-in | `~/.claude/.credentials.json` | Claude account | Sign in again |
| SSH keys | `~/.ssh` | None | Generate new keys and add them on GitHub if SSH is used |
| Actions secrets and variables of each repository | GitHub repository settings | GitHub | Survive a machine loss. For `daily-listening`: secret `DISCOGS_TOKEN`; variables `DISCOGS_USERNAME` and `DEPLOY_ENABLED` |
| Agent memory | `~/.claude/projects/<project>/memory/*.md` | None | **Lost** (section 4) |
| Session transcripts and prompt history | `~/.claude/projects/`, `~/.claude/history.jsonl` | None | **Lost** (section 4) |
| Uncommitted files and commits on no remote | Any repository | None | **Lost**; find them before a loss with the audit (section 2) |
| Scratch installs (a pinned Node, Playwright) | Session scratchpad directories under `/tmp` | The pin in each project | Disposable; reinstall from the project's pin |

## 2. Before a loss: routine checks

Run the audit weekly, and before any operation that could destroy a disk (reinstall, resize, hardware change):

```bash
~/.claude/scripts/unsaved-work-audit.sh
```

It lists each `qualitycoding` repository under `~` and `~/projects` that has uncommitted or untracked files, or a local branch that the remote does not hold. It asks the remote directly (`git ls-remote`) and compares each local branch with the branch of the same name, fetching that one branch tip when it is not on disk. Do not rely on remote-tracking refs: many clones track a single branch, so the refs for every other branch are absent or out of date. Exit status 1 means something exists only on this disk, or a remote could not be read. `--all` includes third-party clones. `--offline` compares with the remote-tracking refs instead and gives false alarms on single-branch clones.

For every line it prints, decide one of: commit and push, push the branch, move the file out of the repository, or accept the loss and say so. Untracked files can be deliberate (for example, answer keys of a blind listening test that must not be published), so never commit them to make the report quiet. Ask the owner.

Keep these three habits:

1. Push each skill, protocol or runbook as soon as it is written (`publish-skills-to-repo`).
2. Never put a credential, token or private key in a repository, a memory file or a command line.
3. Re-run this protocol's checks (section 5) after any change to the setup, and update this file in the same commit (section 7).

## 3. Recovery procedure

Each step ends with a check. Do not continue past a failed check.

1. **Operating system and tools.** Install `git`, `gh`, `curl`, `cron`, `python3` and `flock` (package `util-linux`) with the system package manager. Install Claude Code by the instructions at `https://code.claude.com/docs`. Install `nvm` from its project page.
   Check: `git --version && gh --version && python3 --version && command -v flock crontab` prints a version for each tool and two paths.
2. **GitHub sign-in.** Run `gh auth login --scopes repo,workflow,read:org,gist`, then `gh auth setup-git`. Set the commit identity: `git config --global user.name "<owner name>"` and `git config --global user.email "<owner e-mail>"`. (On 2026-11-29 the machine had no global identity and sessions set one per repository.)
   Check: `gh auth status` shows the account `qualitycoding` and the four scopes; `gh api user --jq .login` prints `qualitycoding`.
3. **Claude sign-in.** Start `claude` and sign in with the Claude account. Skills and plugins that the account syncs reappear under `~/.claude/skills/synced` and `~/.claude/plugins/synced` after some minutes.
   Check: `ls ~/.claude/skills/synced` lists a bucket directory.
4. **Bootstrap.** Clone the skills repository and run the script. It clones nothing else, overwrites nothing that exists, and is safe to run again:
   ```bash
   git clone https://github.com/qualitycoding/skills.git ~/skills
   bash ~/skills/protocols/scripts/bootstrap-machine.sh
   ```
   It installs the two scripts into `~/.claude/scripts`, links every skill into `~/.claude/skills`, writes `~/.claude/settings.json` when absent, and adds the weekly cron entry. Options: `--no-cron`, `--no-settings`.
   Check: the script ends with `done.`, and `find ~/.claude/skills -maxdepth 1 -type l | wc -l` prints the number of skill folders under `~/skills/skills`.
5. **Weekly sync.** The cron entry is `0 16,17 * * 3 ~/.claude/scripts/sync-skills.sh`. The machine runs on London time, so cron fires at 16:00 and 17:00 local time, and the script proceeds only when it is 16:00 UTC. Pass `--force` to run it at once. It writes `~/.claude/logs/skills-sync.log`.
   Check: `crontab -l | grep sync-skills` prints the entry; `~/.claude/scripts/sync-skills.sh --force; tail -1 ~/.claude/logs/skills-sync.log` ends with `up to date`.
6. **Settings.** If `~/.claude/settings.json` already existed, the bootstrap left it alone. The owner's intended content (set 2026-11-29) is the theme `dark` and `permissions.defaultMode` set to `auto`:
   ```json
   {
     "theme": "dark",
     "permissions": { "defaultMode": "auto" }
   }
   ```
   Merge these keys into the existing file; do not replace it. Check that the file parses: `python3 -c "import json,os; json.load(open(os.path.expanduser('~/.claude/settings.json')))"`.
7. **Project repositories.** Clone the repositories the owner wants. To clone every `qualitycoding` repository that is absent:
   ```bash
   mkdir -p ~/projects && cd ~/projects
   gh repo list qualitycoding --limit 200 --json name --jq '.[].name' | while read -r r; do [ -d "$r" ] || gh repo clone "qualitycoding/$r"; done
   ```
   A clone checks out the default branch, which for many repositories is a `gen-…` planning branch. Check out the branch a task needs by name.
   Check: `ls ~/projects | wc -l` matches the number the owner expects.
8. **Project secrets and tools.** Secrets live in GitHub, not on the machine.
   - `daily-listening`: confirm the names with `gh secret list --repo qualitycoding/daily-listening` and `gh variable list --repo qualitycoding/daily-listening` (names only). If the repository was recreated, create `DISCOGS_TOKEN` (a Discogs personal access token from the Discogs developer settings) as an Actions secret and `DISCOGS_USERNAME` and `DEPLOY_ENABLED` as repository variables, in the repository settings. Never paste a token into a chat, a file or a command line.
   - Tools pinned by a project are installed from that project's pin. `daily-listening` pins Node 22.23.5 in `package.json`: `nvm install 22.23.5 && nvm use 22.23.5`.
9. **Agent memory.** Memory files are lost with the disk (section 4). Recreate only what the owner asks for.

## 4. What cannot be recovered

- Agent memory files, session transcripts and the prompt history have no copy outside the machine as of 2026-11-29.
- Uncommitted work and commits that no remote holds.
- The GitHub token, the Claude sign-in and SSH keys. They are replaced, not restored.
- Any GitHub repository that was deleted. A local clone is then the only copy: do not delete local clones of a deleted repository, and run `git clone --mirror` of each into a separate location.

Options the owner can choose to shrink this list (none is set up; each needs the owner's decision before anything is created or pushed):

1. A private repository, for example `qualitycoding/claude-memory`, holding a weekly copy of `~/.claude/projects/*/memory` and `~/.claude/settings.json`. It must never hold credentials or transcripts.
2. A weekly archive of `~/.claude/projects` (the transcripts) to storage outside the machine.
3. A periodic `git clone --mirror` of every `qualitycoding` repository to a disk that is not the machine's own.

## 5. Verification checklist after a recovery

| Check | Command | Expected |
|---|---|---|
| GitHub access | `gh auth status` | account `qualitycoding`, scopes include `repo` and `workflow` |
| Skills | `git -C ~/skills status -sb` | `## main...origin/main`, no changes |
| Skill links | `find ~/.claude/skills -maxdepth 1 -type l \| wc -l` | equals `ls ~/skills/skills \| wc -l` |
| Schedule | `crontab -l \| grep -c sync-skills` | `1` |
| Settings | the JSON parse check in step 6 | no error |
| Unsaved work | `~/.claude/scripts/unsaved-work-audit.sh` | exit 0 on a restored machine |
| Daily job | `gh run list --repo qualitycoding/daily-listening --workflow daily.yml --limit 1 --json conclusion --jq '.[0].conclusion'` | `success` |
| Project tests | in `~/projects/daily-listening` on `main` with Node 22.23.5: `node --test "tests/*.test.mjs"` | `# fail 0` |

## 6. Rules

- Never write a credential into this protocol, a script or a repository. Name the secret and where it is set.
- Never force-push to recover, and never run the bootstrap over files you have not looked at: it skips what exists, and says so in the log.
- Never delete a local clone to "clean up" before the audit reports nothing unsaved.
- Report only what the checks showed.

## 7. Maintaining this protocol

Update this file, and the scripts under `protocols/scripts/`, in the same commit as any change to the setup: a new scheduled job, a new location for skills, a different sign-in, a new secret. Date each fact you add with the day it was verified. The scripts are tested by running them against a temporary home directory with a stub `gh` and `crontab` (set `HOME`, `PATH` and `SKILLS_URL` for the bootstrap), never against the real home.
