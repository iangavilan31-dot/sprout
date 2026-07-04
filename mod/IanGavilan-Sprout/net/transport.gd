extends Node
class_name SproutNetTransport
# Cotato netcode spike: Steam P2P transport via GodotSteam (classic P2P API).
#
# UNTESTED SCAFFOLDING. Verify every Steam.* call against your installed GodotSteam
# version before trusting it. This targets the classic sendP2PPacket API (GodotSteam
# 3.x). If your build uses the newer Networking Messages / Sockets API, only the
# send/recv calls change; the structure here stays the same.
#
# Job: create or join a 2-person lobby, accept the P2P session, send framed packets
# on a reliable and an unreliable channel, poll incoming packets each frame. Framing
# is done by protocol.gd.

signal role_decided(is_host)
signal peer_connected(steam_id)
signal packet_received(from_id, msg)   # msg = { "type": int, "payload": Variant }

const P = preload("res://net/protocol.gd")   # in the mod, repath to mods-unpacked/IanGavilan-Sprout/net/protocol.gd

var is_host := false
var lobby_id := 0
var peer_id := 0
var bytes_up := 0     # rolling counters; the harness reads and resets them each second
var bytes_down := 0

func _ready() -> void:
	# Steam must be initialized by the app before this runs. In a bare test project,
	# call Steam.steamInitEx() at startup (VERIFY the exact init call for your version).
	Steam.connect("lobby_created", self, "_on_lobby_created")
	Steam.connect("lobby_joined", self, "_on_lobby_joined")
	Steam.connect("join_requested", self, "_on_join_requested")
	Steam.connect("p2p_session_request", self, "_on_p2p_session_request")

func host_lobby() -> void:
	Steam.createLobby(Steam.LOBBY_TYPE_FRIENDS_ONLY, 2)

func join_lobby(target_lobby_id: int) -> void:
	Steam.joinLobby(target_lobby_id)

func _on_lobby_created(result, new_lobby_id) -> void:
	if result == 1:
		lobby_id = new_lobby_id
		is_host = true
		emit_signal("role_decided", true)

func _on_lobby_joined(new_lobby_id, _perm, _locked, _response) -> void:
	lobby_id = new_lobby_id
	is_host = false
	peer_id = Steam.getLobbyOwner(lobby_id)   # host is the lobby owner
	emit_signal("role_decided", false)
	emit_signal("peer_connected", peer_id)

func _on_join_requested(this_lobby_id, _friend_id) -> void:
	Steam.joinLobby(this_lobby_id)

func _on_p2p_session_request(remote_id) -> void:
	Steam.acceptP2PSessionWithUser(remote_id)
	peer_id = remote_id
	emit_signal("peer_connected", remote_id)

func send(msg_type: int, payload, reliable: bool) -> void:
	if peer_id == 0:
		return
	var data: PoolByteArray = P.encode(msg_type, payload)
	var channel: int = P.CH_RELIABLE if reliable else P.CH_UNRELIABLE
	var flag = Steam.P2P_SEND_RELIABLE if reliable else Steam.P2P_SEND_UNRELIABLE
	Steam.sendP2PPacket(peer_id, data, flag, channel)
	bytes_up += data.size()

func poll() -> void:
	# call every frame, after Steam.run_callbacks()
	for ch in [P.CH_UNRELIABLE, P.CH_RELIABLE]:
		var size = Steam.getAvailableP2PPacketSize(ch)
		while size > 0:
			var packet = Steam.readP2PPacket(size, ch)   # { "remote_steam_id":, "data": }
			if packet.size() > 0:
				bytes_down += packet["data"].size()
				emit_signal("packet_received", packet["remote_steam_id"], P.decode(packet["data"]))
			size = Steam.getAvailableP2PPacketSize(ch)
