---
date: 2026-08-17
type: synthesis
tags: [synthesis, powershell, git, windows, tooling, reference]
sources:
  - "[[Magic Mailroom]]"
  - "[[Dev Logs/2026-08-17 - Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
On Windows PowerShell 5.1, `Out-File -Encoding utf8` emits a UTF-8 BOM. If that file is passed to `git commit -F`, the BOM lands at the very start of the commit SUBJECT line, where it is invisible in most tools but permanent in history. Use `[System.IO.File]::WriteAllText` with `UTF8Encoding($false)` instead. Hit and fixed on 2026-08-17 (confidence: high, reproduced and verified byte-level).

## What happened
A long commit message was written with:

```powershell
$msg | Out-File -FilePath .git/COMMITMSG.tmp -Encoding utf8
git commit -F .git/COMMITMSG.tmp
```

Git echoed the new commit as `[main 6667098] ﻿Stage 3 server layer: ...` - with a BOM character before `Stage`. The subject line began with `EF BB BF`.

## Why it matters
- Invisible in `git log` on most terminals, in most GUIs, and in GitHub's UI.
- Permanent once pushed; fixing it later means rewriting history.
- Breaks exact-match tooling: subject-line linters, changelog generators, `git log --grep='^Stage'`, and any convention check anchored with `^`.
- In a project with an explicit ASCII-only rule for authored files, it is a silent violation of that rule in the one place the rule is hardest to inspect.

## The fix
```powershell
[System.IO.File]::WriteAllText(
    "$PWD\.git\COMMITMSG.tmp",
    ($msg -replace "`r`n", "`n"),
    (New-Object System.Text.UTF8Encoding($false))
)
git commit -F .git/COMMITMSG.tmp
```

`UTF8Encoding($false)` means "UTF-8, no BOM". The `-replace` normalises CRLF to LF at the same time, which git prefers in message bodies.

## How to verify
Do not trust the rendered subject - check the bytes:

```powershell
$subj  = git log -1 --pretty=%s
$bytes = [System.Text.Encoding]::UTF8.GetBytes($subj)
($bytes[0..5]) -join ','                                  # expect the first letter, e.g. 83 for 'S'
($bytes | Where-Object { $_ -gt 127 }).Count              # expect 0
```

## Notes
- PowerShell **7+** changed the default: there, `-Encoding utf8` means UTF-8 **without** BOM, and `utf8BOM` is the opt-in. This trap is specific to Windows PowerShell 5.1, which is what ships with Windows and what a default shell session gets.
- The same BOM hazard applies to any file written by 5.1 that another tool parses strictly - config files, `.env`, CSV headers, JSON.
- Amending was safe here because nothing had been pushed. Past a push, the cost is a history rewrite.

## Related
- [[Knowledge/Blanket git staging while another process writes can commit a truncated binary]] - the other git-hygiene trap recorded from this project.
- [[Magic Mailroom]]
