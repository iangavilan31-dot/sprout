extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  BulwarkLogic  (pure logic for the Bulwark's pincer verb)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free core of 02_Design/Content/Bulwark_Flanker.md:
# the co-op-exclusive enemy that always faces the NEAREST potato so a duo must
# split into bait (hold its facing) + damage (circle to the exposed back). The
# whole puzzle is three pure functions:
#   1. nearest_index  — who it faces (deterministic tie-break so host+client agree).
#   2. step_facing     — capped turn toward that target (the turn cap is what gives
#      the flanker a real window; it cannot instantly snap 180 degrees).
#   3. damage_multiplier — front arc heavily reduced, exposed back full (+bonus).
#      This is the "hit the back" verb that teaches the mechanic in one encounter.
#
# The enemy scene, AI base, and art are genuinely game/editor/art-gated; this is
# the bug-prone geometry, built + headless-tested (content/systems/test_logic.gd)
# so the eventual enemy script extension is a thin driver over verified math.
# Angles are radians; positions are Vector2 (a core type, available headless).
# =============================================================================

# Index of the nearest position to `origin`, or -1 if none. Ties break to the
# LOWEST index so the host and every client resolve the same facing target
# (the spec's determinism requirement).
static func nearest_index(origin: Vector2, positions: Dictionary) -> int:
	var best := -1
	var best_dist := INF
	var keys := positions.keys()
	keys.sort()  # ascending index -> deterministic tie-break
	for idx in keys:
		var d = origin.distance_squared_to(positions[idx])
		if d < best_dist:
			best_dist = d
			best = idx
	return best


# Rotate `current` toward `target` by at most turn_rate*delta, along the SHORTEST
# arc. Snaps to target once within one step. Returns a normalized [-PI, PI) angle.
static func step_facing(current: float, target: float, turn_rate: float, delta: float) -> float:
	var diff = _norm(target - current)
	var max_step = turn_rate * delta
	if abs(diff) <= max_step:
		return _norm(target)
	return _norm(current + sign(diff) * max_step)


# True if a hit arriving from world-direction `hit_angle` lands on the front arc
# (within front_arc_deg, centered on `facing`).
static func is_front_hit(facing: float, hit_angle: float, front_arc_deg: float) -> bool:
	var half = deg2rad(front_arc_deg) / 2.0
	return abs(_norm(hit_angle - facing)) <= half


# Damage multiplier for a hit given the Bulwark's facing: front arc is reduced by
# front_reduction_pct (a slog, never immunity, so solo never soft-locks), the
# exposed back takes full damage plus an optional back_bonus_pct (juicier flank).
static func damage_multiplier(facing: float, hit_angle: float, front_arc_deg: float, front_reduction_pct: float, back_bonus_pct: float = 0.0) -> float:
	if is_front_hit(facing, hit_angle, front_arc_deg):
		return max(0.0, 1.0 - front_reduction_pct / 100.0)
	return 1.0 + back_bonus_pct / 100.0


# Normalize an angle to [-PI, PI).
static func _norm(a: float) -> float:
	return wrapf(a, -PI, PI)
