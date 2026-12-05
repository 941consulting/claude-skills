#!/usr/bin/env bash
# version-info.sh — find the project's version source and whether it changed
# since a given ref.
#
# Usage: version-info.sh [--since <ref>]
# Output:
#   VERSION_SOURCE: <path> | none
#   VERSION_KIND: plain | package.json | Cargo.toml | pyproject.toml
#   VERSION: <current version>
#   VERSION_AT_BASE: <version at ref>       (with --since, when readable)
#   VERSION_CHANGED: yes | no               (with --since)
#
# Detection order: VERSION file, package.json, Cargo.toml, pyproject.toml.
# A file that exists but holds no parseable version is reported as none,
# with a REASON line; nothing is ever created.
set -u

since=""
[ "${1:-}" = "--since" ] && since="${2:-}"

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 1

read_version() { # read_version <kind> <content-on-stdin>
  case "$1" in
    plain) head -n1 | tr -d '[:space:]' ;;
    package.json) grep -m1 -E '^[[:space:]]*"version"[[:space:]]*:' | sed -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/' ;;
    Cargo.toml) awk '/^\[package\]/{p=1;next} /^\[/{p=0} p && /^[[:space:]]*version[[:space:]]*=/{gsub(/.*=[[:space:]]*"|".*/,"");print;exit}' ;;
    pyproject.toml) awk '/^\[(project|tool\.poetry)\]/{p=1;next} /^\[/{p=0} p && /^[[:space:]]*version[[:space:]]*=/{gsub(/.*=[[:space:]]*"|".*/,"");print;exit}' ;;
  esac
}

src=""; kind=""
for cand in VERSION:plain package.json:package.json Cargo.toml:Cargo.toml pyproject.toml:pyproject.toml; do
  f=${cand%%:*}; k=${cand#*:}
  [ -f "$f" ] || continue
  v=$(read_version "$k" <"$f")
  if [ -n "$v" ]; then src=$f; kind=$k; current=$v; break; fi
done

if [ -z "$src" ]; then
  echo "VERSION_SOURCE: none"
  echo "REASON: no VERSION file and no version field in package.json, Cargo.toml or pyproject.toml"
  exit 0
fi

echo "VERSION_SOURCE: $src"
echo "VERSION_KIND: $kind"
echo "VERSION: $current"

if [ -n "$since" ]; then
  old=$(git show "$since:$src" 2>/dev/null | read_version "$kind" || true)
  [ -n "$old" ] && echo "VERSION_AT_BASE: $old"
  if [ "$old" = "$current" ]; then echo "VERSION_CHANGED: no"; else echo "VERSION_CHANGED: yes"; fi
fi
exit 0
