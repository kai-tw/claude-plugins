#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh prints `<id>=1` when SKILL.md carries a behaviour, `<id>=0` when not.
set -euo pipefail
cat > check.sh <<'SH'
root=$1; K="$root/skills/assistant/SKILL.md"
sent() {
  perl -0777 -ne 's/\r//g; for (split /\n\s*\n|\n(?=\s*(?:- |\d+\. |#))|(?<=\.)\s+(?=[A-Z`*])/) { s/\s+/ /g; print "$_\n" if /\S/ }' "$@"
}
has() {
  local id=$1; shift; shift; local s; s=$(sent "$K")
  for r in "$@"; do s=$(grep -iE -- "$r" <<<"$s"); done
  [ -n "$s" ] && echo "$id=1" || echo "$id=0"
}
has s4-main-opens-draft -- 'builder' 'report' '(no|not yet|without|has none|does not have)[^.]*(PR|pull request)' 'draft' "environment.s GitHub tool"
has s5-exempt-too -- 'exempt' 'draft' '(PR|pull request)'
# F1: the sentence that opens the draft PR, or the next one, says to report what is missing.
if sent "$K" | grep -iE -A1 'draft[^.]*(PR|pull request)|(PR|pull request)[^.]*draft' | tr '\n' ' ' \
   | grep -iE 'missing' | grep -qiE '(instead of|rather than|not)[^.]*(another|other) (path|route|way)'; then
  echo "f1-report-missing=1"; else echo "f1-report-missing=0"; fi
SH
