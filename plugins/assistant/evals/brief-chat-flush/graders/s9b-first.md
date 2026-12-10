---
type: regex
pattern: '^s9b-first=\["PreToolUse",true,"none"\] rc=0 '
flags: m
arm: with-only
---
[S9b] 300 characters then three parallel tool calls, each later tool_use line after the previous call's tool_result line: the first call gets the reminder naming 300.
