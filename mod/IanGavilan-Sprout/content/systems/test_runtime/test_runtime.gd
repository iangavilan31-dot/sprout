extends SceneTree

# =============================================================================
# IanGavilan-Sprout  ·  runtime WIRING smoke test
# -----------------------------------------------------------------------------
# Exercises the RUNTIME nodes (not just the pure logic): that each system, driven
# through a tick with test-double Brotato autoloads, reads the right vanilla state
# and applies the right effect. This closes the gap between "pure logic verified"
# (test_logic.gd) + "parses in Godot" (parse-check) and "the node actually calls
# the game APIs correctly." It does NOT need real Brotato — it uses recording
# stubs — so, like test_logic.gd, it runs anywhere Godot 3.5/3.6 exists.
#
# HARNESS (test-only; scripts in this folder):
#   - stubs/RunData.gd, stubs/Keys.gd, stubs/TempStats.gd  -> registered as the
#     autoloads RunData / Keys / TempStats (TempStats + RunData record/serve data).
#   - fake_player.gd -> a Node2D double with player_index / dead / global_position
#     / on_healing_effect.
# RUN (see this folder's README.md for the project.godot autoload block):
#   godot --path <harness-project> --no-window -s res://.../test_runtime.gd
# Exit code == number of failed assertions (0 = all green).
# VERIFIED: 18/18 pass in Godot 3.6.stable (2026-07-05). Covers Conduit / Medic /
# Team Synergy + Co-op Items Set 2 (Covering Fire / Kindred / Last Stand) and the
# same-stat buff-stacking reconcile.
# =============================================================================

const SYS_DIR := "res://mods-unpacked/IanGavilan-Sprout/content/systems/"

var _pass := 0
var _fail := 0
# The stub autoloads, fetched from the tree at RUNTIME. This script must NOT name
# RunData / TempStats / Keys as global identifiers: the `-s` main script is
# compiled before autoloads register, so a bare reference fails to compile (the
# mod scripts, loaded later, resolve the same autoload globals fine).
var _rd = null
var _ts = null


func _init() -> void:
	# Defer so the autoload nodes exist under root before we run.
	call_deferred("_run")


func _run() -> void:
	_rd = get_root().get_node("RunData")
	_ts = get_root().get_node("TempStats")
	_test_conduit_applies_transfer()
	_test_conduit_drops_when_partner_out_of_range()
	_test_mend_heals_injured_partner()
	_test_synergy_activates_after_debounce()
	_test_covering_fire_spread()
	_test_covering_fire_clumped()
	_test_kindred_shared_items()
	_test_last_stand_last_one_up()
	_test_last_stand_solo_never()
	_test_coop_items_same_stat_stacks()
	_test_twin_engines_partner_turrets()
	_test_rally_banner_cross_grant()
	_test_tag_team_cross_burst()
	_test_split_focus_targets()
	_test_vanguard_enemies_between()
	_test_beacon_totem_buffs_ally()
	print("\n[test_runtime] %d passed, %d failed" % [_pass, _fail])
	quit(_fail)


