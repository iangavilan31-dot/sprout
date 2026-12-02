---
tags: [pipeline, handoff]
type: log
status: living
---
# DECISIONS — append-only decision log

Every real choice is recorded here so context is never lost between sessions or machines. Newest at top. Do not delete entries; supersede them with a new one.

> [!important] Entries marked **NEEDS IAN** are provisional defaults the producer chose to keep moving. Confirm or override them at Phase 0 review.

---
### ADR-021: In-game voice chat rides Steam Voice over a dedicated unreliable P2P channel; core algorithms built pure + tested
**Date:** 2026-07-05 (session 10, Coop_Expansion_Brief B) · **Status:** Accepted (Steam wiring gated on GodotSteam + 2 machines)
Partners talk over mic INSIDE the game (no Discord/FaceTime). Decisions: (1) **Capture + codec = Steam Voice via GodotSteam** (`startVoiceRecording` / `getAvailableVoice` / `getVoice` / `decompressVoice` / `setInGameVoiceSpeaking`) — it captures and Opus-compresses, so we ship the compressed frames and never touch raw PCM on the wire. (2) **Transport = a DEDICATED unreliable, unordered P2P channel**, never the reliable game channel, so a dropped/late voice frame never head-of-line-blocks gameplay messages (and vice versa). (3) **Playback = decompress into an `AudioStreamGenerator` behind a ~60ms jitter buffer** that reorders, conceals a lost frame (skip, do not stall), drops late/duplicate frames, and caps buffered audio at 200ms to bound latency. (4) **Controls = push-to-talk default (rebindable, DualSense-friendly) + optional VAD** with hysteresis + a 300ms hangover tail so a word's trailing quiet is not clipped and small pauses do not chatter the mic; per-partner mute/volume; a speaking glyph by each potato (visual, per-player color); duck game audio while a partner speaks. (5) **Budget:** a ~40-byte Opus frame at 20ms is ~16 kbps per stream, so two players stay ~32 kbps — well under a few dozen kbps, confirmed by a `total_kbps` assertion. Buildable-now slice done + verified headless: `net/voice_jitter.gd` (reorder/conceal/late-drop/latency-cap) and `net/voice_gate.gd` (PTT + VAD hysteresis + hangover + bandwidth), `net/test_net.gd` +19 cases (50/50). GATED (shares GATE 0): the actual `Steam.*` capture/transmit wiring + the 2-machine mic latency run. Spec: [[Voice_Chat]].

