---
tags: [pipeline, art]
type: process
status: draft
---
# Art Prompt Sheets and Per-Class Style Tokens

**Status:** draft (concepts only; nothing here is a ship asset) · **Owner:** Art Director · Enforced by [[Art_Style_Guide]], loop in [[Asset_Pipeline]]

> These are the reusable prompt scaffolds and style tokens for generating **concepts** for Cotato's specced content. Per ADR-004 and [[Asset_Pipeline]], generated images are raw material only; the mandatory clean-to-grid + re-palette + Review Checklist step precedes any ship claim, and final approval waits for Ian. The palette values below are **provisional concept tokens**, not measured vanilla values (the real palette/sprite sizes are still a TODO in [[Brotato_Reference]]; sample them before Phase 1 art).

## Shared base tokens (every prompt starts here)
- **Medium:** pixel art, low resolution, chunky, flat shading, thick clean outline.
- **Palette:** constrained, saturated but controlled, sampled from Brotato.
- **Read:** strong silhouette, high contrast against the arena, readable at small size.
- **Light:** single consistent top-down-ish direction, shallow shading ramp.
- **Anti-tokens (steer away):** smooth gradients, painterly, high detail, anti-aliased edges, drop shadows, 3D render, HD, text, watermark.

## Per-class style tokens
### Characters (playable archetype potatoes)
- Chunky potato body, clear front-facing pose, one readable held implement that telegraphs the role.
- **Conduit (support):** slender, a socket/emitter motif at the chest where the Link originates; calm, non-threatening. Identity color used only as an accent, never the whole body.
- **Anchor (tank):** broad, heavy, low stance; a shield or plated shoulders; reads as immovable in silhouette.
- **Medic (healer):** upright, a satchel/cross-free care motif (avoid the exact vanilla Doctor read); soft, tidy silhouette distinct from a combat build.
- Icon at character-select size must read as a distinct role by silhouette alone.

### Enemies (danger read only)
- Bold, simple, threatening shapes; reserved danger palette; never a friendly hue.
- **Bulwark:** dominant heavy front shield, soft exposed back; the silhouette must state its facing at a glance.
- **Clinger:** small, spindly, grabber limbs; a clear "leaper/latcher" read, distinct from the Bulwark's mass.

### Boss (Wishbone)
- Large two-armed brute; the two arms read as distinct, targetable ends even in a crowd; big telegraph poses (arm wind-up, double slam, cross-sweep).

### Weapon and item icons (~24 to 32 px legibility)
- **Relay Blaster:** a ranged blaster silhouette with a small "relay/mark" emitter cue; legible at inventory size.
- **Co-op item icons:** each states its idea in one clear object (Buddy System = two linked figures/knot; Second Wind = a rising breath/feather; Guardian Instinct = a running/shield glyph). Vanilla icon density.

### VFX / particles (friendly vs danger separation is the whole job, pillar 2)
- **Link beam (Conduit):** thin, steady, gently pulsing tether in the owner's identity color; never a laser or chain-attack read.
- **Taunt ring (Anchor):** soft friendly ground ring; area-of-protection, not a hazard.
- **Mend aura / shield (Medic):** soft heal read + a thin decaying shield overlay; clearly not damage.
- **Mark + detonation (Relay Blaster):** small identity-colored mark on an enemy; a distinct non-danger pop on detonation.

## Ready-to-run concept prompts (assemble base + class + subject)
Each prompt = shared base tokens + the class tokens + the subject line. Examples:
- Conduit: "<base> <character tokens> a slim potato character, chest emitter projecting a thin tether, calm supportive stance, single held light tool, front view, game sprite, transparent background".
- Anchor: "<base> <character tokens> a broad heavy potato character with plated shoulders and a big shield, low wide stance, immovable silhouette, front view, game sprite, transparent background".
- Medic: "<base> <character tokens> an upright tidy potato character with a small care satchel, gentle silhouette, front view, game sprite, transparent background (avoid a doctor coat read)".
- Bulwark: "<base> <enemy tokens> a shielded advancing enemy, huge front shield, soft exposed back, clear facing, menacing, game sprite, transparent background".
- Clinger: "<base> <enemy tokens> a small spindly leaping parasite enemy with grabbing limbs, mid-leap pose, game sprite, transparent background".
- Wishbone: "<base> a large two-armed boss brute, two distinct heavy arms as targetable ends, telegraphed wind-up pose, game sprite, transparent background".

## What to do with output (mandatory, per Asset_Pipeline)
Generate several, curate the strongest silhouette, hand-clean to the vanilla grid and palette, run the [[Art_Style_Guide#Review Checklist (every asset)|Review Checklist]], place next to a vanilla peer, and only then consider it a candidate. Approval is Ian's.

## Concept artifacts produced so far (this pipeline)
- `Concepts/silhouettes_01.html` — an SVG silhouette exploration sheet for the archetypes, enemies, boss, a weapon icon, and the VFX friendly/danger separation. Concepts only; inspected via screenshot during authoring. See [[Art_Concepts_Silhouettes_01]].
