---
tags: [design, content]
type: spec
status: draft
---
# Enemy Spec — Bulwark

**Status:** pincer VERB logic IMPLEMENTED + verified headless (2026-07-05); enemy scene/AI/art genuinely gated · **Phase:** 1 · **Owner:** Director · **id:** `sprout_enemy_bulwark`

> Transport-agnostic. Online adds only that the Bulwark's position, facing, and damage resolution are host-authoritative (the host owns which player it faces and how much damage each hit deals); clients interpolate its position and render its facing from snapshots. The player-facing puzzle is identical shared-screen or online. This is the co-op-exclusive enemy of the Phase 1 vertical slice.

**Name:** default **Bulwark** (a plain descriptive noun beside vanilla's Bruiser / Charger / Summoner). Alternates for Ian: **Shieldbug**, **Sentinel**, **Turtle**. Approval waits for Ian; the behavior does not change with the name.

## Concept (one line)
A shielded advancer that always turns to face the closest potato, so alone you are stuck in front of its shield, but two potatoes can pincer it and gut its exposed back.

## Coordination demand (pillar 1)
The Bulwark can only face one direction at a time, and it faces the **nearest** player. That single rule is the whole co-op puzzle: whoever is closest eats a near-useless damage wall; whoever is farthest has a clean shot at the soft back. A duo naturally splits into **bait** (hold its attention, keep it facing you) and **damage** (circle to the back and open it up), and must re-split every time it re-aims. This is "two brains, one run" expressed as a single enemy: the enemy is trivially solvable together and a deliberate slog alone.

## Behavior / attack
- **Movement:** slow, steady advance toward its current facing target (the nearest player). It is a walking wall, not a rusher.
- **Facing:** continuously rotates to face the nearest player, but with a capped turn speed (starting value: it cannot instantly snap 180 degrees). The turn cap is what gives the flanking player a real window and lets a duo "spin" it by trading who is closest.
- **Front shield:** greatly reduces damage taken across its front arc (starting value: front arc ~120 degrees, ~80% damage reduction). Not immunity: a solo player still chips it down, just slowly, so it never soft-locks a solo run.
- **Exposed back:** full damage (and a small bonus multiplier is a tuning option if playtests want the flank to feel juicier).
- **Attack:** a short-range **shield bash / shove** on the player it faces (low direct damage, mostly a space-denial and knockback threat). The danger is the damage-sink and the area it controls, not burst.
- **In a crowd:** individually low threat; the design intent is several of them turning a wave into a positioning problem, not a single deadly unit.

## Telegraph (pillar 2)
- The **shield bash** telegraphs in the reserved danger channel (color, shape, timing per [[UX_Readability_Standards]]): a brief front-arc wind-up flash before the shove, early enough to react even under a crowd.
- **Facing is always legible** at a glance: the shielded front is a bold, heavy, high-contrast arc; the back is visually soft and open. A player should never have to guess which way it points, even small and among many.
- Hit feedback differs by side and teaches the mechanic without text: shots on the shield read as a blocked **ding / spark** (clearly reduced), shots on the back read as a normal juicy **hit flash** (clearly full). Players learn "hit the back" in the first encounter.

## Readability role
- Danger-channel visual language only: the Bulwark never borrows a friendly hue or shape. Its shield is armored and threatening, never mistakable for a support effect or a pickup.
- Draw priority: its bash telegraph renders above the swarm so it is never buried; the enemy body respects the same crowd-legibility budget as vanilla enemies.
- Silhouette carries the read: even as a black shape, "big shield front, soft back, which way is it pointing" must be instantly answerable (see art brief).

## Readability at scale (the acceptance test)
The hard part is not one Bulwark, it is six of them among a hundred other enemies. Requirement: with 100+ enemies present, each Bulwark's facing stays parseable and its bash telegraph stays visible. If facing becomes unreadable in a crowd, the fix is a stronger front/back contrast or a facing indicator, not shipping it muddy. This is the enemy's primary at-scale acceptance criterion.

## Art brief (silhouette-first, concepts only)
- Fill an [[Asset_Request]] from the template; follow [[Asset_Pipeline]] (generate concepts, hand-clean to grid, review). Concepts only; no ship claim until Ian approves.
- Silhouette intent: an unmistakable **heavy front shield** and a **soft, exposed back**, readable as a directional shape at gameplay scale and at tiny size in a crowd. Turn-cap means the sprite must read its facing clearly through rotation or a small set of facing frames (match vanilla animation economy).
- Readability role for the brief: **danger**. Match vanilla enemy resolution, outline weight, palette, and implied light exactly (pillar 4). Place next to a vanilla enemy; a naive viewer must not pick ours.

## Solo degradation (fail-soft design, not just fail-soft code)
Because this is a co-op expansion whose content is co-op-gated (see [[Non_Goals]], "solo rebalance" is out), the Bulwark must never hard-block a solo player who encounters it. The 80% reduction is a slog, not a wall: solo, you still kill it by kiting its slow turn, it is just clearly more efficient with a partner on its back. Co-op is where it shines; solo it degrades to "annoying but killable."

## Interaction with other Phase 1 slice pieces
- **Conduit (see [[Conduit_Support.md|Conduit]]):** a clean pairing. The Conduit baits (holds position and Link, keeping the Bulwark facing it) while the empowered partner circles to the exposed back. The two Phase 1 pieces teach each other with no extra rules.
- **Revive:** getting greedy on a flank is exactly how a player overextends into a down-state, feeding the signature rescue moment.

## Data / state model
Per-player-aware, never assume player 0: the "nearest player" query iterates all live players each tick and picks the closest (ties broken deterministically so host and client agree). Bulwark-owned state: `facing_angle: float`, `target_player_id`, `turn_rate` (capped), `front_arc` and `front_reduction` (tunable). Fail soft: if the nearest-player query returns nothing (all players downed) it holds its last facing rather than erroring. Online: facing, target, position, and damage resolution are host-authoritative; the shield-side damage reduction is computed on the host so both machines agree on every hit, and clients render facing from interpolated snapshots.

## Pillar Test
- [x] **Coordination:** it can face only one player, so two players naturally pincer it; the whole enemy is a coordination lever. Strong yes.
- [x] **Readability:** bold front / soft back, always-legible facing, side-differentiated hit feedback, danger-channel telegraph. Yes; crowd legibility is the flagged build-time risk and its own acceptance test.
- [x] **Story:** "I'll hold it, get behind it!" is a retold moment, and greedy flanks feed rescues. Yes.
- [x] **Seamlessness:** shielded flankers are a genre staple; plain descriptive name, vanilla enemy grammar and art bar. Yes.
- [x] **Simplicity:** "hit it from behind, it always faces the closest potato." One sentence. Yes.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Legible with 100+ enemies present: each Bulwark's facing and bash telegraph stay parseable in a full wave.
- [ ] Reads as a vanilla enemy placed next to vanilla peers (art, outline, palette, animation economy).
- [ ] The pincer works: two coordinating players kill it visibly faster than one, and the split into bait/damage emerges without a tutorial.
- [ ] Front hits read as clearly reduced (ding/spark), back hits read as clearly full (juicy flash); a new player infers "hit the back" within one encounter.
- [ ] Solo degrades gracefully: a lone player can still kill it (slowly), never soft-locked.
- [ ] Nearest-player targeting iterates all players and is deterministic (verified in an actual 2-player session, not P1 only); all-players-downed does not error.

## Implementation status (updated 2026-07-05)
The pincer VERB (the geometry that IS the puzzle) is built + verified; the enemy shell is genuinely gated.
- **Built + verified:** `content/systems/logic/bulwark_logic.gd` — `nearest_index` (who it faces, deterministic tie-break), `step_facing` (capped short-arc turn, the window that lets a duo spin it), `is_front_hit` / `damage_multiplier` (front arc reduced, exposed back full + optional bonus). Headless-tested (in `test_logic.gd`).
- **Still gated (needs the editor/AI/art):** the enemy `.tscn` scene, the script extension on the vanilla enemy AI/movement base that drives target-selection + facing + the damage-taken gate from these functions, the silhouette art (bold front / soft back), and the 100+-enemy crowd-legibility acceptance test. The runtime is a thin driver over the verified geometry.
