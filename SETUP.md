# Mix a Pet - one-time setup (Windows)

Everything below is run once. After this, the daily loop is: open Studio, `rojo serve dev.project.json`, code in PyCharm (or let an agent code), press Play.

## 1. Toolchain (Rokit pins Rojo; the linters are optional but cheap)

PowerShell, in this folder (`C:\Users\yasin\PycharmProjects\MixAPet`):

```powershell
Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression
# close and reopen the terminal so rokit is on PATH, then:
rokit install            # installs rojo 7.6.1 from rokit.toml
rokit add selene         # linter (pins the latest release into rokit.toml)
rokit add stylua         # formatter
rojo --version           # expect 7.6.1
rojo plugin install      # installs the Rojo plugin into Roblox Studio
```

## 2. The Studio place

1. Open Roblox Studio -> new **Baseplate** (or Flat Terrain).
2. **File -> Save to File As...** -> `C:\Users\yasin\PycharmProjects\MixAPet\MixAPet.rbxl` (it is gitignored: code comes from the repo, the place holds only Studio-authored assets).
3. Game Settings -> Players -> **Max Players = 8** (must be <= `GameConfig.PLOT_COUNT`).
4. Leave Studio open.

## 3. First sync

```powershell
rojo serve dev.project.json
```

In Studio: Plugins tab -> **Rojo** -> Connect (localhost:34872). The plugin shows the patch it will apply: `ReplicatedStorage.Shared`, `ServerScriptService.Game`, `ServerScriptService.Tests`, `StarterPlayer.StarterPlayerScripts.Game`. Accept. The plugin reconnects on its own next time (Rojo 7.6+).

Press **Play**. Output should show:

```
[Registry] booted 1 services
[MixAPet] server booted
[MixAPet] client booted
[Tests] RunTests attribute is not true; suite skipped
```

## 4. Run the test suite

Select **ServerScriptService** in the Explorer -> Properties -> Attributes -> add `RunTests` (boolean) = **true**. Press Play. Output ends with `ALL GREEN - N passed, 0 failed`. Set the attribute back to false when you are done; the suite must never run on a normal Play.

`dev.project.json` maps `tests/` into the place; `default.project.json` does not, so a build for publishing never contains the suite:

```powershell
rojo build default.project.json -o build/MixAPet.rbxl
```

## 5. Editor support (optional)

```powershell
rojo sourcemap dev.project.json -o sourcemap.json --watch
```

gives the Luau language server correct paths. PyCharm: install a Luau LSP plugin from the marketplace if one is available for your version (unverified); VS Code users use `johnnymorganz.luau-lsp`. `stylua src tests` formats; `selene src tests` lints (selene generates `roblox.yml` on first run; it is gitignored).

## 6. Agents

Both agents edit files in this folder; the running `rojo serve` picks up every save. Neither agent starts a second `rojo serve`.

- **OpenCode** (in PyCharm): reads `AGENTS.md` automatically. Its Studio MCP entry (`Roblox_Studio`) already exists in `~/.config/opencode/opencode.json` from the last project.
- **Claude Code**: `cd C:\Users\yasin\PycharmProjects\MixAPet` then `claude`. It reads `CLAUDE.md` (which imports `AGENTS.md`).
  - Create `.mcp.json` in this folder (agent-config files cannot be written remotely, so this one is by hand):

    ```json
    {
      "mcpServers": {
        "roblox-studio": {
          "command": "cmd.exe",
          "args": ["/c", "${LOCALAPPDATA}\\Roblox\\mcp.bat"]
        }
      }
    }
    ```

    This is the launcher Roblox installs with Studio (the same one OpenCode uses). On first start Claude Code asks whether to trust the project MCP server - approve it, then `/mcp` shows `roblox-studio` connected. Studio must be open. If the tool list is empty after a Studio update, point `args` at `mcp_shimmed.bat` instead (see vault: "Roblox Studio MCP malformed tool schema blocks all tools").
  - Create `.claude\settings.json` (same reason):

    ```json
    {
      "permissions": {
        "allow": [
          "Bash(stylua:*)", "Bash(selene:*)", "Bash(rojo build:*)", "Bash(rojo sourcemap:*)",
          "Bash(rojo --version)", "Bash(rokit:*)",
          "Bash(git status:*)", "Bash(git diff:*)", "Bash(git log:*)", "Bash(git add:*)", "Bash(git commit:*)"
        ],
        "deny": ["Bash(git push --force:*)", "Bash(git init:*)", "Bash(rojo serve:*)"]
      },
      "hooks": {
        "PostToolUse": [
          { "matcher": "Edit|Write|MultiEdit",
            "hooks": [ { "type": "command", "command": "stylua src tests" } ] }
        ]
      }
    }
    ```

    It pre-approves the harmless commands, denies `rojo serve` (you own that terminal), `git init` and force-push, and runs `stylua src tests` after every edit so formatting never needs a manual step (needs stylua on PATH: `rokit add stylua`).
  - Rule for both agents: the MCP runs code and reads output; it never edits `.Source` of a synced script (Rojo overwrites it on the next file save).

## 7. Git

```powershell
git add -A
git commit -m "Rojo project skeleton: registry boot, remote catalog, gated test suite"
git remote add origin <your-remote-url>   # the last repo never had one; add it now
git push -u origin main
```

## Daily loop

1. Studio open, place loaded (plugin auto-connects).
2. `rojo serve dev.project.json` in a terminal (leave it running).
3. Edit files; every save appears in Studio within a second.
4. Press Play to look; flip `RunTests` on to run the suite.
5. Save the place only when you changed Studio-authored things (models, GUI, map).
6. Session end: commit, push, `/obsidian-save` (vault daily + dev log).
