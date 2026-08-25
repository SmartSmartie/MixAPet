---
date: 2026-08-15
type: synthesis
tags: [synthesis, gamedesign, math, roblox, luau, reference]
sources:
  - "[[Magic Mailroom]]"
  - "docs/DECISIONS.md"
  - "docs/GAME_DESIGN_REVIEW.md"
  - "docs/ARCHITECTURE_REVIEW.md"
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]]"]
ai-first: true
carried_from: "Magic Mailroom vault - C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\Knowledge"
carried_on: 2026-08-25
carried_note: "Copied verbatim into the Mix a Pet vault on 2026-08-25; only links and frontmatter adjusted. Lesson is Roblox/tooling-generic, not Magic-Mailroom-specific."
---

## For future Claude
Design lesson from [[Magic Mailroom]]: a data model built on additive numeric stat deltas CANNOT express an order-dependent mechanic, because addition is commutative and associative - the result is a function of the multiset of machines, never their order. This made the game's core hook ("the way you process a package changes what it becomes") unimplementable by its own spec. The fix (ratified as ADR-009 in `docs/DECISIONS.md`) introduces order-dependence deliberately via saturating axes, a form/state field, and recipe bands. Proven by direct code reading, an independent arithmetic port, and live execution in Roblox Studio on 2026-08-15 (confidence: high). This is the most transferable engineering/design lesson from that session.

## The problem (confidence: high)
- The core hook: "the way you process a package changes what it becomes." [[Magic Mailroom]] machines modified package stats with unbounded additive numeric deltas (for example `+10 Magic`, `+25 Heat`).
- Addition is commutative and associative. Therefore the resulting state was a function of the MULTISET of machines applied, never their ORDER.
- Concretely: `Scanner -> Fire -> Gold` produced byte-identical stats to `Gold -> Fire -> Scanner`.
- The stated core mechanic was unimplementable by that data model - not a coding bug, but a spec whose mechanic contradicted its own promise.

## Second-order consequence: monotone stats + upward-closed predicates = dominant strategy
- Recipe matching used `>=` thresholds.
- Over monotonically increasing stats those predicates are upward-closed: applying MORE machines could only ever ADD matches, never remove one.
- Over-processing was therefore strictly dominant and there was no decision at any node of the game tree.

## The fix (ADR-009 in `docs/DECISIONS.md`, accepted)
- (a) **Saturating (clamped) axes.** Clamping does NOT distribute over addition, so hitting a bound and coming back down differs from never hitting it. With Fire +60 and Ice -60 on a range of `[-100, 100]`: `Fire,Fire,Ice` = 40 but `Fire,Ice,Fire` = 60. Order-dependence for free, with no new concept for the player.
- (b) **A form/state field** that gates which effects are legal and what they do - a legible, teachable version of the same idea ("you cannot gild a frozen box").
- (c) **Bands `{min, max}` instead of floors**, so over-processing overshoots and fails, restoring a real decision.

## Reusable heuristics
- If a design promises that ORDER matters, check whether the underlying operation is commutative. If it is, order provably cannot matter regardless of how the rest is built.
- Non-commutativity has to be introduced deliberately: saturation/clamping, state gating, or non-commutative operations.
- A monotone stat combined with an upward-closed predicate always produces a dominant strategy.

## Related design consequence (deterministic recipes)
- With DETERMINISTIC recipes, surprise is a one-time reward per recipe.
- A discovery-driven game cannot rely on the variable-reward loop most games use.
- Engagement must instead be renewed through untried combinations, throughput optimisation, and collection completion. (Also recorded in ADR-012 in `docs/DECISIONS.md`.)

## Related
- [[Magic Mailroom]]
- `docs/DECISIONS.md` (ADR-009, ADR-012)
- `docs/GAME_DESIGN_REVIEW.md` (Finding 1)
- `docs/ARCHITECTURE_REVIEW.md` (defect P0-6)
