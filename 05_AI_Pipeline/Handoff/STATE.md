---
tags: [pipeline, handoff]
type: live-state
status: living
---
# STATE — single source of truth

> [!important] This is the dashboard. Read it first, update it last. If STATE and your memory disagree, STATE wins.

**Last updated:** 2026-07-05 (session 10, Co-op Expansion Brief — the big autonomous run)
**Current phase:** Phase 0 + design-ahead complete. **Implementation is deep.** **Session 10 executed the [[Coop_Expansion_Brief]] end-to-end at the buildable-now layer:** all 30 new features have their transport-agnostic co-op verb cores built + headless-tested, plus the (B) voice, (C) latency, (D) robustness, and (E) UX passes. What remains for the 16 scene-based features (weapons/enemies/bosses) is the `.tscn`/AI/projectile shells + real art + 2p; for characters, the one-line registration flip + art; for online, GATE 0.
**Overall health:** 🟢 The pure-logic + additive-runtime layer is RUN and green — **`test_logic.gd` = 198/198**, **`net/test_net.gd` = 50/50**, **`test_runtime/` = 28/28** in Godot 3.5.3 (276 assertions). New wired runtimes (Set 3 tick items + Vanguard/Beacon character signatures) proven through the stub-autoload harness. 🟡 The online netcode RUN (two machines + GodotSteam) is still the master gate for ONLINE play + the voice mic wiring, de-risked (build on vanilla `CoopService`). 🟠 Brotato-facing content code is still UNRUN against the real autoloads and DORMANT until first boot; `content/registry.gd` character path is authored but gated (`REGISTER_CHARACTERS := false`) and not parse-verified headless (needs the editor/boot). **First in-game boot is the next verification** and unblocks everything.

## Two parallel tracks
- **Implementation track (now active):** the content pipeline is proven end-to-end (Co-op Items Set 1) and, as of session 08, the **verified pure-logic layer for the whole vertical slice is built** (`content/systems/logic/*.gd`: link, guard, mend, synergy, revive, bulwark, clinger, all headless-tested) plus three additive runtime nodes (Conduit Link, Medic Mend, Team Synergy) mounted via the coordinator fan-out. Per ADR-017 the remaining work is genuinely gated: combat-flow interception (Guard/Taunt/shield/death-hook), scenes (weapon/enemy/boss), UX surfaces, character registration, art, and the GATE 0 RUN. See [[Backlog]] "Next up".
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
**Nothing is mid-edit; the session ended clean.** Session 10 executed the Co-op Expansion Brief (buildable-now layer), committed in 6 batches:
- **Co-op Items Set 3 (Brief 14-21):** `logic/coop_items_set3_logic.gd` + registry (8 `ItemData`) + `CoopItemsSystem` two-stage tick (self + cross-player grant). Wired + runtime-verified: Split Focus, Twin Engines, Tag Team, Rally Banner. Event-gated logic (combat hooks): Overwatch, Sympathetic Crit, Second Heart, Shared Reserves. Spec [[Coop_Items_Set_3]].
- **Co-op Characters (6):** `logic/coop_characters_logic.gd` (shared segment geometry) + `coop_characters.gd` runtime driving Vanguard + Beacon (verified); Chainbound/Quartermaster/Echo/Sentinel logic tested, runtime gated. Registration authored (GEEKED schema) behind `REGISTER_CHARACTERS`. Spec [[Coop_Characters]].
- **Perf (C):** `CoopItemsSystem` caches `RunData.get_player_items` once per tick.
- **Robustness (D):** `net/version_handshake.gd` (caught a real boot bug: `remote` is a reserved Godot keyword) + `logic/shared_economy_logic.gd` (host-authoritative buy/spend races) + [[Robustness_And_Perf]] hardening table.
- **Voice (B):** `net/voice_jitter.gd` + `net/voice_gate.gd` (jitter/conceal/PTT/VAD/bandwidth), [[Voice_Chat]] + ADR-021. Steam wiring gated.
- **Enemies/Bosses/Weapons (16):** `logic/coop_encounters_logic.gd` (5 enemies + 4 bosses) + `logic/coop_weapons_logic.gd` (7 weapons) verb cores, spec [[Coop_Encounters_And_Weapons]]. Scenes/AI/art gated.
- **UX (E):** `logic/coop_palette_logic.gd` (colorblind-safe per-player colors + glyph roles), spec [[UX_Coop_Readability]].

