---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, luau, models, placement, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Roblox pivot gotcha verified by cloning and placing six models on 2026-08-16 (confidence: high): when a PrimaryPart is set, `Model:GetPivot()` returns the PrimaryPart's CFrame and IGNORES the WorldPivot property entirely. Setting PrimaryPart to a floor-contact part (a plinth) puts the pivot at that part's CENTRE, half a stud above the floor, so `PivotTo(groundCFrame)` buries the model. Fix: clear PrimaryPart and set WorldPivot to the bounding box's bottom-centre.

## The behaviour (verified, confidence: high)
- `Model:GetPivot()` returns the PrimaryPart's CFrame when a PrimaryPart is set.
- The WorldPivot property is entirely ignored in that case.

## Why it bites
- Setting PrimaryPart to a model's floor-contact part (a plinth) puts the pivot at that part's CENTRE, half a stud above the floor.
- `PivotTo(groundCFrame)` then buries the model by half a stud.
- Measured offsets (confidence: high): 0.37 studs for the machines, 0.43 for a larger model, 1.14 for a parcel.

## The fix (verified, confidence: high)
- Clear PrimaryPart.
- Set WorldPivot to the bounding box's bottom-centre:
```luau
local cf, size = model:GetBoundingBox()
model.WorldPivot = CFrame.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
```
- PrimaryPart is legacy for pivot purposes anyway, since SetPrimaryPartCFrame is deprecated in favour of PivotTo.
- Verified by cloning six models and placing with a bare `PivotTo`: all landed at bottomY = 0.000.

## Related
- [[Knowledge/Roblox MeshParts ignore vertex colours from imported meshes]] - imported/generated models need per-part and per-pivot post-processing.
- [[Knowledge/Generative 3D asset sets fail as a set, not as individual assets]] - placing a whole set on a floor exposes pivot errors set-wide.
- [[Magic Mailroom]]