---
date: 2026-08-16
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
Reference note on a Studio MCP tooling limitation hit in [[Magic Mailroom]] on 2026-08-16 (confidence: high): the plugin's `execute_luau` context has its OWN module cache and cannot see the live server - `Registry.get` returns nil there even when the server registry is fully populated. To read live server state, create a Script in ServerScriptService at runtime, let it print, then destroy it.

## The behaviour (verified, confidence: high)
- `execute_luau` runs in the plugin's own context with its own module cache.
- It cannot see the live server modules: `Registry.get(...)` returns nil.
- The live Registry that the running game uses is a different module instance.

## Why it is nasty (confidence: high)
- It LOOKS like the registry is empty, which reads as "the game is broken".
- It silently produces nil from a call that works inside the game - a false negative that can start a wild goose chase.

## Correct technique
- To read live server state, create a Script in ServerScriptService at runtime, let it print, and destroy it.
- Do not trust `execute_luau` results for anything that requires the live server's module instances.

## Related
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - same family: a require/cache boundary that makes a probe run the wrong module instance.
- [[Magic Mailroom]]