---
tags: [pipeline, handoff]
type: log
status: living
---
# DECISIONS — append-only decision log

Every real choice is recorded here so context is never lost between sessions or machines. Newest at top. Do not delete entries; supersede them with a new one.

> [!important] Entries marked **NEEDS IAN** are provisional defaults the producer chose to keep moving. Confirm or override them at Phase 0 review.

---
### ADR-008: Shipping name is "Cotato"
**Date:** 2026-07-04 (Phase 0 review with Ian) · **Status:** Accepted
The expansion ships as **Cotato** (co-op + potato, on-tone with Brotato's punny voice). "Sprout" becomes a working codename only; folder/repo/id can stay `sprout` until a later cosmetic rename. Resolves D-A.

### ADR-007: Author slug is "IanGavilan"; mod id is IanGavilan-Sprout
**Date:** 2026-07-04 (Phase 0 review with Ian) · **Status:** Accepted (rename pending)
The ModLoader author slug is **IanGavilan**, so the mod id/folder is `IanGavilan-Sprout`. The scaffold's placeholder `Author-Sprout` still needs renaming: folder `mod/Author-Sprout/`, `manifest.json` namespace, and path references in `mod_main.gd`, `README.md`, `CLAUDE.md`. Resolves D-B. Tracked as a task in [[STATE]].

### ADR-006: Player-count design center is 2 (support up to 4)
**Date:** 2026-07-04 (Phase 0 review with Ian) · **Status:** Accepted
We design and tune around a duo; 3 to 4 players supported where it comes for free. Matches pillar 1 ("two brains, one run"). Resolves D-D.

### ADR-005: Co-op target is TRUE ONLINE NETCODE (supersedes ADR-001)
**Date:** 2026-07-04 (Phase 0 review with Ian) · **Status:** Accepted, SUPERSEDES ADR-001
Ian's explicit call: the expansion targets **real online co-op** (host-authoritative networking), not shared-screen only. This overrides ADR-001 and the shared-screen "locked assumption." Consequences, acknowledged by Ian: netcode inside a Godot 3.5 ModLoader mod is a large, higher-risk undertaking (the community "Brotatogether" mod shows how hard it is), and it becomes the project's central technical risk. Shared-screen / Remote Play may remain a fallback, but the design center is online. Resolves D-C. Requires reconciling [[Scope]], [[Non_Goals]], [[Tech_Architecture]], and [[Code_Standards]] (add a network-authority model). The archived `brotato-coop-expansion` vault already sketched a host-authoritative ENet approach and is a useful reference. See [[STATE]].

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
**Date:** foundation · **Status:** SUPERSEDED by ADR-005 (2026-07-04)
Original stance: design for shared-screen only, netcode out of scope. Overridden: Ian explicitly chose true online netcode. Kept here for history. See ADR-005.

---
## Phase 0 decisions — RESOLVED with Ian (2026-07-04)
- **D-A:** Shipping name = **Cotato** (ADR-008). "Sprout" retired to a codename.
- **D-B:** Author slug = **IanGavilan**, mod id `IanGavilan-Sprout` (ADR-007, rename pending).
- **D-C:** Co-op target = **true online netcode** (ADR-005), overriding ADR-001.
- **D-D:** Player-count center = **2**, support up to 4 (ADR-006).

No open NEEDS-IAN items remain. Next: netcode reconciliation pass + mod-folder rename (see [[STATE]]).
