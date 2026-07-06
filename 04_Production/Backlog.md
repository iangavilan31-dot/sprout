---
tags: [production]
type: plan
status: living
---
# Backlog

The ordered queue of work. Top item is next. Nothing enters here until it passes the [[Design_Pillars#The Pillar Test|Pillar Test]]; unproven ideas live in [[99_Attic]] or the Icebox below.

> [!note] During Phase 0 the backlog is intentionally near-empty. Phase 1 scoping fills it.

## Ready (passed Pillar Test, specced)
1. **Revive loop v1** — ⏳ **State-machine LOGIC IMPLEMENTED + verified 2026-07-05**; runtime genuinely game-gated (ADR-016): [[Revive_System]]. `logic/revive_logic.gd`: DOWNED/REVIVING/DEAD_THIS_WAVE/party-wipe machine, wave-band tuning, bleed-out-vs-channel race, wave-end catch-up (14 headless cases). Remaining (do NOT build blind): death-flow interception + downed entity + channel/marker UI + audio + 2p. The live runtime is a thin driver over this verified core.
2. **Conduit (support archetype) v1** — ✅ **Link runtime IMPLEMENTED 2026-07-05** (logic verified headless 14/14, node parse-verified, UNRUN + dormant until the character is registered): [[Conduit_Support]]. `conduit_link.gd` + `logic/link_logic.gd`: reads the Conduit's own Damage%/Attack-Speed%, transfers a share to the nearest partner via `TempStats` (idempotent hand-off/drop). Remaining: register the `CharacterData` (art/2p-gated, do not register a half-character), the Link beam/aura (art), material-trickle (on-kill signal), tuning.
3. **Bulwark (co-op-exclusive enemy) v1** — ⏳ **Pincer VERB logic IMPLEMENTED + verified 2026-07-05** (scene/AI/art gated): [[Bulwark_Flanker]]. `logic/bulwark_logic.gd`: nearest-facing (deterministic), capped short-arc turn, front-arc reduction / exposed-back full-damage geometry. Remaining: enemy `.tscn` + AI extension + art + crowd-legibility test.
4. **Item Trading v1** — specced + Pillar Test PASS: [[Item_Trading]] (`02_Design/Systems/Item_Trading.md`). Shop-phase weapon trading between players. Transport-agnostic; implementation waits on GATE 0.
5. **Shared-Shop Decisions v1** — specced + Pillar Test PASS: [[Shared_Shop_Decisions]] (`02_Design/Systems/Shared_Shop_Decisions.md`). Surfaces the shared-purse spend tradeoff (partner intent + pins). Transport-agnostic; implementation waits on GATE 0.
6. **Shared Progression v1 (Team Synergy)** — ✅ **Data layer + synergy recognition IMPLEMENTED 2026-07-05** (logic verified headless, node parse-verified, read-only): [[Shared_Progression]]. `team_synergy.gd` + `logic/synergy_logic.gd`: per-player build summaries from vanilla reads, data-driven pairwise synergy table (Feed the Muzzle / Life Conduit / Human Shield / Field Medic + No-Kill-Button warning), debounced one-shot cue, read-only API for the readout. Remaining (gated): the [[Combined_Build_Readout]] UI + in-wave glyph that consume it.
7. **Host-Authority Contract** — written: [[Host_Authority_Contract]] (`08_Reference/Host_Authority_Contract.md`). Authority/reliable/lossy rulebook; matches the `net/` spike code. Ratified only by the GATE 0 RUN.
8. **Movement and Feel (prediction model)** — written: [[Movement_And_Feel]] (`02_Design/Systems/Movement_And_Feel.md`). Own potato feels instant at any ping; matches vanilla movement. Ratified only by the GATE 0 RUN.
9. **Anchor (tank archetype) v1** — ⏳ **Guard math IMPLEMENTED + tested 2026-07-05**; redirect runtime + Taunt game-gated (hook vanilla combat flow, need live verify): [[Anchor_Tank]]. `logic/guard_logic.gd` `split_hit` (share + per-hit cap + damage-conserving) is verified headless. Remaining: the `take_damage` redirect override + enemy-targeting Taunt (do NOT build blind — see spec), character, art, tuning.
10. **Medic (healer archetype) v1** — ✅ **Mend heal-over-time core IMPLEMENTED 2026-07-05** (additive, node parse-verified, dormant until registered): [[Medic_Healer]]. `medic_mend.gd` + `logic/mend_logic.gd`: heals the nearest injured partner in range via vanilla `on_healing_effect`, exact fractional-rate accrual. Remaining (game-gated, math tested): overheal-to-shield + weak-self-heal (both touch the damage/heal flow); character, art, tuning.
11. **Relay Blaster (combo weapon) v1** — specced + Pillar Test PASS: [[Weapon_Relay_Blaster]] (`02_Design/Content/Weapon_Relay_Blaster.md`). You mark, partner detonates; defines the combo-weapon pattern. Transport-agnostic; implementation waits on GATE 0.
12. **Co-op Items Set 1** — ✅ **IMPLEMENTED 2026-07-04** (code written + self-reviewed, UNRUN pending 2p run): [[Coop_Items_Set_1]]. Buddy System, Second Wind, Guardian Instinct as real `ItemData` + a display effect + the `CoopItemsSystem` conditional-buff runtime + a player-registration extension, all decompile-accurate. Reads vanilla co-op state directly, so it never actually needed GATE 0. Remaining: verify feel in a real 2-player run + real icons (art-gated).
13. **Wishbone (cooperative boss) v1** — specced + Pillar Test PASS: [[Boss_Wishbone]] (`02_Design/Content/Boss_Wishbone.md`). Two-arm linked-strain, crack-both-at-once, Snap-phase climax. Transport-agnostic; implementation waits on GATE 0.
14. **Clinger (co-op enemy) v1** — ⏳ **Latch VERB logic IMPLEMENTED + verified 2026-07-05** (scene/AI/art + clung UI gated): [[Clinger_Latcher]]. `logic/clinger_logic.gd`: nearest-un-clung targeting, one-per-player, partner-only removal, solo-detach fail-soft. Remaining: enemy `.tscn` + leap AI + drain + clung/partner-prompt UI + art.
15. **Co-op UX surfaces (4)** — specced + Pillar Test PASS: [[Revive_Prompt]], [[Trading_UI]], [[Shared_Shop_Surface]], [[Combined_Build_Readout]] (`02_Design/UX/`). Additive HUD layers, frame not occlude, fail soft to vanilla. Implementation waits on GATE 0.
16. **Pure-logic netcode extensions** — written: `net/reconcile.gd` (nudge-not-snap reconciliation math) and `net/snapshot.gd` (schema + delta compression). Engine-only, reviewable by reasoning, build on `protocol.gd` + `interp_buffer.gd`. Wiring/ratification waits on the GATE 0 RUN.
17. **Art concepts + prompt sheets** — written: [[Art_Prompt_Sheets]] (per-class style tokens + ready-to-run prompts) and [[Art_Concepts_Silhouettes_01]] (`05_AI_Pipeline/Concepts/silhouettes_01.html`, DOM-inspected: silhouette reads + friendly-vs-danger separation confirmed). Concepts only; real palette sampling, clean-to-grid, and Ian approval remain.
18. **Co-op Items Set 2** — ✅ **IMPLEMENTED + headless-verified 2026-07-05** (session 09): [[Coop_Items_Set_2]]. Covering Fire / Kindred / Last Stand as real `ItemData` + pure decisions (`logic/coop_items_logic.gd`) + the generalized per-stat-summing `CoopItemsSystem`. `test_logic.gd` 79/79, `test_runtime/` 18/18. Reads vanilla co-op state directly (no GATE 0 dependency). Remaining: verify feel in a real 2-player run + real icons (art-gated).

> [!important] The `/build` design-ahead track is COMPLETE and **implementation has begun** (2026-07-04). Correcting the earlier framing (developer judgment): a lot did NOT need the running game and is now built: the real vanilla-constant reference ([[Brotato_Reference]]), the real mod skeleton (manifest + `mod_main` + coordinator + registry), **Co-op Items Set 1 end-to-end** (item #12), and headless net/ unit tests. What genuinely needs the game/editor/art/2p is scoped below.

## Next up (implementation) — buildable now vs gated
> [!important] Corrected 2026-07-05 (developer judgment): the earlier claim that "none of the remaining specs are pure-logic like the co-op items" was WRONG. The archetype **signature runtimes that only read/apply vanilla co-op state** (Conduit Link, Medic Mend heal-tick) are the same additive class as the co-op items and have now been built + verified. Only mechanics that **intercept vanilla combat flow** (Anchor Guard/Taunt, Medic shield/self-heal, Revive death-flow) or need scenes/art/2p are truly gated.

**Buildable now (writable + self-reviewable without the running game), in priority order:**
1. ~~**Shared Progression synergy-detection logic**~~ ✅ DONE 2026-07-05 (#6 above).
2. ~~**Co-op Items Set 2**~~ ✅ **DONE 2026-07-05 (session 09):** [[Coop_Items_Set_2]] — Covering Fire (+Dmg/+Range while spread out), Kindred (+Dmg per shared item type), Last Stand (comeback burst while last one up). Real `ItemData` + pure decisions in `logic/coop_items_logic.gd` + a generalized `CoopItemsSystem` that now sums all items per stat before reconciling (so same-stat buffs stack). Verified: `test_logic.gd` **79/79**, `test_runtime/` **18/18** (building the wiring test caught + fixed a real boot-crash parse bug, ADR-019). Remaining: 2p feel + icons (art-gated).
- Pattern for all of the above: `content/systems/logic/*.gd` pure core (headless-tested via `test_logic.gd`) + the runtime node mounted in `sprout.gd`'s `SYSTEMS` list + `content/registry.gd` for any new `ItemData`.
- **The buildable-now runway is now SPENT.** Everything remaining is genuinely gated (scenes, death-flow, combat-flow interception, art, 2p) — see "Genuinely gated" below. Further pure-stat/read-only items are possible but hit diminishing returns (Non_Goals: polish over quantity); do not manufacture more just to keep building — the next real value is the in-game boot.

**Genuinely gated (need the running game, the Godot editor, real art, or a 2-player session to build CORRECTLY, not just to verify):**
1. **GATE 0 netcode RUN** (master gate): two machines + a human. Now de-risked (build on vanilla `CoopService`, ADR-015). See [[CURRENT_TASK]], `net/README.md`, and `net/test_net.gd` (run the logic tests first).
2. **Verify Co-op Items Set 1** in a real 2-player run (feel + TUNE knobs) and add real icons.
3. **Revive System** — new mechanic; needs death-flow interception + downed entity + revive UI + 2p (ADR-016; anchor in [[Revive_System]]).
4. **Archetypes (Conduit/Anchor/Medic)** — CharacterData is data, but the signature Link/Guard/Mend mechanics need partner stat-pipeline extensions + 2p; do not register half-characters.
5. **Relay Blaster / Bulwark / Clinger / Wishbone** — each needs a `.tscn` scene (Godot editor) + real art.
6. **Ship art** — real generative prompts / clean-to-grid / Ian approval (concepts exist).

## Gated work
See the "Genuinely gated" list under "Next up" above. Note: **"Measure vanilla" is DONE** (read from the decompile into [[Brotato_Reference]]: base speed 450, the 14 stat keys, resource schemas, tier/player colors; only visual palette/sprite sampling remains). The old blanket "nothing implements until GATE 0" is superseded (ADR-015): content that reads vanilla co-op state (like the co-op items) is buildable without the netcode RUN.

## Next big track: the Co-op Expansion Brief — BUILDABLE LAYER DONE (session 11, 2026-07-05)
> [!important] [[Coop_Expansion_Brief]] was EXECUTED at the buildable-now layer in session 11. **All 30 (A) features have a tested co-op verb core**, and (B) voice, (C) latency, (D) robustness, (E) UX have their buildable slices built + verified (276 assertions green). Committed in 6 batches; see [[STATE]] "In flight" + the session-11 log.
>
> **Done + verified:** Co-op Items Set 3 (8, four wired) · Characters signature logic (6, Vanguard+Beacon wired) · Enemies/Bosses/Weapons verb logic (16) · voice jitter+gate · version handshake · shared-economy resolver · UX palette · per-tick perf cache.
>
> **Remaining (genuinely gated):** the 16 weapon/enemy/boss `.tscn` scenes + AI + projectiles; real ART for everything (ADR-004 hand-clean, not auto-shipped); the `REGISTER_CHARACTERS` flip + character portraits; the 8 event-driven runtimes (combat/economy/heal hooks, thin drivers over tested logic); the voice Steam wiring; GATE 0. See [[STATE]] "Next actions" for the ordered list. First in-game boot is the top item.

## Icebox (ideas, not yet tested against pillars; several v2 hooks noted in specs)
> Most of the below are now absorbed into and superseded by the 30 features in [[Coop_Expansion_Brief]].
- More combo weapons following the Relay pattern (a melee pair, a shield/support weapon)
- More co-op items (matching-set bonuses, trade-reward items)
- A third co-op enemy (linked healing pair for focus-fire coordination)
- A second cooperative boss with a different two-target verb
- Passive-item trading (v2 of [[Item_Trading]])
- Player-chosen Link / Guard / Mend targets for 3 to 4 players (archetype v2 hooks)
- Co-op danger dial / difficulty modifiers (stretch)

## How an item moves
Icebox -> (pass Pillar Test + write spec) -> Ready -> (promote to [[CURRENT_TASK]]) -> built -> [[REVIEW_QUEUE]] -> shipped in [[STATE]].
