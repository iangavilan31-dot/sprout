---
tags: [pipeline, handoff]
type: live-state
status: living
---
# STATE — single source of truth

> [!important] This is the dashboard. Read it first, update it last. If STATE and your memory disagree, STATE wins.

**Last updated:** 2026-07-04 (session 06, design-ahead `/build` continuous run)
**Current phase:** Phase 0 complete. **The design-ahead track (`/build`) is now COMPLETE**: every environment-independent spec, contract, scaffold, and art concept for Phases 1 to 4 exists and PASSes. The project now waits ONLY on the dev-box gates (the GATE 0 netcode RUN, vanilla measurement, and implementation).
**Overall health:** 🟢 Design fully de-risked and ahead of code. 🟡 The online netcode RUN remains the top technical risk and the single master gate before any implementation.

## Two parallel tracks
- **Implementation track:** BLOCKED on GATE 0 (netcode RUN needs two machines + a human + installed GodotSteam/Brotato decompile). No content code until PASS/KILL. See [[CURRENT_TASK]].
- **Design-ahead track (`/build`):** COMPLETE. Nothing environment-independent remains. The full shippable design of the expansion is written and Pillar-PASS; the [[Backlog]] Ready list (17 items) is the whole thing. Resuming this track requires either the gates resolving or Ian adding scope.

## Phase progress
- [x] Phase 0: Foundation — vault, standards, pipeline established
  - [x] Vault structure and START_HERE
  - [x] Vision, pillars, scope, non-goals
  - [x] Standards (art, code, writing, UX, naming)
  - [x] AI pipeline (roles, protocol, asset pipeline, handoff)
  - [x] Templates
  - [x] Reference (tech, brotato facts, glossary)
  - [x] **Ian's Phase 0 review, decisions locked 2026-07-04** (see [[DECISIONS]]: true online netcode, 2-player center, IanGavilan-Sprout, ship name "Cotato")
- [~] Phase 1: Vertical slice — **DESIGN complete** (revive + Conduit support + Bulwark enemy, all Pillar PASS). Implementation gated on GATE 0.
- [~] Phase 2: Core systems — **DESIGN complete** (item trading, shared-shop decisions, shared progression, all Pillar PASS) + both netcode design contracts (host-authority, movement/feel).
- [~] Phase 3: Content and archetypes — **DESIGN complete** (Anchor tank, Medic healer, Relay Blaster combo weapon, Co-op Items Set 1, all Pillar PASS).
- [~] Phase 4: Bosses and co-op enemies — **DESIGN complete** (Wishbone boss, Clinger enemy, all Pillar PASS).
- [~] Cross-cutting — **DESIGN complete**: 4 UX surfaces, pure-logic `net/` extensions (reconcile + snapshot), art prompt-sheets + inspected concepts.
- [ ] Phase 5: Polish, friend pack, release — after implementation.
- Legend: [~] = designed and Pillar-PASS, implementation gated on GATE 0.

## In flight right now
**Nothing in flight on the design-ahead track: it is COMPLETE.** Session 06 ran the `/build` loop continuously and specced everything that does not need the running game: Phase 2 systems (item trading, shared shop, shared progression), both netcode contracts, all three archetypes (Anchor, Medic + the earlier Conduit), content (Relay Blaster, Co-op Items Set 1), Phase 4 (Wishbone boss, Clinger enemy), the 4 UX surfaces, pure-logic `net/reconcile.gd` + `net/snapshot.gd`, and art prompt-sheets + a DOM-inspected concept sheet. See [[Backlog]] Ready (17 items) and the per-item commits.

**The project now waits only on the dev-box gates** (below). There is no more environment-independent work to pull.

**GATE 0 netcode spike is CODE-COMPLETE for the dummy-arena proof.** Written: `net/transport.gd` (GodotSteam P2P, untested), `net/sync.gd` (host-authoritative sync, game-agnostic via a provider), `net/spike_harness.gd` (STANDALONE 120-enemy dummy arena + bandwidth HUD), on top of `protocol.gd` + `interp_buffer.gd`. The spike now RUNS in a bare Godot 3.5 + GodotSteam project, no Brotato decompile needed for the proof. Run steps: `mod/IanGavilan-Sprout/net/README.md`.

**The ONE remaining GATE 0 step is the RUN:** two machines, a human judging PASS/KILL by feel plus the HUD numbers. This cannot be done from an AI/design session, and the `Steam.*` signatures need verifying against the installed GodotSteam version. No content may be built until PASS (advance to Phase 1) or KILL (fall back to shared-screen). Co-op target is true online netcode per ADR-005.

**Next actor:** Ian, or an Engineer session on a machine with Godot 3.5 + GodotSteam + two Steam clients. Follow net/README.md, run the harness, record PASS/KILL in [[DECISIONS]].

## Next actions (all require the dev box / running game; NOT do-able from a design/AI session)
1. **GATE 0 netcode RUN** (master gate): on a machine with Godot 3.5 + GodotSteam + two Steam clients, follow `net/README.md`, verify the `Steam.*` signatures, run the harness on two machines, judge PASS/KILL by feel + HUD, record in [[DECISIONS]].
2. **On PASS:** rewrite [[Tech_Architecture]] with the proven model (fold in [[Host_Authority_Contract]] + [[Movement_And_Feel]]), add net-authority rules to [[Code_Standards]], write the Brotato provider/`host_authority.gd`, then implement the 17 specced items and verify each in a real 2-player run. **On KILL:** fall back to shared-screen (log the flip, update [[Scope]]/[[Non_Goals]]); every spec is transport-agnostic so nothing is wasted.
3. **Measure vanilla** into [[Brotato_Reference]] (sprite/icon sizes, palette, stat-line grammar, movement constants) to ratify [[Movement_And_Feel]] and make the art real.
4. **Art to ship:** run the real prompts from [[Art_Prompt_Sheets]] / hand-clean to grid / Review Checklist / Ian approval. Concepts exist ([[Art_Concepts_Silhouettes_01]]); no assets yet.

## For Ian (decisions waiting, none blocking design)
- **Provisional names** across all specced content await sign-off (see [[REVIEW_QUEUE]]): Conduit, Anchor, Medic, Bulwark, Clinger, Wishbone, Relay Blaster, and the co-op item names.
- **Em-dash convention:** the hard rule says none, but every template + spec uses one in the `Type — Name` H1 title (established house style). Prose is em-dash-free. Decide project-wide: accept the H1 convention or sweep it out.

## Blockers / open questions
- **Netcode feasibility is the top risk** and the master gate. Online co-op in a Godot 3.5 ModLoader mod is hard (community "Brotatogether" is a cautionary tale). Everything downstream is designed and waiting on the RUN.
- Exact vanilla art measurements and movement constants not yet captured (needs the game).

## Metrics
- Specs completed (design-ahead, Pillar PASS): **17** (revive, item trading, shared shop, shared progression, movement/feel, host-authority contract, Conduit, Anchor, Medic, Relay Blaster, Co-op Items Set 1, Bulwark, Clinger, Wishbone, 4 UX surfaces counted as 1 line, pure-logic net ext, art concepts). See [[Backlog]] Ready.
- Design-ahead track: **COMPLETE** (nothing environment-independent remains).
- Systems/content/assets shipped: 0 (all gated on GATE 0).
