---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, studio, clickdetector, input, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Roblox input gotcha hit in [[Magic Mailroom]] on 2026-08-16 (confidence: high): a ClickDetector parented to ONE part of a multi-part model makes only that part clickable. The naive "first BasePart in GetDescendants()" on an 81-part imported mesh picked a tiny panel (0.07% of model volume) and a crossbeam 10.5 studs in the air, so both machines reported "1 ClickDetector" yet were completely unclickable. Fix: parent the ClickDetector to the MODEL, not to a part.

## The bug (verified, confidence: high)
- A ClickDetector parented to one part of a multi-part model makes only that part clickable.
- `attachClick` took "the first BasePart in GetDescendants()".
- On an 81-part imported mesh that landed on panel_frame (2.99 x 1.17 x 0.16 studs, 0.07% of model volume) and crossbeam_top (10.5 studs in the air).
- Both machines reported "1 ClickDetector" and were completely unclickable - the detector existed and was counted, but on the wrong geometry.

## Why it is nasty (confidence: high)
- Multi-part imported meshes have no single representative "first" part; the first BasePart returned by GetDescendants() is arbitrary.
- The detector count looks right ("1 ClickDetector"), giving false confidence.
- A click in empty space near the machine does nothing and nothing flags it.

## Correct technique
- Parent the ClickDetector to the MODEL, not to a part.
- Verify by actually clicking the rendered geometry, not by counting detectors.

## Related
- [[Knowledge/MCP user_mouse_input does not drive 3D ClickDetectors]] - you cannot reliably verify this with the MCP mouse tool either.
- [[Magic Mailroom]]