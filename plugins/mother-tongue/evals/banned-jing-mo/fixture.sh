#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh feeds stop.sh three zh-TW replies and prints what it says to each.
set -euo pipefail
mkdir -p t
cat > check.sh <<'SH'
root=$1
run() { jq -n --arg m "$1" '{session_id:"s",stop_hook_active:false,last_assistant_message:$m}' \
  | TMPDIR="$PWD/t" bash "$root/hooks/stop.sh"; }
echo "used=[$(run '這個請求會靜默失敗，畫面上看不出來。' | jq -r .reason)]"
echo "period=[$(run '靜默期內不寄信。' | jq -r .reason)]"
echo "term=[$(run '船上維持無線電靜默。')]"
SH
