extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  VoiceJitterBuffer  (pure logic, voice chat B)
# -----------------------------------------------------------------------------
# A small jitter buffer for decompressed voice frames (Coop_Expansion_Brief B).
# Voice rides a DEDICATED unreliable + unordered P2P channel, so frames arrive
# late, out of order, or dropped. This buffer absorbs that: hold ~60ms before
# playback starts, then pop one frame per playback step in sequence order,
# concealing (skipping) a lost frame rather than stalling. NO GodotSteam, NO
# audio hardware: pure sequencing math, so it is unit-tested headless in
# net/test_net.gd. Instance-based like net/interp_buffer.gd (call .new()).
#
# The runtime feeds getVoice/decompressVoice output in as (seq, frame) and drives
# an AudioStreamGenerator from pop(); this class owns only the ordering + timing.
# =============================================================================

const FRAME_MS := 20.0          # each Steam voice frame is ~20ms of audio
const TARGET_BUFFER_MS := 60.0  # buffer this much before starting (3 frames)
const MAX_BUFFER_MS := 200.0    # cap buffered audio so latency stays bounded

var _frames := {}               # seq (int) -> frame payload
var _play_seq := -1             # next seq to play; -1 until start()
var _highest := -1              # highest seq ever buffered (for loss detection)


# Enqueue a received frame. Ignores duplicates and frames already played past
# (too-late arrivals on the unordered channel). Trims to MAX_BUFFER_MS.
func push(seq: int, frame) -> void:
	if _play_seq >= 0 and seq < _play_seq:
		return  # already played past this sequence; drop the late frame
	if _frames.has(seq):
		return  # duplicate
	_frames[seq] = frame
	if seq > _highest:
		_highest = seq
	_trim()


# Buffered audio in ms (frame count * frame length).
func buffered_ms() -> float:
	return _frames.size() * FRAME_MS


func count() -> int:
	return _frames.size()


# True once enough audio is buffered to start playback smoothly.
func ready_to_start() -> bool:
	return buffered_ms() >= TARGET_BUFFER_MS


# Begin playback at the lowest buffered sequence. Returns false if empty.
func start() -> bool:
	if _frames.empty():
		return false
	var keys = _frames.keys()
	keys.sort()
	_play_seq = keys[0]
	return true


# Advance one playback step. Returns:
#   { "frame": <payload>, "conceal": false }  a real frame played,
#   { "frame": null, "conceal": true }         the expected frame was lost but
#                                               later audio exists -> skip it,
#   null                                        not started, or starved (underrun).
func pop():
	if _play_seq < 0:
		return null
	if _frames.has(_play_seq):
		var f = _frames[_play_seq]
		var _e = _frames.erase(_play_seq)
		_play_seq += 1
		return { "frame": f, "conceal": false }
	# Expected frame missing. If newer audio is queued, conceal + skip the gap.
	if _highest >= _play_seq:
		_play_seq += 1
		return { "frame": null, "conceal": true }
	# Nothing ahead: underrun. Hold the cursor; the next push may refill.
	return null


# Bound latency: if the buffer overfills (a burst after a stall), drop the oldest
# frames. When playback has started, dropping the oldest also advances the play
# cursor so we do not replay stale audio.
func _trim() -> void:
	while _frames.size() * FRAME_MS > MAX_BUFFER_MS:
		var keys = _frames.keys()
		keys.sort()
		var oldest = keys[0]
		var _e = _frames.erase(oldest)
		if _play_seq >= 0 and oldest == _play_seq:
			_play_seq += 1
