---
tags: [design, ux]
type: spec
status: draft
---
# UX Spec — Trading UI

**Status:** draft (design-ahead) · **Phase:** 2 · **Owner:** Director · Serves [[Item_Trading]] · Bound by [[UX_Readability_Standards]]

## One-sentence pitch
Hand your partner a weapon in the shop without ever fat-fingering it.

## Surfaces
1. **Offer control** on an owned weapon in the shop inventory ("Offer to partner").
2. **Incoming-offer panel** on the receiver: names the giver, shows the exact weapon (icon + stats), in the giver's identity color, with explicit **Accept** and **Decline**.
3. **Swap state:** if the receiver's weapon slots are full, the panel makes the required 1-for-1 swap obvious (pick which weapon goes back) before either side can confirm.
4. **Confirmation:** both sides confirm; nothing transfers on a single tap.
5. **Cancel:** the offerer can withdraw a pending offer; leaving the shop auto-cancels.

## Readability plan (pillar 2)
- Shop phase only (split screen, no wave chaos), so the surface has room to be explicit.
- Identity colors make "who gives what to whom" instant.
- Destructive-by-accident is designed out: explicit two-sided confirm, and the swap path never silently drops a weapon.
- The panel frames the shop, never covers the items being shopped.

## Pillar Test
- [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**

## Acceptance criteria (testable in a 2-player run)
- [ ] Giver, receiver, and exact weapon(s) are unambiguous and identity-colored.
- [ ] Full-inventory forces a clear swap; no weapon is ever lost.
- [ ] No transfer happens without both-sides confirm; cancel and shop-exit clear pending offers.
- [ ] Matches vanilla shop UI grammar (naive-viewer check).

## Implementation notes
HUD/interaction layer over [[Item_Trading]] (host-authoritative transfer online; per-player inventories keyed by id). Fail soft: a UI error leaves both inventories untouched.