---
### ADR-020: Godot 3.5.3 installed; scenes authored as TEXT; scope expanded to the Co-op Expansion Brief
**Date:** 2026-07-05 (session 10, planning + tooling) · **Status:** Accepted
Corrected a wrong "wall": the Godot editor was never a hard blocker. (1) **Godot 3.5.3 stable is now installed** at `C:\Users\gamer\godot\Godot_v3.5.3-stable_win64.exe` (verified `3.5.3.stable`, the exact engine Brotato v1.1.15.4 uses), so headless runs and scene authoring have a matching engine on the box. (2) **`.tscn`/`.tres` are plain text**, so weapon/enemy/boss scenes (node trees, `AnimationPlayer` sequences, collision shapes, sprite frames) can be authored directly as text + GDScript and only VERIFIED/polished in the editor GUI. Consequence: the previously "gated: needs the editor" content (Relay Blaster, Bulwark, Clinger, Wishbone, and the whole new boss/weapon/enemy set) moves from a hard wall to "author as text, Ian verifies + polishes + runs." The only true HUMAN walls left are: launching/playing the real Steam Brotato, judging visual/feel/art quality, and the 2-player + voice mic run. Also expands scope (Ian's call) to the [[Coop_Expansion_Brief]]: 30 new co-op features (weapons/items/characters/enemies/bosses) + an in-game **voice chat** system (Steam Voice over the P2P transport) + a latency/performance pass (optimize for 2 players first) + a proactive robustness/bug-hunt pass + a UX polish pass, all with real art + animation. This is the active work order for the next long session.

---
### ADR-019: Co-op Items Set 2 ships, and CoopItemsSystem sums per stat before it reconciles
**Date:** 2026-07-05 (session 09) · **Status:** Accepted (names provisional pending Ian)
Built the second co-op item trio ([[Coop_Items_Set_2]]: Covering Fire, Kindred, Last Stand), chosen to cover **different** co-op conditions than Set 1 (spread-out / matched-builds / last-one-up vs Set 1's near / partner-low / post-revive) so the two sets combine into build variety instead of overlapping. All three read only vanilla co-op state and apply additive `TempStats`, so they are the same buildable-now class as Set 1 (ADR-017), realized headless: pure decisions in `logic/coop_items_logic.gd` (`test_logic.gd` 79/79) and runtime wiring through stub autoloads (`test_runtime/` 18/18). Two structural choices: (1) the "matching-set bonus" Icebox idea is realized as **Kindred** (scales with shared item TYPES), and (2) `CoopItemsSystem._evaluate_player` was generalized to **sum every item's desired contribution per stat, then reconcile each stat once**, because Set 2 puts multiple items (Buddy + Covering Fire + Kindred + Last Stand) on the same Damage stat and the old per-item reconcile would have clobbered them. Set 1's behavior is unchanged (its two items hit different stats). Developer-judgment note: writing the runtime wiring test caught a real **boot-crash bug** — `_player_count()` returned `max(mx, 1)`, and GDScript's `max()` returns a float, failing the `-> int` typed return at script-load time (the whole mod script would have failed to parse). Fixed to an int accumulator. This is the concrete payoff of running headless rather than only self-reviewing: the bug was invisible to reasoning and fatal in game. The buildable-now pure-logic/additive runway is now genuinely spent (see [[Backlog]]).

---
### ADR-018: The Sprout coordinator is the single player-registration hub (fan-out to all systems)
**Date:** 2026-07-05 (session 08) · **Status:** Accepted
As the second and third runtime systems landed (Conduit Link, Medic Mend, Team Synergy), the session-07 pattern of the `player.gd` extension calling one specific system node (`.../Sprout/CoopItems`) did not generalize. Changed `player.gd` to register with the **coordinator** (`.../Sprout`) via `notify_player_ready`, and the coordinator now fans that (plus `notify_wave_started` / `notify_revived`) out to every mounted child system that implements the matching hook. Systems are mounted from a `SYSTEMS` list in `sprout.gd` (append one row to add a system). This keeps every script extension coupled only to the coordinator, not to each system's node path, and makes adding a system a one-line change. Purely additive; `CoopItems` behavior is unchanged (same `on_player_ready` call, now via the fan-out).

---
### ADR-017: Build system/content pure-logic ahead of the gated runtime, verified headless
**Date:** 2026-07-05 (session 08) · **Status:** Accepted
Generalizes the netcode approach (prove the transport-agnostic logic headless before wiring it to the game) to ALL systems and content. Refines the ADR-016 "buildable now vs gated" line with a sharper test: the gate is **combat-flow interception, not GATE 0**. A mechanic's core is buildable + self-reviewable + headless-testable NOW if it only reads vanilla state and applies additive effects — tick-based stat transfers (Conduit Link), heal-over-time (Medic Mend), synergy reads (Team Synergy), pure state machines (Revive), and combat geometry/rules (Bulwark facing + front/back, Clinger latch/removal). It is genuinely gated only if it **intercepts the vanilla damage/death/AI flow** (Anchor Guard redirect + Taunt, Medic overheal-to-shield + self-heal, the Revive death-flow hook), or needs a scene, art, or 2 players. Consequence: this session corrected the stale "do not build until GATE 0" note on every archetype/system/enemy spec (it contradicted ADR-015 and the specs' own "Transport-agnostic" headers) and built the verified logic layer for all of them (`content/systems/logic/*.gd`, 63/63 headless in Godot 3.6). Each gated runtime is now a thin driver over a verified core, not a blind build. Enabled this session by a Godot 3.6 binary being available (session 07 had none), which turned "written + self-reviewed" into "run + verified."

---
### ADR-016: Revive is a genuinely new mechanic and is game-gated to build (not just to verify)
**Date:** 2026-07-04 (implementation session) · **Status:** Accepted
Reading `main.gd:_on_player_died` established that **vanilla co-op has no in-wave revive**: a downed player is out for the whole run, and the run ends only when `_get_live_players()` is empty. Sprout's [[Revive_System]] DOWNED-and-rescue loop therefore requires intercepting the death flow before the player counts as not-live, adding a downed-body entity (scene + art) and a hold-to-revive prompt (UI scene), and safely avoiding reversal of a completed vanilla death. None of that is pure logic, so it must be built live at the dev box with two players, not written blind. This is the line for "buildable now vs gated": read-only / state-reading content (like Co-op Items Set 1) is buildable without the game; anything doing lifecycle surgery, scenes, or partner stat-pipeline changes is gated. Anchor with exact intercept points added to [[Revive_System]].

---
### ADR-015: Build on vanilla `CoopService`; the decompile is our source of truth (de-risks GATE 0)
**Date:** 2026-07-04 (implementation session, decompile study) · **Status:** Accepted
Reading the real decompiled source (`../brotato-shop-advisor/decomp/Brotato`, game v1.1.15.4) established two facts the prior vault under-weighted: (1) **Brotato already ships native local co-op** (`singletons/coop_service.gd`, up to 4 players, per-player colors, shared economy, per-player `RunData`), and (2) content is added through a **native mod API** (`ItemService.add_mod_item`) plus data-driven `Effect` resources, not by editing vanilla. Consequences: the online-netcode task (GATE 0) is reframed as "network inputs + reconcile state **on top of** existing vanilla co-op," not "build co-op from scratch," and the shared-screen KILL fallback is essentially free because it is vanilla. This lowers the central technical risk. It also invalidated the old "measure vanilla, do not guess" TODO list: the real numbers (base speed 450 px/s, the 14 stat keys, tier/player colors, resource schemas) are now read from source into [[Brotato_Reference]]. Going forward the decompile, not memory or assumption, is the authority for any vanilla fact. Does not change ADR-005 (online is still the target); it makes it cheaper and safer.

---
### ADR-014: Second co-op enemy is the "Clinger" (latcher; only the partner can free you)
**Date:** 2026-07-04 (session 06, design-ahead) · **Status:** Accepted (design), name provisional pending Ian
A fast leaper that latches onto one potato and can only be removed by the partner's fire (the victim's own auto-aim cannot reach its own back). Chosen as the defensive mirror of the Bulwark (positioning together on offense vs watching backs on defense) and to reinforce the rescue fantasy. Degrades gracefully solo (timed detach, never an unremovable soft-lock). Spec: [[Clinger_Latcher]], Pillar PASS. Alternates Leech/Latcher/Barnacle await Ian.

