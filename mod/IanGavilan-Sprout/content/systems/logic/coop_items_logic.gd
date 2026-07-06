extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  CoopItemsLogic  (pure logic for Co-op Items, Set 2)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free decision core for the second set of co-op
# items (02_Design/Content/Coop_Items_Set_2.md). Same class as Set 1: the items
# are data markers whose buffs are CONDITIONAL, so the runtime (coop_items.gd)
# ticks vanilla co-op state and applies/removes vanilla temp stats. This file
# owns ONLY the pure "given this co-op state, what buff is desired?" math, so it
# runs headless (content/systems/test_logic.gd) with no RunData / Keys / TempStats.
#
# Every function returns a plain Dictionary of LOGICAL stat name -> percent value
# ("damage" / "range" / "attack_speed" / "speed"). The runtime maps those names to
# the real vanilla stat hashes; keeping this file hash-free is what makes it
# testable and keeps the "which stat" decision in one obvious place.
#
# Design rule enforced here (see the Set 1 spec): every co-op item must be
# worthless without a partner. Each function below takes an explicit "a living
# partner exists" / "a partner slot existed" guard and returns an EMPTY buff when
# it is false, so none of these can ever be a stealth-solo power item.
#
# All returns are per-COPY scaled by `copies` (Brotato items stack), matching how
# CoopItemsSystem multiplies Set 1 magnitudes by copy count.
# =============================================================================

# --- tuning (TUNE; tests assert the LOGIC, not the balance) -------------------
const COVERING_FIRE_DMG_PCT := 12     # +Damage while spread out from the partner
const COVERING_FIRE_RANGE_PCT := 15   # +Range while spread out (reach across the gap)
const COVERING_FIRE_SPREAD_PX := 220.0  # "spread out": farther than this from the nearest ally
										# (Buddy System's in-range is 160px, so 160..220 is a
										#  neutral dead-band; you must commit to clump OR spread)

const KINDRED_PER_MATCH_PCT := 6      # +Damage per item TYPE you AND a partner both own

const LAST_STAND_DMG_PCT := 30        # comeback burst while you are the last one up
const LAST_STAND_ATTACK_SPEED_PCT := 20
const LAST_STAND_SPEED_PCT := 15


# --- Covering Fire (common): spread out -> +Damage +Range ---------------------
# The positioning MIRROR of Buddy System. Active only when a living partner exists
# and the nearest one is beyond the spread threshold (you are covering separate
# ground). Solo -> no living partner -> {} (dead pick), satisfying the co-op rule.
static func covering_fire_desired(has_living_partner: bool, nearest_partner_dist: float, copies: int) -> Dictionary:
	if copies <= 0 or not has_living_partner:
		return {}
	if nearest_partner_dist < COVERING_FIRE_SPREAD_PX:
		return {}
	return {
		"damage": COVERING_FIRE_DMG_PCT * copies,
		"range": COVERING_FIRE_RANGE_PCT * copies,
	}


# --- Kindred (uncommon): matching builds -> +Damage per shared item type -------
# Rewards shopping in tandem (ties into the shared-shop negotiation moment). Counts
# DISTINCT item ids present in BOTH lists (owning three of the same item is one
# "type", not three). Solo -> partner list is empty -> 0 -> {} (dead pick).
static func kindred_desired(my_item_ids: Array, partner_item_ids: Array, copies: int) -> Dictionary:
	if copies <= 0:
		return {}
	var matches := shared_type_count(my_item_ids, partner_item_ids)
	if matches <= 0:
		return {}
	return { "damage": KINDRED_PER_MATCH_PCT * matches * copies }


# Distinct item-type overlap between two ownership lists. Order-independent, and a
# duplicate held by either side still counts once (it is a TYPE match).
static func shared_type_count(a_ids: Array, b_ids: Array) -> int:
	var b_set := {}
	for id in b_ids:
		b_set[id] = true
	var counted := {}
	var n := 0
	for id in a_ids:
		if b_set.has(id) and not counted.has(id):
			counted[id] = true
			n += 1
	return n


# --- Last Stand (uncommon): last one up -> comeback burst ----------------------
# While a partner slot existed but every partner is down/dead and YOU are still
# alive, you get a large all-round combat burst to clutch the wave for both of you.
# Solo -> no partner slot ever existed -> {} (can never trigger), satisfying the
# co-op rule. In vanilla co-op a dead player is out for the run (ADR-016), so
# "all partners down" is a real, readable state now (no revive runtime needed).
static func last_stand_desired(partner_slot_existed: bool, all_partners_down: bool, self_alive: bool, copies: int) -> Dictionary:
	if copies <= 0 or not partner_slot_existed or not all_partners_down or not self_alive:
		return {}
	return {
		"damage": LAST_STAND_DMG_PCT * copies,
		"attack_speed": LAST_STAND_ATTACK_SPEED_PCT * copies,
		"speed": LAST_STAND_SPEED_PCT * copies,
	}


# --- merge helper -------------------------------------------------------------
# Sum any number of logical-stat buff dicts into one (so several items stacking on
# the same stat add up before the runtime reconciles it once). Pass an Array of
# Dictionaries; missing keys read as 0.
static func merge_desired(dicts: Array) -> Dictionary:
	var out := {}
	for d in dicts:
		if d == null:
			continue
		for key in d.keys():
			out[key] = int(out.get(key, 0)) + int(d[key])
	return out
