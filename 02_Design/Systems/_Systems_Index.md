---
tags: [design, system, index]
type: index
---
# Systems
Co-op systems. Use [[System_Spec]]. See [[Roadmap]] Phases 1 to 2.

## Specced
- **Revive Loop v1** — [[Revive_System]] · Pillar PASS. Down / rescue / bleed-out loop (Phase 1).
- **Item Trading v1** — [[Item_Trading]] · Pillar PASS. Shop-phase weapon trading between players (Phase 2).
- **Shared-Shop Decisions v1** — [[Shared_Shop_Decisions]] · Pillar PASS. Surfaces the shared-purse spend tradeoff with partner intent + pins (Phase 2).
- **Shared Progression v1 (Team Synergy)** — [[Shared_Progression]] · Pillar PASS. Team-build data layer + named synergy recognition; extends vanilla sharing, no parallel economy (Phase 2).

> Phase 2 core systems are now fully specced (revive, item trading, shared shop, shared progression).

## Design contracts (netcode-facing, engine-first)
- **Movement and Feel (prediction model)** — [[Movement_And_Feel]]. Own potato feels instant at any ping; matches vanilla movement exactly.
- **Host-Authority Contract** — [[Host_Authority_Contract]] (in `08_Reference`). What is authoritative / predicted / reliable / lossy.
