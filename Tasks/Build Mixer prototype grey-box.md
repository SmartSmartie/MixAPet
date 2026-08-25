---
date: 2026-08-25
type: task
tags:
  - task
  - roblox
status: in-progress
project: "[[Mix a Pet]]"
job: Personal
requested_by: Yasin
due: TBD
priority: critical
ai-first: true
---

# Build Mixer prototype grey-box

> **For future agent:** This is the first thing built for [[Mix a Pet]] and the gate for everything else. It is a grey-box Roblox place containing only the Mixer reveal: two placeholder bodies made from Studio primitives, two accessories, the recipe table, the procedural assembler (body from A, palette from B, one accessory from each) and the hatch reveal (crack, toast, portmanteau name). No plot, no economy, no theft, no UI beyond a two-slot picker. It exists to run [[Run readability test with 5 testers]].

## Scope (build only this)

- 2 base bodies from spheres/cylinders (e.g. Cat, Shark), each with the shared attachment set: head-top, face, back, tail
- 2 signature accessories (cat ears, shark fin) snapping onto those attachments; per-body scale table
- Recipe table: ordered pair -> species name (prefix/suffix table + override list)
- Assembler: builds the hybrid model at runtime; palette from parent B
- Reveal: egg shakes, cracks, bursts, card slides in with name + both parents' faces (ViewportFrame renders)
- Free eggs on a pad; a Mix button; nothing else

## Done when

- A tester can hatch two pets and mix them with zero instructions
- The reveal runs end to end on a phone
- Five hybrids can be shown side by side for the parent-recognition question

## Links

- Decision this validates: [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]
- Test protocol: [[Run readability test with 5 testers]]
- Design: [[Mix a Pet - Design Document v2]] section 10
