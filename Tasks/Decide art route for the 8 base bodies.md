---
date: 2026-08-25
type: task
tags:
  - task
  - roblox
  - art
status: waiting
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

- TBD - waiting on [[Run readability test with 5 testers]]
