---
tags: [design, ux]
type: spec
status: draft
---
# UX Spec — Revive Prompt and Down State

**Status:** draft (design-ahead) · **Phase:** 1 · **Owner:** Director · Serves [[Revive_System]] · Bound by [[UX_Readability_Standards]]

## One-sentence pitch
The moment a partner goes down, you know instantly, where they are, and how long you have.

## Surfaces
1. **Downed marker + bleed-out ring** on the downed player, in that player's identity color, unmistakably "friendly in trouble," never a hazard read. The ring depletes with the bleed-out timer so the risk is visible at a glance.
2. **Screen-edge arrow** pointing to a downed teammate who is off screen (critical in a crowd; highest draw priority).
3. **Revive channel bar** above the reviver while channeling, with a matching fill mirrored on the downed player so both see progress.
4. **"Revive me" ping** auto-fires when a player goes down (audio + visual twin).
5. **Bleed-out warning** in the last few seconds (distinct cue, audio + visual twin).

## Readability plan (pillar 2)
- The downed/bleed-out visuals use the reserved friendly/identity language, never danger colors, so a down never reads as an enemy attack.
- Draw priority: the downed marker, off-screen arrow, and channel bar render **above the swarm**; they are the definition of "critical prompt renders above everything."
- Colorblind safety: down state is carried by shape (ring + arrow + icon) and position, not color alone.
- Degrades gracefully: if both players are near-downed and effects pile up, the bleed-out ring and arrow are the last things to dim.

## Pillar Test
- [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**

## Acceptance criteria (testable in a 2-player run)
- [ ] A down is noticed within a second even off-screen and in a 100+ enemy wave.
- [ ] Bleed-out ring accurately reflects remaining time; channel bar shows progress on both ends.
- [ ] Every cue has a twinned audio + visual; nothing relies on color alone.
- [ ] Prompts never occlude the center play space; they frame it.

## Implementation notes
Pure HUD layer over the [[Revive_System]] state (per-player, never assume player 0). Fail soft: if the prompt errors, the underlying revive still works. Online: reads host-authoritative down/channel state; the HUD is cosmetic.
