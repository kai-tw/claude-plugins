#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh prints key=value lines about agents/advisor.md and references/verify.md.
set -euo pipefail
cat > check.sh <<'SH'
root=$1
a="$root/agents/advisor.md"
fm() { awk 'NR==1 && /^---$/ {f=1; next} f && /^---$/ {exit} f' "$a" 2>/dev/null; }
n() { tr -s ' \n' ' ' < "$1" 2>/dev/null; }
test -f "$a" && echo "advisor-file=present" || echo "advisor-file=missing"
fm | sed -n -e 's/^model: /advisor-model=/p' -e 's/^effort: /advisor-effort=/p'
tl=$(fm | sed -n 's/^tools: //p')
if [ -n "$tl" ] && ! grep -qE 'Edit|Write|NotebookEdit' <<< "$tl"; then echo "advisor-read-only-tools=1"; else echo "advisor-read-only-tools=0"; fi
echo "advisor-spawns=$(fm | grep -cE '^  - Agent$' || true)"
echo "advisor-read-only=$(n "$a" | grep -ciE 'read-only|never edits the project' || true)"
echo "form-fields=$(sed -n '/^## Report/,$p' "$a" | grep -oE '^(Root cause|Evidence|Suggested fix|Confidence):' | tr -d : | paste -sd, -)"
v=$(n "$root/skills/assistant/references/verify.md")
echo "dispatch-before-needs=$(grep -ciE 'dispatch the .advisor. once' <<< "${v%%Needs you*}" || true)"
echo "same-finding=$(grep -ciE 'same file, same rule' <<< "$v" || true)"
echo "once-per-finding=$(grep -ciE 'one advisor per finding|never a second' <<< "$v" || true)"
echo "needs-you-quotes-advice=$(grep -ciE 'one .Needs you. line quoting its advice' <<< "$v" || true)"
SH
