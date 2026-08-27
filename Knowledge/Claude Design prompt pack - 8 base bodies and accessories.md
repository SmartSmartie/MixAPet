---
date: 2026-08-27
type: reference
tags:
  - roblox
  - art
  - generative
  - prompts
  - mix-a-pet
project: "[[Mix a Pet]]"
status: active
related:
  - "[[ADR-2026-08-27 - Commission the 8 base bodies]]"
  - "[[Art pipeline rules for pet bodies]]"
  - "[[Gate result - readability test passed on layout greybox-v1]]"
confidence: high
ai-first: true
---

# Claude Design prompt pack - 8 base bodies and accessories

> **For future agent / for Yasin at the keyboard:** Ready-to-paste prompts for generating [[Mix a Pet]]'s 8 base bodies + 8 signature accessories with Claude Design / `generate_mesh`. Every rule in here is paid for by a Magic Mailroom incident ([[Art pipeline rules for pet bodies]]). The prompts are positive-only (prohibitions SUMMON the thing - keep them in the REJECT-IF checklist, never in the prompt), subject-noun-first, geometry before surface. **Generate the Cat FIRST as the style seed, judge it, then generate the other seven with the Cat's render attached as reference** - independent prompts drift; a set must look like siblings.

## The workflow (do not skip steps)

1. **Generate the Cat** with its prompt below. Screenshot the result from the front-left three-quarter view.
2. **Judge the Cat against the REJECT-IF list.** Re-roll until it passes. This mesh defines the style; time spent here is saved seven times.
3. **Generate the other 7 bodies** one at a time, attaching the Cat render to every prompt. Judge each against REJECT-IF before moving on.
4. **Line all 8 up side by side** in Studio and ask the set question: "do these look like siblings?" One drifter = re-roll that one with the Cat reference again.
5. **Accessories last**, each with its body's render attached.
6. **Import pipeline per model** (checklist at the bottom): strip textures, verify part names, seat pivot, add the 4 attachments, register, export `.rbxm`, commit, suite green.

## Global settings (every generation)

| Setting | Bodies | Accessories |
|---|---|---|
| `maxTriangles` | **400** (hard cap - pooled visuals, up to 160 pets on screen) | **200** |
| Segmentation | `explicit`, with the part names given per prompt | `explicit` |
| Size | per prompt (studs, XYZ) | per prompt |

**Style block - paste at the START of every prompt:**

> Chunky toy-like pet creature in smooth rounded low-poly style, single flat matte color per part, soft silhouette with fat simple shapes, legless body resting directly on the ground, oversized head proportion, facing forward.

**REJECT-IF checklist (judge every result against this - these words stay OUT of the prompts):**

- has legs, feet, arms or fingers
- has a baked texture, painted pattern, gradient, or baked shading/AO
- has eyes/face details painted on instead of geometry (flat face is fine; the Face attachment carries UI)
- thin spikes or features under 0.5 studs (vanish on phones)
- more parts than the prompt's part list
- floating pieces / not resting on the ground plane
- facing sideways or backwards (measure, do not trust the first screenshot - one batch faced -Z, the next +Z)
- silhouette unreadable in a solid-black side view (squint test)
- over the triangle cap

---

## The 8 bodies

Tier sets silhouette complexity (Common one feature, Uncommon one-two, Rare two, Epic two, Legendary three). Part names are the paint channel: `body` gets parent-B primary, `belly`/`face`/`nose` get secondary. Ask for EXACTLY the listed parts.

### 1. Cat - THE STYLE SEED (Common, one feature: round head + upright tail)

- Size: `2.0 x 2.4 x 2.8` - partNames: `body, belly, tail`
- Signature accessory comes separately (CatEars) - the body stays bare-headed.

> [Style block] A plump sitting cat pet with a large round head merged into a rounded loaf body, a big soft chest patch on the front as a separate belly part, and one thick curved tail held upright behind. Smooth continuous surfaces, fat rounded forms, head about half the total height. Warm orange flat matte color, cream belly patch. Body rests flat on the ground like a loaf. Front of the face is a smooth rounded dome left blank.

### 2. Frog (Common, one feature: squat wide stance)

- Size: `2.4 x 1.4 x 2.2` - partNames: `body, belly`
- Fatten this one - it was the smallest readable body in the gate test. Eyes come from the FrogEyes accessory.

