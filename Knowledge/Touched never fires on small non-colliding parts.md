---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - gotcha
  - physics
status: active
related-projects: ["[[Mix a Pet]]"]
confidence: high
ai-first: true
---

# Touched never fires on small non-colliding parts

## For future agent

Roblox gotcha found 2026-08-25 in [[Mix a Pet]]'s wild-egg carry. A small anchored `CanCollide = false` part (a 1.6-stud egg) with `CanTouch = true` never received `Touched` from walking characters in practice: pathfinding characters STOP BESIDE a pickup target rather than pass through it, so the overlap that would fire the event never happens. Pads work because characters stand ON them (collidable, walked across); free-floating pickups do not.

- Fix: server-side proximity sweep - every 0.25 s, grab when `(egg.Position - root.Position).Magnitude <= 6`. Cheap at grey-box scale (<= 4 eggs x 8 players) and doubles as the better mobile UX ("walk near to pick up", one-thumb rule).
- Related: [[Touched and TouchEnded pairs are asymmetric]] - the same probe session's other touch-event lesson.
- Where fixed: `src/server/Services/EggService.luau`, commit `370545f`.
