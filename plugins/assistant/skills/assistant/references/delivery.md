# Delivery — the PR and the summary

## The PR

Open the PR ready for review with the environment's GitHub tool after the first push, and subscribe
to its activity where the environment offers it. Its state never stands in for the checks below:
the delivery summary goes out only once all of them hold.

- HEAD contains the current base: merge the base in first, and CI and the checks run after that merge; a merge with no conflicts does not mean the merged code still works.
- CI has passed on HEAD, and every verifier review is newer than HEAD (when the task had a fix round or merged its base, that includes the whole-diff `verify-code` that `references/verify.md` describes). A failed check or a stale review is unfinished work: finish it, don't deliver around it. While CI runs, end the turn; never wait in a loop.
- The PR's title and body are rewritten from the delivery summary: the ones written at the first push describe the plan, not what shipped.

When `git push` or the GitHub tool returns a 5xx or sticks on "Merge already in progress", read `https://www.githubstatus.com/api/v2/summary.json` and name any incident it reports to the user; never retry back to back.

When a PR is split, move its files byte for byte; an error found while moving goes in the PR body, never fixed in the move.

Merging or asking for changes is the user's. A request for changes goes back to the build, and
every question the user raises on the PR is fixed in that PR, along with every other place that
has the same problem. Told to merge one PR, squash-merge that PR only, pinned to the head you
checked (its sha), so a later push is not merged unchecked.

## The delivery summary — one screen, every line clickable

Built from the verifier's reviews and what you built; the user reads this, not the diff and not the
reviews. Anything a linter or a passed check already settled is one line.

```
# <Task> — PR #n   <project> · <sha>

## Logic
- <user scenario>: <entry file:line> → <decision point file:line> → <outcome>
## Data flow
- <source file:line> → <transform file:line> → <sink file:line> · may be empty / old format: <where>
## Code style
- <deviation file:line> · accepted because: <why the finding was declined>   (lint-caught items never appear)
## Error handling
| Failure event | Caught at | User sees | log |
## Built vs approved design
- <deviation from the brief's System design + reason> or no deviation
- fixed on the base branch: <file:line — what> (or none)
## Tests
- <scenario> → <test file:line> · missing: <scenario, failure event or case-table cell with no test> or none   (or none: the project has no test framework)
## On device
- <platform>: <passed | failed | not run — why> on <phone>   (or none: the project has no on-device tests)
## Low confidence, design-level
- <file> — <a `low confidence` finding about the design rather than a single line, with its score>   (or none)
## Listed, not fixed
- <file:line> — <the `list` finding or known debt in one line>   (or none)
## Found outside the boundary
- <what was found> · process fix: <which agent, rule or check to change>   (or none)

## Other (automated checks)
security passed · naming passed · coverage <n unexecuted lines, each named · blocks or reported only> · mutation <n survivors · blocks or reported only>   (either may be `not run: <the project's standard says when>`, `no standard stated: default` or `no coverage tool found`)
```
