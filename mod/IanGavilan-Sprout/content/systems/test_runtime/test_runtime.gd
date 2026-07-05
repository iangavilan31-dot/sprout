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
# VERIFIED: 8/8 pass in Godot 3.6.stable (2026-07-05).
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
