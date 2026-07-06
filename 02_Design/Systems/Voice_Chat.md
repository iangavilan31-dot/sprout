---
tags: [design, system, netcode, voice]
type: spec
status: draft
---
# System Spec — In-Game Voice Chat (Brief B)

**Status:** Core algorithms IMPLEMENTED + headless-verified 2026-07-05 (session 10). Steam capture/transmit wiring gated on GodotSteam + the 2-machine mic run. · **Phase:** cross-cutting · **Owner:** Engineer · **ADR:** [[DECISIONS#ADR-021]]

> [!note] Lets the two partners talk over mic INSIDE the game, no Discord/FaceTime. Online-only, so it rides the same GodotSteam P2P transport as the netcode (shares GATE 0). The buildable-now slice (jitter buffer + transmit gate + bandwidth budget) is built pure and tested; the `Steam.*` capture/playback wiring is the gated step.

## Why it earns a moment (Player Experience)
Co-op panic is the product. "Behind you!", "trade me the crit gun", "I'm baiting, go" land ten times harder in your own ear at zero latency than typed. Pillar 3 (stories) and pillar 1 (two brains) both want the mic in-game, not in a second app you alt-tab to.

## Pillar Test
- [x] **Coordination:** the entire point is faster talk between two players.
- [x] **Readability:** a small per-player speaking glyph, no text wall; game audio ducks so a callout is heard.
- [x] **Story:** the retold moments are the voice ones.
- [x] **Seamlessness:** Steam Voice + a native speaking indicator feels first-party.
- [x] **Simplicity:** hold to talk. That is the whole UI.
→ **PASS.**

## Architecture
1. **Capture + codec — Steam Voice via GodotSteam.** `startVoiceRecording`; poll `getAvailableVoice`; `getVoice` returns Opus-compressed frames; `decompressVoice` on receive; `setInGameVoiceSpeaking` for the overlay. We ship the compressed frames; never raw PCM on the wire.
2. **Transport — a DEDICATED unreliable, unordered P2P channel.** Never the reliable game channel: a dropped/late voice frame must not head-of-line-block gameplay, and a gameplay burst must not delay voice. Small frames (~20ms each).
3. **Playback — `AudioStreamGenerator` behind a jitter buffer.** `net/voice_jitter.gd`:
   - buffer ~60ms before starting (3 frames);
   - pop one frame per playback step in sequence order;
   - **conceal** a lost frame (skip it, do not stall);
   - drop late (already-played) and duplicate frames;
   - cap buffered audio at 200ms so latency stays bounded under a burst.
4. **Transmit gate — PTT default + optional VAD.** `net/voice_gate.gd`:
   - push-to-talk (rebindable, DualSense-friendly) always wins;
   - VAD opens at RMS ≥ 0.05, sustains in a 0.02–0.05 hysteresis band, and holds a 300ms hangover tail so trailing quiet is not clipped and small pauses do not chatter the mic on/off.
5. **UX controls:** per-partner mute + volume; a small "speaking" glyph by each player's potato/portrait (visual, per-player color, [[UX_Coop_Readability]] palette); duck game audio slightly while a partner speaks. Minimal text (pillar / Ian's preference).

## Bandwidth budget (verified)
A ~40-byte Opus frame at 20ms spacing is ~16 kbps per stream; two players ≈ 32 kbps, well under "a few dozen kbps." `voice_gate.stream_kbps` / `total_kbps` compute this from the real frame size and a test asserts the two-player total stays under 40 kbps. Measure the real frame sizes + end-to-end latency with the local loopback harness at wiring time.

## Build status
- **Done + verified headless (`net/test_net.gd`, +19 cases, 50/50):** `voice_jitter.gd` (order/conceal/late-drop/latency-cap) and `voice_gate.gd` (PTT + VAD hysteresis + hangover + bandwidth).
- **Gated (GATE 0 / hardware):** the `Steam.*` capture + per-frame transmit/receive wiring, the `AudioStreamGenerator` feed, the speaking-glyph overlay, and the 2-machine mic latency run (a true human wall). Build the wiring + a loopback test on a GodotSteam box; the mic run is Ian's.

See [[Coop_Expansion_Brief]], [[Host_Authority_Contract]] (voice is unreliable, like positions), and [[Robustness_And_Perf]].
