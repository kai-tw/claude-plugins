# Build — you write the code

Read before the first edit. On a `feature` task, build only the approved, reviewed brief, the
verifier's findings and the advisor's advice.

- Before your first edit run `style-pack --paths <the files you'll touch>` and read all of it; for each file you add, run `style-pack --no-core --paths <that file>`.
- Before your first write, from the MEMORY.md index in your context, open each `feedback` or `user` memory that bears on your files and follow it, never citing another project's content.
- Before writing a flow, a calculation or a mapping, search the project for the unit that already owns it, and use that unit's entry point (style-pack S16.2). A second implementation is never yours to write: if reuse looks wrong, it is a `Needs you`.
- Inside the boundary, a defect or a gap the base branch already has in the files you touch is fixed, and named in the delivery summary's `fixed on the base branch` line.
- When a ruling changes, change every place that restates it. After a delete or rename, grep the whole repo, not only lib and test.
- After a scripted bulk edit (sed, a rename), read what was committed with `git show HEAD:<path>`, not only the working tree, and confirm every place changed.

## Screens (only when the diff changes what a screen shows)

Build the screens as real widgets, every state (empty / loading / error / populated), before
integration. Find the project's screenshot command (CLAUDE.md, CI config, package scripts) and run
it, writing one image per screen × state × locale into one directory, named
`<screen>-<state>-<locale>.png` or `<screen>__<state…>__<theme>__<locale>.png`; with none, ask the
user once. Beside them write `labels.json` — `{"lang", "title", "summary", "screens": {key: name},
"states": {key: name}, "locales": {code: name}}` in the user's language, every key named the way the
user would say it and listed in the order the page should show it; then `asst-screens <slug> <that
directory>` builds the page and prints its path. Never combine the images into one, and never write
a page of your own. Render each screen inside the app's real navigation stack, so framework default
widgets such as the back arrow come from that stack, never drawn by hand. Copy the spec doesn't give
starts from an existing string that does the same job; a field the spec doesn't have is optional,
never filled with copy you made up. The screens end at a commit. Integration waits for the user's OK on the screen review.

## Tests the tester wrote

Remove the `not implemented yet` skip from each test your change makes pass, and never edit a test
otherwise: one you think wrong goes back to the tester with why, re-dispatched to change it.

## Fixes

Apply the verifier's `fix` findings (or a better fix); a finding about a test is the tester's. A
finding describes a shape of error: every place inside the boundary with that shape is fixed. A
declined finding goes in the delivery summary with its reason, and into the code only as an S6.5
comment when its reason is a fact the code cannot show.

## Commit and push

Before you commit, run the project's checks yourself; never assume the commit hook runs them, and a
commit does not mean the checks passed. Run only what finishes, and never wait on anything with a
`sleep` or `until` loop. Before you push, run `git fetch` and check that the remote branch has no
commit your HEAD lacks (`git log HEAD..origin/<branch>` is empty); if it has one, it is a `Needs
you`, and never pull it in or force-push over it. After the first push, open the PR with the
environment's GitHub tool (`references/delivery.md`).
