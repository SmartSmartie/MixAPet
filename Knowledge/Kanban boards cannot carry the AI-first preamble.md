---
date: 2026-08-14
type: synthesis
tags: [synthesis, obsidian, kanban, vault-rules, reference]
sources:
  - "https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/formats/list.ts#L249-L319"
  - "https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/formats/list.ts#L290-L299"
  - "https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/parseMarkdown.ts#L173-L183"
  - "https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/formats/list.ts#L448"
  - "https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/common.ts#L9"
  - "https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/common.ts#L25-L27"
  - "[[Dev Logs/2026-08-14 - Vault Retrieval Wiring]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note resolving a **direct conflict between two vault rules**: the AI-first rule
requires every note to open with a `## For future Claude` heading, but the Obsidian Kanban
plugin parses **every** `##` heading in a board file as a lane/column. Adding the preamble
heading to a board in `Boards/` creates a phantom empty column and can corrupt which cards
belong to which lane. Verified against the plugin's parser source on 2026-08-14. Resolution:
board files get rich **frontmatter** (which is provably safe) and a `notes:` YAML field
instead of a `##` preamble. Do not "fix" a board by adding the preamble heading.

## The conflict
- `_CLAUDE.md` Section 0 and `.opencode/references/ai-first-rules.md` require: "**"For future
  Claude" preamble** - Every note begins with a 2-3 sentence summary." The audit checklist
  item is "Has `## For future Claude` preamble below frontmatter".
- `Boards/Game Development.md` is a note in the vault, so a naive audit flags it as
  non-compliant (missing preamble, missing `ai-first: true`).
- Adding the preamble as a `##` heading **breaks the board**.

## Why it breaks (verified in parser source, confidence: high)
Checked against `mgmeyers/obsidian-kanban` at commit `5134c05` on 2026-08-14.

1. **Every `##` heading becomes a lane.** `astToUnhydratedBoard` iterates all `heading`
   nodes and pushes a lane per heading:
   https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/formats/list.ts#L249-L319
2. **Headings with no list still become an EMPTY lane** via the `if (!list)` branch:
   https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/formats/list.ts#L290-L299
3. **Worse - prose under a heading can steal the next lane's cards.** The lane's item list is
   found by searching *forward* for the next `list` node, and that search only stops at the
   next `heading`. A preamble heading followed by prose therefore grabs the first real
   column's cards as its own items.
4. Only two non-lane constructs exist: the frontmatter block, and the
   `%% kanban:settings %%` codeblock. There is **no** officially supported way to store prose
   in a board file. (Absence confirmed by full parser read + docs scan, confidence: high.)

## What IS safe: arbitrary frontmatter keys
Arbitrary keys are preserved verbatim through the parse -> render -> save round-trip.
Unknown keys are routed to `fileFrontmatter`:
https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/parseMarkdown.ts#L173-L183
and written back on save via `stringifyYaml(board.data.frontmatter)`:
https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/formats/list.ts#L448

So `date`, `type`, `tags`, `ai-first`, and a prose `notes:` field are all safe on a board.

## The rule for this vault (confidence: stated)
For any file in `Boards/`:
- **DO** add full frontmatter: `kanban-plugin`, `date`, `type: board`, `tags`, `ai-first: true`,
  and a `notes:` string carrying the future-Claude summary.
- **DO NOT** add a `## For future Claude` heading, or any `##` heading that is not a column.
- Treat this as a **documented exception** to the preamble rule. Per `ai-first-rules.md`,
  "A documented exception is law; an undocumented one is rot" - this note is that document.

## Also verified while here
- The frontmatter key is `kanban-plugin`
  (https://github.com/mgmeyers/obsidian-kanban/blob/5134c05ad9a7861f551cd15d57cf50db8394901a/src/parsers/common.ts#L9)
  and the current canonical value is `board`; `basic` is a legacy alias auto-migrated to
  `board` by the parser (as of commit `5134c05`, 2026-08-14, confidence: high).
- Valid `KanbanFormat` values are `basic | board | table | list`.

## Related
- Vault kanban conventions (columns, priority emoji, item format): `_CLAUDE.md` Kanban Convention
- [[Projects/Obsidian Second Brain Vault]]
- [[Dev Logs/2026-08-14 - Vault Retrieval Wiring]]
