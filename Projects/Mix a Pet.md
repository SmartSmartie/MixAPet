---
date: 2026-08-25
created: 2026-08-25
updated: 2026-08-27
type: project
tags:
  - project
  - roblox
  - game-design
status: active
job: Personal
repo: "C:\\Users\\yasin\\PycharmProjects\\MixAPet"
platform: Roblox
team: solo (Yasin) - strong Luau, medium building/UI, basic VFX
budget: under 5,000 Robux
timeline:
  - fact: "status: planning - design locked (v2), prototype not started"
    from: 2026-08-25
    until: 2026-08-27
    learned: 2026-08-25
  - fact: "status: active - readability gate PASSED on greybox-v1, freeze lifted, Week 3 unblocked"
    from: 2026-08-27
    until: present
    learned: 2026-08-27
related_projects:
  - "[[Magic Mailroom]]"
related_people: []
sources:
  - "https://claude.ai/code/artifact/008c428e-eaea-46c9-8055-e217e3d52001"
  - "[[Mix a Pet - Design Document v2]]"
  - "[[2026-08-25 - Mix a Pet run 3 (independent run, verbatim)]]"
confidence: high
ai-first: true
---

# Mix a Pet

> **For future agent:** Mix a Pet is Yasin's solo Roblox game project, chosen on 2026-08-25 as the winner of a structured "viral Roblox game idea" process run twice independently (scores 85 and 86 / 95). It is a hatch-and-collect tycoon where any two pets put in a **Mixer** produce a deterministic new hybrid species (Cat + Shark = Shargon) that inherits both parents' mutations; only incubating eggs can be stolen, never pets. The full design lives in [[Mix a Pet - Design Document v2]]; this note holds status, decisions, scope and next steps. Nothing has been built yet as of 2026-08-25.

## Status (as of 2026-08-27)

- **Phase:** GATE PASSED on layout greybox-v1 (2026-08-27) - the readability bet is validated; Weeks 1-2 + the five real gate bodies are shipped (suite 76 green). Week 3 of [[Mix a Pet - Build Plan v1]] is unblocked: all 64 species, full Mixer, Index.
- **Gate freeze LIFTED:** art route, egg-theft code and hybrid-identity UI may now be built - [[Gate result - readability test passed on layout greybox-v1]]. The readability test repeats ONCE post-art (funnel reports must be captured that time).
- **Art route DECIDED (2026-08-27): commission** - [[ADR-2026-08-27 - Commission the 8 base bodies]]. Primitives stay interim + fallback; Week 3 dev proceeds unblocked. Next: artist selection + quote.
- **No launch date** - replaced by a stop rule: MVP is "done" when the 39-day list is checked off and the prototype gate has passed; a 2-week quiet soft launch measured against the KPI table then decides polish vs content
- **Published design doc (HTML):** https://claude.ai/code/artifact/008c428e-eaea-46c9-8055-e217e3d52001 (private artifact, redeployed as v2.4 on 2026-08-25)

## One-line pitch

"Mix a cat with a shark and get a Shargon nobody has ever seen - with both parents' mutations - then steal your neighbour's egg before it hatches."

Why this instead of the closest top game: *"Steal an Egg fuses copies; Mix a Pet makes new species - and only the egg can be stolen."*

## Key numbers (design targets, confidence: medium - all untested)

| Item | Value |
|---|---|
| Base species at launch | 8 (Cat, Frog, Bee, Mushroom, Robot, Ghost, Shark, Dragon) |
| Species at launch | 64 = 8 base + 56 ordered hybrids (body from parent A, palette from B) |
| Distinct pets at launch | 2,688 = 64 species x 42 mutation variants (6 mutations, up to 3 stacked) |
| Weekly content | +1 base species = +17 species = +714 variants, ~1 day of work (1 body, 1 accessory, 1 palette, 2 name syllables) |
| Server size | 8 players |
| Pedestals | 8 pads per plot: 2 lit at spawn, 6 purchasable ($50 -> $100K); Rebirth adds rows; Pet Box storage 20 slots |
| MVP estimate | 39 working days (~6 weeks at 6-7 days/week); ordered cut list reaches 34; **~7.5 days recoverable** by porting Magic Mailroom modules (see [[Reusable code from Magic Mailroom]]) |
| Hand-made assets | 8 bodies + 8 accessories + world props; everything else is assembled or an effect |
| Chase item | Void Tri-Mix (<0.05% of players expected) |

## Key decisions

All decided 2026-08-25 in conversation with Claude; rationale in the linked ADRs.

