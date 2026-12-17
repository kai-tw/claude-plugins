# Verify — once the build is committed, and every fix round after it

## The checks, in parallel on the diff

- The code review: one `verifier`, report kind `verify-code`, given the diff, the task statement, the brief, the tester's report and the base-branch fixes inside the boundary (file:line each).
- The security checks: the `security-guidance` hooks, which run unattended, and the project's
  own sink rules, when it has them.
- Coverage and mutation, to the project's own standard: what each measures, when it runs (every
  PR, a schedule, by hand) and whether a gap blocks the PR. Read it from the project's CLAUDE.md,
  its rules (`references/project.md`) or its CI config; a CI check that fails the PR on a gap is
  a standard too. A project that states none gets the default: run its coverage command and name
  each changed line left unexecuted in the delivery summary, never a fix round; mutation not run.
  Never add a coverage-ignore comment, whatever the standard. A project with no test framework
  has no coverage to run: skip it, say so in the delivery summary, never a finding or a fix round.
  Find the project's coverage command (CLAUDE.md, CI config, package scripts) and run it; when the
  PR's CI measures it, run nothing, and read its log before the delivery summary.
- On-device tests, when the step table triggers them (`references/on-device.md`); a platform with
  no phone connected waits, named.

Coverage and mutation run only where the project's standard runs them: one it runs on a schedule
is not run for the task, and the delivery summary says so. A failed verify is reported as failed.

An `exempt` diff skips the code review: check it yourself — it changes only what the task
statement names, and stays a typo, a constant or a log; otherwise re-tier it `small`. Every other
review is the verifier's: you never write one yourself, whatever the round.

## Fix rounds

Only a `fix` finding opens a fix round; a `list` finding never opens one alone (you may fix it in a
round that is opening anyway). A finding about a test goes to the tester. Every fix round — a
CI-driven one too (coverage gaps, mutation survivors) — goes back to the verifier for its own diff
only (its commit's), plus the whole case table. A coverage gap or a mutation survivor opens a fix
round only when the project's standard makes it block the PR.

When the task had a fix round or merged its base, run `verify-code` once more before the delivery summary, on the whole task's diff (`origin/<base>...HEAD`), plus the whole case table.

A `low confidence` finding about the design rather than a single line, is never silently dropped: it goes on the delivery summary.

A finding comes back when a round meant to fix it is followed by a `fix` finding with the same file, same rule.
When one comes back, dispatch the `advisor` once, with the remaining `fix` findings, the fix rounds' diffs, the brief
and the task statement; one advisor per finding, never a second for the same finding. Fix as it advises. When the round on its advice still leaves findings, they become one `Needs you` line quoting its advice. A new `fix` finding from that round opens a fix round as usual; a second fix round still turning up a new logic error first gets SKILL.md's architecture check.

A trade-off between designs follows `references/brief.md` §Choosing the design; one it leaves to the user goes to them now as a `Needs you`, never into another review round.

## Found outside the boundary

Anything found outside the task's boundary (SKILL.md §Boundaries) is never fixed here: it goes on
the delivery summary's `Found outside the boundary` block, saying what was found. When a check
should have caught the defect earlier, the same block proposes the process fix: which agent, rule
or check to change, in one line.
