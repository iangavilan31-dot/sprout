---
tags: [design, ux]
type: spec
status: draft
---
# UX Spec — Shared-Shop Surface

**Status:** draft (design-ahead) · **Phase:** 2 · **Owner:** Director · Serves [[Shared_Shop_Decisions]] · Bound by [[UX_Readability_Standards]]

## One-sentence pitch
See what your partner is buying and what you can still afford together, without a wall of text.

## Surfaces
1. **Shared balance** rendered large and unmistakable on both split screens, always current with vanilla's real pool.
2. **Partner intent strip:** the item the partner is hovering plus their locked buys this shop, in the partner's identity color.
3. **Pin markers:** items a player has pinned ("saving for this"), advisory only.
4. **"Still affordable together" readout:** updates live as either player buys or pins, and counts reroll cost, so the spend tradeoff is visible before it is made.

## Readability plan (pillar 2)
- Additive overlay on the vanilla shop; it frames, never occludes the items.
- Identity colors separate the two players' intent at a glance.
- Non-blocking: pins and intent never gate a purchase, so nothing can deadlock; the surface only informs.
- Degrades to "plain vanilla shop" if disabled or erroring.

## Pillar Test
- [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**

## Acceptance criteria (testable in a 2-player run)
- [ ] One live shared balance matches vanilla's real pool at all times on both screens.
- [ ] Partner hover + locked buys are visible and correctly identity-colored.
- [ ] "Still affordable together" correctly accounts for pins and reroll cost.
- [ ] Overlay never blocks a buy and fails soft to the vanilla shop.

## Implementation notes
Reads the shared balance/shop through vanilla getters/signals, never a shadow copy ([[Shared_Shop_Decisions]] data model). Per-player intent keyed by id.
