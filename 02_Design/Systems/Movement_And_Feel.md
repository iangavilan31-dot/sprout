---
tags: [design, system]
type: spec
status: draft
---
# Design Contract — Movement and Feel (Prediction Model)

**Status:** draft (design contract; the RUN that ratifies it is GATE 0, blocked on hardware) · **Phase:** 1 to 2 · **Owner:** Director/Engineer

> The feel contract for player control. It defines what "your own potato feels instant" means and how prediction delivers it, so no networked feature is allowed to make your own movement feel laggy. Pairs with the [[Host_Authority_Contract]]. Engine-first, no real Brotato names. If GATE 0 KILLs online, the "own movement is local and instant" promise is trivially true on shared-screen and this contract goes dormant.

## The promise (pillar 4: invisible seams)
**Your own potato must feel exactly like solo vanilla Brotato, at any ping.** Zero added perceived input latency on your own movement. If a player can feel the network in their own control, we have failed. Online adds latency only to what other players and enemies do, never to your own hands.

## The control model we are matching (do not change vanilla feel)
- Brotato movement is analog twin-stick-style: the player owns a **move vector** (direction + magnitude) each frame; weapons **auto-fire** on their own cadence at targets. Movement is the skill expression; positioning is the game.
- We reproduce vanilla's exact movement response: its acceleration/deceleration curve, top speed as modified by the Speed stat, and any deadzone. We measure these from vanilla (TODO in [[Brotato_Reference]]) and match them; we never invent a new movement feel.
- If manual aim is in use (twin-stick aiming), the aim vector is part of own-input and is also local and instant.

## How prediction delivers instant own-movement
Matches the spike code in `net/sync.gd`:
1. Each frame the client reads its **own input** and moves its own potato **locally and immediately** (`predict_local`). No round-trip: the potato responds on the same frame the stick moves.
2. The client also sends that input to the host as an unreliable **INPUT_CMD** (the host will correct anyway; a dropped one is fine).
3. The host simulates the authoritative position and includes it in the next snapshot.
4. On receiving the snapshot, the client **reconciles** its own potato toward the host's truth (`reconcile_local`): a quiet nudge, never a hard snap.

## Reconciliation feel (the hard part)
- **Nudge, never snap.** A correction is applied by easing the predicted position toward the authoritative one over a short window, not by teleporting. Starting value: corrections under a small pixel threshold are absorbed invisibly; larger ones ease in over about 100 ms.
- **Threshold before correcting.** Tiny disagreements (within a couple of quantized pixels) are ignored, so the potato does not jitter chasing the host.
- **Hard reposition is an event, not a correction.** A knockback, teleport, or forced move is a host-authoritative reliable event (per [[Host_Authority_Contract]]); the client accepts it as a new truth to ease toward, not as a prediction error to fight.
- Because inputs are simple move vectors (not a long command history), v1 reconciliation is a position ease, not a full input-replay rollback. Full rollback is an Icebox v2 option if the ease proves insufficient at high ping.

## How other things feel (the latency goes here, by design)
- **Your partner and all enemies** render a fixed ~100 ms behind (`INTERP_DELAY`) and interpolate between the host's 10 to 20 Hz snapshots (`interp_buffer.gd`), so they look fluid, never teleporty. This is where network delay is deliberately parked, away from your own hands.
- **Your own weapons** fire on your local cadence as a FIRE_EVENT; the host confirms hits. You never wait on the host to see your own gun go off.

## Acceptance criteria (judged by feel at the RUN, and after)
- [ ] Own-potato movement is indistinguishable from solo vanilla at real internet ping (the primary GATE 0 PASS condition).
- [ ] Corrections are never visible as a snap or jitter in normal play.
- [ ] Partner and enemies look smooth (interpolated), never rubber-banding, in a 100+ enemy swarm.
- [ ] Knockback/teleport reads as a clean forced move, not a desync artifact.
- [ ] Removing the network (solo) leaves movement feel identical (proves we did not distort vanilla).

## Open seams (honest, not this contract's job)
- Exact vanilla movement constants (accel curve, deadzone, speed scaling) must be measured from the game before we can claim a match ([[Brotato_Reference]] TODO).
- Whether v1 position-ease reconciliation suffices, or v2 needs input-replay rollback, is a RUN finding, not a desk decision.
