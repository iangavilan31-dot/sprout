---
tags: [pipeline, handoff]
type: live-state
status: living
---
# STATE — single source of truth

> [!important] This is the dashboard. Read it first, update it last. If STATE and your memory disagree, STATE wins.

**Last updated:** 2026-07-04 (session 05, design-ahead `/build` track)
**Current phase:** Phase 0 complete. Running the **design-ahead track** (`/build`): specifying Phases 1 to 4 while the GATE 0 netcode RUN stays blocked on hardware. Phase 1 vertical-slice DESIGN is now fully specced.
**Overall health:** 🟡 On track. Online netcode RUN remains the top technical risk and the implementation gate; design is deliberately running ahead of it so build is fast once the dev box is ready.

## Two parallel tracks
- **Implementation track:** BLOCKED on GATE 0 (netcode RUN needs two machines + a human + installed GodotSteam/Brotato decompile). No content code until PASS/KILL. See [[CURRENT_TASK]].
- **Design-ahead track (`/build`):** UNBLOCKED. Spec Phases 1 to 4 with no game running, so implementation is fast once the gate resolves. This is the active track. A finished spec is real, shippable value.

## Phase progress
- [x] Phase 0: Foundation — vault, standards, pipeline established
  - [x] Vault structure and START_HERE
  - [x] Vision, pillars, scope, non-goals
  - [x] Standards (art, code, writing, UX, naming)
  - [x] AI pipeline (roles, protocol, asset pipeline, handoff)
  - [x] Templates
  - [x] Reference (tech, brotato facts, glossary)
  - [x] **Ian's Phase 0 review, decisions locked 2026-07-04** (see [[DECISIONS]]: true online netcode, 2-player center, IanGavilan-Sprout, ship name "Cotato")
- [~] Phase 1: Vertical slice — **DESIGN complete** (revive + Conduit support + Bulwark enemy all specced, Pillar Test PASS). Implementation gated on GATE 0.
- [ ] Phase 2: Core systems — next on the design-ahead track (item trading, shared shop, shared progression).
- [ ] Phase 3: Content and archetypes (tank, healer, combo weapons, co-op items).
- [ ] Phase 4: Bosses and co-op enemies.
- [ ] Phase 5: Polish, friend pack, release

## In flight right now
**Design-ahead track (active this session):** Phase 1 vertical-slice design is DONE. Written this session: [[Conduit_Support]] (support archetype, Pillar PASS) and [[Bulwark_Flanker]] (co-op enemy, Pillar PASS), joining the earlier [[Revive_System]]. All three are transport-agnostic and gated on GATE 0 for implementation only. Next design-ahead item: Phase 2 systems, starting with **item trading** (see [[Backlog]] "Next up").

**GATE 0 netcode spike is CODE-COMPLETE for the dummy-arena proof.** Written: `net/transport.gd` (GodotSteam P2P, untested), `net/sync.gd` (host-authoritative sync, game-agnostic via a provider), `net/spike_harness.gd` (STANDALONE 120-enemy dummy arena + bandwidth HUD), on top of `protocol.gd` + `interp_buffer.gd`. The spike now RUNS in a bare Godot 3.5 + GodotSteam project, no Brotato decompile needed for the proof. Run steps: `mod/IanGavilan-Sprout/net/README.md`.

**The ONE remaining GATE 0 step is the RUN:** two machines, a human judging PASS/KILL by feel plus the HUD numbers. This cannot be done from an AI/design session, and the `Steam.*` signatures need verifying against the installed GodotSteam version. No content may be built until PASS (advance to Phase 1) or KILL (fall back to shared-screen). Co-op target is true online netcode per ADR-005.

**Next actor:** Ian, or an Engineer session on a machine with Godot 3.5 + GodotSteam + two Steam clients. Follow net/README.md, run the harness, record PASS/KILL in [[DECISIONS]].

## Next actions
**Design-ahead track (unblocked, do these now, depth-first one at a time):**
1. Spec **item trading** (Phase 2 system) using [[System_Spec]]; run the Pillar Test; add to [[Backlog]] Ready on PASS.
2. Spec **shared-shop decisions** (Phase 2) extending vanilla's shared purse (see [[Brotato_Reference]]).
3. Write the **host-authority contract** doc (authoritative vs predicted vs reliable vs lossy) and the **movement/feel prediction model** doc.
4. Continue through Phases 3 to 4 (tank + healer archetypes, combo weapons, co-op items, cooperative bosses), then UX surfaces, then pure-logic `net/` extensions, then art concepts. Full ordered list in [[Backlog]].

**Implementation track (BLOCKED, needs the dev box + two machines + a human):**
5. **Finish the spike in a real environment** (Engineer session, Godot 3.5 + Brotato decompile + ModLoader + GodotSteam): verify `transport.gd` GodotSteam API, write `host_authority.gd` (hook spawner/enemy/player/RNG via script extensions), then RUN on two machines and judge PASS/KILL per [[CURRENT_TASK]].
6. **On PASS:** rewrite [[Tech_Architecture]] with the proven model, add net-authority rules to [[Code_Standards]], start building the specced Phase 1 slice. **On KILL:** fall back to shared-screen (log the flip, update [[Scope]] and [[Non_Goals]]); the specced content is transport-agnostic so nothing is wasted.
7. Populate [[Brotato_Reference]] with measured vanilla numbers (sprite/icon sizes, palette) once the game/decompile is available.

## Blockers / open questions
- **Netcode feasibility is the top risk.** Online co-op in a Godot 3.5 ModLoader mod is hard (community "Brotatogether" is a cautionary tale). The spike in action 2 must de-risk it before content work.
- Exact vanilla art measurements not yet captured.

## Metrics (fill as we go)
- Specs completed (design-ahead, Pillar PASS): 3 (Revive, Conduit support, Bulwark enemy)
- Systems shipped: 0
- Content items shipped: 0
- Assets passing review: 0
