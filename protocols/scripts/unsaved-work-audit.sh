#!/bin/bash
# Lists git repositories on this machine whose work exists only on this disk: uncommitted or untracked files, and local
# branches whose commits the remote does not hold. Usage: unsaved-work-audit.sh [--all] [--offline] [root...]
#   --all      include repositories whose origin is not github.com/qualitycoding (default: own repositories only)
#   --offline  do not contact the remote; compare with the remote-tracking refs instead. Many clones track a single
#              branch, so those refs can be absent or out of date for the other branches: expect false alarms.
# By default each local branch is compared with the branch of the same name on the remote (`git ls-remote`), because
# remote-tracking refs are not reliable. A branch is saved when the remote tip equals the local tip, or the local tip is
# an ancestor of the remote tip. When the remote tip is not on this disk, the script fetches that one branch tip (it adds
# objects and FETCH_HEAD only; no branch or tracking ref moves). Default roots: $HOME and $HOME/projects, to depth 3.
# Exit status: 0 nothing unsaved, 1 something unsaved or a remote could not be read.
set -u
ALL=0; OFFLINE=0; ROOTS=()
for a in "$@"; do case "$a" in --all) ALL=1 ;; --offline) OFFLINE=1 ;; *) ROOTS+=("$a") ;; esac; done
[ ${#ROOTS[@]} -gt 0 ] || ROOTS=("$HOME" "$HOME/projects")
export GIT_TERMINAL_PROMPT=0
found=0

branches_unsaved() { # prints "branch:count" for each local branch the remote does not hold
  local d=$1 b sha rsha n
  if [ "$OFFLINE" -eq 1 ]; then
    for b in $(git -C "$d" for-each-ref --format='%(refname:short)' refs/heads); do
      n=$(git -C "$d" rev-list --count "refs/heads/$b" --not --remotes -- 2>/dev/null); [ "${n:-0}" != 0 ] && echo "$b:$n"
    done; return
  fi
  local heads; heads=$(timeout 60 git -C "$d" ls-remote --heads origin 2>/dev/null) || { echo "?:remote unreadable"; return; }
  for b in $(git -C "$d" for-each-ref --format='%(refname:short)' refs/heads); do
    sha=$(git -C "$d" rev-parse "refs/heads/$b")
    rsha=$(echo "$heads" | awk -v r="refs/heads/$b" '$2==r {print $1}')
    if [ -z "$rsha" ]; then
      # A branch with no remote counterpart is unsaved only if some of its commits are in no remote-tracking ref.
      n=$(git -C "$d" rev-list --count "refs/heads/$b" --not --remotes -- 2>/dev/null)
      [ "${n:-?}" = 0 ] || echo "$b:not on remote${n:+ ($n commit(s) not in any remote-tracking ref)}"
    elif [ "$rsha" = "$sha" ]; then :
    elif { git -C "$d" cat-file -e "$rsha^{commit}" 2>/dev/null || timeout 120 git -C "$d" fetch -q origin "refs/heads/$b" 2>/dev/null; } \
         && git -C "$d" cat-file -e "$rsha^{commit}" 2>/dev/null && git -C "$d" merge-base --is-ancestor "$sha" "$rsha"; then :
    elif git -C "$d" cat-file -e "$rsha^{commit}" 2>/dev/null; then
      echo "$b:$(git -C "$d" rev-list --count "$sha" --not "$rsha" --) commit(s) the remote branch lacks"
    else
      echo "$b:differs from the remote branch (remote tip not fetched; fetch the branch, then compare)"
    fi
  done
}

while IFS= read -r gitdir; do
  d=${gitdir%/.git}
  origin=$(git -C "$d" remote get-url origin 2>/dev/null || echo "")
  if [ "$ALL" -eq 0 ]; then case "$origin" in *github.com/qualitycoding/*|*github.com:qualitycoding/*) ;; *) continue ;; esac; fi
  dirty=$(git -C "$d" status --porcelain 2>/dev/null | wc -l)
  if [ -n "$origin" ]; then unsaved=$(branches_unsaved "$d" | paste -sd';' - | sed 's/;/; /g'); else unsaved="no remote"; fi
  if [ "$dirty" != 0 ] || [ -n "$unsaved" ]; then
    found=1
    echo "$d | branch=$(git -C "$d" branch --show-current) | uncommitted/untracked files: $dirty | unsaved branches: ${unsaved:-none} | origin: ${origin:-none}"
  fi
done < <(for r in "${ROOTS[@]}"; do find "$r" -maxdepth 3 -name .git \( -type d -o -type f \) -not -path '*/.nvm/*' -not -path '*/.cache/*' -not -path '*/node_modules/*' 2>/dev/null; done | sort -u)
[ "$found" -eq 0 ] && echo "nothing unsaved in: ${ROOTS[*]}"
exit "$found"