### ADR-013: Cooperative boss is "Wishbone" (two-arm linked strain, crack both at once)
**Date:** 2026-07-04 (session 06, design-ahead) · **Status:** Accepted (design), name provisional pending Ian
A two-armed boss vulnerable only when both arm strain meters are high simultaneously, so taking turns stalls and only coordinated simultaneous pressure cracks it; a Snap enrage phase forces a split-then-reunite climax for the "we barely made it" story. Chosen over a shared-health or two-lever gimmick because linked strain is a continuous coordination pressure, not a one-shot check, and degrades to slow brute-force rather than a hard wall. Spec: [[Boss_Wishbone]], Pillar PASS. Alternates The Split/Twinjaw/Gemini await Ian.

---
### ADR-012: Healer archetype is the "Medic" (strong partner heal, weak self-heal, overheal to shield)
**Date:** 2026-07-04 (session 06, design-ahead) · **Status:** Accepted (design), name provisional pending Ian
The healer heals the partner strongly and itself weakly, so it is useless solo and essential in a duo; overheal converts to a decaying shield so it always has a job. Chosen to make healing "permission for the partner to be aggressive" (pillar 3) rather than a selfish sustain-solo pick. Must stay visually/thematically distinct from vanilla's Doctor. Spec: [[Medic_Healer]], Pillar PASS. Alternates Chaplain/Nurse/Gardener await Ian.

