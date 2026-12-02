---
tags: [pipeline, art]
type: process
status: living
---
# Asset Pipeline (OpenAI image API)

How a visual asset goes from idea to shipped without breaking pillar 4. Owned by the Art Director role. Enforced by [[Art_Style_Guide]].

## Principle
Generated images are **concepts and raw material.** They are never final ship assets in raw form. The value of AI here is speed of exploration and rough pixels to paint over, not finished art. Unedited generative pixel art reads as AI-made instantly.

## The loop: generate, curate, clean, review, integrate
1. **Brief.** Fill an [[Asset_Request]] from the template: what it is, its vanilla peer, size, palette, silhouette intent, and the readability role (friendly/danger/neutral).
2. **Prompt.** Author the prompt from the style tokens in [[Art_Style_Guide]] plus the brief. Keep a running list of prompt fragments that work in this file (see below).
3. **Generate.** Produce several concepts. Treat them as sketches, not deliverables.
4. **Curate.** Pick the strongest silhouette and read. Reject anything off-tone before investing clean-up time.
5. **Clean to grid (mandatory, human/Art-Director step).** Redraw to native resolution, snap to the pixel grid, re-palette to the vanilla-derived palette, fix outline weight and light direction. This is where "AI output" becomes "Brotato asset."
6. **Review.** Run the [[Art_Style_Guide#Review Checklist (every asset)|Review Checklist]]. Place next to a vanilla peer; a naive viewer must not pick ours.
7. **Integrate.** Only now does it move into `assets/` and get wired via ContentLoader/code.

## Prompt scaffolding (starter, refine as we learn)
Build prompts from stable tokens so output stays consistent:
- Medium: pixel art, low resolution, chunky, flat shading, thick clean outline
- Palette: constrained, saturated but controlled, sampled from Brotato
- Read: strong silhouette, high contrast, readable at small size
- Light: single consistent direction, shallow shading ramp
- Anti-tokens (things to steer away from): smooth gradients, painterly, high detail, anti-aliased edges, drop shadows, 3D render, HD

> [!todo] As real prompts prove out, record the exact working prompt per asset class (item icon, enemy, weapon, particle) here so the pipeline compounds instead of restarting each time.

## What generation is good/bad at
- **Good:** thumbnail concept exploration, silhouette ideation, color mood, quick variants.
- **Bad:** on-grid pixel placement, palette discipline, consistent light, tiny-icon legibility. Assume all of these need hand fixing.

## Consistency safeguards
- Maintain a **palette file** and a **reference sheet** of approved vanilla-adjacent assets in `08_Reference`.
- Every asset class gets a **canonical example** once approved; new assets in that class match the canonical one, not a fresh generation.
- Batch-review assets of the same class together so drift is caught immediately.
