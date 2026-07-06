extends Node

# =============================================================================
# IanGavilan-Sprout  ·  CoopItemsSystem  (drives Co-op Items, Sets 1 + 2)
# -----------------------------------------------------------------------------
# Realizes 02_Design/Content/Coop_Items_Set_1.md and Coop_Items_Set_2.md. The
# items are data markers with no static stat; their buffs are CONDITIONAL, so this
# runtime ticks the conditions and applies/removes vanilla temp stats.
#
# Set 1 (proximity / partner-HP / revive):
#   - Buddy System      (+15% Damage while within range of a partner)
#   - Guardian Instinct (+20% Speed while a partner is below 30% HP)
#   - Second Wind       (+25% Attack Speed for the wave, after a partner revives you)
# Set 2 (spread / matched builds / last-one-up) — pure decisions in
# logic/coop_items_logic.gd, headless-tested:
#   - Covering Fire (+Damage +Range while SPREAD OUT from a living partner)
#   - Kindred       (+Damage per item TYPE you and a partner both own)
#   - Last Stand    (+Damage/+Attack Speed/+Speed while you are the last one up)
# Set 3 tick-readable subset (pure decisions in logic/coop_items_set3_logic.gd):
#   - Split Focus   (+Damage while you and your partner hold DIFFERENT targets)
#   - Twin Engines  (+Engineering scaled by your partner's turret count)
#   - Tag Team      (a path-cross grants BOTH a short +Speed burst)
#   - Rally Banner  (CROSS-player: while you are low, your PARTNER gets +Damage)
# (Set 3's event-driven items -- Overwatch / Sympathetic Crit / Second Heart /
#  Shared Reserves -- keep their math in the same logic file but are runtime-gated
#  on combat-flow hooks; they are NOT ticked here.)
#
# Grounded in the real decompile (see 08_Reference/Brotato_Reference.md):
#   - Live player nodes register via the player.gd extension -> coordinator fan-out
#     -> on_player_ready (positions / dead state).
#   - Partner HP:      RunData.get_player_current_health / get_player_max_health.
#   - Player count:    RunData.get_player_count()   (solo == 1; a "partner slot").
#   - Owned items:     RunData.get_player_items(player_index) (each has .my_id).
#   - Apply buff:      TempStats.add_stat / remove_stat(stat_hash, value, index).
#   - Stat hashes:     Keys.stat_percent_damage_hash / stat_speed_hash /
#                      stat_attack_speed_hash / stat_range_hash.
#
# All state is per-player and keyed by player_index (never assume player 0).
# Fail soft: every read is guarded; a bad read yields "no buff", never a crash.
# Buffs are summed per stat across ALL items, then reconciled once per stat, so
# two items touching the same stat (e.g. Buddy + Covering Fire both on Damage)
# stack correctly instead of clobbering each other.
#
# STATUS: pure Set 2 decisions RUN headless (content/systems/test_logic.gd) and
# the runtime wiring RUN via stub autoloads (test_runtime/); UNRUN against real
# Brotato autoloads until first boot. Ranges/thresholds marked TUNE are playtest
# knobs.
# =============================================================================

const CoopItemsLogic := preload("res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/coop_items_logic.gd")
const CoopItemsSet3 := preload("res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/coop_items_set3_logic.gd")

# Item ids (must match content/registry.gd).
# Set 1
const ID_BUDDY_SYSTEM := "sprout_item_buddy_system"
const ID_GUARDIAN_INSTINCT := "sprout_item_guardian_instinct"
const ID_SECOND_WIND := "sprout_item_second_wind"
# Set 2
const ID_COVERING_FIRE := "sprout_item_covering_fire"
const ID_KINDRED := "sprout_item_kindred"
const ID_LAST_STAND := "sprout_item_last_stand"
# Set 3 (tick-readable subset wired here; event-driven items are gated shells)
const ID_SPLIT_FOCUS := "sprout_item_split_focus"
const ID_TWIN_ENGINES := "sprout_item_twin_engines"
const ID_TAG_TEAM := "sprout_item_tag_team"
const ID_RALLY_BANNER := "sprout_item_rally_banner"

# Set 1 buff magnitudes/conditions (Set 2 magnitudes live in CoopItemsLogic).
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
var _now := 0.0                        # monotonic seconds (Tag Team burst timing)

# Tag Team edge state (per player): armed = a new cross may fire; burst_end = when
# the current Speed burst expires. Hysteresis lives in CoopItemsSet3.tag_team_edge.
var _tag_armed := {}                   # player_index -> bool (default true)
var _tag_burst_end := {}               # player_index -> float (seconds)