# Conduit at (0,0) with 40% Damage / 30% Attack-Speed, partner in range at (50,0):
# a 50% share (20 / 15) must be applied to the PARTNER's index via TempStats.
func _test_conduit_applies_transfer() -> void:
	_ts.reset()
	_rd.reset()
	_rd.characters = { 0: "sprout_char_conduit" }
	_rd.stats = { "0:1": 40, "0:2": 30 }  # hashes 1=percent_damage, 2=attack_speed

	var sys = _new_system("conduit_link.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(50, 0)))
	sys._process(0.2)  # > TICK_INTERVAL

	_expect(_has_call(_ts.calls, "add", 1, 20, 1), "Conduit transfers 50%% of 40 Damage (=20) to partner 1")
	_expect(_has_call(_ts.calls, "add", 2, 15, 1), "Conduit transfers 50%% of 30 Attack Speed (=15) to partner 1")
	_expect(not _touches_index(_ts.calls, 0), "Conduit never buffs itself (index 0 untouched)")


# Move the partner out of Link range: the previously-applied buff must be released.
func _test_conduit_drops_when_partner_out_of_range() -> void:
	_ts.reset()
	_rd.reset()
	_rd.characters = { 0: "sprout_char_conduit" }
	_rd.stats = { "0:1": 40, "0:2": 30 }

	var sys = _new_system("conduit_link.gd")
	var p0 = _player(0, Vector2(0, 0))
	var p1 = _player(1, Vector2(50, 0))
	sys.on_player_ready(p0)
	sys.on_player_ready(p1)
	sys._process(0.2)                 # apply
	p1.position = Vector2(9999, 0)    # partner runs far away
	_ts.reset()
	sys._process(0.2)                 # should release

	_expect(_has_call(_ts.calls, "remove", 1, 20, 1), "out-of-range partner has the Damage buff removed")
	_expect(_has_call(_ts.calls, "remove", 2, 15, 1), "out-of-range partner has the Attack Speed buff removed")


# Medic at (0,0), injured partner (5/10 HP) in range at (50,0): one 0.5s tick at
# 3 hp/s must heal 1 whole HP into the PARTNER via on_healing_effect.
func _test_mend_heals_injured_partner() -> void:
	_rd.reset()
	_rd.characters = { 0: "sprout_char_medic" }
	_rd.health = { 1: [5, 10] }   # partner injured; medic (0) absent => full/skip

	var sys = _new_system("medic_mend.gd")
	var medic = _player(0, Vector2(0, 0))
	var partner = _player(1, Vector2(50, 0))
	sys.on_player_ready(medic)
	sys.on_player_ready(partner)
	sys._process(0.5)                 # 3 hp/s * 0.5s = 1.5 -> heal 1

	_expect(partner.heals.size() >= 1 and int(partner.heals[0]) == 1, "Medic heals 1 HP into the injured partner")
	_expect(medic.heals.size() == 0, "Medic does not heal itself here (self at full / skipped)")


# Conduit + an attack-speed carry partner: after DEBOUNCE_TICKS recomputes the
# "Feed the Muzzle" synergy must be active in the read-only API.
func _test_synergy_activates_after_debounce() -> void:
	_rd.reset()
	_rd.characters = { 0: "sprout_char_conduit" }
	_rd.stats = { "1:2": 70 }     # partner (idx 1) has 70% Attack Speed (hash 2)

	var sys = _new_system("team_synergy.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(50, 0)))
	sys._process(0.6)                 # recompute 1 (>= RECOMPUTE_INTERVAL)
	sys._process(0.6)                 # recompute 2 -> passes DEBOUNCE_TICKS

	var active = sys.get_active_synergies()
	_expect(_has_synergy(active, "feed_the_muzzle"), "Feed the Muzzle activates after the debounce window")


# --- CoopItemsSystem (Set 2) wiring ------------------------------------------
# Hashes match the Keys stub: percent_damage=1, attack_speed=2, speed=3, range=8.

# Covering Fire holder, partner alive and FAR (>= 220px): +12 Damage / +15 Range
# applied to the HOLDER (idx 0), via the pure-logic decision -> hash mapping.
func _test_covering_fire_spread() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_covering_fire"] }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(300, 0)))  # spread out
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 12, 0), "Covering Fire: spread out -> +12 Damage on the holder")
	_expect(_has_call(_ts.calls, "add", 8, 15, 0), "Covering Fire: spread out -> +15 Range on the holder")


# Same holder, partner CLOSE (within the spread threshold): no buff (that is
# Buddy System's job; Covering Fire only pays when you are apart).
func _test_covering_fire_clumped() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_covering_fire"] }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(100, 0)))  # too close
	sys._process(0.2)

	_expect(not _touches_index(_ts.calls, 0), "Covering Fire: clumped -> no buff applied")


# Kindred holder shares 2 item TYPES with the partner (x, y): +6*2 = +12 Damage.
func _test_kindred_shared_items() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_kindred", "x", "y"], 1: ["x", "y", "z"] }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(500, 0)))
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 12, 0), "Kindred: 2 shared item types -> +12 Damage on the holder")


