extends Reference
class_name SproutNetProtocol
# Cotato netcode spike (GATE 0): wire protocol.
# Pure GDScript, engine level, no Brotato coupling. Safe to write and reason about
# without the game running. The GodotSteam transport and the Brotato entity hooks
# are the remaining seams (see net/README.md).
#
# Sync discipline (from CURRENT_TASK):
#   - Snapshots and positions go UNRELIABLE (lossy; the next snapshot corrects drops).
#   - Discrete outcomes (death, drop, damage, hit confirm) go RELIABLE ordered.
#   - Weapon fire is an EVENT (time, angle, seed); both sides simulate, host confirms.

enum Msg {
	HELLO,        # handshake: exchange tick rate + shared start time
	INPUT_CMD,    # client to host: own-potato intent (move dir, aim). unreliable
	SNAPSHOT,     # host to clients: authoritative entity states. unreliable
	FIRE_EVENT,   # host to clients: weapon fired (t, angle, seed). reliable
	HIT_CONFIRM,  # host to clients: a projectile hit resolved. reliable
	DEATH,        # host to clients: entity died. reliable
	DROP,         # host to clients: pickup spawned or collected. reliable
	DAMAGE,       # host to clients: damage applied to a player. reliable
}

# Keep reliable and unreliable traffic on separate Steam P2P channels.
const CH_UNRELIABLE := 0
const CH_RELIABLE := 1

# Positions quantize to whole pixels (pixel-art game): smaller snapshots, and both
# machines agree on integer coordinates.
static func quantize(v: Vector2) -> Vector2:
	return Vector2(round(v.x), round(v.y))

# Compact framing via StreamPeerBuffer. Enough for the spike; a production pass can
# delta-compress each snapshot against the last acknowledged one.
static func encode(msg_type: int, payload) -> PoolByteArray:
	var buf := StreamPeerBuffer.new()
	buf.put_u8(msg_type)
	var body: PoolByteArray = var2bytes(payload)
	buf.put_u32(body.size())
	buf.put_data(body)
	return buf.data_array

static func decode(bytes: PoolByteArray) -> Dictionary:
	var buf := StreamPeerBuffer.new()
	buf.data_array = bytes
	var msg_type := buf.get_u8()
	var size := buf.get_u32()
	var body: PoolByteArray = buf.get_data(size)[1]
	return { "type": msg_type, "payload": bytes2var(body) }
