---
tags: [design, system]
type: spec
status: draft
---
# System Spec — Item Trading v1

**Status:** draft (design-ahead; implementation waits on GATE 0 + environment) · **Phase:** 2 · **Owner:** Director

> Transport-agnostic. Online adds only that a transfer is a host-authoritative reliable event (the host owns both inventories and applies the swap atomically). Shared-screen needs none of that. Player-facing design is identical.

## Purpose
Let players move power to whoever uses it best. Handing your melee partner the melee weapon that is wasted in your ranged build is the purest coordination act (pillar 1) and a retold moment ("take my railgun, you will do more with it", pillar 3). Extends vanilla's already-shared purse (see [[Brotato_Reference]]) with shared *gear*, not a parallel economy.

## Scope decision (v1 trades WEAPONS, not passive items)
Weapons are discrete, equippable, visible, and scale with the holder's build, so swapping them is intuitive and readable. Passive items apply permanent stacked stats and unstacking them mid-run invites exploits and recalculation bugs (pillar 4/5 risk). v1 trades weapons only. Passive-item trading is logged as an Icebox v2 idea, not built.

## Player-facing loop
1. **Shop phase only** (the screen is already split; no wave chaos, per [[UX_Readability_Standards]]). Trading is disabled during waves.
2. A player selects an owned weapon and picks **Offer to partner**.
3. The partner sees a clear **incoming offer** and either **Accept** or **Decline**. Both actions are explicit (hard to fat-finger).
4. On Accept, ownership transfers. If the receiver has no free weapon slot, the flow becomes a **1-for-1 swap**: the receiver picks which weapon to send back, and both confirm before the atomic swap.
5. Transfers are **free** (the economy is already shared; charging would be busywork).

## States and transitions
IDLE -> OFFER_PENDING (offerer proposed) -> (ACCEPTED -> transfer/swap -> IDLE) or (DECLINED -> IDLE) or (CANCELLED by offerer -> IDLE). Only one pending offer per player at a time. Leaving the shop phase auto-cancels any pending offer.

## UI surfaces (see the dedicated [[Trading_UI]] spec)
- An offer panel that names giver, receiver, and the exact weapon(s), in each player's reserved identity color.
- Explicit Accept / Decline / Cancel, no accidental single-tap transfer.
- Free-slot vs swap state is obvious before confirm.

## Edge cases
- Receiver inventory full: forced into the 1-for-1 swap path (never silently drops a weapon).
- Both players offer at once: each sees the other's offer independently; resolving one clears the stale state.
- Weapon tier/level: transfers at its current level intact (no reset).
- Trade during a boss shop or between waves: same rules; still shop-phase gated.
- Fail soft: if a transfer errors, neither inventory is mutated (atomic), and the offer clears rather than duplicating or destroying a weapon.

## Data / state model
Per-player, never assume player 0: each player owns a `weapons[]` inventory keyed by player id. A trade is `{ from_id, to_id, give_weapon_ref, return_weapon_ref? }`. Online: validated and applied on the host as one reliable ordered message; clients render the result from the confirmed state, never mutate locally first. Idempotent: a re-delivered confirm never double-transfers.

## Pillar Test
- [x] **Coordination:** the whole point is redistributing gear to the right build.
- [x] **Readability:** shop-phase only, dedicated confirmable UI, identity-colored.
- [x] **Story:** "take my weapon" is a table moment.
- [x] **Seamlessness:** must match vanilla shop UI grammar exactly; weapon swapping is intuitive.
- [x] **Simplicity:** "in the shop, hand your partner a weapon." One sentence.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] A weapon can be offered, accepted, and transfers with its level intact; decline leaves both inventories untouched.
- [ ] Full receiver inventory forces a clear 1-for-1 swap; no weapon is ever lost.
- [ ] Trading is impossible during waves and auto-cancels on leaving the shop.
- [ ] Both-sides confirmation prevents accidental transfers (verified in a real 2-player session, not P1 only).
- [ ] A transfer error fails soft and atomic (no dupe, no loss).

## Implementation notes (for after GATE 0 resolves)
Hook the shop UI via a script extension to add the Offer control (annotate `# VANILLA-COUPLING:` / `# CO-OP:`); do not edit vanilla shop files. Inventory transfer iterates players by id. Online: the swap is a single host-validated reliable event; clients never own the truth of an inventory. Do not build until GATE 0 resolves.
