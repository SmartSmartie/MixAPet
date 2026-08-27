---
date: 2026-08-27
type: decision
tags:
  - decision-record
  - adr
  - roblox
  - art
status: accepted
project: "[[Mix a Pet]]"
decided_by: Yasin
related:
  - "[[Decide art route for the 8 base bodies]]"
  - "[[Gate result - readability test passed on layout greybox-v1]]"
  - "[[Art pipeline rules for pet bodies]]"
  - "[[ADR-2026-08-25 - Deterministic hybrids with inherited mutations]]"
confidence: high
ai-first: true
---

# ADR-2026-08-27 - Commission the 8 base bodies

> **AMENDED same day (2026-08-27):** Execution switched to **self-generated bodies via Claude Design / `generate_mesh`** - Yasin will generate the 8 bodies himself using [[Claude Design prompt pack - 8 base bodies and accessories]]. The full technical contract below still governs (untextured, semantic segmentation, budgets, attachments, tier silhouettes); the primitives remain the fallback and the post-art re-test still outranks the art. The commission option stays on the table if the generated set fails the "siblings" judgement - the budget stays reserved for the thumbnail either way.

> **For future agent:** On 2026-08-27, after the readability gate passed on greybox-v1, Yasin chose to **commission the 8 base pet bodies** over self-made/generated meshes, refined primitives, or an asset pack. The agent recommended generated blobs (free, cadence-friendly); Yasin chose quality. The route works ONLY if the commission spec enforces the technical contract below - a beautiful body that arrives textured or unsegmented is unusable. Week 3 dev work is NOT blocked: the assembler is model-agnostic and primitives stay in place until delivery (a body swap is builder-table + attachment work only).

## Context

- The gate passed on Studio primitives (5/5 second mix, 4/5 parent naming) - art is an upgrade, not a rescue. The one soft spot: parent naming missed once, and Frog/Bee silhouettes are the smallest on phones - commissioned bodies should fatten small-species silhouettes.
- Budget < 5,000 Robux total; the thumbnail commission has FIRST CLAIM on it. Both now draw from the same pot.
- Known trade-off, accepted with the decision: weekly content (+1 species = +17 species) becomes a recurring purchase with artist-turnaround dependency. Mitigations in the consequences.

## Decision

1. Commission the 8 base bodies (Cat, Frog, Bee, Mushroom, Robot, Ghost, Shark, Dragon) from ONE artist, one style.
2. The commission spec is a hard contract (from [[Art pipeline rules for pet bodies]] and the live systems):
   - **No textures, no baked shading, no SurfaceAppearance** - colour is applied at runtime (parent B's palette, mutation materials Golden/Metal, Frozen/Ice, Void/Slate). Plain geometry only.
   - **Segmented by paint region with semantic names**: `body` plus `belly`/`face`/`nose` for secondary-colour regions (the `SECONDARY_PARTS` name rule paints them). One MeshPart per paintable region.
   - **Budgets**: <= 10 parts / ~2k tris per body (pooled visuals: 8 players x up to 20 pedestals); minimum feature 0.5 studs (phone readability).
   - **Shared attachment landmarks** on every body: HeadTop, Face, Back, Tail positions marked or documented, so any accessory snaps to any body (reparent-only swaps).
   - **Silhouette complexity follows tier**: Common one feature, Epic two, Legendary three.
   - **Pose/orientation**: rest on ground plane, facing -Z, pivot at ground-contact centre; no rig, no animations (TweenService only).
   - **The 8 signature accessories** (CatEars, FrogEyes, BeeWings, MushroomCap, RobotAntenna, GhostWisps, SharkFin, DragonHorns) are part of the commission, 1-2 parts each, matching style.
   - **Deliverables include source files** (.blend or equivalent) and a style sheet, so future species can be matched without depending on the artist's availability.
3. Ask up front for a **price per additional body** (the weekly-content unit) and expected turnaround - this quote is part of choosing the artist.
4. Import pipeline on delivery: strip TextureID/SurfaceAppearance, verify semantic names, add the 4 attachments, register in `PetAssembler.BODY_BUILDERS` (or a mesh-loading equivalent), export each to its own `.rbxm` under `assets/models/`, commit immediately. `PetAssemblerSpec` must stay green.
5. The **post-art readability re-test** ([[Run readability test with 5 testers]]) runs on the commissioned set, WITH funnel reports captured. If the commissioned bodies test WORSE than primitives on parent naming, the primitives (or fixes) win - the gate outranks the art.

## Alternatives considered

- **Generated blobs with primitive fallback** (agent's recommendation) - free, 1 day/species cadence, palette-safe by construction; rejected in favour of a higher visual ceiling.
- **Refined primitives only** - passed the gate, zero cost; kept as the interim state until delivery and as the fallback if the commission fails the re-test.
- **Asset pack** - rejected: pre-textured models fight the runtime palette/mutation system, mixed styles hurt the sibling look, future species limited to pack contents.

## Consequences

- Budget pressure: thumbnail retains first claim; the body commission must fit the remainder or the budget grows - Yasin's call at quote time.
- Weekly cadence risk is mitigated, not removed: source files + style sheet allow self-made matching bodies; the per-body price quote makes the recurring cost explicit before committing.
- Week 3 (64 species, full Mixer, Index) proceeds on primitives/Blob NOW; commissioned bodies swap in when delivered.
- Revisit if: the quote for 8 bodies + accessories exceeds the budget after the thumbnail, turnaround threatens the soft-launch window, or the post-art re-test fails.
