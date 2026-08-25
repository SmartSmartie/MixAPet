---
date: 2026-08-16
type: synthesis
tags: [synthesis, 3d, generative, art, roblox, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on generative 3D asset pipelines, learned by producing five machines for [[Magic Mailroom]] on 2026-08-16 (confidence: high): the failure mode of a generative asset set is not a bad model, it is five models that are each fine and do not look like they came from the same game. Repeating a text style block across prompts drifts; a REFERENCE IMAGE does not. Fix: generate one asset first as a "style seed", then generate every other asset from ITS RENDER as a reference image.

## The failure mode (verified, confidence: high)
- The failure mode of a generative asset pipeline is not a bad model.
- It is five models that are each fine and do not look like they came from the same game.
- Acceptance criterion: "do these look like siblings", judged on the SET side by side, never on the individual asset.

## The fix: style seed + reference images
- Repeating a text style block across prompts drifts.
- A REFERENCE IMAGE does not.
- Generate one asset first as a "style seed", then generate every other asset from ITS RENDER as a reference image.

## Measurable evidence it worked (confidence: stated)
- Five machines shipped the SAME Roblox mesh asset ids for their shared chassis parts: `plinth_lower` (asset id `133573265360765`), `plinth_main`, `plinth_lip`, `panel_frame`, `indicator_panel`.
- The second machine additionally reused the first's crossbeam, piston housing, arm, head and anvil.

## Related
- [[Knowledge/Roblox MeshParts ignore vertex colours from imported meshes]] - the shared chassis parts also need re-colouring after import.
- [[Knowledge/Prohibitions belong outside a generative prompt]] - keep the style prompts purely positive.
- [[Knowledge/Roblox Neon needs colours authored darker than the target appearance]] - the accent colours on those panels.
- [[Magic Mailroom]]