# Last Stand holder is the last one up (partner dead, run count 2): full burst.
func _test_last_stand_last_one_up() -> void:
	_ts.reset()
	_rd.reset()
	_rd.player_count = 2
	_rd.items = { 0: ["sprout_item_last_stand"] }
	_rd.health = { 0: [10, 10], 1: [0, 10] }  # partner at 0 HP (out for the run)

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	var p1 = _player(1, Vector2(50, 0))
	p1.dead = true
	sys.on_player_ready(p1)
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 30, 0), "Last Stand: last one up -> +30 Damage")
	_expect(_has_call(_ts.calls, "add", 2, 20, 0), "Last Stand: last one up -> +20 Attack Speed")
	_expect(_has_call(_ts.calls, "add", 3, 15, 0), "Last Stand: last one up -> +15 Speed")


# Solo run (player_count 1): Last Stand can never trigger (no partner slot).
func _test_last_stand_solo_never() -> void:
	_ts.reset()
	_rd.reset()
	_rd.player_count = 1
	_rd.items = { 0: ["sprout_item_last_stand"] }
	_rd.health = { 0: [10, 10] }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys._process(0.2)

	_expect(not _touches_index(_ts.calls, 0), "Last Stand: solo run never triggers (no partner slot)")


# The refactor's whole point: two items on the SAME stat sum into ONE reconcile,
# instead of clobbering each other. Buddy (partner in range -> +15 Damage) +
# Kindred (2 shared types -> +12 Damage) must apply a single +27 Damage add.
func _test_coop_items_same_stat_stacks() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_buddy_system", "sprout_item_kindred", "x", "y"], 1: ["x", "y"] }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(80, 0)))  # in Buddy range
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 27, 0), "Buddy + Kindred on Damage sum to a single +27 add")
	_expect(_damage_add_count(_ts.calls, 1, 0) == 1, "same-stat buffs reconcile in ONE op, not two clobbering writes")


# --- CoopItemsSystem (Set 3) wiring ------------------------------------------
# Hashes match the Keys stub: percent_damage=1, attack_speed=2, speed=3,
# engineering=7, range=8.

# 17. Twin Engines: holder (idx 0), partner (idx 1) fielding 3 structures ->
# +4*3 = +12 Engineering on the HOLDER (reads RunData.get_nb_structures).
func _test_twin_engines_partner_turrets() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_twin_engines"] }
	_rd.structures = { 1: 3 }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(60, 0)))
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 7, 12, 0), "Twin Engines: 3 partner turrets -> +12 Engineering on the holder")


# 21. Rally Banner: holder (idx 0) below 30% HP grants the PARTNER (idx 1), not
# itself, +25 Damage. Verifies the cross-player grant lands on the recipient.
func _test_rally_banner_cross_grant() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_rally_banner"] }
	_rd.health = { 0: [2, 10], 1: [10, 10] }  # holder at 20% HP, partner full

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(60, 0)))
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 25, 1), "Rally Banner: self low -> partner (idx 1) gets +25 Damage")
	_expect(not _touches_index(_ts.calls, 0), "Rally Banner: the low holder buffs the partner, never itself")


# 19. Tag Team: two potatoes cross (within CROSS_PX) -> both hold a +25 Speed
# burst the same tick (edge fires, burst active while the timer runs).
func _test_tag_team_cross_burst() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_tag_team"], 1: ["sprout_item_tag_team"] }

	var sys = _new_system("coop_items.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(20, 0)))  # crossing (<= 44px)
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 3, 25, 0), "Tag Team: a cross grants +25 Speed to player 0")
	_expect(_has_call(_ts.calls, "add", 3, 25, 1), "Tag Team: a cross grants +25 Speed to player 1")


# 14. Split Focus: holder (idx 0) and partner (idx 1) with a DIFFERENT nearest
# enemy each -> +18 Damage on the holder (reads EntitySpawner.enemies).
func _test_split_focus_targets() -> void:
	_ts.reset()
	_rd.reset()
	_rd.items = { 0: ["sprout_item_split_focus"] }
	_install_spawner([Vector2(10, 0), Vector2(490, 0)])  # one enemy near each potato

	var sys = _new_system("coop_items.gd")
	# Split Focus reads the tree (EntitySpawner), so the system must live in it.
	get_root().add_child(sys)
	sys.set_process(false)  # drive it manually, no engine double-tick
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(500, 0)))  # far apart, different nearest enemy
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 18, 0), "Split Focus: different nearest targets -> +18 Damage on the holder")
	sys.queue_free()
	_remove_spawner()


