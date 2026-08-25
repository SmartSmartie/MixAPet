---
date: 2026-08-25
type: decision
tags:
  - decision-record
  - adr
  - roblox
  - game-design
status: accepted
project: "[[Mix a Pet]]"
decided_by: Yasin
related:
  - "[[Mix a Pet - Design Document v2]]"
  - "[[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]"
sources:
  - "https://www.rolimons.com/game/107778070777162"
confidence: high
ai-first: true
---

# ADR-2026-08-25 - Egg-only theft with kill switch

> **For future agent:** On 2026-08-25 Yasin decided that [[Mix a Pet]]'s MVP includes stealing, but only of eggs incubating in a Mixer - never hatched pets, pedestals or the Index - and that theft sits behind a server-level kill switch. This resolves the disagreement between two independent design runs (run 1: no theft; run 3: full Steal-a-Brainrot theft). Revisit if the like ratio drops under 80% in soft launch (flip the switch first, then rebalance) or if D7 is soft with theft off (consider widening it).

## Context

- Two independent runs of the design prompt both picked Mix a Pet but disagreed on theft. Run 1 pitched "nobody can take what you made"; run 3 pitched full theft of eggs and pets.
- Theft is the biggest wave on Roblox as of 2026-08-24: Steal An Egg (created 2026-07-25, 7/server) hit 2,200,518 concurrent on 2026-08-23 with a 93.6% like ratio (source: https://www.rolimons.com/game/107778070777162, confidence: stated). Steal a Brainrot sits around 85% likes per run 3 (confidence: medium, unverified here) - theft is polarising.
- A zero-budget solo game cannot survive an 80% like ratio; the algorithm now feeds retention metrics directly into placements (StudioKrew, Aug 2026).

## Decision

1. Eggs incubating in a Mixer can be grabbed and carried home while the owner is off-plot; the thief hatches the species the recipe dictates.
2. Hatched pets, pedestals, the Pet Box and the Index are never stealable - "what you made can't be taken" stays true.
3. Guardrails: 2-minute newbie shield; no theft in the last 10 s of incubation; max 3 successful steals per victim per hour; 60-s plot shield on cooldown; 10-min shield as a 29 R$ product; private servers (99 R$/month) are theft-free.
4. A server-level kill switch (data flag, no code deploy) turns theft off; it is the first lever if like ratio < 80%.
5. Server size 8 (Steal An Egg runs 7, Steal a Brainrot 8).

## Alternatives considered

- **Full theft (run 3)** - biggest clip engine, rides the wave hardest, but most polarising and the most crowded lane for a solo dev with ~$50 of marketing. Rejected for MVP.
- **No theft (run 1)** - safest like ratio, Co-Mix as the only social layer; weakest launch virality. Kept as the kill-switch fallback state, not the default.

## Consequences

- +3 days in the MVP (theft + shield + lock + cap + switch); first item on the cut list if the schedule slips (moves to Update 1).
- The pitch keeps both halves: "mix a cat with a shark... then steal your neighbour's egg before it hatches."
- Theft shares the grab-and-carry system with wild eggs, so it adds little new code.
