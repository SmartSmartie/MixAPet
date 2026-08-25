---
date: 2026-08-19
type: synthesis
tags: [synthesis, roblox, studio, mcp, generate-mesh, art-pipeline, meshpart, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
confidence: high
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on the in-Studio `generate_mesh` MCP tool's output shape, verified across five models in [[Magic Mailroom]]'s Stage A batch on 2026-08-19 (confidence: high). Every generated model needs a four-step fix-up before it is usable: FLATTEN (wrapper Models + `_geom` suffixes), UNBAKE (a camera-relative yaw baked into the content - one model even arrived lying on its back), RESCALE (~30% under the requested volume), and STRIP (baked textures that override Color/Material). The full recipe with per-model numbers lives in `assets/ART_DIRECTION.md`, "POST-IMPORT REALITY, Stage A batch"; this note is the retrievable summary.

## The behaviour (verified on 5/5 models, 2026-08-19, confidence: high)

1. **Wrapper Models, `_geom` names.** Every part arrives inside its own wrapper Model; the wrapper carries the semantic name you asked for via `partNames`, the MeshPart inside is named `<part>_geom`. This doubles the instance count AND breaks every `$`-anchored name rule (e.g. a palette rule `^pot_body$` never matches `pot_body_geom`). Fix: take the wrapper's name onto the MeshPart, reparent it to the top model, destroy the wrapper.
2. **A baked viewport rotation.** The whole batch carried a uniform -156.4 deg yaw (camera-relative insert), and the ArrivalPot additionally arrived LYING ON ITS BACK (+Z up). The trap inside the trap: `Model:GetBoundingBox()` aligns to the CONTENT, so sizes look correct while the model stands crooked - it only shows visually next to axis-aligned geometry. Fix: probe a part's `CFrame:ToOrientation()`, rotate the content about the pivot until it reads 0, re-seat the ground-contact pivot. **Front direction is a per-batch measurement**: this batch faced +Z after unbaking; the earlier external batch faced -Z.
3. **~30% undersize.** Requested 8x5x8 came back 5.3x5.0x5.4, and similar across the set. Fix with a relative scale pass - `ScaleTo(GetScale() * f)`, never absolute (see the ScaleTo trap in `HANDOFF.md`).
4. **Everything is textured.** Baked textures override Color/Material entirely, so a palette-by-rules pass would report success while the parts render their baked shading. Fix: clear `TextureID` and destroy `SurfaceAppearance` children before painting ([[Magic Mailroom]]'s `tools/ApplyPalette.luau` now does this built-in).

What the tool does WELL: `partNames` segmentation works (semantic, paintable-by-rule part names), `maxTriangles` is honoured as a hard cap, repeated detail shares one mesh, and the uploaded cloud MeshIds are stable and referenceable from committed model files.

## Why it matters
- Skipping any step ships a subtly broken asset: grey-under-texture parts, a crooked model that measures straight, or an off-by-30% scale that breaks fit constraints (parcel-through-machine-throat class).
- The bbox-aligns-to-content behaviour means AUTOMATED size checks pass on a rotated model - only orientation probes or eyes catch it.

## Correct technique
Flatten -> unbake (probe orientation, rotate about pivot, re-seat ground-contact pivot, re-measure fronts) -> relative rescale -> strip textures -> paint by rules -> verify with a screenshot next to axis-aligned geometry.

## Related
- [[Knowledge/Roblox MeshParts ignore vertex colours from imported meshes]] - the batch-one version of the colour problem (different pipeline, same lesson: colour is applied by rules after import).
- [[Knowledge/Generative 3D asset sets fail as a set, not as individual assets]] - why the whole batch is generated and judged together.
- [[Knowledge/Model PrimaryPart overrides WorldPivot in GetPivot]] - why the pivot re-seat clears PrimaryPart.
- [[Dev Logs/2026-08-19 - Magic Mailroom]] - the Stage A session that hit all four.
