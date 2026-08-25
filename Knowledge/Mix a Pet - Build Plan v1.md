---
date: 2026-08-25
created: 2026-08-25
updated: 2026-08-25
type: research
tags:
  - research
  - roblox
  - build-plan
  - mix-a-pet
project: "[[Mix a Pet]]"
status: active
version: v1
related:
  - "[[Mix a Pet - Design Document v2]]"
  - "[[Reusable code from Magic Mailroom]]"
  - "[[Lessons from Magic Mailroom for Mix a Pet]]"
  - "[[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]"
  - "[[ADR-2026-08-25 - Egg-only theft with kill switch]]"
  - "[[ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth]]"
confidence: medium
ai-first: true
---

# Mix a Pet - Build Plan v1

> **For future agent:** The week-by-week plan from toolchain-done (2026-08-25) to soft launch, ordered so the Mixer reveal is testable first. Budget: the design doc's 39 MVP days minus ~7.5 recoverable from [[Reusable code from Magic Mailroom]] ≈ 32 days across six calendar weeks at ~5.5 days/week. Weeks 1-2 carry the project's biggest risk (the readability gate); everything after is proven-pattern work. Each week ends with something Yasin can press Play on - [[Lessons from Magic Mailroom for Mix a Pet]] rule 12 is the reason the last project died and this plan's first law. Day counts are estimates, not promises; the cut ladder at the bottom is what bends before quality does.

## Standing rules (every week)

- **Ship visible:** every session ends with one change visible in Play, however small.
- **Human Play every session** - the last project's highest-value bug source; the suite catches regressions, not feel.
- **Suite green before a session ends**; `stylua` runs via hook; commit with a CAPS-prefix summary; push; dev log + daily + board per `_CLAUDE.md`.
- **Batch geometry changes** - a layout version change re-arms the FTUE gate, and a gate run costs a human.
- **Funnel first:** AnalyticsService beats (`join -> claim -> grab_egg -> hatch -> first_mix -> discovery`) land in Week 1 and stay green all the way; budgets first hatch < 90 s, first mix < 180 s.
- **Roles:** OpenCode writes systems + specs in PyCharm; Claude Code does Studio-side work (verification runs, mesh generation, playtest probes, boot checks) and code too; Yasin plays, decides, recruits testers, saves the place after asset changes; Cowork-Claude (this session) reviews, plans, keeps the vault.

## Week 1 (Mon 25 - Sun 31 Aug) - The Mixer is the game

Goal: a grey-box where a stranger hatches two pets and mixes them with zero instructions. Nothing else exists yet on purpose - if this fails its test, the fallback model changes Weeks 2-3, so it must fail fast.

| Task | Est. | Notes |
|---|---|---|
| Housekeeping: git remote + first push; move stray `MixAPet.rbxm` into `assets/models/` or delete; `/login` Claude Code CLI | 0.25 | Only human-doable; the last repo never had a remote |
| Port batch A: `RateLimiter` (as-is), `SessionService` (as-is), `AnalyticsService` (beats renamed) | 1 | [[Port reusable modules from Magic Mailroom]] |
| Shared data tables: 8 species rows (tier, palette, accessory id, prefix/suffix syllables), 6 mutations, name override list | 0.5 | Pure data in `src/shared/Data` + server-only tables in `src/server/Data` |
| Assembler v0: TWO primitive bodies (Cat, Shark) + two accessories, shared attachment set (HeadTop/Face/Back/Tail), per-body scale table, palette-from-parent-B | 1.5 | Studio primitives, no meshes yet - [[Art pipeline rules for pet bodies]] |
| Mixer grey-box: free-egg pad, hatch sequence (shake/crack/burst/card), two-slot picker, 15 s timer, deterministic recipe + portmanteau name, ViewportFrame parent faces on the shell, server toast | 2 | The one novel system; specs for recipe + name resolution |
| Funnel beats wired end to end | 0.25 | Verify with a wiped profile via MCP |
| **Human:** recruit 5 testers (9-16, phones); book them for early Week 2 | - | [[Run readability test with 5 testers]] |

**Visible ship:** the reveal, on a phone.
**Exit criteria:** grey-box playable start-to-mix with zero instructions; suite green (target ~25 assertions incl. recipe/name/inheritance specs); testers booked.

