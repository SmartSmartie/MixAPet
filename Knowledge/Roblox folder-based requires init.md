---
date: 2026-08-14
type: synthesis
tags: [synthesis, roblox, luau, reference]
sources:
  - "https://devforum.roblox.com/t/introducing-require-by-string/3405078"
  - "[[Dev Logs/2026-08-14 - Magic Mailroom Studio Boot]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Roblox platform change that breaks a common pattern: Roblox removed implicit `init` resolution for Folder-based requires, so `require(<Folder>)` now throws. Verified empirically in Roblox Studio on 2026-08-14. Also documents that Studio's game compiler rejects some newer Luau syntax the newer sandbox accepts. Keep this in mind for any Roblox/Luau work - folder requires need explicit `.init`.

## Platform change (verified)
- Roblox removed the special treatment of `init`/`Init` ModuleScripts inside Folders for implicit requires. `require(<Folder>)` (which used to resolve the child `init` ModuleScript) now throws `Attempted to call require with invalid argument(s)`.
- Verified empirically in Roblox Studio (sandbox AND real play mode) on 2026-08-14 (confidence: high - announced + empirically verified).
- Official announcement: Require-by-String, published 2025-01-22 on the Roblox Developer Forum: https://devforum.roblox.com/t/introducing-require-by-string/3405078 (as of 2025-01-22, confidence: high).

## Working patterns (verified in [[Magic Mailroom]], confidence: stated)
- Require the `init` ModuleScript explicitly: `require(ReplicatedStorage.Shared.Config.init)` - a normal, supported ModuleScript require. Chosen over restructuring to keep the Folder + child init mirror contract intact.
- Consumers must also require explicitly, e.g. `require(ReplicatedStorage:WaitForChild("Shared").init)`.
- Entry scripts: `require(script.Parent.Registry)` for sibling modules (Registry is a sibling of the entry script, not a child).

## Older game compiler vs sandbox (verified 2026-08-14, confidence: stated)
Studio's game compiler in this project's setup rejects newer Luau syntax that the newer `execute_luau` sandbox accepts:
- `import type` - use the classic require pattern instead
- `...any` function-param sugar - use `...: any`
- named index type `[key: string]` - use `[string]`
- backtick string interpolation (2023+ feature) IS accepted by the game compiler (verified clean in play mode across 6 files).