#!/bin/bash
# Rebuilds the Claude Code setup of the owner's machine from GitHub (see protocols/machine-recovery.md).
# Usage: bootstrap-machine.sh [--no-cron] [--no-settings]
# SKILLS_URL overrides the clone source (used for testing). Needs: git, gh already signed in (`gh auth login`), curl. Safe to run again: it never overwrites existing files.
# It does not touch credentials, memory or project repositories.
set -u
NOCRON=0; NOSETTINGS=0
for a in "$@"; do case "$a" in --no-cron) NOCRON=1 ;; --no-settings) NOSETTINGS=1 ;; *) echo "unknown option $a"; exit 64 ;; esac; done
say() { echo "[bootstrap] $*"; }
fail() { echo "[bootstrap] ERROR: $*" >&2; exit 1; }

for t in git gh flock; do command -v "$t" >/dev/null || fail "$t is not installed"; done
gh auth status >/dev/null 2>&1 || fail "gh is not signed in: run 'gh auth login' (scopes: repo, workflow, read:org, gist), then 'gh auth setup-git'"

REPO=$HOME/skills
if [ -d "$REPO/.git" ]; then say "skills clone exists: $REPO"; git -C "$REPO" pull --ff-only --quiet || say "WARNING: could not fast-forward $REPO"
else git clone --quiet "${SKILLS_URL:-https://github.com/qualitycoding/skills.git}" "$REPO" || fail "clone of qualitycoding/skills failed"; say "cloned skills to $REPO"; fi

mkdir -p "$HOME/.claude/scripts" "$HOME/.claude/logs" "$HOME/.claude/skills"
for f in sync-skills.sh unsaved-work-audit.sh; do
  install -m 755 "$REPO/protocols/scripts/$f" "$HOME/.claude/scripts/$f" && say "installed ~/.claude/scripts/$f"
done
"$HOME/.claude/scripts/sync-skills.sh" --force; rc=$?
[ "$rc" -eq 0 ] || fail "sync-skills.sh exited $rc; read ~/.claude/logs/skills-sync.log"
say "skills linked: $(find "$HOME/.claude/skills" -maxdepth 1 -type l | wc -l)"

if [ "$NOSETTINGS" -eq 0 ]; then
  S=$HOME/.claude/settings.json
  if [ -e "$S" ]; then say "settings.json exists; left unchanged (wanted keys are listed in protocols/machine-recovery.md)"
  else printf '{\n  "theme": "dark",\n  "permissions": {\n    "defaultMode": "auto"\n  }\n}\n' > "$S"; say "wrote $S"; fi
fi

if [ "$NOCRON" -eq 0 ]; then
  if ! command -v crontab >/dev/null; then say "crontab is not installed; skipped the weekly sync schedule"
  elif crontab -l 2>/dev/null | grep -q 'sync-skills.sh'; then say "cron entry exists"
  else
    ( crontab -l 2>/dev/null
      echo '# Skills sync: Wednesdays 16:00 UTC. Cron runs at 16:00 and 17:00 London time; the script only proceeds when it is 16:00 UTC (GMT/BST safe).'
      echo "0 16,17 * * 3 $HOME/.claude/scripts/sync-skills.sh" ) | crontab - && say "installed the weekly cron entry"
  fi
fi
say "done. Next: clone project repositories and sign in to Claude (see protocols/machine-recovery.md)."
