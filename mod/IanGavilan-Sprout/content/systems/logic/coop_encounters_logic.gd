extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  CoopEncountersLogic  (pure logic, co-op enemies + bosses)
# -----------------------------------------------------------------------------
# The transport-agnostic co-op VERB math for the 5 new co-op enemies and 4 new
# co-op bosses of the Coop_Expansion_Brief. Same contract as the existing enemy
# verbs (logic/bulwark_logic.gd, logic/clinger_logic.gd): the "given this co-op
# state, what does the encounter do?" decision lives here and is headless-tested
# (content/systems/test_logic.gd); the enemy/boss .tscn scenes + AI + art are the
# gated shells that consume these decisions.
#
# ENEMIES
#  22. Splitter Twins : two linked enemies revive each other unless BOTH die close.
#  23. Warden         : shields the pack around it; kill it to expose them.
#  24. Grappler       : drags a player AWAY from the partner to break formation.
#  25. Siphon         : drains a player unless the PARTNER cuts the beam.
#  26. Mirror         : only ONE player's angle damages it; the other reflects.
# BOSSES
#  27. Gemini         : two bodies, one shared HP bar.
#  28. The Maw        : swallows a player; the partner shoots them out before a timer.
#  29. Metronome      : armored except on a shared beat both must strike together.
#  30. The Tribunal   : three phases, each a different co-op verb.
#
# All are co-op-defined: each verb references the second player, so none of these
# encounters is meaningful (or fair) in the solo sense (Design Pillar 1).
# =============================================================================

# --- shared geometry ----------------------------------------------------------
# Perpendicular distance from point p to segment a..b, with the clamped-projection
# parameter t. (Local copy so this file stays standalone-testable.)
static func point_segment(p: Vector2, a: Vector2, b: Vector2) -> Dictionary:
	var ab = b - a
	var len2 = ab.dot(ab)
	if len2 <= 0.0001:
		return { "dist": p.distance_to(a), "t": 0.0 }
	var t = (p - a).dot(ab) / len2
	var tc = clamp(t, 0.0, 1.0)
	return { "dist": p.distance_to(a + ab * tc), "t": t }


# =============================================================================
# ENEMIES
# =============================================================================

# 22. Splitter Twins: the pair only STAYS dead if both die within `window`
# seconds of each other (the focus-fire count-off). Otherwise the survivor
# revives its twin. death_a / death_b are death timestamps, or < 0 if still alive.
const TWINS_WINDOW := 1.5

static func twins_stay_dead(death_a: float, death_b: float, window: float = TWINS_WINDOW) -> bool:
	if death_a < 0.0 or death_b < 0.0:
		return false  # one is still alive; no permanent death yet
	return abs(death_a - death_b) <= window


# Given one twin just died at `now`, should the OTHER twin revive it? Only if the
# other is alive and this death is NOT part of a synchronized double-kill.
static func twin_should_revive(now: float, other_alive: bool, other_death: float, window: float = TWINS_WINDOW) -> bool:
	if not other_alive:
		return false
	if other_death >= 0.0 and abs(now - other_death) <= window:
		return false
	return true


# 23. Warden: enemy indices within the Warden's aura that share its shield. Kill
# the Warden (warden_alive=false) and the whole pack is exposed (empty set).
const WARDEN_AURA_RADIUS := 160.0

static func warden_shielded(warden_alive: bool, warden_pos: Vector2, enemy_positions: Dictionary, radius: float = WARDEN_AURA_RADIUS) -> Array:
	var out := []
	if not warden_alive:
		return out
	var keys = enemy_positions.keys()
	keys.sort()
	for k in keys:
		if warden_pos.distance_to(enemy_positions[k]) <= radius:
			out.append(k)
	return out


# 24. Grappler: the drag applied to `victim`, pulling it directly AWAY from the
# partner (to rip the formation apart). Returns a displacement Vector2.
static func grapple_pull(victim_pos: Vector2, partner_pos: Vector2, strength: float) -> Vector2:
	var away = victim_pos - partner_pos
	if away.length() <= 0.0001:
		return Vector2.ZERO  # coincident; no defined direction
	return away.normalized() * strength


# 25. Siphon: is the drain beam from `siphon` to `victim` CUT by the partner's
# body (the partner standing on the line breaks LOS)? block_radius is the
# partner's body radius. Returns true when blocked (drain stops).
static func siphon_beam_blocked(siphon_pos: Vector2, victim_pos: Vector2, partner_pos: Vector2, block_radius: float) -> bool:
	var r = point_segment(partner_pos, siphon_pos, victim_pos)
	return r["dist"] <= block_radius and r["t"] >= 0.0 and r["t"] <= 1.0


static func siphon_drains(beam_blocked: bool) -> bool:
	return not beam_blocked


# 26. Mirror: only the "vulnerable" player's angle damages it; the other's shots
# reflect. vulnerable_index is set by the encounter (e.g. alternates or is the
# player NOT currently being reflected).
static func mirror_takes_damage(shooter_index: int, vulnerable_index: int) -> bool:
	return shooter_index == vulnerable_index


# =============================================================================
# BOSSES
# =============================================================================

# 27. Gemini: two bodies, ONE shared HP pool. Damage to either body reduces the
# shared pool; the boss dies when it hits 0.
static func gemini_apply(pool: int, damage: int) -> int:
	return int(max(pool - max(damage, 0), 0))


static func gemini_defeated(pool: int) -> bool:
	return pool <= 0


# 28. The Maw: a player is swallowed; the PARTNER must deal `threshold` damage to
# the Maw before `limit` seconds elapse to shoot them out.
static func maw_rescued(damage_dealt: int, threshold: int) -> bool:
	return damage_dealt >= threshold


static func maw_timed_out(elapsed: float, limit: float) -> bool:
	return elapsed >= limit


# The swallowed player's fate this tick: "rescued" (freed), "lost" (timer expired
# first), or "pending" (still inside, keep shooting).
static func maw_state(damage_dealt: int, threshold: int, elapsed: float, limit: float) -> String:
	if maw_rescued(damage_dealt, threshold):
		return "rescued"
	if maw_timed_out(elapsed, limit):
		return "lost"
	return "pending"


# 29. Metronome: armored except during a shared beat window. The boss is
# vulnerable only when BOTH players land a hit within `window` seconds of the SAME
# beat. beat_period is the seconds between beats.
const METRONOME_WINDOW := 0.4

static func metronome_on_beat(now: float, beat_period: float, window: float = METRONOME_WINDOW) -> bool:
	if beat_period <= 0.0:
		return false
	var phase = fmod(now, beat_period)
	# On-beat if within `window` of the start (or just before the next) beat.
	return phase <= window or phase >= (beat_period - window)


# The synchronized crack: both strikes landed close together AND on a beat.
static func metronome_cracked(strike_a: float, strike_b: float, beat_now: bool, window: float = METRONOME_WINDOW) -> bool:
	if strike_a < 0.0 or strike_b < 0.0:
		return false
	return beat_now and abs(strike_a - strike_b) <= window


# 30. The Tribunal: three phases by remaining HP fraction, each a different co-op
# verb. Returns { "phase": int (0..2), "verb": String }.
static func tribunal_phase(hp_frac: float) -> Dictionary:
	if hp_frac > 0.66:
		return { "phase": 0, "verb": "flank" }            # split + hit from two sides
	elif hp_frac > 0.33:
		return { "phase": 1, "verb": "simultaneous_crack" } # both strike the core together
	else:
		return { "phase": 2, "verb": "protect_the_carrier" } # one carries, one defends
