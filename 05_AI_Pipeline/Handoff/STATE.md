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
**GATE 0 netcode spike is specced ([[CURRENT_TASK]]) and partially scaffolded.** Done without a running game: the mod-slug rename (now `IanGavilan-Sprout`) and the engine-level netcode layers `net/protocol.gd` + `net/interp_buffer.gd` (pure logic, no Brotato coupling). NOT done, and blocked on the dev environment + a two-machine human test: the GodotSteam `transport.gd`, the Brotato `host_authority.gd` hooks (need the decompile), the `spike_harness.gd`, and the RUN that judges PASS/KILL. No content may be built until this gate resolves (PASS advances to Phase 1; KILL falls back to shared-screen). Co-op target is true online netcode per ADR-005.

**Next actor:** an Engineer session in `creative\sprout` with Godot 3.5 + Brotato decompile + ModLoader + GodotSteam. Boot from [[CURRENT_TASK]]; `mod/IanGavilan-Sprout/net/README.md` lists exactly what is done vs the remaining seams.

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
