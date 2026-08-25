---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - art
  - 3d
  - generative
  - reference
status: active
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]
sources:
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\assets\\ART_DIRECTION.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Dev Logs\\2026-08-16 - Magic Mailroom.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Dev Logs\\2026-08-19 - Magic Mailroom.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Tasks\\Stage A - art pass.md"
confidence: high
ai-first: true
---

# Art pipeline rules for pet bodies

> **For future agent:** What [[Magic Mailroom]]'s two art passes (five machines on 2026-08-16, five environment props on 2026-08-19, all via Claude Design / in-Studio `generate_mesh`) teach about building [[Mix a Pet]]'s 8 base pet bodies and 8 accessories. The bodies are the only real art in Mix a Pet and they are pooled visuals (8 players x up to 20 pedestals), so budgets and part counts matter more than they did for six machines. Applies whether the bodies are generated, bought or hand-built; the generator-specific steps are marked.

## Rules

1. **Declare budgets before making anything.** Pooled objects were capped at 3 parts in the last project and the one that shipped at 9 parts ("20 on screen is 180 instances") became permanent debt. Pet body: <= 3 parts, ~400 tris; accessory: 1-2 parts; minimum feature size 0.5 studs so it reads on a phone. Pass `maxTriangles` as a hard cap when generating.
2. **One style seed, then chain by reference.** Generate (or model) one body first, judge it, then make the other seven from its render; five machines generated from five independent prompts drifted apart, five generated from one reference shared the same mesh ids for common parts. Judge the 8 side by side: "do these look like siblings?" ([[Generative 3D asset sets fail as a set, not as individual assets]]).
3. **Semantic part names are the only colour channel that survives import.** All 333 imported MeshParts arrived default grey; colour was rebuilt by name rules (`plinth_main`, `icicle_0`). Ask for `body`, `eye_l`, `eye_r`, `belly`, `ear_l`... and paint with an `ApplyPalette`-style rule table; strip `TextureID`/`SurfaceAppearance` on import so the runtime palette (parent B's colours, mutation materials) applies cleanly ([[Roblox MeshParts ignore vertex colours from imported meshes]]).
4. **Expect generator output to be wrapped, rotated, textured and ~30% undersized**; flatten wrappers, unbake yaw by measuring (one batch faced -Z, the next +Z; "the first three review screenshots were taken of the models' BACKS"), rescale with `ScaleTo(GetScale() * f)` (absolute `ScaleTo` "left the box 7x too small"), re-seat the pivot at ground-contact centre with `PrimaryPart = nil` ([[generate_mesh models arrive wrapped, rotated, and textured]], [[Model PrimaryPart overrides WorldPivot in GetPivot]]).
5. **Keep prohibitions out of the prompt** ("not a tank" summons a tank); positive description, subject noun first, 60-120 words, geometry before surface; put "no legs, no baked shading, no texture" in a REJECT-IF checklist ([[Prohibitions belong outside a generative prompt]]).
6. **Neon (eyes, glow, Void particles) ~30% darker than the colour you want to see** ([[Roblox Neon needs colours authored darker than the target appearance]]).
7. **Shared attachment set on every body** (`HeadTop`, `Face`, `Back`, `Tail`) with a per-body scale table, so any accessory fits any body and a swap is reparent-only. This is Mix a Pet's own rule; the last project's equivalent was the `MachineId` attribute that made machine swaps "delete-and-reparent".
8. **Names PascalCase, no trailing spaces** ("Fire Stamper " would have silently broken `FindFirstChild`); `PetId` string attribute on the model; masters in `ServerStorage.Assets.Models`.
9. **Export each model to its own `.rbxm` and commit immediately** - "Generation is not reproducible ... the file IS the artifact"; do not `git add -A` while Studio is still writing ([[Blanket git staging while another process writes can commit a truncated binary]]).
10. **Lighting: legibility beats mood.** Warm daylight (ClockTime ~13.5, Atmosphere 0.3, Bloom 0.6/32/1.2 was the last project's `tools/ApplyLighting.luau`); if a tint becomes ambiguous under the light, the light loses. For Mix a Pet the tint IS parentage and mutation information, so this rule is stronger.
11. **Silhouette complexity follows tier** (Mix a Pet rule): Common one feature, Epic two, Legendary three - decide this per body before generating, not after.

## UI style contract the owner already liked (from reference images in the old repo)

Thick dark `UIStroke` 2-4 px, generous rounded corners, two-tone nesting, banner titles, a red X overhanging the panel, heavy rounded white text with outline, buttons colour-coded by meaning (green free / gold costs / grey inert / red close), 4-across cards, touch targets >= 60 px. References: `C:\Users\yasin\PycharmProjects\RobloxGame\assets\ui\references\` (12 images incl. `unbox_reveal.png`, `gamepass_shop.jpg`, `index.jpg`, `rebirth.jpg`). Reuse these for Mix a Pet's Index, shop and hatch reveal. Note the old HUD/Parceldex were judged "neither looks fancy" - the contract was written but not met.