> [Style block] A squat wide frog pet shaped like a low flattened dome, widest at the base, hunched forward as if mid-crouch, with a broad pale throat and chest as a separate belly part covering the lower front. Very low and wide proportions, twice as wide as tall, smooth rounded back. Leaf green flat matte color, pale green belly. The whole underside sits flat on the ground.

### 3. Bee (Uncommon, one-two features: plump oval + stinger)

- Size: `1.8 x 1.8 x 2.6` - partNames: `body, belly, tail`
- Wings come from the BeeWings accessory. The `belly` is the STRIPE band - ask for it as a ring.

> [Style block] A plump oval bee pet, a fat rounded capsule floating just above its flat base, with one broad band wrapped around the rear half of the body as a separate belly part, and a short rounded cone stinger at the back as the tail part. Chubby friendly proportions, front half smooth and blank. Warm yellow flat matte color, deep brown band and stinger.

### 4. Mushroom (Rare, two features: chubby stem + skirt frill)

- Size: `1.8 x 1.8 x 1.8` - partNames: `body, belly`
- The cap is the MushroomCap accessory - the BODY is the little stem creature under it.

> [Style block] A chubby mushroom stem pet, a soft rounded pillar slightly wider at the base, wearing a wavy ring skirt around its middle like a tutu as a separate belly part. Stout huggable proportions, gently domed bare top ready to wear a cap, smooth blank front. Cream white flat matte color with a soft red skirt. Base sits flat on the ground.

### 5. Robot (Rare, two features: boxy torso + screen face plate)

- Size: `1.8 x 2.2 x 1.6` - partNames: `body, face, belly`
- The antenna is the RobotAntenna accessory. `face` is a secondary-paint region - ask for a flat panel.

> [Style block] A boxy robot pet, a rounded-corner cube torso with a slightly smaller cube head merged on top, a flat rectangular screen panel inset on the front of the head as a separate face part, and a small hatch panel on the chest as a separate belly part. Crisp chamfered edges softened to friendly rounded corners. Light grey flat matte color, cyan face panel and hatch. Sits flat on the ground on a slightly wider base.

### 6. Ghost (Epic, two features: teardrop + wavy hem)

- Size: `1.8 x 2.4 x 1.8` - partNames: `body, belly`

> [Style block] A floating teardrop ghost pet, a smooth rounded dome head tapering down into a wavy skirt hem with three thick soft scallops at the bottom, and an oval tummy patch on the front as a separate belly part. Tall soft silhouette, widest at the head, the scalloped hem flaring slightly outward and touching the ground. Pale moonlight white flat matte color, soft violet tummy patch.

### 7. Shark (Epic, two features: torpedo + tail fin; nose is the secondary region)

- Size: `1.8 x 2.0 x 3.4` - partNames: `body, nose, tail`
- The dorsal fin is the SharkFin accessory - keep the back clear for it.

> [Style block] A torpedo shark pet, a thick rounded fish body lying on the ground, a broad wedge snout tapering to the front as a separate nose part, and one tall crescent tail fin rising at the back as the tail part. Long horizontal proportions, smooth back with a clear open ridge along the spine, widest at the shoulders. Steel blue flat matte color, pale grey snout underside. Belly line rests flat on the ground.

### 8. Dragon (Legendary, three features: strong body + wings + swept tail)

- Size: `2.2 x 2.6 x 3.6` - partNames: `body, belly, wings, tail`
- Horns come from the DragonHorns accessory. This is the widest silhouette in the game - let it be dramatic.

> [Style block] A powerful dragon pet, a strong rounded chest-heavy body low to the ground, a broad armored plate down the front as a separate belly part, two thick spread bat-style wings raised from the shoulders as a single wings part, and one long tail sweeping up and back with a soft arrow tip as the tail part. Bold wide silhouette, wings the widest element. Deep crimson flat matte color, golden belly plate. Body rests flat on the ground.

---

## The 8 signature accessories

1-2 parts, `maxTriangles` 200, attach the matching body's render as reference. The model's pivot must sit at the attachment point (bottom-centre of the accessory).

