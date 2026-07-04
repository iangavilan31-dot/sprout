---
tags: [design, content]
type: spec
status: draft
---
# Weapon Spec — Relay Blaster (combo weapon)

**Status:** draft (design-ahead; implementation waits on GATE 0 + environment) · **id:** `sprout_wpn_relay_blaster` · **Tier/Class:** ranged, mid tier

> Transport-agnostic. Online adds only that marks and mark-detonations are host-authoritative (the host owns whether a mark exists and resolves the detonation). Player-facing design is identical.

## The "combo weapon" pattern (this spec defines it for the family)
A **combo weapon** is a normal, fair weapon on its own that gains a **paired bonus** when a partner participates. The rule for every combo weapon we ship: it must be a reasonable pick solo (never a dead weapon without a partner), and the paired bonus must require a partner's *action*, not just their presence, so it serves pillar 1 (coordination) not mere co-presence. Relay Blaster is the first exemplar; future combo weapons ([[_Content_Index]]) follow this contract.

## Concept (one line)
A blaster whose hits **mark** enemies; a partner's hit on a marked enemy **detonates** the mark for bonus damage, so you tag and your partner pops.

## Combo behavior
- Every Relay Blaster hit applies a short-lived **mark** to the enemy (small, identity-colored).
- When your **partner's** weapon damages a marked enemy, the mark **detonates**: bonus burst damage, and the mark is consumed. This is the paired bonus, and it needs the partner to actually shoot the marked target (an action, not presence).
- Solo fairness: with no partner, the mark self-detonates on a short timer for a **small** bonus, so the weapon is a fair-but-modest solo pick and a strong duo pick. The gap between the two is the coordination reward.
- Double-Relay stacking: if both players run Relay Blasters, each player's hits detonate the other's marks, creating satisfying back-and-forth chains. Cap chain detonations per enemy per short window so it cannot runaway (balance + readability).

## Stats (starting values, mirror vanilla stat grammar)
- Damage: moderate (baseline blaster)
- Detonation bonus: +6 damage on a partner-triggered pop (scales with a stat, e.g. Range or Damage, TBD from vanilla grammar)
- Attack Speed: moderate
- Range: medium
- Crit Chance: low
Numbers are placeholders pending measured vanilla weapon grammar ([[Brotato_Reference]]).

## Tooltip string (function first, one wink max, no em dashes)
"Hits mark enemies. Your partner's hit on a marked enemy detonates it for bonus damage. Alone, marks fizzle on their own."
(One straight, clear string. The name carries any charm; the tooltip stays honest per [[Writing_Tone_Guide]].)

## Readability (pillar 2)
- **Mark:** a small, clear icon on the enemy in the marking player's identity color. Capped visibility so a crowd of marks never becomes noise (only the nearest/most-recent marks render prominently; the rest are minimal).
- **Detonation:** a distinct short pop, visually different from a normal hit and from any enemy telegraph. Never danger-colored.
- Flag: mark clutter at 100+ enemies is the build-time readability risk to verify; the cap above is the mitigation, not a guarantee.

## Art brief (silhouette-first, concepts only)
Fill an [[Asset_Request]]; follow [[Asset_Pipeline]]. A ranged blaster silhouette that reads as vanilla-class at inventory icon size (~24 to 32 px). The mark and detonation are particle/VFX briefs, friendly-coded, distinct from danger. Concepts only; no ship claim until Ian approves.

## Pillar Test
- [x] **Coordination:** the payoff needs your partner to shoot your marks; pure tag-and-pop teamwork.
- [x] **Readability:** marks capped and identity-colored, detonation distinct; crowd clutter flagged as the risk to test.
- [x] **Story:** chain pops and "tag it, I'll blow it" callouts.
- [x] **Seamlessness:** mark-detonate is a genre staple; icon and stat grammar must match vanilla weapons exactly.
- [x] **Simplicity:** "you tag, your partner pops." One sentence.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] A partner's hit on a marked enemy detonates for the bonus; solo the mark self-detonates for a smaller bonus.
- [ ] Double-Relay chains work and are capped so they cannot runaway.
- [ ] Marks read clearly and stay legible (capped) with 100+ enemies; detonation never reads as danger.
- [ ] Icon is legible at inventory size and reads as a vanilla weapon (naive-viewer check).
- [ ] Mark/detonation state is host-authoritative and per-player (verified in a real 2-player session).

## Implementation notes (for after GATE 0 resolves)
Add via ContentLoader. Marks are a per-enemy timed tag with an owner id; detonation checks "damage source is a different player than the mark owner" (iterate players, never assume 0). Host-authoritative online: the host owns marks and resolves detonations, then sends a reliable pop event. Do not build until GATE 0 resolves.
