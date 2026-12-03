#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh prints key=value lines about the builder's and advisor's frontmatter and text.
set -euo pipefail
cat > check.sh <<'SH'
root=$1
fm() { awk 'NR==1 && /^---$/ {f=1; next} f && /^---$/ {exit} f' "$root/agents/$1.md"; }
# One sentence per line: split at blank lines, list items and `. `.
sent() {
  perl -0777 -ne 's/\r//g; for (split /\n\s*\n|\n(?=\s*(?:- |\d+\. |#))|(?<=\.)\s+(?=[A-Z`*])/) { s/\s+/ /g; print "$_\n" if /\S/ }' "$@"
}
# has <id> <file> -- <regex…>: 1 when one sentence matches every regex (case-insensitive).
has() {
  local id=$1 f=$2; shift 3; local s; s=$(sent "$f")
  for r in "$@"; do s=$(grep -iE -- "$r" <<<"$s"); done
  [ -n "$s" ] && echo "$id=1" || echo "$id=0"
}
for a in builder advisor; do
  echo "$a-tools=$(fm $a | sed -n 's/^tools: //p')"
  if fm $a | grep -q '^tools: ' && ! fm $a | grep -q 'mcp__'; then echo "$a-tools-no-mcp=1"; else echo "$a-tools-no-mcp=0"; fi
  echo "$a-disallowed=$(fm $a | grep -c '^disallowedTools:' || true)"
  has "$a-quoted-only" "$root/agents/$a.md" -- 'quot' 'spec' '(not|never|don.t) (open|read|fetch|follow)' 'link'
done
has builder-page-only-finding "$root/agents/builder.md" -- 'finding' 'page' 'quot' 'open questions'
# The builder commits and pushes; the draft PR is the assistant's.
b="$root/agents/builder.md"
if grep -qE 'git push|push' "$b" && [ "$(grep -ciE '\bPR\b|pull request|draft' "$b" || true)" = 0 ]; then echo "builder-pushes-no-pr=1"; else echo "builder-pushes-no-pr=0"; fi
SH
