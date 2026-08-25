---
date: 2026-08-15
type: synthesis
tags: [synthesis, roblox, luau, testing, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on a Roblox/Luau gotcha that silently invalidates a whole class of test-verification: Roblox caches `require()` results per VM, so changing a ModuleScript's `.Source` at runtime does NOT take effect - a later `require()` returns the OLD module. This produced a FALSE NEGATIVE when trying to prove a test suite would catch a deliberately reintroduced bug. Verified directly in Roblox Studio on 2026-08-15 (confidence: high). The generalised lesson: a verification method that silently exercises the wrong code produces a confident wrong result, which is worse than no test.

## The cache behavior (verified, confidence: high)
- Roblox caches `require()` results per VM.
- Changing a ModuleScript's `.Source` at runtime does NOT invalidate that cache.
- A subsequent `require()` of that module returns the OLD module - the new source is never executed.

## Why it mattered (how it bit)
- Goal: prove a test suite would catch a deliberately reintroduced bug.
- The sabotage was applied by rewriting `.Source` of an already-required module.
- Because the module was already in the require cache, the broken code never actually executed. The tests "passed", appearing to show the suite was blind.
- The suite was fine; the verification method was wrong.

## Correct technique
- Create a NEW, separately-named ModuleScript containing the modified source and `require` that instead.
- Done this way, the same check correctly reported 2 failures.

## Generalised lesson
- A verification method that silently exercises the wrong code produces a confident wrong result - worse than no test at all.
- When a negative control unexpectedly passes, suspect the harness before concluding the system is broken.

## Related
- [[Knowledge/Roblox folder-based requires init]] - the other Roblox require gotcha in this vault (Folder-based requires need explicit `.init`).
- [[Magic Mailroom]]
