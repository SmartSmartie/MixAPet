# Mix a Pet - agent operating rules (OpenCode reads this; CLAUDE.md imports it)

Read `Projects/Mix a Pet.md` in the vault before non-trivial work; consult `Knowledge/` before touching Roblox APIs (30 gotcha notes are there). Follow `_CLAUDE.md` for anything written into the vault.

## The one rule that matters

**The repo is the source of truth for code. Rojo syncs it into Studio one way.** Never edit a synced script inside Studio - not by hand, not via the MCP `execute_luau` assigning `.Source` - the next file save overwrites it. Studio owns only Studio-authored assets (models, GUI, terrain, lighting, attributes), and those live in the place file, which is gitignored.

## Layout

- `src/shared/` -> `ReplicatedStorage.Shared` (replicates to every client - no secrets, no weights, no recipes)
- `src/server/` -> `ServerScriptService.Game` (`init.server.luau` is the ONLY Script; `Registry.luau` boots `Services/`; `Systems/` is pure logic; `Data/` is server-only content)
- `src/client/` -> `StarterPlayer.StarterPlayerScripts.Game` (`init.client.luau` is the ONLY LocalScript)
- `tests/` -> `ServerScriptService.Tests` **only** via `dev.project.json`; never under `src/`
- `assets/models/*.rbxm` - exported Studio models, committed (generation is not reproducible)

With Rojo a folder containing `init.luau` becomes a ModuleScript, so `require(Shared.Network)` works without the explicit `.init` the last project needed.

## Code rules (carried from Magic Mailroom, each one paid for)

- `--!strict` in every file. Tabs. `stylua` before commit.
- Services: `Init(deps)` then `Start(deps)`; no top-level requires of other services; register in `Registry.START_ORDER` with dependencies first.
- Every client entry point is one entry in `src/shared/Network/RemoteDefinitions.luau`. Handlers: rate limit first, ids only over the wire, closed action sets, `(ok, err)` returns, same error for forged and foreign ids.
- Systems get an injectable clock and RNG (`setClock`, `setRandom`) so specs can pin them.
- Colon-defined methods are called with a colon. `Service.getData(x)` on `function Service:getData(x)` silently binds `x` to `self` and type-checks fine.
- Profiles: additive `repair*` functions, never a save-version bump that discards old saves; a one-time event reward needs a state-based repair for existing accounts.
- Re-render from state must be idempotent (reuse instances matched by attribute); destroying and re-cloning reads as flicker.
- Any load-time validator rule gets a negative control that proves it fires.
- Bonuses and passes scale income, speed, capacity, or disclosed odds - never which species a mix yields.

## Tests

- `tests/Harness.luau` is the runner (no TestEZ). Specs are `tests/<Name>Spec.luau`, listed in `tests/RunAll.luau`.
- The suite runs only when `ServerScriptService` has attribute `RunTests = true`. Never remove the gate; never bind a spec to a live player - use synthetic user ids (e.g. 990401).
- Bugs that matter are found by playing. Every session includes a human Play.

## Studio MCP (Claude Code)

Use it to run Luau, read output, start/stop Play, generate meshes. It cannot: save the place, drive ProximityPrompts or 3D ClickDetectors (it reports Success while delivering nothing), see the live server registry from `execute_luau` (own VM - spawn a printing Script instead), or screen-capture in Play. Anything that must be smoke-testable by automation lives on Touched pads or remotes, not prompts. `studio_id` changes on every Studio restart.

## Working agreement between agents

- One `rojo serve dev.project.json` process at a time; whoever starts it says so in the dev log.
- Do not edit the same file concurrently; when both agents run at once, use separate git branches or worktrees.
- Every session ships one thing a human can press Play on, however small.
- Session end: `stylua`, commit with a CAPS-prefixed summary, push, then a vault dev log (`Dev Logs/YYYY-MM-DD - Description.md`) + daily note + board update.
- Never run `git init`, never add a remote, never force-push without being asked.
