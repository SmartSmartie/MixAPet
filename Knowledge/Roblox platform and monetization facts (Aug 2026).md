---
date: 2026-08-25
type: research
tags:
  - research
  - roblox
  - monetization
  - policy
  - reference
status: active
related-projects: ["[[Magic Mailroom]]", "[[Mix a Pet]]"]
sources:
  - "C:\\Users\\yasin\\PycharmProjects\\RobloxGame\\docs\\MONETIZATION.md (facts tagged (A) = official docs, re-verified by that project on 2026-08-20)"
  - "https://create.roblox.com/docs/production/monetization/paid-random-items (verified directly 2026-08-25)"
  - "GameAnalytics 2025 Roblox report (as cited by MONETIZATION.md; not re-read)"
confidence: medium
ai-first: true
---

# Roblox platform and monetization facts (Aug 2026)

> **For future agent:** Platform facts collected for [[Magic Mailroom]] (its `docs/MONETIZATION.md`, re-verified against live Roblox docs on 2026-08-20) and carried into the [[Mix a Pet]] vault on 2026-08-25. Every number carries its as-of date; Roblox changes these often, so re-verify anything older than ~60 days before quoting it in a design. The paid-random-items rules were re-verified directly on 2026-08-25 and are load-bearing for Mix a Pet's eggs, luck pass and serum.

## Payouts (as of 2026-08-20, confidence: high per source)

- **Creator Rewards** replaced Engagement-Based Payouts on 24 Jul 2025: 5 Robux per user per day, only if the user is an "Active Spender" (spent >= 9.99 USD anywhere on Roblox in the past 60 days), spends >= 10 minutes, and yours is among the first three experiences they launch that day. Plus **Audience Expansion Rewards**: 35% revenue share on the first 100 USD from new/reactivated users within 60 days.
- Consequence recorded by the last project: Creator Rewards "pays for habit and session quality, never AFK bodies" -> offline income coins-only, capped, idle kick (ADR-018).
- **DevEx:** 0.0038 USD per Earned Robux since 5 Sep 2025 (~114 USD per 30,000 Robux); 0.0054 USD per Robux for age-verified 18+ US spend; minimum cash-out 30,000 Earned Robux.
- Platform fee: 30% marketplace fee, reported as subject to a 30-day escrow hold - **unconfirmed** for passes/dev products in the source; verify.

## Pricing and discovery (as of 2026-08-20)

- **Managed Pricing** (since 15 Jun 2026) unifies Regional Pricing + Price Optimization, auto-enrolled; Roblox reported +4 to 10% overall Robux spend, +43 to 52% pass purchases in discounted regions.
- **Roblox Plus** subscribers get 10%/20% off and Roblox covers the discount; up to 750 Robux per new Plus subscriber converted via `PromptRobloxSubscriptionPurchase`.
- Cross-game sales disabled 29 May 2026.
- A built-in Season Pass feature package exists.
- **Discovery algorithm:** June 2026 moved to a 28-day window and added first-play bounce rate; August 2026 weights long-term retention and sustainable monetization together. (Consistent with StudioKrew's Aug 2026 note that retention metrics feed "Most Recommended" placements.)

## Paid random items (re-verified 2026-08-25, confidence: high)

- All possible outcomes and numeric odds must be shown before purchase, summing to exactly 100%; an information icon alone is not sufficient.
- Applies to Robux purchases **and** paid in-game currency, and to indirect purchases (keys, tickets, tokens).
- "Paid items that augment the odds of other random outcomes must also be explained before purchase" -> luck passes and pity systems must show the adjusted odds live.
- `PolicyService.ArePaidRandomItemsRestricted` users need one of: an earnable path, a predetermined sequence, direct fixed-price purchase, the feature hidden, purchases blocked with an error, or removal from that area.
- `IsPaidItemTradingAllowed = false` users must not be able to trade paid random outcomes.
- Playable simulated gambling (slots, scratch cards, coin pushers used as casinos) is not allowed under any maturity label.

## Player spend baselines (GameAnalytics 2025, via the source - confidence: medium)

- ~4.2% of Roblox players ever spend Robux in a game; of spenders roughly half spend < 1 USD/year; 75th percentile 2.77 USD, 95th percentile 15.23 USD.
- "Hits emerge at 19 or more minutes of median session length"; 0-3 minute sessions sit near 4% D1.
- Worked example from the source: 1,000 DAU ≈ 8.94 USD/month -> "1,000 daily players is not a business."

## Price bands and product rules the last project settled on (design, not policy)

- Bands: 10-50 R$ impulse, 100-250 R$ considered, 400+ R$ commitment. A dev selling permanent items at 100-120 R$ "reported zero sales" (anecdote from the source).
- Starter pack 99 R$ as a dev product, offered after the first big moment ("never at spawn"), every item listed explicitly, countdown >= 15 minutes.
- Never sell: automation access (a paywalled-automation tycoon "reported D7 retention of about 0.24 percent"), routes/answers, anything that fills the collection directly.
- Health check: "If payers retain worse than non-payers, a product is damaging the game." Cosmetics only work if visible (leaderboards/plots).
- **Difference for Mix a Pet, decided 2026-08-25:** Magic Mailroom's ADR-013 rule 4 forbade selling rolls. Mix a Pet *does* sell a Royal Egg (75 R$) and a Mutation Serum (49 R$) - legal under the odds-disclosure rules above, with restricted-user alternatives. Keep the payer-vs-non-payer retention check as the guard.
