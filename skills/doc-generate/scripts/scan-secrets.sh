#!/usr/bin/env bash
# scan-secrets.sh — block live-looking credentials before docs are committed
# or published to a PR/MR body.
#
# Usage:
#   scan-secrets.sh --file <path>        scan a file
#   <cmd> | scan-secrets.sh              scan stdin
#   git diff --cached | scan-secrets.sh --diff   scan only added lines of a diff
#
# Exit codes: 0 clean, 2 MEDIUM findings (confirm each), 3 HIGH findings (block).
# Findings are printed masked; the secret itself is never echoed in full.
set -u

mode=plain
src=""
while [ $# -gt 0 ]; do
  case "$1" in
    --file) src="${2:-}"; shift 2 ;;
    --diff) mode=diff; shift ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 64 ;;
  esac
done

tmp=$(mktemp "${TMPDIR:-/tmp}/doc-scan.XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT
if [ -n "$src" ]; then
  [ -r "$src" ] || { echo "cannot read $src" >&2; exit 1; }
  cat -- "$src" >"$tmp"
else
  cat >"$tmp"
fi
if [ "$mode" = diff ]; then
  added=$(mktemp "${TMPDIR:-/tmp}/doc-scan.XXXXXX") || exit 1
  if grep -q '^@@ ' "$tmp"; then
    # Walk hunks by their line counts so file headers (---/+++) are skipped
    # but an added line whose own text starts with "++" is still scanned.
    awk '
      function cnt(spec,   parts) { return (split(spec, parts, ",") > 1) ? parts[2] + 0 : 1 }
      /^@@ / && !inhunk {
        match($0, /-[0-9]+(,[0-9]+)?/); old = cnt(substr($0, RSTART + 1, RLENGTH - 1))
        match($0, /\+[0-9]+(,[0-9]+)?/); new = cnt(substr($0, RSTART + 1, RLENGTH - 1))
        inhunk = (old > 0 || new > 0); next
      }
      inhunk {
        c = substr($0, 1, 1)
        if (c == "+") { print substr($0, 2); new-- }
        else if (c == "-") { old-- }
        else if (c == " " || $0 == "") { old--; new-- }
        if (old <= 0 && new <= 0) inhunk = 0
      }
    ' "$tmp" >"$added"
  else
    # Bare "+line" input without hunk headers: every "+" line is an addition
    # except a "+++ " file header.
    grep '^+' "$tmp" | grep -v '^+++ ' | sed 's/^+//' >"$added" || true
  fi
  mv "$added" "$tmp"
fi

# Obvious documentation placeholders pass.
placeholder='EXAMPLE|[Ee]xample|XXXX|xxxx|your[_-]|YOUR[_-]|<[^>]*>|\*\*\*|placeholder|PLACEHOLDER|dummy|DUMMY|changeme|CHANGEME|redacted|REDACTED|\.\.\.|0000000000|1234567890'

high_patterns=(
  'AKIA[0-9A-Z]{16}'
  'gh[pousr]_[A-Za-z0-9]{36,}'
  'github_pat_[A-Za-z0-9_]{40,}'
  'glpat-[A-Za-z0-9_-]{20,}'
  'xox[abposr]-[A-Za-z0-9-]{10,}'
  '(sk|rk)_live_[A-Za-z0-9]{16,}'
  'sk-ant-[A-Za-z0-9_-]{20,}'
  'sk-(proj-)?[A-Za-z0-9_-]{32,}'
  'AIza[0-9A-Za-z_-]{35}'
  '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----'
)
medium_patterns=(
  '(password|passwd|secret|token|api[_-]?key|access[_-]?key)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{12,}["'"'"']'
  '[a-z][a-z0-9+.-]*://[^/[:space:]:@]+:[^@[:space:]/]{6,}@'
  'eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
)

high=0; medium=0
mask() { local s="$1"; local n=${#s}; if [ "$n" -le 8 ]; then printf '%s' "****"; else printf '%s…%s' "${s:0:4}" "${s:n-2:2}"; fi; }

scan() { # scan <severity> <pattern>
  local sev="$1" pat="$2" line match
  while IFS= read -r hit; do
    line=${hit%%:*}; match=${hit#*:}
    if printf '%s' "$match" | grep -Eq -- "$placeholder"; then continue; fi
    echo "$sev line $line: $(mask "$match")"
    if [ "$sev" = HIGH ]; then high=$((high+1)); else medium=$((medium+1)); fi
  done < <(grep -noE -- "$pat" "$tmp" 2>/dev/null || true)
}

for p in "${high_patterns[@]}"; do scan HIGH "$p"; done
for p in "${medium_patterns[@]}"; do scan MEDIUM "$p"; done

echo "SCAN: high=$high medium=$medium"
[ "$high" -gt 0 ] && exit 3
[ "$medium" -gt 0 ] && exit 2
exit 0
