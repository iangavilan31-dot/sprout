extends Node
class_name SproutNetSync
# Cotato netcode spike: host-authoritative state sync, game-agnostic.
#
# The game plugs in through a "provider" (duck-typed). The dummy harness implements
# it now; a Brotato adapter implements it later, unchanged sync logic. This is the
# core the spike proves: host owns truth, client predicts its own potato, remote
# entities interpolate a fixed delay behind.
#
# Provider interface:
#   host:   host_step(delta)            advance authoritative sim
#           get_entities() -> [{id,pos}]  enemies + both potatoes
#           apply_client_input(input)   move the client's potato on the host
#   client: get_local_input() -> {x,y}  own intent this frame
#           predict_local(input, delta) move own potato locally, instantly
#           set_remote(id, pos)         place an interpolated remote entity
#           reconcile_local(pos)        nudge own potato toward host truth

const P = preload("res://net/protocol.gd")
const InterpBuffer = preload("res://net/interp_buffer.gd")

const SNAPSHOT_HZ := 15.0   # 10 to 20 Hz per the spec

var transport
var provider
var is_host := false
var _server_time := 0.0
var _snap_accum := 0.0
var _buffers := {}    # remote entity id -> SproutInterpBuffer (client side only)
var _own_id := 0

func setup(_transport, _provider, _is_host: bool, own_id: int) -> void:
	transport = _transport
	provider = _provider
	is_host = _is_host
	_own_id = own_id
	transport.connect("packet_received", self, "_on_packet")

func _process(delta: float) -> void:
	_server_time += delta
	if is_host:
		provider.host_step(delta)
		_snap_accum += delta
		if _snap_accum >= 1.0 / SNAPSHOT_HZ:
			_snap_accum = 0.0
			_send_snapshot()
	else:
		var input = provider.get_local_input()
		provider.predict_local(input, delta)             # own potato feels instant
		transport.send(P.Msg.INPUT_CMD, input, false)    # unreliable, host will correct
		var render_t = _server_time - InterpBuffer.INTERP_DELAY
		for id in _buffers.keys():
			provider.set_remote(id, _buffers[id].sample(render_t))

func _send_snapshot() -> void:
	var packed = []
	for e in provider.get_entities():
		var q = P.quantize(e.pos)
		packed.append([e.id, int(q.x), int(q.y)])
	transport.send(P.Msg.SNAPSHOT, { "t": _server_time, "e": packed }, false)

func _on_packet(_from, msg) -> void:
	match msg.type:
		P.Msg.INPUT_CMD:
			if is_host:
				provider.apply_client_input(msg.payload)
		P.Msg.SNAPSHOT:
			if not is_host:
				var t = msg.payload.t
				for row in msg.payload.e:
					var id = row[0]
					var pos = Vector2(row[1], row[2])
					if id == _own_id:
						provider.reconcile_local(pos)      # host truth for our own potato
					else:
						if not _buffers.has(id):
							_buffers[id] = InterpBuffer.new()
						_buffers[id].push(t, pos)
