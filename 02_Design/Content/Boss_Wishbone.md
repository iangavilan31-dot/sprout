---
tags: [design, content]
type: spec
status: draft
---
# Boss Spec — Wishbone

**Status:** draft (design-ahead; implementation waits on GATE 0 + environment) · **id:** `sprout_boss_wishbone` · **Phase:** 4

> Transport-agnostic. Online: the boss (HP, both strain meters, phase state, telegraphs, add spawns) is entirely host-authoritative; clients interpolate its position and render telegraphs from snapshots. Player-facing design is identical.

**Name:** default **Wishbone** (two ends, snap it apart, on-tone with Brotato's punny voice). Alternates for Ian: **The Split**, **Twinjaw**, **Gemini**. Approval waits for Ian.

## Concept / fantasy
A hulking two-armed brute you cannot beat by taking turns. It is built to be pried apart from both sides at once. The fantasy is a tug-of-war you win only by pulling together: two players pressuring its two ends until it snaps.

## The two-player mechanic (pillar 1/3)
Wishbone has two vulnerable **arms** (left and right), each with its own **strain meter**. Damaging an arm fills that arm's strain; leaving an arm alone lets its strain **bleed off**. The boss only becomes vulnerable when **both strain meters are high at the same time**, which triggers a **Crack** (stagger) and a burst-damage window on its exposed core.

Solo, one player can only pressure one arm; the other bleeds off faster than one player can hold both, so the boss effectively recovers and the fight stalls. Two players each holding an arm, timing their pushes together, force the Crack. That simultaneous-pressure requirement is the whole co-op puzzle, and it manufactures the "now, hit it NOW" shared-panic call (pillar 3).

## Phases
**Phase 1 — Tension (100% to 60% core HP).**
- Attacks: alternating single-arm **sweeps** (wide, telegraphed) and an occasional **double slam** (both arms, safe gap in the middle).
- Player job: split, one player per arm, build both strain meters and time the pushes to overlap. First Crack ends the phase.

**Phase 2 — Crack (triggered, timed window).**
- Both cores exposed, boss staggered, takes greatly increased damage. Both players dump everything.
- On window end, the boss recovers and escalates; strain bleed-off gets faster (the coordination bar rises).

**Phase 3 — Snap (below 30% core HP, enrage).**
- Spawns waves of **adds** and adds a **cross-sweep** that sweeps the arena, forcing movement.
- Player job: one player peels adds / handles the movement mechanic while the other holds strain, then they reunite for a final synchronized push to the last Crack. This split-then-reunite under pressure is the designed climax.

## Readability at scale (pillar 2)
- **Draw priority:** boss arm telegraphs and the Crack cue always render **above the swarm and adds**; they are never buried (per [[UX_Readability_Standards]]).
- **Strain meters:** two clear per-arm bars, each tinted toward the player pressuring it (identity color), so each player reads their own contribution at a glance without hunting.
- **Crack window:** an unmistakable, distinct cue (screen-framing, audio twin) so both players know the burst window opened and when it is closing.
- Telegraphs use the reserved danger language only; the strain bars and Crack cue are informational UI, framed at the edges, never occluding the center.

## Failure / again-ness (pillar 3, not a gimmick check)
The fight reliably produces a near-death because the Snap phase demands a split (adds + movement) precisely when both players want to be pushing strain together. Mistimed pushes stall; a greedy burst gets someone downed into the [[Revive_System]] loop. It is not a hard gimmick wall: partial brute force makes slow progress, so a strong duo can muscle through a bad rotation, but coordinating the Cracks is dramatically better. That gap is where the story lives.

## Art + animation brief (silhouette-first, concepts only)
Fill an [[Asset_Request]]; follow [[Asset_Pipeline]]. Silhouette: a heavy two-armed brute whose two arms read as distinct, targetable ends even in a crowded arena. Telegraph poses (arm wind-up, double slam, cross-sweep) must be big and readable, matching vanilla boss animation economy and palette (pillar 4). Concepts only; no ship claim until Ian approves.

## Pillar Test
- [x] **Coordination:** vulnerability requires simultaneous two-arm pressure; unbeatable by taking turns.
- [x] **Readability:** telegraphs draw above adds, per-arm identity-tinted strain bars, clear Crack window; crowd legibility is the flagged at-scale risk to test.
- [x] **Story:** "hold your arm, push NOW" and the split-then-reunite Snap climax reliably make a near-death tale.
- [x] **Seamlessness:** a big telegraphed boss with weak points is genre-standard; must match vanilla boss art/feel exactly.
- [x] **Simplicity:** "strain both arms at once to crack it open." One sentence.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Winnable and readable in a real 2-player run; a coordinating duo cracks it reliably, taking-turns stalls.
- [ ] Both strain meters, arm telegraphs, and the Crack window stay legible with adds/swarm present.
- [ ] Each arm's strain bar is correctly tinted to the player pressuring it (per-player, never assume player 0).
- [ ] The Snap phase reliably forces a split-then-reunite moment (verified in a real 2-player session).
- [ ] Feels like it could be an official Brotato boss (naive-viewer check on art and telegraphs).

## Implementation notes (for after GATE 0 resolves)
Add via ContentLoader as a boss/elite. Strain, phase state, adds, and Crack are entirely host-authoritative; clients render from snapshots and reliable phase/Crack events. Attribute each strain contribution to a player id (iterate players). Big, thin coupling to the vanilla boss/enemy base; annotate `# VANILLA-COUPLING:` / `# CO-OP:`. Do not build until GATE 0 resolves.
