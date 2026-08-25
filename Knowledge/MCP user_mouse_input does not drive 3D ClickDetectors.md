---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, studio, mcp, clickdetector, testing, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Studio MCP tooling limitation hit in [[Magic Mailroom]] on 2026-08-16 (confidence: high): the MCP `user_mouse_input` tool only drives GuiObjects. It reports "Success" while delivering NOTHING to a 3D ClickDetector - a probe connected to MouseHoverEnter and MouseClick received neither event. Do not trust it to verify world clicking; that needs a human.

## The behaviour (verified, confidence: high)
- `user_mouse_input` only drives GuiObjects (screenspace UI).
- Against a 3D ClickDetector it reports "Success" while delivering no input.
- A probe connected to MouseHoverEnter and MouseClick received NEITHER event.

## Why it matters
- It is a silent false success: the tool says the click happened, the click did not happen.
- A workflow that "verified" machine clicking this way would record a pass that is a lie.

## Correct technique
- Do not use `user_mouse_input` to test world clicking / ClickDetectors.
- World-click verification needs a human, or a probe that asserts the event actually fired.

## Related
- [[Knowledge/A ClickDetector on one part of a multi-part model only makes that part clickable]] - the ClickDetector parent bug this tool could not have caught either.
- [[Magic Mailroom]]