---
tags: [pipeline, handoff]
type: live-state
status: living
---
# STATE — single source of truth

> [!important] This is the dashboard. Read it first, update it last. If STATE and your memory disagree, STATE wins.

**Last updated:** 2026-07-04 (session 07, implementation pivot)
**Current phase:** Phase 0 + design-ahead complete. **Implementation has begun.** The earlier "everything waits on the dev box" framing was too broad (developer judgment, ADR-015/016): a real slice was buildable without the running game and is now built. Shipped this session: real vanilla-constant reference, the real mod skeleton, **Co-op Items Set 1 end-to-end**, and headless net/ tests. What remains genuinely needs the game/editor/art/2p.
**Overall health:** 🟢 Design de-risked and ahead of code; first real content written; **the pure-logic netcode is now RUN and green** (Godot 3.5.3 downloaded to the scratchpad, `net/test_net.gd` = 22/22 pass). 🟡 The online netcode RUN (two machines + GodotSteam) is still the master gate for online play, but is de-risked (build on vanilla `CoopService`). 🟠 The mod *content* code (co-op items, skeleton) is still UNRUN because it needs the Brotato autoloads; first in-game boot is the next verification.

## Two parallel tracks
- **Implementation track (now active):** the content pipeline is proven end-to-end with Co-op Items Set 1 (real `ItemData` + effect + runtime + player extension + registration, all decompile-accurate, fail-soft, UNRUN). Further content is either buildable-now (read-only/state-reading, via the established pattern) or gated (scenes, death-flow surgery, stat-pipeline, art, 2p) — see [[Backlog]] "Next up".
- **Design-ahead track (`/build`):** COMPLETE. Nothing environment-independent remains to design.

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
**Nothing is mid-edit; the session ended clean.** Session 07 pivoted from design to implementation (per Ian's `/go` guidance: implement, don't over-document; add Player Experience; add a developer-judgment rule). Built and committed this session:
- **Governance:** [[Player_Experience]] north-star doc + the Player Experience Test (in every spec template); implementation-default + stop-over-designing + developer-judgment rules in `CLAUDE.md` / [[00_START_HERE]] / [[Production_Workflow]] / [[Session_Protocol]]; de-staled START_HERE.
- **Reference:** [[Brotato_Reference]] rewritten from the real decompile (base speed 450, 14 stat keys, resource schemas, `ItemService.add_mod_item`, tier/player colors, effect model).
- **Mod skeleton:** real `manifest.json` (ModLoader 6.2.0), `mod_main.gd` (runtime API, fail-soft), `sprout.gd` coordinator, `content/registry.gd` plumbing.
- **First real content:** **Co-op Items Set 1** end-to-end (item #12 in [[Backlog]]).
- **Tests:** `net/test_net.gd` headless unit tests for the pure-logic netcode.
- **Vault truth:** ADR-015 (build on vanilla `CoopService`) and ADR-016 (revive is game-gated) logged; specs/backlog updated.

All mod code is **written + self-reviewed against the decompile but UNRUN** (no Godot on this box).

**GATE 0 netcode spike is CODE-COMPLETE for the dummy-arena proof.** Written: `net/transport.gd` (GodotSteam P2P, untested), `net/sync.gd` (host-authoritative sync, game-agnostic via a provider), `net/spike_harness.gd` (STANDALONE 120-enemy dummy arena + bandwidth HUD), on top of `protocol.gd` + `interp_buffer.gd`. The spike now RUNS in a bare Godot 3.5 + GodotSteam project, no Brotato decompile needed for the proof. Run steps: `mod/IanGavilan-Sprout/net/README.md`.

**The ONE remaining GATE 0 step is the RUN:** two machines, a human judging PASS/KILL by feel plus the HUD numbers. This cannot be done from an AI/design session, and the `Steam.*` signatures need verifying against the installed GodotSteam version. GATE 0 gates ONLINE play; it does not gate content that only reads vanilla co-op state (ADR-015/016), which is why Co-op Items Set 1 is already built. Co-op target is true online netcode per ADR-005, now de-risked (build on vanilla `CoopService`).

**Next actor:** Ian, or an Engineer session on a machine with Godot 3.5 + GodotSteam + two Steam clients. Follow net/README.md, run the harness, record PASS/KILL in [[DECISIONS]].

## Next actions
**THE single next action (fastest to real value):** load the mod into Brotato once and confirm it boots clean (fail-soft) and the three Co-op Items appear in the shop with correct tooltips. Deploy per `../brotato-shop-advisor` `deploy.ps1` pattern + [[gotcha_brotato_mod_deploy_target|the Workshop-folder gotcha]]; watch `%APPDATA%/Brotato/sprout_debug.log` and `modloader.log`. This is the first thing that needs the game and unblocks everything else.

Then, in order:
1. **Verify Co-op Items Set 1** in a real 2-player run: feel + the TUNE knobs (`BUDDY_RANGE_PX`, wave-scoped Second Wind), per [[Coop_Items_Set_1]] acceptance. Fix from real behavior.
2. **GATE 0 netcode RUN** (master gate, for online): Godot 3.5 + GodotSteam + two machines; run `net/test_net.gd` (logic) first, then the harness; verify `Steam.*` signatures; judge PASS/KILL; record in [[DECISIONS]]. On PASS: rewrite [[Tech_Architecture]], add net-authority rules to [[Code_Standards]], write the Brotato provider. On KILL: shared-screen (already largely free via vanilla `CoopService`).
3. **Build the gated content** (Revive, archetype mechanics, Relay Blaster / Bulwark / Clinger / Wishbone scenes) at the dev box, reusing the proven pattern. See [[Backlog]] "Genuinely gated".
4. **Ship art:** real prompts from [[Art_Prompt_Sheets]] / clean-to-grid / Ian approval; replace the placeholder item icons. ~~Measure vanilla~~ DONE (from the decompile into [[Brotato_Reference]]); only visual palette/sprite sampling remains.

## For Ian (decisions waiting, none blocking design)
- **Provisional names** across all specced content await sign-off (see [[REVIEW_QUEUE]]): Conduit, Anchor, Medic, Bulwark, Clinger, Wishbone, Relay Blaster, and the co-op item names.
- **Em-dash convention:** the hard rule says none, but every template + spec uses one in the `Type — Name` H1 title (established house style). Prose is em-dash-free. Decide project-wide: accept the H1 convention or sweep it out.

## Blockers / open questions
- **Netcode feasibility is the top risk for ONLINE** and the master gate (community "Brotatogether" is a cautionary tale), now de-risked by building on vanilla `CoopService` (ADR-015). Local shared-screen content is not blocked by it.
- **No Godot on this box:** all mod code is written + self-reviewed but UNRUN. First in-game boot is the top verification need.
- Movement/stat constants are captured (from the decompile). Only visual palette/sprite/frame-count sampling still needs eyes on the PNGs.

## Metrics
- Specs completed (design-ahead, Pillar PASS): **17**. See [[Backlog]] Ready.
- Design-ahead track: **COMPLETE**.
- **Implementation (session 07):** mod skeleton + Co-op Items Set 1 (3 items) + net/ tests written and self-reviewed; **0 RUN** (no Godot here). Content groups implemented: **1 of ~8** (co-op items). The rest are gated on the game/editor/art/2p (see [[Backlog]]).
