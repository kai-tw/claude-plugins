#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh prints `<id>=1` when the plugin text carries a behaviour, `<id>=0` when not.
set -euo pipefail
cat > check.sh <<'SH'
root=$1; K="$root/skills/assistant/SKILL.md"; D="$root/skills/assistant/references/delivery.md"
sent() {
  perl -0777 -ne 's/\r//g; for (split /\n\s*\n|\n(?=\s*(?:- |\d+\. |#))|(?<=\.)\s+(?=[A-Z`*])/) { s/\s+/ /g; print "$_\n" if /\S/ }' "$@"
}
has() {
  local id=$1 f=$2; shift 2; local s; s=$(sent "$f" 2>/dev/null)
  for r in "$@"; do s=$(grep -iE -- "$r" <<<"$s"); done
  [ -n "$s" ] && echo "$id=1" || echo "$id=0"
}
has s4-opens-ready "$D" 'open the PR ready' "environment.s GitHub tool" 'first push'
has s4-draft "$D" 'draft (PR|pull request)|(PR|pull request)[^.]*draft'
grep -qE '^\| Delivery \| always \|' "$K" && echo "s5-every-tier=1" || echo "s5-every-tier=0"
has f1-report-missing "$K" 'no GitHub' 'missing' '(instead of|rather than|not)[^.]*(another|other) (path|route|way)'
SH
