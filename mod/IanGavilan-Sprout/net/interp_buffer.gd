extends Reference
class_name SproutInterpBuffer
# Snapshot interpolation buffer for remote entities (partner + enemies).
# Pure math, engine level, fully verifiable by reasoning. Renders remote state a
# fixed delay in the past so motion is smooth between the host's 10 to 20 Hz
# snapshots, instead of teleporting.
#
# Usage:
#   var b = SproutInterpBuffer.new()
#   b.push(server_time, quantized_pos)   # on each received snapshot for this entity
#   var pos = b.sample(now - INTERP_DELAY)  # each frame

const INTERP_DELAY := 0.1   # seconds behind real time (about 2 snapshots at ~15 Hz)
const MAX_SAMPLES := 32

var _samples := []  # ascending by t: [{ "t": float, "pos": Vector2 }, ...]

func push(t: float, pos: Vector2) -> void:
	# drop out-of-order or duplicate timestamps
	if _samples.size() > 0 and t <= _samples[_samples.size() - 1].t:
		return
	_samples.append({ "t": t, "pos": pos })
	while _samples.size() > MAX_SAMPLES:
		_samples.pop_front()

func has_data() -> bool:
	return _samples.size() > 0

# Interpolated position at render_time. Clamps sensibly at both edges.
func sample(render_time: float) -> Vector2:
	var n := _samples.size()
	if n == 0:
		return Vector2.ZERO
	if n == 1:
		return _samples[0].pos
	if render_time <= _samples[0].t:
		return _samples[0].pos
	if render_time >= _samples[n - 1].t:
		# hold last. A production pass may extrapolate briefly to hide a dropped snapshot.
		return _samples[n - 1].pos
	for i in range(n - 1):
		var a = _samples[i]
		var b = _samples[i + 1]
		if render_time >= a.t and render_time <= b.t:
			var span: float = b.t - a.t
			var f: float = 0.0 if span <= 0.0 else (render_time - a.t) / span
			return a.pos.linear_interpolate(b.pos, f)
	return _samples[n - 1].pos
