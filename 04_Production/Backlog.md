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
2. **Conduit (support archetype) v1** — specced + Pillar Test PASS: [[Conduit_Support]] (`02_Design/Archetypes/Conduit_Support.md`). Offensive stats flow down a Link into the partner; weak solo. Transport-agnostic; implementation waits on GATE 0.
3. **Bulwark (co-op-exclusive enemy) v1** — specced + Pillar Test PASS: [[Bulwark_Flanker]] (`02_Design/Content/Bulwark_Flanker.md`). Always faces the nearest potato; two players pincer its exposed back. Transport-agnostic; implementation waits on GATE 0.
4. **Item Trading v1** — specced + Pillar Test PASS: [[Item_Trading]] (`02_Design/Systems/Item_Trading.md`). Shop-phase weapon trading between players. Transport-agnostic; implementation waits on GATE 0.
5. **Shared-Shop Decisions v1** — specced + Pillar Test PASS: [[Shared_Shop_Decisions]] (`02_Design/Systems/Shared_Shop_Decisions.md`). Surfaces the shared-purse spend tradeoff (partner intent + pins). Transport-agnostic; implementation waits on GATE 0.
6. **Shared Progression v1 (Team Synergy)** — specced + Pillar Test PASS: [[Shared_Progression]] (`02_Design/Systems/Shared_Progression.md`). Team-build data layer + synergy recognition. Transport-agnostic; implementation waits on GATE 0.
7. **Host-Authority Contract** — written: [[Host_Authority_Contract]] (`08_Reference/Host_Authority_Contract.md`). Authority/reliable/lossy rulebook; matches the `net/` spike code. Ratified only by the GATE 0 RUN.
8. **Movement and Feel (prediction model)** — written: [[Movement_And_Feel]] (`02_Design/Systems/Movement_And_Feel.md`). Own potato feels instant at any ping; matches vanilla movement. Ratified only by the GATE 0 RUN.
9. **Anchor (tank archetype) v1** — specced + Pillar Test PASS: [[Anchor_Tank]] (`02_Design/Archetypes/Anchor_Tank.md`). Taunt + Guard damage-redirect for the partner. Transport-agnostic; implementation waits on GATE 0.
10. **Medic (healer archetype) v1** — specced + Pillar Test PASS: [[Medic_Healer]] (`02_Design/Archetypes/Medic_Healer.md`). Strong partner heal, overheal-to-shield. Transport-agnostic; implementation waits on GATE 0.
11. **Relay Blaster (combo weapon) v1** — specced + Pillar Test PASS: [[Weapon_Relay_Blaster]] (`02_Design/Content/Weapon_Relay_Blaster.md`). You mark, partner detonates; defines the combo-weapon pattern. Transport-agnostic; implementation waits on GATE 0.
12. **Co-op Items Set 1** — ✅ **IMPLEMENTED 2026-07-04** (code written + self-reviewed, UNRUN pending 2p run): [[Coop_Items_Set_1]]. Buddy System, Second Wind, Guardian Instinct as real `ItemData` + a display effect + the `CoopItemsSystem` conditional-buff runtime + a player-registration extension, all decompile-accurate. Reads vanilla co-op state directly, so it never actually needed GATE 0. Remaining: verify feel in a real 2-player run + real icons (art-gated).
13. **Wishbone (cooperative boss) v1** — specced + Pillar Test PASS: [[Boss_Wishbone]] (`02_Design/Content/Boss_Wishbone.md`). Two-arm linked-strain, crack-both-at-once, Snap-phase climax. Transport-agnostic; implementation waits on GATE 0.
14. **Clinger (co-op enemy) v1** — specced + Pillar Test PASS: [[Clinger_Latcher]] (`02_Design/Content/Clinger_Latcher.md`). Latches one player; only the partner frees them. Transport-agnostic; implementation waits on GATE 0.
15. **Co-op UX surfaces (4)** — specced + Pillar Test PASS: [[Revive_Prompt]], [[Trading_UI]], [[Shared_Shop_Surface]], [[Combined_Build_Readout]] (`02_Design/UX/`). Additive HUD layers, frame not occlude, fail soft to vanilla. Implementation waits on GATE 0.
16. **Pure-logic netcode extensions** — written: `net/reconcile.gd` (nudge-not-snap reconciliation math) and `net/snapshot.gd` (schema + delta compression). Engine-only, reviewable by reasoning, build on `protocol.gd` + `interp_buffer.gd`. Wiring/ratification waits on the GATE 0 RUN.
17. **Art concepts + prompt sheets** — written: [[Art_Prompt_Sheets]] (per-class style tokens + ready-to-run prompts) and [[Art_Concepts_Silhouettes_01]] (`05_AI_Pipeline/Concepts/silhouettes_01.html`, DOM-inspected: silhouette reads + friendly-vs-danger separation confirmed). Concepts only; real palette sampling, clean-to-grid, and Ian approval remain.

