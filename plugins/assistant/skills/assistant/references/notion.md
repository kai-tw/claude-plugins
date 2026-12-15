# Notion — when the project's CLAUDE.md puts tasks or spec pages there

- The databases sit under the root page the project's CLAUDE.md gives; it maps names that differ.
- A task is a `tasklist` row: create it when the task statement is written, and trash it once the delivery summary is sent. A decision is a `decision-log` row: Name = the question, Context · Decision · Consequence (the rejected option and its cost), `Task` = the task row, `Status=Active`, `Decided` = today.
- A query reads every page of results (Notion paginates).
- Replacing a page's whole body sends its child pages to the trash: check for child pages first, and if there are any, edit only the blocks that change.
- A `|` inside a table cell is written `\|`.
- Every comment any agent leaves on a Notion page starts with
  `〔Claude Code｜<role>｜<category>〕`: role is the writer's department in the user's
  language (前端, 企劃…); category is one word summing up the comment (提問, 回報…),
  no fixed list.
