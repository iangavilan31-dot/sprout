extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  CoopWeaponsLogic  (pure logic, the 7 combo weapons)
# -----------------------------------------------------------------------------
# The transport-agnostic co-op VERB math for the 7 combo weapons of the
# Coop_Expansion_Brief. Same contract as the Relay Blaster pattern: the "given
# this co-op state, what does the weapon do?" decision lives here and is
# headless-tested (content/systems/test_logic.gd); the weapon .tscn scenes +
# projectiles + art are the gated shells that consume these decisions.
#
#   7.  Chain Coil    : arcs bonus lightning only to enemies the PARTNER hits too.
#   8.  Hook Whip     : yanks an enemy into the partner's line of fire.
#   9.  Shield Lantern: instead of firing, projects a moving shield onto the partner.
#   10. Relay Mortar  : you lob shells; the partner's shots detonate them midair.
#   11. Harmony Blades: attack speed ramps the closer the partner fights beside you.
#   12. Supply Drone  : auto-tosses heal bursts to the partner on a cadence.
#   13. Pact Cannon   : huge damage costs YOUR HP, refunded as partner lifesteal.
#
# Each verb references the partner, so every weapon is a dead stick solo (pillar 1).
# =============================================================================

# --- 7. Chain Coil ------------------------------------------------------------
# Bonus lightning arcs only to enemies BOTH players are currently hitting (the
# synchronized fry). Returns the intersection of the two hit-id lists, dedup'd and
# index-stable. Solo (partner list empty) -> no shared targets.
static func chain_coil_targets(my_hit_ids: Array, partner_hit_ids: Array) -> Array:
	var partner_set := {}
	for id in partner_hit_ids:
		partner_set[id] = true
	var out := []
	var seen := {}
	for id in my_hit_ids:
		if partner_set.has(id) and not seen.has(id):
			seen[id] = true
			out.append(id)
	return out


# --- 8. Hook Whip -------------------------------------------------------------
# The destination an enemy is yanked to: a point `stand_off` px in front of the
# partner along the partner's aim, so the enemy lands in the partner's line of
# fire. Returns the world position to pull the enemy to.
static func hook_yank_dest(partner_pos: Vector2, partner_aim_dir: Vector2, stand_off: float) -> Vector2:
	var dir = partner_aim_dir
	if dir.length() <= 0.0001:
		return partner_pos
	return partner_pos + dir.normalized() * stand_off


# --- 9. Shield Lantern --------------------------------------------------------
# The Lantern does not fire; while raised it projects a shield onto the partner.
# Returns the shield value to hold on the partner (0 when lowered / solo).
const LANTERN_SHIELD := 12

static func lantern_shield_amount(raised: bool, has_partner: bool) -> int:
	if not raised or not has_partner:
		return 0
	return LANTERN_SHIELD


# --- 10. Relay Mortar ---------------------------------------------------------
# Does the partner's shot detonate an airborne shell? True when the shot passes
# within `radius` of the shell (the timed airburst).
static func mortar_detonates(shell_pos: Vector2, shot_pos: Vector2, radius: float) -> bool:
	return shell_pos.distance_to(shot_pos) <= radius


# The airburst radius scales up a bit with how long the shell has been airborne
# (a well-timed late detonation is bigger). Capped.
static func mortar_blast_radius(airborne_time: float, base: float, per_sec: float, cap: float) -> float:
	return min(base + max(airborne_time, 0.0) * per_sec, cap)


# --- 11. Harmony Blades -------------------------------------------------------
# +Attack Speed that ramps the CLOSER the partner fights (the back-to-back
# blender). Full bonus at/under `close_dist`, fading to 0 by `far_dist`. Solo ->
# no partner -> {} (dead stick).
const HARMONY_MAX_AS_PCT := 40
const HARMONY_CLOSE_DIST := 60.0
const HARMONY_FAR_DIST := 260.0

static func harmony_desired(has_partner: bool, partner_dist: float) -> Dictionary:
	if not has_partner:
		return {}
	if partner_dist <= HARMONY_CLOSE_DIST:
		return { "attack_speed": HARMONY_MAX_AS_PCT }
	if partner_dist >= HARMONY_FAR_DIST:
		return {}
	# Linear falloff between close and far.
	var span = HARMONY_FAR_DIST - HARMONY_CLOSE_DIST
	var frac = 1.0 - (partner_dist - HARMONY_CLOSE_DIST) / span
	var pct = int(round(HARMONY_MAX_AS_PCT * frac))
	if pct <= 0:
		return {}
	return { "attack_speed": pct }


# --- 12. Supply Drone ---------------------------------------------------------
# The drone tosses a heal burst to the partner on a fixed cadence. Should it toss
# this tick? (t_since = seconds since the last toss.)
const DRONE_CADENCE := 4.0
const DRONE_HEAL := 6

static func drone_should_toss(has_partner: bool, t_since: float, cadence: float = DRONE_CADENCE) -> bool:
	return has_partner and t_since >= cadence


static func drone_heal_amount() -> int:
	return DRONE_HEAL


# --- 13. Pact Cannon ----------------------------------------------------------
# A huge hit that costs YOUR HP, refunded to the PARTNER as lifesteal ("I bleed,
# you heal"). Returns { "damage": int, "hp_cost": int, "partner_heal": int }.
# hp_cost is a % of the shot's damage; partner_heal is a % of that cost.
const PACT_HP_COST_PCT := 20
const PACT_PARTNER_LIFESTEAL_PCT := 150   # partner heals 150% of the HP you spent

static func pact_fire(base_damage: int, has_partner: bool) -> Dictionary:
	var dmg = max(base_damage, 0)
	var cost = int(floor(float(dmg) * PACT_HP_COST_PCT / 100.0))
	# Solo, the drawback stays (you still bleed) but nobody is healed -> a bad pick.
	var heal = 0
	if has_partner:
		heal = int(floor(float(cost) * PACT_PARTNER_LIFESTEAL_PCT / 100.0))
	return { "damage": dmg, "hp_cost": cost, "partner_heal": heal }
