---
date: 2026-08-16
type: synthesis
tags: [synthesis, git, roblox, workflow, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Operational note on a git workflow failure observed in the [[Magic Mailroom]] repo on 2026-08-16 (confidence: high): `git add -A` run while a Studio export was still writing captured a `.rbxm` mid-write at 6230 bytes. The truncated file still had a valid `<roblox!` magic header and a plausible size - coincidentally the exact size of a different finished model - so nothing flagged it; it would only surface when someone tried to restore from it. Do not blanket-stage while another process is writing into the working tree, and verify binary artifact sizes against expected content rather than trusting header validity.

## The incident (verified, confidence: high)
- `git add -A` was run while a Studio export was still writing.
- It captured a `.rbxm` mid-write at 6230 bytes.

## Why it was not caught (confidence: stated)
- The truncated file still had a valid `<roblox!` magic header.
- Its size was plausible - coincidentally the exact size of a different finished model.
- Nothing flagged it; it would only have surfaced when someone tried to restore from it.

## The rule (confidence: stated)
- Do not blanket-stage while another process is writing into the working tree.
- Verify binary artifact sizes against expected content rather than trusting header validity.

## Related
- [[Magic Mailroom]]