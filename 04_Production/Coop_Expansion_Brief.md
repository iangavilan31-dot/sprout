---
tags: [production, plan, brief]
type: brief
status: active
---
# Co-op Expansion Brief (the big autonomous run)

> [!important] This is the active work order for the next long session. A fresh (cleared) session boots via `CLAUDE.md` and should land here from [[STATE]] "Next actions" and the [[Backlog]] Icebox. Everything needed is below; the decompile at `../brotato-shop-advisor/decomp/Brotato` is the source of truth for vanilla facts.

## The master prompt (paste into a fresh session after /clear)
```
/goal Execute 04_Production/Coop_Expansion_Brief.md: a large co-op expansion for Cotato (the Sprout Brotato mod). Build it to a shippable, low-latency, bug-hard, best-UX co-op experience, optimized for 2 players first. Boot from creative/sprout/CLAUDE.md, then read this brief and STATE.md. Godot 3.5.3 is installed at C:\Users\gamer\godot\Godot_v3.5.3-stable_win64.exe (matches Brotato) and Godot 3.6 is in a scratch folder; use them for headless tests AND for authoring scenes. Author .tscn/.tres scenes and .tres resources directly as TEXT (node trees, AnimationPlayer sequences, collision shapes) plus GDScript behavior; you do NOT need the editor GUI to create them. Work autonomously: spec briefly, build data + logic + scenes + real art, headless-test, hunt bugs, self-review, update the vault, commit, continue. Only stop for the three true human walls: launching/playing the real Steam Brotato, judging visual/feel/art quality, and the 2-player + voice mic run. Follow every rule in CLAUDE.md (never edit vanilla, per-player state, fail soft, no em dashes, five pillars, every feature earns a moment, ADR-017 buildable-vs-gated, developer judgment over stale docs, loop discipline). Deliver: (A) the 30 features, (B) the in-game voice chat system, (C) the latency + performance pass, (D) the robustness + bug hunt, (E) the UX polish, each per the sections below. Leave a precise handoff and next action when you stop.
```

## Environment change (this removes a wall)
- **Godot 3.5.3 stable is installed** at `C:\Users\gamer\godot\Godot_v3.5.3-stable_win64.exe` (verified `3.5.3.stable`, the exact engine Brotato uses). A Godot 3.6 binary also exists in a prior scratchpad for headless tests.
- **Scenes are authorable as TEXT.** `.tscn` and `.tres` are plain-text formats: node trees, transforms, `CollisionShape2D`, `AnimationPlayer`/`Animation` sequences, sprite frames, and script attachments can all be written directly, then opened in the editor to verify/polish. So weapon/enemy/boss scenes are NO LONGER a hard wall; author them as text + GDScript, headless-load-check what you can, and mark only the visual polish + feel as Ian's.
- **Dev setup for scenes:** open the decompiled Brotato project (`../brotato-shop-advisor/decomp/Brotato`) in Godot 3.5.3 with the mod mounted at `res://mods-unpacked/IanGavilan-Sprout/`, so scenes can reference vanilla base scenes/resources.
- **The only true human walls now:** (1) launching + playing the real Steam Brotato (load via Workshop, feel it, judge art/animation quality), (2) subjective visual/feel judgment, (3) the 2-player + voice mic latency run. Everything else (install, scenes-as-text, behavior, art gen, headless tests) is the engineer's.

## (A) 30 new co-op features
Each line: name, type, co-op hook / moment. Spec briefly (Pillar + Player Experience blocks), then build data + logic + scene + real art. None duplicate existing vault content (Conduit, Anchor, Medic, Relay Blaster, Bulwark, Clinger, Wishbone, Co-op Items Sets 1 to 2).

**Characters (6)**
1. Beacon: plants a stationary buff-totem only allies can use. "Hold this corner, I'll melt them."
2. Chainbound: a chain links you to your partner; enemies crossing it get shredded. Swing the crowd like a jump rope.
3. Quartermaster: overflows materials/loot, weak trigger, bankrolls the partner. "I'll fund you, go nuts."
4. Vanguard: stronger the more enemies stand between you and your partner. "Get behind me, I'll open a lane."
5. Echo: each wave copies your partner's strongest weapon type. Mirrored twin builds.
6. Sentinel: projects a decaying shield onto whoever is lowest, useless on itself. "You're covered, push."

**Weapons (7)**
7. Chain Coil: arcs bonus lightning only to enemies your partner is also hitting. The synchronized fry.
8. Hook Whip: yanks an enemy into your partner's line of fire. "Pull, I'll pop it."
9. Shield Lantern: instead of firing, projects a moving shield onto the partner. Walking cover.
10. Relay Mortar: you lob shells, partner's shots detonate them midair. The timed airburst.
11. Harmony Blades: attack speed ramps the closer your partner fights beside you. The back-to-back blender.
12. Supply Drone: auto-tosses heal/ammo bursts to the partner. The clutch resupply.
13. Pact Cannon: huge damage that costs your HP, refunded as partner lifesteal. "I bleed, you heal."

**Items (8)**
14. Split Focus: bonus while you and partner hit different targets. "You left, me right."
15. Overwatch: bonus damage vs enemies attacking your partner. The guardian-angel snipe.
16. Sympathetic Crit: your crits stack a crit buff on your partner. The crit cascade.
17. Twin Engines: engineering scales with your partner's turret count. The shared turret wall.
18. Second Heart: once per run, a lethal hit is survived if your partner is alive. The impossible save.
19. Tag Team: crossing paths with your partner grants both a short burst. The high-five dash.
20. Shared Reserves: your partner's overheal spills to you as a shield. Overflow armor.
21. Rally Banner: dropping below low HP buffs your PARTNER, not you. "I'm the bait, you're the DPS."

