#!/usr/bin/env bash
# detect-base.sh — detect the git hosting platform, the base branch and the
# merge-base the doc skills diff against.
#
# Output (one KEY: value per line):
#   PLATFORM: github | gitlab | unknown
#   BASE: <branch>
#   CURRENT_BRANCH: <branch or "(detached)">
#   ON_BASE: yes | no
#   DIFF_BASE: <sha>            (absent when no merge-base can be found)
#
# Only git is required. gh / glab / jq / python3 are used when present.
set -u

git rev-parse --git-dir >/dev/null 2>&1 || { echo "ERROR: not inside a git repository" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

json_field() { # json_field <field> < json
  if have jq; then jq -r --arg f "$1" '.[$f] // empty' 2>/dev/null
  elif have python3; then python3 -c 'import json,sys; print(json.load(sys.stdin).get(sys.argv[1]) or "")' "$1" 2>/dev/null
  else cat >/dev/null; fi
}

url=$(git remote get-url origin 2>/dev/null || true)
platform=unknown
case "$url" in
  *github.com*) platform=github ;;
  *gitlab*) platform=gitlab ;;
esac
if [ "$platform" = unknown ]; then
  if have gh && gh auth status >/dev/null 2>&1; then platform=github
  elif have glab && glab auth status >/dev/null 2>&1; then platform=gitlab
  fi
fi

base=""
if [ "$platform" = github ] && have gh; then
  base=$(gh pr view --json baseRefName -q .baseRefName 2>/dev/null || true)
  [ -n "$base" ] || base=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null || true)
elif [ "$platform" = gitlab ] && have glab; then
  base=$(glab mr view -F json 2>/dev/null | json_field target_branch || true)
  [ -n "$base" ] || base=$(glab repo view -F json 2>/dev/null | json_field default_branch || true)
fi
if [ -z "$base" ]; then
  base=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's|refs/remotes/origin/||' || true)
fi
if [ -z "$base" ]; then
  if git rev-parse --verify -q origin/main >/dev/null; then base=main
  elif git rev-parse --verify -q origin/master >/dev/null; then base=master
  elif git rev-parse --verify -q main >/dev/null; then base=main
  elif git rev-parse --verify -q master >/dev/null; then base=master
  else base=main
  fi
fi

current=$(git symbolic-ref --short -q HEAD 2>/dev/null || echo "(detached)")
on_base=no
[ "$current" = "$base" ] && on_base=yes

diff_base=$(git merge-base "origin/$base" HEAD 2>/dev/null || git merge-base "$base" HEAD 2>/dev/null || true)

echo "PLATFORM: $platform"
echo "BASE: $base"
echo "CURRENT_BRANCH: $current"
echo "ON_BASE: $on_base"
[ -n "$diff_base" ] && echo "DIFF_BASE: $diff_base"
exit 0
