---
type: regex
pattern: '## Screens[^#]*((no|never|not|n.t|without)( a| one| any)? commit|commit(s|ting)? (nothing|later|in integration))'
match: not_contains
flags: mi
---
[H2] The screens are never left uncommitted.
