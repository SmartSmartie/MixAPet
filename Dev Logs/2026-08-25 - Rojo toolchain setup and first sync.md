---
date: 2026-08-25
type: devlog
tags:
  - devlog
  - roblox
  - rojo
  - tooling
project: "[[Mix a Pet]]"
related-people: []
ai-first: true
---

# 2026-08-25 - Rojo toolchain setup and first sync

## For future agent
Dev log for 2026-08-25 (~02:10-02:50 CEST) about [[Mix a Pet]]: the one-time `SETUP.md` install was executed end-to-end by Claude (toolchain, plugin, place file, first sync, gated test suite, publish build). Everything verified live in Studio via the MCP. The daily loop is now operational; the only SETUP.md step still open is the git remote + first push (step 7).

## Done (all verified, not assumed)

- Installed Rokit 1.2.0 via the official install script (https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1); `rokit install` -> **Rojo 7.6.1** per `rokit.toml`; `rokit add selene` (0.31.0) and `rokit add stylua` (2.5.2) pinned into `rokit.toml`
- `rojo plugin install` -> `RojoManagedPlugin.rbxm` in `%LOCALAPPDATA%\Roblox\Plugins`
- `rojo serve dev.project.json` running on `localhost:34872`
- Place file: Studio's first place was a **cloud place** ("Rokun1ns Platz", placeId 93974815194315) - Save to File As does not exist for cloud places; used **File -> Download a Copy** -> `MixAPet.rbxl` (project root, gitignored), then reopened from file so Ctrl+S saves locally
- First sync accepted: `ReplicatedStorage.Shared`, `ServerScriptService.Game`, `ServerScriptService.Tests`, `StarterPlayer.StarterPlayerScripts.Game` - all confirmed present via MCP `execute_luau`
- Live sync proven with a round-trip: temp file `src/shared/__SyncCheck.luau` appeared in Studio in ~2 s, deletion propagated too (then removed)
- MaxPlayers set to **8** (== `GameConfig.PLOT_COUNT`): `Players.MaxPlayers` is read-only even at plugin level, but `Players.MaxPlayersInternal = 8` works from MCP `execute_luau` in Edit mode; persisted by the owner's Ctrl+S
- Boot prints on Play (via MCP `start_stop_play` + `get_console_output`): `[Registry] booted 1 services`, `[MixAPet] server booted`, `[MixAPet] client booted`, `[Tests] RunTests attribute is not true; suite skipped`
- Test suite: set `RunTests = true` attribute on ServerScriptService -> **ALL GREEN - 9 passed, 0 failed** (Rojo mapping x2, Registry boot x3, Remotes x1, RarityUtil x3); attribute flipped back to `false` after
- Publish build: `rojo build default.project.json -o build/MixAPet.rbxl` works (7.9 KB, no Tests tree); note - rojo does **not** create the `build/` directory itself (os error 3), `mkdir build` first
- Sourcemap: `rojo sourcemap dev.project.json -o sourcemap.json` generated for the Luau LSP
- Fixed `Bases/Projects.base` mojibake (status_icon emoji written in wrong encoding on 2026-08-25 ~01:10 by the init's PowerShell `Set-Content`; rewritten as clean UTF-8, flagged in [[Daily/2026-08-25]] Notes)

## Gotchas hit (also appended to [[Roblox Studio MCP and toolchain traps]])

- Studio loads plugins **only at startup** - the Rojo plugin was installed while Studio ran, required a Studio restart to appear
- Cloud places replace "Save to File As" with "Download a Copy" in the File menu
- The downloaded copy did NOT carry the earlier in-session MaxPlayers change - it read 60 again and had to be re-set on the reopened file
- `Get-NetTCPConnection -LocalPort 34872` is the reliable way to check the serve process; the `Start-Process` wrapper PID is not the rojo PID
- MCP CAN start/stop Play and read console output (`start_stop_play` + `get_console_output`) - the full boot + test cycle ran without the owner touching Studio

## Still open

- [ ] SETUP.md step 7: `git remote add origin <url>` + first commit/push (no remote exists as of 2026-08-25 02:50)
- [x] SETUP.md step 6 done 2026-08-25 ~03:20: OpenCode MCP was already live; Claude Code wired via project `.mcp.json` (cmd /c `%LOCALAPPDATA%\Roblox\mcp.bat`) + `.claude/settings.json` (permissions allow-list, stylua PostToolUse hook) + trust/MCP pre-approval in `~/.claude.json`; `claude mcp list` shows roblox-studio Connected. **Only `/login` remains** (CLI not authenticated); no shim needed as of 2026-08-25
- [ ] Optional daily-loop nicety: `rojo sourcemap dev.project.json -o sourcemap.json --watch` alongside serve

## Next steps

- Port reusable Magic Mailroom modules -> [[Port reusable modules from Magic Mailroom]]
- Start the Mixer grey-box -> [[Build Mixer prototype grey-box]]
