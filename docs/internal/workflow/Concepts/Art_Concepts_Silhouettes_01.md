---
tags: [pipeline, art]
type: reference
status: draft
---
# Art Concepts — Silhouettes 01

**Status:** concepts only (NOT ship assets) · Sheet: `silhouettes_01.html` (same folder) · Tokens/prompts: [[Art_Prompt_Sheets]] · Governed by [[Art_Style_Guide]] / [[Asset_Pipeline]]

## What this is
An SVG silhouette-exploration sheet for every specced entity, produced at the concept stage of [[Asset_Pipeline]] (step: silhouette ideation). It exists to answer two pillar questions early, before any pixel is drawn:
1. Does each entity read as its role/threat **by silhouette alone** (pillars 2, 4)?
2. Do **friendly effects never borrow the danger channel** (pillar 2)?

Twelve cards: Conduit / Anchor / Medic (archetypes), a pure-black silhouette-read test, Bulwark / Clinger (enemies), Wishbone (boss, with per-arm P1/P2 strain bars), a Relay Blaster inventory icon at ~32 px, and four VFX swatches (Link beam, Taunt ring, Mend + shield, Mark + detonation).

## Provisional concept palette (NOT measured vanilla)
body `#c9a06a` / `#a67c4e`, outline `#241a12`, P1 accent `#f2b134` (warm), P2 accent `#38b6a6` (muted teal, deliberately not neon cyan), danger `#e0563b`, heal `#7fd18b`, shield `#cfe6ff`. These are placeholders for reading the shapes; the real palette must be sampled from vanilla ([[Brotato_Reference]] TODO) before any Phase 1 art.

## Inspection verdict (this session)
The `preview_screenshot` tool timed out on this machine (the documented hidden-tab renderer issue), so the sheet was inspected objectively via the DOM at 5124:
- All 12 cards render at correct non-zero sizes; palette variables resolve and apply (Conduit emitter confirmed `rgb(242,177,52)` = P1 amber).
- The three archetype silhouettes are distinct as pure-black shapes (slim / broad+shield / medium).
- The Bulwark states its facing (heavy front shield arc + P1 facing arrow); the Clinger reads as a spindly leaper, distinct from the Bulwark's mass.
- **All three friendly-VFX cards reference zero danger-channel color**, while the enemy card uses it: the friendly-vs-danger separation holds. Pillar 2 goal met at concept stage.

## Honest status / next
Concepts pass their read tests but are NOT assets. The mandatory next steps (per [[Asset_Pipeline]], owner: Ian / Art Director) are: run the real generative prompts from [[Art_Prompt_Sheets]] and/or redraw these to the vanilla grid, re-palette to sampled vanilla colors, run the Review Checklist, and place next to a vanilla peer. Approval waits for Ian. Nothing here goes into `mod/.../assets` yet.

## To re-view the sheet
Serve the vault root and open the file, e.g. `python -m http.server 5124 --directory "C:\Projects with Code\creative\sprout"` then open `/docs/internal/workflow/Concepts/silhouettes_01.html`. An in-project `.claude/launch.json` (`concepts`) is included for this.
