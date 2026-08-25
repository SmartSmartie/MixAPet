---
date: 2026-08-17
type: synthesis
tags: [synthesis, testing, validation, content-pipeline, reference]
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
After adding a load-time content validation rule, deliberately break the data in each way the rule is supposed to catch and confirm each error actually fires. A rule that passes on good data proves nothing - it might be unreachable, mis-scoped, or comparing the wrong fields. Applied on 2026-08-17 to a new ADR-013 rule in `RecipeValidator` (confidence: high, all five negative cases confirmed and the data restored clean).

## Why "0 errors, 0 warnings" is not evidence
A freshly added validation section that reports clean is indistinguishable from:
- a loop that never executes (wrong collection, empty table, early `return`),
- a comparison that can never be true (wrong field name, wrong direction),
- a rule scoped to a set that happens to be empty,
- an error appended to a list nobody returns.

All four report success. Only a deliberate break separates them.

## The technique used
The validator's data source was mutated in memory, the validator re-run, the emitted error matched by pattern, then the data restored - all inside a single Studio `execute_luau` call so nothing was left broken:

1. Strip a top-tier parcel's exclusive contents -> expect the exclusivity error.
2. Make a high-tier parcel all-common -> expect the expected-value ladder inversion error.
3. Delete a sellable parcel's table entirely -> expect the missing-table error.
4. Give a pet a bonus that scales a transform stat -> expect the disallowed-bonus-kind error.
5. Shrink a table so authored content becomes unreachable -> expect the dead-content warning.

Then a final clean re-run to confirm restoration (`ok=true, errors=0, warnings=0`).

## Notes that generalise
- **Mutate and restore in ONE call.** If the restore lives in a separate call, a failure between them leaves the content set broken with no obvious cause.
- **Match the error by pattern, not by count.** Asserting "some error appeared" passes when a DIFFERENT rule fires; the specific message is the evidence.
- **Decide errors vs warnings by consequence, not by severity feel.** In this case both halves of the rule (better expected value, and at least one exclusive entry) were made ERRORS, because either failure independently collapses the game's routing decision into a dominant strategy.
- This is the same principle as a negative control in a test suite, and the same failure mode recorded in [[Knowledge/Roblox require cache makes Source edits a no-op]] - there, a sabotage that silently never executed made a blind-looking suite look fine.

## Related
- [[Knowledge/Roblox require cache makes Source edits a no-op]] - a negative control that silently exercised the wrong code.
- [[Knowledge/Additive stat models cannot express order-dependent transformations]] - the design rule this validator family exists to protect.
- [[Magic Mailroom]]
