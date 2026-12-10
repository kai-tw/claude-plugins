---
type: regex
pattern: '^agents/tester\.md: .*fix it\. [^.]*skip[^.]*`check:`[^.]*integration'
flags: m
---
[S4] tester.md: right after "fix it", a project with no way to skip a test lists on `check:` each new test that waits for the integration.
