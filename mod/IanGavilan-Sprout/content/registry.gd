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

# Tiers (ItemParentData.Tier enum): COMMON=0, UNCOMMON=1, RARE=2, LEGENDARY=3.
const TIER_COMMON := 0
const TIER_UNCOMMON := 1
const TIER_RARE := 2

# Co-op item ids (must match content/systems/coop_items.gd).
# Set 1
const ID_BUDDY_SYSTEM := "sprout_item_buddy_system"
const ID_GUARDIAN_INSTINCT := "sprout_item_guardian_instinct"
const ID_SECOND_WIND := "sprout_item_second_wind"
# Set 2
const ID_COVERING_FIRE := "sprout_item_covering_fire"
const ID_KINDRED := "sprout_item_kindred"
const ID_LAST_STAND := "sprout_item_last_stand"
# Set 3 (Coop_Expansion_Brief features 14 to 21)
const ID_SPLIT_FOCUS := "sprout_item_split_focus"
const ID_OVERWATCH := "sprout_item_overwatch"
const ID_SYMPATHETIC_CRIT := "sprout_item_sympathetic_crit"
const ID_TWIN_ENGINES := "sprout_item_twin_engines"
const ID_SECOND_HEART := "sprout_item_second_heart"
const ID_TAG_TEAM := "sprout_item_tag_team"
const ID_SHARED_RESERVES := "sprout_item_shared_reserves"
const ID_RALLY_BANNER := "sprout_item_rally_banner"

# --- co-op characters (Coop_Expansion_Brief) ---------------------------------
# GATED FLIP: authored with GEEKED's proven registration schema (which shipped
# selectable characters in this exact game), but NOT registered until the first
# in-game boot confirms the schema + starter weapons load and real art lands (the
# project's "no half-characters" rule, STATE). Vanguard + Beacon have live
# signature runtimes (content/systems/coop_characters.gd); the other four carry
# stat biases now and get their signature hook at boot. Flip this to true then.
const REGISTER_CHARACTERS := false

const CHAR_SCRIPT := "res://items/characters/character_data.gd"
const CHAR_ID_BEACON := "sprout_char_beacon"
const CHAR_ID_CHAINBOUND := "sprout_char_chainbound"
const CHAR_ID_QUARTERMASTER := "sprout_char_quartermaster"
const CHAR_ID_VANGUARD := "sprout_char_vanguard"
const CHAR_ID_ECHO := "sprout_char_echo"
const CHAR_ID_SENTINEL := "sprout_char_sentinel"

# Safe vanilla starter weapons (verified paths in the decompile).
const WEAPON_FIST := "res://weapons/melee/fist/1/fist_data.tres"
const WEAPON_PISTOL := "res://weapons/ranged/pistol/1/pistol_data.tres"
# Vanilla character icons as placeholders until Sprout art lands (never null).
const FB_ICON := "res://items/characters/well_rounded/well_rounded_icon.png"

const DISPLAY_EFFECT_PATH := "res://mods-unpacked/IanGavilan-Sprout/content/effects/coop_display_effect.gd"
# Placeholder icon so items render without a crash before real art lands (art is
# asset-gated). VISUAL TODO: replace with Sprout icons (see Art_Prompt_Sheets).
const PLACEHOLDER_ICON := "res://items/stats/empty.png"

var _dbg = null  # FuncRef supplied by the coordinator


func register_all(dbg_funcref = null) -> int:
	_dbg = dbg_funcref
	if not _has_content_service():
		_log("ItemService/ProgressData not available; aborting registration")
		return -1

	_register_effect_classes()

	var count := 0
	count += _register_items(_build_items())
	# Characters are authored (GEEKED schema) but gated behind REGISTER_CHARACTERS
	# until the first in-game boot + art (see the const's note). Weapons/enemies/
	# bosses land as their scenes + art do.
	if REGISTER_CHARACTERS:
		count += _register_characters()
	return count


# Register our custom Effect subclasses so a saved run can re-instantiate them
# (ItemParentData.deserialize matches ItemService.effects by get_id()).
func _register_effect_classes() -> void:
	var cls = load(DISPLAY_EFFECT_PATH)
	if cls == null:
		_log("coop_display_effect.gd failed to load; save/continue of co-op items may lose tooltips")
		return
	# Only add once (idempotent across re-inits).
	for e in ItemService.effects:
		if e != null and e.has_method("get_id") and e.get_id() == "sprout_coop_display":
			return
	ItemService.effects.push_back(cls.new())