| Date | Decision | Where |
|---|---|---|
| 2026-08-25 | Build **Mix a Pet** (won two independent runs, 85 and 86 / 95); runner-up is a Ball x Pit conversion ("Pit Breaker / Pit Balls", 73-77) | [[Mix a Pet - Design Document v2]] Phase 3 |
| 2026-08-25 | **Egg-only theft with a server-level kill switch** in the MVP (not full Steal-a-Brainrot theft, not zero theft) | [[ADR-2026-08-25 - Egg-only theft with kill switch]] |
| 2026-08-25 | **Deterministic hybrids + inherited mutations**, assembled procedurally (body from A, palette from B, one accessory from each); fallback to egg-species model if the prototype misses 70% parent-recognition | [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]] |
| 2026-08-25 | Wild eggs (grab-and-carry) **and** a small Basic-egg shop; 8 players per server | Design doc, Run comparison |
| 2026-08-25 | Mutation inheritance uses run 3's rule: 50% per parent, 100% + 25% step-up if both parents share it; pass-down decays 10% per generation | Design doc s6 |
| 2026-08-25 | Index counts **species** for completion %; mutations are an optional badge shelf | Design doc s6 |
| 2026-08-25 | Visual language on separate channels: tier = nameplate colour + pedestal glow + base size + aura; mutation = body material/particles; parentage = body + accessories | Design doc s6 |
| 2026-08-25 | Shark moved to a 2% Meadow pond drop so the thumbnail hybrid (Shargon) is obtainable at launch; Reef zone deferred to Update 2 | Design doc s6 |
| 2026-08-25 | No launch date; stop rule + 2-week soft launch instead | Design doc s10 |
| 2026-08-25 | Art route (self-made blob bodies vs asset pack vs commission) deferred until after the grey-box test | Design doc s10 |
| 2026-08-25 | **Rojo, one-way sync; the repo is the source of truth**; Rokit-pinned toolchain; `dev.project.json` carries the gated test suite; agents follow `AGENTS.md`/`CLAUDE.md` | [[ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth]] |
| 2026-08-27 | **Commission the 8 base bodies + 8 accessories** (one artist, hard technical contract: untextured, semantically segmented, budgets, attachment landmarks, source files); primitives stay as interim + fallback; post-art re-test outranks the art | [[ADR-2026-08-27 - Commission the 8 base bodies]] |

## Open items

- [x] Toolchain decided: Rojo (2026-08-25) -> [[ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth]]
- [x] One-time setup done 2026-08-25 (local Claude Code ran it; suite 9/9 green)
- [ ] **git remote + first push**; move stray `MixAPet.rbxm` from the repo root; `/login` the Claude Code CLI
- [ ] Port reusable modules once the toolchain is decided -> [[Port reusable modules from Magic Mailroom]]
- [ ] Name check: search roblox.com directly for "Mix a Pet" before publishing the place (only unverified checklist item). Fallbacks: "Steal a Hybrid", "Hatch a Hybrid". Avoid "Steal a Pet" (BIG Games) and "Build a Pet" - both exist (as of 2026-08-25). -> [[Check Mix a Pet name on roblox.com]]
- [x] Readability gate run and PASSED on greybox-v1 (2026-08-27) -> [[Gate result - readability test passed on layout greybox-v1]]
- [x] Art route decided 2026-08-27: COMMISSION -> [[ADR-2026-08-27 - Commission the 8 base bodies]]
- [ ] Find the artist, get the quote (8 bodies + 8 accessories + per-body price), check against budget after thumbnail first claim
- [ ] Post-art readability re-test, WITH funnel reports captured -> [[Run readability test with 5 testers]]

## Market context (as of 2026-08-24, verify before reuse)

