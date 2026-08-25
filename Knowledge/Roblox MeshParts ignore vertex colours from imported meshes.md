---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, meshes, 3d, art, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Roblox asset-pipeline gotcha verified in Roblox Studio on 2026-08-16 (confidence: high): MeshParts do NOT read vertex colours from imported OBJ/FBX meshes - all 333 MeshParts from an import arrived as default grey Plastic with no texture and no SurfaceAppearance. Colour must be re-applied in Studio after any import, and that is only survivable if the imported parts have semantic names; if they arrive as `Mesh`/`Part1`/`Object_003`, the model is unsalvageable without hand-painting. The single most valuable thing to request from a 3D generator is well-named parts.

## The behaviour (verified, confidence: high)
- All 333 MeshParts from an OBJ/FBX import arrived as default grey (163,162,165) Plastic.
- No texture and no SurfaceAppearance, despite the generator having rendered them coloured.
- Consequence: colour must be re-applied in Studio after any mesh import.

## The survivor condition: semantic part names
- Colour can be applied programmatically by name pattern ONLY if the imported parts carry semantic names: `plinth_main`, `brass_band_f`, `indicator_panel`, `frost_crust`, `vent_flame_l_0`.
- If parts arrive named `Mesh` / `Part1` / `Object_003`, it is unsalvageable without hand-painting.
- Therefore the single most valuable thing to request from a 3D generator is well-named parts.

## Related
- [[Knowledge/Generative 3D asset sets fail as a set, not as individual assets]] - colour consistency across a generated set is a set-level property.
- [[Knowledge/Model PrimaryPart overrides WorldPivot in GetPivot]] - imported models also need per-part placement care.
- [[Magic Mailroom]]