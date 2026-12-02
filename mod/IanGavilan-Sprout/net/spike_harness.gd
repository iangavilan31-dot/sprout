extends Node2D
# Cotato netcode spike: STANDALONE runnable harness (no Brotato needed).
#
# HOW TO RUN (this is the actual GATE 0 test):
#   1. Bare Godot 3.5 project with the GodotSteam module/plugin installed.
#   2. Put protocol.gd, interp_buffer.gd, transport.gd, sync.gd, spike_harness.gd
#      under res://net/ (matches the preload paths). Init Steam at startup.
#   3. Make a scene: a Node2D with this script, run it on TWO machines.
#   4. One player presses H (host). The other joins via a Steam invite / overlay
#      (wire join to your lobby flow; VERIFY GodotSteam signals in transport.gd).
#   5. Judge PASS/KILL by feel per docs/internal/workflow/Handoff/CURRENT_TASK.md.
#
# This proves the NETCODE MODEL with dummy entities. Hooking the proven model into
# real Brotato (its enemies/player/RNG) is a later step that needs the decompile and
# does NOT block this go/no-go. UNTESTED: verify the GodotSteam calls in transport.gd.

const Transport = preload("res://net/transport.gd")
const Sync = preload("res://net/sync.gd")

const ENEMY_COUNT := 120
const ARENA := Rect2(0, 0, 1280, 720)
const POTATO_SPEED := 240.0
const ENEMY_SPEED := 70.0

var transport
var sync
var is_host := false
var own_id := 0
var _started := false

var potatoes := {}   # id -> { "pos": Vector2, "is_own": bool }
var enemies := []    # [{ "id": int, "pos": Vector2 }]

var _hud: Label
var _bw_timer := 0.0
var _up_rate := 0
var _down_rate := 0

func _ready() -> void:
	# Steam.steamInitEx()   # VERIFY: initialize Steam here in a bare test project
	transport = Transport.new(); add_child(transport)
	transport.connect("role_decided", self, "_on_role")
	_hud = Label.new(); add_child(_hud)
	_hud.rect_position = Vector2(12, 8)
	_hud.text = "MENU  -  press H to host (then invite a friend), J to join"
	set_process_input(true)

func _input(ev) -> void:
	if ev is InputEventKey and ev.pressed and not _started:
		if ev.scancode == KEY_H:
			transport.host_lobby()
		elif ev.scancode == KEY_J:
			# VERIFY: open the Steam overlay lobby list or accept an invite to join.
			pass

func _on_role(host: bool) -> void:
	is_host = host
	own_id = 1 if host else 2
	potatoes = {
		1: { "pos": Vector2(400, 360), "is_own": host },
		2: { "pos": Vector2(880, 360), "is_own": not host },
	}
	if host:
		for i in range(ENEMY_COUNT):
			enemies.append({ "id": 1000 + i, "pos": Vector2(rand_range(0, 1280), rand_range(0, 720)) })
	sync = Sync.new(); add_child(sync)
	sync.setup(transport, self, host, own_id)
	_started = true

func _process(delta: float) -> void:
	Steam.run_callbacks()          # VERIFY: correct call name in your version
	if transport:
		transport.poll()
	_bw_timer += delta
	if _bw_timer >= 1.0 and transport:
		_up_rate = transport.bytes_up; _down_rate = transport.bytes_down
		transport.bytes_up = 0; transport.bytes_down = 0
		_bw_timer = 0.0
	if _started:
		var role = "HOST" if is_host else "CLIENT"
		_hud.text = "%s   enemies:%d   up:%d B/s   down:%d B/s   (interp %d ms)" % [
			role, enemies.size(), _up_rate, _down_rate, int(0.1 * 1000)]
	update()

# ---- provider interface (consumed by sync.gd) ----
func host_step(delta: float) -> void:
	for e in enemies:
		var target = _nearest_potato(e.pos)
		e.pos += (target - e.pos).normalized() * ENEMY_SPEED * delta
	predict_local(get_local_input(), delta)   # host also drives its own potato

func get_entities() -> Array:
	var out = []
	for id in potatoes:
		out.append({ "id": id, "pos": potatoes[id].pos })
	for e in enemies:
		out.append({ "id": e.id, "pos": e.pos })
	return out

func apply_client_input(input) -> void:
	potatoes[2].pos = _clamp_arena(potatoes[2].pos + Vector2(input.x, input.y) * POTATO_SPEED * (1.0 / 60.0))

func get_local_input() -> Dictionary:
	return {
		"x": Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		"y": Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up"),
	}

func predict_local(input, delta: float) -> void:
	potatoes[own_id].pos = _clamp_arena(potatoes[own_id].pos + Vector2(input.x, input.y) * POTATO_SPEED * delta)

func set_remote(id, pos: Vector2) -> void:
	if potatoes.has(id):
		potatoes[id].pos = pos
		return
	for e in enemies:
		if e.id == id:
			e.pos = pos
			return
	enemies.append({ "id": id, "pos": pos })

func reconcile_local(pos: Vector2) -> void:
	# simple smoothing toward host truth. A production impl replays unacked inputs.
	potatoes[own_id].pos = potatoes[own_id].pos.linear_interpolate(pos, 0.15)

# ---- helpers ----
func _nearest_potato(p: Vector2) -> Vector2:
	var best = p; var bd = 1e20
	for id in potatoes:
		var d = p.distance_squared_to(potatoes[id].pos)
		if d < bd:
			bd = d; best = potatoes[id].pos
	return best

func _clamp_arena(p: Vector2) -> Vector2:
	return Vector2(clamp(p.x, ARENA.position.x, ARENA.end.x), clamp(p.y, ARENA.position.y, ARENA.end.y))

func _draw() -> void:
	for e in enemies:
		draw_circle(e.pos, 6, Color(0.85, 0.2, 0.2))
	for id in potatoes:
		var c = Color(1, 0.7, 0.2) if potatoes[id].is_own else Color(0.2, 0.8, 0.9)
		draw_circle(potatoes[id].pos, 12, c)
