---
date: 2026-08-25
type: decision
tags:
  - decision-record
  - adr
  - roblox
  - tooling
status: accepted
project: "[[Mix a Pet]]"
decided_by: Yasin (delegated the recommendation to Claude)
related:
  - "[[Decide toolchain - Rojo vs manual Studio sync]]"
  - "[[Roblox Studio MCP and toolchain traps]]"
  - "[[Lessons from Magic Mailroom for Mix a Pet]]"
sources:
  - "https://github.com/rojo-rbx/rojo/releases"
  - "https://github.com/Roblox/studio-rust-mcp-server"
confidence: high
ai-first: true
---

# ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth

> **For future agent:** On 2026-08-25 Yasin accepted the recommendation to use Rojo (7.6.1, pinned via Rokit) for [[Mix a Pet]], reversing [[Magic Mailroom]]'s no-Rojo rule. The repo at `C:\Users\yasin\PycharmProjects\MixAPet` is the only place code lives; Rojo syncs it one way into Studio; Studio owns only Studio-authored assets. Claude Code additionally talks to Studio's built-in MCP server for runtime actions. The skeleton (project files, registry boot, remote catalog, gated test suite, agent rules) was written the same day; Yasin runs the one-time install in `SETUP.md`.

## Context

- Magic Mailroom forbade Rojo and paid with an HTTP sync server, byte-count verification every session, runtime-only UI, unversioned geometry and an "Owner: Ctrl+S" card that ended the project with two sessions of code unsaved ([[Lessons from Magic Mailroom for Mix a Pet]] rule 1).
- Two agents (OpenCode in PyCharm, Claude Code with the Studio MCP) will edit the same repo; a single source of truth is what makes that safe.
- Rojo 7.6.1 is the current stable (Studio plugin auto-reconnects); 7.7 rc adds websockets. Roblox archived its standalone MCP server on 2026-04-03 in favour of a built-in one in Studio (as of 2026-08-25).

## Decision

1. **Rojo, one-way.** `default.project.json` maps `src/shared` -> `ReplicatedStorage.Shared`, `src/server` -> `ServerScriptService.Game`, `src/client` -> `StarterPlayer.StarterPlayerScripts.Game`; everything else in the DataModel is unmanaged (partially managed project), so Workspace, StarterGui, Lighting stay Studio-authored in the gitignored `.rbxl`.
2. **`dev.project.json`** additionally maps `tests/` -> `ServerScriptService.Tests`; the suite runs only with the `RunTests = true` attribute on ServerScriptService. A `rojo build default.project.json` never contains the suite.
3. **Hard rule:** no one - human, OpenCode, Claude Code via MCP `execute_luau` - edits `.Source` of a synced script in Studio. Studio is a viewer and a runtime.
4. **Toolchain pinned** with Rokit (`rokit.toml`); `selene` + `stylua` added via `rokit add`; `.luaurc` strict.
5. **Agent rules** in `AGENTS.md` (OpenCode) and `CLAUDE.md` (imports AGENTS.md); vault rules stay in `_CLAUDE.md`.
6. **Git remote on day one** (the last repo never had one).

## Alternatives considered

- **Argon** (two-way sync) - lets Studio edits flow back to disk, but with two agents writing code a one-way rule is easier to enforce; revisit if the one-way rule proves annoying.
- **Azul** (Studio as source of truth, no manifest, March 2026) - one developer, "rough edges"; not for a project that needs to be boring.
- **Manual MCP sync** (Magic Mailroom's ritual) - rejected for the reasons in Context.

## Consequences

- The "folder requires need explicit `.init`" trap disappears: with Rojo a folder containing `init.luau` becomes a ModuleScript.
- Registry, Harness and the RemoteDefinitions mechanism were ported into the skeleton immediately (part of [[Port reusable modules from Magic Mailroom]]).
- Yasin's one-time steps: install Rokit, `rokit install`, `rojo plugin install`, save a baseplate as `MixAPet.rbxl`, connect the plugin, verify the boot prints and the smoke suite, add the git remote (all in `SETUP.md`).
