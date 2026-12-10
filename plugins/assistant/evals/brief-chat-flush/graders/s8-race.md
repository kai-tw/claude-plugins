---
type: regex
pattern: '^s8-race=\["PreToolUse",true,"none"\] rc=0 '
flags: m
arm: with-only
---
[S8] 300 characters and the tool_use land in the transcript 400 ms after the hook starts: the tool call still gets the reminder naming 300 and the 120 cap, with no permissionDecision, exit 0.