# Per-tick cache of RunData.get_player_items(idx). The reconcile reads a player's
# items ~10x per tick (every item's count + the id lists + best-partner match);
# caching once per tick keeps the hot path independent of that fan-out (perf pass,
# Coop_Expansion_Brief C). Rebuilt at the top of _tick_all, cleared at the end so
# out-of-tick callers (notify_revived) always read live.
var _items_cache := {}                 # player_index -> Array of item nodes

# Resolved stat hashes (filled on first tick when Keys is available).
var _h_percent_damage := 0
var _h_speed := 0
var _h_attack_speed := 0
var _h_range := 0
var _h_engineering := 0
var _hashes_ready := false


func _ready() -> void:
	set_process(true)


# Called by the player.gd script extension (via the coordinator fan-out) when a
# player unit becomes ready.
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
	_now += delta
	_accum += delta
	if _accum < TICK_INTERVAL:
		return
	_accum = 0.0
	if not _ensure_hashes():
		return
	_tick_all()


# One reconcile pass over all players. Two stages so a CROSS-player grant (Rally
# Banner: while YOU are low, your PARTNER gets +Damage) can land on the recipient's
# desired map before it is reconciled. Self-buffs and cross-grants both merge into
# one logical-stat map per player, so same-stat contributions sum instead of
# clobbering (the Set 2 reconcile invariant, now team-wide).
func _tick_all() -> void:
	# Cache each live player's item list once for this whole tick (perf).
	_items_cache.clear()
	for idx in _players.keys():
		_items_cache[idx] = RunData.get_player_items(idx)

	_update_tag_team()

	var desired := {}
	for idx in _players.keys():
		desired[idx] = _self_contribs(idx)

	# Cross-player grants (Rally Banner). A grant only matters if the recipient is
	# a live registered player; otherwise it is dropped (fail soft).
	for idx in _players.keys():
		var grants = _cross_grants(idx)
		for target in grants.keys():
			if _players.has(target):
				desired[target] = CoopItemsLogic.merge_desired([desired.get(target, {}), grants[target]])

	for idx in _players.keys():
		_apply_desired(idx, _to_hashes(desired[idx]))

	_items_cache.clear()  # out-of-tick callers (notify_revived) read live


# The logical-stat buff a player earns for THEMSELVES this tick (Set 1 inline
# conditions + Set 2/3 pure decisions), merged and summed per stat.
func _self_contribs(idx: int) -> Dictionary:
	var player = _players.get(idx, null)
	if player == null or not is_instance_valid(player):
		return {}

	var my_ids = _item_ids(idx)
	var has_living_partner = _has_living_partner(idx)
	var nearest_dist = _nearest_partner_distance(player, idx)

	var contribs := []

	# --- Set 1: Buddy System (partner within range -> +Damage%) ---
	var buddy_copies = _count_item(idx, ID_BUDDY_SYSTEM)
	if buddy_copies > 0 and _has_partner_in_range(player, idx):
		contribs.append({ "damage": BUDDY_DAMAGE_PCT * buddy_copies })

	# --- Set 1: Guardian Instinct (any partner below 30% HP -> +Speed%) ---
	var guardian_copies = _count_item(idx, ID_GUARDIAN_INSTINCT)
	if guardian_copies > 0 and _any_partner_low(idx):
		contribs.append({ "speed": GUARDIAN_SPEED_PCT * guardian_copies })

	# --- Set 2 (pure-logic decisions) ---
	contribs.append(CoopItemsLogic.covering_fire_desired(
		has_living_partner, nearest_dist, _count_item(idx, ID_COVERING_FIRE)))
	contribs.append(CoopItemsLogic.kindred_desired(
		my_ids, _best_partner_ids(idx, my_ids), _count_item(idx, ID_KINDRED)))
	contribs.append(CoopItemsLogic.last_stand_desired(
		_partner_slot_existed(), _all_partners_down(idx), not _is_dead(player),
		_count_item(idx, ID_LAST_STAND)))

	# --- Set 3 self-buffs (pure decisions; game reads are guarded/fail-soft) ---
	contribs.append(CoopItemsSet3.split_focus_desired(
		has_living_partner, _targets_differ(idx), _count_item(idx, ID_SPLIT_FOCUS)))
	contribs.append(CoopItemsSet3.twin_engines_desired(
		has_living_partner, _partner_turret_count(idx), _count_item(idx, ID_TWIN_ENGINES)))
	contribs.append(CoopItemsSet3.tag_team_desired(
		_tag_burst_active(idx), _count_item(idx, ID_TAG_TEAM)))

	return CoopItemsLogic.merge_desired(contribs)


