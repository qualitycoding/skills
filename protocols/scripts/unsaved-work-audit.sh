#!/bin/bash
# Lists git repositories on this machine whose work exists only on this disk: uncommitted or untracked files, and
# commits on any local branch that no remote-tracking ref contains. Usage: unsaved-work-audit.sh [--all] [--fetch] [root...]
#   --all    include repositories whose origin is not github.com/qualitycoding (default: own repositories only)
#   --fetch  run `git fetch origin` first, so remote-tracking refs are up to date (needs network)
# Default roots: $HOME and $HOME/projects, to depth 3. Exit status: 0 nothing unsaved, 1 something unsaved.
set -u
ALL=0; FETCH=0; ROOTS=()
for a in "$@"; do case "$a" in --all) ALL=1 ;; --fetch) FETCH=1 ;; *) ROOTS+=("$a") ;; esac; done
[ ${#ROOTS[@]} -gt 0 ] || ROOTS=("$HOME" "$HOME/projects")
found=0
while IFS= read -r gitdir; do
  d=${gitdir%/.git}
  origin=$(git -C "$d" remote get-url origin 2>/dev/null || echo "")
  if [ "$ALL" -eq 0 ]; then case "$origin" in *github.com/qualitycoding/*|*github.com:qualitycoding/*) ;; *) continue ;; esac; fi
  [ "$FETCH" -eq 1 ] && git -C "$d" fetch -q origin 2>/dev/null
  dirty=$(git -C "$d" status --porcelain 2>/dev/null | wc -l)
  unpushed=$(git -C "$d" rev-list --count --branches --not --remotes -- 2>/dev/null || echo "?")
  [ -n "$origin" ] || unpushed="no remote"
  if [ "$dirty" != 0 ] || { [ "$unpushed" != 0 ] && [ "$unpushed" != "?" ]; }; then
    found=1
    echo "$d | branch=$(git -C "$d" branch --show-current) | uncommitted/untracked files: $dirty | commits on no remote ref: $unpushed | origin: ${origin:-none}"
  fi
done < <(for r in "${ROOTS[@]}"; do find "$r" -maxdepth 3 -name .git \( -type d -o -type f \) -not -path '*/.nvm/*' -not -path '*/.cache/*' -not -path '*/node_modules/*' 2>/dev/null; done | sort -u)
[ "$found" -eq 0 ] && echo "nothing unsaved in: ${ROOTS[*]}"
exit "$found"
