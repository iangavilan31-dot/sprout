extends Node

# =============================================================================
# IanGavilan-Sprout  ·  CoopItemsSystem  (drives Co-op Items, Set 1)
# -----------------------------------------------------------------------------
# Realizes 02_Design/Content/Coop_Items_Set_1.md. The three items are data
# markers with no static stat; their buffs are CONDITIONAL, so a small runtime
# ticks the conditions and applies/removes vanilla temp stats:
#   - Buddy System     (+15% Damage while within range of a partner)
#   - Guardian Instinct (+20% Speed while a partner is below 30% HP)
#   - Second Wind      (+25% Attack Speed for the wave, after a partner revives you)
#
# Grounded in the real decompile (see 08_Reference/Brotato_Reference.md):
#   - Live player nodes register themselves via the player.gd extension
#     (same pattern ShopAdvisor's GEEKED uses: player._ready -> on_player_ready).
#   - Partner HP:   RunData.get_player_current_health / get_player_max_health.
#   - Item check:   RunData.get_player_items(player_index).
#   - Apply buff:   TempStats.add_stat / remove_stat(stat_hash, value, index).
#   - Stat hashes:  Keys.stat_percent_damage_hash / stat_speed_hash /
#                   stat_attack_speed_hash.
#
# All state is per-player and keyed by player_index (never assume player 0).
# Fail soft: every read is guarded; a bad read yields "no buff", never a crash.
#
# STATUS: written and self-reviewed against the decompile, but UNRUN (no Godot on
# this box, no second player). Verify feel + correctness in a real 2-player run at
# GATE 0. Ranges/thresholds marked TUNE are playtest knobs.
# =============================================================================

# Item ids (must match content/registry.gd).
const ID_BUDDY_SYSTEM := "sprout_item_buddy_system"
const ID_GUARDIAN_INSTINCT := "sprout_item_guardian_instinct"
const ID_SECOND_WIND := "sprout_item_second_wind"

# Buff magnitudes (per item copy) and conditions, from the spec.
const BUDDY_DAMAGE_PCT := 15
const GUARDIAN_SPEED_PCT := 20
const GUARDIAN_HP_THRESHOLD := 0.30
const SECOND_WIND_ATTACK_SPEED_PCT := 25
const BUDDY_RANGE_PX := 160.0          # TUNE: "short distance" (~1/3 of a screen at vanilla scale)
const TICK_INTERVAL := 0.15            # re-evaluate conditions ~7x/sec (cheap, smooth enough)

var _players := {}                     # player_index -> Player node (live)
var _applied := {}                     # player_index -> { stat_hash: currently_applied_value }
var _second_wind_used := {}            # player_index -> bool (reset each wave)
var _accum := 0.0

# Resolved stat hashes (filled on first tick when Keys is available).
var _h_percent_damage := 0
var _h_speed := 0
var _h_attack_speed := 0
var _hashes_ready := false


func _ready() -> void:
	set_process(true)


# Called by the player.gd script extension when a player unit becomes ready.
func on_player_ready(player) -> void:
	if player == null:
		return
	var idx = player.player_index
	_players[idx] = player
	if not _applied.has(idx):
		_applied[idx] = {}
	if not player.is_connected("tree_exiting", self, "_on_player_exiting"):
		var _e = player.connect("tree_exiting", self, "_on_player_exiting", [idx])


func _on_player_exiting(player_index: int) -> void:
	var _e = _players.erase(player_index)


# Hook for the revive system (Second Wind trigger). The revive system calls this
# when `revived_index`'s downed state is cleared by a partner. Wired when
# Revive_System lands; safe to call now (no-op if the item is absent).
func notify_revived(revived_index: int) -> void:
	if not _ensure_hashes():
		return
	var copies = _count_item(revived_index, ID_SECOND_WIND)
	if copies <= 0:
		return
	if _second_wind_used.get(revived_index, false):
		return  # one grant per wave; refreshes are handled by re-grant next wave
	_second_wind_used[revived_index] = true
	# +25% attack speed per copy, for the rest of the wave (TempStats clears at
	# wave start, so this naturally expires at wave end).
	TempStats.add_stat(_h_attack_speed, SECOND_WIND_ATTACK_SPEED_PCT * copies, revived_index)


# Called by the revive/wave system at wave start to re-arm Second Wind.
func on_wave_started() -> void:
	_second_wind_used.clear()


func _process(delta: float) -> void:
	_accum += delta
	if _accum < TICK_INTERVAL:
		return
	_accum = 0.0
	if not _ensure_hashes():
		return
	for idx in _players.keys():
		_evaluate_player(idx)


func _evaluate_player(idx: int) -> void:
	var player = _players.get(idx, null)
	if player == null or not is_instance_valid(player):
		return

	# --- Buddy System: partner within range -> +Damage% ---
	var buddy_copies = _count_item(idx, ID_BUDDY_SYSTEM)
	var buddy_desired = 0
	if buddy_copies > 0 and _has_partner_in_range(player, idx):
		buddy_desired = BUDDY_DAMAGE_PCT * buddy_copies
	_reconcile(idx, _h_percent_damage, buddy_desired)

	# --- Guardian Instinct: any partner below 30% HP -> +Speed% ---
	var guardian_copies = _count_item(idx, ID_GUARDIAN_INSTINCT)
	var guardian_desired = 0
	if guardian_copies > 0 and _any_partner_low(idx):
		guardian_desired = GUARDIAN_SPEED_PCT * guardian_copies
	_reconcile(idx, _h_speed, guardian_desired)


# Reconcile applied vs desired for one stat: add or remove only the delta, so the
# buff is idempotent and never double-stacks (spec requirement).
func _reconcile(idx: int, stat_hash: int, desired: int) -> void:
	var applied_map = _applied[idx]
	var current = applied_map.get(stat_hash, 0)
	if desired == current:
		return
	if desired > current:
		TempStats.add_stat(stat_hash, desired - current, idx)
	else:
		TempStats.remove_stat(stat_hash, current - desired, idx)
	applied_map[stat_hash] = desired


func _has_partner_in_range(player, idx: int) -> bool:
	for other_idx in _players.keys():
		if other_idx == idx:
			continue
		var other = _players[other_idx]
		if other == null or not is_instance_valid(other) or other.dead:
			continue
		if player.global_position.distance_to(other.global_position) <= BUDDY_RANGE_PX:
			return true
	return false


func _any_partner_low(idx: int) -> bool:
	for other_idx in _players.keys():
		if other_idx == idx:
			continue
		var max_hp = RunData.get_player_max_health(other_idx)
		if max_hp <= 0:
			continue
		var cur_hp = RunData.get_player_current_health(other_idx)
		if float(cur_hp) / float(max_hp) < GUARDIAN_HP_THRESHOLD:
			return true
	return false


func _count_item(player_index: int, item_id: String) -> int:
	var items = RunData.get_player_items(player_index)
	if items == null:
		return 0
	var n := 0
	for it in items:
		if it != null and it.my_id == item_id:
			n += 1
	return n


func _ensure_hashes() -> bool:
	if _hashes_ready:
		return true
	# Keys is a Brotato autoload; hashes are stable for the run.
	_h_percent_damage = Keys.stat_percent_damage_hash
	_h_speed = Keys.stat_speed_hash
	_h_attack_speed = Keys.stat_attack_speed_hash
	_hashes_ready = _h_speed != 0
	return _hashes_ready