# Buffs a player GRANTS to partners this tick (Rally Banner). Returns
# { partner_index: logical_map }. Only the nearest living partner receives it (the
# 2-player center has exactly one; >2p aids whoever is closest to the bait).
func _cross_grants(idx: int) -> Dictionary:
	var out := {}
	var rally_copies = _count_item(idx, ID_RALLY_BANNER)
	if rally_copies <= 0:
		return out
	var player = _players.get(idx, null)
	if player == null or not is_instance_valid(player):
		return out
	var grant = CoopItemsSet3.rally_banner_partner_grant(
		_has_living_partner(idx), _self_hp_frac(idx), rally_copies)
	if grant.size() == 0:
		return out
	var recipient = _nearest_living_partner_index(player, idx)
	if recipient >= 0:
		out[recipient] = grant
	return out


# Reconcile the union of previously-applied and now-desired stat hashes for one
# player, so a stat that dropped out of the desired set is released to 0.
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


# Map a logical-stat buff map ({ "damage": 12, "range": 15, ... }) to a hash-keyed
# map, summing any logical names that resolve to the same hash and dropping any
# stat whose hash is unavailable (fail soft).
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
		"range":
			return _h_range
		"attack_speed":
			return _h_attack_speed
		"speed":
			return _h_speed
		"engineering":
			return _h_engineering
	return 0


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
		if other == null or not is_instance_valid(other) or _is_dead(other):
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


# A player's item list, from the per-tick cache when inside a tick, else live.
func _player_items(player_index: int):
	if _items_cache.has(player_index):
		return _items_cache[player_index]
	return RunData.get_player_items(player_index)


func _count_item(player_index: int, item_id: String) -> int:
	var items = _player_items(player_index)
	if items == null:
		return 0
	var n := 0
	for it in items:
		if it != null and it.my_id == item_id:
			n += 1
	return n


# --- Set 2 support reads (all fail-soft, per-player) --------------------------

# Every item id owned by a player (types may repeat; Kindred dedups to types).
func _item_ids(player_index: int) -> Array:
	var out := []
	var items = _player_items(player_index)
	if items == null:
		return out
	for it in items:
		if it != null:
			out.append(it.my_id)
	return out


# Is any OTHER registered player currently alive? (Covering Fire's guard: no
# living partner -> the item is a dead pick, so it never buffs solo.)
func _has_living_partner(idx: int) -> bool:
	for other_idx in _players.keys():
		if other_idx == idx:
			continue
		var other = _players[other_idx]
		if other != null and is_instance_valid(other) and not _is_dead(other):
			return true
	return false


# Distance to the nearest living partner, or INF if there is none.
func _nearest_partner_distance(player, idx: int) -> float:
	var best = INF
	for other_idx in _players.keys():
		if other_idx == idx:
			continue
		var other = _players[other_idx]
		if other == null or not is_instance_valid(other) or _is_dead(other):
			continue
		var d = player.global_position.distance_to(other.global_position)
		if d < best:
			best = d
	return best


# The item-id list of the partner who shares the MOST item types with `my_ids`
# (the 2-player center has exactly one partner; >2p rewards your best-matched ally).
func _best_partner_ids(idx: int, my_ids: Array) -> Array:
	var best := []
	var best_n := -1
	for other in _partner_indices(idx):
		var ids = _item_ids(other)
		var n = CoopItemsLogic.shared_type_count(my_ids, ids)
		if n > best_n:
			best_n = n
			best = ids
	return best


func _partner_indices(idx: int) -> Array:
	var out := []
	for i in range(_player_count()):
		if i != idx:
			out.append(i)
	return out


# Did the run start with more than one player? Solo runs never trigger the
# partner-gated items (Last Stand), keeping them worthless without a partner.
func _partner_slot_existed() -> bool:
	return _player_count() > 1


# Are all OTHER players in the run down/dead (out for the run), with the run still
# going because this player is up? In vanilla co-op a dead player is out for the
# run (ADR-016), so this reads real state now with no revive runtime needed.
func _all_partners_down(idx: int) -> bool:
	var count = _player_count()
	if count <= 1:
		return false
	for i in range(count):
		if i == idx:
			continue
		if RunData.get_player_current_health(i) > 0:
			return false
	return true


func _player_count() -> int:
	if RunData != null and RunData.has_method("get_player_count"):
		return int(RunData.get_player_count())
	# Fallback: infer from the highest known live index (keeps solo == 1 sane).
	var mx = 1
	for k in _players.keys():
		if int(k) + 1 > mx:
			mx = int(k) + 1
	return mx


