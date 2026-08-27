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

# Touched and TouchEnded pairs are asymmetric

## For future agent

Roblox gotcha found 2026-08-25 in [[Mix a Pet]]'s Basic egg shop pad. Two debounce designs failed in live probes before the third held:

1. **Time-based visit gap** - physics jitter re-fires `Touched` on a standing character every few seconds, so a parked player re-bought an egg every rate-limiter refill (4 accidental purchases in 40 s).
2. **Contact counting** (+1 on `Touched`, -1 on `TouchEnded`, buy on 0 -> 1) - the event pairs are NOT symmetric; counts drift and stick above zero, which DEADLOCKED the pad (zero purchases ever after).
3. **Spatial re-arm (the keeper)** - after a buy, the player must move a distance away (> 6 studs) before the pad sells again; checked in an existing periodic sweep. Distance is the only signal that cannot fire while parked and cannot deadlock.

Rule: for buy-pads and similar edge-triggered surfaces, gate on POSITION, never on touch-event bookkeeping.
Where fixed: `src/server/Services/EggService.luau`, commit `370545f`.
