---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, luau, tween, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a silent-failure class hit in [[Magic Mailroom]] on 2026-08-16 (confidence: high): driving a tween on an UNPARENTED value object applies "successfully" while moving nothing observable. `Conveyor:moveTo` drove an unparented CFrameValue with TweenService and applied `.Changed` to `model:PivotTo` - the standard workaround for a Model with no tweenable pivot and imported models with no PrimaryPart - and it failed silently because `placeAt` (bare PivotTo) placed the package correctly, so packages appeared and never moved. Replaced with a RunService.Heartbeat lerp.

## The bug (verified, confidence: high)
- `Conveyor:moveTo` never moved anything.
- It drove an unparented CFrameValue with TweenService and applied `.Changed` to `model:PivotTo`.
- (The standard workaround: a Model has no tweenable pivot, and imported models have no PrimaryPart, so you tween a value object and mirror it.)
- It failed SILENTLY - `placeAt` (bare PivotTo) worked, so packages appeared correctly and never moved.

## Why it is nasty (confidence: high)
- The tween starts, `.Changed` fires, and the value object reaches its target - everything "succeeds".
- Because the value object is unparented, nothing in the rendered world observes it.
- The rendered object sits still, and nothing errors to say why.

## Correct technique
- Verify motion by observing the RENDERED object, not by the tween's completion or the value object's state.
- In this case: replaced the tween with a RunService.Heartbeat lerp applied directly to the model.

## Related
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - the same project's other silent-failure class: code that "runs" while the wrong thing happens.
- [[Magic Mailroom]]