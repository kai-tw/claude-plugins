#!/usr/bin/env bash
# brief-chat.sh — PreToolUse(any tool): a chat message
# followed by a tool call is at most 120 characters. When the assistant text written
# since the last user line (prompt or tool result) is longer, attach a reminder to
# the first tool call of that message. Never a permission decision; never blocks.
#
# Claude Code writes a message's text and tool_use lines to the transcript about
# 100 ms after PreToolUse starts, so the hook first waits for the tool_use line whose
# `id` is the payload's `tool_use_id` (a look every 20 ms, at most 1 s) and counts
# back from it, ignoring later lines: a parallel batch's other calls and their
# results land after it. Without that line by then, it counts back from the end of
# what is on disk by the same rule.
#
# Silent in a subagent, in a project without `.claude/assistant.md`, without jq, and
# when the transcript is missing, unreadable or not JSON lines. Characters are
# counted as Unicode characters in node, because the shell's own counters count
# bytes without a UTF-8 locale. Only the transcript's tail is read, widened until it
# reaches a user line: this runs on every tool call.
set -uo pipefail
command -v jq >/dev/null 2>&1 || exit 0
command -v node >/dev/null 2>&1 || exit 0
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
payload=$(cat 2>/dev/null)
field() { printf '%s' "$payload" | jq -r "$1 // empty" 2>/dev/null; }
[ -z "$(field .agent_id)" ] || exit 0
cwd=$(field .cwd)
transcript=$(field .transcript_path)
[ -n "$transcript" ] || exit 0
cd "${cwd:-.}" 2>/dev/null || exit 0
# shellcheck source=../../skills/assistant/scripts/root.sh
. "$here/../../skills/assistant/scripts/root.sh"
[ -f "$(asst_root)/.claude/assistant.md" ] || exit 0

count=$(node -e '
const fs = require("fs");
const [file, id] = process.argv.slice(1);
const parse = (l) => { try { return JSON.parse(l); } catch { return null; } };
const uses = (e) => e && e.type === "assistant" && Array.isArray(e.message && e.message.content)
  ? e.message.content.filter((b) => b && b.type === "tool_use") : [];
// The tail of the file, n bytes, with a cut first line dropped.
const read = (fd, n) => {
  const size = fs.fstatSync(fd).size;
  n = Math.min(size, n);
  const buf = Buffer.alloc(n);
  fs.readSync(fd, buf, 0, n, size - n);
  const lines = buf.toString("utf8").split("\n");
  if (n < size) lines.shift();
  return { lines, whole: n >= size };
};
const own = (lines) => {
  if (id) for (let i = lines.length - 1; i >= 0; i--)
    if (lines[i].includes(id) && uses(parse(lines[i])).some((b) => b.id === id)) return i;
  return -1;
};
// Text since the last user line, scanning back from `from`, and whether a user line
// ended it. A tool_use of another call on the way makes it 0: this call is not the
// first of its message, and only the first is reminded.
const count = (lines, from) => {
  let total = 0;
  for (let i = from; i >= 0; i--) {
    const e = parse(lines[i]);
    if (!e) continue;
    if (e.type === "user") return { total, ended: true };
    if (e.type !== "assistant") continue;
    if (uses(e).some((b) => b.id !== id)) return { total: 0, ended: true };
    const c = e.message && e.message.content;
    if (typeof c === "string") total += [...c].length;
    else if (Array.isArray(c)) for (const b of c) if (b && b.type === "text" && typeof b.text === "string") total += [...b.text].length;
  }
  return { total, ended: false };
};
try {
  const fd = fs.openSync(file, "r");
  const timeoutAt = Date.now() + 1000;
  const tick = new Int32Array(new SharedArrayBuffer(4));
  let n = 262144, r, at;
  for (;;) {
    r = read(fd, n);
    at = own(r.lines);
    if (at >= 0 || !id || Date.now() >= timeoutAt) break;
    Atomics.wait(tick, 0, 0, 20);
  }
  for (;;) {
    const c = count(r.lines, at >= 0 ? at : r.lines.length - 1);
    if (c.ended || r.whole) { process.stdout.write(String(c.total)); break; }
    n *= 4;
    r = read(fd, n);
    if (at >= 0) at = own(r.lines);
  }
} catch { process.exit(1); }
' "$transcript" "$(field .tool_use_id)" 2>/dev/null) || exit 0
case $count in ''|*[!0-9]*) exit 0 ;; esac
[ "$count" -gt 120 ] || exit 0

text="The text before this tool call was ${count} characters; a message followed by a tool call is at most 120 characters."
jq -n --arg t "$text" '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$t}}'
