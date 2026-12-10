---
type: regex
pattern: '^agents/tester\.md: .*A failing check means a test you wrote isn.t skipped or doesn.t compile; fix it\. When the project can.t skip a test, report it as `check: failing as written`, as the form says\.'
flags: m
---
[S4] tester.md keeps "fix it." and follows it with "When the project can't skip a test, report it as `check: failing as written`, as the form says.", leaving the condition to the form.
