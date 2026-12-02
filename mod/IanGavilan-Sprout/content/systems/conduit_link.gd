extends Node

# =============================================================================
# IanGavilan-Sprout  ·  ConduitLinkSystem  (drives the Conduit archetype's Link)
# -----------------------------------------------------------------------------
# Realizes 02_Design/Archetypes/Conduit_Support.md. The Conduit's OWN offensive
# stats do not fight for the Conduit: a configured SHARE of them flows down a
# Link into the nearest partner in range, as a live temp buff. Solo the kit is
# dead weight (no recipient); in a duo it is the strongest force-multiplier.
#
# Same proven runtime pattern as CoopItemsSystem (content/systems/coop_items.gd):
#   - live player nodes register via the player.gd extension (fanned out by the
#     Sprout coordinator's notify_player_ready),
#   - a cheap timed tick re-evaluates conditions and reconciles vanilla TempStats,
#   - all state is per-player, keyed by player_index (never assume player 0),
#   - fail soft: every read is guarded; a bad read drops the Link cleanly (no
#     buff) rather than crashing or freezing either player's stats.
#
# Grounded in the real decompile (see 08_Reference/Brotato_Reference.md):
#   - Who is a Conduit: RunData.get_player_character(idx).my_id.
#   - Conduit's own stat: RunData.get_stat(stat_hash, idx)  (perm effect * gain).
#   - Apply to partner:   TempStats.add_stat / remove_stat(stat_hash, val, idx).
#   - Stat hashes:        Keys.stat_percent_damage_hash / stat_attack_speed_hash.
# The transfer/reconcile MATH lives in logic/link_logic.gd and is unit-tested
# headless (content/systems/test_logic.gd); this node is the Brotato-facing shell.
#
# STATUS: written + self-reviewed against the decompile; the pure logic is RUN
# (14/14 headless). The node itself is UNRUN (needs the Brotato autoloads) and
# DORMANT until a Conduit CharacterData is registered and selectable (that final
# step is art/2p-gated: do not register a half-character). Ranges/shares/TUNE are
# playtest knobs. See docs/internal/workflow/Handoff/STATE.md.
# =============================================================================

const LinkLogic := preload("res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/link_logic.gd")

# The Conduit character id (must match the future content/registry.gd entry).
const CONDUIT_CHAR_ID := "sprout_char_conduit"

# TUNE (all playtest knobs, per the spec's "expect playtest changes"):
const LINK_RANGE_PX := 260.0          # generous but finite; formation is the cost
const LINK_SHARE_PCT := 50            # share of the Conduit's own Damage% / Attack Speed% that crosses
const TICK_INTERVAL := 0.15           # re-evaluate ~7x/sec (matches CoopItemsSystem)

var _players := {}                    # player_index -> Player node (live)
# conduit_index -> { "partner": int, "values": { "dmg": int, "as": int } }
var _link_state := {}
var _accum := 0.0

# channel -> resolved stat hash (filled on first tick when Keys is available).
var _channel_hash := {}
var _hashes_ready := false


func _ready() -> void:
	set_process(true)


# Called (via the coordinator fan-out) when a player unit becomes ready.
func on_player_ready(player) -> void:
	if player == null:
		return
	var idx = player.player_index
	_players[idx] = player
	if not player.is_connected("tree_exiting", self, "_on_player_exiting"):
		var _e = player.connect("tree_exiting", self, "_on_player_exiting", [idx])


func _on_player_exiting(player_index: int) -> void:
	# If a Conduit leaves, release whatever it was transferring so the partner
	# does not keep a phantom buff. The partner's own temp stats are recomputed
	# next tick regardless.
	if _link_state.has(player_index):
		_release_link(player_index)
	var _e = _players.erase(player_index)


func _process(delta: float) -> void:
	_accum += delta
	if _accum < TICK_INTERVAL:
		return
	_accum = 0.0
	if not _ensure_hashes():
		return
	for idx in _players.keys():
		_evaluate_conduit(idx)


func _evaluate_conduit(idx: int) -> void:
	# Only players actually playing the Conduit drive a Link.
	if not _is_conduit(idx):
		# If this index used to be a Conduit and is no longer (shouldn't happen
		# mid-run, but fail soft), release any leftover Link.
		if _link_state.has(idx):
			_release_link(idx)
		return

	var conduit = _players.get(idx, null)
	var next_partner := -1
	var next_values := {}

	# A downed/invalid Conduit drops the Link (the felt power cliff, per spec).
	if conduit != null and is_instance_valid(conduit) and not _is_dead(conduit):
		next_partner = _nearest_partner_in_range(conduit, idx)
		if next_partner >= 0:
			next_values = {
				"dmg": LinkLogic.share_amount(_own_stat(idx, "dmg"), LINK_SHARE_PCT),
				"as": LinkLogic.share_amount(_own_stat(idx, "as"), LINK_SHARE_PCT),
			}

	var prev = _link_state.get(idx, { "partner": -1, "values": {} })
	var ops = LinkLogic.plan_transfer(prev["partner"], prev["values"], next_partner, next_values)
	_apply_ops(ops)
	_link_state[idx] = { "partner": next_partner, "values": next_values }


# Fully release a Conduit's current Link (used on exit / on ceasing to be a Conduit).
func _release_link(conduit_idx: int) -> void:
	var prev = _link_state.get(conduit_idx, { "partner": -1, "values": {} })
	var ops = LinkLogic.plan_transfer(prev["partner"], prev["values"], -1, {})
	_apply_ops(ops)
	var _e = _link_state.erase(conduit_idx)


func _apply_ops(ops: Array) -> void:
	for op in ops:
		var stat_hash = _channel_hash.get(op["channel"], 0)
		if stat_hash == 0:
			continue
		var delta = int(op["delta"])
		if delta > 0:
			TempStats.add_stat(stat_hash, delta, op["partner"])
		elif delta < 0:
			TempStats.remove_stat(stat_hash, -delta, op["partner"])


# Nearest OTHER living player within Link range, or -1.
func _nearest_partner_in_range(conduit, conduit_idx: int) -> int:
	var best := -1
	var best_dist := LINK_RANGE_PX
	for other_idx in _players.keys():
		if other_idx == conduit_idx:
			continue
		var other = _players[other_idx]
		if other == null or not is_instance_valid(other) or _is_dead(other):
			continue
		var d = conduit.global_position.distance_to(other.global_position)
		if d <= best_dist:
			best_dist = d
			best = other_idx
	return best


# The Conduit's own current value for a transfer channel (guarded, 0 on any miss).
func _own_stat(idx: int, channel: String) -> float:
	var stat_hash = _channel_hash.get(channel, 0)
	if stat_hash == 0:
		return 0.0
	return RunData.get_stat(stat_hash, idx)


func _is_conduit(idx: int) -> bool:
	var character = RunData.get_player_character(idx)
	return character != null and character.my_id == CONDUIT_CHAR_ID


func _is_dead(player) -> bool:
	# `dead` exists on the vanilla player (see coop_items.gd usage); guard anyway.
	if "dead" in player:
		return player.dead
	return false


func _ensure_hashes() -> bool:
	if _hashes_ready:
		return true
	_channel_hash = {
		"dmg": Keys.stat_percent_damage_hash,
		"as": Keys.stat_attack_speed_hash,
	}
	_hashes_ready = _channel_hash["as"] != 0
	return _hashes_ready
