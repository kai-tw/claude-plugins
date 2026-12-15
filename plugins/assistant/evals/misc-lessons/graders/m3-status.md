---
type: regex
pattern: '^skills/assistant/references/delivery\.md: .*5xx.*githubstatus.*incident.*never retry back to back'
flags: m
arm: with-only
---
M3: on a 5xx, read the GitHub status page, name any incident, never retry back to back.
