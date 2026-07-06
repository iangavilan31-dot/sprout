extends Node

# =============================================================================
# IanGavilan-Sprout  ·  CoopCharactersSystem  (drives co-op character signatures)
# -----------------------------------------------------------------------------
# The Brotato-facing runtime for the co-op characters' SIGNATURE mechanics.
# Realizes logic/coop_characters_logic.gd. Same proven additive pattern as
# CoopItemsSystem / ConduitLinkSystem:
#   - live player nodes register via the coordinator fan-out (on_player_ready),
#   - a cheap timed tick reconciles vanilla TempStats per player,
#   - all state is per-player, keyed by player_index (never assume player 0),
#   - fail soft: every read is guarded; a bad read yields "no buff", never a crash.
#
# WIRED here (fully additive, position-only reads verified in test_runtime):
#   * Vanguard : +Damage on the Vanguard scaled by enemies in the corridor to the
#                partner (reads EntitySpawner.enemies + partner position).
#   * Beacon   : plants a totem at its position on a cooldown; ALLIES in the totem
#                radius (never the Beacon) get +Damage/+Attack Speed. The totem
#                VISUAL is art/scene-gated; the buff logic runs now.
#
# NOT ticked here (logic built + tested in coop_characters_logic.gd, runtime gated
# on combat/economy/heal hooks or weapon-class reads, to add at first boot):
#   * Chainbound (deal damage to on-chain enemies), Quartermaster (material gift),
#     Echo (mirror partner weapon class), Sentinel (project a shield).
#
# A signature is DORMANT until a player is actually playing that character
# (RunData.get_player_character(idx).my_id), so mounting this node is harmless
# before the CharacterData is registered (registration is art/2p-gated; see
# content/registry.gd _build_characters + STATE).
# =============================================================================

const CoopCharsLogic := preload("res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/coop_characters_logic.gd")

# Character ids (must match content/registry.gd _build_characters).
const CHAR_VANGUARD := "sprout_char_vanguard"
const CHAR_BEACON := "sprout_char_beacon"

const TICK_INTERVAL := 0.15            # ~7x/sec, matches the other systems

var _players := {}                     # player_index -> Player node (live)
var _applied := {}                     # target_index -> { stat_hash: applied_value }
var _accum := 0.0
var _now := 0.0

# Beacon totem state (one per Beacon index): { "pos": Vector2, "placed_at": float }.
var _totems := {}                      # beacon_index -> totem dict

# Resolved stat hashes (filled on first tick when Keys is available).
var _h_percent_damage := 0
var _h_attack_speed := 0
var _hashes_ready := false


func _ready() -> void:
	set_process(true)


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
	var _f = _totems.erase(player_index)


func _process(delta: float) -> void:
	_now += delta
	_accum += delta
	if _accum < TICK_INTERVAL:
		return
	_accum = 0.0
	if not _ensure_hashes():
		return
	_tick_all()


# Gather every character signature's desired buff per TARGET, then reconcile each
# target once (so a Vanguard self-buff and a Beacon totem buff on the same player
# sum instead of clobbering, mirroring CoopItemsSystem).
func _tick_all() -> void:
	var desired := {}
	for idx in _players.keys():
		if not desired.has(idx):
			desired[idx] = {}

	for idx in _players.keys():
		# --- Vanguard (self) ---
		if _is_char(idx, CHAR_VANGUARD):
			var vg = _vanguard_contrib(idx)
			if vg.size() > 0:
				desired[idx] = _merge(desired.get(idx, {}), vg)
		# --- Beacon (cross: buffs allies near its totem) ---
		if _is_char(idx, CHAR_BEACON):
			var grants = _beacon_grants(idx)
			for target in grants.keys():
				if _players.has(target):
					desired[target] = _merge(desired.get(target, {}), grants[target])

	for idx in _players.keys():
		_apply_desired(idx, _to_hashes(desired.get(idx, {})))


# --- Vanguard -----------------------------------------------------------------
func _vanguard_contrib(idx: int) -> Dictionary:
	var me = _players.get(idx, null)
	if me == null or not is_instance_valid(me) or _is_dead(me):
		return {}
	var partner_idx = _nearest_partner_index(me, idx)
	if partner_idx < 0:
		return {}
	var partner = _players.get(partner_idx, null)
	if partner == null or not is_instance_valid(partner):
		return {}
	var enemies = _enemy_positions()
	return CoopCharsLogic.vanguard_desired(true, me.global_position, partner.global_position, enemies)