## Week 2 (1 - 7 Sep) - The gate, then the plot loop

Goal: pass the readability gate, then put the loop on a real plot with real persistence.

| Task | Est. | Notes |
|---|---|---|
| **GATE: readability test** (early week): >=4/5 second mix unprompted in 60 s; >=4/5 name both parents; >=1 "what if I mix"; rarer-of-two check | 0.5 | PASS -> continue. FAIL -> fallback to egg-species + mutations model ([[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]), rebuild reveal, re-test before Week 3 |
| Data layer, written new: session lock, `UpdateAsync`, `BindToClose`, tri-state load, `SchemaMigration` wired, `repair*` idiom, autosave | 2 | The old `PlayerDataService` is NOT ported - bugs list in [[Reusable code from Magic Mailroom]] |
| PlotService adapt: 8 plots from layout data, spawn at plot, 8 pedestal pads (2 lit, 6 priced), income tick, coin pop + collect, Pet Box (20) | 2 | Port assign/release/applyLayout; delete chain code |
| Wild egg spawner + grab/carry/cross-the-plot-line + Basic egg shop with odds card | 1.5 | Carry infra is also theft infra (Week 4) |
| **Decide art route** (after the gate, with what the test showed about silhouettes) | - | [[Decide art route for the 8 base bodies]] |

**Visible ship:** the design's first-60-seconds script runs on a real plot: spawn -> grab wild egg -> hatch -> coins pop -> mix -> buy pad 3.
**Exit criteria:** gate passed (or fallback passed); profile survives rejoin + server restart; funnel: first hatch < 90 s, first mix < 180 s on a fresh profile.

## Week 3 (8 - 14 Sep) - All 64 species, full Mixer, tomorrow-hook

Goal: the collection game exists - Index, discovery credits, offline timers.

| Task | Est. | Notes |
|---|---|---|
| Remaining 6 bodies + 6 accessories via the chosen art route; budgets declared BEFORE generation (<=3 parts pooled, ~400 tris); style-seed + reference chaining; semantic part names | 2 | [[Art pipeline rules for pet bodies]]; commit each `.rbxm` immediately |
| Mixer full: tier timers (15 s -> 8 h), offline-persisting timers (`OfflineProduction.compute` pattern), inheritance 50%/100%+step-up, 10%/generation decay, hybrid x hybrid re-roll, max 3 stacked | 1.5 | Odds shown in the Mixer UI (policy: also needed for the luck pass later) |
| Tier/mutation visual channels: nameplate colours, pedestal ring, tier size scale, auras Epic+, mutation materials/particles | 1 | Design doc s6 visual language |
| Index v0: grid of ViewportFrame cards, species % counter, first-discovery credits, mutation badge shelf; discovery toasts + Wanted board | 1.5 | Port `record -> isNew` pattern |
| Offline coin income + welcome-back panel (coins only) | 0.5 | ADR-018 stance carried over |

**Visible ship:** hatch all 8 bases, discover a hybrid, see your name on its Index page, log off with a Mixer timer running and come back to the egg.
**Exit criteria:** all 64 species assemble without errors (scripted sweep via MCP); mutation-inflation metric in analytics (% pets with >=1 mutation); economy constants match the design's milestone table.

## Week 4 (15 - 21 Sep) - Social layer + mobile UI

Goal: something to do TO and WITH the other seven players, playable one-thumbed.

| Task | Est. | Notes |
|---|---|---|
| Egg-only theft: grab incubating egg off-plot, newbie shield 120 s, 10 s hatch lockout, 3/victim/hour, plot shield, **server kill switch** | 2 | [[ADR-2026-08-25 - Egg-only theft with kill switch]]; reuses Week 2 carry |
| Co-Mix: friend's pet + yours in either Mixer, both get the egg | 1 | The friend-invite mechanic |
| Mobile UI pass: HUD, inventory/pet card, shop, Mixer, Index polish, settings; ONE card component + ONE modal frame; UI style contract from the reference images; touch targets >= 60 px | 2.5 | The old project's schedule sink - hold the two-component line |

**Visible ship:** two clients on one machine - steal an egg with 11 s left, then Co-Mix and both hatch the hybrid.
**Exit criteria:** two-client QA clean; theft caps proven by spec + live test; kill switch flips live without a deploy; playable one-thumbed on a real phone.

## Week 5 (22 - 28 Sep) - Money, juice, hardening

Goal: monetization that follows the rules, and a first session that feels like a toy.

| Task | Est. | Notes |
|---|---|---|
| Monetization: 6 passes, 8 dev products, receipt handling, `ArePaidRandomItemsRestricted` branches (serum/Royal Egg alternatives), **live adjusted-odds display** for Lucky Mixer + Server Luck Party | 2.5 | [[Roblox platform and monetization facts (Aug 2026)]] - odds sum to 100, shown before purchase |
| Juice: hatch/reveal SFX + particles + camera shake, coin vacuum, mutation roll one-at-a-time with rising pitch, number pops | 2 | The roll IS the show (design failure mode 1) |
| Anti-exploit sweep: every remote behind RateLimiter, ids-only audit, income sanity guards, structural source checks | 0.5 | Pattern from SourceGuards |
| Economy pass vs milestone table (first Rare ~20 min ... pair index ~25 h); thumbnail commission brief out (the 3-5K R$); name check on roblox.com closed | 0.5 | [[Check Mix a Pet name on roblox.com]] |

**Visible ship:** on a test account - buy Lucky Mixer, watch the Mixer's odds panel change live, hatch with juice.
**Exit criteria:** every paid random surface shows odds; payer-vs-non-payer retention metric wired; suite covers refund-path and restricted-user branches.

## Week 6 (29 Sep - 5 Oct) - Gates, polish, quiet launch

Goal: pass the same bar the last project used, then ship quietly.

| Task | Est. | Notes |
|---|---|---|
| FTUE gate: wiped profile + naive tester, budgets (hatch < 90 s, mix < 180 s), stall markers fixed | 1 | Recorded as "passed on layout vN" |
| Second readability run (post-art, same 5 testers) + fix list | 1 | Includes rarer-of-two tier check |
| Perf pass on a low-end phone: instance counts (pooled <= 3 parts), StreamingEnabled, memory, 8-player server soak | 1 | The 333-MeshPart debt lesson |
| Update 1 pre-built as data: 9th species (Penguin, +17) + 2 Secret recipes staged | 0.5 | Clone defence = cadence already loaded |
| Polish buffer + thumbnail/icon land | 1.5 | Buffer absorbs the week's slips |
| **Publish quietly** (no marketing): soft launch begins | - | Discord + testers only |

**Exit criteria:** boot clean on phone; gate passed on the final layout; place published; analytics dashboard (funnel + D1/D7/session/likes/R$ per DAU) readable daily.

## Soft launch (2 weeks, 6 - 19 Oct) - the stop rule

No launch date was set; this replaces it. Measure against the design's KPI table: D1 >= 35% / D7 >= 12% / session >= 12 min / likes >= 88% / mixes per session >= 3. **Double down** (content: weekly species, Reef, Tri-Mix, events) at D1 >= 40 or D7 >= 15. **Fix first** below target: like ratio < 80% -> flip the theft switch first; mixes/session < 1.5 -> the core loop, nothing else, until it moves. **Pivot talk** only if D1 < 25% after two patched weeks. Weekly species cadence starts here regardless - it is one day of data per the asset list.

## The cut ladder (in order, when a week slips)

1. Theft -> Update 1 (frees ~2 d in Week 4; kill switch makes this a data flip)
2. Co-Mix -> Update 1 (~1 d)
3. Launch with 6 base species -> 44 species (~1 d in Week 3; Shark and Dragon stay - the thumbnail depends on them)
4. Wanted board -> Update 1 (~0.25 d)
5. Never cut: the gate runs, the funnel, the data layer, odds displays, the suite.

## Budget check

W1 5.5 + W2 6 + W3 6.5 + W4 5.5 + W5 5.5 + W6 5 = **34 estimated days** against 6 weeks x ~5.5 = 33 available - tight but honest, and the ladder frees up to 4.25 days without touching quality. Estimates assume the agents do the mechanical porting and spec-writing while Yasin's hours go to play, art judgement, testers and decisions.
