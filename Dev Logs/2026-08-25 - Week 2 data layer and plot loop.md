---
date: 2026-08-25
type: dev-log
tags:
  - dev-log
  - roblox
  - mix-a-pet
project: "[[Mix a Pet]]"
session: OpenCode
ai-first: true
---

# 2026-08-25 - Week 2 data layer and plot loop

> **For future agent:** With the readability gate deferred (testers unavailable), this session pulled Week 2's model-agnostic work forward and STOPPED at the gate line: no art route, no theft code, no hybrid-identity work. Shipped: the new data layer (session lock, `UpdateAsync`-only, tri-state load, migrations wired, `repair*`, autosave, `BindToClose`), profile-backed pets/discoveries/hatchCount, coin economy with pedestal income, priced pedestals with buy-by-touch, plot-line delivery of wild Meadow eggs via proximity carry, and the Basic egg shop with its odds card. Suite 48 -> 66 ALL GREEN; full loop verified live via MCP. Commits `6d70eac..c1d1f0b`, pushed.

## Architecture

- `Data/ProfileSchema` is the ONE profile authority (the old project had two and they drifted): fresh shape, forward-only migrations with a FUTURE_VERSION refusal (a newer build's save is a kick, never a wipe), additive `repair`.
- `Systems/ProfileStore` is the transaction layer: every read-modify-write goes through `UpdateAsync`; the session lock lives IN the profile (`_lock = {sessionId, at}`, TTL 600 s); loads claim it atomically, saves refuse to clobber a foreign live lock ("stolen"). Injectable store/clock/wait - the spec drives every branch with a fake store.
- `Services/DataService` owns lifecycle: load-with-retries on join (locked -> polite kick; error -> polite kick, NEVER a fresh profile), autosave (dirty flag cleared BEFORE the yield so mid-save marks survive), final save on leave, fast-leave race releases the just-claimed lock, `BindToClose` with a 25 s deadline. In un-published Studio the DataStore API probe fails -> LOUD in-memory fallback so Play keeps working.
- Pets, discoveries, hatch count, coins, pedestals all live in the profile; `PetService`/`EconomyService` mutate it and `markDirty`. Coins replicate to the client as a player attribute - no remote.

## Live-probe findings (three real bugs the suite could not see)

1. **Touched never fires on a small non-colliding ball** - characters stop beside a wild egg, not inside it. Grab is now a 6-stud proximity sweep (0.25 s), which is also the better one-thumb UX.
2. **Standing on the free pad farmed an egg every ~7 s** - the pad now hands out exactly the starter pair (Cat, Frog) and goes inert; wild eggs + shop are the sustain sources.
3. **Shop pads and time-based debounce do not mix**: physics jitter re-fires Touched while parked (bought 4 eggs accidentally), and Touched/TouchEnded contact counting deadlocks because the pairs are asymmetric. The gate is now SPATIAL: after a buy you must move >6 studs away to re-arm. Verified: one buy on arrival, zero while parked 20 s, one after walk-away-and-back.

## Deliberate simplifications (grey-box debt, tracked)

- Coin "pop + collect" is auto-credit + HUD counter for now; the collect juice is Week 5's pass.
- Pedestal purchase does not auto-promote a Box pet onto the new slot; next hatch uses it.
- Mixer consumes parents before the result pet is minted; a full Box between those two moments loses the result (impossible today - consuming two frees room - but re-check when Co-Mix lands).
- Offline income + Mixer offline timers remain Week 3 (OfflineProduction port).

## Stop-line status

Waiting on the readability gate ([[Run readability test with 5 testers]]): the 6 remaining bodies / art route, ALL theft code (carry infra exists, stealing does not), hybrid-identity UI. Next model-agnostic work if the gate is still pending: OfflineProduction port (offline coins + persisting Mixer timers) and the Index shell.

## For Yasin

- **Publish the place** (File -> Publish to Roblox As... -> private) - claims the name AND turns on real DataStores; the memory-store warning disappears and persistence starts persisting.
- Human phone Play: the picker, the carry, the pedestal buys - feel judgement.
- Tester recruitment stays open; the gate is the next hard milestone.
