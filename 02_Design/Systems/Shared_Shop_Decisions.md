---
tags: [design, system]
type: spec
status: draft
---
# System Spec — Shared-Shop Decisions v1

**Status:** draft (design-ahead; implementation waits on GATE 0 + environment) · **Phase:** 2 · **Owner:** Director

> Transport-agnostic. Online adds only that the shared balance and each locked purchase are host-authoritative reliable state, mirrored to both clients. Shared-screen already shares the purse. Player-facing design is identical.

## Purpose
The shop is where two brains should talk, but vanilla co-op shares the purse silently: each player shops their own split-screen with no view of the other's plan, so the spend tradeoff is invisible until the money is gone. This system surfaces the tradeoff so the shop becomes a negotiation (pillar 1) and a table moment ("do not buy that, I need the reroll", pillar 3). It layers **visibility and light coordination on top of vanilla's shared economy**, never a parallel economy (see [[Brotato_Reference]], the explicit warning).

## Player-facing loop
1. Shop phase (split screen). A **shared balance** reads prominently on both screens, always current.
2. Each player sees the partner's **intent**: the item the partner is hovering, and the buys the partner has already locked this shop, in the partner's reserved identity color.
3. A player can **pin** an item they want ("I am saving for this"). Pinning reserves *intent*, not funds: it tells the partner "leave room for this," it does not lock the money.
4. A live **"together you can still afford"** readout updates as either player buys or pins, so the pair can see when the next purchase would starve a planned buy or a reroll.
5. Leaving the shop keeps vanilla's ready behavior; this system only adds visibility, never a new gate that could soft-lock.

## States and transitions
Per player within the shop: BROWSING -> (PIN set / cleared) and BUY events that debit the shared balance. Pins clear on purchase of that item, on manual unpin, or on leaving the shop. No blocking states: a player can always buy regardless of the partner's pins (a pin is advisory, not a lock), preserving simplicity and avoiding griefing deadlocks.

## UI surfaces (see the dedicated [[Shared_Shop_Surface]] UX spec)
- Shared balance, large and unmissable on both screens.
- Partner intent strip: hovered item + locked buys, identity-colored, framing not occluding.
- Pin markers and the "still affordable together" readout.

## Edge cases
- One player AFK or slow: the other shops normally; nothing waits on a pin.
- Simultaneous buys that would overspend: vanilla's own balance check is the source of truth; the surface just reflects it. We never let the UI authorize a spend the economy would not.
- Reroll costs: counted in the "still affordable together" math so a planned reroll is visible in the tradeoff.
- Boss shop / between waves: identical rules.
- Fail soft: if the intent/pin overlay errors, the vanilla shop still works untouched (the overlay is additive and non-blocking).

## Data / state model
Per-player, never assume player 0: `pinned_item_ref?` and `hovered_item_ref?` per player id, plus a read of the shared balance (owned by vanilla). Nothing here owns money; it observes and advises. Online: pins and hovers are lightweight reliable state mirrored to the partner; the balance and buys stay host-authoritative through vanilla's own path.

## Pillar Test
- [x] **Coordination:** makes the shared-spend tradeoff visible so players plan together.
- [x] **Readability:** shop-phase only, additive framing UI, identity-colored, non-occluding.
- [x] **Story:** "save the money, I need the reroll" negotiations.
- [x] **Seamlessness:** rides vanilla's shared purse and shop UI; adds no foreign economy.
- [x] **Simplicity:** "see what your partner is buying and what you can still afford together."
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Both players see one live shared balance that matches vanilla's actual pool at all times.
- [ ] Partner hovered item and locked buys are visible and correctly identity-colored.
- [ ] Pinning is advisory only: it never blocks the partner from buying and never locks funds.
- [ ] The "still affordable together" readout correctly accounts for pins and reroll cost.
- [ ] Overlay errors fail soft; the vanilla shop remains fully usable (verified in a real 2-player session).

## Implementation notes (for after GATE 0 resolves)
Read the shared balance and shop contents through vanilla signals/getters, never a shadow copy (annotate `# VANILLA-COUPLING:`). Overlay is a pure additive HUD layer on the shop screen; it must degrade to "vanilla shop" if disabled. Iterate players by id for intent state. Do not build until GATE 0 resolves.