### ADR-011: Tank archetype is the "Anchor" (taunt + Guard damage-redirect for the partner)
**Date:** 2026-07-04 (session 06, design-ahead) · **Status:** Accepted (design), name provisional pending Ian
The tank spends its defense on the partner: a taunt pulls enemy targeting off the partner, and Guard redirects a capped share of the partner's incoming damage onto the tank. Low damage and slow, so it cannot carry and is meaningless solo. Chosen over a purely self-tanky bruiser because self-tanking is not a co-op mechanic (fails pillar 1). Spec: [[Anchor_Tank]], Pillar PASS. Flagged anti-synergy: two low-damage kits (Anchor + Medic/Conduit, no carry) cannot kill; the combined build readout must surface it. Alternates Aegis/Bastion/Warden await Ian.

---
### ADR-010: Phase 1 co-op-exclusive enemy is the "Bulwark" (facing-based flank puzzle)
**Date:** 2026-07-04 (session 05, design-ahead) · **Status:** Accepted (design), name provisional pending Ian
For the Phase 1 slice's one co-op enemy we chose a **shielded advancer that always faces the nearest player**: alone you are stuck in front of its shield, together you pincer its exposed back. Chosen over alternatives (a latch/grab enemy, a linked healing pair, a shared-health two-lever enemy) because it expresses "two brains, one run" as a single readable rule, degrades gracefully solo (reduction, not immunity, so it never soft-locks), and pairs naturally with the Conduit (bait) and revive (greedy flanks feed rescues). Spec: [[Bulwark_Flanker]], Pillar Test PASS. Name "Bulwark" is a default; alternates Shieldbug/Sentinel/Turtle await Ian.

### ADR-009: Phase 1 support archetype is the "Conduit" (Link transfers offense to the partner)
**Date:** 2026-07-04 (session 05, design-ahead) · **Status:** Accepted (design), name provisional pending Ian
For the Phase 1 slice's one support archetype we chose an **enabler whose offensive stats flow down a Link into the partner**, deliberately weak solo. Chosen because it is the purest expression of pillar 1 (the whole kit is the partnership; unplayable as "a solo character with a spectator"), it reserves "heal" flavor for the future Healer archetype and "soak/taunt" for the Tank, and it wires cleanly into revive (Link drops when the Conduit is downed) and the Bulwark (Conduit baits, partner flanks). Spec: [[Conduit_Support]], Pillar Test PASS. Name "Conduit" is a default; alternates Patron/Second/Wingman await Ian. Deferred to v2 (Icebox): buff extending to turrets/minions, and a player-chosen (not nearest) Link target for 3 to 4 players.

---
### ADR-008: Shipping name is "Cotato"
**Date:** 2026-07-04 (Phase 0 review with Ian) · **Status:** Accepted
The expansion ships as **Cotato** (co-op + potato, on-tone with Brotato's punny voice). "Sprout" becomes a working codename only; folder/repo/id can stay `sprout` until a later cosmetic rename. Resolves D-A.

### ADR-007: Author slug is "IanGavilan"; mod id is IanGavilan-Sprout
**Date:** 2026-07-04 (Phase 0 review with Ian) · **Status:** Accepted, rename DONE 2026-07-04
The ModLoader author slug is **IanGavilan**, so the mod id/folder is `IanGavilan-Sprout`. The placeholder `Author-Sprout` was renamed everywhere: folder, `manifest.json` namespace, and all path references (verified: no old refs remain). Resolves D-B.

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
