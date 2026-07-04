---
tags: [pipeline, handoff]
type: live-state
status: living
---
# STATE — single source of truth

> [!important] This is the dashboard. Read it first, update it last. If STATE and your memory disagree, STATE wins.

**Last updated:** 2026-07-04 (Phase 0 review with Ian)
**Current phase:** Phase 0 — Foundation (decisions locked; docs need a netcode reconciliation pass)
**Overall health:** 🟡 On track, but online netcode is now the top technical risk

## Phase progress
- [x] Phase 0: Foundation — vault, standards, pipeline established
  - [x] Vault structure and START_HERE
  - [x] Vision, pillars, scope, non-goals
  - [x] Standards (art, code, writing, UX, naming)
  - [x] AI pipeline (roles, protocol, asset pipeline, handoff)
  - [x] Templates
  - [x] Reference (tech, brotato facts, glossary)
  - [x] **Ian's Phase 0 review, decisions locked 2026-07-04** (see [[DECISIONS]]: true online netcode, 2-player center, IanGavilan-Sprout, ship name "Cotato")
- [ ] Phase 1: Vertical slice (see [[Roadmap]])
- [ ] Phase 2: Core systems
- [ ] Phase 3: Content and archetypes
- [ ] Phase 4: Bosses and co-op enemies
- [ ] Phase 5: Polish, friend pack, release

## In flight right now
**GATE 0 netcode spike is fully specced and frozen in [[CURRENT_TASK]]** (2026-07-04). It is NOT built yet. It is blocked on the dev environment and a two-machine human test, which a design/AI session cannot provide (needs Brotato + decompile, Godot 3.5, ModLoader, GodotSteam, and two machines to feel latency). No content may be built until this gate resolves (PASS advances to Phase 1; KILL falls back to shared-screen). The co-op target is true online netcode per ADR-005.

**Next actor:** an Engineer session opened in `creative\sprout` with the Godot/Brotato/GodotSteam environment set up, or Ian. Boot from [[CURRENT_TASK]] and execute the spike top to bottom.

## Next actions
1. **Netcode reconciliation pass** (design task): rewrite [[Tech_Architecture]] with a real networking model (host authority, state sync, latency handling, drop-in/out), add net-authority rules to [[Code_Standards]] (clients request, host validates; never trust a client), and finish correcting [[Scope]] and [[Non_Goals]]. Reference the archived `brotato-coop-expansion` vault, which already sketched host-authoritative ENet netcode.
2. **Netcode spike** BEFORE any content: prove two machines can share one authoritative game state at playable latency in this Godot 3.5 + ModLoader stack. This gates Phase 1.
3. **Rename the mod slug** (ADR-007): `mod/Author-Sprout/` to `mod/IanGavilan-Sprout/`, `manifest.json` namespace `Author` to `IanGavilan`, and fix path references in `mod_main.gd`, `README.md`, `CLAUDE.md`.
4. Populate [[Brotato_Reference]] with measured vanilla numbers (sprite/icon sizes, palette).
5. Define the Phase 1 vertical slice (revive loop + one support archetype + one co-op enemy), now including how each behaves over the network.

## Blockers / open questions
- **Netcode feasibility is the top risk.** Online co-op in a Godot 3.5 ModLoader mod is hard (community "Brotatogether" is a cautionary tale). The spike in action 2 must de-risk it before content work.
- Exact vanilla art measurements not yet captured.

## Metrics (fill as we go)
- Systems shipped: 0
- Content items shipped: 0
- Assets passing review: 0
