---
date: 2026-08-25
type: task
tags:
  - task
  - roblox
  - luau
status: in-progress
project: "[[Mix a Pet]]"
job: Personal
requested_by: Claude (from the Magic Mailroom code assessment)
due: TBD
priority: important
depends_on: "[[Decide toolchain - Rojo vs manual Studio sync]]"
ai-first: true
---

# Port reusable modules from Magic Mailroom

> **For future agent:** Backlog task for [[Mix a Pet]]: copy the modules judged reusable in [[Reusable code from Magic Mailroom]] from `C:\Users\yasin\PycharmProjects\RobloxGame\src` into the new repo once the toolchain is decided. Estimated saving ≈ 7.5 days on the 39-day MVP. Do **not** port `PlayerDataService.lua` (no session lock, data-loss bugs) or `PrestigeService.lua` (stub).

## Copy as-is

- `server/init.server.lua`, `server/Registry.lua` (rewrite `START_ORDER`)
- `server/Systems/RateLimiter.lua`
- `server/Services/SessionService.lua` (drop `rateMultiplierFor`)
- `tests/Harness.luau`

## Copy and adapt

- `shared/Network/RemoteDefinitions.lua` - keep the 3 functions, new catalog, `WaitForChild` on the client
- `server/Systems/OfflineProduction.lua` - keep `compute`/`decayMultiplier`/`applyResult`; income model = pedestals
- `server/Services/PlotService.lua` - keep assign/release/freePlotIndex/moveCharacterToPlot/ensure*/applyLayout; delete chain code
- `server/Data/SchemaMigration.lua` - keep the loop; new `freshProfile`; actually wire it in
- `server/Modules/DataStoreManager.lua` - `UpdateAsync`, backoff, tri-state load
- `shared/Utilities/RarityUtil.lua` - `Random` instance; delete `scaleValue`
- `server/Analytics/AnalyticsService.lua` - beats: join -> claim -> grab_egg -> hatch -> first_mix -> discovery

## Pattern only (read, then write new)

- `UnboxService.rollContent` weighted roll + injectable RNG + `record -> isNew`
- `LootTables` shape; `PlotLayout` versioned layout; `GameConfig` constants file; `RunAll` ordered spec list
- Not staged yet, assess if useful: `RecipeValidator` (model for a hybrid-graph validator), `PackageSpawner`/`IntakeService` (grab/carry), UI components under `src/client/UI/`

## Progress

- 2026-08-25: `Registry` (START_ORDER rewritten), `tests/Harness.luau` (header updated) and the `RemoteDefinitions` mechanism (new catalog, `WaitForChild` on the client) are in the repo skeleton. `RarityUtil` rewritten (ordered arrays, injectable `Random`, `oddsPercent` for the odds display). Remaining: RateLimiter, SessionService, OfflineProduction, PlotService, SchemaMigration, DataStoreManager, AnalyticsService.

## Done when

- The ported modules boot in an empty Mix a Pet place with `Registry.start()` and the harness runs one green spec.
