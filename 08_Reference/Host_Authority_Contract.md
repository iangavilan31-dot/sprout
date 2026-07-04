---
tags: [reference, code]
type: reference
status: draft
---
# Host-Authority Contract

**Status:** draft (design contract; the RUN that ratifies it is GATE 0, blocked on hardware) · **Owner:** Director/Engineer

> This is the authority rulebook every networked feature obeys. It is written engine-first, with no real Brotato class names, so it is valid regardless of the decompile. It matches the spike code already written (`net/protocol.gd`, `net/sync.gd`, `net/interp_buffer.gd`) and the model frozen in [[CURRENT_TASK]] (ADR-005). If GATE 0 KILLs online and we fall back to shared-screen, this contract simply goes dormant; no content design depends on it.

## The one rule
**The host owns the truth. Clients predict only their own potato and ask the host for everything else.** A client never authors shared state; it requests, the host validates, the host tells everyone. "Never trust a client" is the default; the host is the single source of truth for the run.

## What is authoritative (host only)
The host simulates and owns:
- Enemy spawns, enemy AI, and enemy positions.
- The single seeded **RNG** stream (one seed, host-driven, so both machines can agree on any derived roll).
- **Damage resolution** and hit confirmation (who hit what, for how much).
- **Drops / pickups** (spawned and collected).
- Wave state, shop contents, the shared purse, and all discrete run outcomes (revive success, death, downed state).

Clients hold none of these as truth. They render the host's latest word.

## What is predicted (own client only)
- A client runs **client-side prediction for its OWN potato's movement** so its own input feels instant regardless of ping (`predict_local` in `sync.gd`).
- The host reconciles: when the host's authoritative position for that potato disagrees with the client's prediction, the client is **nudged quietly toward truth** (`reconcile_local`), never hard-snapped.
- Nothing else is predicted. The partner and all enemies are interpolated remote state (below), not predicted.

## Reliable, ordered events (must never be dropped)
Sent on the reliable channel (`CH_RELIABLE`), delivery guaranteed and ordered. These are the discrete outcomes a run cannot get wrong:
- **DEATH** (an entity died)
- **DROP** (a pickup spawned or was collected)
- **DAMAGE** (damage applied to a player)
- **FIRE_EVENT** (a weapon fired: time, angle, RNG seed)
- **HIT_CONFIRM** (a projectile hit resolved by the host)
- Handshake / session control (**HELLO**)
Rule of thumb: **if getting it wrong desyncs the run or loses a player's stuff, it is reliable.**

## Lossy, unreliable state (the next update corrects it)
Sent on the unreliable channel (`CH_UNRELIABLE`); a dropped packet is fine because a newer one supersedes it:
- **SNAPSHOT** (host to clients: authoritative entity positions, ~10 to 20 Hz, positions **quantized to whole pixels** for a pixel-art game).
- **INPUT_CMD** (client to host: own-potato movement/aim intent; the host will correct anyway).
Rule of thumb: **if it is a continuously-updated position, it is lossy.**

## Weapon fire is an event, not a networked bullet
Do not replicate each projectile as a networked object. The host sends a **FIRE_EVENT** (fire time, angle, RNG seed); both machines simulate the projectile locally from that seed; the **host confirms the hit** (HIT_CONFIRM). This keeps a bullet-hell readable and cheap on bandwidth.

## Interpolation delay for remote entities
Remote entities (the partner and all enemies) render a fixed delay behind real time (`INTERP_DELAY = 0.1s`, about two snapshots at 15 Hz) so motion is smooth between snapshots instead of teleporting (`interp_buffer.gd`). Your own potato is never delayed; it is predicted and instant.

## Bandwidth discipline (the budget)
- Snapshot at 10 to 20 Hz, never raw 60 Hz per entity.
- Quantize positions to whole pixels.
- Fire is one event, not N bullets.
- A production pass may delta-compress each snapshot against the last acknowledged one (noted in `protocol.gd`).
- Target from [[CURRENT_TASK]]: well under a few hundred KB/s up on the host in a full swarm; record the real number at the RUN.

## How this binds feature design
Every networked feature spec states its authority in one line, using this contract's vocabulary. Examples already written:
- Revive ([[Revive_System]]): DOWNED / REVIVING / success are host-authoritative reliable events; the bleed-out timer runs on the host; the channel is host-validated.
- Item Trading ([[Item_Trading]]): a transfer is one host-validated reliable event applied atomically; clients never mutate an inventory locally.
- Shared Shop / Progression: balances and build summaries are host-authoritative; intent/pins/synergy cues are lightweight mirrored state.
- Bulwark ([[Bulwark_Flanker]]): facing, target, position, and the front-arc damage gate are computed on the host so both machines agree on every hit.

## The seams still open (honest stubs, not this contract's job)
- `transport.gd` (GodotSteam): the API signatures need verifying against the installed plugin. The contract does not depend on which transport; ENet or GodotSteam both satisfy it.
- `host_authority.gd` and the Brotato adapter: hooking real spawn/enemy/player/RNG names needs the decompile. The provider seam in `sync.gd` is exactly where that adapter plugs in, unchanged sync logic.
- Ratification: PASS/KILL is a two-machine human judgment (GATE 0). This document is the design it will confirm or retire.
