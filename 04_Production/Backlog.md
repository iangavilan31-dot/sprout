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

## Next up (Phase 1 candidates, to be specced)
1. First support archetype — one kit that only makes sense with a partner.
2. First co-op-exclusive enemy — forces the pair to coordinate.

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
