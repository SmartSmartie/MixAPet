---
date: 2026-08-25
type: dev-log
tags:
  - dev-log
  - roblox
  - mix-a-pet
project: "[[Mix a Pet]]"
session: OpenCode
ai-first: true
---

# 2026-08-25 - Week 1 Mixer grey-box

> **For future agent:** One OpenCode session took [[Mix a Pet - Build Plan v1]] Week 1 from empty scaffold to a playable Mixer grey-box: batch A ported, data tables in, HybridRecipe + MutationInheritance + PetAssembler v0 built, grey-box world/services/client wired, suite grown 12 -> 48 assertions ALL GREEN, and the full funnel (join -> claim -> grab_egg -> hatch -> first_mix -> discovery) verified live via MCP: Cat + Frog mixed into **Catfro (Uncommon)** on a 15 s timer with the discovery toast. Commits `f4aec96..b8fcdf3` on master, pushed.

## What shipped (visible in Play)

Touch the green FREE EGG pad -> egg wobbles through a 5 s countdown -> Cat hatches onto a stand with a tier-coloured nameplate. Second touch -> Frog. Touch the purple MIXER pod -> two-slot picker (60 px touch rows) -> MIX consumes both parents -> Mixer egg with both parent minis on the shell counts down 15 s with an escalating shake -> reveal card + server-wide "NEW SPECIES: CATFRO - discovered by ..." toast.

## Decisions worth keeping

- **Funnel terminal set is {first_mix, discovery}**, and `discovery` means a HYBRID Index entry only - base hatches would otherwise complete the funnel at ~12 s and make the metric meaningless.
- **Starter sequence Cat -> Frog is data** (`EggOdds.STARTER_SEQUENCE`): the readability gate needs every stranger holding two different Commons with zero instructions; Meadow odds only apply from egg 3.
- **Mix timer follows the RARER parent's tier** (`MixerService.mixSeconds`).
- **Parent faces are 3D minis on the shell** (server-side `PetAssembler` clones at 0.35 scale), not ViewportFrames - replicates for free, zero client plumbing, same readability cue.
- **Same error for forged and foreign pet ids** (`INVALID_PET`) so ids cannot be enumerated.

## Bugs found by the live probe (not by the suite)

1. `RarityUtil.pickFromArray` returns the **id string**, not the entry - EggService crashed on every egg after the starter pair (`attempt to index nil with 'displayName'`). Fixed + guarded; roll distribution re-verified over 500 seeds (Cat 43%, Frog 29%, Bee 21%, Mushroom 6%, Shark 0.8%).
2. `FunnelSpec` called `AnalyticsService:_reset()` which wiped the LIVE player's funnel mid-session - the suite runs inside the real server. Now it removes only its synthetic funnel (`funnelEnd(990402)`). Same lesson as [[An auto-running test suite mutates live player state]], analytics-sized.
3. First `git mv` of the stray rbxm raced the Cowork session's deletion of the same file and committed a bare delete; recovered from history, then dropped for good once the daily log confirmed it was a junk baseplate export.

## State vs Week 1 exit criteria

- Grey-box playable start-to-mix with zero instructions: **yes, code-side** - needs Yasin's human Play on a phone (the picker click-through was only driven via remote, not touch).
- Suite green, ~25 assertions incl. recipe/name/inheritance: **48 green**.
- Funnel beats end to end with budgets (hatch < 90 s, first_mix < 180 s): **wired + verified**.
- Testers booked: **open - Yasin** ([[Run readability test with 5 testers]]).
- Claude Code CLI `/login`: **open - Yasin**.

## Next session

Six Blob-fallback bodies read as siblings-of-nothing; Cat and Shark are the only real silhouettes - fine for the gate (it tests Cat/Frog/Shark pairs) but decide early in Week 2 whether the gate run uses Frog-as-Blob or waits for a Frog body. Then Week 2: the gate itself, then the new data layer (session lock, `UpdateAsync`, `BindToClose`).
