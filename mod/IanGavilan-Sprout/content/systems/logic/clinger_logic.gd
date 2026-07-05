extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  ClingerLogic  (pure logic for the Clinger's latch verb)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free core of 02_Design/Content/Clinger_Latcher.md:
# the mirror of the Bulwark. The Bulwark makes a duo coordinate on OFFENSE; the
# Clinger latches one potato and only the PARTNER can knock it off, forcing
# defensive back-watching ("get it off me!"). The defining rules are pure:
#   1. pick_latch_target — leaps onto the nearest UN-CLUNG player (one per player).
#   2. can_remove         — the partner frees you; your own weapons cannot (the
#      whole co-op point: damage-source id must differ from the victim id).
#   3. should_detach_solo — solo fail-soft: a lone victim is released on a timer so
#      the parasite is never an unremovable soft-lock (Non_Goals: no solo trap).
#
# The enemy scene/AI/art and the clung-marker + partner-prompt UI are game/art
# gated; this is the coordination rulebook, built + headless-tested
# (content/systems/test_logic.gd) so the eventual enemy extension is a thin driver.
# =============================================================================

# Nearest latch-able player, or -1. `candidates` are indices already filtered to
# alive + un-clung (one Clinger per player: an already-clung player is excluded so
# a second Clinger targets the free partner instead). Deterministic tie-break.
static func pick_latch_target(origin: Vector2, candidate_positions: Dictionary) -> int:
	var best := -1
	var best_dist := INF
	var keys := candidate_positions.keys()
	keys.sort()
	for idx in keys:
		var d = origin.distance_squared_to(candidate_positions[idx])
		if d < best_dist:
			best_dist = d
			best = idx
	return best


# A latch is valid only onto a currently free player (enforces one-per-player).
static func can_latch(target_idx: int, clung_victims: Dictionary) -> bool:
	return target_idx >= 0 and not clung_victims.has(target_idx)


# The core co-op rule: a Clinger is removed only by damage from a DIFFERENT player
# than the one it is riding. The victim's own weapons cannot shake it off.
static func can_remove(damage_source_index: int, victim_index: int) -> bool:
	return damage_source_index != victim_index


# Solo fail-soft: with no partner to help, a latched Clinger detaches on a timer.
static func should_detach_solo(latched_seconds: float, detach_after: float, is_solo: bool) -> bool:
	return is_solo and latched_seconds >= detach_after
