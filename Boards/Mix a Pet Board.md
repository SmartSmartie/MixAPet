---
kanban-plugin: board
project: "[[Mix a Pet]]"
---

## Backlog

- [ ] 🟡 **Port reusable modules from Magic Mailroom** (saves ~7.5 d)
	Registry, RateLimiter, SessionService, OfflineProduction, PlotService, AnalyticsService, Harness. Not PlayerDataService. [[Port reusable modules from Magic Mailroom]]
- [ ] 🟡 **Mixer: two-slot picker, recipe table, offline timer, inheritance roll** (4 d)
	Grows out of the prototype. [[Mix a Pet]]
- [ ] 🟡 **Egg-only theft + newbie shield + 10-s lock + per-victim cap + kill switch** (3 d)
	First on the cut list. [[ADR-2026-08-25 - Egg-only theft with kill switch]]
- [ ] 🟡 **Mobile UI: HUD, inventory, pet card, Index, Mixer, shop, odds panels** (6 d)
	One card component, one modal frame. [[Mix a Pet]]
- [ ] 🟡 **Monetization + PolicyService branches + odds display** (3 d)
	Luck pass shows adjusted odds; serum/Royal Egg have restricted-user alternatives. [[Mix a Pet]]
- [ ] 🟢 **Discovery toasts + Wanted board** (1 d)
	[[Mix a Pet]]
- [ ] 🟢 **Juice: sounds, particles, camera shake, number pops** (2 d)
	[[Mix a Pet]]
- [ ] 🟢 **Anti-exploit: server authority, remote rate limits, income sanity** (1 d)
	[[Mix a Pet]]
- [ ] 🟡 **Co-Mix** (2 d)
	Second on the cut list. [[Mix a Pet]]
- [ ] 🟢 **Test / polish / thumbnail commission** (3 d)
	Thumbnail is the only budget item (~3-5K Robux). [[Mix a Pet]]
- [ ] 🟢 **Update 1 content: Rebirth (New Bloodline) + Penguin** (deferred from MVP)
	[[Mix a Pet]]
- [ ] 🟢 **Update 2 content: Reef zone, Alien, leaderboards, daily missions** (deferred)
	[[Mix a Pet]]

## This Week

- [ ] 🔴 **Generate the 8 signature accessories with Claude Design (bodies are DONE)**
	Prompt pack table; expect thin-blade repairs; wings/horns carry species identity. [[Claude Design prompt pack - 8 base bodies and accessories]]
- [ ] 🔴 **Yasin: Ctrl+S the place + export the 8 masters to assets/models/*.rbxm and commit**
	Right-click each under ServerStorage.Assets.Models -> Save to File. [[Dev Logs/2026-08-27 - Eight mesh bodies generated and wired]]
- [ ] 🟡 **Verify DataStore link: MEMORY STORE ACTIVE reappeared in Play from MixAPet.rbxl**
	Check the file is linked to the published place; verify persistence before the next playtest. [[Dev Logs/2026-08-27 - Eight mesh bodies generated and wired]]
- [ ] 🔴 **Week 3 start: all 64 species + full Mixer + Index shell**
	Gate freeze lifted; follow the build plan order. [[Mix a Pet - Build Plan v1]]
- [ ] 🟡 **OfflineProduction port + Index shell v0** (the "after both jobs" items from the handoff)
	[[Tasks/Handoff - Gate test and primitive bodies]]
- [ ] 🟢 **Housekeeping: `/login` Claude Code CLI**
	Last setup leftover (`git rm MixAPet.rbxm` done Aug 25 by OpenCode). [[Mix a Pet]]
- [ ] 🔴 **Verify the published experience name is "Mix a Pet" (Studio shows GERMAN "Ein Haustier mischen")**
	Published Aug 25, placeId 116744109322195. Check the Creator Dashboard source name; rename if a locale leaked in. [[Check Mix a Pet name on roblox.com]]

## In Progress



## Waiting On

- [ ] 🟡 **Post-art readability re-test (protocol requires ONE repeat) - capture funnel reports this time**
	Blocked on the art pass. [[Run readability test with 5 testers]]

## Done

- [x] ~~🔴 **Decide art route for the 8 base bodies: COMMISSION**~~ ✅ Aug 27
	One artist, hard technical contract, primitives as fallback, re-test outranks the art. [[ADR-2026-08-27 - Commission the 8 base bodies]]
- [x] ~~🔴 **READABILITY GATE - PASSED on layout greybox-v1**~~ ✅ Aug 27
	5/5 second mix, 4/5 both parents, spontaneous mix question, rarer-parent probe positive. Freeze lifted. [[Gate result - readability test passed on layout greybox-v1]]
- [x] ~~🔴 **Human phone Play of the grey-box + 5 testers recruited and run**~~ ✅ Aug 27
	Absorbed into the gate run. [[Run readability test with 5 testers]]

- [x] ~~🔴 **Three primitive bodies (Frog/Bee/Dragon) + signature accessories - Job 1 of the handoff**~~ ✅ Aug 25
	Five real bodies now cover the gate set; 25-combo readability sweep judged in Edit; suite 76 green. [[Dev Logs/2026-08-25 - Five real gate bodies]]
- [x] ~~🟡 **Week 2 (model-agnostic slice): data layer + plot loop + wild eggs + shop**~~ ✅ Aug 25
	Session-locked profile layer (66 specs green), persistent pets/coins, priced pedestals, wild-egg carry, Basic shop with odds card. Gate-frozen work untouched (art, theft). [[Dev Logs/2026-08-25 - Week 2 data layer and plot loop]]
- [x] ~~🔴 **Week 1: Mixer grey-box** (port batch A, species data, assembler v0 with 2 bodies, Mixer reveal, funnel)~~ ✅ Aug 25
	All code-side exit criteria met: suite 48 green, funnel verified live (Cat+Frog -> Catfro), 9 commits pushed. Human phone Play + testers remain (cards above). [[Dev Logs/2026-08-25 - Week 1 Mixer grey-box]]
- [x] ~~🟢 **Put a git remote on the new repo on day one**~~ ✅ Aug 25
	origin = github.com/SmartSmartie/MixAPet (master, 6 commits, pushed, vault included). Verified clean - no ignored files leaked.
- [x] ~~🔴 **Run the one-time setup in SETUP.md**~~ ✅ Aug 25
	Executed by local Claude Code, suite 9/9 green; see [[Dev Logs/2026-08-25 - Rojo toolchain setup and first sync]]. Only the git remote remains (card above).
- [x] ~~🔴 **Decide toolchain: Rojo vs manual Studio sync**~~ ✅ Aug 25
	Rojo, one-way; skeleton written. [[ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth]]
- [x] ~~🟡 **Mine the Magic Mailroom vault and repo for reusable knowledge**~~ ✅ Aug 25
	30 notes + 5 synthesis notes carried into Knowledge/. [[Magic Mailroom]]
- [x] ~~🔴 **Pick the game: run the master prompt twice, compare, merge**~~ ✅ Aug 25
	Mix a Pet won both runs (85, 86). Design v2 locked. [[Mix a Pet - Design Document v2]]
- [x] ~~🔴 **Decide theft and hybrid model**~~ ✅ Aug 25
	[[ADR-2026-08-25 - Egg-only theft with kill switch]] [[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]