- Theft is the biggest wave on Roblox: Steal An Egg created 2026-07-25, 7/server, all-time peak 2,200,518 CCU on 2026-08-23, 93.6% likes (source: https://www.rolimons.com/game/107778070777162, confidence: stated)
- Garden/timer lane declining: Grow a Garden 2 fell #3 -> #8 (-66%) in Aug 2026 despite a month-long event (source: https://studiokrew.com/blog/top-roblox-games-august-2026/, confidence: stated)
- "+1 Speed" and "Clean all the Leaves" lanes get cloned within weeks (sources in the design doc)
- No breeding/genetics pet game found near the top charts (confidence: medium - "Breed An Animal" and "Merge Pets!" exist but showed no running servers on 2026-08-24)
- Roblox paid-random-items policy covers luck boosts, pity systems and indirect purchases; `PolicyService.ArePaidRandomItemsRestricted` users need an earnable/fixed-price alternative (source: https://create.roblox.com/docs/production/monetization/paid-random-items, confidence: stated)

## Build plan

[[Mix a Pet - Build Plan v1]] (2026-08-25): six weeks from toolchain-done to quiet launch, ~34 estimated days vs ~33 available, gate-first ordering. W1 Mixer grey-box -> W2 readability GATE + data layer + plots -> W3 all 64 species + full Mixer + Index -> W4 theft + Co-Mix + mobile UI -> W5 monetization + juice -> W6 gates + quiet publish -> 2-week soft launch measured against the KPI table (the stop rule). Cut ladder: theft -> U1, Co-Mix -> U1, 6 species, Wanted board -> U1; never cut gates, funnel, data layer, odds, suite.

## Carried over from Magic Mailroom (2026-08-25)

Yasin's previous Roblox project ([[Magic Mailroom]], 14-22 Aug 2026, archived) was mined on 2026-08-25. What applies here:

- **Rules:** [[Lessons from Magic Mailroom for Mix a Pet]] - 16 workflow rules with cited incidents; the two that matter most: use a real file sync (Rojo) and ship something visible every session.
- **Code:** [[Reusable code from Magic Mailroom]] - Registry/remotes skeleton, RateLimiter, SessionService, OfflineProduction, PlotService plot instancing, AnalyticsService funnel, test harness ≈ 7.5 days saved; the old data layer is NOT ported (no session lock, data-loss bugs).
- **Facts:** [[Roblox platform and monetization facts (Aug 2026)]] - Creator Rewards, DevEx, paid-random-items, Managed Pricing, discovery algorithm.
- **Tooling:** [[Roblox Studio MCP and toolchain traps]] - the MCP cannot save the place or drive prompts/3D clicks; a human runs every playtest.
- **Art:** [[Art pipeline rules for pet bodies]] - budgets before generation, style seed + reference chaining, semantic part names, UI style contract from the owner's reference images.
- 30 Roblox/Luau/Studio gotcha notes copied verbatim into `Knowledge/` (each carries `carried_from`).

Design implications already folded in: the Mixer stays deterministic with variance only in eggs/mutations (ADR-013 rule 1); passes change income and disclosed odds, never which species a mix yields; New Bloodline never resets the Index; first-mix reward must beat two pedestals (positive reward gradient); FTUE budgets first hatch < 90 s, first mix < 180 s, instrumented with the ported funnel.

## Recent activity

- 2026-08-27 - **GATE PASSED on layout greybox-v1**: 5/5 second mix unprompted, 4/5 named both parents, spontaneous mix question, rarer-parent probe positive. Freeze lifted (art route, theft, hybrid-identity UI). Funnel reports not captured - owed post-art. [[Gate result - readability test passed on layout greybox-v1]]
- 2026-08-25 - Five real gate bodies (Frog/Bee/Dragon + accessories), 25-combo readability sweep, PetAssemblerSpec, suite 76 green. See [[Dev Logs/2026-08-25 - Five real gate bodies]].
- 2026-08-25 - PUBLISHED (placeId 116744109322195, private; verify the name - Studio shows German). Real DataStores verified live. Play-feedback fixes (z-index black boxes, billboard orientation, Pet Box feedback + auto-placement). Suite 68 green. Next: [[Tasks/Handoff - Gate test and primitive bodies]]. See [[Dev Logs/2026-08-25 - Play feedback fixes and gate prep]].
- 2026-08-25 - Week 2's model-agnostic slice: session-locked data layer (UpdateAsync-only, tri-state load), persistent pets/coins, priced pedestals, wild-egg carry, Basic shop. Gate line held. See [[Dev Logs/2026-08-25 - Week 2 data layer and plot loop]].
- 2026-08-25 - Week 1 shipped: Mixer grey-box playable start-to-mix (Cat+Frog -> Catfro live), batch A ported, 8-species data, assembler v0, funnel wired, 48 specs green. See [[Dev Logs/2026-08-25 - Week 1 Mixer grey-box]].
- 2026-08-25 - [[Mix a Pet - Build Plan v1]] written; board reorganised to Week 1. Toolchain verified live end to end (local Claude Code ran SETUP.md, suite 9/9; Cowork session reached Studio via MCP and confirmed boot prints in Play).
- 2026-08-25 - Toolchain decided (Rojo) and the repo skeleton written: project files, Registry boot, remote catalog, gated smoke suite, `SETUP.md`, `AGENTS.md`/`CLAUDE.md`. See [[Daily/2026-08-25]].
- 2026-08-25 - Mined the Magic Mailroom vault and repo; 30 notes + 5 synthesis notes carried over; two new tasks (toolchain decision, module port). See [[Daily/2026-08-25]].
- 2026-08-25 - Design v2 locked after comparing two independent runs; vault seeded. See [[Daily/2026-08-25]].

## Related

- [[Mix a Pet - Design Document v2]] - full design (market scan, candidates, scoring, deep dive, checklist)
- [[2026-08-25 - Mix a Pet run 3 (independent run, verbatim)]] - the second run's output, kept verbatim as a source
- [[ADR-2026-08-25 - Egg-only theft with kill switch]]
- [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]
- Board: [[Mix a Pet Board]]
- Previous project: [[Magic Mailroom]] (archived, mined 2026-08-25)
