# net/ — Cotato netcode spike (GATE 0)

Host-authoritative online co-op plumbing, built incrementally. Status is honest about what is verified vs what still needs the real environment.

## DONE (pure logic, engine level, written without the game running, safe to trust)
- `protocol.gd` — message types, reliable/unreliable channels, pixel quantize, encode/decode framing.
- `interp_buffer.gd` — snapshot interpolation buffer (renders remote entities about 100 ms in the past for smoothness between 10 to 20 Hz snapshots).

## SEAMS (need the real environment before they can be finished or verified)
- `transport.gd` (TODO) — GodotSteam lobby + P2P send/recv, reliable + unreliable channels. Writable next, but VERIFY exact GodotSteam signatures against the installed plugin version before trusting it.
- `host_authority.gd` (TODO) — hooks into Brotato via ModLoader script extensions to read enemy / player / spawner / RNG. NEEDS the decompiled vanilla class and method names.
- `spike_harness.gd` (TODO) — 100+ dummy enemies that chase the nearest player, plus an on-screen bandwidth and RTT readout. NEEDS Godot to run.

## RUN (the actual GATE 0 judgment)
Two machines, a human feeling latency and smoothness against the PASS/KILL bar. Cannot be done from a design/AI session. See `../../05_AI_Pipeline/Handoff/CURRENT_TASK.md`.