# --- CoopCharactersSystem wiring ---------------------------------------------

# Vanguard (idx 0), partner (idx 1) at 200px; one enemy in the corridor between
# them -> +6 Damage on the Vanguard (reads EntitySpawner.enemies).
func _test_vanguard_enemies_between() -> void:
	_ts.reset()
	_rd.reset()
	_rd.characters = { 0: "sprout_char_vanguard" }
	_install_spawner([Vector2(100, 5)])  # one enemy on the corridor midline

	var sys = _new_system("coop_characters.gd")
	get_root().add_child(sys)          # Vanguard reads the tree (EntitySpawner)
	sys.set_process(false)
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(200, 0)))
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 6, 0), "Vanguard: 1 enemy between the partners -> +6 Damage on the Vanguard")
	sys.queue_free()
	_remove_spawner()


# Beacon (idx 0) plants a totem at its position; the in-range ally (idx 1) gets
# +20 Damage / +15 Attack Speed, and the Beacon itself gets nothing.
func _test_beacon_totem_buffs_ally() -> void:
	_ts.reset()
	_rd.reset()
	_rd.characters = { 0: "sprout_char_beacon" }

	var sys = _new_system("coop_characters.gd")
	sys.on_player_ready(_player(0, Vector2(0, 0)))
	sys.on_player_ready(_player(1, Vector2(50, 0)))  # within the totem radius (180)
	sys._process(0.2)

	_expect(_has_call(_ts.calls, "add", 1, 20, 1), "Beacon: in-range ally gets +20 Damage")
	_expect(_has_call(_ts.calls, "add", 2, 15, 1), "Beacon: in-range ally gets +15 Attack Speed")
	_expect(not _touches_index(_ts.calls, 0), "Beacon: the totem never buffs the Beacon itself")


# Build a stub current_scene with an EntitySpawner child holding enemy Node2Ds at
# the given positions, matching what _gather_enemies() reads in a real run.
func _install_spawner(positions: Array) -> void:
	var scene = Node.new()
	scene.name = "StubScene"
	var spawner = load("res://mods-unpacked/IanGavilan-Sprout/content/systems/test_runtime/stubs/StubSpawner.gd").new()
	spawner.name = "EntitySpawner"
	scene.add_child(spawner)
	get_root().add_child(scene)
	var enemies := []
	for p in positions:
		var e = Node2D.new()
		spawner.add_child(e)
		e.global_position = p
		enemies.append(e)
	spawner.enemies = enemies
	set_current_scene(scene)


func _remove_spawner() -> void:
	var scene = current_scene
	if scene != null:
		set_current_scene(null)
		scene.queue_free()


func _damage_add_count(calls: Array, h: int, idx: int) -> int:
	var n := 0
	for c in calls:
		if c[0] == "add" and int(c[1]) == h and int(c[3]) == idx:
			n += 1
	return n


# --- harness helpers ----------------------------------------------------------
func _new_system(file: String):
	var script = load(SYS_DIR + file)
	return script.new()


func _player(idx: int, pos: Vector2):
	var P = _load_fake()
	var p = P.new()
	p.player_index = idx
	# Add to the tree so global_position tracks later `position` mutations
	# (a detached Node2D does not recompute its global transform on change).
	get_root().add_child(p)
	p.position = pos
	return p


func _load_fake():
	for base in ["res://fake_player.gd", "res://mods-unpacked/IanGavilan-Sprout/content/systems/test_runtime/fake_player.gd"]:
		var s = load(base)
		if s != null:
			return s
	push_error("[test_runtime] fake_player.gd not found")
	return null


func _has_call(calls: Array, op: String, h: int, v: int, idx: int) -> bool:
	for c in calls:
		if c[0] == op and int(c[1]) == h and int(c[2]) == v and int(c[3]) == idx:
			return true
	return false


func _touches_index(calls: Array, idx: int) -> bool:
	for c in calls:
		if int(c[3]) == idx:
			return true
	return false


func _has_synergy(active: Array, id: String) -> bool:
	for s in active:
		if s["id"] == id:
			return true
	return false


func _expect(cond: bool, label: String) -> void:
	if cond:
		_pass += 1
		print("  ok   " + label)
	else:
		_fail += 1
		printerr("  FAIL " + label)
