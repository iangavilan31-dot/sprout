extends Node

# =============================================================================
# IanGavilan-Sprout  ·  TeamSynergySystem  (Shared Progression data layer)
# -----------------------------------------------------------------------------
# Realizes 02_Design/Systems/Shared_Progression.md: the live team-build data
# layer + synergy recognition. Vanilla co-op shares materials/XP but each build
# is an island; this makes the team a first-class build unit so coordinated
# building is rewarded and "we found a combo" becomes legible.
#
# Additive and read-only against vanilla state (like ConduitLink / MedicMend): it
# only READS each player's character + stats and derives synergies. It introduces
# NO second currency or parallel economy (the spec's hard constraint). The pure
# matching lives in logic/synergy_logic.gd (headless-tested, data-driven rule
# table); this node builds the summaries from real reads and owns the debounce.
#
# Read-only API for the (gated) Combined Build Readout UI + in-wave glyph:
#   - get_build_summary(player_index) -> Dictionary
#   - get_active_synergies() -> Array of { id, name, a, b }
#   - signal synergy_activated(id, name, a_index, b_index)   (one-shot cue seam)
#
# Grounded in the decompile (see 08_Reference/Brotato_Reference.md):
#   - Character: RunData.get_player_character(idx).my_id.
#   - Stats:     RunData.get_stat(Keys.stat_*_hash, idx).
#
# STATUS: written + self-reviewed; pure logic RUN headless; node parse-verified.
# Nothing consumes the output yet (the readout UI is art/scene-gated); this is the
# substrate the UI + future synergy-aware content read. Fail soft throughout.
# =============================================================================

const SynergyLogic := preload("res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/synergy_logic.gd")

# Sprout character id -> abstract archetype tag used by the rule table.
const ARCHETYPE_BY_ID := {
	"sprout_char_conduit": "conduit",
	"sprout_char_anchor": "anchor",
	"sprout_char_medic": "medic",
}

const RECOMPUTE_INTERVAL := 0.5   # builds change slowly; recompute ~2x/sec is plenty
const DEBOUNCE_TICKS := 2         # a synergy must persist this many recomputes (~1s) before it fires (anti-flicker, per spec)

signal synergy_activated(id, name, a_index, b_index)

var _players := {}                # player_index -> Player node (live)
var _summaries := {}              # player_index -> build summary Dictionary
# pair_key ("a-b", a<b) -> { synergy_id: { "name": String, "count": int, "active": bool } }
var _pair_state := {}
var _accum := 0.0

var _stat_hash := {}
var _hashes_ready := false


func _ready() -> void:
	set_process(true)


func on_player_ready(player) -> void:
	if player == null:
		return
	_players[player.player_index] = player
	if not player.is_connected("tree_exiting", self, "_on_player_exiting"):
		var _e = player.connect("tree_exiting", self, "_on_player_exiting", [player.player_index])


func _on_player_exiting(player_index: int) -> void:
	var _e = _players.erase(player_index)
	var _s = _summaries.erase(player_index)
	# Drop any pair state that referenced the departing player.
	for key in _pair_state.keys():
		if str(player_index) in key.split("-"):
			var _p = _pair_state.erase(key)


func _process(delta: float) -> void:
	_accum += delta
	if _accum < RECOMPUTE_INTERVAL:
		return
	_accum = 0.0
	if not _ensure_hashes():
		return
	_recompute()


func _recompute() -> void:
	# Rebuild each live player's summary.
	for idx in _players.keys():
		_summaries[idx] = _build_summary(idx)

	# Evaluate every unordered pair and update the debounced active set.
	var indices = _players.keys()
	for i in range(indices.size()):
		for j in range(i + 1, indices.size()):
			var a = indices[i]
			var b = indices[j]
			_update_pair(a, b)


func _update_pair(a: int, b: int) -> void:
	var lo = min(a, b)
	var hi = max(a, b)
	var key = "%d-%d" % [lo, hi]
	var result = SynergyLogic.evaluate_pair(_summaries.get(lo, {}), _summaries.get(hi, {}))
	var present := {}
	for s in result["synergies"]:
		present[s["id"]] = s["name"]

	if not _pair_state.has(key):
		_pair_state[key] = {}
	var state = _pair_state[key]

	# Bump persistence for present synergies; fire the one-shot cue on activation.
	for id in present.keys():
		if not state.has(id):
			state[id] = { "name": present[id], "count": 0, "active": false }
		var e = state[id]
		e["count"] += 1
		if not e["active"] and e["count"] >= DEBOUNCE_TICKS:
			e["active"] = true
			emit_signal("synergy_activated", id, e["name"], lo, hi)

	# Decay synergies no longer present; clear when they drop out.
	for id in state.keys():
		if not present.has(id):
			var e = state[id]
			e["count"] -= 1
			if e["count"] <= 0:
				var _r = state.erase(id)


# --- read-only API (for the gated readout UI + in-wave glyph) ------------------
func get_build_summary(player_index: int) -> Dictionary:
	return _summaries.get(player_index, {})


func get_active_synergies() -> Array:
	var out := []
	for key in _pair_state.keys():
		var parts = key.split("-")
		var a = int(parts[0])
		var b = int(parts[1])
		for id in _pair_state[key].keys():
			var e = _pair_state[key][id]
			if e["active"]:
				out.append({ "id": id, "name": e["name"], "a": a, "b": b })
	return out


# --- summary building ---------------------------------------------------------
func _build_summary(idx: int) -> Dictionary:
	var summary := {
		"archetype": _archetype_of(idx),
		"damage": 0,
		"attack_speed": 0,
		"max_hp": 0,
		"armor": 0,
		"life_steal": 0,
		"engineering": 0,
	}
	for channel in _stat_hash.keys():
		summary[channel] = int(RunData.get_stat(_stat_hash[channel], idx))
	return summary


func _archetype_of(idx: int) -> String:
	var character = RunData.get_player_character(idx)
	if character == null:
		return ""
	return ARCHETYPE_BY_ID.get(character.my_id, "")


func _ensure_hashes() -> bool:
	if _hashes_ready:
		return true
	_stat_hash = {
		"damage": Keys.stat_percent_damage_hash,
		"attack_speed": Keys.stat_attack_speed_hash,
		"max_hp": Keys.stat_max_hp_hash,
		"armor": Keys.stat_armor_hash,
		"life_steal": Keys.stat_lifesteal_hash,
		"engineering": Keys.stat_engineering_hash,
	}
	_hashes_ready = _stat_hash["max_hp"] != 0
	return _hashes_ready
