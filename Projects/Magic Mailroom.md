---
date: 2026-08-25
created: 2026-08-14
updated: 2026-08-25
type: project
tags:
  - project
  - roblox
  - archived
status: archived
job: Personal
repo: "C:\\Users\\yasin\\PycharmProjects\\RobloxGame"
vault: "C:\\Users\\yasin\\PycharmProjects\\RobloxGame (separate Obsidian vault, obsidian-second-brain skill, opencode harness)"
timeline:
  - fact: "status: active - built in 8 sessions, Stages 0-5, A, B done, Stage 6 partial"
    from: 2026-08-14
    until: 2026-08-22
    learned: 2026-08-25
  - fact: "status: archived - superseded by Mix a Pet; no note declares it abandoned, work simply stopped after session 8"
    from: 2026-08-22
    until: present
    learned: 2026-08-25
related_projects:
  - "[[Mix a Pet]]"
sources:
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\HANDOFF.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\DECISIONS.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\IMPLEMENTATION_PLAN.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Projects\\Magic Mailroom.md"
confidence: high
ai-first: true
---

# Magic Mailroom

> **For future agent:** Magic Mailroom is Yasin's previous Roblox game (14-22 Aug 2026, solo + agents via opencode), a package-transformation tycoon ("Every Package Has a Secret": the ORDER you process a package in determines what it becomes; delivering it pays coins plus one loot roll). It reached a playable, FTUE-gated core loop with 261 passing assertions, then stopped after session 8 with Stage 6 (economy) unbuilt. It is archived here as a **reference project**: its code, decisions and 30 knowledge notes were mined into the [[Mix a Pet]] vault on 2026-08-25. The full original vault and repo still live at the paths in `repo`/`vault`; this note is the pointer plus the summary future agents need. Do not resume it without asking Yasin.

## What it was

- Genre: incremental/tycoon/collection; plot with a linear chain of reorderable machine slots; deterministic transform layer + loot-table "unbox on delivery" (ADR-013); Parceldex (knowledge index) + contents index (volume index); prestige planned.
- Locked v1.0 scope (ADR-010, cut ~3x): 5 machines, ~50 discoveries, 4 UI screens, 5 rarity tiers, offline capped 8 h at 50%, 6 plots per server, trading/visiting cut.
- Explicitly "NOT: Pet Simulator with boxes" (design doc s38) - Mix a Pet is a deliberate pivot toward a proven genre, not a failure of this codebase.

## State when work stopped (2026-08-22, session 8)

- Done: Stages 0, 1, 2, 3 (FTUE gate passed three times: +18.1 s, +28.1 s, +15.6 s to reveal), A (art), 4 (51 packages / 50 recipes / 51 loot tables / 43 contents), 5 (Parceldex), B (multi-plot, 6 plots); Stage 6 partial (Legendary retune, ADR-018 offline/AFK mechanics, commit `285353b`); suite 261/0.
- Not done: UpgradeDefinitions, PriceCurves, PrestigeService (stub), prestige screen, line 2 (ADR-019), unlock pads (ADR-020), Stages 7-12 (welcome-back, mobile pass, monetization UI, launch).
- Git: `main` at `285353b`, **no remote ever configured**. Studio place **not saved** for the last two sessions of synced code (open "Owner: Ctrl+S" card).

## Why it stalled (judgement from the record, no doc states a reason - confidence: medium)

- Sessions per day fell 3 -> 2 -> 1 -> 1; daily notes shrank from 10 KB (08-16) to 1.2 KB (08-22).
- The last two sessions changed nothing a player could see (a loot-weight file; offline maths + idle kick + analytics).
- Visible work was parked by owner verdict: HUD/Parceldex "neither looks fancy - restyle stays PARKED"; SlotPopup "owner disliked the first build".
- Economy doubt surfaced late: owner on 08-20, "we definitely need more lines at launch or progression is done in hours"; loot analysis concluded "the collection cannot carry the week as authored" and the next unbuilt work was the price curve.
- Every FTUE gate and two-client QA needed the owner at the keyboard (the Studio MCP cannot drive ProximityPrompts or 3D clicks); the no-Rojo workflow needed a manual Ctrl+S after every sync.
- Scope kept growing while the fun surface stood still: ADR-017/018/019/020 all ratified 08-19..08-21, two of which re-armed the gate.

Full analysis: [[Lessons from Magic Mailroom for Mix a Pet]].

## What was carried into the Mix a Pet vault (2026-08-25)

- 30 knowledge notes copied verbatim into `Knowledge/` (each has `carried_from` in frontmatter) - Roblox/Studio/MCP/Luau/git/art-pipeline gotchas, all generic.
- [[Reusable code from Magic Mailroom]] - module-by-module reuse verdicts and ~7.5 days saved on the Mix a Pet MVP.
- [[Roblox platform and monetization facts (Aug 2026)]] - Creator Rewards, DevEx, paid-random-items, Managed Pricing, discovery algorithm, baseline spend numbers.
- [[Roblox Studio MCP and toolchain traps]] - what the MCP can and cannot do; the Rojo question.
- [[Art pipeline rules for pet bodies]] - what transfers from the machine art pass to 8 blob bodies.
- [[Lessons from Magic Mailroom for Mix a Pet]] - the "do this next time" rules with cited incidents.

## Key numbers worth remembering

- Velocity: 8 sessions produced 13 stages' worth of skeleton -> playable loop, 261 assertions, 3 gate passes, 88 ModuleScripts (as of 2026-08-22).
- Loot retune (08-21): Legendary pets 1-in-33 best-chance, Legendary trinkets 1-in-67, one Common at 1-in-100 in the starter box kept on purpose as "a community legend".
- Offline (ADR-018): coins only, 50% of automated rate, 8 h cap, 3 h idle kick, decay to the offline rate after 15 min idle, engaged-vs-connected analytics.
- Retention bar the project set itself: D1 >= 25-30%, D7 >= 12-15%, D30 >= 4-5%, median session 15-25 min; "The first 180 seconds decide D1."
