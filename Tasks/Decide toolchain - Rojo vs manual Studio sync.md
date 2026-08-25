---
date: 2026-08-25
type: task
tags:
  - task
  - roblox
  - tooling
  - decision
status: done
project: "[[Mix a Pet]]"
job: Personal
requested_by: Claude (from the Magic Mailroom post-mortem)
due: TBD
priority: important
ai-first: true
---

# Decide toolchain - Rojo vs manual Studio sync

> **For future agent:** Open decision for [[Mix a Pet]], raised 2026-08-25 after mining [[Magic Mailroom]]. That project forbade Rojo and paid for it every session (HTTP sync server, byte-count verification, runtime-only UI, unversioned geometry, and an "Owner: Ctrl+S" card that ended the project with two sessions of code unsaved). Recommendation: Rojo (or Argon) from the first commit. Yasin decides before the grey-box is set up, because the choice shapes where UI and world assets live.

## Options

- **Rojo / Argon (recommended):** repo is the source of truth for code; Studio-authored GUI and models stay in the place; `default.project.json` maps `src/shared` -> ReplicatedStorage, `src/server` -> ServerScriptService, `src/client` -> StarterPlayerScripts; tests live under a `tests/` tree mapped to ServerScriptService only in a dev place. Cost: one tool install, learn the project file.
- **Manual sync via MCP (what Magic Mailroom did):** see [[Roblox Studio MCP and toolchain traps]]. Only worth it if Rojo is unavailable.

## Constraints from the last project

- The MCP cannot save the place, drive prompts or 3D clicks; a human runs playtests regardless of this choice.
- Folder requires need explicit `.init` ([[Roblox folder-based requires init]]); the require cache makes `.Source` edits a no-op at runtime ([[Roblox require cache makes Source edits a no-op]]).
- Test suite must never auto-run on Play ([[An auto-running test suite mutates live player state]]).
- Put a git remote on the repo on day one (the last repo never had one).

## Decision

- **2026-08-25: Rojo, one-way, repo is the source of truth.** Yasin: "if you think we should use rojo I trust you". Recorded in [[ADR-2026-08-25 - Rojo one-way sync, the repo is the source of truth]]; skeleton written to the repo the same day (`SETUP.md`, `default.project.json`, `dev.project.json`, `rokit.toml`, `src/`, `tests/`, `AGENTS.md`, `CLAUDE.md`). Remaining human steps: the one-time install in `SETUP.md`.
