extends SceneTree

# =============================================================================
# IanGavilan-Sprout  ·  net/ pure-logic test runner
# -----------------------------------------------------------------------------
# Headless unit tests for the transport-agnostic, engine-only netcode logic:
# protocol (quantize/framing), interp_buffer (interpolation), reconcile
# (nudge-not-snap), snapshot (delta compression). NO GodotSteam, NO Brotato, NO
# window: pure math, so this runs anywhere Godot 3.5 exists.
#
# RUN (from a project where these files sit at res://net/, e.g. the GATE 0 spike
# project, or the mod's unpacked dir):
#     godot --path <project> --no-window -s res://net/test_net.gd
# (Godot 3.5 uses --no-window; --headless is the Godot 4.x spelling.)
# Exit code == number of failed assertions (0 = all green).
# VERIFIED: 22/22 pass in Godot 3.5.3-stable (2026-07-04).
#
# These tests are also the written self-review of the net/ logic the vault calls
# "reviewable by reasoning": each case states the hand-traced expected value.
# =============================================================================

var _pass := 0
var _fail := 0


func _init() -> void:
	var P = _load_net("protocol.gd")
	var IB = _load_net("interp_buffer.gd")
	var RC = _load_net("reconcile.gd")
	var SN = _load_net("snapshot.gd")
	var VH = _load_net("version_handshake.gd")

	if P == null or IB == null or RC == null or SN == null:
		push_error("[test_net] could not load net scripts; run from a project with net/ at res://net/")
		quit(1)
		return

	_test_protocol(P)
	_test_reconcile(RC)
	_test_interp(IB)
	_test_snapshot(SN)
	if VH != null:
		_test_handshake(VH)

	print("\n[test_net] %d passed, %d failed" % [_pass, _fail])
	quit(_fail)


# --- protocol -----------------------------------------------------------------
func _test_protocol(P) -> void:
	# quantize rounds to nearest whole pixel, away from zero on .5
	_expect(P.quantize(Vector2(3.4, -2.6)) == Vector2(3, -3), "quantize(3.4,-2.6) -> (3,-3)")
	_expect(P.quantize(Vector2(2.5, -2.5)) == Vector2(3, -3), "quantize(.5) rounds away from zero")

	# encode/decode round-trips message type + payload
	var payload := { "t": 1.5, "e": [[1, 10, 20], [2, -5, 7]] }
	var bytes = P.encode(P.Msg.SNAPSHOT, payload)
	var back = P.decode(bytes)
	_expect(back.type == P.Msg.SNAPSHOT, "decode preserves msg type")
	_expect(back.payload.t == 1.5, "decode preserves float field")
	_expect(back.payload.e[1][1] == -5, "decode preserves nested rows")


# --- reconcile ----------------------------------------------------------------
func _test_reconcile(RC) -> void:
	var d := 0.1
	# deadzone: within DEADZONE_PX, leave prediction alone
	_expect(RC.reconcile(Vector2.ZERO, Vector2(1, 0), d) == Vector2.ZERO, "reconcile deadzone holds prediction")
	# snap: >= SNAP_PX is a forced move, accept authoritative directly
	_expect(RC.reconcile(Vector2.ZERO, Vector2(100, 0), d) == Vector2(100, 0), "reconcile snap accepts truth")
	# ease with cap: err 50, full ease fraction, capped to MAX_CORRECTION_SPEED*delta = 24
	var eased = RC.reconcile(Vector2.ZERO, Vector2(50, 0), d)
	_expect(_approx(eased, Vector2(24, 0)), "reconcile eases capped at 24px this frame (got %s)" % str(eased))
	# ease never overshoots the target
	var near = RC.reconcile(Vector2.ZERO, Vector2(5, 0), 1.0)
	_expect(near.x <= 5.0 + 0.001, "reconcile never overshoots target")


