extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  CoopCharactersLogic  (pure logic, the 6 co-op characters)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free decision core for the six co-op characters
# of the Coop_Expansion_Brief. Same contract as the archetype logic (link / guard /
# mend): the pure "given this co-op state, what happens?" math lives here and runs
# headless (content/systems/test_logic.gd); the Brotato-facing runtime is a thin,
# guarded shell that maps these decisions onto vanilla APIs.
#
# Each character's signature is worthless solo (Design Pillar 1): every function
# takes an explicit partner/ally guard and no-ops without one.
#
#   1. Beacon       : plants a totem only ALLIES (not the Beacon) benefit from.
#   2. Chainbound   : a chain between the partners shreds enemies that cross it.
#   3. Quartermaster: overflows materials, gifting a share to the partner.
#   4. Vanguard     : stronger the more enemies stand BETWEEN the two partners.
#   5. Echo         : each wave mirrors the partner's strongest weapon class.
#   6. Sentinel     : projects a decaying shield onto the LOWEST ally, never self.
#
# Character ids (must match content/registry.gd):
#   sprout_char_beacon / _chainbound / _quartermaster / _vanguard / _echo / _sentinel
# =============================================================================

# --- tuning (TUNE; tests assert the LOGIC, not the balance) -------------------
# 1. Beacon
const BEACON_TOTEM_RADIUS := 180.0    # allies within this of the totem are buffed
const BEACON_TOTEM_DMG_PCT := 20      # +Damage the totem grants allies
const BEACON_TOTEM_AS_PCT := 15       # +Attack Speed the totem grants allies
const BEACON_TOTEM_COOLDOWN := 8.0    # seconds between re-plants

# 2. Chainbound
const CHAIN_HALF_WIDTH := 26.0        # an enemy within this of the chain line is "on it"
const CHAIN_DMG_PER_TICK := 4         # damage dealt to each on-chain enemy per damage tick

# 3. Quartermaster
const QM_GIFT_PCT := 40               # % of the Quartermaster's harvested materials gifted to the partner

# 4. Vanguard
const VANGUARD_BAND_HALF_WIDTH := 60.0  # the corridor between the partners
const VANGUARD_DMG_PER_ENEMY := 6       # +Damage per enemy in the corridor
const VANGUARD_ENEMY_CAP := 5           # counts at most this many (cap +30%)

# 5. Echo
const ECHO_MIRROR_PCT := 25           # +% to the mirrored weapon class each wave

# 6. Sentinel
const SENTINEL_SHIELD_MAX := 10       # shield refreshed onto the lowest ally
const SENTINEL_DECAY_PER_SEC := 2.0   # how fast that shield bleeds off


# =============================================================================
# Shared geometry: perpendicular distance from a point to a segment, and the
# projection parameter t in [0,1] telling whether the foot of that perpendicular
# lies BETWEEN the endpoints (t clamped). Returns { "dist": float, "t": float }.
# =============================================================================
static func point_segment(p: Vector2, a: Vector2, b: Vector2) -> Dictionary:
	var ab = b - a
	var len2 = ab.dot(ab)
	if len2 <= 0.0001:
		# Degenerate segment (endpoints coincide): distance to the point a.
		return { "dist": p.distance_to(a), "t": 0.0 }
	var t = (p - a).dot(ab) / len2
	var tc = clamp(t, 0.0, 1.0)
	var foot = a + ab * tc
	return { "dist": p.distance_to(foot), "t": t }


# Indices of `points` (Dictionary idx -> Vector2) within `half_width` of segment
# a..b AND whose projection falls between the endpoints (0 <= t <= 1). Shared by
# Chainbound (who gets shredded) and Vanguard (who is "between us"). Order-stable
# by ascending index for deterministic co-op results.
static func in_segment_band(a: Vector2, b: Vector2, points: Dictionary, half_width: float) -> Array:
	var out := []
	var keys = points.keys()
	keys.sort()
	for k in keys:
		var r = point_segment(points[k], a, b)
		if r["dist"] <= half_width and r["t"] >= 0.0 and r["t"] <= 1.0:
			out.append(k)
	return out


# --- 1. Beacon ----------------------------------------------------------------
# May the Beacon plant a fresh totem? (cooldown gate). t_since = seconds since the
# last plant.
static func beacon_should_place(t_since: float, has_ally: bool) -> bool:
	return has_ally and t_since >= BEACON_TOTEM_COOLDOWN


