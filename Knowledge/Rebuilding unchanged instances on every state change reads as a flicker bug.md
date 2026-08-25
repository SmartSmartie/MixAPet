---
date: 2026-08-17
type: synthesis
tags: [synthesis, roblox, performance, rendering, reference]
sources:
  - "[[Magic Mailroom]]"
  - "[[Dev Logs/2026-08-17 - Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
A "re-render from authoritative state" function that unconditionally destroys and re-clones every child on every edit is correct in behaviour and wrong in feel: `Destroy` is immediate and `Clone` is not, so the user sees the whole scene vanish and pop back. The fix is to make the render idempotent - reuse anything already correct, matched on a stable ATTRIBUTE rather than on instance name. Diagnosed and fixed in Roblox Studio on 2026-08-17 (confidence: high, owner-confirmed after the fix).

## The shape of the bug
- `PlotService:renderChain(userId)` ran after every accepted chain edit and looped the slots, calling `placeModel(index, machineId)` for each occupied one.
- `placeModel` was unconditional: `clearSlot(index)` -> `existing:Destroy()` -> `master:Clone()`.
- So moving ONE machine tore down and rebuilt ALL of them, including the ones that had not changed.

## Why it was visible rather than merely wasteful
Measured on the live plot: **324 MeshParts** across five models (Fire Stamper 81, Ice Stamper 72, Growth Chamber 62, Magic Scanner 57, Golden Press 52). Each edit destroyed and re-created all 324, plus a `PivotTo`, an attribute write, and a descendant loop setting `Anchored`/`CanCollide`/`CanTouch`/`CanQuery` per part.

The owner reported it as: "the machines like disappear all of a sudden then show up again when I change them."

## Why the placement made it worse than a generic perf issue
The re-render fired on REORDERING - which this project's own ADR-011 calls "the primary verb of the game". The worst visual artifact in the build was attached to its single most-used action, so every player would meet it in the first minute.

## The fix
Guard the reuse case before falling through to the destroy-and-clone path:

- An existing instance is reusable if it is still parented AND its identity attribute matches what the slot should hold.
- Match on the **attribute**, not the instance name. In this project `MachineId` is the entire contract between gameplay code and geometry (so an asset swap needs zero code changes); a name can be rewritten by anything that touches the instance, so name-matching would reintroduce the rebuild silently.

## Generalised lesson
- "Rebuild everything from authoritative state" is the right MODEL and often the wrong IMPLEMENTATION. Keep the model; make the write idempotent.
- Diffing does not have to be clever: "is the thing already correct?" is usually enough, and is far cheaper than a general reconciliation algorithm.
- Match reuse on a stable identity field that the system already treats as a contract, not on a display name.

## Related
- [[Knowledge/An auto-running test suite mutates live player state]] - the other half of the same owner bug report; both were reported in one sentence.
- [[Knowledge/A ClickDetector on one part of a multi-part model only makes that part clickable]] - the other instance-identity gotcha on these same models.
- [[Magic Mailroom]]
