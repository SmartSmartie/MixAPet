---
date: 2026-08-25
type: task
tags:
  - task
  - roblox
  - playtest
status: in-progress
project: "[[Mix a Pet]]"
job: Personal
requested_by: Yasin
due: TBD
priority: critical
depends_on: "[[Build Mixer prototype grey-box]]"
ai-first: true
---

# Run readability test with 5 testers

> **For future agent:** The pass/fail gate for [[Mix a Pet]]'s hybrid model. Yasin committed on 2026-08-25 to finding at least 5 testers aged 9-16. The test is run on the grey-box from [[Build Mixer prototype grey-box]], on phones, with no instructions, and repeated once after the art pass. A fail means switching to the fallback model in [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]] before writing any theft code.

## Protocol

- Phones, not PCs; watch silently; screen-record; 10 minutes each; no explanations
- Afterwards, show five hybrids and ask "which two pets made this one?"; then ask "what would you mix next?"
- Also show one Common and one Legendary side by side and ask "which one is rarer?" (checks the tier visual layer)

## Pass criteria (5 testers)

- >= 4 of 5 start a second mix unprompted within 60 s
- >= 4 of 5 name both parents of the hybrids shown
- >= 1 says some form of "what if I mix X with Y"
- Bonus: 5 of 5 pick the Legendary as rarer instantly

## Fail

- Hybrids read as random junk, or nobody mixes twice -> fallback to egg-species + mutations model; do not build theft first

## Results

- TBD - not run yet (as of 2026-08-25)
