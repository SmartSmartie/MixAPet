---
date: 2026-08-25
type: synthesis
tags:
  - synthesis
  - roblox
  - studio
  - mcp
  - tooling
  - reference
status: active
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]
sources:
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\HANDOFF.md (TRAPS section)"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\STUDIO_SYNC.md"
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Dev Logs\\ (2026-08-15 .. 2026-08-22)"
confidence: high
ai-first: true
---

# Roblox Studio MCP and toolchain traps

> **For future agent:** Index note for everything [[Magic Mailroom]] learned about driving Roblox Studio from an agent (Roblox Studio MCP server, 26 tools) and about getting code from a repo into Studio without Rojo. Each trap links to its full note (all carried into this vault). The headline: the MCP can sync code and run Luau, but it **cannot save the place, cannot drive ProximityPrompts or 3D ClickDetectors, and runs `execute_luau` in its own VM** - so a human runs every playtest and every Ctrl+S. This drove the (since-decided, 2026-08-25) choice of Rojo for [[Mix a Pet]] - see [[ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth]]; the 2026-08-25 update section below revises what the MCP can do.

## What the MCP can do (verified 2026-08-15 .. 08-22)

- `execute_luau` in Edit mode: assign `.Source`, create ModuleScripts, manipulate instances, wipe a DataStore (`RemoveAsync` on the profile key), run SourceGuards via a whole-folder clone.
- `execute_luau` in the Server datamodel during Play: poll and print (`task.wait(45)` then `get_console_output`).
- `user_mouse_input` on **2D GuiObjects** (tab switching worked).
- `generate_mesh` with `partNames` + `maxTriangles` hard caps.
- Walk the character onto **Touched floor pads** (proved 2026-08-21) - the only 3D interaction automation can trigger.

## What it cannot do

- Save the place. Every session ended on an "Owner: Ctrl+S" card; two sessions of synced code were unsaved when work stopped.
- Drive ProximityPrompts by any route - [[The MCP play client cannot drive ProximityPrompts]] (six independent checks).
- Drive 3D ClickDetectors - [[MCP user_mouse_input does not drive 3D ClickDetectors]] ("Success" while delivering nothing).
- See the live server from `execute_luau` - [[execute_luau context has its own module cache and cannot read the live Registry]]; cloning one module does not help - [[A cloned module still requires its original cached siblings]].
- `screen_capture` in Play mode (times out); move the camera in Edit without breaking Studio navigation - [[CameraType Scriptable in edit mode disables Studio navigation]].
- Round-trip verify a generated `.rbxmx` (`game:GetObjects("file://...")` rejected) or export a model by script - [[Studio has no scripted model export but rbxmx can be generated from live instances]].
- Survive a Studio update reliably - [[Roblox Studio MCP malformed tool schema blocks all tools]] (stdio shim workaround at `%LOCALAPPDATA%\Roblox\mcp_shim.py`; `studio_id` changes on every restart and once mid-session).
- Accept a command-bar statement starting with `(`.

## The no-Rojo sync ritual (what it actually cost)

- `mmserve.ps1`: a TcpListener HTTP file server on port 8760 ([[HttpListener needs admin URL ACLs; TcpListener does not]]), Studio pulls files with `HttpService:GetAsync` into `.Source` via `execute_luau`, verified by `#inst.Source == file bytes`, files LF and BOM-free, only in Edit mode ("editing `.Source` during Play edits the discarded Play datamodel").
- Consequences: runtime-built UI only (no Studio-authored GUI), world geometry unversioned until layout-as-data existed, the test gate living only in the saved place, 8-88 files byte-verified per session, and the unsaved-place problem above.
- Related traps: [[Roblox folder-based requires init]], [[Roblox require cache makes Source edits a no-op]], [[An auto-running test suite mutates live player state]], [[Client render caps make fake test entities invisible]].

## Recommendation for Mix a Pet (agent judgement, decision is Yasin's)

Use Rojo (or Argon) from day one: the repo becomes the source of truth, Studio-authored assets can stay in the place file, UI can be built visually, the test gate lives in the repo, and there is no Ctrl+S dependency for code. Keep the MCP for what it is good at (running Luau, reading output, generating meshes) and design every FTUE beat that should be smoke-testable on Touched pads or remotes, never prompts. Keep the shim note in case the MCP tool list disappears again after a Studio update.

## Update 2026-08-25 - verified during the [[Mix a Pet]] Rojo setup

New facts from the SETUP.md execution session (source: [[Dev Logs/2026-08-25 - Rojo toolchain setup and first sync]], all first-hand, confidence: high):

- The MCP **can** run the full Play cycle unattended: `start_stop_play` + `get_console_output` drove boot verification and the gated test suite with no human in Studio. The "human runs every playtest" limit above applies to *interactions* (prompts, 3D clicks), not to starting/stopping Play or reading output.
- The MCP still cannot save the place - unchanged; the owner pressed Ctrl+S to persist MaxPlayers.
- `Players.MaxPlayers` is read-only even at plugin level, but `Players.MaxPlayersInternal = 8` works from `execute_luau` in Edit mode and persists through a file save.
- Studio loads plugins **only at startup**: `rojo plugin install` into a running Studio does nothing visible until Studio restarts.
- A **cloud place** has no "File -> Save to File As"; the equivalent is **File -> Download a Copy**. A downloaded copy did not carry an in-session `MaxPlayersInternal` change - re-set it after reopening from file.
- `rojo build` does not create the output directory (`os error 3` on `build/MixAPet.rbxl`); `mkdir build` first.
- The Rojo 7.6.1 serve process outlives the wrapper shell that started it; check liveness with `Get-NetTCPConnection -LocalPort 34872`, not the launcher PID.

## Also carried (general Roblox/Luau gotchas from the same project)

[[Dot calls on colon-defined Luau methods silently bind the first argument to self]] · [[Model PrimaryPart overrides WorldPivot in GetPivot]] · [[A ClickDetector on one part of a multi-part model only makes that part clickable]] · [[TweenService driving an unparented value object can fail silently]] · [[Rebuilding unchanged instances on every state change reads as a flicker bug]] · [[Geometry audits must check extents, not centre points]] · [[Event-triggered rewards need a state-based repair for existing accounts]] · [[Funnel completion must wait for every terminal event]] · [[A validator rule must be proven to fail]] · [[Additive stat models cannot express order-dependent transformations]] · [[Blanket git staging while another process writes can commit a truncated binary]] · [[PowerShell Out-File utf8 writes a BOM into git commit messages]] · [[Kanban boards cannot carry the AI-first preamble]]