**Enemies (5)**
22. Splitter Twins: two linked enemies that revive each other unless both die close together. The focus-fire count-off.
23. Warden: shields the pack around it, flank and kill it to expose them. Crack the shell together.
24. Grappler: drags the two players apart to break formation. The tug-of-war.
25. Siphon: drains one player and heals itself, partner must cut its line of sight. "Body-block it!"
26. Mirror: reflects one player's shots, only the other angle kills it. The crossfire solve.

**Bosses (4)**
27. Gemini: two bodies, one shared HP bar, opposite ends of the arena. The synchronized burn.
28. The Maw: swallows one player, partner shoots them out before a timer. The rescue-or-lose at boss scale.
29. Metronome: armored except on a shared beat you both must strike together. The countdown you both feel.
30. The Tribunal: three phases, each a different co-op verb (flank, simultaneous-crack, protect-the-carrier). The escalating gauntlet finale.

## (B) In-game voice chat system
So partners talk over mic INSIDE the game (no Discord/FaceTime). Online-only, so it rides the same GodotSteam P2P transport as the netcode (shares GATE 0; build + loopback-test now, the 2-machine mic run is the gated step). Write `02_Design/Systems/Voice_Chat.md` + an ADR.
- **Capture + codec:** Steam Voice API via GodotSteam (`startVoiceRecording` / `getAvailableVoice` / `getVoice` / `decompressVoice` / `setInGameVoiceSpeaking`). It captures + Opus-compresses; you ship the compressed frames.
- **Transport:** a DEDICATED **unreliable, unordered** P2P channel (never the reliable game channel). Small frames (10 to 20ms audio each).
- **Playback:** decompress on receive into an `AudioStreamGenerator` buffer with a small 40 to 80ms jitter buffer.
- **Controls/UX:** default **push-to-talk** (rebindable, DualSense-friendly) + optional voice-activity-detection to kill idle bandwidth; per-partner mute + volume; a small "speaking" glyph by each player's potato/portrait (visual, minimal text, per-player color); duck game audio slightly while a partner speaks.
- **Budget:** target well under a few dozen kbps for 2 players. Verify frame sizes + end-to-end latency with a local loopback harness.

## (C) Latency + performance (optimize for 2 players FIRST)
Enforce [[Host_Authority_Contract]] + [[Movement_And_Feel]]:
- Client-side prediction for your OWN potato (instant input at any ping); host authority for enemies/RNG/damage/drops; single seeded RNG stream.
- Enemy snapshots at 10 to 20Hz, quantized to whole pixels, interpolated ~100ms behind on the receiver. Weapon fire as EVENTS (time/angle/seed), not per-bullet replication. Reliable ordered for discrete outcomes (death/drop/pickup); unreliable for positions and voice.
- **2-player specifics:** peer-to-peer host is one of the two players (no server hop, lower RTT), so afford a slightly higher snapshot rate; add lag compensation (host rewinds for hit reg) and a "better connection hosts" pick.
- **Mod hot-path perf:** cache `RunData.get_player_items` once per tick instead of calling it repeatedly; avoid per-frame allocations; keep per-tick work independent of enemy count; keep the ~7Hz tick cadence. Add a bandwidth/RTT/interp HUD (the `spike_harness` already has one) to measure, not guess.

## (D) Robustness + bug hunt (proactive, every unit)
After each feature, self-review (or run /code-review) for co-op edge cases, and harden against:
- A player disconnects / alt-tabs / drops mid-wave (pause vs continue vs revive-hold).
- Both players die on the same frame (party-wipe timing).
- RNG / shop / drop desync (single seeded stream on host).
- Shared-economy races (both buy the last item, both spend the last material) resolved host-authoritative.
- Effect/item double-apply on rejoin; save/continue of a co-op run.
- Mod version mismatch between the two installs (add a version handshake).
- Different framerates or resolutions between PCs; per-player input device (keyboard vs DualSense).
- Revive races (already in `revive_logic`, re-verify).
Every vanilla read stays guarded (bad read yields no-op, never a crash). Add regression tests for each hardened case where it is pure logic.

## (E) UX polish
Readability is pillar 1 in a crowded wave: per-player colorblind-safe colors; legible in-range / spread / speaking / downed glyphs; **minimal on-screen TEXT** (Ian strongly prefers visual over text, a title + one short tag at most); a new co-op enemy/mechanic must be instantly legible the first time with no tooltip; clear, hopeful revive/downed prompts; duck-and-indicate for voice; controller-first (DualSense) prompts.

## Art + animation mandate
For every character/enemy/boss: portrait + sprite sheet + idle/attack/death frame sequences. For every weapon/item: a real icon. Reuse the proven pipeline `../geeked/tools/gen_art.py` (gpt-image-1, ~$1 for 45 assets; Ian authorized the spend). Run the clean-to-grid + palette pass (ADR-004); match the per-player and tier colors in [[Brotato_Reference]]. Wire assets into the data + scenes. Try the real pipeline first; fall back to PIL placeholders and flag as pending only if no image API key.

## Definition of done (per unit) + who does what
Per unit: data registered, pure logic headless-tested green, scene authored (text) + editor-loadable, real art wired, edge cases hardened + tested, vault doc with Pillar + Player Experience blocks, committed. Keep a live "done vs gated" tally in [[STATE]].
- **Engineer (autonomous):** install, scenes-as-text + behavior, art gen, headless + loopback tests, robustness, docs, commits.
- **Ian (the three walls):** boot + play the real Steam Brotato and judge feel/art; verify/polish scenes visually in the editor; the 2-player + voice mic latency run.
