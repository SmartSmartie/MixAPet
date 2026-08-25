---
date: 2026-08-16
type: synthesis
tags: [synthesis, luau, roblox, testing, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Luau bug class that is invisible to both the type checker and the runtime, found in four services in [[Magic Mailroom]] on 2026-08-16 (confidence: high): `PlayerDataService.getData(userId)` on a method defined as `function PlayerDataService:getData(userId)` binds `userId` to `self` and leaves the real parameter nil. It TYPE-CHECKS under Luau strict mode and never raises, so the function silently returns nil for every input. Only detectable by a test that asserts a real value came back.

## The bug (verified, confidence: high)
- A dot call on a colon-defined method silently binds the first argument to `self`.
- `PlayerDataService.getData(userId)` on `function PlayerDataService:getData(userId)` binds `userId` to `self` and leaves the real parameter nil.

## Why it is invisible (confidence: high)
- It TYPE-CHECKS under Luau strict mode.
- It never raises.
- The function silently returns nil for every input.

## Impact found (confidence: stated)
- Found in four services in one codebase.
- In those services it meant every currency operation and every ownership check was a no-op.

## Class of bug
- Invisible to type checking.
- Invisible at runtime.
- Only detectable by a test that asserts a real value came back.

## Related
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - another silent Luau verification failure where the wrong code runs and nothing flags it.
- [[Magic Mailroom]]