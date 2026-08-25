---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - luau
  - architecture
  - reference
status: active
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]
sources:
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\src\\ (server/Registry.lua, server/Services/*, server/Systems/*, server/Data/*, shared/Network/RemoteDefinitions.lua, shared/Config/GameConfig.lua, tests/Harness.luau, tests/RunAll.luau)"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\DECISIONS.md (ADR-001..020)"
confidence: high
ai-first: true
---

# Reusable code from Magic Mailroom

> **For future agent:** Module-by-module reuse map from the [[Magic Mailroom]] codebase (`C:\Users\yasin\PycharmProjects\RobloxGame\src`) to the [[Mix a Pet]] MVP, assessed 2026-08-25 by reading 20 of the ~88 ModuleScripts (the rest were not staged). Net saving ≈ **7.5 days of the 39-day MVP**. The most important line is the warning: **do not port `PlayerDataService.lua`** - it has no session lock and several data-loss bugs; Mix a Pet's data layer is written new. Everything is plain Luau `--!strict`, no Knit/ProfileService/Rojo (ADR-001/008).

## Architecture in short

One server Script (`init.server.lua`) creates the Remotes folder from `RemoteDefinitions.createRemotes()` and calls `Registry.start()`. `Registry.lua` holds a hand-ordered `START_ORDER`, requires everything, then runs `Init(deps)` and `Start(deps)` on each service with the whole service map injected (no top-level cross-service requires). Layout: `Services/` (lifecycle + remotes), `Systems/` (pure logic, no Instances, unit-testable), `Data/` (tables), `Modules/` (wrappers), `Analytics/`. Client<->server: one catalog in `shared/Network/RemoteDefinitions.lua` (name, kind, direction, payload string); client->server payloads are ids only; server->client are whole-state `*Sync` events to the owner. Every handler: `RateLimiter.allow(REMOTE, userId)` first, then lookups; RemoteFunctions return `(ok, err)`. Folder requires need explicit `.init` (see [[Roblox folder-based requires init]]).

## Reuse table

| File | Mix a Pet system | Verdict | Days saved | Notes |
|---|---|---|---|---|
| `server/init.server.lua` | bootstrap | copy as-is | 0.1 | 28 lines |
| `server/Registry.lua` | bootstrap | copy as-is, rewrite `START_ORDER` | 0.5 | 3-phase boot, guards double start |
| `shared/Network/RemoteDefinitions.lua` | all networking | copy the 3 functions, replace the catalog | 0.5 | client fallback hardcodes `"Remotes"` - fix |
| `shared/Config/GameConfig.lua` | balance | pattern only | 0.1 | keep `MAX_OFFLINE_HOURS`, `OFFLINE_RATE_FRACTION`, `IDLE_*`, `PLOT_COUNT` |
| `server/Systems/RateLimiter.lua` | 12 anti-exploit, 7 theft remote, 13 Co-Mix | **copy as-is** | 1.0 | token bucket per `remote|userId`, injectable clock, `release` on leave |
| `server/Services/SessionService.lua` | 12 anti-AFK | copy as-is (drop `rateMultiplierFor`) | 0.5 | `ActivityPing` remote, 3 h idle kick, pure `statusFor` |
| `server/Systems/OfflineProduction.lua` | 2 offline income, 6 Mixer offline timer | copy and adapt | 0.5 | keep `compute`/`decayMultiplier`/`applyResult`; rewrite `rateFromProgress` as pedestal income |
| `server/Services/PlotService.lua` | 2 plots | copy and adapt | 1.0 | keep `assignPlot`, `releasePlot`, `freePlotIndex`, `moveCharacterToPlot`, `ensureFolder/ensurePart`, `applyLayout` loop, attribute stamping; delete chain/machine code (1000 lines) |
| `server/Data/PlotLayout.lua` | 2 plots | pattern only | 0.25 | versioned layout tables, `originFor(i)`, `PLOT_SPACING = 60` |
| `server/Data/SchemaMigration.lua` | 1 data | copy and adapt | 0.5 | keep the forward-only `migrate` loop with guard; delete `migrate_0_to_1`; note it was never wired in |
| `server/Modules/DataStoreManager.lua` | 1 data | copy and adapt | 0.25 | switch `SetAsync` -> `UpdateAsync`, exponential backoff, tri-state load result |
| `server/Services/PlayerDataService.lua` | 1 data | **pattern only - do not port** | 0.5 | see bugs below; keep the Init/Start/getData/markDirty/autosave shape and the `repair*` idiom |
| `server/Services/UnboxService.lua` | 4 hatch roll, 6 inheritance roll, 10 toasts | pattern only | 0.5 | `rollContent` weighted loop, `setRandom` injectable RNG, `record -> isNew` |
| `server/Data/LootTables.lua` | 4, 6 | pattern only | 0.1 | `{contentId, weight}` arrays + `totalWeight`; "retune weights, never reorder" |
| `shared/Utilities/RarityUtil.lua` | 4, 5, 9 | copy and adapt | 0.1 | use a `Random` instance; delete `scaleValue` (double-counted rarity) |
| `server/Analytics/AnalyticsService.lua` | FTUE tuning | copy and adapt | 0.5 | rename beats: join -> claim -> grab_egg -> hatch -> first_mix -> discovery; `track()` is print-only |
| `tests/Harness.luau` | tests | copy as-is | 0.5 | `describe/it/check/equal/...`; no yields, no hooks |
| `tests/RunAll.luau` | tests | pattern only | 0.1 | ordered spec list + content validator suite |
| `server/Systems/PackageMutationV2.lua` | - | skip | 0 | Magic-Mailroom core; only idea: never mutate the input record |
| `server/Services/PrestigeService.lua` | 14 | skip | 0 | stub: `Start` never connects the remote, award returns 1 |
| not staged: `PackageSpawner`, `IntakeService`, `RecipeValidator`, `ChainSlots`, UI | 3 carry, validator, 8 UI | unknown | - | stage and assess if needed; `RecipeValidator`'s reachability/EV checks are the model for a hybrid-graph validator |

## Mechanisms worth keeping (verbatim shapes)

- **Rate limiter:** bucket created full, refilled on read (`tokens = min(capacity, tokens + elapsed * refillPerSecond)`), `DEFAULT_CONFIG {capacity=5, refillPerSecond=4}`, service registers its budget in `Start` via `RateLimiter.configure`.
- **Offline delta:** `elapsedHours = min((os.time() - lastSeen)/3600, MAX_OFFLINE_HOURS)`, apply fraction once on join, stamp `lastSeen` on leave. Same shape for the Mixer timer: store `startedAt`, compute remaining on join.
- **Idle decay:** linear ramp from 1.0 to `OFFLINE_RATE_FRACTION` starting at 900 s idle over 900 s, so idle-connected converges on the offline rate ("being present and idle must never beat being gone").
- **Weighted roll:** `roll = rng * total; for entry: roll -= weight; if roll <= 0 return`; residue falls to the last (rarest) entry. Mix a Pet must additionally expose `weight/total` per entry for the odds display (the opposite of Magic Mailroom's hide-the-weights `droppedBy` map).
- **Funnel:** first-only, order-blind beat marks with `BUDGET_SECONDS`, stall warnings after 5 s idle, 600 s horizon; completion waits for the SET of terminal beats (see [[Funnel completion must wait for every terminal event]]).
- **Server-authority contract:** ids only over the wire; same error code for forged and foreign ids so ids cannot be enumerated; owner-only replication of rolls.
- **Plot instancing (ADR-017):** one authored template, `Workspace.Plots.Plot1..N`, `OwnerUserId`/`PlotIndex`/`LayoutVersion` attributes, lowest free plot on join, teardown on leave, client finds its plot **by attribute, never by name**, `MaxPlayers <= PLOT_COUNT`.

## Bugs in the old data layer (why it is not ported)

1. `saveProfile` ignores the `(ok, err)` from `setAsync` and marks the profile clean after three failed attempts -> silent data loss.
2. `loadProfile` returns a fresh profile on any `GetAsync` error or version mismatch, then saves it -> overwrites the real save; a version bump wipes every player.
3. No session lock, no `UpdateAsync`, no `BindToClose` (`shutdownAll` exists but is never bound).
4. Fast-leave race: `PlayerRemoving` during the `GetAsync` yield leaks a ghost profile that is autosaved forever with a fresh `lastSeen`.
5. `markDirty` during the save yield is lost until the next 300 s tick.
6. Corrupt `saved.profile` throws inside `PlayerAdded`, leaving the player with no profile.
7. Two profile authorities: `SchemaMigration.freshProfile()` and `PlayerDataService.newProfile()` disagree, and `SchemaMigration.migrate` is never called.

Mix a Pet's system 1 (session lock, `UpdateAsync`, `BindToClose`, tri-state load, migrations wired in) is written new - or use a ProfileService-style module - and the 2-day estimate stands.

## Also relevant

- `RemoteDefinitions.getRemote` client fallback uses `FindFirstChild` -> nil on slow joins ("zeroed HUD"); use `WaitForChild` with a timeout.
- `RateLimiter.bucketFor` snapshots config at creation; a remote fired before `configure` keeps defaults for the session.
- The old suite runs only in Play mode inside Studio, gated by a `RunTests` attribute; SourceGuards run from the Edit command bar. See [[An auto-running test suite mutates live player state]].
