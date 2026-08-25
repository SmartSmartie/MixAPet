---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, studio, geometry, testing, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a geometry-audit flaw hit in [[Magic Mailroom]] on 2026-08-16 (confidence: high): an audit that checks CENTRE POINTS misses anything hanging off an edge. A geometry check reported "GEOMETRY OK" while SpawnLocation overhung the plot by 2 studs. Extent (min/max per axis) checks catch overhang; centre checks do not.

## The bug (verified, confidence: high)
- A geometry audit checked only centre points.
- It reported "GEOMETRY OK" while SpawnLocation overhung the plot by 2 studs.
- Centre points were inside the plot; the extents were not.

## Why it is nasty (confidence: high)
- The audit passes, so the layout is trusted.
- Anything large relative to its centre, or with a heavy base and a long limb, looks fine while its extents collide with or overflow neighbours.

## Correct technique
- Check EXTENTS (min/max per axis of each instance's bounds), not just centre points, when auditing layout/geometry.

## Related
- [[Magic Mailroom]]