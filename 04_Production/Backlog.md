---
tags: [production]
type: plan
status: living
---
# Backlog

The ordered queue of work. Top item is next. Nothing enters here until it passes the [[Design_Pillars#The Pillar Test|Pillar Test]]; unproven ideas live in [[99_Attic]] or the Icebox below.

> [!note] During Phase 0 the backlog is intentionally near-empty. Phase 1 scoping fills it.

## Ready (passed Pillar Test, specced)
1. **Revive loop v1** — specced + Pillar Test PASS: [[Revive_System]] (`02_Design/Systems/Revive_System.md`). Transport-agnostic design; implementation waits on GATE 0 resolving.
2. **Conduit (support archetype) v1** — specced + Pillar Test PASS: [[Conduit_Support]] (`02_Design/Archetypes/Conduit_Support.md`). Offensive stats flow down a Link into the partner; weak solo. Transport-agnostic; implementation waits on GATE 0.
3. **Bulwark (co-op-exclusive enemy) v1** — specced + Pillar Test PASS: [[Bulwark_Flanker]] (`02_Design/Content/Bulwark_Flanker.md`). Always faces the nearest potato; two players pincer its exposed back. Transport-agnostic; implementation waits on GATE 0.
4. **Item Trading v1** — specced + Pillar Test PASS: [[Item_Trading]] (`02_Design/Systems/Item_Trading.md`). Shop-phase weapon trading between players. Transport-agnostic; implementation waits on GATE 0.
5. **Shared-Shop Decisions v1** — specced + Pillar Test PASS: [[Shared_Shop_Decisions]] (`02_Design/Systems/Shared_Shop_Decisions.md`). Surfaces the shared-purse spend tradeoff (partner intent + pins). Transport-agnostic; implementation waits on GATE 0.
6. **Shared Progression v1 (Team Synergy)** — specced + Pillar Test PASS: [[Shared_Progression]] (`02_Design/Systems/Shared_Progression.md`). Team-build data layer + synergy recognition. Transport-agnostic; implementation waits on GATE 0.

> [!note] Phase 1 vertical-slice DESIGN is now complete: revive + one support archetype + one co-op enemy are all specced and PASS. Implementation of all three is gated on GATE 0 (the netcode RUN). The three specs teach each other (Conduit baits, partner flanks the Bulwark, greed feeds a revive).

## Next up (design-ahead track, Phase 2 to 4, to be specced)
Per the `/build` goal, keep designing ahead of the blocked netcode RUN. Depth-first, one polished spec at a time:
1. **Host-authority contract** doc (design contract: authoritative vs predicted vs reliable vs lossy).
3. **Movement and feel / prediction model** doc (own potato feels instant).
4. Tank and Healer archetypes (Phase 3).
5. Combo weapons, co-op items (Phase 3).
6. Cooperative boss(es) with two-target mechanics (Phase 4).
7. UX surfaces: revive prompt, trading UI, shared-shop surface, combined build readout (as their systems land).
8. Pure-logic netcode extensions in `net/` (schema, interpolation, reconciliation math, quantization) building on `protocol.gd` + `interp_buffer.gd`.
9. Art: Asset Pipeline prompt sheets + concepts + per-class style tokens (concepts only, approval waits for Ian).

## Icebox (ideas, not yet tested against pillars)
- Combo weapons (weapons with a paired bonus)
- Item trading UI
- Shared-shop voting/decision surface
- Tank archetype with a taunt/soak role
- Healing as a build axis
- Cooperative boss with two-target mechanics
- Co-op danger dial / difficulty modifiers (stretch)

## How an item moves
Icebox -> (pass Pillar Test + write spec) -> Ready -> (promote to [[CURRENT_TASK]]) -> built -> [[REVIEW_QUEUE]] -> shipped in [[STATE]].
