---
date: 2026-08-16
type: synthesis
tags: [synthesis, 3d, generative, prompting, roblox, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on prompting generative 3D tools, learned while building [[Magic Mailroom]] machines on 2026-08-16 (confidence: high): generators handle negation poorly and sometimes produce the thing being forbidden - "not a tank" summons a tank. Keep prompts purely positive descriptions and move every prohibition into a separate REJECT-IF checklist that a human checks after generation.

## The behaviour (verified, confidence: high)
- Generators handle negation poorly.
- They sometimes produce the thing being forbidden: "not a tank" summons a tank.

## The rule (confidence: stated)
- Keep prompts purely positive descriptions.
- Move every prohibition into a separate REJECT-IF checklist.
- A human checks the checklist after generation.

## Related
- [[Knowledge/Generative 3D asset sets fail as a set, not as individual assets]] - the same pipeline produces the assets to be checked.
- [[Magic Mailroom]]