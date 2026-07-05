---
tags: [design, system]
type: spec
status: draft
---
# System Spec — Revive Loop v1

**Status:** designed; PASS. Implementation is genuinely game-gated (death-flow interception + downed entity/UI + 2-player verify), not merely GATE-0-gated. See the anchor below. · **Phase:** 1 · **Owner:** Director

> Transport-agnostic. This design is identical whether the game ships online (ADR-005) or falls back to shared-screen. Online adds only that the state changes are host-authoritative reliable events; the player-facing design does not change. Written now because content design is not blocked by the netcode RUN.

## Implementation anchor (from the decompile, 2026-07-04)
This is a genuinely new mechanic, not a script-only layer, so it is correctly game-gated (ADR-016):
- **Vanilla has no in-wave revive.** In co-op, `main.gd:_on_player_died(p_player, args)` hides the player's life bar and continues the run only while `_get_live_players()` is non-empty; a dead player is **out for the whole run**, and the run ends (`clean_up_room` + `reset_and_save_new_run_state`) only when every player is dead. So DOWNED does not exist in vanilla; we add it.
- **Intercept point:** the player's `died` signal is wired in `main.gd` (`_players[i].connect("died", self, "_on_player_died")`, ~line 1416). To create DOWNED we must divert *before* the player counts as not-live: either extend `player.gd` death handling to enter a downed state instead of dying, or gate `_on_player_died` so the player is not treated as dead while a revive is possible. Reversing a completed vanilla death (freed node) is the trap to avoid; prefer preventing the death and simulating DOWNED.
- **Live-player truth:** reuse `main._get_live_players()` / `RunData.is_coop_run` rather than a shadow count. Party-wipe = `_get_live_players()` empty, which already ends the run.
- **Why the game is required to build (not just verify):** this needs death-flow surgery, a downed body visual/entity (scene + art), and a hold-to-revive prompt UI (scene). None are pure logic like the Co-op Items were, so writing it blind would be a liability. Build it live at the dev box.

## Purpose
The signature co-op beat: a downed teammate you sprint across a field of enemies to save. Serves pillar 1 (coordination: you must physically reach them) and pillar 3 (stories: the near-death rescue is the moment players retell). This is the first system of the Phase 1 vertical slice.

## Player-facing loop
1. A player's HP hits 0. They do not die: they go **DOWNED**, dropping to a slow crawling, bleeding-out state.
2. A **bleed-out timer** starts (scales with wave, see below). The downed player can crawl slowly toward safety and ping "revive me", but cannot attack.
3. A standing teammate reaches them and **holds a revive channel** (stay within a small radius for the channel time) while unable to attack. Moving out of radius pauses it.
4. On success: the downed player returns at **partial HP** (about 40 percent) with a brief invulnerability window and a clear rescue effect.
5. If the timer expires first: that player is **dead for the wave**, then **auto-revives at wave end** at reduced HP. This soft catch-up keeps one death from spiralling a run (Brotato waves are short).
6. **Party wipe** (run over) only if every player is downed at the same time. One player alive can still save the run.

## States and transitions
ALIVE -> DOWNED (hp <= 0) -> REVIVING (a teammate is channeling) -> ALIVE (channel completes)
DOWNED -> DEAD_THIS_WAVE (bleed-out hits 0) -> ALIVE (wave-end auto-revive)
ALL players DOWNED simultaneously -> RUN OVER

## Tuning (starting values, expect playtest changes)
| Wave band | Bleed-out timer | Revive channel |
|---|---|---|
| 1 to 5 | 20 s | 2.0 s |
| 6 to 12 | 15 s | 2.5 s |
| 13 to 20 | 10 s | 3.0 s |
Revive returns the player at 40 percent max HP with about 1 s of invulnerability.

## UI surfaces (all bound by UX_Readability_Standards)
- **Downed marker + bleed-out ring** on the downed player, in that player's identity color. Reads instantly as "friendly in trouble", never as a hazard.
- **Screen-edge arrow** pointing to a downed teammate who is off screen (critical in a crowd).
- **Revive channel bar** above the reviver while channeling, plus a matching fill on the downed player.
- **"Revive me" ping** auto-fires when a player goes down.
- Distinct audio cues for: went down, channel start, revive success, bleed-out warning (last few seconds). Every audio cue has a visual twin.

## Edge cases
- Two players down not-simultaneously: the second-to-fall has a window to be saved if a third revives, or if the first is revived and then rescues. Wipe triggers only on all-down-at-once.
- Downed during a boss: same rules; the shorter late-game bleed-out already makes this tense.
- Revive interrupted (reviver leaves radius or is downed): channel pauses and can resume; it does not reset to zero in v1 (kinder, and less fiddly to read).
- Multiple revivers: v1 does not stack channel speed (keeps it simple; revisit as an item later).
- Online only (does not change design): DOWNED / REVIVING / success are host-authoritative reliable events; the bleed-out timer runs on the host; the channel is host-validated. Shared-screen needs none of that.

## Data / state model
Per-player (never assume player 0): `state` enum, `bleed_out_remaining: float`, `downed_pos: Vector2`, `reviver_id`, `channel_progress: float`. Fail soft: if revive logic errors, the player should default to standing rather than soft-locking the run.

## Pillar Test
- [x] **Coordination:** you must physically go rescue. Strongly co-op.
- [x] **Readability:** passes only if the downed marker, channel bar, and reserved danger colors are nailed. Flagged as a build-time risk, not a design flaw.
- [x] **Story:** the rescue-across-the-swarm moment is the whole point.
- [x] **Seamlessness:** revive is a familiar genre mechanic; it must match Brotato's UI and feel exactly.
- [x] **Simplicity:** one sentence ("if a teammate goes down, run over and hold to bring them back").
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] A downed player can be revived by a teammate and returns at partial HP with brief i-frames.
- [ ] Bleed-out expiry sends the player to wave-end auto-revive, not a permanent death.
- [ ] All players down at once ends the run; one player alive can still recover it.
- [ ] Downed marker, off-screen arrow, and channel bar are readable with 100+ enemies present.
- [ ] Distinct, twinned audio + visual cues for down, channel, success, and bleed-out warning.

## Implementation notes (for after GATE 0 resolves)
Hook player death via a ModLoader script extension on the vanilla player/health path to divert 0 HP into DOWNED instead of death (annotate `# VANILLA-COUPLING:`). Add a revive interaction area. Keep all state per-player. Do not edit vanilla files.
