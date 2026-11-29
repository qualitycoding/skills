#!/bin/bash
# Copies skills that were added or changed upstream from github.com/qualitycoding/skills to local disk.
# Scheduled by cron on Wednesdays: cron fires at 16:00 and 17:00 London time, and this script only proceeds when it is
# 16:00 UTC, so the job stays at 16:00 UTC through the GMT/BST change. Pass --force to run at once.
# Skills live in one git clone (SKILLS_REPO) and are symlinked into SKILLS_LINK_DIR, so one pull updates every session.
# Installed by protocols/scripts/bootstrap-machine.sh to ~/.claude/scripts/sync-skills.sh.
set -u
export GIT_TERMINAL_PROMPT=0 PATH=/usr/local/bin:/usr/bin:/bin
REPO=${SKILLS_REPO:-$HOME/skills}
LINKDIR=${SKILLS_LINK_DIR:-$HOME/.claude/skills}
LOG=${SKILLS_SYNC_LOG:-$HOME/.claude/logs/skills-sync.log}
mkdir -p "$(dirname "$LOG")" "$LINKDIR"
log() { echo "$(date -u +%FT%TZ) $*" >> "$LOG"; }

if [ "${1:-}" != "--force" ] && [ "$(date -u +%H)" != "16" ]; then exit 0; fi

exec 9>"$(dirname "$LOG")/.skills-sync.lock"
flock -n 9 || { log "another sync is running; skipped"; exit 0; }

[ -d "$REPO/.git" ] || { log "ERROR: $REPO is not a git clone"; exit 1; }
timeout 180 git -C "$REPO" fetch --quiet origin 2>>"$LOG" || { log "ERROR: git fetch failed; nothing changed"; exit 1; }

upstream=$(git -C "$REPO" rev-parse --abbrev-ref '@{u}' 2>/dev/null) || { log "ERROR: no upstream branch"; exit 1; }
before=$(git -C "$REPO" rev-parse HEAD)
ahead=$(git -C "$REPO" rev-list --count "$upstream"..HEAD)
behind=$(git -C "$REPO" rev-list --count HEAD.."$upstream")

if [ "$behind" -gt 0 ]; then
  if out=$(git -C "$REPO" merge --ff-only --quiet "$upstream" 2>&1); then
    changed=$(git -C "$REPO" diff --name-only "$before" HEAD -- skills | cut -d/ -f2 | sort -u | tr '\n' ' ')
    log "updated $behind commit(s); changed skills: ${changed:-none}"
  else
    log "NOT updated: cannot fast-forward ($ahead local commit(s) ahead, $behind behind; local changes or a diverged history need a person): $(echo "$out" | head -c 300)"
    exit 2
  fi
else
  log "up to date at $(git -C "$REPO" rev-parse --short HEAD) ($ahead local commit(s) not pushed)"
fi

# Link every skill folder that has no link; never overwrite something that is not our symlink.
for d in "$REPO"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  n=$(basename "$d"); link="$LINKDIR/$n"
  if [ -L "$link" ]; then continue
  elif [ -e "$link" ]; then log "SKIPPED $n: $link exists and is not a symlink"
  else ln -s "${d%/}" "$link" && log "linked skill $n (added upstream)"
  fi
done
# Remove links to skills that were deleted upstream.
for link in "$LINKDIR"/*; do
  [ -L "$link" ] || continue
  t=$(readlink "$link")
  case "$t" in "$REPO"/skills/*) [ -e "$t" ] || { rm "$link"; log "removed link to deleted skill $(basename "$link")"; } ;; esac
done
exit 0
