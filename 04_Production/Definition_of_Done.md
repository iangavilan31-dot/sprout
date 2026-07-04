---
tags: [production]
type: standard
status: locked
---
# Definition of Done

A thing is not "done" because it exists. It is done when it clears every gate below. This is the quality ratchet that protects "official-feeling."

## For any feature
- [ ] Passes the [[Design_Pillars#The Pillar Test|Pillar Test]] (still true after implementation, not just on paper)
- [ ] Verified in a **real 2-player run**, not solo-only
- [ ] Fails soft: if it errors, the base game keeps running
- [ ] Co-op state is per-player, no single-player assumptions
- [ ] No vanilla files edited; changes via script extensions / ContentLoader
- [ ] `# VANILLA-COUPLING:` points annotated
- [ ] Passes the [[UX_Readability_Standards#Readability review (every visible feature)|Readability review]] if it is visible
- [ ] Strings pass [[Writing_Tone_Guide]] (including no em dashes)
- [ ] Committed to Git; [[STATE]], [[CURRENT_TASK]], and a [[Session_Log]] entry updated

## For any asset
- [ ] Passes the [[Art_Style_Guide#Review Checklist (every asset)|Art Review Checklist]]
- [ ] Cleaned to grid and re-paletted (not raw generation)
- [ ] Indistinguishable from a vanilla peer to a naive viewer

## For anything touching the Friend Pack
- [ ] Core works identically with the pack disabled
- [ ] No core code references pack code
- [ ] Still obeys clarity and no-em-dash rules

## The gate
Only the Director (or Ian) marks something shipped, after a [[REVIEW_QUEUE]] pass. Self-certifying "done" is not allowed; the review pass is the gate.
