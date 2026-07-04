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
7. **Host-Authority Contract** — written: [[Host_Authority_Contract]] (`08_Reference/Host_Authority_Contract.md`). Authority/reliable/lossy rulebook; matches the `net/` spike code. Ratified only by the GATE 0 RUN.
8. **Movement and Feel (prediction model)** — written: [[Movement_And_Feel]] (`02_Design/Systems/Movement_And_Feel.md`). Own potato feels instant at any ping; matches vanilla movement. Ratified only by the GATE 0 RUN.
9. **Anchor (tank archetype) v1** — specced + Pillar Test PASS: [[Anchor_Tank]] (`02_Design/Archetypes/Anchor_Tank.md`). Taunt + Guard damage-redirect for the partner. Transport-agnostic; implementation waits on GATE 0.
10. **Medic (healer archetype) v1** — specced + Pillar Test PASS: [[Medic_Healer]] (`02_Design/Archetypes/Medic_Healer.md`). Strong partner heal, overheal-to-shield. Transport-agnostic; implementation waits on GATE 0.
11. **Relay Blaster (combo weapon) v1** — specced + Pillar Test PASS: [[Weapon_Relay_Blaster]] (`02_Design/Content/Weapon_Relay_Blaster.md`). You mark, partner detonates; defines the combo-weapon pattern. Transport-agnostic; implementation waits on GATE 0.
12. **Co-op Items Set 1** — specced + Pillar Test PASS: [[Coop_Items_Set_1]] (`02_Design/Content/Coop_Items_Set_1.md`). Buddy System, Second Wind, Guardian Instinct. Transport-agnostic; implementation waits on GATE 0.
13. **Wishbone (cooperative boss) v1** — specced + Pillar Test PASS: [[Boss_Wishbone]] (`02_Design/Content/Boss_Wishbone.md`). Two-arm linked-strain, crack-both-at-once, Snap-phase climax. Transport-agnostic; implementation waits on GATE 0.
14. **Clinger (co-op enemy) v1** — specced + Pillar Test PASS: [[Clinger_Latcher]] (`02_Design/Content/Clinger_Latcher.md`). Latches one player; only the partner frees them. Transport-agnostic; implementation waits on GATE 0.
15. **Co-op UX surfaces (4)** — specced + Pillar Test PASS: [[Revive_Prompt]], [[Trading_UI]], [[Shared_Shop_Surface]], [[Combined_Build_Readout]] (`02_Design/UX/`). Additive HUD layers, frame not occlude, fail soft to vanilla. Implementation waits on GATE 0.
16. **Pure-logic netcode extensions** — written: `net/reconcile.gd` (nudge-not-snap reconciliation math) and `net/snapshot.gd` (schema + delta compression). Engine-only, reviewable by reasoning, build on `protocol.gd` + `interp_buffer.gd`. Wiring/ratification waits on the GATE 0 RUN.

> [!note] Phase 1 vertical-slice DESIGN is now complete: revive + one support archetype + one co-op enemy are all specced and PASS. Implementation of all three is gated on GATE 0 (the netcode RUN). The three specs teach each other (Conduit baits, partner flanks the Bulwark, greed feeds a revive).

## Next up (design-ahead track, Phase 2 to 4, to be specced)
Per the `/build` goal, keep designing ahead of the blocked netcode RUN. Depth-first, one polished spec at a time:
1. Art: Asset Pipeline prompt sheets + concepts + per-class style tokens (concepts only, approval waits for Ian).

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
