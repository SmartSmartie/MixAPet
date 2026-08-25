---
date: 2026-08-17
type: synthesis
tags: [synthesis, roblox, luau, testing, ftue, reference]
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
A test suite wired to run automatically on server start will, if its specs bind to the first live player, silently play the game on a real account: granting items, unlocking progression, and spawning entities. It presents to the owner as ERRATIC GAMEPLAY, not as a test problem, so the diagnosis goes to the wrong subsystem. It also destroys the fresh-profile state that FTUE and onboarding gates are defined against. Observed in Roblox Studio on 2026-08-17 (confidence: high, reproduced and fixed).

## How it presented
The owner reported: "the machines like disappear all of a sudden then show up again when I change them, the boxes dont work properly too."

Neither symptom sounded like a test problem. Both were.

## The mechanism
- `ServerScriptService.RunTests` was a bare `require(SSS.Tests.RunAll)()` - unconditional, on every Play.
- Specs resolved their subject as `Players:GetPlayers()[1]`, i.e. the real player, whenever one was present.
- The specs then: granted all five machines to that profile, unlocked its chain slots, looped remove/place on the chain (each accepted commit re-rendering the world), and spawned and delivered packages on the account.
- Accumulated damage on a real profile: **425540 coins, 5 machines, 5 unlocked slots**, where a fresh player should have 0 coins, 2 machines and 2 slots.

## Why it is worse than it first looks
1. **Misattribution.** The visible symptom is in the world (models, parcels), so the investigation starts in the rendering and gameplay layer. The cause is in the test harness, which nobody suspects because tests are "green".
2. **It silently invalidates onboarding metrics.** The project's Stage 3 gate is defined as *a fresh player, zero guidance, discovery under 3 minutes*. That gate was unmeasurable for as long as this ran, and nothing reported an error - the profile just was not fresh any more.
3. **Green tests are not evidence of a clean environment.** 181 assertions passed the whole time. The suite was correct; its SIDE EFFECTS were the defect.

## The fix (both halves are needed)
- **Gate the runner.** Now checks a `ServerScriptService` attribute `RunTests`, default `false`. Running the suite is an explicit, reversible toggle.
- **Make specs use synthetic ids.** A spec that binds to whoever happens to be online is also join-timing dependent: one spec failed `NOT_AT_MACHINE` because `ProductionService:runRoute` enforces character proximity for real players, and the join landed mid-suite. Synthetic user ids remove both the mutation and the race.

## Generalised lesson
- A test harness with ambient side effects on shared/live state is a production hazard even when every assertion passes.
- Prefer synthetic fixtures over "whatever subject is available at runtime" - the convenience binding is exactly what makes the blast radius real.
- If a doc already warns that something is a hazard, that is not mitigation. This project's `docs/STUDIO_SYNC.md` had already called this Script "a production hazard in its own right", and it fired anyway.

## Related
- [[Knowledge/Rebuilding unchanged instances on every state change reads as a flicker bug]] - the other half of the same owner bug report.
- [[Knowledge/Event-triggered rewards need a state-based repair for existing accounts]] - the same class of problem in the other direction: state that drifted out of the shape the design assumes.
- [[Magic Mailroom]]