| # | Accessory | Snaps to | Size | partNames | Prompt (after the style block) |
|---|---|---|---|---|---|
| 1 | **CatEars** | HeadTop | `1.2 x 0.7 x 0.5` | `ear_l, ear_r` | Two thick triangular cat ears side by side, soft rounded tips, wide base, gently tilted outward. Warm orange flat matte. |
| 2 | **FrogEyes** | HeadTop | `1.2 x 0.6 x 0.6` | `eye_l, eye_r` | Two big hemisphere eye bulges side by side, smooth domes, almost touching. Leaf green flat matte. |
| 3 | **BeeWings** | Back | `1.6 x 0.5 x 0.8` | `wing_l, wing_r` | Two plump teardrop wings spread left and right, thick enough to read at distance, tips angled slightly up. Pale ivory flat matte. |
| 4 | **MushroomCap** | HeadTop | `1.8 x 0.8 x 1.8` | `cap` | One broad dome mushroom cap with a soft rolled rim, slightly wider than its wearer, smooth top. Soft red flat matte with raised cream dots as geometry. |
| 5 | **RobotAntenna** | HeadTop | `0.5 x 1.0 x 0.5` | `stem, tip` | One short cylinder antenna stem with a sphere tip on top, sturdy cartoon proportions. Grey stem, cyan sphere, flat matte. |
| 6 | **GhostWisps** | Back | `1.2 x 0.9 x 0.6` | `wisp_l, wisp_r` | Two soft curling flame-shaped wisps rising side by side, thick comma silhouettes with rounded tips. Pale violet flat matte. |
| 7 | **SharkFin** | Back | `0.5 x 1.1 x 1.1` | `fin` | One tall triangular dorsal fin with a gently curved trailing edge, thick base. Steel blue flat matte. |
| 8 | **DragonHorns** | HeadTop | `1.1 x 0.8 x 0.6` | `horn_l, horn_r` | Two thick swept-back horns side by side, wide at the base, rounded points, curving rearward. Golden flat matte. |

Accessory REJECT-IF extras: thinner than 0.35 studs anywhere; pivot not at bottom-centre; more than 2 parts.

---

## Import pipeline (per model, in order)

1. Flatten wrapper models; delete any generator junk siblings.
2. **Strip `TextureID` and `SurfaceAppearance`** from every MeshPart - runtime palette + mutation materials must own the surface ([[Roblox MeshParts ignore vertex colours from imported meshes]]).
3. Verify part names match the prompt's list EXACTLY (PascalCase model name, lower-case part names, no trailing spaces). Rename if the generator drifted.
4. Measure facing with a known vertex, un-bake yaw so the pet faces **-Z**; re-seat pivot at ground-contact centre with `PrimaryPart = nil` first ([[Model PrimaryPart overrides WorldPivot in GetPivot]]).
5. Rescale with `model:ScaleTo(model:GetScale() * factor)` - relative, never absolute (generator output arrives ~30% undersized).
6. Add the 4 attachments (`HeadTop`, `Face`, `Back`, `Tail`) at the landmarks; add the body's row to `ACCESSORY_SCALE`.
7. Wire into `PetAssembler` (mesh bodies replace the primitive builders per species; primitives stay in the file as fallback).
8. Export to its own `.rbxm` under `assets/models/`, commit IMMEDIATELY (generation is not reproducible - the file IS the artifact; never `git add -A` while Studio writes).
9. Run the suite - `PetAssemblerSpec` must stay green (4 attachments, `body` root, no crest fallbacks).
10. After all 8: the 25-combo readability sweep again (grid + screenshots), then the **post-art re-test with funnel reports captured** ([[Run readability test with 5 testers]]).

## Colour reference (paint check only - runtime repaints everything)

| Species | Primary | Secondary (belly/face/nose) |
|---|---|---|
| Cat | `235,168,78` orange | `250,236,210` cream |
| Frog | `96,190,92` green | `214,240,180` pale green |
| Bee | `245,200,66` yellow | `52,46,36` dark brown |
| Mushroom | `214,84,74` red | `244,232,220` cream |
| Robot | `150,160,174` grey | `80,200,240` cyan |
| Ghost | `226,230,245` white-blue | `120,130,200` violet |
| Shark | `92,128,162` steel blue | `228,238,244` pale grey |
| Dragon | `190,60,68` crimson | `245,205,96` gold |
