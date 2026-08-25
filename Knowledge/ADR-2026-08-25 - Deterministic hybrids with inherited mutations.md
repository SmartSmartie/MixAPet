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
  - "[[ADR-2026-08-25 - Egg-only theft with kill switch]]"
  - "[[Build Mixer prototype grey-box]]"
  - "[[Run readability test with 5 testers]]"
sources:
  - "https://mewgenics.wiki.gg/wiki/Breeding"
confidence: high
ai-first: true
---

# ADR-2026-08-25 - Deterministic hybrids with inherited mutations

> **For future agent:** On 2026-08-25 Yasin decided that in [[Mix a Pet]] mixing two base species always yields the same named hybrid species (Cat + Shark = Shargon), assembled procedurally from parts, with mutations inherited on top. This is conditional: if the grey-box prototype misses 70% parent-recognition with testers, the fallback is run 1's model (hand-tinted species from eggs, mutations only, hidden "Secret" recipes). The prototype gate is the single most important test in the project.

## Context

- Run 1 proposed species from eggs + inherited mutations + a few hidden Secret recipes. Run 3 proposed any-two-species-make-a-new-species with a procedural pet builder.
- Deterministic hybrids give a nameable, indexable, discoverable-first species list (first-discovery credits, "ALL 64" videos, community wikis) - the strongest virality item in either run.
- The risk is readability: with medium building skill, hybrids assembled from parts may look like random junk, which kills the "I want that" loop. Mewgenics (Feb 2026) proves inherited-trait breeding as a mechanic; its readability comes from strong body-part silhouettes (source: https://mewgenics.wiki.gg/wiki/Breeding, confidence: high).

## Decision

1. **Assembly rule:** body from parent A, palette from parent B, one signature accessory from each parent. Ordered pairs are distinct (Cat+Shark != Shark+Cat), so 8 base species = 8 + 56 = **64 species at launch**; each weekly base species adds 17.
2. **Mutations inherit on top** (run 3's rule): 50% per parent; 100% if both parents share it, with a 25% chance to step up one tier; pass-down decays 10% per generation; max 3 stacked; 42 variants per species -> 2,688 distinct pets at launch.
3. **Hybrid x hybrid never makes a new species** - it re-rolls mutations on parent A's species. Generation number is cosmetic. This keeps the species list deterministic.
4. **Tri-Mix** (Rebirth 1): hybrid + base species -> curated Secret species from a hidden recipe table (run 1's Secret idea survives here).
5. **Visual channels are separate:** tier = nameplate colour + pedestal glow + base size + aura; mutation = body material/particles; parentage = body + accessories. Silhouette complexity follows tier when building the 8 bodies (Common one feature, Epic two, Legendary three).
6. **Gate:** the grey-box Mixer prototype must pass with 5 testers aged 9-16 on phones: >=4/5 start a second mix unprompted within 60 s, >=4/5 can name both parents of a hybrid, >=1 says "what if I mix X with Y". Fail -> fallback model before any theft code is written.

## Alternatives considered

- **Egg species + mutations only (run 1)** - cheapest art, lowest risk, weaker "nobody has seen this" moment. Kept as the fallback.
- **Decide after prototype with both rules** - rejected as the default because building two assemblers doubles the prototype week; the fallback is cheap to switch to if the gate fails.

## Consequences

- The procedural assembler (5 days) is the schedule risk and is built first.
- Hand-made assets stay small: 8 bodies, 8 accessories, 8 palettes as data, 6 effects, world props. Index cards and eggshell parent faces are ViewportFrame renders.
- Names come from a per-species prefix/suffix table with an override list.
- Golden and Rainbow mutations override parent B's palette, so those pets lose one readability cue (accessories still carry it) - same compromise as Grow a Garden's Gold/Rainbow crops.
