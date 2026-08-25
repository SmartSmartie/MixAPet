---
date: 2026-08-18
type: synthesis
tags: [synthesis, roblox, testing, client, rendering, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note from [[Magic Mailroom]], 2026-08-18 (confidence: high): when a client renderer caps how many entities it draws, a FAKE entity injected for testing (e.g. a synthetic `PackageSpawned` event fired at the client) silently lands in the "tracked but not drawn" overflow if real entities already fill the cap - the test probe then reports "model never appeared" and the fix under test looks broken when it is fine. Verify client rendering in a CLEAN session, early, before real state fills the cap.

## The behaviour (verified, confidence: high)
- Magic Mailroom's `PackageVisual` draws at most `PACKAGE_SPAWN_CAP` (12) models; further packages are tracked in an `undrawn` table (state is never lossy, rendering is).
- After a test-suite run in the same Play session, the owner's real parcels filled all 12 draw slots.
- A fake `PackageSpawned` fired from the server landed in `undrawn`: no model in Workspace, nothing to poll, probe returned "model never appeared".

## Why it is nasty (confidence: high)
- The overflow behaviour is CORRECT program behaviour (a deliberate render cap), so nothing warns.
- The natural reading of the probe result is "my new code broke spawning" - a false negative that indicts the change under test rather than the test environment.

## Correct technique
- Run client-rendering verification in a FRESH Play session (no suite beforehand), within the first spawner ticks, while the cap has headroom.
- Alternatively, clear or sell real entities first so the fake is promoted into a draw slot - but a clean session is simpler and has no side effects.

## Related
- [[Knowledge/Rebuilding unchanged instances on every state change reads as a flicker bug]] - same renderer, different lesson.
- [[Magic Mailroom]]
