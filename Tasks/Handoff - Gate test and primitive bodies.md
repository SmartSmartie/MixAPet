---
date: 2026-08-25
type: task
tags:
  - task
  - handoff
  - roblox
  - mix-a-pet
project: "[[Mix a Pet]]"
status: done
ai-first: true
---

# Handoff - Gate test and primitive bodies

> **DONE 2026-08-27:** Job 1 shipped 2026-08-25 ([[Dev Logs/2026-08-25 - Five real gate bodies]], suite 76 green). Job 2's gate run happened and **PASSED on layout greybox-v1** - see [[Gate result - readability test passed on layout greybox-v1]] (funnel reports were not captured; owed at the post-art re-test). The gate freeze is lifted; next is the "After both jobs" section plus [[Decide art route for the 8 base bodies]].

> **For future agent:** Start-here note for the next session. Two jobs, in order: (1) build 3 more Studio-primitive pet bodies so the readability gate tests the design instead of my Blob placeholder, (2) support the gate run itself. Read `AGENTS.md` first; the standing rules (repo is source of truth, suite green, ship visible, CAPS commits, dev log) all apply. Current state: Week 1 + Week 2's model-agnostic slice are DONE and pushed (see [[Dev Logs/2026-08-25 - Week 2 data layer and plot loop]] and the fix entries after it in [[Logs/2026-08-25]]). Suite: 68 assertions ALL GREEN. The gate line holds: NO final-art route, NO theft code, NO hybrid-identity UI until the gate passes.

## State snapshot (2026-08-25, end of session)

- **Published:** placeId `116744109322195`. WARNING 1: Studio shows the name as "Ein Haustier mischen" (German) - verify on the Creator Dashboard that the experience's SOURCE name is **Mix a Pet** (the searchable English name is the design's claim; rename if Roblox picked up a locale). WARNING 2: DataStores still 403 from Studio - Yasin must flip **Game Settings -> Security -> "Enable Studio Access to API Services"**, after which the `MEMORY STORE ACTIVE` warning disappears and persistence is real. Verify a rejoin keeps pets before the gate run.
- **Playable loop:** free pad (starter Cat -> Frog, then inert) -> pedestals earn (mutation multipliers apply) -> wild Meadow eggs via 6-stud proximity carry -> plot-line delivery -> Basic shop ($25, odds card, spatial re-arm) -> priced pedestals ($50..$100K, buy-by-touch, Box auto-promotion, best-earner placement) -> Mixer (two-slot picker, 15 s Common timer, parent minis on shell, portmanteau reveal, discovery toast, funnel complete).
- **Bodies:** Cat + Shark are real primitives; the other six use the Blob fallback (`PetAssembler.BODY_BUILDERS`).
- **Suite:** 68 green. Run: serve `dev.project.json`, set `RunTests = true` attribute on ServerScriptService, Play. Beware: `execute_luau` re-runs report 2 false Registry failures (own module cache - vault note); trust the gated run's summary.
- **MCP traps already hit this project:** screen_capture in Play times out often (use client `execute_luau` geometry reads); `task.delay` in an exec VM dies at return; `StudsOffsetWorldSpace` rotates with the adornee (use `StudsOffset` on rotated parts); Touched never fires on small non-colliding parts (use proximity sweeps); Touched/TouchEnded pairs are asymmetric (use spatial re-arm, never contact counters).

## Job 1: three primitive bodies (Frog, Bee, Dragon) + accessories

WHY: the gate shows testers five hybrids and asks them to name both parents. With one real pair (Cat, Shark) the test measures the Blob, not the assembly rule (body from A, palette from B, one signature accessory from each - [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]).

- **This is Week 1 assembler scope, NOT the frozen art route.** Studio primitives only (Part/WedgePart), same style as `buildCatBody`/`buildSharkBody` in `src/server/Systems/PetAssembler.luau`.
- Budgets (Art pipeline rules): body <= 3 parts, accessory 1-2 parts, min feature 0.5 studs, shared attachments `HeadTop/Face/Back/Tail`, semantic part names (`body`, `belly`, `nose`, `tail` - `SECONDARY_PARTS` paints by name), rest on y=0, root = `body`.
- Silhouette complexity follows tier: Frog (Common) ONE feature (squat body + big eye bulges), Bee (Uncommon) one-two (round + wings), Dragon (Legendary) THREE (horns + wings + tail). Accessories to build: `FrogEyes` (HeadTop), `BeeWings` (Back), `DragonHorns` (HeadTop) - replace their `buildCrest` fallbacks in `ACCESSORY_BUILDERS`; add per-body entries to `ACCESSORY_SCALE`.
- Readability check after building: assemble all ordered pairs of the 5 real bodies via a scripted sweep (25 combos incl. re-rolls), screenshot in Edit by placing them in a grid, judge "do these look like siblings? can you tell body-parent from accessory-parent?" - [[Generative 3D asset sets fail as a set, not as individual assets]] applies to hand-built sets too.
- Suite: add assertions that all 5 real bodies build with the 4 attachments present (a `PetAssemblerSpec` does not exist yet - create it; assembling in a spec is fine, it is Instance-creating but Play-mode only).
- Gate hybrids to stage for the test (design-relevant, all real-body pairs): Cat|Shark (Shargon, the thumbnail), Frog|Cat (Frocat, the FTUE hybrid), Bee|Dragon, Shark|Frog, Dragon|Cat. Check their portmanteaus read well; add `NameOverrides` rows for any that stutter.

## Job 2: the gate run

Protocol ([[Run readability test with 5 testers]], design doc s10): 5 testers aged 9-16, PHONES, watch silently, screen-record, 10 minutes each, zero explanations. Once on the grey-box; repeat post-art later.

- **PASS =** >=4/5 start a second mix unprompted within 60 s AND >=4/5 correctly name both parents when shown five hybrids AND >=1 spontaneous "what if I mix X with Y". Also probe rarer-of-two: show a Common x Epic hybrid, ask which side it leans - the tier system needs players to feel "rarer parent matters".
- **FAIL =>** fallback to egg-species + mutations ([[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]] documents the fallback), rebuild the reveal, re-test BEFORE any Week 3 art/species work. Do not rationalise a 3/5.
- Agent's part before testers arrive: wipe-profile path (a fresh DataStore key per tester - simplest: a `ResetProfile` dev-only server command or test on a fresh account), verify funnel report prints per tester (it is the instrument: stall markers + budgets), verify FTUE budgets on a wiped profile via MCP (hatch < 90 s, first_mix < 180 s), and a phone-resolution device-sim pass on the five staged hybrids' nameplates.
- Record the result in the vault as "passed/failed on layout greybox-v1" with the funnel reports attached (new note + board + [[Mix a Pet]] update).
- The funnel `claim` beat currently fires for ALL testers on join automatically; leave beats untouched during the gate week so runs stay comparable.

## After both jobs (still gate-frozen)

OfflineProduction port (offline coins + Mixer timers that persist offline - the D1 hook, model-agnostic), then Index shell v0. The cut ladder and everything else: [[Mix a Pet - Build Plan v1]].
