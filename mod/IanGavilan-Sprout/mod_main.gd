extends Node

# =============================================================================
# IanGavilan-Sprout  ·  mod_main
# -----------------------------------------------------------------------------
# Cooperative expansion for Brotato v1.1.15.4 (Godot 3.5), loaded by the Brotato
# ModLoader. Entry point: installs our script extensions, registers our content
# through Brotato's native mod API (ItemService.add_mod_item + the ItemService
# content arrays), and parks one persistent coordinator node the rest of the mod
# talks to.
#
# WHY runtime-resolved ModLoader API (see Gavilan-ShopAdvisor's note): this is an
# *unpacked* mod, so Godot's boot-time global-class scan parses these loose .gd
# files. Referencing the ModLoader's global classes (ModLoaderMod / ModLoaderLog)
# by NAME makes that scan resolve them, which trips the ModLoader's own cyclic
# reference in api/log.gd and disables all mods. So we resolve the ModLoader API
# at RUNTIME via load() and log with plain print() + a self-flushing file. We do
# NOT reference any ModLoader global class at parse time.
#
# Fail-soft is a hard project rule: every step is guarded so a mod error can
# never crash the base game (Definition_of_Done, CLAUDE.md).
# =============================================================================

const MOD_ID := "IanGavilan-Sprout"
const UNPACKED_DIR := "res://mods-unpacked/"
const MODLOADER_API := "res://addons/mod_loader/api/mod.gd"
const DBG_PATH := "user://sprout_debug.log"

var mod_dir_path := ""
var extensions_dir_path := ""

# Script extensions we install (paths relative to extensions/). Each entry MUST
# mirror a real vanilla path under res://. The install is defensive: a missing
# file is skipped, not fatal, so an in-progress mod still loads (fail soft).
# Populated as each solo-safe extension lands (see 02_Design + Code_Standards).
const SCRIPT_EXTENSIONS := [
	"entities/units/player/player.gd",   # registers each player with the Sprout coordinator (fans out to all co-op systems)
]


func _init() -> void:
	mod_dir_path = UNPACKED_DIR.plus_file(MOD_ID)
	extensions_dir_path = mod_dir_path.plus_file("extensions")

	_dbg("=== Sprout boot ===", true)
	_install_script_extensions()
	_add_coordinator_node()
	_dbg("init done")
	print("[%s] init done" % MOD_ID)


# Self-flushing debug log. Godot's stdout/godot.log only flushes on exit and a
# parse error in a runtime-loaded script fails silently, so we write our own line
# log to %APPDATA%/Brotato/sprout_debug.log for honest boot diagnostics.
func _dbg(msg, truncate := false) -> void:
	var f = File.new()
	var mode = File.READ_WRITE
	if truncate or not f.file_exists(DBG_PATH):
		mode = File.WRITE
	if f.open(DBG_PATH, mode) == OK:
		f.seek_end()
		f.store_line(str(msg))
		f.close()


func _install_script_extensions() -> void:
	var mod_api = load(MODLOADER_API)
	if mod_api == null:
		_dbg("ModLoader API failed to load; skipping extensions")
		return
	for ext in SCRIPT_EXTENSIONS:
		var abs_path = extensions_dir_path.plus_file(ext)
		# Defensive: only install extensions that actually exist and parse.
		if load(abs_path) == null:
			_dbg("extension missing or failed to parse, skipped: %s" % ext)
			continue
		mod_api.install_script_extension(abs_path)
		_dbg("installed extension: %s" % ext)


# The Sprout coordinator is a persistent, scene-independent node parked at
# /root/ModLoader/IanGavilan-Sprout/Sprout. It registers our content on ready and
# is where systems (revive, trading, shared readouts) hang their state so all our
# script extensions reach one place. Mirrors ShopAdvisor's Advisor-node pattern.
func _add_coordinator_node() -> void:
	var script = load(mod_dir_path.plus_file("sprout.gd"))
	if script == null:
		_dbg("sprout.gd failed to load (parse error); coordinator not added")
		return
	var coordinator = script.new()
	coordinator.name = "Sprout"
	add_child(coordinator)
	_dbg("coordinator node added")


func _ready() -> void:
	print("[%s] ready" % MOD_ID)
