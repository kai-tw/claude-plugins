---
type: regex
pattern: '^b6-absent=.* ms=(1?[0-9]{1,3}|2[0-4][0-9]{2})$'
flags: m
arm: with-only
---
[B6] Waiting for a tool_use_id that never shows up costs at most about a second: the hook returns within 2.5 s (1 s of waiting plus slack for a slow machine).