# Ally indices standing within the totem's radius, EXCLUDING the Beacon itself
# (the totem is useless to its planter, pillar 1). positions: idx -> Vector2.
static func beacon_totem_targets(totem_pos: Vector2, positions: Dictionary, beacon_idx: int) -> Array:
	var out := []
	var keys = positions.keys()
	keys.sort()
	for k in keys:
		if k == beacon_idx:
			continue
		if totem_pos.distance_to(positions[k]) <= BEACON_TOTEM_RADIUS:
			out.append(k)
	return out


# The buff an in-range ally receives from the totem (logical-stat map).
static func beacon_totem_buff() -> Dictionary:
	return { "damage": BEACON_TOTEM_DMG_PCT, "attack_speed": BEACON_TOTEM_AS_PCT }


# --- 2. Chainbound ------------------------------------------------------------
# Enemy indices on the chain between the two partners (a..b). Solo -> caller passes
# has_partner=false and gets an empty result (no chain without a second anchor).
static func chainbound_hits(has_partner: bool, a: Vector2, b: Vector2, enemy_positions: Dictionary) -> Array:
	if not has_partner:
		return []
	return in_segment_band(a, b, enemy_positions, CHAIN_HALF_WIDTH)


# --- 3. Quartermaster ---------------------------------------------------------
# How many of `materials_gained` are gifted to the partner (floored). The
# Quartermaster keeps the remainder. Solo -> no partner -> 0 gifted (keeps all,
# but the kit's weak trigger makes that a poor solo pick by design).
static func quartermaster_gift(has_partner: bool, materials_gained: int) -> int:
	if not has_partner or materials_gained <= 0:
		return 0
	return int(floor(float(materials_gained) * QM_GIFT_PCT / 100.0))


# --- 4. Vanguard --------------------------------------------------------------
# +Damage for the Vanguard scaled by the number of enemies standing in the
# corridor between the Vanguard (a) and the partner (b). Solo -> {}.
static func vanguard_desired(has_partner: bool, a: Vector2, b: Vector2, enemy_positions: Dictionary) -> Dictionary:
	if not has_partner:
		return {}
	var between = in_segment_band(a, b, enemy_positions, VANGUARD_BAND_HALF_WIDTH).size()
	if between <= 0:
		return {}
	var counted = int(min(between, VANGUARD_ENEMY_CAP))
	return { "damage": VANGUARD_DMG_PER_ENEMY * counted }


# --- 5. Echo ------------------------------------------------------------------
# The partner's dominant weapon class from a list of class ids (e.g.
# ["melee","ranged","ranged"]). Ties break to the FIRST class seen at the top
# count, for determinism. Returns "" when there is nothing to mirror (solo / no
# partner weapons).
static func echo_dominant_class(partner_weapon_classes: Array) -> String:
	if partner_weapon_classes.size() == 0:
		return ""
	var counts := {}
	var order := []
	for c in partner_weapon_classes:
		if not counts.has(c):
			counts[c] = 0
			order.append(c)
		counts[c] += 1
	var best := ""
	var best_n := -1
	for c in order:
		if counts[c] > best_n:
			best_n = counts[c]
			best = c
	return best


# The logical-stat buff Echo gains for mirroring `weapon_class` (maps to the
# class's damage stat in the runtime). Empty when there is nothing to mirror.
static func echo_desired(weapon_class: String) -> Dictionary:
	if weapon_class == "":
		return {}
	return { "mirror_class": weapon_class, "pct": ECHO_MIRROR_PCT }


# --- 6. Sentinel --------------------------------------------------------------
# The index of the lowest-HP ally (EXCLUDING the Sentinel itself), or -1 if there
# is no eligible ally. hp_fracs: idx -> fraction in [0,1]. Ties break to the
# lowest index, deterministically. A fully-dead ally (<= 0) is still eligible only
# if some living target does not exist; we skip <= 0 so the shield is not wasted
# on an out-of-run player.
static func sentinel_lowest_ally(hp_fracs: Dictionary, sentinel_idx: int) -> int:
	var best := -1
	var best_frac := INF
	var keys = hp_fracs.keys()
	keys.sort()
	for k in keys:
		if k == sentinel_idx:
			continue
		var f = float(hp_fracs[k])
		if f <= 0.0:
			continue
		if f < best_frac:
			best_frac = f
			best = k
	return best


# Decay a projected shield by one dt step (never below 0). The runtime refreshes
# it back to SENTINEL_SHIELD_MAX on the chosen ally each interval.
static func sentinel_decay(current: float, dt: float) -> float:
	return max(current - SENTINEL_DECAY_PER_SEC * dt, 0.0)
