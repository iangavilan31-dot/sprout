extends Reference
class_name SproutReconcile
# Cotato netcode: own-potato reconciliation math (GATE 0).
# Pure math, engine level, no Brotato coupling. Reviewable by reasoning without a
# running game, like protocol.gd and interp_buffer.gd. Realizes the "nudge, never
# snap" rule from 02_Design/Systems/Movement_And_Feel.md.
#
# The client predicts its own potato locally (instant), then each time the host's
# authoritative position arrives it calls reconcile() to ease the predicted
# position toward truth. Small errors are absorbed (no jitter), medium errors ease
# in over a short window (no zip), and a large error is treated as a forced move
# (teleport/knockback) and accepted directly.
#
# Starting values; the real numbers are ratified at the two-machine RUN.

const DEADZONE_PX := 2.0            # within ~1 quantized pixel of truth: leave prediction alone
const SNAP_PX := 96.0              # beyond this it is a forced move, accept host truth directly
const EASE_TIME := 0.1             # seconds to close a normal correction
const MAX_CORRECTION_SPEED := 240.0 # px/sec cap so a medium error eases, never visibly zips

# Returns the new client position for its own potato.
static func reconcile(predicted: Vector2, authoritative: Vector2, delta: float) -> Vector2:
	var err := authoritative - predicted
	var dist := err.length()
	# Absorb sub-quantization disagreement so the potato does not jitter chasing the host.
	if dist <= DEADZONE_PX:
		return predicted
	# A large gap is not a prediction error, it is a knockback/teleport: accept it.
	if dist >= SNAP_PX:
		return authoritative
	# Ease a fraction of the way this frame, capped by a max correction speed.
	var step := err * clamp(delta / EASE_TIME, 0.0, 1.0)
	var max_step := MAX_CORRECTION_SPEED * delta
	if step.length() > max_step:
		step = step.normalized() * max_step
	return predicted + step
