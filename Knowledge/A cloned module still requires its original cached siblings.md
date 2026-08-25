---
date: 2026-08-18
type: synthesis
tags: [synthesis, roblox, studio, mcp, luau, tooling, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Studio MCP tooling trap hit in [[Magic Mailroom]] on 2026-08-18 (confidence: high): cloning ONE ModuleScript and requiring the clone does NOT defeat the plugin's require cache when that module itself requires siblings by relative path - `script.Parent.Parent.Data.X` inside the clone resolves back to the ORIGINAL instances, whose compiled versions are cached from BEFORE your last sync. The fix is to clone the whole containing folder and require through the clone, so every relative require resolves inside it.

## The behaviour (verified, confidence: high)
- `PlotService:Clone()` was required fresh (new compile of the new source - correct so far).
- But its internal `require(script.Parent.Parent.Data.PlotLayout)` resolved relative to the clone's location back into the REAL `Game.Data.PlotLayout` instance - which the plugin context had already required earlier in the session, so the cache returned the OLD compiled layout.
- Result: `applyLayout()` reported success and rebuilt the world from STALE data (the old floor stripes instead of the new belts). No error anywhere.

## Why it is nasty (confidence: high)
- The half-measure LOOKS like the known workaround: "clone the module to get a fresh compile" is the documented fix for the require cache, and it genuinely works for a self-contained module.
- The failure is silent and partial: the freshly-compiled outer module runs, so you get a plausible success signal, while every dependency it touches is a session-old ghost.

## Correct technique
- Clone the WHOLE folder that closes over the require graph (for Magic Mailroom: `ServerScriptService.Game`), then `require(clone.Services.PlotService)` - relative requires now resolve to cloned, never-required siblings, all compiled fresh.
- Requires that reach OUTSIDE the cloned folder (e.g. into ReplicatedStorage.Shared) still hit the cache - acceptable when those files did not change; re-verify if they did.

## Related
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - the base trap this is a deeper case of.
- [[Knowledge/execute_luau context has its own module cache and cannot read the live Registry]] - same cache, different symptom.
- [[Magic Mailroom]]
