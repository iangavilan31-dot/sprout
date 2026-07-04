---
tags: [standards, art]
type: standard
status: living
---
# Art Style Guide

> [!important] Pillar 4 (Invisible seams) lives or dies here. Every asset ships only after passing the Review Checklist at the bottom.

## The target
A player cannot tell our pixel art from Blobfish's. That is the entire bar. When unsure, put our asset next to a vanilla asset of the same class and ask a person who has never seen it to point out the mod one. If they can, it fails.

## Brotato's visual language (observe before creating)
Before authoring any art, pull real vanilla references into `08_Reference` and study them. Brotato's look is defined by:
- **Chunky, low-resolution sprites** with clean silhouettes readable at a glance.
- **Bold, saturated-but-controlled color**, flat-ish shading with limited ramps, not painterly.
- **Thick readable outlines** on characters, items, and enemies.
- **High contrast against the arena** so entities pop in a crowd (this is a readability requirement, see pillar 2).
- **Simple, punchy animation** (few frames, strong poses) rather than smooth interpolation.
- **Icon clarity at ~24 to 32 px**: an item icon must be identifiable at inventory size, not just when zoomed.

> [!todo] Fill [[Brotato_Reference]] with exact numbers (native sprite sizes, icon grid dimensions, palette samples) pulled from decompiled vanilla assets before Phase 1 art begins. Do not guess these; measure them.

## Rules
1. **Match the native resolution and grid.** New sprites use the same pixel density as the vanilla class they join. No mixed resolutions on screen.
2. **Palette discipline.** Sample colors from vanilla. Do not introduce hues, gradients, or saturation levels that vanilla never uses. Maintain a project palette file.
3. **Silhouette first.** Every enemy and item must be recognizable by silhouette alone before color.
4. **Readability budget.** Co-op adds a second player's effects; new art must not add visual noise. Support and healing effects must be visually distinct from enemy attacks (pillar 2).
5. **Consistent light.** Match vanilla's implied light direction and shading depth. No new rendering tricks.
6. **Animation economy.** Match vanilla frame counts and timing feel. Readable poses over smoothness.

## Player-color coding for co-op
Two players must be instantly distinguishable at all times.
- Establish a fixed **P1 / P2 accent color** used consistently across cursors, revive prompts, ownership highlights, and support effects.
- Never use the P1/P2 accent colors for enemy or hazard telegraphs. Danger has its own reserved language.
- Document the exact accent hex values here once chosen, and treat them as reserved.

## The AI image workflow (OpenAI image API)
Generated images are **concepts and raw material, never final ship assets by default.** The pipeline:
1. Author a prompt using the template in [[Asset_Request]] and the style tokens in this guide.
2. Generate concepts. Treat them as sketches.
3. A human (or the Art Director role) selects and **hand-cleans to the grid**: fix palette, redraw to native resolution, fix outlines, align to pixel grid. Raw AI output almost never lands on-grid or on-palette.
4. Run the Review Checklist.
5. Only then does it enter `res://mods-unpacked/.../assets`.

See [[Asset_Pipeline]] for the full generate-review-integrate loop and prompt scaffolding.

> [!warning] Raw generative output is the single biggest risk to pillar 4. Unedited AI pixel art reads as "AI-generated" instantly: wrong resolution, muddy palette, soft edges, inconsistent light. The clean-up-to-grid step is mandatory, not optional.

## Review Checklist (every asset)
- [ ] Same pixel density as its vanilla class
- [ ] Colors sampled from the vanilla-derived palette only
- [ ] Readable silhouette at gameplay scale
- [ ] Icon legible at inventory size (~24 to 32 px)
- [ ] Outline weight matches vanilla
- [ ] Light direction and shading depth match vanilla
- [ ] Distinct from enemy/hazard telegraphs (if a support/heal effect)
- [ ] Placed next to a vanilla peer, a naive viewer cannot pick the mod asset
- [ ] Animation frame count and timing feel native

Failing any box sends the asset back, not forward.
