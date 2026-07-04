---
tags: [reference]
type: reference
status: draft
---
# Brotato Reference (facts we build on)

A living cheat-sheet of vanilla facts. **Measure, do not guess** the numbers marked TODO before Phase 1.

## Co-op facts (confirmed)
- Local shared-screen, up to 4 players.
- **Materials and XP are shared** across the team. Economy characters scale in value in co-op.
- Waves are one shared map with a zooming camera; shop/upgrade phase splits the screen.
- Only the host needs to own the game for Remote Play; remote players typically need controllers.

## Design implications of shared economy
- Our shop/trading systems extend an already-shared purse. Do not reinvent shared money; layer decisions on top of it.
- "Shared progression" work should extend vanilla's sharing, e.g. cross-player build visibility and coordination, not a parallel economy.

## Art facts (TODO — measure from vanilla)
- [ ] Native character sprite dimensions
- [ ] Enemy sprite dimensions by class
- [ ] Item/weapon icon grid size (inventory display size)
- [ ] Vanilla palette samples (build a swatch file)
- [ ] Outline weight and shading ramp depth
- [ ] Typical animation frame counts (idle, attack, death)

## Writing facts (TODO — capture from vanilla)
- [ ] Exact stat-line grammar and punctuation
- [ ] Percent vs flat conventions
- [ ] Capitalization of stat names

## Useful sources
- Brotato Wiki (modding + items grid + effects list)
- BrotatoMods GitHub org and the ModLoader wiki
- ContentLoader docs for content registration

> [!note] Keep this file honest. When we confirm a number, replace the TODO with the value and note where it came from.
