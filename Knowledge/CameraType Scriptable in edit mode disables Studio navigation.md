---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, studio, camera, tooling, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Operational note on a Roblox Studio gotcha hit on 2026-08-16 (confidence: high): setting `workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable` in EDIT mode tells Studio a script owns the camera, which suppresses right-click look, WASD and scroll-zoom entirely. It persists through a save and a Studio restart, so the symptom appears long after the cause. Edit-mode default is `Enum.CameraType.Fixed`. Two independent causes: setting CameraType directly, OR - the newer one, found 2026-08-16 - just ASSIGNING `workspace.CurrentCamera.CFrame` in edit mode, which can flip CameraType to Scriptable on its own without touching CameraType. Only relevant if scripting the camera to work around a broken screen capture.

## The behaviour (verified, confidence: high)
- Setting `workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable` in EDIT mode tells Studio a script owns the camera.
- Right-click look, WASD and scroll-zoom are suppressed entirely.

## New cause found 2026-08-16 (verified, confidence: high)
- Assigning `workspace.CurrentCamera.CFrame` in EDIT mode can flip CameraType to Scriptable ON ITS OWN - without setting CameraType directly.
- Always set CameraType back to Fixed in the same call that moves the camera.

## Why it is nasty (confidence: stated)
- It persists through a save and a Studio restart.
- The symptom therefore appears long after the cause.
- The new cause is even harder to spot: the code never mentions CameraType, yet the camera mode changes.
- Edit-mode default is `Enum.CameraType.Fixed`.

## When it matters
- Only relevant if scripting the camera to work around a broken screen capture.

## Related
- [[Knowledge/Roblox Studio MCP malformed tool schema blocks all tools]] - screen capture is part of the Studio MCP tooling that can break.
- [[Knowledge/execute_luau context has its own module cache and cannot read the live Registry]] - same session's MCP tooling constraints around the camera workaround.
- [[Magic Mailroom]]