# --- item building ------------------------------------------------------------
# From 02_Design/Content/Coop_Items_Set_1.md. Each is a real ItemData. These
# three have CONDITIONAL buffs, so their behavior is driven by CoopItemsSystem at
# runtime; the ItemData carries only identity + a display-only tooltip effect.
func _build_items() -> Array:
	var items := []
	items.append(_make_coop_item(
		ID_BUDDY_SYSTEM, "Buddy System", TIER_COMMON, 8,
		"+15% Damage while close to your partner."))
	items.append(_make_coop_item(
		ID_SECOND_WIND, "Second Wind", TIER_UNCOMMON, 20,
		"After your partner revives you, gain +25% Attack Speed for the rest of the wave."))
	items.append(_make_coop_item(
		ID_GUARDIAN_INSTINCT, "Guardian Instinct", TIER_UNCOMMON, 20,
		"+20% Speed while your partner is below 30% HP."))
	# --- Set 2 (02_Design/Content/Coop_Items_Set_2.md) ---
	items.append(_make_coop_item(
		ID_COVERING_FIRE, "Covering Fire", TIER_COMMON, 8,
		"+12% Damage and +15% Range while spread out from your partner."))
	items.append(_make_coop_item(
		ID_KINDRED, "Kindred", TIER_UNCOMMON, 20,
		"+6% Damage for each item you and your partner both own."))
	items.append(_make_coop_item(
		ID_LAST_STAND, "Last Stand", TIER_UNCOMMON, 25,
		"While your partner is down and you are the last one standing: +30% Damage, +20% Attack Speed, +15% Speed."))
	# --- Set 3 (Coop_Expansion_Brief features 14 to 21) ---
	items.append(_make_coop_item(
		ID_SPLIT_FOCUS, "Split Focus", TIER_COMMON, 8,
		"+18% Damage while you and your partner attack different targets."))
	items.append(_make_coop_item(
		ID_OVERWATCH, "Overwatch", TIER_UNCOMMON, 20,
		"+35% Damage against enemies that are attacking your partner."))
	items.append(_make_coop_item(
		ID_SYMPATHETIC_CRIT, "Sympathetic Crit", TIER_UNCOMMON, 25,
		"Your critical hits grant your partner up to +15% Crit Chance, decaying over time."))
	items.append(_make_coop_item(
		ID_TWIN_ENGINES, "Twin Engines", TIER_UNCOMMON, 20,
		"+4 Engineering for each turret your partner has fielded (up to 6)."))
	items.append(_make_coop_item(
		ID_SECOND_HEART, "Second Heart", TIER_RARE, 40,
		"Once per run, survive a lethal hit at 1 HP if your partner is still alive."))
	items.append(_make_coop_item(
		ID_TAG_TEAM, "Tag Team", TIER_COMMON, 8,
		"When you and your partner cross paths, you both gain +25% Speed for 2 seconds."))
	items.append(_make_coop_item(
		ID_SHARED_RESERVES, "Shared Reserves", TIER_UNCOMMON, 20,
		"Your partner's overheal spills to you as shield (up to 15)."))
	items.append(_make_coop_item(
		ID_RALLY_BANNER, "Rally Banner", TIER_UNCOMMON, 20,
		"While you are below 30% HP, your partner gains +25% Damage."))
	return items


func _make_coop_item(id: String, display_name: String, tier: int, value: int, tooltip: String):
	var item = ItemData.new()
	item.my_id = id
	# Force the id hash now: add_mod_item reads my_id_hash immediately, but the
	# vanilla _init generates it via call_deferred (would still be empty here).
	item.my_id_hash = Keys.generate_hash(id)
	item.name = display_name
	item.tier = tier
	item.value = value
	item.max_nb = -1
	item.unlocked_by_default = true
	item.can_be_looted = true
	item.is_lockable = true
	item.tags = []
	item.item_appearances = []
	item.icon = load(PLACEHOLDER_ICON)

	var display = load(DISPLAY_EFFECT_PATH)
	if display != null:
		var eff = display.new()
		eff.setup(tooltip)
		item.effects = [eff]
	else:
		item.effects = []
	return item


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
	# Re-init safety: skip if a character with this id is already present.
	for existing in ItemService.characters:
		if existing != null and existing.my_id == character.my_id:
			return false
	ItemService.characters.push_back(character)
	if character.unlocked_by_default and not ProgressData.characters_unlocked.has(character.my_id_hash):
		ProgressData.characters_unlocked.push_back(character.my_id_hash)
	_log("registered character: %s" % character.my_id)
	return true


# --- co-op character building (GEEKED-proven CharacterData schema) -------------
# Each is a real CharacterData with stat-bias effects + a vanilla starter weapon +
# a placeholder icon. The co-op SIGNATURE is a runtime system keyed on the id
# (content/systems/coop_characters.gd for Vanguard/Beacon; the rest are gated).
func _register_characters() -> int:
	var n := 0
	for c in _build_characters():
		if _register_character(c):
			n += 1
	return n


