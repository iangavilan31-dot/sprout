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
**GATE 0 netcode spike is CODE-COMPLETE for the dummy-arena proof.** Written: `net/transport.gd` (GodotSteam P2P, untested), `net/sync.gd` (host-authoritative sync, game-agnostic via a provider), `net/spike_harness.gd` (STANDALONE 120-enemy dummy arena + bandwidth HUD), on top of `protocol.gd` + `interp_buffer.gd`. The spike now RUNS in a bare Godot 3.5 + GodotSteam project, no Brotato decompile needed for the proof. Run steps: `mod/IanGavilan-Sprout/net/README.md`.

**The ONE remaining GATE 0 step is the RUN:** two machines, a human judging PASS/KILL by feel plus the HUD numbers. This cannot be done from an AI/design session, and the `Steam.*` signatures need verifying against the installed GodotSteam version. No content may be built until PASS (advance to Phase 1) or KILL (fall back to shared-screen). Co-op target is true online netcode per ADR-005.

**Next actor:** Ian, or an Engineer session on a machine with Godot 3.5 + GodotSteam + two Steam clients. Follow net/README.md, run the harness, record PASS/KILL in [[DECISIONS]].

## Next actions
1. **Finish the spike in a real environment** (Engineer session, Godot 3.5 + Brotato decompile + ModLoader + GodotSteam): write `transport.gd` (verify GodotSteam API), `host_authority.gd` (hook spawner/enemy/player/RNG via script extensions), `spike_harness.gd` (100+ dummy enemies + bandwidth/RTT readout), then RUN on two machines and judge PASS/KILL per [[CURRENT_TASK]].
2. **On PASS:** rewrite [[Tech_Architecture]] with the proven model, add net-authority rules to [[Code_Standards]], advance to Phase 1. **On KILL:** fall back to shared-screen (log the flip, update [[Scope]] and [[Non_Goals]]), advance to Phase 1. Either way content starts after this.
3. Populate [[Brotato_Reference]] with measured vanilla numbers (sprite/icon sizes, palette).
4. Define the Phase 1 vertical slice (revive loop + one support archetype + one co-op enemy), including its networked behavior.

## Blockers / open questions
- **Netcode feasibility is the top risk.** Online co-op in a Godot 3.5 ModLoader mod is hard (community "Brotatogether" is a cautionary tale). The spike in action 2 must de-risk it before content work.
- Exact vanilla art measurements not yet captured.

## Metrics (fill as we go)
- Systems shipped: 0
- Content items shipped: 0
- Assets passing review: 0
