extends Node

# =============================================================================
# IanGavilan-Sprout  ·  MedicMendSystem  (drives the Medic archetype's Mend)
# -----------------------------------------------------------------------------
# Realizes the core of 02_Design/Archetypes/Medic_Healer.md: a steady heal
# directed at the nearest injured partner in range. Same additive, per-tick,
# no-vanilla-flow-override pattern as ConduitLinkSystem, so it is buildable and
# self-reviewable without the running game (it only CALLS the vanilla heal, it
# never intercepts damage).
#
# Grounded in the real decompile (see 08_Reference/Brotato_Reference.md):
#   - Who is a Medic:  RunData.get_player_character(idx).my_id.
#   - Partner HP:      RunData.get_player_current_health / get_player_max_health.
#   - Apply the heal:  player.on_healing_effect(value)  (caps to missing HP,
#                      emits the vanilla `healed` signal + sound, returns actual).
# The fractional-rate accrual MATH lives in logic/mend_logic.gd and is unit-tested
# headless (content/systems/test_logic.gd). This node is the Brotato-facing shell.
#
# SCOPE (honest, per the developer-judgment rule): the heal-over-time core is here
# and buildable-now. Two Mend slices are GAME-GATED because they touch the vanilla
# damage/heal flow (which needs live verification of side effects), and their pure
# math is already written + tested, ready to wrap when at the game:
#   - Overheal-to-shield: needs a custom absorb layer on take_damage (like the
#     Anchor Guard). Math: MendLogic.route_heal (tested). Not wired here.
#   - Weak self-heal: needs a player.gd on_healing_effect extension to scale the
#     Medic's OWN intake. Math: MendLogic.self_heal (tested). Not wired here.
#
# STATUS: written + self-reviewed; pure logic RUN (headless); node PARSE-verified
# in Godot; UNRUN against real autoloads and DORMANT until a Medic CharacterData
# is registered (art/2p-gated: do not register a half-character). TUNE = knobs.
# =============================================================================

const MendLogic := preload("res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/mend_logic.gd")

# The Medic character id (must match the future content/registry.gd entry).
const MEDIC_CHAR_ID := "sprout_char_medic"

# TUNE (playtest knobs, per the spec's "expect playtest changes"):
const MEND_RANGE_PX := 260.0          # must stay near the partner; formation is the cost
const MEND_RATE_PER_SEC := 3.0        # partner HP restored per second while mending
const TICK_INTERVAL := 0.15           # re-evaluate ~7x/sec (matches the other systems)

var _players := {}                    # player_index -> Player node (live)
var _carry := {}                      # medic_index -> fractional heal carry
var _accum := 0.0


func _ready() -> void:
	set_process(true)


# Called (via the coordinator fan-out) when a player unit becomes ready.
func on_player_ready(player) -> void:
	if player == null:
		return
	_players[player.player_index] = player
	if not player.is_connected("tree_exiting", self, "_on_player_exiting"):
		var _e = player.connect("tree_exiting", self, "_on_player_exiting", [player.player_index])


func _on_player_exiting(player_index: int) -> void:
	var _e = _players.erase(player_index)
	var _c = _carry.erase(player_index)


func _process(delta: float) -> void:
	_accum += delta
	if _accum < TICK_INTERVAL:
		return
	var tick = _accum
	_accum = 0.0
	for idx in _players.keys():
		_evaluate_medic(idx, tick)


func _evaluate_medic(idx: int, tick: float) -> void:
	if not _is_medic(idx):
		return
	var medic = _players.get(idx, null)
	if medic == null or not is_instance_valid(medic) or _is_dead(medic):
		_carry[idx] = 0.0
		return

	var target_idx = _nearest_injured_partner_in_range(medic, idx)
	if target_idx < 0:
		# The Mend beam only charges while pointed at an injured ally; no hoarding
		# a burst heal for later (overheal-to-shield, which would use a full-HP
		# partner, is the game-gated slice).
		_carry[idx] = 0.0
		return

	var result = MendLogic.accrue(_carry.get(idx, 0.0), MEND_RATE_PER_SEC, tick)
	_carry[idx] = result["carry"]
	var whole = int(result["heal"])
	if whole <= 0:
		return
	var target = _players.get(target_idx, null)
	if target != null and is_instance_valid(target) and target.has_method("on_healing_effect"):
		var _healed = target.on_healing_effect(whole)


# Nearest OTHER living, INJURED player within Mend range, or -1.
func _nearest_injured_partner_in_range(medic, medic_idx: int) -> int:
	var best := -1
	var best_dist := MEND_RANGE_PX
	for other_idx in _players.keys():
		if other_idx == medic_idx:
			continue
		var other = _players[other_idx]
		if other == null or not is_instance_valid(other) or _is_dead(other):
			continue
		var max_hp = RunData.get_player_max_health(other_idx)
		var cur_hp = RunData.get_player_current_health(other_idx)
		if max_hp <= 0 or cur_hp >= max_hp:
			continue  # full HP: nothing to mend (shield conversion is game-gated)
		var d = medic.global_position.distance_to(other.global_position)
		if d <= best_dist:
			best_dist = d
			best = other_idx
	return best


func _is_medic(idx: int) -> bool:
	var character = RunData.get_player_character(idx)
	return character != null and character.my_id == MEDIC_CHAR_ID


func _is_dead(player) -> bool:
	if "dead" in player:
		return player.dead
	return false
