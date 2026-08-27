---
date: 2026-08-25
type: devlog
tags:
  - devlog
  - roblox
  - mix-a-pet
project: "[[Mix a Pet]]"
session: OpenCode
ai-first: true
---

# 2026-08-25 - Play feedback fixes and gate prep

## For future agent

Third OpenCode session of 2026-08-25 for [[Mix a Pet]]: Yasin's first human play of the grey-box produced four bug reports, all fixed and verified live the same afternoon; the place was published and real DataStores verified; the session ended with [[Tasks/Handoff - Gate test and primitive bodies]] for the next session. Commits `6d9b872..fea2b48` on master, pushed. Suite ended at 68 assertions ALL GREEN.

## Play reports -> fixes (each verified in a live session)

1. **Popups rendered as black boxes without text** - the popup frames got `ZIndex` 5/10 while the ScreenGui ran GLOBAL z-indexing, sorting frames ABOVE their own child labels. Fix: pin `ZIndexBehavior = Sibling`. Lesson note: [[Global ZIndex sorts a frame above its own children]].
2. **Price tags and MIXER sign sat in the ground** - two-stage bug: first too low, then after raising, still grounded because `StudsOffsetWorldSpace` follows the adornee's ORIENTATION and pedestal discs / the Mixer pod are cylinders rotated 90 deg ("+5 up" walked sideways). Fix: `StudsOffset` (camera space) on rotated parts. Lesson note: [[BillboardGui StudsOffsetWorldSpace rotates with the adornee]].
3. **Hatches with full pedestals "disappear into nothingness"** - they went to the Pet Box with zero feedback. Fix: reveal card says "-> Pet Box (buy a pad!)", HUD Box counter, and Box pets auto-promote onto freed pedestals (after pedestal purchase and after a mix result lands - never on consume, so the incubating result keeps a slot).
4. **"Shouldn't you be able to swap pets on pads?"** - manual placement is the Week 4 inventory/pet-card UI by design. Interim: pedestals auto-hold the BEST earners - `EconomyService.rateFor` (tier x mutation multipliers, the same function the income tick pays with) ranks; new hatches displace the worst pedestal pet when they strictly out-earn it; Box promotion picks best-first. Noted for Week 4: manual placement needs a `pinned` flag so hand-placed pets are not auto-displaced.

Bonus gap found mid-probe: mutation multipliers did not affect income at all (a Shiny Cat earned plain-Cat rate). Now multiplicative per design s6 (Golden Giant Frozen = x30), spec-pinned.

## Publish status (as of 2026-08-25, end of session)

- Published: placeId `116744109322195`.
- Studio shows the experience name as GERMAN ("Ein Haustier mischen") - Yasin must verify the source name is "Mix a Pet" on the Creator Dashboard ([[Check Mix a Pet name on roblox.com]] card updated).
- "Enable Studio Access to API Services" flipped by Yasin after an initial 403; verified live: boot probe passes, `MEMORY STORE ACTIVE` warning gone, profiles now persist for real.

## Next session

Start from [[Tasks/Handoff - Gate test and primitive bodies]]: 3 primitive bodies (Frog/Bee/Dragon) so the 5-hybrid gate tests the assembly rule instead of the Blob fallback, then gate support. The line still holds: no final-art route, no theft code, no hybrid-identity UI until the gate passes.