Prior (session 09) shipped **Co-op Items Set 2** (per Ian's `/go`: implement, don't over-document; use developer judgment; games are made of moments):
- **Covering Fire** (common) — spread out from a living partner -> +12% Damage / +15% Range (the positioning MIRROR of Buddy System).
- **Kindred** (uncommon) — +6% Damage per item TYPE you and your partner both own (the shop-axis "matching-set" item; realizes the Icebox idea).
- **Last Stand** (uncommon) — while your partner is down and you are the last one up: +30% Damage / +20% Attack Speed / +15% Speed (the comeback burst; reads vanilla death, no revive runtime needed).
- **`CoopItemsSystem` generalized:** now sums every item's desired buff per stat and reconciles each stat once (so Buddy + Covering Fire + Kindred stacking on Damage no longer clobber). Set 1 behavior unchanged.
- **Verified:** `test_logic.gd` 79/79 (pure decisions in `logic/coop_items_logic.gd`) + `test_runtime/` 18/18 (stub-autoload wiring, incl. the same-stat stacking proof). Building the wiring test caught + fixed a boot-crash parse bug (ADR-019).

Prior (session 08) built + committed the verified pure-logic layer for the vertical slice (per-unit):
- **Coordinator fan-out** (ADR-018): `sprout.gd` mounts systems from a `SYSTEMS` list and fans player registration to all of them; `player.gd` registers with the coordinator (was hardcoded to `CoopItems`).
- **Conduit Link** — `conduit_link.gd` + `logic/link_logic.gd` (stat-transfer to the nearest partner, idempotent hand-off/drop). Backlog #2.
- **Medic Mend** — `medic_mend.gd` + `logic/mend_logic.gd` (heal-over-time via vanilla `on_healing_effect`; shield + self-heal math tested, runtimes gated). Backlog #10.
- **Anchor Guard math** — `logic/guard_logic.gd` (`split_hit`); redirect runtime + Taunt gated. Backlog #9.
- **Team Synergy** — `team_synergy.gd` + `logic/synergy_logic.gd` (Shared Progression data layer + data-driven synergies + read-only API). Backlog #6.
- **Revive state machine** — `logic/revive_logic.gd` (DOWNED/REVIVING/bleed-race/party-wipe); runtime gated (ADR-016). Backlog #1.
- **Co-op enemy verbs** — `logic/bulwark_logic.gd` (facing + front/back) and `logic/clinger_logic.gd` (latch/partner-removal). Backlog #3, #14.
- **Tests + decisions:** `content/systems/test_logic.gd` = **63/63** in Godot 3.6; ADR-017 (build logic ahead of the gated runtime, verified headless) and ADR-018 (coordinator fan-out) logged; every affected spec's stale "wait for GATE 0" note corrected.

All new runtime nodes are **RUN as pure logic + PARSE-verified in Godot**, but still **UNRUN against the real Brotato autoloads** and **DORMANT** (the archetype systems no-op until their `CharacterData` is registered; that step is deliberately not done — no half-characters before a 2p verify + art).

**GATE 0 netcode spike is CODE-COMPLETE for the dummy-arena proof.** Written: `net/transport.gd` (GodotSteam P2P, untested), `net/sync.gd` (host-authoritative sync, game-agnostic via a provider), `net/spike_harness.gd` (STANDALONE 120-enemy dummy arena + bandwidth HUD), on top of `protocol.gd` + `interp_buffer.gd`. The spike now RUNS in a bare Godot 3.5 + GodotSteam project, no Brotato decompile needed for the proof. Run steps: `mod/IanGavilan-Sprout/net/README.md`.

**The ONE remaining GATE 0 step is the RUN:** two machines, a human judging PASS/KILL by feel plus the HUD numbers. This cannot be done from an AI/design session, and the `Steam.*` signatures need verifying against the installed GodotSteam version. GATE 0 gates ONLINE play; it does not gate content that only reads vanilla co-op state (ADR-015/016), which is why Co-op Items Set 1 is already built. Co-op target is true online netcode per ADR-005, now de-risked (build on vanilla `CoopService`).

**Next actor:** Ian, or an Engineer session on a machine with Godot 3.5 + GodotSteam + two Steam clients. Follow net/README.md, run the harness, record PASS/KILL in [[DECISIONS]].

## Next actions
**The Co-op Expansion Brief buildable-now layer is DONE (session 10).** All 30 features have tested verb cores; (B)-(E) cross-cutting passes are built + verified. The remaining work is genuinely gated on the game/editor/art/2p. In order of value:

