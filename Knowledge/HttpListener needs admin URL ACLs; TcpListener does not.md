---
date: 2026-08-16
type: synthesis
tags: [synthesis, roblox, studio, powershell, sync, tooling, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Reference note on the no-Rojo file-sync pattern used for [[Magic Mailroom]] on 2026-08-16 (confidence: high): a tiny local HTTP file server plus `HttpService:GetAsync` makes syncing 100KB of source into Roblox Studio exact and verifiable. Use a **TcpListener** HTTP server, NOT `System.Net.HttpListener` - HttpListener needs admin URL ACLs and fails with "Zugriff verweigert" (access denied), while TcpListener serves plain HTTP with no admin rights.

## The pattern (verified, confidence: high)
- No Rojo build step exists in this project, so source is pasted/mirrored into Studio.
- A local file server serves `src/` over plain HTTP.
- In Studio: `HttpService:GetAsync("http://localhost:8760/src/...")` and assign to `.Source`.
- Verify the sync by comparing `#inst.Source` against the file's byte length - they match exactly for LF, no-BOM files.

## Why TcpListener and not HttpListener (verified, confidence: high)
- `System.Net.HttpListener` needs admin URL ACLs (`urlacl`) for non-standard ports.
- Without them it fails with "Zugriff verweigert" (access denied).
- `TcpListener` opens a plain socket - no ACLs, no admin - and can serve simple HTTP responses directly.

## Concrete bits (confidence: stated)
- Script lives at `%TEMP%\opencode\mmserve.ps1`.
- Start: `Start-Process powershell -ArgumentList '-NoProfile','-File','C:\Users\yasin\AppData\Local\Temp\opencode\mmserve.ps1','-Root','C:\Users\yasin\PycharmProjects\RobloxGame','-Port','8760' -WindowStyle Hidden`
- Stop: `Invoke-WebRequest http://localhost:8760/__quit`

## Related
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - a Source edit that never takes effect is the other side of the same mirroring problem.
- [[Magic Mailroom]]