# --- version handshake (robustness D) -----------------------------------------
func _test_handshake(VH) -> void:
	# semver parsing, with missing parts and malformed input.
	var v = VH.parse_semver("1.2.3")
	_expect(v["ok"] and v["major"] == 1 and v["minor"] == 2 and v["patch"] == 3, "semver 1.2.3 parses")
	_expect(VH.parse_semver("2")["major"] == 2, "semver with missing parts defaults to 0")
	_expect(not VH.parse_semver("1.x.0")["ok"], "non-numeric semver part -> not ok")

	var v010 = VH.local_info("0.1.0")
	# identical installs -> ok.
	var same = VH.check(v010, VH.local_info("0.1.0"))
	_expect(same["ok"] and same["severity"] == VH.SEV_OK, "identical installs -> OK")
	# minor/patch differ -> playable WARN.
	var minor = VH.check(v010, VH.local_info("0.1.5"))
	_expect(minor["ok"] and minor["severity"] == VH.SEV_WARN, "patch differ -> playable WARN")
	# major differ -> FATAL, cannot connect.
	var major = VH.check(v010, VH.local_info("1.0.0"))
	_expect(not major["ok"] and major["severity"] == VH.SEV_FATAL, "major differ -> FATAL")
	# protocol differ -> FATAL even if the semver matches.
	var proto = VH.check(v010, { "mod": "0.1.0", "protocol": 99 })
	_expect(not proto["ok"] and proto["severity"] == VH.SEV_FATAL, "protocol differ -> FATAL")
	# missing/garbled remote info -> FATAL, never a crash (fail soft).
	_expect(not VH.check(v010, {})["ok"], "remote with no info -> FATAL, no crash")
	_expect(not VH.check(v010, VH.local_info("bad.version"))["ok"], "unreadable remote semver -> FATAL")


# --- interp_buffer ------------------------------------------------------------
func _test_interp(IB) -> void:
	var b = IB.new()
	_expect(not b.has_data(), "empty buffer has no data")
	b.push(0.0, Vector2(0, 0))
	b.push(1.0, Vector2(10, 0))
	# out-of-order push is dropped
	b.push(0.5, Vector2(999, 999))
	_expect(_approx(b.sample(0.5), Vector2(5, 0)), "interp midpoint -> (5,0)")
	_expect(_approx(b.sample(-1.0), Vector2(0, 0)), "interp clamps below first sample")
	_expect(_approx(b.sample(2.0), Vector2(10, 0)), "interp holds last sample")

	# MAX_SAMPLES trims the oldest
	var b2 = IB.new()
	for i in range(40):
		b2.push(float(i), Vector2(i, 0))
	_expect(b2.sample(0.0) == Vector2(8, 0), "buffer trims to MAX_SAMPLES (oldest 8 dropped)")


# --- snapshot delta -----------------------------------------------------------
func _test_snapshot(SN) -> void:
	var rows = SN.build_rows([{ "id": 1, "pos": Vector2(3.4, 5.6) }])
	_expect(rows[0] == [1, 3, 6], "build_rows quantizes to [id,qx,qy]")

	var prev := [[1, 0, 0], [2, 5, 5]]
	var curr := [[1, 0, 0], [2, 6, 5], [3, 9, 9]]
	var d = SN.delta(prev, curr)
	_expect(d.c.size() == 2, "delta reports only moved(2) + new(3)")
	_expect(d.r.size() == 0, "delta reports no removals")

	var applied = SN.apply_delta(prev, d)
	var by_id := _index(applied)
	_expect(by_id.size() == 3, "apply_delta yields 3 rows")
	_expect(by_id.get(2) == [2, 6, 5], "apply_delta updates moved row")
	_expect(by_id.get(3) == [3, 9, 9], "apply_delta adds new row")

	# removal path
	var d2 = SN.delta(prev, [[1, 0, 0]])
	_expect(d2.r == [2], "delta reports removed id 2")
	var applied2 = SN.apply_delta(prev, d2)
	_expect(_index(applied2).size() == 1, "apply_delta drops removed row")


# --- helpers ------------------------------------------------------------------
func _load_net(file: String):
	for base in ["res://net/", "res://mods-unpacked/IanGavilan-Sprout/net/"]:
		var s = load(base + file)
		if s != null:
			return s
	return null


func _index(rows: Array) -> Dictionary:
	var by_id := {}
	for r in rows:
		by_id[r[0]] = r
	return by_id


func _approx(a: Vector2, b: Vector2, eps := 0.01) -> bool:
	return a.distance_to(b) <= eps


func _expect(cond: bool, label: String) -> void:
	if cond:
		_pass += 1
		print("  ok   " + label)
	else:
		_fail += 1
		printerr("  FAIL " + label)
