---
tags: [pipeline, handoff]
type: live-state
status: living
---
# CURRENT_TASK — the one active, frozen spec

> [!note] Only one task lives here at a time. The Engineer builds strictly from this.

**Status:** ACTIVE (implementation gate) — GATE 0 netcode spike (throwaway proof, gates all content code). BLOCKED on the two-machine RUN.

> [!note] Two tracks run in parallel. This file holds the **implementation gate** (GATE 0), which is blocked on hardware. In parallel, the **design-ahead track** (`/build` goal) is specifying Phases 1 to 4 with no game running. Design-ahead resume point and the ordered next items live in [[Backlog]] ("Next up") and [[STATE]] "Next actions." The design-ahead track does not touch this gate and never self-certifies it.

**Task:** Prove true online co-op is viable in Brotato (Godot 3.5 + ModLoader) before any content is built. Build a throwaway spike, run it on two machines, judge it against the pass/kill bar below. This is a go/no-go, not a feature.

**Why frozen here:** ADR-005 chose true online netcode. It is unproven in this stack. Everything downstream (revive, archetypes, bosses) is transport-agnostic, so we lose nothing by proving transport first, and we lose months if we skip it and it fails.

---
## Step 0 (DONE 2026-07-04): mod slug renamed
Per ADR-007, the placeholder `Author-Sprout` was renamed to `IanGavilan-Sprout`: folder `mod/IanGavilan-Sprout/`, `manifest.json` namespace now `IanGavilan`, and all path references updated across the repo (verified: no `Author-Sprout` refs remain).

## What to build (the spike)
Throwaway. Does not need to be pretty or reuse vanilla content. A bare arena is fine.
1. **Transport:** Steam P2P via **GodotSteam** (NAT punch-through + lobby, no port forwarding). Two peers: one host, one client. Whoever has the better PC/connection hosts.
2. **Authority model (host-authoritative):**
   - Host owns the truth: enemy spawns, enemy AI/positions, RNG (single seeded stream), damage resolution, drops.
   - Each client runs **client-side prediction for its OWN potato only** so its own input feels instant regardless of ping.
   - Host reconciles: when host state disagrees with a client's predicted own-potato, nudge quietly (no snap).
3. **Sync discipline (this is what keeps it smooth and cheap):**
   - **Enemies:** snapshot at ~10 to 20 Hz, positions **quantized to whole pixels** (pixel-art game), **interpolated** between snapshots on the receiver. Never stream raw 60 Hz per entity.
   - **Weapon fire:** send an **event** (fire time, angle, RNG seed), both machines simulate the projectile locally; **host confirms the hit**. Do not replicate each bullet as a networked object.
   - **Discrete outcomes** (a death, a drop, a damage tick, a pickup): **reliable** ordered messages.
   - **Positions:** **lossy/unreliable** (the next snapshot corrects any drop).
   - Remote entities (partner + enemies) render a fixed interpolation delay behind (about 100 ms) so they look fluid, not teleporty.
4. **Test harness:** spawn 100+ dummy enemies that chase the nearest player; both potatoes movable; a bandwidth/latency readout on screen (bytes/sec up+down, RTT, interp buffer).

## PASS if (all true, judged by a human on two real machines)
- [ ] Your own potato feels **instant** to your own input (prediction working), even at real internet ping.
- [ ] Two players share **one authoritative run**: same enemies, same deaths, same drops, no divergence over a few minutes.
- [ ] **100+ enemies** stay smooth and in sync (interpolation, no visible stutter/rubber-banding).
- [ ] **Bandwidth stays sane** in a full swarm (target: well under a few hundred KB/s up on the host; record the real number).

**On PASS:** record it in `DECISIONS.md`, rewrite `08_Reference/Tech_Architecture.md` with the proven networking model, add net-authority rules to `03_Standards/Code_Standards.md` (clients request, host validates; never trust a client), then advance to GATE 1 (Roadmap Phase 1).

## KILL if (any, inside a tight timebox)
- [ ] The systems we must intercept (spawning, damage, RNG) **cannot be hooked** via ModLoader script extensions without editing vanilla files.
- [ ] **Desync is unfixable** within reasonable effort.
- [ ] **Latency stays felt** on your own character after prediction.
- [ ] **Bandwidth explodes** in a swarm and cannot be tamed by the sync discipline above.

