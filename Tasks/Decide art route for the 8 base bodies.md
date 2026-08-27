---
date: 2026-08-25
type: task
tags:
  - task
  - roblox
  - art
status: done
project: "[[Mix a Pet]]"
job: Personal
requested_by: Yasin
due: TBD
priority: important
depends_on: "[[Run readability test with 5 testers]]"
ai-first: true
---

# Decide art route for the 8 base bodies

> **For future agent:** Deferred decision for [[Mix a Pet]]. The 8 base bodies (Cat, Frog, Bee, Mushroom, Robot, Ghost, Shark, Dragon) are the only real art in the game; everything else is assembled or an effect. The route - self-made blob bodies in Studio/Blender, a low-poly asset pack, or a commission - is chosen after the grey-box readability test, because the test shows how much silhouette matters. Budget is under 5,000 Robux and the thumbnail commission has first claim on it.

## Options

- **Self-made** (Studio primitives -> Blender blobs): free, matches the 5-day assembler estimate, silhouette control
- **Asset pack** (Toolbox / low-poly animal packs): faster, but attachment standardisation is still needed and mixed styles hurt readability; never use ripped models
- **Commission**: best quality, competes with the thumbnail for the budget

## Constraints

- All bodies share the attachment set (head-top, face, back, tail)
- <= 10 parts / ~2k triangles each; no rig, no animations (TweenService only)
- Silhouette complexity follows tier: Common one feature, Epic two, Legendary three

## Decision

- **DECIDED 2026-08-27: Commission the 8 bodies** (+ the 8 signature accessories) from one artist, under the hard technical contract in [[ADR-2026-08-27 - Commission the 8 base bodies]] (no textures, semantic part segmentation, budgets, attachment landmarks, source files included, per-additional-body quote up front).
- Context: the gate passed on primitives ([[Gate result - readability test passed on layout greybox-v1]]), so primitives remain the interim state and the fallback; Week 3 dev is not blocked.
- Next concrete step: find/select the artist and get the quote (8 bodies + 8 accessories + per-body price for future species), checked against the <5K Robux budget after the thumbnail's first claim.
