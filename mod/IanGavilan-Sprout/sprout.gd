extends Node

# =============================================================================
# IanGavilan-Sprout  ·  Sprout coordinator
# -----------------------------------------------------------------------------
# Persistent node parked at /root/ModLoader/IanGavilan-Sprout/Sprout by mod_main.
# On ready it registers all of Sprout's content through Brotato's native content
# system, and it is the single place systems (revive, trading, shared readouts)
# hang their runtime state so every script extension can reach one coordinator.
#
# Everything is guarded: a failure here logs and returns, it never throws into
# the base game (fail-soft, per Definition_of_Done).
# =============================================================================

const DBG_PATH := "user://sprout_debug.log"

const SYSTEMS_DIR := "res://mods-unpacked/IanGavilan-Sprout/content/systems/"

# Runtime systems mounted as children of this coordinator, in the form
# [child_name, script_file]. Each is a Node that may implement any of the
# coordinator fan-out hooks (on_player_ready / on_wave_started / notify_revived);
# unimplemented hooks are simply skipped. Add a system by appending one row.
const SYSTEMS := [
	["CoopItems", "coop_items.gd"],       # conditional co-op item buffs (Set 1)
	["ConduitLink", "conduit_link.gd"],   # Conduit archetype stat-transfer Link
	["MedicMend", "medic_mend.gd"],       # Medic archetype heal-over-time Mend
	["TeamSynergy", "team_synergy.gd"],   # Shared Progression: build layer + synergy recognition
	["CoopChars", "coop_characters.gd"],  # co-op character signatures (Vanguard/Beacon live; rest dormant)
]

var content_registered := false


func _ready() -> void:
	_register_content()
	_add_systems()


# Mounts every runtime system under .../Sprout/<name> so the player.gd extension
# can reach the coordinator by a stable path and register each spawned player,
# which we then fan out to all systems. Each mount is guarded (a bad script is
# logged and skipped, never fatal) so a partial system set still loads (fail-soft).
func _add_systems() -> void:
	for entry in SYSTEMS:
		var node_name = entry[0]
		var script = load(SYSTEMS_DIR + entry[1])
		if script == null:
			_dbg("%s failed to load; system inactive" % entry[1])
			continue
		var node = script.new()
		node.name = node_name
		add_child(node)
		_dbg("%s system online" % node_name)


# --- coordinator fan-out ------------------------------------------------------
# One place the script extensions call; forwards to every mounted system that
# implements the matching hook. Keeps player.gd (and future extensions) coupled
# only to the coordinator, not to each system's node path.

func notify_player_ready(player) -> void:
	_fan_out("on_player_ready", [player])


func notify_wave_started() -> void:
	_fan_out("on_wave_started", [])


func notify_revived(revived_index: int) -> void:
	_fan_out("notify_revived", [revived_index])


func _fan_out(method: String, args: Array) -> void:
	for child in get_children():
		if child != null and child.has_method(method):
			child.callv(method, args)


func _register_content() -> void:
	var registry_script = load("res://mods-unpacked/IanGavilan-Sprout/content/registry.gd")
	if registry_script == null:
		_dbg("content/registry.gd failed to load; no content registered")
		return
	var registry = registry_script.new()
	var count = registry.register_all(funcref(self, "_dbg"))
	content_registered = count >= 0
	_dbg("content registration done: %s element(s) registered" % str(count))
	print("[Sprout] registered %s content element(s)" % str(count))


# Same self-flushing log mod_main uses, so systems can share one honest trace.
func _dbg(msg) -> void:
	var f = File.new()
	var mode = File.READ_WRITE if f.file_exists(DBG_PATH) else File.WRITE
	if f.open(DBG_PATH, mode) == OK:
		f.seek_end()
		f.store_line(str(msg))
		f.close()
