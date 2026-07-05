extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  ReviveLogic  (pure state machine for the Revive loop)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free heart of 02_Design/Systems/Revive_System.md:
# the DOWNED bleed-out / hold-to-revive state machine, the wave-band tuning, and
# party-wipe detection. The runtime that INTERCEPTS the vanilla death flow (divert
# 0 HP into DOWNED), the downed-body entity/visual, and the channel-bar UI are
# genuinely game-gated (ADR-016) — but this state machine is the bug-prone core,
# so it is built + unit-tested now (content/systems/test_logic.gd) exactly like the
# netcode: verified logic waiting to be wired, not a liability written blind.
#
# State machine (per player, keyed by id, never assume player 0):
#   ALIVE --hp<=0--> DOWNED --reviver holds--> REVIVING --channel done--> ALIVE
#   DOWNED/REVIVING --bleed-out hits 0--> DEAD_THIS_WAVE --wave end--> ALIVE
#   no ALIVE player left --> party wipe (run over)
#
# DESIGN DECISION baked in here (flag for Ian, a TUNE-level flip): the bleed-out
# clock keeps running DURING the revive channel, so a rescue is a genuine race
# against the timer (channel completion still wins if it lands on the same tick).
# The alternative (channeling pauses bleed-out) would guarantee any started revive
# succeeds; that is a one-line change in tick_downed if playtests prefer it.
# =============================================================================

# --- states -------------------------------------------------------------------
const ALIVE := 0
const DOWNED := 1
const REVIVING := 2
const DEAD_THIS_WAVE := 3

# --- tuning (starting values from the spec table; TUNE) -----------------------
const RETURN_HP_PCT := 40      # revived players return at 40% max HP
const IFRAME_SEC := 1.0        # brief invulnerability on return


# Bleed-out seconds for a wave (short waves early, tense late). Bands from the spec.
static func bleed_out_for_wave(wave: int) -> float:
	if wave <= 5:
		return 20.0
	elif wave <= 12:
		return 15.0
	return 10.0


# Hold-to-revive channel seconds for a wave (longer late, so late saves are harder).
static func channel_time_for_wave(wave: int) -> float:
	if wave <= 5:
		return 2.0
	elif wave <= 12:
		return 2.5
	return 3.0


# HP a revived player returns with (at least 1, so a revive is never a no-op).
static func return_hp(max_hp: int) -> int:
	return int(max(1, floor(float(max_hp) * float(RETURN_HP_PCT) / 100.0)))


# Advance one downed player's state by `delta`. Inputs are the current
# bleed/channel values and whether a valid reviver is currently in range and
# channeling. Returns the next snapshot. Channel progress accumulates only while
# a reviver is in range and PAUSES (never resets) when they leave (spec v1, kinder
# and easier to read). Revive completion is checked BEFORE bleed-out death, so a
# channel that lands on the same tick the timer expires still saves the player.
static func tick_downed(bleed_remaining: float, channel_progress: float, delta: float, reviver_in_range: bool, channel_time: float) -> Dictionary:
	var bleed = max(0.0, bleed_remaining - delta)
	var channel = channel_progress
	if reviver_in_range:
		channel += delta

	if channel >= channel_time:
		return { "state": ALIVE, "bleed_remaining": bleed, "channel_progress": channel, "revived": true, "dead_this_wave": false }
	if bleed <= 0.0:
		return { "state": DEAD_THIS_WAVE, "bleed_remaining": 0.0, "channel_progress": channel, "revived": false, "dead_this_wave": true }

	var state = REVIVING if reviver_in_range else DOWNED
	return { "state": state, "bleed_remaining": bleed, "channel_progress": channel, "revived": false, "dead_this_wave": false }


# Party wipe (run over) iff no player is ALIVE. A REVIVING player is still downed
# (being rescued), a DEAD_THIS_WAVE player is out until wave end; only an ALIVE
# player keeps the run going. Matches vanilla's "run ends when no live players."
static func has_live_player(states: Array) -> bool:
	for s in states:
		if s == ALIVE:
			return true
	return false


static func is_party_wipe(states: Array) -> bool:
	return not has_live_player(states)


# Wave-end soft catch-up: a player who bled out this wave auto-revives for the
# next wave (so one death never spirals a run). Other states are unchanged.
static func wave_end_state(state: int) -> int:
	if state == DEAD_THIS_WAVE:
		return ALIVE
	return state
