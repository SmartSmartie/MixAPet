---
date: 2026-08-27
type: note
tags:
  - playtest
  - gate
  - roblox
  - mix-a-pet
project: "[[Mix a Pet]]"
confidence: high
ai-first: true
---

# Gate result - readability test PASSED on layout greybox-v1

> **For future agent:** The design's central bet - that a kid can read both parents off a hybrid assembled as body-from-A + palette-from-B + one signature accessory from each ([[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]) - was tested on 2026-08-27 and **PASSED on layout greybox-v1**. This lifts the gate freeze: the art route decision, egg-theft code and hybrid-identity UI are now unblocked. The protocol requires ONE repeat post-art; do not treat that repeat as optional.

## Protocol as run

5 testers aged 9-16, on phones, watched silently, 10 minutes each, zero explanations - per [[Run readability test with 5 testers]] / design doc s10. Grey-box with the five real bodies (Cat, Shark, Frog, Bee, Dragon - [[Dev Logs/2026-08-25 - Five real gate bodies]]); staged hybrids shown: Shargon, Frocat, Beegon, Sharfrog, Dracat.

## Results vs pass criteria

| Criterion | Threshold | Result | Verdict |
|---|---|---|---|
| Second mix unprompted within 60 s | >= 4/5 | **5/5** | PASS |
| Named BOTH parents of the shown hybrids | >= 4/5 | **4/5** | PASS |
| Spontaneous "what if I mix X with Y" | >= 1 | **yes** | PASS |
| Probe: Common x Epic hybrid "leans" to the rarer parent | signal only | **felt by testers** | good signal |

**GATE: PASSED (all three criteria met, no rationalising needed).**

## Evidence gap

The per-tester **funnel reports were not captured** (the handoff called them "the instrument": stall markers + FTUE budgets). The pass stands on the observed criteria above, but there is no stall/budget data from these runs. For the **post-art re-test**: capture the funnel output per tester before anything else - it is printed automatically; someone just has to save the Output log.

## What this unlocks (previously gate-frozen)

- [[Decide art route for the 8 base bodies]] - now unblocked, next decision
- Egg-only theft code ([[ADR-2026-08-25 - Egg-only theft with kill switch]])
- Hybrid-identity UI (Index shell, discovery credits)
- Week 3 of [[Mix a Pet - Build Plan v1]]: all 64 species + full Mixer + Index

## What stays true

- The readability test repeats ONCE after the art pass (same protocol, same criteria).
- The one near-miss channel: parent naming was 4/5, not 5/5 - when choosing the art route, favour whatever strengthens per-species silhouettes (watch item from the sweep: Frog/Bee hybrids are the smallest on phone screens).
