---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - gotcha
  - ui
status: active
related-projects: ["[[Mix a Pet]]"]
confidence: high
ai-first: true
---

# BillboardGui StudsOffsetWorldSpace rotates with the adornee

## For future agent

Roblox gotcha found 2026-08-25 in [[Mix a Pet]]'s grey-box. Despite the name, `BillboardGui.StudsOffsetWorldSpace` applies its offset relative to the ADORNEE PART'S ORIENTATION, not world axes. On upright parts the difference is invisible; on rotated parts it bites: pedestal discs and the Mixer pod are cylinders rotated 90 deg about Z, so a `(0, 5, 0)` "vertical" offset was applied along the part's rotated local axis and the price tags rendered 5 studs SIDEWAYS at ground level - twice reported as "tags in the ground" even after raising the value.

- Fix: use `StudsOffset` (billboard/camera space - +Y is always screen-up) for guis on rotated parts. `StudsOffsetWorldSpace` is only safe when the adornee is axis-aligned.
- Diagnosis smell: the offset property reads back correct (`0, 5, 0`) while the render is wrong - property inspection cannot catch it, only a screenshot from a play-height camera did.
- Where fixed: `src/server/Services/WorldService.luau` (price tags + pad signs), commit `8cc0803`.