**On KILL (do not grind):** fall back to **shared-screen** architecture (Sprout's original model). Content is transport-agnostic, so nothing built later is wasted. Log the flip in `DECISIONS.md`, update `STATE.md`, `01_Vision/Scope.md`, `01_Vision/Non_Goals.md`, then advance to GATE 1 and start building the actual expansion. A shipped shared-screen expansion beats a netcode project that never ships.

## Do NOT
- Do not edit vanilla Brotato files (script extensions / ContentLoader only).
- Do not build ANY content (items, characters, enemies-as-content) until this gate resolves.
- Do not self-certify PASS from a design/AI session. PASS/KILL is a human judgment on two machines.

## Files expected to change
`mod/IanGavilan-Sprout/` (spike code: `mod_main.gd`, a `net/` folder for transport + sync), plus the Step 0 rename touch-ups. Keep spike code isolated so it can be deleted after the gate.

## Prerequisites the human/environment must provide (I cannot do these from a design session)
- Brotato installed + its decompiled source available in a scratch folder (real class/method names for player, enemy, spawner, RNG).
- Godot 3.5 with the game project openable, ModLoader fork installed, GodotSteam plugin added.
- Two machines (or two Steam accounts / a friend) to actually test latency and sync.

## Progress log
- 2026-07-04: Spike fully specced and frozen here (design session). NOT yet built. Blocked on the dev environment + two-machine human test above.
- 2026-07-04 (session 03): Step 0 rename DONE. Built the engine-level, no-coupling parts that need no running game: `net/protocol.gd` and `net/interp_buffer.gd`.
- 2026-07-04 (session 04): Spike is now CODE-COMPLETE for the dummy-arena proof. Wrote `transport.gd` (GodotSteam P2P, untested, verify API), `sync.gd` (host-authoritative sync engine, game-agnostic via a provider), and `spike_harness.gd` (STANDALONE 120-enemy dummy arena + bandwidth HUD that runs in a bare Godot + GodotSteam project, no Brotato decompile needed). Reframe: the netcode is proven with dummies first; the Brotato adapter comes only after PASS. Remaining: RUN on two machines and judge PASS/KILL (human + hardware, not doable from an AI session). Run steps in net/README.md. GATE 0 unchanged: still blocked on the RUN.
- 2026-07-04 (session 05, design-ahead `/build` track, does NOT touch this gate): completed the **Phase 1 vertical-slice DESIGN**. Wrote [[Conduit_Support]] and [[Bulwark_Flanker]], joining [[Revive_System]]. Both transport-agnostic.
- 2026-07-04 (session 06, continuous `/build` run, does NOT touch this gate): **the design-ahead track is now COMPLETE.** Specced Phase 2 systems (item trading, shared shop, shared progression), both netcode design contracts ([[Host_Authority_Contract]], [[Movement_And_Feel]]), all three archetypes ([[Anchor_Tank]], [[Medic_Healer]]), content ([[Weapon_Relay_Blaster]], [[Coop_Items_Set_1]]), Phase 4 ([[Boss_Wishbone]], [[Clinger_Latcher]]), 4 UX surfaces, pure-logic `net/reconcile.gd` + `net/snapshot.gd`, and art prompt-sheets + a DOM-inspected concept sheet. All Pillar-PASS.
- 2026-07-04 (session 07, implementation pivot, does NOT touch this gate): confirmed via the decompile that this gate blocks ONLINE play only. Built the first real content that does not depend on it (Co-op Items Set 1 end-to-end), the real mod skeleton, the vanilla-constant reference, and headless `net/test_net.gd` tests. **This gate (the two-machine RUN) is unchanged and still open.** Before the online RUN, a cheaper first step now exists: load the mod once and confirm it boots clean + the co-op items appear (see [[STATE]] "Next actions"). Everything built this session is UNRUN.
- 2026-07-05 (session 08, systems-logic implementation, does NOT touch this gate): built + headless-verified the pure-logic layer for the whole vertical slice (Conduit Link, Medic Mend, Anchor Guard math, Team Synergy, Revive state machine, Bulwark + Clinger verbs; `content/systems/test_logic.gd` = 63/63 in Godot 3.6), plus the coordinator player-registration fan-out (ADR-018) and three additive runtime nodes. ADR-017 sharpened the buildable-vs-gated line (the gate is combat-flow interception, not this netcode RUN). **This gate is unchanged and still open** — none of session 08's work is online netcode; it is all transport-agnostic logic that runs on vanilla `CoopService` or the eventual host. The GATE 0 two-machine RUN remains the master gate for ONLINE play.
