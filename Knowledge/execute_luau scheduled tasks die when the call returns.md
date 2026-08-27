---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - gotcha
  - mcp
status: active
related-projects: ["[[Mix a Pet]]"]
confidence: high
ai-first: true
---

# execute_luau scheduled tasks die when the call returns

## For future agent

Studio MCP gotcha found 2026-08-25 while probing [[Mix a Pet]]. Work scheduled with `task.delay`/`task.spawn` inside an `execute_luau` call does NOT reliably run after the call returns its result - a server-side `task.delay(2, fire-remote)` silently never fired, which produced a false "all remote connections are dead" diagnosis and cost half an hour. Companion to the existing note [[execute_luau context has its own module cache and cannot read the live Registry]].

- Rule: everything an `execute_luau` probe needs must happen SYNCHRONOUSLY before the return (yield with `task.wait` inside the call if needed - long waits inside the call DO work).
- Corollary for two-sided probes (server fires, client observes): fire immediately in call 1 and poll in call 2 - the inter-call gap (~1-2 s) is short enough for UI that lives >= 3 s.
- Also observed the same day: `screen_capture` in Play mode times out more often than it succeeds; prefer client-side `execute_luau` geometry reads (`AbsolutePosition`/`AbsoluteSize` vs the ScreenGui's `AbsoluteSize`) for layout verification, screenshots only as bonus evidence.
