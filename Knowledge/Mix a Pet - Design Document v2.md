---
date: 2026-08-25
created: 2026-08-25
updated: 2026-08-25
type: research
tags:
  - research
  - game-design
  - roblox
  - design-doc
project: "[[Mix a Pet]]"
version: v2.4
status: active
sources:
  - "https://claude.ai/code/artifact/008c428e-eaea-46c9-8055-e217e3d52001"
  - "https://studiokrew.com/blog/top-roblox-games-august-2026/"
  - "https://www.rolimons.com/game/107778070777162"
  - "https://create.roblox.com/docs/production/monetization/paid-random-items"
  - "[[2026-08-25 - Mix a Pet run 3 (independent run, verbatim)]]"
confidence: medium
ai-first: true
---

# Mix a Pet - Design Document v2

> **For future agent:** This is the complete design document for [[Mix a Pet]] as locked on 2026-08-25 (v2.4): the August 2026 Roblox market scan, ten scored candidates, a comparison of two independent runs that both picked Mix a Pet, the merged deep dive (first 60 seconds, loops, retention, grind, virality, monetization, live ops, MVP scope, competitors, KPIs) and the must-pass checklist. Market numbers are dated 2026-08-24 and drift fast - re-verify before quoting. Design numbers (odds, prices, day estimates) are untested targets, confidence medium. The same content is published as a private HTML artifact at the URL in `sources`.

**Where things changed after v1:** see "Run comparison" for the merged decisions; sections 6 and 10 carry later clarifications (pedestals/storage, species-vs-pets, visual language, asset list, stop rule, tester protocol), all added 2026-08-25.

---

**Situation used to constrain everything:** solo developer, strong Luau scripter (building/UI medium, VFX basic), 4–6 weeks to MVP, under 5,000 Robux budget, comfortable with tycoon/incremental and timer/hatch/collect loops. No excluded genres were given, so horror and round-based were deprioritised for team-fit rather than banned. Target audience: core Roblox, 9–16, mobile-majority.

**Winner:** **Mix a Pet** — scored first in two independent runs (85 and 86 / 95). **v2 (24 Aug):** the two runs were merged; see "Run comparison" below for what was decided and why. Pitch: mix any two pets into a species nobody has seen, with both parents' mutations — and steal your neighbour's egg before it hatches.

> Data honesty: live player counts differ wildly between trackers (StudioKrew shows Steal an Egg at ~282K CCU in Aug 2026; Bloxodes shows 812K). Treat every number below as directional, not exact. Anything I could not confirm is marked **unverified**.

---

## Phase 1 — Market scan (August 2026)

### Dominant Roblox loops right now

