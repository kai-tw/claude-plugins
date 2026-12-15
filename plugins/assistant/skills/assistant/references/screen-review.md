# Screen review — the page the user checks

Read once the screens are built (`references/build.md` §Screens), before integration.

## Before the user sees it

Open every image and read every string in every locale, beside the existing screen
that does the same job. Fix what breaks a rule or departs from the spec's copy before the user sees
it; an open question that changes what the user sees is a `Needs you`.
Check every claim the screen copy makes (a rule, a fact, a time) against the code: it is a rule the code enforces or a fact that was measured, and an estimate is never worded as a promise.
When a state changes, its new text replaces the cell's old text, never a separate block that repeats the same information.

## Publishing the page

Publish the page `asst-screens` built (the path it printed)
with the `Artifact` tool, passing each call in `artifact.json` beside the page as it
stands; a call after the first adds the first one's `url`. Give the user its link,
never the file or its path, which open as source, and ask one question: OK, or which numbered image is wrong. Never publish a page of your own, and never stitch the images into one: a
page-wide or combined image is scaled down until it can't be read. A re-render
republishes the same path, so the link stays. Without the `Artifact` tool, the screen
review is a blocker: say so instead of sending the file.
