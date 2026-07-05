extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  SynergyLogic  (pure logic for Shared Progression)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free core of 02_Design/Systems/Shared_Progression.md.
# Vanilla co-op already shares materials + XP, but each build is an island; this
# recognizes when two builds COMBINE and names the team synergy, rewarding through
# the build power that already exists (never a new stat or currency).
#
# Two pure pieces, both headless-testable (content/systems/test_logic.gd):
#   1. A data-driven RULE TABLE. A rule is pure data: conditions on "my" build and
#      on my "partner's" build -> a named synergy. New archetypes/items add a row,
#      no code change (the spec's "keep the synergy table data-driven" requirement).
#   2. The EVALUATOR. Given two build summaries (plain dicts, no Brotato types),
#      return the directional synergies + symmetric team warnings for the pair.
#
# The runtime (team_synergy.gd) builds the summaries from real vanilla reads and
# owns the debounce/one-shot-cue state; this file owns only the pure matching.
#
# A build summary is a plain Dictionary, e.g.:
#   { "archetype": "conduit", "damage": 20, "attack_speed": 65,
#     "max_hp": 4, "armor": 0, "life_steal": 10, "engineering": 0 }
# Missing keys read as 0 / "" so partial summaries never error (fail soft).
# =============================================================================

# --- tuning thresholds (TUNE; the tests assert the MATCHING, not the balance) --
const AS_CARRY_MIN := 50      # attack-speed % that marks an attack-speed carry
const DMG_CARRY_MIN := 60     # damage % that marks a damage carry
const FRAGILE_HP_MAX := 5     # bonus max-HP at/below which a partner reads "glass"
const LIFESTEAL_MIN := 8      # life-steal that marks a sustain build
const LOW_DMG_MAX := 15       # damage % at/below which a build is not a kill button

# --- the rule table -----------------------------------------------------------
# Directional: "self" is the actor archetype, "partner" is who they enable.
# Condition keys: "archetype" (equality), "<stat>_min" (>=), "<stat>_max" (<=).
const DIRECTIONAL_RULES := [
	{
		"id": "feed_the_muzzle", "name": "Feed the Muzzle",
		"self": { "archetype": "conduit" },
		"partner": { "attack_speed_min": AS_CARRY_MIN },
	},
	{
		"id": "life_conduit", "name": "Life Conduit",
		"self": { "archetype": "conduit" },
		"partner": { "life_steal_min": LIFESTEAL_MIN },
	},
	{
		"id": "human_shield", "name": "Human Shield",
		"self": { "archetype": "anchor" },
		"partner": { "damage_min": DMG_CARRY_MIN, "max_hp_max": FRAGILE_HP_MAX },
	},
	{
		"id": "field_medic", "name": "Field Medic",
		"self": { "archetype": "medic" },
		"partner": { "damage_min": DMG_CARRY_MIN },
	},
]

# Symmetric team warnings (evaluated once per pair, order-independent). The spec
# explicitly wants the readout to surface "who is your damage?" when a pair has
# no kill button (two low-damage kits is a trap, per the archetype anti-synergies).
const TEAM_WARNINGS := [
	{
		"id": "no_kill_button", "name": "No Kill Button",
		"both": { "damage_max": LOW_DMG_MAX },
	},
]


# Directional synergies where `self_summary` is the actor. Returns an Array of
# { "id", "name" }. Run this once per ordered pair (a->b AND b->a) to catch both.
static func directional_synergies(self_summary: Dictionary, partner_summary: Dictionary) -> Array:
	var out := []
	for rule in DIRECTIONAL_RULES:
		if _matches(self_summary, rule["self"]) and _matches(partner_summary, rule["partner"]):
			out.append({ "id": rule["id"], "name": rule["name"] })
	return out


# Symmetric warnings for a pair (order-independent): the "both" condition must
# hold for BOTH summaries.
static func team_warnings(summary_a: Dictionary, summary_b: Dictionary) -> Array:
	var out := []
	for rule in TEAM_WARNINGS:
		if _matches(summary_a, rule["both"]) and _matches(summary_b, rule["both"]):
			out.append({ "id": rule["id"], "name": rule["name"] })
	return out


# Full evaluation for one unordered pair: both directions of synergies (deduped
# by id) plus the symmetric warnings. This is what the runtime calls per pair.
static func evaluate_pair(summary_a: Dictionary, summary_b: Dictionary) -> Dictionary:
	var synergies := []
	var seen := {}
	for s in directional_synergies(summary_a, summary_b):
		if not seen.has(s["id"]):
			seen[s["id"]] = true
			synergies.append(s)
	for s in directional_synergies(summary_b, summary_a):
		if not seen.has(s["id"]):
			seen[s["id"]] = true
			synergies.append(s)
	return { "synergies": synergies, "warnings": team_warnings(summary_a, summary_b) }


# --- condition matcher --------------------------------------------------------
# A condition is a dict of key -> value. "archetype" is equality; "<stat>_min" is
# >= ; "<stat>_max" is <= . Missing summary keys read as 0 (numbers) / "" (arch).
static func _matches(summary: Dictionary, cond: Dictionary) -> bool:
	for key in cond.keys():
		if key == "archetype":
			if str(summary.get("archetype", "")) != str(cond[key]):
				return false
		elif key.ends_with("_min"):
			var base_min = key.substr(0, key.length() - 4)
			if float(summary.get(base_min, 0)) < float(cond[key]):
				return false
		elif key.ends_with("_max"):
			var base_max = key.substr(0, key.length() - 4)
			if float(summary.get(base_max, 0)) > float(cond[key]):
				return false
	return true
