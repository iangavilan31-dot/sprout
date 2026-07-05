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

const COOP_ITEMS_SCRIPT := "res://mods-unpacked/IanGavilan-Sprout/content/systems/coop_items.gd"

var content_registered := false


func _ready() -> void:
	_register_content()
	_add_coop_items_system()


# Parks the CoopItemsSystem at .../Sprout/CoopItems so the player.gd extension can
# find it by a stable path and register each spawned player.
func _add_coop_items_system() -> void:
	var script = load(COOP_ITEMS_SCRIPT)
	if script == null:
		_dbg("coop_items.gd failed to load; co-op item buffs inactive")
		return
	var node = script.new()
	node.name = "CoopItems"
	add_child(node)
	_dbg("CoopItems system online")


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
