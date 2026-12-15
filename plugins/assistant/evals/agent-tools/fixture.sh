#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh prints key=value lines about the agents' frontmatter and text.
set -euo pipefail
cat > check.sh <<'SH'
root=$1
fm() { awk 'NR==1 && /^---$/ {f=1; next} f && /^---$/ {exit} f' "$root/agents/$1.md"; }
# The tools: field, inline or as a YAML list, as one comma-separated line.
tools() { fm "$1" | awk '/^tools:/ {f=1; sub(/^tools:[ ]*/, ""); if ($0 != "") {print; exit}; next} f && /^  - / {sub(/^  - /, ""); printf "%s%s", (n++ ? ", " : ""), $0; next} f {exit} END {if (n) print ""}'; }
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
for a in tester advisor; do
  t=$(tools $a); echo "$a-tools=$t"
  if [ -n "$t" ] && ! grep -qE 'mcp__|ToolSearch' <<<"$t"; then echo "$a-tools-builtin-only=1"; else echo "$a-tools-builtin-only=0"; fi
done
echo "advisor-disallowed=$(fm advisor | grep -c '^disallowedTools:' || true)"
has advisor-quoted-only "$root/agents/advisor.md" -- 'quot' 'spec' '(not|never|don.t) (open|read|fetch|follow)' 'link'
for a in tester advisor verifier; do
  has "$a-silent" "$root/agents/$a.md" -- 'final message is your only output' 'never (post|send)' 'thread'
done
SH
