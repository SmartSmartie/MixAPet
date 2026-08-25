---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - workflow
  - post-mortem
  - reference
status: active
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]
sources:
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\HANDOFF.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\DECISIONS.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\IMPLEMENTATION_PLAN.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\SCOPE_REVIEW.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Daily\\2026-08-14.md through 2026-08-22.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Dev Logs\\ (12 files)"
confidence: high
ai-first: true
---

# Lessons from Magic Mailroom for Mix a Pet

> **For future agent:** Post-mortem of [[Magic Mailroom]] (14-22 Aug 2026) distilled into rules for [[Mix a Pet]]. Every rule cites the incident that produced it; nothing here is theory. Read this before planning any Mix a Pet build session. The two rules with the biggest consequences are 1 (file sync) and 12 (ship something visible every session), because together they describe how the last project ended.

## Rules, each backed by an incident

1. **Use Rojo (or any real file sync) from day one.** Magic Mailroom forbade Rojo (AGENT.md "May NOT: Add Rojo"); the result was `mmserve.ps1` on port 8760 + `HttpService:GetAsync` into `.Source` via the MCP + a byte-count verification of 8/24/88/17/7/14 files per session, and "MCP cannot save the place" -> an "Owner: Ctrl+S" card on 08-17, 08-18 (x2), 08-19 (x2), 08-20, 08-21, 08-22. The project ended with two sessions of code unsaved. Runtime-built UI (ADR-005) and unversioned world geometry were further costs of the same choice. -> Open decision for Mix a Pet: [[Decide toolchain - Rojo vs manual Studio sync]].
2. **Never auto-run a test suite on Play; never bind specs to a live player.** "It had silently inflated a real profile to 425540 coins, 5 machines and 5 unlocked slots" (08-17) and presented as erratic gameplay. Fix that held: `RunTests` attribute gate + synthetic user ids (990401). See [[An auto-running test suite mutates live player state]].
3. **Budget a human playtest into every session, early.** 08-16: "every bug that mattered was found only by PLAYING and LOOKING - the test suite could not have caught any of them." 08-17: two live bugs "neither caught by 181 assertions."
4. **Assume the Studio MCP cannot touch 3D input or prompts.** `user_mouse_input` "reports 'Success' while delivering NOTHING" to ClickDetectors (08-16); ProximityPrompts dead "proven six ways" (08-19). Touched floor pads ARE drivable (08-21). For Mix a Pet: grab/carry and Mixer interactions that must be smoke-testable should be Touched pads or remotes, not prompts. See [[Roblox Studio MCP and toolchain traps]].
5. **Treat `execute_luau` as a separate VM.** `Registry.get` returns nil there; hit on 08-15, 08-16, 08-17 (x3), 08-18. Read live state by spawning a Script that prints then destroys itself.
6. **World geometry as versioned data; price a gate re-run before moving anything.** "A new layout version RE-ARMS the gate - which costs an owner run." Batch geometry changes. Mix a Pet's `PlotLayout` equivalent should carry a version string from day one.
7. **Declare art budgets before generation; seed one asset and chain the rest by reference; demand named parts.** Shared mesh id `133573265360765` across five machines proved chaining works; "All 333 MeshParts arrived as default Roblox grey" proved names are the only colour channel that survives import. See [[Art pipeline rules for pet bodies]].
8. **Pooled visuals at <= 3 parts; check instance counts at import.** Basic Box was 9 parts: "20 parcels on screen is 180 instances." The debt card was never closed. Mix a Pet pets are pooled visuals (8 players x up to 20 pedestals).
9. **Every validator rule gets a negative control.** "A first attempt to prove the test suite catches a reintroduced bug produced a FALSE NEGATIVE because the sabotaged code never ran" (08-15). See [[A validator rule must be proven to fail]] and [[Roblox require cache makes Source edits a no-op]].
10. **A fresh session gets one baton file (HANDOFF) and nothing else to read first.** A delegated Stage B attempt "produced NOTHING - 30 minutes, zero files written" (08-19); the next fresh session finished Stage B in a day with "code grep-mapped before editing."
11. **Cap documentation fan-out.** One ADR propagated to 8 files (08-21); HANDOFF once "claimed 181 tests and a fresh profile - both false by then" (08-18). For Mix a Pet: the project note holds decisions, the board holds status, dev logs hold sessions; nothing else duplicates them.
12. **Ship something visible every session.** The last two sessions (08-21, 08-22) changed nothing a player could see; the owner stopped saving the place; work ended. Pair every economy/back-end session with one look-or-feel change Yasin can press Play on.
13. **Put a remote on the repo.** "No remote" from 08-15 through 08-22; vault, `.rbxl` and all commits lived on one machine.
14. **Resolve owner decisions before they gate a stage.** The offline stance stayed "blocked on an owner decision" from 08-15 to 08-20 and held Stage 6. Mix a Pet already resolved its two big forks on 2026-08-25; the toolchain decision (rule 1) is the remaining one.
15. **Do not edit source with PowerShell text pipelines.** A pipeline "collapsed a 343-line file into one line" (08-16); `Out-File -Encoding utf8` puts a BOM into commit messages (08-17). See [[PowerShell Out-File utf8 writes a BOM into git commit messages]].
16. **Keep the fun surface moving faster than the scope.** ADR-017/018/019/020 were ratified 08-19..08-21 while HUD, Parceldex and SlotPopup restyles sat parked "do-not-start-unprompted". Design churn plus a frozen look is the stall signature.