**THE single next action that needs the real game (fastest to real value):** load the mod into Brotato once and confirm it boots clean (fail-soft) and the **nine** Co-op Items (Sets 1 to 3) appear in the shop with correct tooltips. Deploy per `../brotato-shop-advisor` `deploy.ps1` pattern + [[gotcha_brotato_mod_deploy_target|the Workshop-folder gotcha]]; watch `%APPDATA%/Brotato/sprout_debug.log` and `modloader.log`. This is the first thing that needs the game and unblocks everything. NOTE: verify `content/registry.gd` parses in the editor first (the character-registration code is new and UNRUN headless; it is gated OFF by `REGISTER_CHARACTERS := false`, so a parse slip there would still be contained, but confirm).

Then, in order:
1. **Flip `REGISTER_CHARACTERS := true`** once boot confirms the CharacterData schema + starter weapons load, and playtest Vanguard + Beacon (their signatures are live). Add real portraits.
2. **Author the 16 scenes** (weapons/enemies/bosses) as text `.tscn` + wire each to its verb core (`coop_encounters_logic` / `coop_weapons_logic`), register data (WeaponData/EnemyData; GEEKED-proven for bosses).
3. **Wire the 8 gated runtimes** (4 event-driven items: Overwatch/Sympathetic Crit/Second Heart/Shared Reserves; 4 character signatures: Chainbound/Quartermaster/Echo/Sentinel) onto the combat/economy/heal hooks at first boot — their decision math is tested, so each is a thin driver.
4. **GATE 0 netcode RUN** (two machines + GodotSteam), then wire voice capture/transmit (`Steam.*`) + loopback-test it, then the 2-machine mic run.
5. **Art pass:** generate from [[Art_Prompt_Sheets]] -> clean-to-grid + re-palette (ADR-004) -> Ian approval -> wire icons/portraits/sprites.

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
- **Godot 3.5.3 installed** (`C:\Users\gamer\godot\Godot_v3.5.3-stable_win64.exe`, the exact engine Brotato uses) + a 3.6 binary in scratch: headless tests run on this box, and `.tscn`/`.tres` scenes are authorable as text (ADR-020), so the editor is no longer a wall. Mod code is still UNRUN against the real Brotato autoloads; the first in-game boot (Ian, on real Steam) is the top verification need.
- Movement/stat constants are captured (from the decompile). Only visual palette/sprite/frame-count sampling still needs eyes on the PNGs.

## Metrics
- Specs completed (Pillar PASS): **17 (design-ahead)** + **5 session-10 specs** (Set 3, Characters, Encounters+Weapons, Voice, UX) + Robustness/Perf reference.
- **Implementation (through session 10):** mod skeleton + **Co-op Items Sets 1 to 3 (9 items)** + **6 co-op characters (data + signatures)** + verb cores for **5 enemies, 4 bosses, 7 weapons** + **voice chat core** + **version handshake** + **shared-economy resolver** + **colorblind UX palette** + the per-tick perf cache. **All 30 Brief features have a tested co-op verb core.**
- **Pure-logic modules (17):** link, guard, mend, synergy, revive, bulwark, clinger, coop-items (Set 2), coop-items-set3, coop-characters, coop-encounters, coop-weapons, coop-palette, shared-economy (+ net: version-handshake, voice-jitter, voice-gate).
- **Runtime nodes:** Conduit Link, Medic Mend, Team Synergy, `CoopItemsSystem` (Sets 1-3, two-stage tick + per-tick cache), `CoopCharactersSystem` (Vanguard/Beacon), coordinator fan-out.
- **Verification (Godot 3.5.3, 276 assertions):** `test_logic.gd` = **198/198** (pure logic), `net/test_net.gd` = **50/50** (netcode + handshake + voice), `content/systems/test_runtime/` = **28/28** (stub-autoload wiring incl. Set 3 tick items, Rally cross-grant, Vanguard corridor, Beacon totem). First boot against real autoloads is still the authoritative check.
- **What is DONE vs GATED per the Brief:**
  - (A) 30 features: **all have tested pure-logic cores.** Wired + runtime-verified: 4 Set-3 items + Vanguard + Beacon (on top of Sets 1-2). Gated: 4 event-driven items (combat hooks), 4 character signatures, all 16 weapon/enemy/boss SCENES + art, character registration flip.
  - (B) Voice: core built + verified; Steam capture/transmit wiring + mic run gated.
  - (C) Latency/perf: item cache DONE; the GATE 0 measured run is the ratifier.
  - (D) Robustness: handshake + economy races DONE + tested; RNG/disconnect policy ratified at GATE 0.
  - (E) UX: palette/glyph logic DONE; visual application + art is Ian's.
- **Art:** intentionally NOT auto-shipped. ADR-004 requires a hand-clean/re-palette pass before any generative pixels ship, so raw gpt-image-1 output cannot be wired blind. Icons remain placeholders; prompts are in [[Art_Prompt_Sheets]]. This is the art pass (Ian + clean-to-grid), not a headless step.
