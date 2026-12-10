#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh replays the transcript flush race: the hook starts on a transcript that
# ends with the previous tool result, and a background writer appends the current
# message's lines after a delay, as Claude Code does about 100 ms after PreToolUse.
# Every payload carries the tool_use_id of the call it is for, as real payloads do.
set -euo pipefail
mkdir -p proj/.claude
echo 'rules: none' > proj/.claude/assistant.md
cat > check.sh <<'SH'
root=$1; p=$PWD/proj
ms() { node -e 'process.stdout.write(String(Date.now()))'; }
text() { jq -nc --arg t "$(node -e 'process.stdout.write("字".repeat(+process.argv[1]))' "$1")" '{type:"assistant",message:{id:"msg_now",content:[{type:"text",text:$t}]}}'; }
use() { jq -nc --arg i "$1" '{type:"assistant",message:{id:"msg_now",content:[{type:"tool_use",id:$i,name:"Bash",input:{command:"ls"}}]}}'; }
# The transcript as it is on disk when the hook starts: a prompt, an earlier
# message with its tool call, and that call's result.
before() {
  echo '{"type":"user","message":{"content":[{"type":"text","text":"go"}]}}'
  jq -nc '{type:"assistant",message:{id:"msg_old",content:[{type:"text",text:"ok"}]}}'
  jq -nc '{type:"assistant",message:{id:"msg_old",content:[{type:"tool_use",id:"toolu_old",name:"Bash",input:{command:"pwd"}}]}}'
  echo '{"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"toolu_old","content":"ok"}]}}'
  jq -nc '{type:"assistant",message:{id:"msg_now",content:[{type:"thinking",thinking:"plan"}]}}'
}
# hook <name> <transcript> <payload extra> <count the reminder names> [<late file> <delay s>]
# With a late file, a background writer appends it to the transcript after the delay.
hook() {
  local out rc t0 t1 w=
  if [ -n "${5:-}" ]; then ( sleep "$6"; cat "$5" >> "$2" ) >/dev/null 2>&1 & w=$!; fi
  t0=$(ms)
  out=$(jq -nc --arg c "$p" --arg t "$2" --argjson x "$3" '{session_id:"s",cwd:$c,transcript_path:$t,hook_event_name:"PreToolUse",tool_name:"Bash",tool_input:{command:"ls"}} + $x' \
    | bash "$root/hooks/checks/brief-chat.sh" 2>/dev/null); rc=$?
  t1=$(ms)
  [ -z "$w" ] || wait "$w"
  if [ -z "$out" ]; then printf '%s=silent rc=%s' "$1" "$rc"
  else printf '%s=%s rc=%s' "$1" "$(printf '%s' "$out" | jq -c --arg n "$4" '[.hookSpecificOutput.hookEventName, (.hookSpecificOutput.additionalContext | (contains($n) and contains("120"))), (.hookSpecificOutput.permissionDecision // "none")]' 2>/dev/null || echo unparsable)" "$rc"; fi
  echo " ms=$((t1 - t0))"
}
t=$PWD/t.jsonl; late=$PWD/late.jsonl

before > $t; { text 300; use toolu_s8; } > $late
hook s8-race $t '{"tool_use_id":"toolu_s8"}' 300 $late 0.4

# A parallel batch's tool_use lines are written together, before the first call's hook reads the file.
{ before; text 300; use toolu_a; use toolu_b; use toolu_c; } > $t
hook s9-first $t '{"tool_use_id":"toolu_a"}' 300
hook s9-second $t '{"tool_use_id":"toolu_b"}' 300
hook s9-third $t '{"tool_use_id":"toolu_c"}' 300

before > $t; { text 40; use toolu_b5; } > $late
hook b5-short $t '{"tool_use_id":"toolu_b5"}' 40 $late 0.4

before > $t; text 300 > $late
hook b6-absent $t '{"tool_use_id":"toolu_b6"}' 300 $late 0.2

# S9b: each later tool_use line comes after the previous call's tool_result line.
R() { jq -nc --arg i "$1" '{type:"user",message:{content:[{type:"tool_result",tool_use_id:$i,content:"ok"}]}}'; }
{ before; text 300; use toolu_a; R toolu_a; use toolu_b; R toolu_b; use toolu_c; } > $t
hook s9b-first $t '{"tool_use_id":"toolu_a"}' 300
hook s9b-second $t '{"tool_use_id":"toolu_b"}' 300
hook s9b-third $t '{"tool_use_id":"toolu_c"}' 300

# B6 timeout with the batch's earlier tool_use at the file's end and its tool_result not yet written.
{ before; text 300; use toolu_a; } > $t
hook b6-sibling $t '{"tool_use_id":"toolu_b"}' 300

SH
