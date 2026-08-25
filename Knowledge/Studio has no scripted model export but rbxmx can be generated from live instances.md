---
date: 2026-08-19
type: synthesis
tags: [synthesis, roblox, studio, mcp, rbxm, rbxmx, serialization, asset-pipeline, reference]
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
Reference note from [[Magic Mailroom]]'s Stage A (2026-08-19, confidence: high): Roblox Studio exposes NO scripting API to save a model to disk (`.rbxm`/`.rbxmx`), and `game:GetObjects("file:///...")` is REJECTED in the plugin context (`Invalid local file`) so a generated file cannot be round-trip verified in Studio either. The workaround that shipped: hand-generate `.rbxmx` XML from live instances via `execute_luau` property dumps, write it to disk outside Studio, and have a human drag-verify it once. Verified working - the owner loaded all five Stage A files successfully.

## The constraints (verified 2026-08-19, confidence: high)
- No `SaveInstance`-style API exists for command-bar/plugin Luau. Right-click > Save to File is UI-only.
- `game:GetObjects("file:///C:/...rbxmx")` errors with `Invalid local file` from the MCP plugin context - local file loading is blocked, so no in-Studio round-trip test of a generated file.
- Mesh GEOMETRY does not live in the model file either way: both the externally-generated batch-one `.rbxm` (6-18 KB) and the Stage A `.rbxmx` reference cloud `rbxassetid://` MeshIds uploaded at generation time. The committed file preserves structure, properties, and references - the mesh bytes live on Roblox's CDN.

## The working recipe (shipped in Stage A)
Build the XML from live instances with an `execute_luau` dump and write it to disk from the outside. Per MeshPart, the property set that proved sufficient: `Name` (string), `Anchored`/`CanCollide`/`CanQuery`/`CanTouch` (bool), `CFrame` (CoordinateFrame, 12 components), `Color3uint8` (encoded `4278190080 + R*65536 + G*256 + B`), `Material` (token, `.Value`), `Reflectance`/`Transparency` (float), `size` (Vector3 - lowercase name in XML), `MeshId` (Content url), `TextureID` (Content, empty). On the wrapping Model: `Name` plus **`WorldPivotData`** as an `<optional><CFrame>` - this is load-bearing, because the ground-contact pivot is what placement code relies on (`PivotTo` with no offset), and a file that loses the pivot buries every model on re-import.

Escape `& < >` in names; `%.9g` formatting for floats is enough precision.

## Why it matters
- The repo rule "the generated asset IS the artifact - commit it" (generation is not reproducible) collides with the no-export API. Without this recipe the only path is a manual owner export per asset.
- An UNVERIFIED generated file is not a backup: since Studio cannot load local files from the plugin, a human must drag each file into a scratch place once. Canonical fallback if one fails: right-click the master in `ServerStorage.Assets.Models` > Save to File (binary `.rbxm`), replace, commit.

## Related
- [[Knowledge/generate_mesh models arrive wrapped, rotated, and textured]] - the same Stage A batch, import side.
- [[Knowledge/Model PrimaryPart overrides WorldPivot in GetPivot]] - why WorldPivotData matters and PrimaryPart stays nil.
- [[Dev Logs/2026-08-19 - Magic Mailroom]] - the session record.
