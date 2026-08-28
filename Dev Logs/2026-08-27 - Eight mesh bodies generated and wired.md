---
date: 2026-08-27
type: devlog
tags:
  - devlog
  - roblox
  - mix-a-pet
  - art
project: "[[Mix a Pet]]"
session: Claude Code
ai-first: true
---

# 2026-08-27 - Eight mesh bodies generated and wired

## For future agent

All 8 base bodies were generated with Claude Design (per [[Claude Design prompt pack - 8 base bodies and accessories]]), reviewed one by one in Studio, and wired into the game. `PetAssembler.assemble` now resolves **mesh master -> primitive builder -> Blob** (commit `dd2e44f`, suite 76 GREEN). Masters live in `ServerStorage.Assets.Models` (flattened, semantic part names, PrimaryPart=body, 4 shared attachments placed programmatically). The five gate hybrids were assembled on mesh bodies and verified (palette-from-B + both accessories + 4 attachments each). **The 8 signature accessories are still primitives** - generating them is the next art task.

## Review outcomes (Cat was the style seed, all others chained from its render)

| Body | Rolls | Notes |
|---|---|---|
| Cat | 2 | v1 head too small (duck-like); v2 locked; belly nudged into chest (+0.22y/+0.28z then -0.05/-0.18) |
| Frog | 2 | v1 flat-shaded (finish drift vs smooth set) -> re-rolled smooth; vocal-sac belly is a happy accident |
| Bee | 1 | belly band wraps the rear half (band not stripe - accepted); Bee vs Frog front-view similarity: BeeWings must differentiate |
| Mushroom | 1 | skirt is a crisp flat disc (fine); NOTE: game palette paints stem red + skirt cream (prompt preview was inverted); cream-stem look = 2-line Species.luau swap if wanted |
| Robot | 1 | best structure: only body using both `face` and `belly` secondary regions |
| Ghost | 1 | flush tummy patch, scalloped hem touches ground |
| Shark | 2 | BOTH rolls had paper-thin tails (0.18, then 0.10 - generator systematically thins fins); v2 (compact flick) kept, v1 (swan-neck rudder) deleted; tail stretched to 0.48 via Size |
| Dragon | 2 | v1 REJECTED: tail arrow tip was a floating mesh island (REJECT-IF); re-roll prompt used "growing continuously... one single connected unbroken piece from base to tip" - v2 connected, tail 0.64 thick naturally |

## Generator lessons (for the accessory pass + future species)

- **Fins/blades come out paper-thin every time** (0.18/0.10 studs). Fix is free: stretch the MeshPart Size on the thin axis. Only shape or missing parts justify a re-roll.
- **"X with a Y tip" births floating islands** - describe appendages as "growing continuously / one connected unbroken piece", never as attachments.
- **Finish drift (flat vs smooth shading) is the sneaky sibling-breaker** - judge every roll against the Cat render.

## Pipeline state

- Masters: flattened wrappers, normalized names, anchored/no-collide, 4 attachments each (geometry-derived landmarks; Dragon Back sits ahead of the wings, Shark Face on the nose).
- `ACCESSORY_SCALE` extended: Mushroom 0.95, Robot 1.0, Ghost 1.0.
- Suite: 76 green in Play with mesh path active (PetAssemblerSpec attachment/root assertions hold on mesh bodies).

## OPEN - Yasin must do (MCP cannot save files)

1. **Ctrl+S the place** - the masters live in the place file; unsaved Studio work is lost work.
2. **Export the 8 masters to the repo**: right-click each model under `ServerStorage.Assets.Models` -> Save to File -> `assets/models/<Species>.rbxm`, then commit ("generation is not reproducible - the file IS the artifact").
3. **DataStore warning reappeared this session**: `MEMORY STORE ACTIVE` in Play from the local `MixAPet.rbxl`. Verify the file is still linked to the published place (File -> Publish to Roblox As... check) and that persistence works before the next real playtest.

## Next

- Generate the **8 signature accessories** (prompt pack table) - primitives serve meanwhile.
- 25-combo readability sweep on mesh bodies, then the **post-art re-test with funnel reports captured** ([[Run readability test with 5 testers]]).