func _build_characters() -> Array:
	var out := []
	# 1. Beacon — support totem-planter: team-facing, weak solo trigger.
	out.append(_make_character(CHAR_ID_BEACON, "Beacon", WEAPON_PISTOL,
		[["stat_max_hp", 20], ["stat_range", 40], ["stat_engineering", 20], ["stat_percent_damage", -10]],
		["stat_engineering", "stat_range"]))
	# 2. Chainbound — tethered bruiser (chain shreds crossers).
	out.append(_make_character(CHAR_ID_CHAINBOUND, "Chainbound", WEAPON_FIST,
		[["stat_melee_damage", 25], ["stat_max_hp", 40], ["stat_armor", 6], ["stat_speed", -6]],
		["stat_melee_damage", "stat_max_hp"]))
	# 3. Quartermaster — economy: bankrolls the partner, weak trigger.
	out.append(_make_character(CHAR_ID_QUARTERMASTER, "Quartermaster", WEAPON_PISTOL,
		[["stat_harvesting", 50], ["stat_luck", 60], ["stat_max_hp", 15], ["stat_percent_damage", -25]],
		["stat_harvesting", "stat_luck"]))
	# 4. Vanguard — front-liner: damage scales with the corridor to the partner.
	out.append(_make_character(CHAR_ID_VANGUARD, "Vanguard", WEAPON_FIST,
		[["stat_max_hp", 50], ["stat_armor", 10], ["stat_melee_damage", 15], ["stat_speed", -4]],
		["stat_max_hp", "stat_melee_damage"]))
	# 5. Echo — mimic: mirrors the partner's strongest weapon class each wave.
	out.append(_make_character(CHAR_ID_ECHO, "Echo", WEAPON_PISTOL,
		[["stat_percent_damage", 10], ["stat_attack_speed", 15], ["stat_luck", 20], ["stat_max_hp", 10]],
		["stat_attack_speed", "stat_luck"]))
	# 6. Sentinel — guardian: shields the lowest ally, weak on itself.
	out.append(_make_character(CHAR_ID_SENTINEL, "Sentinel", WEAPON_PISTOL,
		[["stat_max_hp", 60], ["stat_armor", 12], ["stat_hp_regeneration", 3], ["stat_percent_damage", -15]],
		["stat_max_hp", "stat_armor"]))
	return out


func _make_character(my_id: String, display_name: String, starter_weapon_path: String, stat_pairs: Array, wanted_tags: Array):
	var char_script = load(CHAR_SCRIPT)
	if char_script == null:
		_log("CHAR_SCRIPT failed to load; cannot build %s" % my_id)
		return null
	var c = char_script.new()
	c.my_id = my_id
	c.name = display_name
	c.tier = 0
	c.value = 1
	c.unlocked_by_default = true
	if "can_be_looted" in c:
		c.can_be_looted = true
	if "is_lockable" in c:
		c.is_lockable = true
	c.icon = _res_or_null(FB_ICON)  # VISUAL TODO: replace with Sprout portraits (Art_Prompt_Sheets)
	c.effects = _make_char_effects(stat_pairs)
	c.tags = []
	if "item_appearances" in c:
		c.item_appearances = []          # default potato body -> never invisible
	if "wanted_tags" in c:
		c.wanted_tags = wanted_tags
	if "banned_item_groups" in c:
		c.banned_item_groups = []
	if "banned_items" in c:
		c.banned_items = []
	if "banned_upgrades" in c:
		c.banned_upgrades = []
	var starter = _res_or_null(starter_weapon_path)
	c.starting_weapons = [starter] if starter != null else []
	c.starting_items = []
	if c.has_method("_generate_hashes"):
		c._generate_hashes()
	if not ("my_id_hash" in c) or c.my_id_hash == null:
		c.my_id_hash = Keys.generate_hash(my_id)
	return c


# Build stat-bias effects for a character (same shape as make_stat_effect, but
# sets the extra fields CharacterData effects expect and regenerates hashes now).
func _make_char_effects(stat_pairs: Array) -> Array:
	var out := []
	for pair in stat_pairs:
		var e := Effect.new()
		e.key = str(pair[0])
		e.value = int(pair[1])
		e.storage_method = 0   # SUM
		e.effect_sign = 3      # FROM_VALUE
		if "text_key" in e:
			e.text_key = ""
		if "custom_key" in e:
			e.custom_key = ""
		if "custom_args" in e:
			e.custom_args = []
		if e.has_method("_generate_hashes"):
			e._generate_hashes()
		out.append(e)
	return out


func _res_or_null(path: String):
	var r = load(path)
	if r == null:
		_log("resource missing (using null/fallback): %s" % path)
	return r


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
