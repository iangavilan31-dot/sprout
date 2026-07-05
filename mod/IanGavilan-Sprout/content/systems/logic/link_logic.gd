extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  LinkLogic  (pure logic for the Conduit's Link transfer)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free math behind the Conduit archetype
# (02_Design/Archetypes/Conduit_Support.md). Kept separate from the runtime node
# so it references NO Brotato autoloads (RunData / Keys / TempStats) and can be
# unit-tested headless in a bare Godot, exactly like the net/ pure-logic files.
#
# The Conduit reads its OWN offensive stats and transfers a configured SHARE of
# them to the linked partner as a temp buff. This file owns two pure pieces:
#   1. share_amount()  — how much of a stat crosses the Link (floor, clamped).
#   2. plan_transfer()  — the idempotent reconcile: given what is currently
#      applied to a partner and what SHOULD be applied (possibly to a DIFFERENT
#      partner as the nearest ally changes in 3 to 4 player play), produce the
#      minimal add/remove ops. This is the bug-prone part (moving a buff cleanly
#      off an old partner onto a new one without stacking or leaking), so it is
#      the part worth testing.
#
# Ops are channel-keyed ("dmg" / "as"), not stat-hash-keyed, so this file never
# needs Keys. The runtime (conduit_link.gd) maps channel -> stat hash.
# =============================================================================


# Share of a source stat that crosses the Link. Floor to an int (temp stats are
# integer percent points in Brotato), never negative (a debuffed Conduit
# transfers 0, it does not sap the partner).
static func share_amount(stat_value: float, share_pct: int) -> int:
	if stat_value <= 0.0 or share_pct <= 0:
		return 0
	return int(floor(stat_value * float(share_pct) / 100.0))


# Reconcile the applied buff toward the desired buff and return the minimal ops.
#   prev_partner / prev_values: who is currently buffed and by how much per channel
#     (prev_partner < 0 means "nobody currently linked/buffed").
#   next_partner / next_values: who SHOULD be buffed and by how much
#     (next_partner < 0 means "drop the Link, buff nobody").
# Returns an Array of { "partner": int, "channel": String, "delta": int }, delta
# signed (+ = add_stat, - = remove_stat). Zero deltas are omitted. When the
# target partner changes, the old partner is fully zeroed BEFORE the new partner
# is raised, so a buff can never leak onto or double-stack across a hand-off.
static func plan_transfer(prev_partner: int, prev_values: Dictionary, next_partner: int, next_values: Dictionary) -> Array:
	var ops := []

	# Same recipient (the common 2-player case): move each channel by its delta.
	if prev_partner == next_partner and prev_partner >= 0:
		for ch in _channels(prev_values, next_values):
			var delta = int(next_values.get(ch, 0)) - int(prev_values.get(ch, 0))
			if delta != 0:
				ops.append({ "partner": prev_partner, "channel": ch, "delta": delta })
		return ops

	# Recipient changed (or link gained/lost): fully release the old, then apply
	# the new. Release first so the two never coexist for a frame.
	if prev_partner >= 0:
		for ch in prev_values.keys():
			var rem = int(prev_values[ch])
			if rem != 0:
				ops.append({ "partner": prev_partner, "channel": ch, "delta": -rem })
	if next_partner >= 0:
		for ch in next_values.keys():
			var add = int(next_values[ch])
			if add != 0:
				ops.append({ "partner": next_partner, "channel": ch, "delta": add })
	return ops


# Union of channel keys across both maps (stable order: prev first, then any new).
static func _channels(a: Dictionary, b: Dictionary) -> Array:
	var out := []
	for k in a.keys():
		out.append(k)
	for k in b.keys():
		if not out.has(k):
			out.append(k)
	return out
