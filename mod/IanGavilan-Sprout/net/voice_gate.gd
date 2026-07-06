extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  VoiceGate  (pure logic, voice chat B)
# -----------------------------------------------------------------------------
# Decides WHETHER to capture + transmit voice this step (Coop_Expansion_Brief B).
# Push-to-talk is the default; optional voice-activity-detection (VAD) kills idle
# bandwidth. NO GodotSteam, NO mic hardware: the runtime measures the input RMS
# level and calls step(); this owns only the on/off decision, so it is unit-tested
# headless in net/test_net.gd.
#
# VAD uses hysteresis (open high, sustain low) + a hangover tail so a word's
# trailing quiet is not clipped and small pauses do not chatter the mic on/off.
# The bandwidth helpers verify the brief's budget (well under a few dozen kbps for
# two players) from the real frame size.
# =============================================================================

const VAD_OPEN := 0.05          # RMS above this opens the mic
const VAD_CLOSE := 0.02         # RMS below this (after hangover) closes it (hysteresis band)
const HANGOVER_MS := 300.0      # keep transmitting this long after the level tails off
const FRAME_MS := 20.0          # audio frame length (matches VoiceJitterBuffer)


# Decide the transmit state for this step.
#   ptt_held        : is the push-to-talk button down?
#   vad_enabled     : is voice-activity transmit turned on (when PTT is up)?
#   level           : current input RMS in [0,1]
#   was_transmitting: were we transmitting last step? (for hysteresis + tail)
#   hangover_ms     : remaining tail from last step
#   dt_ms           : ms since last step
# Returns { "transmit": bool, "hangover_ms": float }.
static func step(ptt_held: bool, vad_enabled: bool, level: float, was_transmitting: bool, hangover_ms: float, dt_ms: float) -> Dictionary:
	# Push-to-talk always wins and keeps the tail primed for a clean release.
	if ptt_held:
		return _r(true, HANGOVER_MS)
	if not vad_enabled:
		return _r(false, 0.0)
	# Loud enough to (re)open: transmit and refresh the tail.
	if level >= VAD_OPEN:
		return _r(true, HANGOVER_MS)
	# In the hysteresis band while already open: sustain (do not chatter).
	if was_transmitting and level >= VAD_CLOSE:
		return _r(true, HANGOVER_MS)
	# Below the close threshold but within the hangover tail: keep going, decay.
	if was_transmitting:
		var remaining = hangover_ms - dt_ms
		if remaining > 0.0:
			return _r(true, remaining)
	return _r(false, 0.0)


# Estimated one-way bandwidth for a stream of `frame_bytes` frames at FRAME_MS
# spacing, in kilobits per second. (Steam Opus voice frames are on the order of a
# few dozen bytes each.)
static func stream_kbps(frame_bytes: int) -> float:
	var frames_per_sec = 1000.0 / FRAME_MS
	var bytes_per_sec = frame_bytes * frames_per_sec
	return bytes_per_sec * 8.0 / 1000.0


# Total kbps for `n_streams` peers each sending `frame_bytes` frames. Used to
# check the brief's "well under a few dozen kbps for 2 players" budget.
static func total_kbps(frame_bytes: int, n_streams: int) -> float:
	return stream_kbps(frame_bytes) * n_streams


static func _r(transmit: bool, hangover_ms: float) -> Dictionary:
	return { "transmit": transmit, "hangover_ms": hangover_ms }
