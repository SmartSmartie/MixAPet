---
date: 2026-08-19
type: synthesis
tags: [synthesis, roblox, studio, mcp, proximityprompt, testing, ftue, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
confidence: high
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Studio MCP tooling limitation proven in [[Magic Mailroom]] on 2026-08-19 (confidence: high, six independent checks): a Play session driven through the MCP plugin CANNOT trigger ProximityPrompts by any route. Every FTUE beat that lives behind a prompt (unlock, pickup, load in Magic Mailroom) is unreachable by automation - a gate playthrough MUST be run by a human. Sibling of [[Knowledge/MCP user_mouse_input does not drive 3D ClickDetectors]]: both are silent false-success shapes where the tool reports Success and the game receives nothing.

## The behaviour (verified 2026-08-19, confidence: high)

Six checks, in the order they were tried, all on a live Play session:

1. **The session starts with Freecam active** - a `Freecam` ScreenGui in PlayerGui and the camera detached at the world origin looking down. Prompt anchors are off-screen from the start.
2. Destroying the Freecam gui and restoring `CameraType = Custom` with the humanoid as subject fixes the camera - but **`ProximityPromptService.PromptShown` still never fires**, for any prompt.
3. **Not even for a control probe**: a fresh ProximityPrompt on a part 2 studs from the character, 20-stud range, `RequiresLineOfSight = false`, never fired PromptShown in 1.5s of listening. This rules out game-specific causes (distance, occlusion, enablement) - the CoreScript prompt UI pipeline simply does not run for the plugin-identity client.
4. **`prompt:InputHoldBegin()` / `InputHoldEnd()` from the plugin context is silently ignored** - no Triggered, no state change (identity mismatch; the API is meant for a game's own custom prompt UI running as a LocalScript).
5. **`VirtualInputManager:SendKeyEvent` is capability-blocked** - `The current thread cannot call 'SendKeyEvent' (lacking capability RobloxScript)`.
6. **`user_keyboard_input` key events never reach ProximityPromptService** - the tool reports Success, the prompt never triggers.

## Why it matters
- Any FTUE or interaction beat gated behind a ProximityPrompt cannot be exercised end-to-end by MCP automation. In Magic Mailroom that is unlock/pickup/load - the first three funnel beats.
- The failure is SILENT: input tools report Success, the funnel just never advances. Without the probe test (check 3) this looks like a game bug and can burn an hour of debugging in the wrong layer (it did - the pot shell was suspected first and exonerated geometrically).

## Correct technique
- Gate playthroughs and prompt-driven beats: **a human runs them.** The server-side funnel telemetry ([[Magic Mailroom]]'s AnalyticsService) is the instrument; the human is the actuator.
- Everything NOT behind a prompt remains automatable: firing remotes from the Server datamodel works very well (established session-2 technique), and `Roblox_Studio_character_navigation` does move the character.
- Before blaming the game for a prompt that will not fire under automation, run the 2-stud probe-prompt test from check 3 to separate environment from game.

## Related
- [[Knowledge/MCP user_mouse_input does not drive 3D ClickDetectors]] - the same class of limitation for ClickDetectors.
- [[Knowledge/execute_luau context has its own module cache and cannot read the live Registry]] - the same plugin-identity sandboxing, different symptom.
- [[Dev Logs/2026-08-19 - Magic Mailroom]] - the session that proved it (Stage A gate-comparison automation attempt).
