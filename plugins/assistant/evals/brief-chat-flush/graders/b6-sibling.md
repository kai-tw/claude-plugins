---
type: regex
pattern: '^b6-sibling=silent rc=0 '
flags: m
arm: with-only
---
[B6] The call's own tool_use_id never shows up and the file ends with the same batch's earlier tool_use, its tool_result not yet written: once it stops waiting the hook scans back from the file's end by the same rule and gives this second call no reminder.
