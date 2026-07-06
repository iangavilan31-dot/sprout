extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  VersionHandshake  (pure logic, robustness pass D)
# -----------------------------------------------------------------------------
# The transport-agnostic decision for "can these two Sprout installs play
# together?" (Coop_Expansion_Brief D: "Mod version mismatch between the two
# installs — add a version handshake."). Both peers exchange their local info at
# lobby join; each runs check() on the pair and refuses / warns / proceeds. NO
# GodotSteam, NO Brotato: pure math, tested headless in net/test_net.gd.
#
# Two axes:
#   * protocol : the WIRE format version (bump whenever the snapshot / event
#     framing changes). A protocol mismatch is FATAL — the bytes would be
#     misread, so the peers must not connect.
#   * mod      : the human semantic version "MAJOR.MINOR.PATCH". A MAJOR mismatch
#     is fatal (content/rules diverged); MINOR/PATCH mismatch is a WARN (they can
#     still play, but content may differ slightly), surfaced so players know.
#
# Fail soft: an unparseable version from the remote is treated as a FATAL mismatch
# with a clear reason, never a crash.
# =============================================================================

# Bump PROTOCOL_VERSION whenever net/protocol.gd or net/snapshot.gd changes shape.
const PROTOCOL_VERSION := 1

const SEV_OK := "ok"
const SEV_WARN := "warn"
const SEV_FATAL := "fatal"


# The info this install broadcasts at handshake. mod_version is the manifest's
# semantic version string (e.g. "0.1.0").
static func local_info(mod_version: String) -> Dictionary:
	return { "mod": mod_version, "protocol": PROTOCOL_VERSION }


# Decide compatibility between our local info and the remote's. Returns
# { "ok": bool, "severity": SEV_*, "reason": String }. ok is true for OK and WARN
# (playable); false only for FATAL.
static func check(local: Dictionary, peer: Dictionary) -> Dictionary:
	# NOTE: the parameter is `peer`, not `remote` -- `remote` is a reserved RPC
	# keyword in Godot 3.x and will not parse as an identifier.
	if not _valid_info(peer):
		return _res(false, SEV_FATAL, "peer sent no readable version info")
	if not _valid_info(local):
		return _res(false, SEV_FATAL, "local version info is malformed")

	var lp = int(local["protocol"])
	var rp = int(peer["protocol"])
	if lp != rp:
		return _res(false, SEV_FATAL, "netcode protocol mismatch (local %d vs peer %d); update the mod" % [lp, rp])

	var lv = parse_semver(str(local["mod"]))
	var rv = parse_semver(str(peer["mod"]))
	if not lv["ok"] or not rv["ok"]:
		return _res(false, SEV_FATAL, "unreadable mod version (local '%s' vs peer '%s')" % [str(local["mod"]), str(peer["mod"])])

	if lv["major"] != rv["major"]:
		return _res(false, SEV_FATAL, "major version mismatch (local %d.x vs remote %d.x); both must update" % [lv["major"], rv["major"]])

	if lv["minor"] != rv["minor"] or lv["patch"] != rv["patch"]:
		return _res(true, SEV_WARN, "minor version differs (local %s vs peer %s); playable, content may vary" % [str(local["mod"]), str(peer["mod"])])

	return _res(true, SEV_OK, "versions match")


# Parse "MAJOR.MINOR.PATCH" (missing parts default to 0). Returns
# { "ok": bool, "major": int, "minor": int, "patch": int }. ok=false when a part
# is non-numeric, so check() can fail soft.
static func parse_semver(s: String) -> Dictionary:
	var parts = s.strip_edges().split(".")
	var vals := [0, 0, 0]
	for i in range(min(parts.size(), 3)):
		var p = parts[i].strip_edges()
		if not p.is_valid_integer():
			return { "ok": false, "major": 0, "minor": 0, "patch": 0 }
		vals[i] = int(p)
	return { "ok": true, "major": vals[0], "minor": vals[1], "patch": vals[2] }


static func _valid_info(info) -> bool:
	return info is Dictionary and info.has("mod") and info.has("protocol")


static func _res(ok: bool, severity: String, reason: String) -> Dictionary:
	return { "ok": ok, "severity": severity, "reason": reason }
