---
tags: [reference, netcode, robustness, performance]
type: reference
status: living
---
# Robustness + Performance (Coop_Expansion_Brief C + D)

The proactive hardening + latency pass for the co-op expansion. Every pure-logic case has a headless regression test; game-coupled cases record the intended handling to wire at boot.

## (C) Latency + performance (optimize for 2 players first)
- **Hot-path item cache (DONE):** `CoopItemsSystem._tick_all` now caches `RunData.get_player_items(idx)` once per player per tick (was ~10 calls/player/tick across every item count + id list + best-partner match). Cache is built at the top of the tick and cleared at the end, so out-of-tick callers (`notify_revived`) still read live. Keeps the tick cost independent of the item fan-out. Verified: `test_runtime` 28/28 unchanged.
- **Tick cadence:** all systems tick at ~7 Hz (`TICK_INTERVAL 0.15`), reconciling only deltas via `TempStats` (idempotent), so per-tick work is bounded and does not scale with enemy count except where a mechanic explicitly reads enemies (Split Focus / Vanguard, guarded and cheap for a duo).
- **Design contracts (ratified by GATE 0):** client-side prediction for your OWN potato, host authority for enemies/RNG/damage/drops, enemy snapshots at 10 to 20 Hz quantized to whole pixels + interpolated ~100 ms behind, weapon fire as EVENTS not per-bullet replication. See [[Host_Authority_Contract]] + [[Movement_And_Feel]]. The `net/` layer (protocol/interp_buffer/reconcile/snapshot) implements these; `net/test_net.gd` = 31/31.
- **2-player specifics:** peer-to-peer host is one of the two players (no server hop), so afford a slightly higher snapshot rate + lag compensation + a "better connection hosts" pick.
- **Measure, don't guess:** the `spike_harness` bandwidth/RTT/interp HUD is the instrument for the GATE 0 run.

## (D) Robustness + bug hunt
Per the brief's checklist, with the handling decision and test status for each:

| Co-op edge case | Handling | Test |
|---|---|---|
| **Mod version mismatch** between installs | `net/version_handshake.gd`: exchange `{mod, protocol}` at lobby join; protocol or MAJOR mismatch is FATAL (refuse), MINOR/PATCH is a playable WARN; unreadable peer info fails soft to FATAL. | `net/test_net.gd` (9 cases) |
| **Shared-economy race** (both buy the last item / spend the last material) | `content/systems/logic/shared_economy_logic.gd`: host resolves requests sequentially against shared stock/purse; exactly one grant per unit, all-or-nothing spends, order is the deterministic tiebreak. Makes the both-succeed dupe impossible. | `test_logic.gd` (9 cases) |
| **Both players die on the same frame** (party wipe) | `logic/revive_logic.gd` `is_party_wipe` / `has_live_player`: a REVIVING player is not "live"; all-down is a wipe. Race where a channel lands the same tick as bleed-out resolves to revive-wins. | `test_logic.gd` (revive cases) |
| **Revive races** (bleed-out vs channel) | `logic/revive_logic.gd` `tick_downed`: channel pauses (not decays) out of range; simultaneous completion favors the revive. | `test_logic.gd` |
| **Effect / item double-apply on rejoin** | Every buff system reconciles applied-vs-desired per stat (`_reconcile` add/remove only the delta), so re-registering a player or a repeated tick converges, never double-stacks. | `test_runtime.gd` (same-stat stacking / idempotency) |
| **RNG / shop / drop desync** | Single seeded RNG stream on the host (design contract); clients request, host validates. Content reads vanilla co-op state rather than rolling its own. | GATE 0 run |
| **Player disconnect / alt-tab mid-wave** | Systems key state by `player_index` and guard every read (`is_instance_valid`, `tree_exiting` cleanup); a vanished player drops cleanly (buffs it granted are released next tick). Pause-vs-continue policy is a GATE 0 run decision. | partial (cleanup paths) |
| **Different framerates / resolutions / input devices** | Tick is time-based (`delta` accumulation), not frame-based; positions quantized to whole pixels for cross-resolution agreement; per-player input is already vanilla co-op. | design |

**Fail-soft everywhere:** every vanilla read is guarded so a bad read yields a no-op, never a crash (the mod must never crash the base game). New this session: caught a real boot-crash before it shipped — `remote` is a reserved RPC keyword in Godot 3.x and would have failed the script parse; the handshake parameter was renamed to `peer`.

## Status
Pure-logic hardening is built + green (`test_logic` 145/145, `test_net` 31/31, `test_runtime` 28/28 in Godot 3.5.3). The remaining cases (RNG/drop desync, disconnect pause-policy) are ratified by the GATE 0 two-machine run, not by a headless session. See [[Coop_Expansion_Brief]] and [[STATE]].