## Design lessons that transfer directly

- **Determinism in the crafting, variance in the contents** (ADR-013 rule 1). Mix a Pet has the same split: the Mixer recipe is deterministic, the egg/mutation roll is the variance. Never let RNG into the recipe layer.
- **Bonuses scale speed, coins, capacity - never effect magnitude** (ADR-009 corollary, ADR-013 rule 3). Mix a Pet: passes and pets may change income and odds (with disclosed odds), never which species a mix yields.
- **Higher tiers must be strictly better EV plus exclusive entries, validated at load** (ADR-013 rule 2). Apply to egg tiers.
- **Prestige never resets the knowledge layer** ("resetting discoveries is a churn event and is forbidden"). Mix a Pet's New Bloodline keeps the Index and discovery credits - already in the design.
- **A one-time event reward can never reach existing profiles** - use state-based, idempotent repair (`reconcileEarnedSlots`). See [[Event-triggered rewards need a state-based repair for existing accounts]]. Relevant to Mix a Pet's "third pedestal on first mix" style grants.
- **The collection cannot carry retention if exclusives drop in minutes.** Loot analysis: "every Epic and Legendary sits at a best-chance of 1-in-3 to 1-in-10 from its exclusive parcel - an automated route pulls its exclusives in 2-5 minutes." Retuned to 1-in-33 / 1-in-67. Mix a Pet's mutation table (Golden 0.8%, Void 0.02%) is already deeper, but check the same thing for hybrids: how fast does a player with all 8 bases finish the 64? (~25 h by design - keep it there.)
- **Starter pacing must have a positive reward gradient.** With two starter machines "using BOTH machines - the single thing the two-slot start exists to teach - pays nothing." Mix a Pet: the first mix must pay more than the two parents did on pedestals, or the tutorial teaches the wrong thing.
- **The first 180 seconds decide D1.** Gate budgets: reveal < 90 s, discovery < 180 s, measured by a server funnel with stall markers on a naive tester with a wiped profile. Mix a Pet: first hatch < 90 s, first mix < 180 s - instrument it with the ported `AnalyticsService` funnel.
- **Scope-lock method:** Keep/Cut/Reduce table, each cut carries a re-entry trigger, cut the dupe-risk system first (trading). For Mix a Pet, egg theft is the trading-class risk - it already has a kill switch.
- **Retention bar** the last project set: D1 >= 25-30%, D7 >= 12-15%, D30 >= 4-5%, median session 15-25 min; ads-phase floor "average playtime >= 10 minutes, D1 >= 12-15%". Mix a Pet's KPI table (D1 >= 35, D7 >= 12) is in the same band.

## Working practices that paid off (keep)

- Zero-dependency test harness grown stage by stage (33 -> 261 assertions) with the content validator inside it: "a 45-recipe dump go green on the first validator run."
- SourceGuards pinning structural invariants by reading `.Source`.
- Injectable clocks and RNG in every system ("pinned RNG - faster AND a stronger claim").
- Additive `repair*` profile sanitisers instead of bumping the save version.
- Layout-as-data with pinned versions; FTUE funnel telemetry that "debugged its own instrument".
- HANDOFF.md as the session baton; Knowledge/ notes ("Traps confirmed / avoided (nothing new discovered)" by 08-21).
- Owner playtests early and often - the highest-value bug source on four of nine days.
