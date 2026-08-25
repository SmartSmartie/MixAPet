---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, materials, neon, 3d, art, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on tuning Roblox Neon material colours, learned over two Studio passes on 2026-08-16 (confidence: high): Neon ADDS brightness on top of the part colour, so the authored colour must sit BELOW the appearance you want or the result lands past it, on white. Rule of thumb: for Neon, author about 30% darker than the hue you want to see. The one exception is anything meant to look white-hot (embers, flames) - blown-out white-hot is correct for fire, while blown-out white on an identity indicator is just an indicator you cannot identify.

## Why (verified, confidence: high)
- Neon adds brightness on top of the part colour.
- The input must sit BELOW the target appearance, or the result lands past it, on white.

## Evidence - two passes (confidence: high)
- Pass one: saturated the indicator panels toward each machine's accent colour. Result: they still read white (cyan machine) and pink (violet machine).
- Pass two: authored the panels about 30% DARKER than the accent. Result: five panels read as five distinct colours.

## Rule of thumb
- For Neon, author about 30% darker than the hue you want to see.

## The one exception
- Anything meant to look white-hot (embers, flames) should stay bright.
- Blown-out white-hot is correct for fire; blown-out white on an identity indicator is just an indicator you cannot identify.

## Related
- [[Knowledge/Roblox MeshParts ignore vertex colours from imported meshes]] - colour must be re-applied to imported meshes, which is where the Neon tuning lives.
- [[Knowledge/Generative 3D asset sets fail as a set, not as individual assets]] - indicator colours are part of the set-level identity.
- [[Magic Mailroom]]