---
date: 2026-08-15
type: synthesis
tags: [synthesis, roblox, studio, mcp, tooling, reference]
sources:
  - "https://create.roblox.com/docs/de-de/studio/mcp"
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Operational note on a recurring Roblox Studio MCP failure: after updating Roblox Studio to build `version-d679641ad17741aa`, ALL Roblox MCP tools disappeared from the client even though the MCP connection itself succeeded. Root cause is a vendor bug - the server's `tools/list` advertises two malformed `__hidden_json_table` schema properties (indices 7 and 13) that strict MCP clients reject, killing the whole tool list. Fixed with a stdio proxy shim. **Staleness caveat (read first): this is a WORKAROUND for a vendor bug.** When Roblox fixes the schema, point `Roblox_Studio.command` back at `mcp.bat` and delete the shim. Diagnosed and verified via a live JSON-RPC handshake on 2026-08-15 (confidence: high).

## The symptom (looks like a connection failure, but is not one)
- After updating Roblox Studio to build `version-d679641ad17741aa`, all 26 Roblox MCP tools disappeared from the client.
- The MCP connection itself still succeeded - only the tool list was empty. Do not confuse this with a broken stdio/transport; the connection is fine.

## Root cause (confidence: high)
- The server advertises 26 tools in `tools/list`. Two of them (indices 7 and 13) declare an input-schema property named `__hidden_json_table` whose JSON Schema is invalid.
- Strict MCP clients validate the ENTIRE `tools/list` response. Two malformed entries cause the WHOLE tool list to be rejected and zero tools register.
- The exact opencode error was:
  `service=mcp key=Roblox_Studio error=[{path:["tools",7,"inputSchema","properties","__hidden_json_table"], message:"Invalid input"}, {path:["tools",13,...]}] failed to get tools from client`

## Diagnosis method (worth remembering)
- opencode logs live at `~/.local/share/opencode/log/`. Grep the newest log file for `key=Roblox_Studio`.
- The generic symptom (tools missing) looks identical to a connection failure, but the error text points at schema validation, not transport. Check the log before re-doing the connection setup.

## Rollback was not possible
- The Studio update deleted the previous version's `StudioMCP.exe`. There was no way to revert to the working server binary.

## The fix (verified working)
- A stdio proxy shim that strips the offending `__hidden_json_table` property from `tools/list` and forwards everything else untouched.
- Shim file: `%LOCALAPPDATA%\Roblox\mcp_shim.py`, launched by `mcp_shimmed.bat`.
- The opencode config at `~/.config/opencode/opencode.json` points `Roblox_Studio.command` at the shimmed launcher.
- Verified after the fix: 0 occurrences of `__hidden_json_table` in the advertised schema, all 26 tools still advertised, handshake clean.

## Separate bug in Roblox's own mcp.bat (patched independently)
- Roblox's `%LOCALAPPDATA%\Roblox\mcp.bat` had `else` on its own line, which is a Windows batch syntax error (`Der Befehl "else" ist entweder falsch geschrieben`).
- In batch, `) else (` must be on a single line. The effect: the registry-fallback branch never worked and the script always exited with code 1.
- Patched separately. This bug and the malformed schema are unrelated; both live in the same area.

## Official setup reference (as of 2026-08, https://create.roblox.com/docs/de-de/studio/mcp)
- The documented Windows config is:
  `{"mcpServers":{"Roblox_Studio":{"command":"cmd.exe","args":["/c","%LOCALAPPDATA%\\Roblox\\mcp.bat"]}}}`
- Roblox's in-Studio "Quick Connect" list covers only Antigravity, Codex CLI, Claude Code, Claude Desktop, Cursor, Gemini CLI and VS Code. opencode is NOT listed, so Studio displaying "not supported" for it is EXPECTED and is not an error. The JSON config path is the correct route.

## Staleness caveat
- This is a workaround for a vendor bug. When Roblox fixes the schema, revert `Roblox_Studio.command` to `mcp.bat` and delete the shim.
- A future Studio update may overwrite `mcp.bat` and pin a new version folder. If tools vanish again after a Studio update, check the shim and the schema first.
