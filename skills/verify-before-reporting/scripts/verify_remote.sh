#!/usr/bin/env bash
# Verify that a pushed branch matches the local HEAD and that each named file on the
# remote contains the expected content.
#
# Usage: verify_remote.sh <branch> <path>=<extended-regex> [<path>=<extended-regex> ...]
#        Prefix a pattern with ! to require that it is absent: <path>=!<extended-regex>
# Example:
#   verify_remote.sh gen-x '.checkpoints/state.json="status": "READY' \
#                          '.checkpoints/state.json=!BLOCKED' 'plan/PLAN.md=^\*\*Status: READY'
# Exit status: 0 when every check passes; 1 when any check fails; 2 on a usage error.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "usage: $0 <branch> <path>=<regex> [...]" >&2
  exit 2
fi

branch=$1
shift
remote=${VERIFY_REMOTE:-origin}
failures=0

# An explicit refspec, so that remote/branch exists even in a clone with no fetch refspec.
git fetch --quiet "$remote" "+refs/heads/$branch:refs/remotes/$remote/$branch"
local_head=$(git rev-parse --verify --quiet HEAD) || { echo "FAIL no local HEAD"; exit 1; }
remote_head=$(git rev-parse --verify --quiet "$remote/$branch") || { echo "FAIL $remote/$branch not found after fetch"; exit 1; }
if [ "$local_head" = "$remote_head" ]; then
  echo "OK   $remote/$branch is at HEAD ($local_head)"
else
  echo "FAIL $remote/$branch is $remote_head but HEAD is $local_head"
  failures=$((failures + 1))
fi

for check in "$@"; do
  case $check in
    *=*) ;;
    *) echo "usage error: '$check' is not <path>=<regex>" >&2; exit 2 ;;
  esac
  path=${check%%=*}
  pattern=${check#*=}
  negate=0
  case $pattern in
    !*) negate=1; pattern=${pattern#!} ;;
  esac
  if ! content=$(git show "$remote/$branch:$path" 2>/dev/null); then
    echo "FAIL $path is not on $remote/$branch"
    failures=$((failures + 1))
    continue
  fi
  if printf '%s\n' "$content" | grep -Eq -- "$pattern"; then
    found=1
  else
    found=0
  fi
  if [ "$negate" -eq 0 ] && [ "$found" -eq 1 ]; then
    echo "OK   $path: $(printf '%s\n' "$content" | grep -Em1 -- "$pattern")"
  elif [ "$negate" -eq 1 ] && [ "$found" -eq 0 ]; then
    echo "OK   $path: no match for /$pattern/"
  elif [ "$negate" -eq 0 ]; then
    echo "FAIL $path: no match for /$pattern/"
    failures=$((failures + 1))
  else
    echo "FAIL $path: unexpected match: $(printf '%s\n' "$content" | grep -Em1 -- "$pattern")"
    failures=$((failures + 1))
  fi
done

if [ "$failures" -eq 0 ]; then
  echo "All checks passed."
  exit 0
fi
echo "$failures check(s) failed: do not report success."
exit 1
