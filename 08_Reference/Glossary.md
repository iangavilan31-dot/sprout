---
tags: [reference]
type: reference
status: living
---
# Glossary

- **Sprout** — internal codename for this expansion. Shipping name TBD.
- **Pillar Test** — the five yes/no gate in [[Design_Pillars]] every feature must pass.
- **Script extension** — the ModLoader mechanism for overriding vanilla behavior without editing vanilla files. See [[Tech_Architecture]].
- **ContentLoader** — utility mod for registering new items/weapons/characters/enemies.
- **DebugService** — Brotato's in-game debug tool for fast iteration.
- **VANILLA-COUPLING** — code comment tag marking any reliance on vanilla internals, so updates can be surveyed.
- **Handoff files** — the four live files in `docs/internal/workflow/Handoff` ([[STATE]], [[CURRENT_TASK]], [[REVIEW_QUEUE]], [[DECISIONS]]) that carry project state between sessions.
- **Readability budget** — the idea that on-screen clarity is a finite resource to be spent deliberately (pillar 2).
- **Danger channel** — the reserved visual language for enemy/hazard telegraphs that friendly effects may never borrow.
- **Friend Pack** — optional, firewalled inside-jokes content. See [[Friend_Pack_Charter]].
- **Attic** — `99_Attic`, the graveyard for cut ideas (kept, not deleted).

## Co-op design vocabulary (from the specs)
- **Transport-agnostic** — a design that is identical whether the game ships online or shared-screen; online only changes which state is host-authoritative. Every content spec is written this way so a GATE 0 KILL wastes nothing.
- **Host-authoritative** — the host owns the truth; clients predict only their own potato and request everything else. See [[Host_Authority_Contract]].
- **Prediction / reconciliation** — the client moves its own potato instantly on input (prediction) and is quietly nudged toward the host's truth (reconciliation, "nudge never snap"). See [[Movement_And_Feel]], `net/reconcile.gd`.
- **Interpolation delay** — remote entities render ~100 ms in the past so motion is smooth between snapshots. See `net/interp_buffer.gd`.
- **Down / bleed-out / revive channel** — the states of the [[Revive_System]]: a downed player bleeds out until a teammate holds a revive channel to save them.
- **Link** — the Conduit's tether that transfers its offensive stats to the partner. See [[Conduit_Support]].
- **Taunt / Guard** — the Anchor's tools: taunt pulls enemy targeting onto itself; Guard redirects a capped share of the partner's incoming damage onto itself. See [[Anchor_Tank]].
- **Mend / overheal-to-shield** — the Medic's partner heal; healing a full-HP partner becomes a decaying shield. See [[Medic_Healer]].
- **Combo weapon** — a weapon that is fair solo but gains a paired bonus requiring a partner's action (e.g. mark-and-detonate). Pattern defined in [[Weapon_Relay_Blaster]].
- **Co-op-exclusive enemy** — an enemy whose challenge is coordination: the Bulwark (flank its facing) and the Clinger (partner shoots it off you).
- **Strain / Crack (Wishbone)** — the boss's two per-arm meters; both high at once triggers a Crack (stagger + burst window). See [[Boss_Wishbone]].
- **Team-build layer / synergy** — the [[Shared_Progression]] substrate exposing each player's build so co-op items key off the partner and named synergies are recognized.
- **Snapshot / delta compression / quantization** — netcode: the host sends quantized (whole-pixel) entity snapshots, optionally delta-compressed against the last acked base. See `net/snapshot.gd`, `net/protocol.gd`.
