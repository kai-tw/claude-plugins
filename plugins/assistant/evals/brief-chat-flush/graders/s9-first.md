---
type: regex
pattern: '^s9-first=\["PreToolUse",true,"none"\] rc=0 '
flags: m
arm: with-only
---
[S9] 300 characters then three parallel tool calls, all three tool_use lines on disk before the first hook reads the file: the first call gets the reminder naming 300.
