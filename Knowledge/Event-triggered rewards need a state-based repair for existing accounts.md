---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, luau, game-design, persistence, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a live-economy bug class hit in [[Magic Mailroom]] on 2026-08-16 (confidence: high): a reward granted on a one-time EVENT (the player's FIRST discovery) can never reach any profile for whom that event is already in the past. The third chain slot was granted on first discovery, so any existing profile - reproduced with four discoveries and two slots - could never earn it. Fix: reconcile with a state-based repair that asks "what should this profile have" rather than "what happened to it", making it idempotent.

## The bug (verified, confidence: high)
- The third chain slot was granted on a player's FIRST discovery - an event that happens once in a profile's life.
- Any profile that already had discoveries could NEVER receive it.
- Reproduced on a real profile: four discoveries, two slots.
- Not an edge case here: ADR-010/D12 forbids prestige from resetting discoveries, so every returning player and every prestiged player is already in that state.

## Why it is nasty (confidence: high)
- The grant path is correct for NEW accounts, so the code reads right.
- The failure only shows on pre-existing or migrated accounts - exactly the accounts real releases depend on.
- It is silent: the player simply never gets the slot and has no way to know a reward existed.

## Correct technique
- Grant-on-event must be paired with a state-based reconcile that repairs existing accounts.
- `reconcileEarnedSlots` asks "what should this profile have" (computed from durable state) rather than "what happened to it" (a one-time event), so running it twice is harmless (idempotent).
- Design rule: anything reachable by an account that missed an event needs a state-derived repair path.

## Related
- [[Magic Mailroom]]
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - another silent, unverified-state failure class from the same project.