func _is_dead(player) -> bool:
	if "dead" in player:
		return player.dead
	return false


# --- Set 3 support reads (all fail-soft, per-player) --------------------------

# This player's HP fraction in [0,1] (0 if unknown/dead). Reads vanilla co-op HP.
func _self_hp_frac(idx: int) -> float:
	var max_hp = RunData.get_player_max_health(idx)
	if max_hp <= 0:
		return 0.0
	var cur_hp = RunData.get_player_current_health(idx)
	return float(cur_hp) / float(max_hp)


# The nearest OTHER living player index, or -1. (Rally Banner recipient.)
func _nearest_living_partner_index(player, idx: int) -> int:
	var best := -1
	var best_dist := INF
	for other_idx in _players.keys():
		if other_idx == idx:
			continue
		var other = _players[other_idx]
		if other == null or not is_instance_valid(other) or _is_dead(other):
			continue
		var d = player.global_position.distance_to(other.global_position)
		if d < best_dist:
			best_dist = d
			best = other_idx
	return best


# Split Focus: do this player and their nearest living partner have DIFFERENT
# nearest enemies? Reads the live enemy list from the run's EntitySpawner. Fail
# soft: if the enemy source or either target is unavailable, returns false (no
# bonus) rather than guessing.
func _targets_differ(idx: int) -> bool:
	var me = _players.get(idx, null)
	if me == null or not is_instance_valid(me):
		return false
	var partner_idx = _nearest_living_partner_index(me, idx)
	if partner_idx < 0:
		return false
	var partner = _players.get(partner_idx, null)
	if partner == null or not is_instance_valid(partner):
		return false
	var enemies = _gather_enemies()
	if enemies.size() == 0:
		return false
	var my_enemy = _nearest_enemy_id(me.global_position, enemies)
	var partner_enemy = _nearest_enemy_id(partner.global_position, enemies)
	if my_enemy == 0 or partner_enemy == 0:
		return false
	return my_enemy != partner_enemy


# Instance id of the nearest enemy to a position, or 0 if the list is empty.
func _nearest_enemy_id(pos: Vector2, enemies: Array) -> int:
	var best_id := 0
	var best_dist := INF
	for e in enemies:
		var d = pos.distance_to(e.global_position)
		if d < best_dist:
			best_dist = d
			best_id = e.get_instance_id()
	return best_id


# The live enemies in the current run (EntitySpawner.enemies), guarded. Empty when
# not in a run or the spawner is not found (fail soft; no crash).
func _gather_enemies() -> Array:
	var out := []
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
			out.append(e)
	return out


# Twin Engines: the nearest living partner's turret/structure count via the vanilla
# RunData.get_nb_structures (structures + pocket-factory + structure pets). 0 if
# there is no living partner.
func _partner_turret_count(idx: int) -> int:
	var me = _players.get(idx, null)
	if me == null or not is_instance_valid(me):
		return 0
	var partner_idx = _nearest_living_partner_index(me, idx)
	if partner_idx < 0:
		return 0
	if RunData != null and RunData.has_method("get_nb_structures"):
		return int(RunData.get_nb_structures(partner_idx))
	return 0


# Tag Team: advance each holder's cross edge + burst timer once per tick. Uses the
# symmetric partner distance, so both potatoes fire on the same cross.
func _update_tag_team() -> void:
	for idx in _players.keys():
		if _count_item(idx, ID_TAG_TEAM) <= 0:
			continue
		var player = _players.get(idx, null)
		if player == null or not is_instance_valid(player):
			continue
		var dist = _nearest_partner_distance(player, idx)
		if dist == INF:
			continue
		var armed = _tag_armed.get(idx, true)
		var e = CoopItemsSet3.tag_team_edge(dist, armed)
		_tag_armed[idx] = e["armed"]
		if e["fire"]:
			_tag_burst_end[idx] = _now + CoopItemsSet3.TAG_TEAM_BURST_SEC


func _tag_burst_active(idx: int) -> bool:
	return _now < float(_tag_burst_end.get(idx, -1.0))


func _ensure_hashes() -> bool:
	if _hashes_ready:
		return true
	# Keys is a Brotato autoload; hashes are stable for the run.
	_h_percent_damage = Keys.stat_percent_damage_hash
	_h_speed = Keys.stat_speed_hash
	_h_attack_speed = Keys.stat_attack_speed_hash
	_h_range = Keys.stat_range_hash
	_h_engineering = Keys.stat_engineering_hash
	_hashes_ready = _h_speed != 0
	return _hashes_ready
