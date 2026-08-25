---
date: 2026-08-18
type: synthesis
tags: [synthesis, telemetry, analytics, instrumentation, reference]
sources:
  - "[[Magic Mailroom]]"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Instrumentation lesson from [[Magic Mailroom]]'s Stage 3 gate run, 2026-08-18 (confidence: high): when one player action emits MULTIPLE telemetry beats (here: a delivery records a discovery AND rolls a reveal), the beats land milliseconds apart and their order is an implementation detail of the server's call sequence. A funnel that declares itself complete on ONE designated terminal beat will print its final report before the sibling beat lands - the very first real gate run printed `reveal (never)` about the exact metric the gate existed to measure. Completion must wait for the SET of terminal beats, order-blind.

## The behaviour (verified, confidence: high)
- Magic Mailroom's SellService records the discovery BEFORE UnboxService rolls the reveal, on the same delivery.
- The funnel completed (and printed its report) on the 'discovery' beat; the 'reveal' beat marked correctly milliseconds later - AFTER the report block was already in the log.
- The report block, which is the artifact people save as the record, was wrong; the raw beat lines around it were right. A record that must be corrected by reading past it is a bad record.

## Why it is general (confidence: high)
- Any analytics funnel where one user action fans out into several tracked events has this shape: "session complete", "purchase + first-purchase", "level-up + achievement". The sub-event order depends on handler ordering, which refactors silently change.
- The fix is cheap and total: `complete = every terminal beat is present`, checked after EVERY mark, never `complete = this one beat fired`.

## Correct technique
- Enumerate the terminal beat SET explicitly; complete and report when the set is satisfied, in any arrival order.
- Keep raw per-beat log lines flowing regardless - they are what let the bad report be caught.
- Write the ordering assumption into a spec: mark the beats in the surprising order and assert the report contains both.

## Related
- [[Magic Mailroom]] - AnalyticsService FTUE funnel, `tests/FunnelSpec.luau` "completion waits for BOTH terminal beats".