> [!important] The `/build` design-ahead track is COMPLETE and **implementation has begun** (2026-07-04). Correcting the earlier framing (developer judgment): a lot did NOT need the running game and is now built: the real vanilla-constant reference ([[Brotato_Reference]]), the real mod skeleton (manifest + `mod_main` + coordinator + registry), **Co-op Items Set 1 end-to-end** (item #12), and headless net/ unit tests. What genuinely needs the game/editor/art/2p is scoped below.

## Next up (implementation) — buildable now vs gated
**Buildable now (writable + self-reviewable without the running game), in priority order:**
- (none of the remaining Ready specs are pure-logic like the co-op items were: the rest need scenes, death-flow surgery, or stat-pipeline extensions best built live — see gated list). If Ian adds a pure-stat or read-only-conditional item/system, it is buildable now via the established pattern (`content/registry.gd` + `CoopItemsSystem`-style runtime).

**Genuinely gated (need the running game, the Godot editor, real art, or a 2-player session to build CORRECTLY, not just to verify):**
1. **GATE 0 netcode RUN** (master gate): two machines + a human. Now de-risked (build on vanilla `CoopService`, ADR-015). See [[CURRENT_TASK]], `net/README.md`, and `net/test_net.gd` (run the logic tests first).
2. **Verify Co-op Items Set 1** in a real 2-player run (feel + TUNE knobs) and add real icons.
3. **Revive System** — new mechanic; needs death-flow interception + downed entity + revive UI + 2p (ADR-016; anchor in [[Revive_System]]).
4. **Archetypes (Conduit/Anchor/Medic)** — CharacterData is data, but the signature Link/Guard/Mend mechanics need partner stat-pipeline extensions + 2p; do not register half-characters.
5. **Relay Blaster / Bulwark / Clinger / Wishbone** — each needs a `.tscn` scene (Godot editor) + real art.
6. **Ship art** — real generative prompts / clean-to-grid / Ian approval (concepts exist).

## Gated work
See the "Genuinely gated" list under "Next up" above. Note: **"Measure vanilla" is DONE** (read from the decompile into [[Brotato_Reference]]: base speed 450, the 14 stat keys, resource schemas, tier/player colors; only visual palette/sprite sampling remains). The old blanket "nothing implements until GATE 0" is superseded (ADR-015): content that reads vanilla co-op state (like the co-op items) is buildable without the netcode RUN.

## Icebox (ideas, not yet tested against pillars; several v2 hooks noted in specs)
- More combo weapons following the Relay pattern (a melee pair, a shield/support weapon)
- More co-op items (matching-set bonuses, trade-reward items)
- A third co-op enemy (linked healing pair for focus-fire coordination)
- A second cooperative boss with a different two-target verb
- Passive-item trading (v2 of [[Item_Trading]])
- Player-chosen Link / Guard / Mend targets for 3 to 4 players (archetype v2 hooks)
- Co-op danger dial / difficulty modifiers (stretch)

## How an item moves
Icebox -> (pass Pillar Test + write spec) -> Ready -> (promote to [[CURRENT_TASK]]) -> built -> [[REVIEW_QUEUE]] -> shipped in [[STATE]].
