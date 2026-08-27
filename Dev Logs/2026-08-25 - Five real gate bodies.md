---
date: 2026-08-25
type: devlog
tags:
  - devlog
  - roblox
  - mix-a-pet
project: "[[Mix a Pet]]"
session: Claude Code
ai-first: true
---

# 2026-08-25 - Five real gate bodies

## For future agent

Job 1 of [[Tasks/Handoff - Gate test and primitive bodies]] is DONE: Frog, Bee and Dragon are real Studio-primitive bodies with real signature accessories, so the readability gate now tests the assembly rule (body from A, palette from B, one accessory from each - [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]) on all five staged hybrids instead of the Blob. Commit `bd8736c` on master, pushed. Suite: **76 assertions ALL GREEN** (was 68). Job 2 (the gate run itself) is still open - see the handoff, section "Job 2".

## What shipped

- **Three bodies in `PetAssembler.luau`**, all inside the art budgets (body <= 3 parts, rest on y=0, root `body`, 4 shared attachments, semantic names), silhouette complexity by tier:
  - **Frog** (Common, ONE feature): squat wide ellipsoid + pale `belly` throat; the eye bulges are the accessory.
  - **Bee** (Uncommon, one-two): plump round `body`, slightly WIDER dark `belly` band that pokes through as the bee stripe, stinger `tail` wedge.
  - **Dragon** (Legendary, THREE): long block `body`, wings as ONE wide slab (holds the 3-part budget, still reads "winged"), swept `tail` wedge. `Back` attachment sits AHEAD of the wing slab so Back accessories (SharkFin etc.) do not sink into the wings.
- **Three accessories** replacing their crest fallbacks: `FrogEyes` (2 balls, HeadTop), `BeeWings` (2 flat ellipsoids, Back), `DragonHorns` (2 wedges, HeadTop). `ACCESSORY_SCALE`: Frog 0.9, Bee 0.85, Dragon 1.25.
- **`PetAssembler.BODY_BUILDERS` is now exposed** on the module (the suite asserts which bodies are real).
- **`tests/PetAssemblerSpec.luau`** (new, registered in RunAll): all 5 real bodies build with the 4 attachments + `body` root, gate-set accessories are never crests, Blob fallback still carries all 4 attachments. Instance-creating on purpose, Play-mode only.
- **Boot-race fix in `RunTests.server.luau`**: the fixed `task.wait(1)` lost a race to a slow server boot (DataStore + grey-box build ran past 1s), making SmokeSpec's `Registry.isStarted()` a FALSE RED. Now polls `Registry.isStarted()` with a 15s cap. One flaky suite run was observed and this removed it; a genuinely stuck boot still fails loudly.

## Readability sweep (25 ordered pairs, in-Editor)

Assembled all 25 combos of the 5 real bodies via `HybridRecipe.resolve` -> `PetAssembler.assemble` into a `workspace.ReadabilitySweep` grid (removed afterwards), screenshotted in Edit. Judgement: the set reads as siblings (same primitive language, SmoothPlastic, palette-by-name); body-parent is readable from silhouette in every row (Cat blocky+ears, Frog squat, Bee round+stinger, Dragon winged, Shark long+fins); accessory-parent reads at close range. Watch item for the gate: Frog and Bee rows are the smallest (Common/Uncommon tier scale) - check them specifically in the phone-resolution device-sim pass (Job 2).

## Portmanteau check (staged gate hybrids)

Shargon (override), Frocat, **Beegon** (Bee|Dragon), **Sharfrog** (Shark|Frog), **Dracat** (Dragon|Cat) - none stutter, NO new `NameOverrides` rows needed.

## Next session

Job 2 of the handoff: wipe-profile path, funnel report per tester, FTUE budget verification on a wiped profile (hatch < 90s, first_mix < 180s), phone device-sim pass on the five staged hybrids' nameplates. The two WARNINGS from the handoff still stand: verify the experience source name is "Mix a Pet" (Studio shows German), and verify a rejoin keeps pets. The gate line holds: no final-art route, no theft code, no hybrid-identity UI until the gate passes.
