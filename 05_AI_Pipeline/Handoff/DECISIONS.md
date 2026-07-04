---
tags: [pipeline, handoff]
type: log
status: living
---
# DECISIONS — append-only decision log

Every real choice is recorded here so context is never lost between sessions or machines. Newest at top. Do not delete entries; supersede them with a new one.

> [!important] Entries marked **NEEDS IAN** are provisional defaults the producer chose to keep moving. Confirm or override them at Phase 0 review.

---
### ADR-004 — Art production is generate-then-hand-clean, not generate-and-ship
**Date:** foundation · **Status:** Accepted
OpenAI image output is used for concepts and raw pixels only; a mandatory clean-to-grid + re-palette step precedes any asset shipping. Rationale: raw generative pixel art breaks pillar 4. See [[Asset_Pipeline]].

### ADR-003 — Friend Pack is a firewalled, flag-gated optional module
**Date:** foundation · **Status:** Accepted
Core never depends on friend content; the pack is toggled by a single load-time flag and lives in an isolated module. See [[Friend_Pack_Charter]].

### ADR-002 — Tech stack: Godot 3.5 + ModLoader fork, script extensions + ContentLoader
**Date:** foundation · **Status:** Accepted (confirm patch version)
We mod via the Brotato ModLoader fork using script extensions and ContentLoader, never editing vanilla files. Rationale: only update-resilient path. See [[Tech_Architecture]].

### ADR-001 — Co-op target is native local shared-screen; online netcode is a non-goal
**Date:** foundation · **Status:** Accepted — **NEEDS IAN to confirm**
We design for shared-screen co-op (which Remote Play mirrors online for free). True netcode is out of scope. Rationale: netcode in a mod is infeasible/fragile. See [[Scope]] and [[Non_Goals]]. Override only if Ian explicitly wants a netcode project.

---
## Open decisions awaiting Ian (NEEDS IAN)
- **D-A:** Marketing/shipping name (codename "Sprout" is a placeholder).
- **D-B:** Author slug for the mod id (`Author-Sprout`).
- **D-C:** Confirm ADR-001 (shared-screen only).
- **D-D:** Player count design center (default: 2, with 4 supported where free).
