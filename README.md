# Mix a Pet

Solo Roblox game: hatch pets, put any two in the **Mixer** to make a deterministic hybrid species that inherits both parents' mutations; only incubating eggs can be stolen. 8 players per server, mobile first.

- **Design and decisions:** the Obsidian vault in this folder (`Projects/Mix a Pet.md` is the entry point; `index.md` catalogs everything).
- **Setup:** `SETUP.md` (Rokit + Rojo + Studio + agents).
- **Code:** `src/shared` -> ReplicatedStorage.Shared, `src/server` -> ServerScriptService.Game, `src/client` -> StarterPlayerScripts.Game, mapped by `default.project.json`. `dev.project.json` adds `tests/` -> ServerScriptService.Tests.
- **Agents:** `AGENTS.md` (OpenCode) and `CLAUDE.md` (Claude Code) hold the coding rules.

The repo is the source of truth for code. Roblox Studio is a viewer and a runtime; the place file (`*.rbxl`, gitignored) holds only Studio-authored assets.
