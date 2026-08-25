---
date: 2026-08-25
type: source
tags:
  - source
  - game-design
  - roblox
source_type: transcript
source_url: ""
source_note: "Output of an independent run of Yasin's 'Viral Roblox Game Idea - Master Prompt' (run 3, research date 2026-08-24), pasted by Yasin into a Claude session on 2026-08-25. Kept verbatim; do not edit."
project: "[[Mix a Pet]]"
content_hash: ""
ai-first: true
---

# Mix a Pet - run 3 (independent run, verbatim)

> **For future agent:** This is the raw, unedited output of a second, independent run of the "viral Roblox game idea" master prompt. It also picked Mix a Pet (86/95) but with full Steal-a-Brainrot theft and deterministic procedurally-built hybrids. It was merged with run 1 into [[Mix a Pet - Design Document v2]] on 2026-08-25; the merge decisions are in that note's "Run comparison" section. Treat everything below as the source's claims, not verified facts - facts that were verified afterwards (Steal An Egg dates/peak, paid-random-items policy) are noted in the design doc.

---

# Winner: **Mix a Pet** (working title; alt: *Steal a Hybrid*)
# Score: **86 / 95**
# Pitch: Steal wild eggs, hatch blob-pets, then MIX any two species into a brand-new hybrid nobody has seen yet — and steal your neighbour's egg before it hatches.
*Independent run 3 — research date Monday 24 Aug 2026. Everything marked [unverified] could not be confirmed with a live source. Player counts come from the source named; different trackers disagree by 2–3x, so treat them as order-of-magnitude.*
---
## Phase 1 — Market scan
### Dominant Roblox loops right now (Aug 2026)
| # | Loop | Proof (live numbers, source) | Psychological need | Why it works | Saturation |
|---|---|---|---|---|---|
| 1 | **Steal / raid** (plot + carry + lock) | Steal a Brainrot: 218K live, 25.8M all-time peak, 8/server, 11-min avg session (Rolimon's). **Steal An Egg: created 25 Jul 2026, 785K live, 2.2M peak on 23 Aug 2026, 7/server** (Rolimon's). Grow a Garden 2 added night-raid crop stealing (GosuGamers). | Loss aversion + status + schadenfreude | Every item has a *story*; stealing is a clip generator; 7–8 players is cheap netcode | **Crowded but still the biggest wave** — SaE hit 2.2M a month after launch. Clones flood fast (Bloomberg: ≥4 lawsuits vs imitators). Open sub-lane = new *thing* to steal + new meta |
| 2 | **Hatch / collect** (eggs, rarity ladder, index) | Pet Sim 99: 89K (BloxQuiz). Steal An Egg fuses hatch with steal; 10 tiers, 78-pet index, 3-duplicate Fuse Machine (Eldorado, LDPlayer) | Variable reward + completion | Egg opening is the best 3-second clip on the platform | Standalone hatch sims are dying; hatch as a *component* is thriving |
| 3 | **Garden / timer** (plant, wait, mutate, sell) | Grow a Garden 2: 400K CCU 20 min after launch (June), now ~172K and "down 66%" (StudioKrew, 20 Aug) | Anticipation + ownership | Offline growth = guaranteed tomorrow | **Peaking → declining**; sequel cannibalised original |
| 4 | **Tycoon / incremental** | Evergreen; absorbed into the steal genre (SaB *is* a tycoon) | Number goes up | Zero-skill progression | Saturated as a pure genre |
| 5 | **Fishing** | Fish It 124K, Fisch 82K (BloxQuiz); MemeReef Brainrots rising (RobloNews) | Calm variable reward | Timing minigame + rarity | Crowded |
| 6 | **Round-based co-op survival / "anomaly"** | 99 Nights 152–292K; Animal Hospital (Anomaly): created 10 May 2026, 1.27M peak 10 Jul, 14-min sessions, 30/server (Rolimon's); each anomaly hit "raised the ceiling ~10×" (spottheanomaly.wiki) | Fear + cooperation | Streamable jump-scares | Hot, but horror (excluded) and content-pipeline heavy |
| 7 | **"+1 stat per step" incremental obby** | +1 Speed Keyboard Escape: ~350K, 97% rating, launched March (StudioKrew, MaxPower). Clones already live: +1 Jump, +1 Size, +1 Jump Coil/Mace Escape (roblox.com search) | ASMR + number-go-up + one-more-try | Trivially readable in a clip | **Rising but being cloned weekly** — window closing |
| 8 | **Donate / status** | Pls Donate (legacy) | Status | Real money flex | Stable niche |
| 9 | **Social deduction** | MM2 set 1.3M peak this month (StudioKrew) | Suspicion + trading economy | 12-year-old game with trading | Legacy, needs trading + netcode |
| 10 | **Dress-up / rating** | Dress to Impress | Self-expression | Excluded by brief | Excluded |
### Steam / itch / mobile hits (last ~18 months) with small-scope mechanics
| Game | Date / numbers | Mechanic | Roblox version? |
|---|---|---|---|
| **Ball x Pit** (Devolver) | 15 Oct 2025; 1M+ sold by Dec 2025 (CreativeGameLife) | Brick-breaker + roguelite + base building; ball fusion/evolution recipes | **None found** on roblox.com [unverified] |
| **Mewgenics** | Early 2026, top-3 indie of 2026 (TheGamer) | Breed cats; offspring inherit stats/abilities/mutations probabilistically (wiki.gg) | Only niche (Shepherd Simulator breeding). No mainstream genetics-pet game found [unverified] |
| **Scritchy Scratchy** | 18 Mar 2026; 7,859 reviews, 95% (Steam) | Scratch-card incremental, prestige, auto-scratcher | **Exists**: Scratchy Loot (11 Jun 2026, 2.9M visits), Scratch Brainrot Cards (peak 725). Also policy risk — see below |
| **RACCOIN** | Apr 2026 (Kotaku) | Coin-pusher roguelite | **Exists** (Coin Pusher, Brainrot Coin Pusher — sizes unverified); gambling-adjacent |
| **Meccha Chameleon** | Jun 2026; 245K peak, $5.99 (GamingBible) | Paint yourself to hide; seekers hunt | Unverified; round-based, not our genre |
| **PEAK** | 2025; ~200K peak (TheGamer) | Co-op climbing | Climbing games exist [unverified] |
| **CloverPit / Nubby's Number Factory** | Sep 2025 (750K in 2 wks) / 2025 | Slot-machine / plinko roguelite | **Blocked**: Roblox experience guidelines say experiences "cannot contain playable gambling content, including simulated gambling" |
| **Smash Fest!** / **Pizza Ready!** | #1 iOS / #2 Google Play downloads, Jul 2026 (FoxData) | Physics destruction / idle restaurant | Both crowded on Roblox |
### Policy facts that constrain design (Creator Hub + TechTimes, 26 Jun 2026)
- Every paid random item must show **all outcomes and numeric odds summing to 100% before purchase**; **luck boosts and pity systems count** and must show the adjusted odds live.
- Indirect purchases (keys, tickets, tokens bought with Robux) are covered.
- `PolicyService.ArePaidRandomItemsRestricted` users must get an alternative (earnable path / fixed-price / hidden feature). `IsPaidItemTradingAllowed` gates trading of paid outcomes.
- Playable simulated gambling (slots, scratch, pusher-as-casino) is not allowed under any maturity label → kills three otherwise tempting conversions.
---
## Phase 2 — 10 candidates
| # | Name | Loop | Lane | Twist | Origin |
|---|---|---|---|---|---|
| 1 | **Mix a Pet** | Grab wild eggs → hatch blob-pets → put any two in the Mixer → new hybrid species (deterministic recipe + inherited mutations) → steal rival eggs mid-incubation | Steal + hatch | *Combinatorial* pets: 8 base species = 92 species at launch; every new base species adds ~45 more for free. "Nobody has seen this one yet" | Mashup (Steal An Egg loop × Mewgenics genetics) |
| 2 | **Pit Balls** | Fire pets-as-balls up a per-player pit; bricks break, numbers pop, balls auto-bounce; fuse balls; rebuild base between runs | Incremental / idle | Ball x Pit's brick-breaker on Roblox; balls are hatched, so the collection *is* the loadout | Steam conversion |
| 3 | **+1 Luck Egg Run** | Every step = +1 luck; reach the egg at the end and hatch with the luck you banked; fall = lose it | +1 incremental obby + hatch | Luck instead of speed; the hatch is the payoff, not a finish line | Mashup |
| 4 | **Grow a Blob** | Pets grow in real time like crops; bigger = more money; harvest or keep growing; thieves can shrink them | Garden timers + pets | Grow-a-Garden timers applied to pets | Original twist |
| 5 | **Dig a Vault** | Dig down for gems (Digseum-style), bank them in a vault; raid other vaults | Incremental + raid | Vertical progress you can literally see | Mashup |
| 6 | **Scratch & Steal** | Scratch cards for pets; steal cards | Incremental | Scritchy Scratchy on Roblox | Steam conversion |
| 7 | **Pusher Pets** | Coin pusher drops eggs into your pit | Arcade incremental | RACCOIN with pets | Steam conversion |
| 8 | **Paint & Hide** | Paint yourself to match the map; seekers hunt | Round-based | Meccha Chameleon on Roblox | Steam conversion |
| 9 | **Smash a Base** | Aim-and-fire physics destruction of rivals' tycoon bases; rebuild bigger | Tycoon + PvP | Smash Fest destruction as the raid | Mobile conversion |
| 10 | **Streak Kitchen** | Idle restaurant with daily-streak multipliers and rival sabotage | Tycoon | Pizza Ready loop with a social layer | Mobile conversion |
---
## Phase 3 — Score and kill
Weights: Hook ×3, Retention ×3, Grind ×2, Monetization ×2, Virality ×3, Buildability ×3, Differentiation ×2, Trend ×1. Max 95.
| # | Candidate | Hook | Ret | Grind | Mon | Viral | Build | Diff | Trend | Math | **Total** |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Mix a Pet | 4 | 5 | 5 | 5 | 5 | 4 | 4 | 4 | 12+15+10+10+15+12+8+4 | **86** |
| 2 | Pit Balls | 5 | 3 | 4 | 4 | 4 | 4 | 5 | 3 | 15+9+8+8+12+12+10+3 | **77** |
| 3 | +1 Luck Egg Run | 5 | 3 | 3 | 4 | 4 | 5 | 2 | 3 | 15+9+6+8+12+15+4+3 | **72** |
| 4 | Grow a Blob | 3 | 5 | 4 | 4 | 3 | 4 | 3 | 2 | 9+15+8+8+9+12+6+2 | 69 |
| 5 | Scratch & Steal | 5 | 3 | 3 | 3 | 3 | 5 | 2 | 2 | 15+9+6+6+9+15+4+2 | 66 |
| 6 | Dig a Vault | 4 | 3 | 4 | 4 | 3 | 3 | 3 | 3 | 12+9+8+8+9+9+6+3 | 64 |
| 7 | Pusher Pets | 5 | 3 | 3 | 3 | 4 | 2 | 3 | 2 | 15+9+6+6+12+6+6+2 | 62 |
| 8 | Smash a Base | 5 | 2 | 3 | 3 | 4 | 3 | 3 | 2 | 15+6+6+6+12+9+6+2 | 62 |
| 9 | Paint & Hide | 4 | 2 | 2 | 2 | 5 | 3 | 4 | 3 | 12+6+4+4+15+9+8+3 | 61 |
| 10 | Streak Kitchen | 3 | 4 | 3 | 4 | 2 | 4 | 1 | 2 | 9+12+6+8+6+12+2+2 | 57 |
**Killed:**
- Grow a Blob (69): garden-timer lane is declining (GaG2 −66%) and "Grow a X" is a dead meme; too slow to clip.
- Scratch & Steal (66): already on Roblox (Scratchy Loot, Scratch Brainrot Cards) and sits on the "simulated gambling" line — one moderation wave ends the game.
- Dig a Vault (64): digging games already exist in force; nothing a 12-year-old repeats.
- Pusher Pets (62): hundreds of physics coins per player will not run on a low-end phone; gambling-adjacent.
- Smash a Base (62): a base you can destroy has no retention — Steal works because the item *survives* in someone else's plot.
- Paint & Hide (61): round-based, no grind, no meta, weak monetization; not the developer's lane.
- Streak Kitchen (57): zero differentiation from a hundred restaurant tycoons.
**Survivors:** Mix a Pet (86), Pit Balls (77), +1 Luck Egg Run (72). Pit Balls loses on retention/social (a per-player pit is single-player with a leaderboard) and on the risk that Roblox physics for 8 players × 30 bouncing balls chugs on mobile. +1 Luck loses on differentiation — the "+1" lane already has +1 Jump/Size/Coil/Mace clones live.
---
## Phase 4 — Deep dive: **Mix a Pet**
### 1. Elevator pitch
"It's Steal an Egg, but you can mix a shark with a dragon and get a Shargon nobody's ever seen — then your friend steals the egg."
### 2. Names, icon, thumbnail, keywords
- **Names:** (1) **Mix a Pet** — no Roblox game found under this name via search [unverified]; (2) **Steal a Hybrid** — no hit found [unverified]; (3) **Hatch a Hybrid** — no hit found [unverified]. Note *Steal a Pet* (BIG Games) and *Build a Pet* (parts-on-a-conveyor, 10 CCU Studios) exist, so avoid those exact strings.
- **Icon:** two blob-pets (cat-blob + shark-blob) with a glowing "+" between them and a cracking egg beneath; 3 colours, readable at 64 px.
- **Thumbnail:** one huge split-face hybrid (left half cat, right half shark), a thief mid-sprint carrying an egg, text "MIX THEM" / "STEAL IT".
- **Search keywords:** mix, hybrid, steal, egg, hatch, pet, fuse, mutation, blob, collect.
### 3. The first 60 seconds
| Time | Player sees / does / gets |
|---|---|
| 0–3 s | Spawn *on your plot* (a nest with 4 pads and a Mixer pod). A wild egg is already rolling onto the plot with an arrow: GRAB. No menu, no tutorial screen. |
| 3–8 s | Touch the egg → character auto-carries it (one thumb: walk). Drop on a pad → 5-second hatch timer (starter only). |
| 8–12 s | Egg cracks: confetti, screen shake, pop sound, **"+$1/s"** floats up. First fun action and first reward inside 12 s. |
| 12–30 s | Prompt: "Wild eggs in the Meadow →" (20 studs away). A wild Frog-blob hops around an egg; grab, get bumped once, run home. Egg only counts once you cross your plot line (Steal An Egg rule). |
| 30–40 s | Hatch #2 (5 s) → Frog. A pulsing **MIX** button appears; tap both pets → Mixer (15-s first mix). |
| 40–50 s | Mixer flashes, **"NEW SPECIES: FROCAT"** server-wide toast with your name, +$8/s. First "wow" ≤ 50 s. |
| 50–60 s | Money ticks; "3rd pad — $50" glows (affordable at ~90 s). Server toast: "*Ava hatched a GOLD SHARGON*"; the Wanted board shows the richest pet on the server with a "Steal?" hint — first **"I want that"** moment. |
| ≤ 3 min | First meaningful choice: mix your two best pets (parents are consumed) or keep them earning; lock your base (60-s shield) or go raid. |
### 4. The three loops
```
CORE (10–30 s)
 grab wild egg → run home → hatch (juice) → place / MIX → number goes up
        ↓ feeds pets + money into
SESSION (5–15 min)
 buy pads → mix up a tier → incubate (2–20 min) → raid a neighbour's Mixer
 → defend your own → server "stampede" event → log off with eggs cooking
        ↓ feeds species + mutations into
META (days–weeks)
 Index (92 species at launch, +45/week) → mutations → Tri-Mix → Rebirth
 → leaderboards → first-discovery credits → limited event species → trading (wk 3)
```
Core produces the raw pets; session converts them into hybrids and steals; meta turns hybrids into status (index %, discovery credits, leaderboard) that sends the player back to the core loop for the one species they are missing.
### 5. Retention systems
- **(a) Tomorrow:** eggs keep incubating offline (Grow a Garden proof); offline income capped at 8 h (Steal The Brainrot Base proof); free daily wild egg from a rising-rarity 7-day streak (day 7 = Rare zone egg); 3 daily missions ("Mix 2 pets", "Steal 1 egg", "Hatch a Bee").
- **(b) Week 3:** 6 mutations that inherit; Tri-Mix (3-species) unlocked at Rebirth 1; Index with % complete and **first-discovery credit** (your name permanently on the species page — Pokédex meets Pls Donate status); weekly new base species; leaderboards (Money, Species discovered, Steals); trading with `IsPaidItemTradingAllowed` check.
- **(c) Social:** *To* others — steal eggs from their Mixer while incubating, steal hatched pets off pads (SaB carry rules), slap to drop. *With* others — **Co-Mix**: put your pet + a friend's pet in either Mixer and **both** get the hybrid egg (the only way to get a species whose base you don't own yet); visible plots; server-wide discovery toasts.
- **(d) Comeback hooks:** lapsed 3+ days → "Welcome-back egg" of the newest base species and a 24-h 2× luck; push via Roblox notifications when an egg finishes.
### 6. The grind
**Base species (8 at launch) and where they spawn**
| Zone | Species (tier) | Wild-egg odds in zone |
|---|---|---|
| Meadow (free) | Cat (Common) 45% · Frog (Common) 30% · Bee (Uncommon) 20% · Mushroom (Rare) 5% | — |
| Junkyard ($25K or Rebirth 1) | Robot (Rare) 55% · Ghost (Epic) 40% · Dragon (Legendary) 5% | — |
| Reef ($500K or Rebirth 2) | Shark (Epic) 60% · Dragon (Legendary) 25% · Mystery egg (any base) 15% | — |
**Hybrid tier** = round-up of the average of parents' tiers **+1** (Cat+Frog = Uncommon; Shark+Dragon = Mythic). Income roughly ×5 per tier (Steal An Egg's curve: Common $1–6/s … Divine $1B/s).
**Mutations** (rolled on every hatch, odds shown in the Index): None 90% · Gold 5% · Giant 3% · Rainbow 1.5% · Glitch 0.4% · **Prismatic 0.1%**. Each parent's mutation passes to the child at 50%; two parents with the *same* mutation = 100% inheritance and a 25% chance to step up one mutation tier (two Golds → Rainbow). This is Mewgenics' inheritance, simplified to one coin flip per parent.
**Chase item:** a **Prismatic Tri-Mix** (e.g. Dragon+Ghost+Robot Prismatic, working name "Omega Wraithbot"): needs Rebirth 1, three Legendary-adjacent parents, and either a 0.1% roll or two Prismatic parents. Expected < 0.05% of players own one; server flash + global toast on hatch.
| Milestone | Free-player time | Why it feels earned |
|---|---|---|
| First hybrid | 1 min | You *chose* the pair |
| First Rare hybrid | ~20 min | Needed a Junkyard-adjacent egg or a Mushroom steal |
| All 8 base species | ~2 h | Requires a raid or a Co-Mix for Dragon |
| First Legendary-tier hybrid | ~6–8 h | Two Epic+ parents consumed — real sacrifice |
| Rebirth 1 (unlocks Tri-Mix) | ~10 h | Resets money, keeps Index + 1 pet |
| Full pair index (36 species) | ~25 h | Public % badge |
| Prismatic anything | luck-gated, ~100 h expected, or steal it | Everyone in the server saw the flash |
**No dead-end:** Rebirth ladder (×1.5 income each, 10 tiers), one new base species every week (+45 species each), seasonal leaderboards reset monthly, Index never completes.
### 7. Virality
- **Clip moments:** (1) the reveal of an absurd pair ("what does Ghost + Bee make?"); (2) stealing an egg 1 second before it hatches; (3) server-wide "NEW SPECIES DISCOVERED BY <name>"; (4) Prismatic hatch screen-flash; (5) "Stampede Hour" — a Legendary wild egg spawns and all 8 players chase it.
- **Video titles it writes for you:** "I Mixed a SHARK with a DRAGON in Roblox…", "STEALING the RAREST HYBRID from my FRIEND", "Every Pet Combo in Mix a Pet (ALL 92)", "How to get PRISMATIC in Mix a Pet", "0 to OMEGA in 24 HOURS".
- **Why you call a friend:** Co-Mix — you cannot get *their* species' hybrids without them, and private servers make it steal-free.
- **Built-in sharing:** discovery toasts, Index credits, Wanted board, visible plots, monthly leaderboards.
- **First thumbnail:** the split-face hybrid — a stranger understands "two animals became one" in 0.5 s.
### 8. Monetization (all accelerate, none gate)
| Type | Item | Price (Robux) | Policy note |
|---|---|---|---|
| Gamepass | 2× Money | 399 | — |
| Gamepass | 2× Mutation Luck (Index shows *adjusted* odds while active) | 499 | Luck boost → adjusted odds displayed live (required) |
| Gamepass | 2× Hatch Speed | 349 | — |
| Gamepass | Extra Mixer (2 mixes at once) | 299 | — |
| Gamepass | Auto-Collect + Auto-Lock reminder | 199 | — |
| Gamepass | VIP: 1.2× money, 2 extra pads, name tag, VIP wild-egg colour | 699 | — |
| Dev product | Instant Hatch (25 / 49 / 99 by tier) | 25–99 | Not random |
| Dev product | Mutation Serum (forces a roll: Gold 60%, Giant 25%, Rainbow 12%, Glitch 2.5%, Prismatic 0.5%) | 49 | Odds table shown before purchase; hidden when `ArePaidRandomItemsRestricted` |
| Dev product | Cash packs | 99 / 299 / 999 | — |
| Dev product | Rebirth skip | 199 | — |
| Dev product | 10-min Base Shield | 29 | — |
| Limited | Weekly Event Species egg (also earnable via 7-day missions) | 149 | Fixed-species egg is not random; earnable path for restricted users |
| Private server | | 99/month | steal-free Co-Mix with friends |
- **Free players get:** every species (all are earnable/stealable), all zones via Rebirth, all mutations at base odds, trading.
- **Never paywalled:** any species, the Mixer, Rebirth, Co-Mix.
- **Expected Robux/DAU:** 1.5–4 for this genre [estimate, unverified]; the luck pass + serum are the dolphin items, Instant Hatch and cash packs serve whales.
### 9. Live ops — first 30 days
- **Update 1 (day 7):** Rebirth, 9th base species **Penguin** (+45 species), Wanted board, bug pass from launch data.
- **Update 2 (day 14):** Junkyard zone polish, **Tri-Mix** (if cut from MVP), 10th species **Alien**, steal-streak counter, monthly leaderboard season 1.
- **Update 3 (day 21):** Trading (with policy flags), new mutation **Void** (0.2%), Mutation Serum, first Index-completion badge.
- **Update 4 (day 28):** 7-day limited event **"Slime Storm"**: event-only base species Slime spawns in a temporary zone; event pass (149 R$) doubles Slime egg spawns; Slime hybrids stay in the Index forever (FOMO with no odds problem).
- **Admin abuse:** announced "Stampede Hour" on TikTok/Discord — dev joins random servers and spawns Legendary wild eggs; clip-bait, zero content cost.
- **Day-1 spike plan:** raise server cap only if steals stay fun (never above 8); DataStore queue with retry + session lock; kill switch for trading; hot-fix branch ready.
- **Flop triggers:** D1 < 25% after two balance patches → cut incubation times 50% and put the Mixer on the spawn tile; like ratio < 80% → stealing is too punishing: add a 2-min newbie shield and cap steals per victim per hour.
### 10. MVP scope (solo, strong Luau, weak art)
| System | Est. | Notes |
|---|---|---|
| Plot claim + pads + lock/shield | 3 days | Proven pattern (SaB) |
| Wild egg spawner + grab/carry/return-home | 3 days | Touch pickup, one thumb |
| Pet data model, income tick, ProfileService-style save | 3 days | |
| **Procedural pet builder** (6 body primitives, 12 accessories, colour blend, face decal, portmanteau namer) | 5 days | Weak-art workaround: hybrids are *assembled*, not modelled |
| Mixer + incubation timers that finish offline | 3 days | |
| Steal / slap / drop | 3 days | 7–8 players, no netcode beyond Roblox defaults |
| Mutations, tiers, server toasts | 2 days | Data tables |
| Mobile-first UI (HUD, Index, Mixer, shop, odds panels) | 5 days | |
| Monetization + PolicyService | 3 days | |
| Juice (sound, particles, shake, number pops) | 3 days | |
| Daily streak + leaderboards | 2 days | |
| Test / polish / thumbnail | 4 days | |
| **Total** | **~39 working days ≈ 6 weeks** | |
**Cut from MVP:** Rebirth (week 1), Tri-Mix (week 2), trading (week 3), Reef zone, events, private servers, mutation serum. Launch with 6 base species if the builder runs long.
**Prototype first — the Mixer reveal.** Build only: two placeholder pets, the recipe table, the procedural assembler, and the reveal (cracking, toast, name). **Pass:** ≥7 of 10 testers (Discord kids, 9–16) try a second mix *unprompted* within 60 s, and ≥70% can guess a hybrid's parents by looking at it. **Fail:** hybrids look like random junk (readability) or nobody mixes twice (no curiosity) → the game does not work; pivot to Pit Balls.
### 11. Competitors and risks
| Closest game | How this differs (one sentence) |
|---|---|
| **Steal An Egg** (2.2M peak, 7/server) | Their Fuse Machine turns 3 identical pets into a better copy; ours turns *any two species* into a new one, so the Index is combinatorial and your friend's pets matter. |
| **Steal a Brainrot** (25.8M peak) | Same steal grammar, but what you steal is something you *made*, not something you bought from a conveyor. |
| **Build a Pet** (parts off a conveyor → unique pets; popularity unverified) | Ours is genetics, not Lego: the hybrid is deterministic and shared, so it can be named, indexed, discovered first, and chased. |
**If a big studio clones it:** they will out-market me. Defence: ship first, ship weekly species (45 new hybrids per week for ~1 day of work), community-named species and first-discovery credits give the *original* Index social gravity clones cannot copy.
**Three most likely failure modes** — see Phase 5.
### 12. KPI targets (first 2 weeks)
| KPI | Target | Double down | Pivot |
|---|---|---|---|
| D1 retention | 35% | ≥ 40% | < 25% after 2 patches |
| D7 retention | 12% | ≥ 15% | < 7% |
| Avg session | 12 min (SaB 11, Animal Hospital 14) | ≥ 15 | < 8 |
| Like ratio | 88% | ≥ 90% | < 80% |
| Robux/DAU | 2 | ≥ 3 | < 1 with ≥ 5K DAU |
| Mixes per session | 3 | ≥ 5 | < 1.5 (core loop not landing) |
### Runner-up (3 lines) — **Pit Balls** (77)
Fire your hatched pets as balls up a per-player pit; they auto-bounce, break numbered bricks, fuse into evolved balls, and you rebuild your plot between runs (Ball x Pit, 1M+ sold, no Roblox version found).
Solo-buildable with primitives, watchable, "just one more run" — but weaker social layer and a real mobile-physics risk.
Pick this if the Mixer prototype fails its readability test.
---
## Phase 5 — Self-critique
### Must-pass checklist
- [PASS] **Fun within 10 s** — spawn on plot, egg rolls to you, grab + run + hatch by ~12 s; no menu.
- [PASS] **First reward < 60 s; first exciting moment in session 1** — Cat at ~12 s, first hybrid with server toast at ~50 s.
- [PASS] **Core action satisfying before progression** — egg crack: shake, confetti, pop SFX, number pop, portmanteau reveal (3 days budgeted for juice).
- [PASS] **A number visibly goes up** — $/s on HUD ticks from second 12; Index % counter.
- [PASS] **Visible reason to return tomorrow** — incubation timers finish offline, 8-h offline income, 7-day streak egg shown on the HUD before log-off.
- [PASS] **Rare item under ~1%** — Prismatic 0.1% per hatch; Prismatic Tri-Mix expected < 0.05% ownership.
- [PASS] **Long tail** — Rebirth ×10, combinatorial Index with weekly +45, monthly leaderboards.
- [PASS] **Social in-server** — steal eggs/pets *to* others; Co-Mix and discovery toasts *with* others.
- [PASS] **30-s clip readable** — cat + shark → Shargon, thief runs; the thumbnail is the mechanic.
- [PASS] **≥3 gamepasses, ≥3 dev products, nothing essential paywalled** — 6 passes, 6 products; all species, zones, Mixer, Rebirth earnable.
- [PASS] **Roblox policy** — every random purchase shows numeric odds summing to 100%; luck pass shows adjusted odds; serum hidden under `ArePaidRandomItemsRestricted`; trading gated by `IsPaidItemTradingAllowed`; no gambling loop; no scary/violent content; blobs are original.
- [PASS with caveat] **MVP in 4–6 weeks solo** — ~39 working days with Rebirth/Tri-Mix/trading deferred; the procedural builder is the schedule risk and is prototyped first.
- [PASS] **Weekly updates are data** — a new base species is one row + a body/accessory preset and yields ~45 hybrids; events are zone + spawn tables.
- [PASS] **6–12 players, no complex netcode** — 8 per server (SaB uses 8, SaE 7); default replication.
- [PASS] **One-thumb low-end mobile** — walk-to-pick-up, tap-to-place, big buttons; pets are ≤ 10 parts each; no per-player physics sims.
- [PASS] **No licensed IP** — original blobs, original portmanteau names, no brainrot memes, no Slime Rancher terms.
- [PASS] **One-sentence "why this instead"** — "Steal an Egg fuses copies; Mix a Pet makes new species."
- [PASS, unverified] **Name short, searchable, not taken** — "Mix a Pet" returned no Roblox game in search; could not query roblox.com search directly. Check in Studio before publishing; "Steal a Hybrid" is the fallback.
No item failed; the one caveat (build time) is handled by the MVP cut list.
### The three most likely ways this game fails
1. **Hybrids read as random junk.** If a 12-year-old cannot tell that Shargon is a shark + a dragon, the whole "I want that" loop dies. *Fix:* the readability test is the very first prototype gate (≥70% parent-recognition); bodies inherit from parent A only, colour from B, exactly one signature accessory per parent; kill the game before building the steal layer if it fails.
2. **Stealing makes new players quit (like ratio < 80%).** Steal a Brainrot sits at 85% likes — stealing is polarising. *Fix:* 2-minute newbie shield, eggs in the Mixer cannot be stolen in the last 10 s (rage prevention), max 3 successful steals per victim per hour, private servers at 99 R$.
3. **A studio clones it in a week and out-markets a zero-budget solo dev.** *Fix:* launch with the weekly-species cadence already scheduled (four updates pre-built as data), name species with the community, and lean on first-discovery credits so the original Index is the one worth being in; if a clone passes 5× my CCU, pivot marketing to "the original — 200 species" and push trading early.
---
## Sources
- [Top Roblox Games August 2026 — StudioKrew](https://studiokrew.com/blog/top-roblox-games-august-2026/)
- [Most Played Roblox Games Right Now — BloxQuiz](https://www.bloxquiz.gg/stats/most-played)
- [Roblox's Top Games, July 2026 — MaxPower Gaming](https://www.maxpowergaming.co/post/roblox-top-games-july-26)
- [RobloNews — Trending Games July/Aug 2026](https://roblonews.com/)
- [Steal An Egg — Rolimon's](https://www.rolimons.com/game/107778070777162)
- [Steal An Egg mechanics explained — Steal An Egg Wiki](https://steal-an-egg-wiki.wiki/en/guides/steal-an-egg-mechanics-explained/)
- [Steal An Egg beginner guide — LDPlayer](https://www.ldplayer.net/blog/roblox-steal-an-egg-beginner-guide.html)
- [All pets in Steal an Egg (index, rarities, income) — Eldorado](https://www.eldorado.gg/blog/steal-an-egg-all-pets-index/)
- [Steal a Brainrot — Rolimon's](https://www.rolimons.com/game/109983668079237)
- [Steal The Brainrot Base — Rolimon's](https://www.rolimons.com/game/103050497819513)
- [Roblox's Hit Game 'Steal A Brainrot' Battles Its Many Imitators — Bloomberg](https://www.bloomberg.com/news/articles/2026-03-24/roblox-s-hit-game-steal-a-brainrot-battles-its-many-imitators)
- [Animal Hospital (Anomaly) — Rolimon's](https://www.rolimons.com/game/78515283254292)
- [Every Roblox Anomaly Game — timeline — spottheanomaly.wiki](https://spottheanomaly.wiki/roblox-anomaly-games-list)
- [+1 Speed Keyboard Escape — roblox.com](https://www.roblox.com/games/95082159892680/1-Speed-Keyboard-Escape-Candy-Chocolate)
- [+1 Size Keyboard Escape — roblox.com](https://www.roblox.com/games/112263837967695/1-Size-Keyboard-Escape)
- [+1 Jump Keyboard Escape — roblox.com](https://www.roblox.com/games/92184831525884/1-Jump-Keyboard-Escape)
- [Grow A Garden 2 has launched — GosuGamers](https://www.gosugamers.net/entertainment/news/78614-grow-a-garden-2-has-launched-on-roblox-here-s-everything-new-added-in-this-sequel)
- [Paid random items policy guidelines — Roblox Creator Hub](https://create.roblox.com/docs/production/monetization/paid-random-items)
- [Korea's Loot-Box Rules Push Roblox to Disclose Item Odds Worldwide — TechTimes](https://www.techtimes.com/articles/319148/20260626/koreas-loot-box-rules-push-roblox-disclose-item-odds-worldwide.htm)
- [Experience guidelines (simulated gambling) — Roblox creator-docs on GitHub](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/promotion/experience-guidelines.md)
- [Scratch Brainrot Cards! — Rolimon's](https://www.rolimons.com/game/70627622565255)
- [Scratchy Loot Wiki](https://scratchy-loot-wiki.wiki/)
- [Scritchy Scratchy — Steam](https://store.steampowered.com/app/3948120/Scritchy_Scratchy/)
- [Raccoin review — Kotaku](https://kotaku.com/raccooin-review-balatro-like-coin-pusher-is-it-good-steam-pc-2000683914)
- [Meccha Chameleon breakout — GamingBible](https://www.gamingbible.com/news/platform/steam/steam-breakout-indie-winning-over-players-088454-20260619)
- [10 Best Indie Games of 2026 So Far — TheGamer](https://www.thegamer.com/best-indie-games-of-2026-so-far/)
- [Biggest Surprise Success Stories of Gaming in 2025 — TheGamer](https://www.thegamer.com/2025-gaming-success-stories-surprising-hits/)
- [BALL x PIT guide — CreativeGameLife](https://www.creativegamelife.com/ball-x-pit-kenny-sun-devolver-digital-guide)
- [Mewgenics Breeding — wiki.gg](https://mewgenics.wiki.gg/wiki/Breeding)
- [Global Mobile Game Rankings July 2026 — FoxData](https://foxdata.com/en/blogs/global-mobile-game-rankings-july-2026-top-15-downloads-revenue/)
- [Steal a Pet — roblox.com](https://www.roblox.com/games/74866348003583/Steal-a-Pet)
- [Build a Pet — roblox.com](https://www.roblox.com/games/136814017281466/Build-a-Pet)
- [Pet Merge Simulator — Rolimon's](https://www.rolimons.com/game/11434115364)
- [Steal a Brainrot Fuse Machine — Fandom](https://stealabrainrot.fandom.com/wiki/Fuse_Machine)