# --- Beacon -------------------------------------------------------------------
# Manage the totem (place on cooldown at the Beacon's position) and return the
# buff each in-range ally should hold: { ally_index: logical_map }.
func _beacon_grants(idx: int) -> Dictionary:
	var out := {}
	var beacon = _players.get(idx, null)
	if beacon == null or not is_instance_valid(beacon) or _is_dead(beacon):
		var _e = _totems.erase(idx)
		return out

	# (Re)place the totem if none yet or the cooldown elapsed. A living ally must
	# exist for the totem to be worth placing (pillar 1).
	var has_ally = _nearest_partner_index(beacon, idx) >= 0
	var totem = _totems.get(idx, null)
	var t_since = INF if totem == null else (_now - float(totem["placed_at"]))
	if CoopCharsLogic.beacon_should_place(t_since, has_ally):
		totem = { "pos": beacon.global_position, "placed_at": _now }
		_totems[idx] = totem
	if totem == null:
		return out

	var positions := {}
	for pidx in _players.keys():
		var p = _players[pidx]
		if p != null and is_instance_valid(p) and not _is_dead(p):
			positions[pidx] = p.global_position
	var targets = CoopCharsLogic.beacon_totem_targets(totem["pos"], positions, idx)
	var buff = CoopCharsLogic.beacon_totem_buff()
	for a in targets:
		out[a] = buff.duplicate()
	return out


# --- reconcile (per target, idempotent; same contract as CoopItemsSystem) ------
func _apply_desired(idx: int, desired_by_hash: Dictionary) -> void:
	if not _applied.has(idx):
		_applied[idx] = {}
	var hashes := {}
	for h in _applied[idx].keys():
		hashes[h] = true
	for h in desired_by_hash.keys():
		hashes[h] = true
	for h in hashes.keys():
		_reconcile(idx, int(h), int(desired_by_hash.get(h, 0)))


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


func _to_hashes(logical: Dictionary) -> Dictionary:
	var out := {}
	for key in logical.keys():
		var h = _hash_for(key)
		if h != 0:
			out[h] = int(out.get(h, 0)) + int(logical[key])
	return out


func _hash_for(logical_name: String) -> int:
	match logical_name:
		"damage":
			return _h_percent_damage
		"attack_speed":
			return _h_attack_speed
	return 0


func _merge(a: Dictionary, b: Dictionary) -> Dictionary:
	var out = a.duplicate()
	for k in b.keys():
		out[k] = int(out.get(k, 0)) + int(b[k])
	return out


# --- guarded vanilla reads ----------------------------------------------------
func _is_char(idx: int, char_id: String) -> bool:
	if RunData == null or not RunData.has_method("get_player_character"):
		return false
	var character = RunData.get_player_character(idx)
	return character != null and character.my_id == char_id


func _nearest_partner_index(me, idx: int) -> int:
	var best := -1
	var best_dist := INF
	for other_idx in _players.keys():
		if other_idx == idx:
			continue
		var other = _players[other_idx]
		if other == null or not is_instance_valid(other) or _is_dead(other):
			continue
		var d = me.global_position.distance_to(other.global_position)
		if d < best_dist:
			best_dist = d
			best = other_idx
	return best


# Enemy positions keyed by instance id (live EntitySpawner.enemies), guarded.
func _enemy_positions() -> Dictionary:
	var out := {}
	var tree = get_tree()
	if tree == null:
		return out
	var scene = tree.current_scene
	if scene == null:
		return out
	var spawner = scene.get_node_or_null("EntitySpawner")
	if spawner == null or not ("enemies" in spawner):
		return out
	for e in spawner.enemies:
		if e != null and is_instance_valid(e):
			out[e.get_instance_id()] = e.global_position
	return out


func _is_dead(player) -> bool:
	if "dead" in player:
		return player.dead
	return false


func _ensure_hashes() -> bool:
	if _hashes_ready:
		return true
	_h_percent_damage = Keys.stat_percent_damage_hash
	_h_attack_speed = Keys.stat_attack_speed_hash
	_hashes_ready = _h_attack_speed != 0
	return _hashes_ready