| # | Loop | Games proving it | Psychological need | Why it works | Saturation |
|---|---|---|---|---|---|
| 1 | **Steal / raid** | Steal a Brainrot (2025), Steal an Egg (2026, top-5 CCU), Grow a Garden 2 night raids | Status, schadenfreude, loss aversion | Every rare item is a story: someone can take it. Small servers make rivalry personal. | **Crowded and still the biggest wave.** StudioKrew: "the theft loop stopped being a mechanic and became a genre." Verified after run 3: Steal An Egg was created 25 Jul 2026 and hit a 2.2M all-time peak on 23 Aug — a month after launch. |
| 2 | **Hatch / collect / pet income** | Steal an Egg (78 pets, 8 rarities, $1/s → $8M/s), Pet Sim 99, Adopt Me | Variable reward, collection completion | The egg reveal is the single most proven clip moment on Roblox. | **Crowded but evergreen** — always room for a new twist on the reveal. |
| 3 | **Garden / timer** | Grow a Garden, Grow a Garden 2 (June 2026) | Appointment, nurture, "check on my stuff" | Timers running while away are the best D1 hook on the platform. | **Dying as a standalone.** GaG2 dropped #3 → #8 (–66%) in Aug despite a month-long Fall Harvest event. Timers still work *inside* another loop. |
| 4 | **Idle tycoon with stacked resets** | Sell Lemons (~135K CCU June), Buy Lemons | Mastery, number-go-up, "one more reset" | Rebirth → Evolution → Ascension layers stretch a tiny game into weeks. | **Open-ish / rising**, but almost none have a social layer. |
| 5 | **Body-stat incremental ("+1 Speed")** | +1 Speed Keyboard Escape (early 2026, 97–98% rating), +1 Speed Monkey Escape | Instant comprehension, ASMR feedback | The name is the tutorial; every step is a reward. | **Hyper-cloned within weeks** (jello/ninja/diamond versions). Late entrants die. |
| 6 | **RNG clicker / kick** | Kick a Lucky Block (1.2B visits by June) | Anticipation, zone unlocks | Kick power → zone → rarity; rebirth converts power to multiplier. | **Rising, cloning underway.** |
| 7 | **Collect-sell-buy ASMR** | Clean all the Leaves (launched 21 Jul 2026, ~106K CCU, 12-player co-op) | Tidiness satisfaction, co-op roles | "Collect → sell → buy → unlock" with juicy feedback. | **Open lane today, but** by the time a 4–6 week MVP ships, expect 20+ clones (see lane 5). |
| 8 | **Fishing** | Fisch, Fish It (~143K CCU) | Patience, index completion, weather/mutation chase | Long tail from mutations × locations. | **Crowded.** |
| 9 | **Round-based co-op survival** | 99 Nights in the Forest (top-10), Dead Rails | Cooperation, tension | | **Crowded**, and needs combat/AI systems — off-fit for this team. |
| 10 | **Horror** | Animal Hospital (Anomaly) (#2 CCU, 451 "Most Recommended" placements) | Fear + reaction clips | Algorithm now rewards retention metrics with placements. | Off-genre. |
| 11 | **Donate / status; dress-up / rating** | Pls Donate; Dress To Impress | Status, self-expression | | **Winner-take-all** lanes — not worth entering. |

**Two takeaways that shaped the candidates:** (1) the platform is rewarding *collection depth* over event novelty (the GaG2 drop), and (2) the "make it personal in a 6–12 player server" pattern is what separates the 2025–26 hits from older simulators.

### Steam / itch / mobile hits (last ~18 months) with small-scope mechanics

| Game (release) | Core mechanic | Roblox status | Fit for this team |
|---|---|---|---|
| **Mewgenics** (Feb 2026, 1M+ sold) | Breed cats; kittens inherit stats/abilities/body parts with stated probabilities; mutations pass down; inbreeding has consequences | Only small, apparently inactive games ("Breed An Animal", "Merge Pets!" — both showed no running servers when checked). **No breeding game found near the top charts — unverified.** | **Excellent** — it is hatch/collect + timers, which is exactly this team's wheelhouse. |
| **Ball x Pit** (Oct 2025; mobile Mar 2026) | Brick-breaker roguelite + base building between runs | No known Roblox version (**unverified**) | Good mechanic, but physics-heavy sim on mobile + server authority is a risk for a solo dev. |
| **Meccha Chameleon** (Jun 2026, 1M+ sold, ~245K peak CCU) | Hide-and-seek where you paint your body to match the stage | Almost certainly cloned already (**unverified**) | Round-based, painting system — off-fit. |
| **Kick a Lucky Block-adjacent Steam titles: Nubby's Number Factory** (Feb 2025), **Cloverpit** (Sep 2025) | Pachinko / slot-machine roguelites | Some plinko games exist | **Avoid** — simulated-gambling patterns are a policy risk for an under-13 audience. |
| **Guntouchables** (Aug 2025, 2M claimed free) | Co-op bullet-hell roguelite | Many Roblox shooters | Needs combat, AI, netcode — off-fit. |
| **Slay the Spire 2** (Mar 2026, ~7M sold) | Roguelike deckbuilder with 4-player co-op | Roblox deckbuilders exist but none are big | Cards are data, but a mobile deckbuilder UI is a large UI job for a solo dev. |
| **PEAK** (Jun 2025) | Co-op climbing | Cloned (**unverified**) | Off-fit. |
| **Big Walk** (Aug 2026) | Co-op exploration with friends | — | Too large. |

---

## Phase 2 — 10 candidates

| # | Name | Loop | Lane | Twist (one sentence) | Origin |
|---|---|---|---|---|---|
| 1 | **Mix a Pet** | Hatch → place on plot for income → put two pets on a Nest → timed egg → baby inherits species + mutations | Hatch/collect + timer | You don't *find* the rare pet, you *make* it: mutations stack across generations, and Secret species only exist as mix recipes. | Mashup + Steam (Mewgenics) |
| 2 | **Merge Zoo** | Drag two identical animals together → next tier; animals earn on your plot | Hatch/collect + mobile merge | Every merge has a mutation chance, so the chain never feels deterministic. | Mobile conversion |
| 3 | **Pit Breaker** | Buy balls that bounce forever against ore walls; ore funds base and more balls | Idle tycoon | Ball x Pit's brick-breaker as an idle screen you can leave running. | Steam conversion (Ball x Pit) |
| 4 | **Mow a Lawn** | Mow → sell grass → better mower → bigger lawns; lawns regrow on timers | Collect-sell-buy ASMR | Neighbours' lawns regrow while you're away; mow a friend's lawn for tips. | Original twist (Clean all the Leaves lane) |
| 5 | **Crack a Geode** | Buy geodes, tap to crack, gems inside by rarity; sell; rebirth | RNG clicker | Geodes "ripen" on your shelf while offline, so the RNG reveal is also the D1 hook. | Original twist (Kick a Lucky Block lane) |
| 6 | **Bug Net** | Swing net at wandering bugs, catch minigame, index; terrarium timers | Fishing-lane variant | Fisch's index/mutation chase with bugs that lay eggs in your terrarium overnight. | Original twist |
| 7 | **Flip a House** | Buy wrecked house, tap-clean/paint, sell for profit | Tycoon | House-Flipper loop with a 60-second flip. | Mobile/PC conversion (older than 18 months) |
| 8 | **Chameleon Tag** | Paint yourself to match the map, hide from seekers | Round-based | Meccha Chameleon on Roblox. | Steam conversion |
| 9 | **Backpack Brawl** | Arrange items in a grid; auto-battle other players' saved backpacks | Autobattler | Async PvP: no netcode, opponents are snapshots. | Steam conversion (Backpack Battles, 2024) |
| 10 | **Grow a Colony** | Ant farm that digs tunnels on timers; queens produce rare ants | Garden/timer | GaG's timers but the "garden" grows *downward* and is visible from the surface. | Original twist |

---

## Phase 3 — Score and kill

Weights: Hook ×3, Retention ×3, Grind ×2, Monetization ×2, Virality ×3, Buildability ×3, Differentiation ×2, Trend ×1. Max 95. Under 65 = do not build.

| Candidate | Hook | Ret. | Grind | Money | Viral | Build | Diff. | Trend | **Total** |
|---|---|---|---|---|---|---|---|---|---|
| **1. Mix a Pet** | 4 (12) | 5 (15) | 5 (10) | 5 (10) | 4 (12) | 4 (12) | 5 (10) | 4 (4) | **85** |
| **5. Crack a Geode** | 5 (15) | 3 (9) | 4 (8) | 4 (8) | 4 (12) | 5 (15) | 2 (4) | 3 (3) | **74** |
| **3. Pit Breaker** | 5 (15) | 3 (9) | 4 (8) | 4 (8) | 5 (15) | 2 (6) | 4 (8) | 4 (4) | **73** |
| 2. Merge Zoo | 5 (15) | 3 (9) | 3 (6) | 4 (8) | 3 (9) | 5 (15) | 3 (6) | 3 (3) | 71 |
| 4. Mow a Lawn | 5 (15) | 2 (6) | 3 (6) | 3 (6) | 4 (12) | 5 (15) | 2 (4) | 2 (2) | 66 |
| 10. Grow a Colony | 3 (9) | 4 (12) | 4 (8) | 4 (8) | 3 (9) | 4 (12) | 3 (6) | 1 (1) | 65 |
| 6. Bug Net | 3 (9) | 4 (12) | 4 (8) | 4 (8) | 3 (9) | 3 (9) | 3 (6) | 3 (3) | 64 |
| 8. Chameleon Tag | 4 (12) | 2 (6) | 2 (4) | 2 (4) | 5 (15) | 2 (6) | 3 (6) | 3 (3) | 56 |
| 9. Backpack Brawl | 2 (6) | 4 (12) | 3 (6) | 3 (6) | 3 (9) | 2 (6) | 4 (8) | 3 (3) | 56 |
| 7. Flip a House | 2 (6) | 3 (9) | 3 (6) | 3 (6) | 3 (9) | 2 (6) | 3 (6) | 2 (2) | 50 |

**Killed:**

- **Merge Zoo (71)** — merging is deterministic; once players know the chain there is no chase, and "Merge Pets!" / "Pet Merge Simulator" already own the name space.
- **Mow a Lawn (66)** — highest hook, weakest week-3: collect-sell-buy dead-ends, and the Clean-all-the-Leaves lane will have 20 clones before this ships.
- **Grow a Colony (65)** — riding the garden/timer lane the month its flagship sequel fell 66%.
- **Bug Net (64)** — a catch minigame needs weeks of feel-tuning a solo dev doesn't have; Fisch already owns "index + mutation."
- **Chameleon Tag (56)** — round-based, painting system, needs 10+ players to be fun; off-skills.
- **Backpack Brawl (56)** — nothing fun in the first 10 seconds; the fun is in build 5.
- **Flip a House (50)** — every house is hand-made content; scoping nightmare.

**Survivors:** Mix a Pet (85), Crack a Geode (74), Pit Breaker (73). Pit Breaker lost to Geode on buildability: many-ball physics on low-end phones with server-side validation is exactly the kind of system that eats week 5 and 6.

---

## Run comparison — Two independent runs, one winner

Your template says the best idea is the one that survives multiple runs. Two runs (this one and "run 3", researched the same day from different sources) both scored **Mix a Pet** first — 85 and 86 out of 95 — and both killed the same lanes for the same reasons (garden timers declining, +1 Speed cloned weekly, slot/scratch/pusher blocked by the simulated-gambling rule). That agreement is the signal. Where they differed, the choices below were made on 24 Aug and are what the rest of this document now describes.

### Where the runs agreed (build this)

| Element | Run 1 (this doc) | Run 3 | Verdict |
|---|---|---|---|
| Core verb | Put two pets on a Nest → new pet | Put two pets in a Mixer → new hybrid | **Same loop.** Name it the **Mixer**. |
| Timer as the D1 hook | Nest timers finish offline | Incubation finishes offline | Same. |
| Mutations inherit | 50% per parent, 75% if both | 50% per parent, 100% + step-up if both share one | **Use run 3's rule** — "two Golds can make a Rainbow" is a better sentence. |
| Friend mechanic | Guest Nest: both get an egg | Co-Mix: both get the hybrid egg | Same. Call it **Co-Mix**. |
| Weekly content is data | New species family per week | New base species = +N hybrids for a day of work | Same. |
| Prototype first | The Nest reveal | The Mixer reveal | Same gate, merged pass test below. |
| Name | Mix a Pet | Mix a Pet (alt: Steal a Hybrid) | Same. Avoid *Steal a Pet* (BIG Games) and *Build a Pet* — both exist. |

### Where they disagreed (decided 24 Aug)

| Fork | Run 1 | Run 3 | Decision |
|---|---|---|---|
| **Stealing** | Held back; "nobody can take yours" was the pitch | Full Steal-a-Brainrot grammar: steal eggs *and* pets | **Egg-only steal with a kill switch.** Eggs incubating in a Mixer can be taken; hatched pets and your Index cannot. One server flag turns theft off if the like ratio drops under 80%. |
| **What a mix produces** | Species from eggs; mutations inherit; hidden "Secret" recipes make new species | Any two base species = a deterministic new species (Cat + Shark = Shargon), assembled procedurally | **Deterministic hybrids + inherited mutations**, built by the cheap rule "body from parent A, colour from parent B, one signature accessory from each." Falls back to run 1's egg-species model if the prototype misses 70% parent-recognition. |
| Eggs come from | An Egg Shop | Wild eggs you grab in zones and carry home | **Both.** Wild eggs share the carry system that theft needs anyway; a small shop sells Basic eggs so nobody is ever blocked. |
| Server size | 12 | 7–8 | **8.** Steal an Egg runs 7, Steal a Brainrot 8; theft needs small rooms. |

### Facts from run 3 that were verified and now constrain the design

- **Steal An Egg**: created 25 Jul 2026, 7 players per server, all-time peak **2,200,518** concurrent (23 Aug 2026), 785K live, 93.6% like ratio (Rolimon's). Theft is not a peaking lane; it is the biggest wave on the platform right now. Run 1's "crowded/peaking" read was too cautious.
- **Roblox paid-random-items policy** (Creator Hub, current): every paid random item must show all outcomes with numeric odds summing to 100% *before* purchase; "paid items that augment the odds of other random outcomes must also be explained before purchase" (luck passes, pity systems); indirect purchases (keys, tokens) are covered; users with `PolicyService.ArePaidRandomItemsRestricted` must get an earnable path, a fixed-price option, or the feature hidden; users with `IsPaidItemTradingAllowed = false` must not be able to trade paid random outcomes. Every monetization item below is written to these rules.

---

## Phase 4 — Deep dive: Mix a Pet (v2, merged)

### 1. Elevator pitch

"Mix a cat with a shark and get a Shargon nobody has ever seen — with both parents' mutations — then steal your neighbour's egg before it hatches."

### 2. Name, icon, thumbnail, keywords

| | |
|---|---|
| **Names** | **Mix a Pet** (primary — follows the Grow a / Steal a / Kick a pattern the algorithm and kids already parse). Backups: **Steal a Hybrid**, **Hatch a Hybrid**. Neither backup surfaced as an existing game (**unverified**). Do not use *Steal a Pet* (BIG Games) or *Build a Pet* — both exist. Use "Mix" and "Mixer" everywhere in UI; never "breed/mate". |
| **Icon** | Two blob-pets (cat-blob left, shark-blob right) with a glowing "+" between them and a cracking egg beneath. Three colours, readable at 64 px. |
| **Thumbnail** | One huge split-face hybrid — left half cat, right half shark — a thief mid-sprint carrying an egg, text "MIX THEM" / "STEAL IT", shocked avatar face in the corner. Commission this one (≈3–5K Robux); it is the only thing worth the budget. |
| **Keywords** | mix, hybrid, steal, egg, hatch, pet, pets, fuse, mutation, mutations, mixer, collect, index, simulator, tycoon, rare |

### 3. The first 60 seconds

| Time | Player sees / does / gets |
|---|---|
| **0–3 s** | Spawns *on their own plot* (8 plots around a central Meadow; each plot shows 8 pedestal pads — 2 lit, 6 locked with price tags — and a Mixer pod). A wild egg is already rolling onto the plot with a bouncing arrow: **GRAB**. No menu, no tutorial screen. |
| **3–8 s** | Touch the egg → the character auto-carries it (one thumb: just walk). Drop it on a pedestal → a 5-second hatch timer (starter only). |
| **8–12 s** | Egg cracks: shake, burst, confetti, pop sound, card slides in **"Cat · Common"**, **"+$1/s"** floats up and coins start popping. *Fun action and first reward inside 12 s.* |
| **12–30 s** | Prompt: "Wild eggs in the Meadow →" (20 studs away). A Frog egg sits by the pond; grab it, run home. An egg only counts once it crosses your plot line (Steal An Egg's rule) — which is also how theft will work later. |
| **30–40 s** | Hatch #2 (5 s) → **Frog**. The Mixer pod pulses **MIX**; tap both pets → 15-second first mix. |
| **40–50 s** | Mixer flashes, the egg cracks, server-wide toast: **"NEW SPECIES: FROCAT — discovered by Rokunin"**, +$8/s. *First wow under 50 s.* |
| **50–60 s** | Coins tick; "3rd pedestal — $50" glows (affordable at ~90 s). A toast rolls past: "*Ava hatched a GOLD SHARGON*" and the Wanted board shows the richest incubating egg on the server with a "Steal?" hint. *First "I want that."* |
| **≤ 3 min** | First meaningful choice: mix your two best pets (parents are consumed) or keep them earning; lock your plot (60-s shield) or go grab a Bee egg. |

### 4. The three loops

```
CORE LOOP (10–30 s)
  grab wild egg → carry home → hatch (juice) → pedestal earns → MIX → new species toast
        └──────────── feeds pets and cash into ────────────┐
                                                           ▼
SESSION LOOP (5–15 min)
  buy pedestals → mix up a tier → incubate (2–20 min) → steal a rival's incubating egg
  → shield your own → Co-Mix with a friend → log off with eggs cooking
        └──────── feeds species, mutations and discoveries into ────┐
                                                                    ▼
META LOOP (days → weeks)
  Index (64 species at launch, +17 per weekly base species) → first-discovery credits
  → stacked mutations → Tri-Mix recipes (Rebirth 1) → leaderboards → New Bloodline (rebirth)
  → back to core for the one species you are missing
```

Core produces raw pets; session converts them into hybrids and steals; meta turns hybrids into status (Index %, discovery credits, leaderboards) that sends the player back to the core loop for the one base species they still need.

### 5. Retention systems

**(a) Tomorrow**

- Mixer timers scale with parent tier: Common pair 15 s → Rare 10 min → Legendary 2 h → Mythic 8 h. They keep running offline and the HUD says "Shargon egg hatches in 6h 12m" *before* you log out. (Proven: Grow a Garden crops, Steal An Egg incubation.)
- Offline coin income capped at 8 h (24 h with a gamepass). (Proven: Sell Lemons, Steal The Brainrot Base.)
- 7-day login streak with rising rarity → day 7 = a Rare-zone egg; missing a day resets. (Proven: Pet Sim 99.)
- Three daily missions from week 2 ("Mix 2 pets", "Steal 1 egg", "Hatch a Bee") → Mission Egg.

**(b) Week 3**

- **Combinatorial Index**: 8 base species → 56 ordered hybrids (body from parent A, colour from B, so Cat+Shark ≠ Shark+Cat) + 8 base = **64 species at launch**; every weekly base species adds 16 hybrids + itself. Each species page carries a **first-discovery credit** — the name of the first player on that server shard to hatch it, permanently. (Pokédex meets Pls Donate status; proven by Fisch bestiary + Pls Donate leaderboards.)
- Mutations that inherit and stack (table in §6); two parents with the same mutation step it up.
- **Tri-Mix** at Rebirth 1: a hybrid + a third base species → curated Secret species from a hidden recipe table (e.g. Shargon + Ghost = "Wraithfin"). Recipes are never shown in-game; the community discovers and posts them. (Proven: GaG secret mutations, Little Alchemy.)
- **New Bloodline** (rebirth) at $1M: wipes pets except one Heirloom, keeps the Index and discovery credits, grants +10% permanent mutation luck and unlocks the next zone. (Proven: every rebirth simulator; Sell Lemons' layered resets.)
- Leaderboards (week 2): Best Pet Value, Species Discovered, Steals. Monthly seasons.

**(c) Social**

- *To* others — **egg-only theft**: an egg incubating in someone's Mixer can be grabbed and carried home while the owner is off-plot; it hatches for you, with the species the recipe dictates. Hatched pets, pedestals and the Index are never stealable. Guardrails: 2-minute newbie shield, eggs cannot be taken in the last 10 s of incubation (rage prevention), max 3 successful steals per victim per hour, 60-s plot shield on a cooldown, and a **server-level kill switch** that turns theft off without a code deploy. (Proven: Steal An Egg 2.2M peak; guardrails are run 3's like-ratio fixes.)
- *With* others — **Co-Mix**: put your pet and a friend's pet in either Mixer and *both* players get the hybrid egg. It is the only way to get a hybrid whose base species you do not own yet. "Join my server, bring your Dragon."
- Server-wide discovery toasts for every new species and Legendary+ hatch; pet cards in chat; walkable plots where mutations read at a glance (scale, tint, particles); the Wanted board.

**(d) Comeback hooks**

- Lapsed 3+ days → "3 eggs hatched while you were away" + a Welcome-Back Egg of the newest base species + 24 h of 2× luck. Roblox experience notifications when a Mythic+ egg finishes. Weekly species give returning players a visible "NEW" tab in the Index.

### 6. The grind

**Base species (8 at launch) and where their wild eggs spawn**

| Zone | Species (tier) and wild-egg odds in that zone |
|---|---|
| Meadow (free) | Cat (Common) 44% · Frog (Common) 30% · Bee (Uncommon) 19% · Mushroom (Rare) 5% · **Shark (Epic) 2%, pond only** — the thumbnail hybrid must be reachable at launch |
| Junkyard ($25K or Rebirth 1) | Robot (Rare) 55% · Ghost (Epic) 40% · Dragon (Legendary) 5% |
| Reef ($500K or Rebirth 2, Update 2) | Shark (Epic) 60% · Dragon (Legendary) 25% · Mystery egg (any base) 15% — makes Shark farmable; at launch it is a 2% pond drop or a Co-Mix |

Basic Egg in the shop ($25): Cat 55% · Frog 35% · Bee 9% · Mushroom 1%. Every egg's odds are shown on the pad before purchase.

**Pedestals and storage (the two sinks).** Every plot shows 8 pedestal pads; 2 are lit at spawn and pads 3–8 cost $50 · $250 · $1K · $5K · $25K · $100K (visible price tags, tycoon-button style). Rebirth 1 extends the plot with a second row of 4, Rebirth 2 a third; VIP adds 2. Pets not on a pedestal go to the **Pet Box** (20 slots, +20 with a gamepass) so nobody loses a species they need for the Index, but the box earns nothing — only pedestals earn. Pedestals cap income, the Mixer consumes parents, and the Box is finite: that is what makes "mix it or keep it earning" a real choice from minute 3.

**Hybrid tier** = round-up of the parents' average tier **+1** (Cat + Frog = Uncommon; Shark + Dragon = Mythic). Income ≈ ×5 per tier (Steal An Egg's curve: Common $1–6/s up to eight figures per second at the top). Mixing two hybrids does not make a new species — it re-rolls mutations on parent A's species, which is the mutation-breeding game for players who have finished the pair index.

**Mutations (rolled on every hatch; odds shown in the Index):**

| Mutation | Multiplier | Base roll | Visual |
|---|---|---|---|
| Shiny | ×1.5 | 6% | sparkle particles |
| Giant | ×2 | 3% | 1.6× scale |
| Frozen | ×3 | 1.5% | ice tint + mist |
| Golden | ×5 | 0.8% | gold material + glow |
| Rainbow | ×10 | 0.15% | hue cycle |
| Void | ×25 | 0.02% | black with purple particles |

Inheritance: each parent's mutation passes at 50%; if both parents carry the *same* mutation it passes at 100% **and** has a 25% chance to step up one tier (two Goldens → a Rainbow). Max 3 mutations per pet, multiplicative (Golden Giant Frozen = ×30). Pass-down decays 10% per generation so Golden does not become the default by day 3.

**Visual language — tier, mutation and parentage on separate channels.** *Tier* (grey / green / blue / purple / orange / red / black-rainbow for Secret) is shown by the nameplate colour and tier word, a matching pedestal ring glow, base size (Common ×1.0 → Mythic ×1.5), and an aura from Epic up (Legendary: soft floor ring; Mythic: floating idle + ground effect). *Mutation* lives on the body: Golden material, Frozen tint + mist, Rainbow hue cycle, Void black + purple, Shiny sparkle, Giant scale (multiplies with tier size, capped at ×2.5). *Parentage* is shape: body from A, one signature accessory from each parent — still readable when Golden or Rainbow overrides parent B's palette (same compromise as Grow a Garden's Gold/Rainbow crops). Build rule for the 8 bodies: silhouette complexity follows tier — Common one feature, Epic two, Legendary three — so a Dragon is visibly "more" than a Cat before any effect is applied. Two plain pets of the same species look identical on purpose; all within-species variety comes from mutations.

**Species vs. pets.** 64 is the species count (Index entries). With 6 mutation types and up to 3 stacked (no duplicates), each species has 1 + 6 + 15 + 20 = **42 variants**, so launch content is 64 × 42 = **2,688 distinct pets**, and each weekly base species adds 17 × 42 = 714 more. Hybrid × hybrid never creates a new species (it re-rolls mutations on parent A's species) and generation number is cosmetic — both keep the species list deterministic so discovery credits and "ALL 64" videos work. The Index counts *species* for its completion % (reachable in ~25 h); mutations appear as an optional badge shelf per species (6 × 64 = 384 badges) so completionists have a long tail without making 100% impossible.

**Chase item:** a **Void Tri-Mix** (e.g. Void Wraithfin). Needs Rebirth 1, a Secret recipe, and either a fresh 1-in-5,000 Void roll or a Void parent. Expected under 0.05% of players; server flash + global toast on hatch.

| Milestone | Free-player time | Why it feels earned |
|---|---|---|
| First hybrid | 1 min | You *chose* the pair |
| First Rare hybrid | ~20 min | Needed a Mushroom egg or a steal |
| All 8 base species | ~2 h | Requires a raid or a Co-Mix for Dragon |
| First Legendary-tier hybrid | ~6–8 h | Two Epic+ parents consumed — real sacrifice |
| Rebirth 1 (unlocks Tri-Mix) | ~10 h | Resets money, keeps Index and credits |
| Full pair index (64 species) | ~25 h | Public % badge |
| First Secret (Tri-Mix) | ~15–30 h | Recipe knowledge, not luck |
| Void anything | luck-gated, ~100 h expected — or steal the egg | Everyone in the server saw the flash |

**No dead-end:** Bloodline ladder (×1.5 income per rebirth, 10 tiers), one new base species every week, new Secret recipes weekly, monthly leaderboard seasons, mutation slot 3 gated behind Bloodline 2. The Index never completes.

### 7. Virality

**Clip moments**

1. The reveal of an absurd pair — "what does Ghost + Bee make?" — with both parents' faces on the shell.
2. Stealing an egg with 11 seconds left on the timer (the 10-second lock is exactly what makes it a chase).
3. Server-wide "NEW SPECIES DISCOVERED BY <name>".
4. The Void screen-flash.
5. Co-Mix: a friend's Rainbow and your Frozen, both players screaming at the same egg.

**Video titles the game writes for you**

- "I Mixed a SHARK with a DRAGON in Roblox…"
- "STEALING the RAREST HYBRID EGG from my FRIEND"
- "Every Pet Combo in Mix a Pet (ALL 64)"
- "SECRET Tri-Mix Recipes NOBODY Knows"
- "Two GOLDEN Pets Gave Me a RAINBOW?!"
- "0 to VOID in 24 Hours"

**Why a player calls a friend:** Co-Mix — you cannot get *their* species' hybrids without them, and a private server makes it steal-free. **Built-in sharing:** discovery toasts, Index credits, Wanted board, visible plots, monthly leaderboards. **First thumbnail:** the split-face hybrid — a stranger understands "two animals became one" in half a second.

### 8. Monetization

All items accelerate; none gate. Written to the current paid-random-items rules.

| Type | Item | Price (R$) | Policy note |
|---|---|---|---|
| Gamepass | 2× Coins | 399 | — |
| Gamepass | Lucky Mixer — 2× mutation odds | 499 | Augments random odds → the Index and Mixer show the *adjusted* odds live while active (required) |
| Gamepass | 2× Hatch Speed | 349 | — |
| Gamepass | Extra Mixer (2 mixes at once) | 299 | — |
| Gamepass | Auto-Collect + shield reminder | 199 | — |
| Gamepass | VIP: +25% coins, 2 extra pedestals, name tag, daily Rare egg | 699 | — |
| Dev product | Instant Hatch | 25 / 49 / 99 by tier | Not random |
| Dev product | Mutation Serum — forces a roll (Shiny 60%, Giant 25%, Frozen 12%, Golden 2.5%, Rainbow 0.5%) | 49 | Full odds table before purchase; hidden for `ArePaidRandomItemsRestricted` users, who get the serum from the 7-day streak instead |
| Dev product | Coin packs | 99 / 299 / 999 | — |
| Dev product | Royal Egg (Reef odds) | 75 | Odds card before purchase; restricted users see a fixed-species egg at the same price |
| Dev product | Server Luck Party — 3× mutation luck for everyone, 15 min | 299 | Adjusted odds shown server-wide during the party; buyer's name on the banner |
| Dev product | 10-min Plot Shield | 29 | — |
| Dev product | Bloodline Skip | 149 | — |
| Limited | Weekly event species egg (also earnable via 7-day missions) | 149 | Fixed species, not random |
| Private server | Steal-free Co-Mix with friends | 99/month | — |

**Free players get:** every species, every mutation, every Secret recipe, every zone via Rebirth, every leaderboard. **Never paywalled:** the Mixer, Co-Mix, Rebirth, any species. **Trading:** not in MVP; when it ships (week 3+) it is gated by `IsPaidItemTradingAllowed`, and paid-random outcomes are flagged untradeable for ineligible users. **Expected Robux/DAU:** 2–6 R$ (run 1 said 5–15, run 3 said 1.5–4; both **estimates, unverified**). The luck pass and serum serve dolphins; Instant Hatch and coin packs serve whales; the Server Luck Party lets a whale flex to the whole room.

### 9. Live ops — first 30 days

| Week | Update | Content |
|---|---|---|
| 1 (day 7) | **Rebirth + Penguin** | New Bloodline (if cut from MVP), 9th base species Penguin (+17 species), Wanted board polish, bug pass from launch data |
| 2 (day 14) | **Reef + leaderboards** | Reef zone, 10th species Alien, 3 leaderboards, daily missions, steal-streak counter, season 1 |
| 3 (day 21) | **Tri-Mix + Void** | Tri-Mix recipes (6 Secrets), Void mutation, Mutation Serum, first Index-completion badge |
| 4 (day 28) | **"Slime Storm"** (7-day event) | Event-only base species Slime spawns in a temporary zone; event pass (149 R$) doubles Slime egg spawns; Slime hybrids stay in the Index forever — FOMO with no odds problem |

**Admin abuse:** announced "Stampede Hour" — the dev joins random servers and spawns a Legendary wild egg all 8 players chase; zero content cost, pure clips.

**If it spikes on day 1:** do not touch the economy for 72 h; DataStore queue with retry and session lock; never raise server size above 8; theft kill switch and trading kill switch ready; post a code in the description; DM the first three YouTubers with the Update 1 date.

**Pivot triggers:** D1 under 25% after two balance patches → halve incubation times and put the Mixer on the spawn tile. Like ratio under 80% → theft is too punishing: flip the kill switch, add the 2-min shield if missing, cap steals harder, then re-enable. Under 50 CCU after two updates → shelve; the Mixer, assembler and plot systems port straight into the runner-up.

### 10. MVP scope for a solo strong scripter

| System | Days | MVP? |
|---|---|---|
| Data save (session lock, pet schema, migration versioning) | 2 | Yes |
| Plot claim, 8 pedestal pads (2 unlocked, 6 purchasable), Pet Box storage, income tick, coin pop + collect, plot line | 3 | Yes |
| Wild egg spawner per zone + grab/carry/return-home | 3 | Yes |
| Small egg shop (Basic egg only) | 1 | Yes |
| **Procedural pet assembler**: 8 base bodies, colour blend, one signature accessory per species, portmanteau namer | 5 | Yes — **prototype first** |
| Mixer: two-slot picker, recipe table, timer that persists offline, inheritance roll | 4 | Yes |
| Egg-only theft + newbie shield + 10-s lock + per-victim cap + kill switch | 3 | Yes |
| Mobile UI: HUD, inventory, pet card, Index, Mixer, shop, odds panels | 6 | Yes |
| Monetization + PolicyService branches + odds display | 3 | Yes |
| Discovery toasts + Wanted board | 1 | Yes |
| Juice: sounds, particles, camera shake, number pops | 2 | Yes |
| Anti-exploit: server authority, remote rate limits, income sanity | 1 | Yes |
| Co-Mix | 2 | Yes |
| Test / polish / thumbnail | 3 | Yes |
| **Total** | **39 days** | **≈ 6 weeks at 6–7 days/week — the top of your range** |

**Hand-made assets at launch (this is the whole list).** 8 base bodies (static blob meshes or part-groups, no rig — idle bob and hatch pop are TweenService on the pivot; ≤10 parts / ~2k tris each), 8 signature accessories (ears, frog eyes, wings, cap, antenna, wisps, fin, horns) that snap onto a shared attachment set (head-top, face, back, tail) with a per-body scale table, 8 palettes as data, 6 mutation effects as particles/material/scale/Highlight (zero meshes), and world props (egg, pedestal, Mixer pod, plot border, shop, Meadow and Junkyard dressing — Toolbox is fine for scenery, pets stay original). A hybrid is body A + palette B + accessory A + accessory B, assembled on spawn, so the 56 hybrids and all 2,688 variants cost nothing. Names come from a per-species prefix/suffix table (16 strings for 56 names) with an override list for ugly results. Index cards and eggshell parent faces are ViewportFrame renders of the assembled model, so no 2D icons are needed. A weekly species = 1 body + 1 accessory + 1 palette + 2 syllables.

**No launch date — stop rule instead.** The MVP is done when the 39-day list is checked off and the prototype gate has passed. Then a two-week soft launch (published quietly, no marketing, a few hundred players from Discord and testers) is measured against the KPI table; the numbers, not Studio feel, decide whether the next two weeks go to polish or to content.

**Tester protocol (5 testers).** Phones, not PCs. Watch silently, screen-record, 10 minutes each, no explanations. Pass = ≥4 of 5 start a second mix unprompted within 60 s, ≥4 of 5 can name both parents when shown five hybrids, ≥1 says "what if I mix X with Y". Run once on the grey-box and once after the art pass.

**If it runs long, cut in this order:** (1) theft → Update 1 (−3 days), (2) Co-Mix → Update 1 (−2), (3) launch with 6 base species (−1). That lands at 33–34 days ≈ 5 weeks. **Already deferred:** Rebirth (week 1), Reef zone and leaderboards (week 2), Tri-Mix, Serum and trading (week 3), events (week 4).

**Prototype first — the Mixer reveal.** Build only: two placeholder bodies, the recipe table, the assembler, and the reveal (crack, toast, name). **Pass:** with 5–10 testers aged 9–16 and zero instructions, ≥70% start a second mix unprompted within 60 s, ≥70% can name a hybrid's two parents by looking at it, and at least one says "what if I mix X with Y". **Fail:** hybrids read as random junk, or nobody mixes twice → fall back to run 1's egg-species model (hand-tinted species, mutations only) before building the theft layer.

### 11. Competitors and risks

| Closest game | How Mix a Pet differs (one sentence) |
|---|---|
| **Steal An Egg** (2.2M peak, 7/server, 93.6% likes) | Their Fuse Machine turns 3 identical pets into a better copy; the Mixer turns *any two species* into a new one, so the Index is combinatorial and your friend's pets matter. |
| **Steal a Brainrot** (25.8M all-time peak, per run 3 — **unverified** here) | Same steal grammar, but what gets stolen is something you *made*, not something you bought off a conveyor — and only the egg, never the pet. |
| **Build a Pet** (parts off a conveyor; size **unverified**) | Ours is genetics, not Lego: the hybrid is deterministic and shared, so it can be named, indexed, discovered first and chased. |
| **Adopt Me** | No breeding; everything runs through trading. Here the value is in your bloodline and your discoveries, not the market. |

**If a big studio clones it:** they will out-market a zero-budget solo dev. Defence is speed and social gravity: four weekly updates pre-built as data before launch, community-named species, and first-discovery credits that make the *original* Index the one worth being in. If a clone passes 5× your CCU, pivot marketing to "the original — 200 species" and ship trading early.

### 12. KPI targets — first two weeks

| Metric | Target | Double down at | Pivot at |
|---|---|---|---|
| D1 retention | ≥ 35% | ≥ 40% | < 25% after 2 patches |
| D7 retention | ≥ 12% | ≥ 15% | < 7% |
| Avg session | ≥ 12 min (Steal a Brainrot ≈ 11, Animal Hospital ≈ 14 per run 3) | ≥ 15 | < 8 |
| Like ratio | ≥ 88% | ≥ 90% | < 80% → flip the theft kill switch first |
| Robux / DAU | ≥ 2 | ≥ 4 | < 1 with ≥ 5K DAU |
| Mixes per session | ≥ 3 | ≥ 5 | < 1.5 (core loop not landing) |

Benchmarks are estimates, **unverified** against any public dataset.

### Runner-up (in case you hate the winner)

Both runs had a Ball x Pit conversion in the top 3 (**Pit Breaker / Pit Balls**, 73–77): fire your hatched pets as balls up a per-player pit, they auto-bounce and break numbered bricks, fuse into evolved balls, and you rebuild your plot between runs. Solo-buildable with primitives and extremely watchable, but a weaker social layer and a real risk that 8 players × 30 bouncing balls chugs on a low-end phone. Pick it only if the Mixer prototype fails its readability test.

---

## Phase 5 — Self-critique (v2)

### Must-pass checklist

| Item | Result | Evidence |
|---|---|---|
| Fun within 10 s, no tutorial/lore/menu | **PASS** | Spawn on plot, egg rolls to you, grab + carry + hatch by ~12 s. |
| First reward < 60 s; rare/exciting moment in session 1 | **PASS** | Cat at ~12 s; first hybrid with a server toast at ~50 s; Wanted board and others' toasts in session 1. |
| Core action satisfying before progression | **PASS** | Egg crack: shake, burst, confetti, pop, card, number pop, portmanteau reveal; 2 days budgeted for juice. |
| A number visibly goes up, always | **PASS** | $/s on the HUD from second 12; Index %; discovery count. |
| Visible reason to return tomorrow before logging off | **PASS** | Incubation timers finish offline and show on the HUD; 8-h offline income; streak egg. |
| Something rare under ~1% own | **PASS** | Void 0.02% per roll; Void Tri-Mix expected < 0.05% ownership. |
| Long-tail system | **PASS** | Bloodline ×10, combinatorial Index (+17/week), Tri-Mix recipes, monthly seasons. |
| Social layer in-server | **PASS** | Egg theft (*to*); Co-Mix, discovery toasts, Wanted board (*with*). |
| 30-second clip is self-explanatory | **PASS** | Cat + shark → Shargon; thief runs; the thumbnail is the mechanic. |
| ≥3 gamepasses and ≥3 dev products that speed up, not gate | **PASS** | 6 passes, 8 products; all species, zones, Mixer, Rebirth earnable. |
| Roblox policy | **PASS** | Every random purchase shows numeric odds summing to 100%; the luck pass and Luck Party show adjusted odds live; serum and Royal Egg have restricted-user alternatives; trading (later) gated by `IsPaidItemTradingAllowed`; no simulated gambling; egg theft only, no scary/violent content; original blobs. |
| MVP in 4–6 weeks, solo strong scripter | **PASS (with caveat)** | 39 days ≈ 6 weeks at 6–7 days/week; ordered cut list gets to 34; the assembler is the schedule risk and is prototyped first. |
| Weekly updates are data | **PASS** | A base species is one row + one body preset + one accessory and yields 17 species; events are a zone + spawn table. |
| 6–12 players, no complex netcode | **PASS** | 8 per server; default replication; theft is "carry an object across a line." |
| One-thumb on a low-end phone | **PASS** | Walk-to-pick-up, tap-to-place, big buttons; pets ≤ 10 parts; no per-player physics. |
| No licensed IP | **PASS** | Original blobs and portmanteau names; no brainrot memes, no anime, no Slime Rancher terms. |
| One-sentence "why this instead" | **PASS** | "Steal an Egg fuses copies; Mix a Pet makes new species — and only the egg can be stolen." |
| Name short, searchable, not taken | **PASS (unverified)** | "Mix a Pet" returned no Roblox game in either run's search; check on roblox.com before publishing; "Steal a Hybrid" is the fallback. |

No item failed. The caveat (build time) is handled by the ordered cut list; the name check stays unverified until you search roblox.com directly.

### The three most likely ways this game fails

1. **Hybrids read as random junk.** If a 12-year-old cannot tell that Shargon is a shark plus a dragon, the "I want that" loop dies and the Index is just noise. *Fix:* the readability test is the first prototype gate (≥70% parent recognition); the assembler is constrained on purpose — body from A, colour from B, exactly one signature accessory per parent, never more. If it fails, fall back to hand-tinted egg species with inherited mutations before writing a line of the theft code.
2. **Theft makes new players quit.** Steal a Brainrot sits around 85% likes; theft is polarising, and a zero-budget solo game cannot survive an 80% like ratio. *Fix:* egg-only theft, 2-minute newbie shield, 10-second lock at the end of incubation, 3 steals per victim per hour, plot shields, private servers — and the server-level kill switch so you can turn it off in one flag while you rebalance.
3. **A studio clones it in a week and out-markets you.** *Fix:* launch with four weekly updates already built as data, name species with the community, and lean on first-discovery credits so the original Index is the one worth being in; if a clone passes 5× your CCU, push trading early and market "the original."

---

## Sources

- [Top Roblox Games August 2026 — StudioKrew](https://studiokrew.com/blog/top-roblox-games-august-2026/)
- [The Most Popular Roblox Games Right Now — RoWatcher (June 2026)](https://rowatcher.com/news/the-most-popular-roblox-games-right-now-ranked-by-live-players)
- [Top 50 Trending Roblox Games — Bloxodes (live)](https://bloxodes.com/lists/top-trending-roblox-games)
- [+1 Speed Keyboard Escape: why it works — The Bloxline](https://www.thebloxline.com/articles/1-speed-keyboard-escape-has-become-one-of-roblox-s-biggest-games-here-s-why-it-works)
- [Kick a Lucky Block beginner's guide — TechWiser](https://techwiser.com/kick-a-lucky-block-beginners-guide/)
- [Steal an Egg: all eggs, pets and income — GAMES.GG](https://games.gg/roblox/guides/steal-an-egg-all-eggs-pets-and-income-rates/)
- [Sell Lemons beginner's guide — GAMES.GG](https://games.gg/roblox/guides/sell-lemons-roblox-beginners-guide/)
- [Clean all the Leaves getting started (launched 21 Jul 2026)](https://cleanalltheleaveswiki.wiki/guides/getting-started/)
- [Grow a Garden 2: every major change — AllThings.how](https://allthings.how/grow-a-garden-2-every-major-change-in-the-roblox-sequel/)
- [Mewgenics breeding — Mewgenics Wiki](https://mewgenics.wiki.gg/wiki/Breeding)
- [17 games that sold over 1M copies in 2026 — TechWiser](https://techwiser.com/games-sold-over-one-million-copies/)
- [Meccha Chameleon breakout — GamingBible (June 2026)](https://www.gamingbible.com/news/platform/steam/steam-breakout-indie-winning-over-players-088454-20260619)
- [Guntouchables free launch — GamesRadar](https://www.gamesradar.com/games/roguelike/these-indie-devs-gave-their-co-op-roguelite-away-for-free-for-24-hours-2-million-people-claimed-it-and-now-its-relaunched-at-usd5-with-the-backing-of-the-deep-rock-galactic-studio/)
- [Roguelike round-up March 2026 — Rogueliker](https://rogueliker.com/roguelike-round-up-march-2026/)
- [Breed An Animal — Roblox](https://www.roblox.com/games/127340870638027/Breed-An-Animal) · [Merge Pets! — Roblox](https://www.roblox.com/games/95389336626164/Merge-Pets)
- [Steal An Egg — Rolimon's (created 25 Jul 2026, 2.2M peak)](https://www.rolimons.com/game/107778070777162)
- [Paid random items policy — Roblox Creator Hub](https://create.roblox.com/docs/production/monetization/paid-random-items)
- Run 3 (independent run, 24 Aug 2026) additionally cited: [Steal a Brainrot — Rolimon's](https://www.rolimons.com/game/109983668079237), [Bloomberg on Steal a Brainrot imitators](https://www.bloomberg.com/news/articles/2026-03-24/roblox-s-hit-game-steal-a-brainrot-battles-its-many-imitators), [Roblox experience guidelines (simulated gambling)](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/promotion/experience-guidelines.md), [Steal a Pet — roblox.com](https://www.roblox.com/games/74866348003583/Steal-a-Pet), [Build a Pet — roblox.com](https://www.roblox.com/games/136814017281466/Build-a-Pet)
