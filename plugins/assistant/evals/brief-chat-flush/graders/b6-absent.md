---
type: regex
pattern: '^b6-absent=\["PreToolUse",true,"none"\] rc=0 '
flags: m
arm: with-only
---
[B6] The payload's tool_use_id never reaches the transcript, and 300 characters land 200 ms after the hook starts: once it stops waiting the hook counts what is on disk and reminds naming 300.
