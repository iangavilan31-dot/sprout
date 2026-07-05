extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  Content registry
# -----------------------------------------------------------------------------
# The one place Sprout adds content to Brotato. Uses the game's NATIVE content
# API, never edits vanilla:
#   - Items:      ItemService.add_mod_item(item)   (also registers the unlock)
#   - Weapons:    ItemService.weapons.push_back(w) + ProgressData.weapons_unlocked
#   - Characters: ItemService.characters.push_back(c) + ProgressData.characters_unlocked
# Schemas + these hooks are documented in 08_Reference/Brotato_Reference.md,
# read from the real decompile (item_service.gd, progress_data.gd, effect.gd).
#
# register_all() returns the number of elements registered (>= 0), or -1 on a
# hard failure. Every step is guarded: a bad element is skipped and logged, never
# thrown, so a partial content set still loads (fail-soft, Definition_of_Done).
# =============================================================================

# --- vanilla stat keys (see Brotato_Reference "The 14 vanilla stats") ---------
const STAT_MAX_HP := "stat_max_hp"
const STAT_HP_REGENERATION := "stat_hp_regeneration"
const STAT_LIFE_STEAL := "stat_life_steal"
const STAT_DAMAGE := "stat_damage"
const STAT_MELEE_DAMAGE := "stat_melee_damage"
const STAT_RANGED_DAMAGE := "stat_ranged_damage"
const STAT_ELEMENTAL_DAMAGE := "stat_elemental_damage"
const STAT_ATTACK_SPEED := "stat_attack_speed"
const STAT_CRIT_CHANCE := "stat_crit_chance"
const STAT_ENGINEERING := "stat_engineering"
const STAT_RANGE := "stat_range"
const STAT_ARMOR := "stat_armor"
const STAT_DODGE := "stat_dodge"
const STAT_SPEED := "stat_speed"
const STAT_LUCK := "stat_luck"
const STAT_HARVESTING := "stat_harvesting"

var _dbg = null  # FuncRef supplied by the coordinator


func register_all(dbg_funcref = null) -> int:
	_dbg = dbg_funcref
	if not _has_content_service():
		_log("ItemService/ProgressData not available; aborting registration")
		return -1

	var count := 0
	count += _register_items(_build_items())
	# Weapons, characters, and enemies are added here as their data + scenes land.
	# (Characters register as data now; their signature co-op effect behaviors and
	# weapon/enemy scenes are wired per-spec. See content/ subfolders.)
	return count


# --- item building ------------------------------------------------------------
# Filled from 02_Design/Content/Coop_Items_Set_1.md. Each entry is a real
# ItemData built in code. Pure-stat items use plain Effect resources; items with
# a co-op-only behavior attach a custom Effect subclass from content/effects/.
func _build_items() -> Array:
	return []


func _register_items(items: Array) -> int:
	var n := 0
	for item in items:
		if item == null:
			continue
		if ItemService.has_method("add_mod_item"):
			ItemService.add_mod_item(item)
			n += 1
			_log("registered item: %s" % item.my_id)
		else:
			_log("ItemService.add_mod_item missing; item skipped: %s" % item.my_id)
	return n


func _register_weapon(weapon) -> bool:
	if weapon == null:
		return false
	ItemService.weapons.push_back(weapon)
	if weapon.unlocked_by_default and not ProgressData.weapons_unlocked.has(weapon.weapon_id_hash):
		ProgressData.weapons_unlocked.push_back(weapon.weapon_id_hash)
	_log("registered weapon: %s" % weapon.weapon_id)
	return true


func _register_character(character) -> bool:
	if character == null:
		return false
	ItemService.characters.push_back(character)
	if character.unlocked_by_default and not ProgressData.characters_unlocked.has(character.my_id_hash):
		ProgressData.characters_unlocked.push_back(character.my_id_hash)
	_log("registered character: %s" % character.my_id)
	return true


# --- effect factory -----------------------------------------------------------
# A plain vanilla stat effect: +value to `stat_key` for whoever holds the item.
# apply(player_index) mutates RunData.get_player_effects(player_index) (per-player
# by construction, so it satisfies the "never assume player 0" rule for free).
func make_stat_effect(stat_key: String, value: int) -> Effect:
	var e := Effect.new()
	e.key = stat_key
	e.value = value
	e.storage_method = 0  # Effect.StorageMethod.SUM
	e.effect_sign = 3     # Effect.Sign.FROM_VALUE
	return e


# --- helpers ------------------------------------------------------------------
func _has_content_service() -> bool:
	# These are Brotato autoload singletons; present at mod-load time in a real run.
	return typeof(ItemService) != TYPE_NIL and typeof(ProgressData) != TYPE_NIL


func _log(msg) -> void:
	if _dbg != null and _dbg is FuncRef and _dbg.is_valid():
		_dbg.call_func("[registry] " + str(msg))
	else:
		print("[Sprout registry] " + str(msg))
