#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
set -euo pipefail
cat > check.sh <<'SH'
root=$1
n() { tr -s ' \n' ' ' < "$1"; }
b=$(n "$root/skills/assistant/references/brief.md"); v=$(n "$root/agents/verifier.md")
c() { echo "$1=$(grep -cF -- "$3" <<<"$2")"; }
c brief-opens "$b" 'Unless the project config sets `spec: none`, the brief opens with `Spec pages read`'
c brief-field "$b" 'every `Needs you` line carries a spec field'
c brief-template "$b" '## Spec pages read - <page title or path> · last edited <the time the page shows>'
c picked "$b" 'each `Needs you` line ends with `Picked A`'
c review-pages "$v" '## Spec pages read'
c review-verdicts "$v" 'verdict: spec decides "<quote>" | spec decides the result "<quote>" | case unshown "<the evidence>" | spec decides (combined) "<the passages>" | spec silent | spec ambiguous "<the passages>"'
echo "asst-report=$(grep -rl 'asst-report' "$root/skills" "$root/agents" "$root/bin" 2>/dev/null | wc -l | tr -d ' ')"
SH
