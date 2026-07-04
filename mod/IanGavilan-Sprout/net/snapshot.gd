extends Reference
class_name SproutSnapshot
# Cotato netcode: snapshot schema + delta compression (GATE 0).
# Pure logic, engine level, no Brotato coupling. Reviewable by reasoning without a
# running game. Realizes the "a production pass can delta-compress each snapshot
# against the last acknowledged one" note in protocol.gd, and keeps positions
# quantized to whole pixels for a pixel-art game.
#
# Row schema (one entity): [id:int, qx:int, qy:int]. A snapshot is an ascending or
# arbitrary list of rows plus a server time, matching the SNAPSHOT payload the sync
# engine already sends: { "t": float, "e": [rows] }.

const P = preload("res://net/protocol.gd")

# Full row set from provider entities [{id, pos}], positions quantized to pixels.
static func build_rows(entities: Array) -> Array:
	var rows := []
	for e in entities:
		var q = P.quantize(e.pos)
		rows.append([e.id, int(q.x), int(q.y)])
	return rows

# Delta of curr vs prev: only new/moved rows in "c", removed ids in "r".
# The receiver applies this onto its last full row set (apply_delta below), so a
# swarm that barely moves costs almost nothing on the wire.
static func delta(prev_rows: Array, curr_rows: Array) -> Dictionary:
	var prev := {}
	for r in prev_rows:
		prev[r[0]] = r
	var changed := []
	var curr_ids := {}
	for r in curr_rows:
		curr_ids[r[0]] = true
		if not prev.has(r[0]) or prev[r[0]][1] != r[1] or prev[r[0]][2] != r[2]:
			changed.append(r)
	var removed := []
	for id in prev.keys():
		if not curr_ids.has(id):
			removed.append(id)
	return { "c": changed, "r": removed }

# Apply a delta onto a base row set, returning the new full row set.
# Because SNAPSHOT is unreliable, deltas are only safe against the last ACKED full
# state; the transport must confirm which base the receiver holds (a keyframe every
# N snapshots is the simple, robust option and is left as a transport concern).
static func apply_delta(base_rows: Array, d: Dictionary) -> Array:
	var by_id := {}
	for r in base_rows:
		by_id[r[0]] = r
	for r in d.c:
		by_id[r[0]] = r
	for id in d.r:
		by_id.erase(id)
	var out := []
	for id in by_id.keys():
		out.append(by_id[id])
	return out
