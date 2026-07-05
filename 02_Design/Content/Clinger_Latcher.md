---
tags: [design, content]
type: spec
status: draft
---
# Enemy Spec — Clinger

**Status:** latch VERB logic IMPLEMENTED + verified headless (2026-07-05); enemy scene/AI/art + clung UI genuinely gated · **id:** `sprout_enemy_clinger` · **Phase:** 4

> Transport-agnostic. Online: the latch state, who is latched, the drain, and removal are host-authoritative; clients render the clung indicator and the partner prompt from snapshots/events. Player-facing design is identical.

**Name:** default **Clinger** (plain descriptive, beside vanilla's Chaser / Charger). Alternates for Ian: **Leech**, **Latcher**, **Barnacle**. Approval waits for Ian.

## Concept (one line)
A fast leaper that latches onto one potato and drains it, and the clung player cannot shake it off alone: their partner has to knock it loose.

## Coordination demand (pillar 1)
When a Clinger latches, the victim is slowed and bleeding and, crucially, their own auto-aim rarely lands on a thing riding their own back, so **the partner must turn and shoot it off**. This is the mirror of the Bulwark ([[Bulwark_Flanker]]): the Bulwark makes you position together on offense, the Clinger makes you watch each other's backs on defense. It creates the "get it off me!" call (pillar 3) and pulls the partner's attention onto you, a real coordination cost mid-swarm.

## Behavior / attack
- **Approach:** fast, low HP, weaves through the crowd toward a target.
- **Latch:** a short **leap** onto the nearest un-clung player; on contact it attaches. One Clinger per player at a time (a second cannot stack on an already-clung player; it targets the free partner instead).
- **While latched:** applies a slow and a steady drain (DoT) to the victim. Low burst, but a persistent threat that snowballs if ignored.
- **Removal:** the **partner's** damage knocks it off (and kills it, given its low HP). The victim's own weapons are ineffective against a thing on their own back.

## Solo degradation (fail-soft design)
Because content is co-op-gated and must never soft-lock a solo player (see [[Non_Goals]]): solo, a latched Clinger **detaches on a timer** and can be finished normally, and its drain is tuned low enough to survive one cycle. So solo it is an annoying tax, in co-op it is a coordination test. It never traps a lone player with an unremovable parasite.

## Telegraph (pillar 2)
- **Pre-latch leap** telegraphs in the reserved danger channel: a clear wind-up/arc before it jumps, early enough to dodge or for the partner to pre-empt it.
- **Clung state** is unmistakable: a bold danger-colored marker on the victim, plus a **partner prompt** (a clear "free your partner" cue with a screen-edge arrow if off-screen, per [[UX_Readability_Standards]] draw-priority), so the partner instantly knows to turn and shoot.

## Readability role
- Danger-channel visual language only; the Clinger and its clung marker never read as friendly. The partner-prompt cue is informational UI (identity-aware) and framed, not occluding.
- Silhouette: a small, spindly leaper that reads as a grabber even at gameplay scale, distinct from the Bulwark's heavy shield shape.

## Readability at scale (the acceptance test)
With 100+ enemies, a clung Clinger and its partner-prompt must stay parseable so the partner can find and shoot it fast. If the clung marker gets lost in the crowd, the fix is stronger draw-priority / a brighter victim outline, not shipping it muddy. This is its primary at-scale criterion.

## Art brief (silhouette-first, concepts only)
Fill an [[Asset_Request]]; follow [[Asset_Pipeline]]. Silhouette intent: a small spindly leaper, clearly a "grabber," and a clear attached pose when latched onto a potato. Match vanilla enemy resolution, outline, palette, and animation economy (pillar 4). Readability role: **danger**. Concepts only; no ship claim until Ian approves.

## Interaction with other pieces
- **Revive ([[Revive_System]]):** a Clinger on a low player can be what tips them into a down, and freeing a partner is one more thing competing for attention during a rescue, sharpening the panic.
- **Anchor ([[Anchor_Tank]]):** taunt can pull Clingers onto the Anchor (who can survive the drain), a clean counter that rewards the tank archetype.

## Pillar Test
- [x] **Coordination:** only your partner can free you; forces mutual back-watching.
- [x] **Readability:** danger-channel leap telegraph, unmistakable clung marker + partner prompt; crowd legibility flagged as the at-scale risk.
- [x] **Story:** "get it off me!" and the last-second save.
- [x] **Seamlessness:** a latcher/leaper is a genre staple; plain name, vanilla enemy grammar and art bar.
- [x] **Simplicity:** "it grabs you, your partner shoots it off." One sentence.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Latches onto a free player, slows + drains, and is removed by the partner's damage; the victim's own weapons cannot easily remove it.
- [ ] Solo degrades gracefully: detaches on a timer, never an unremovable soft-lock.
- [ ] Leap telegraph, clung marker, and partner prompt stay legible with 100+ enemies present.
- [ ] One Clinger per player max; a second targets the free partner (per-player, never assume player 0). Verified in a real 2-player session.
- [ ] Reads as a vanilla enemy next to vanilla peers (naive-viewer check).

## Implementation status (updated 2026-07-05)
The latch VERB (the coordination rulebook) is built + verified; the enemy shell + clung UI are genuinely gated.
- **Built + verified:** `content/systems/logic/clinger_logic.gd` — `pick_latch_target` (nearest un-clung), `can_latch` (one per player), `can_remove` (partner frees you, your own weapons cannot: source id != victim id), `should_detach_solo` (solo fail-soft timer, never a soft-lock). Headless-tested (in `test_logic.gd`).
- **Still gated (needs the editor/AI/art):** the enemy `.tscn` + leap AI, the drain/slow application, the clung-marker + partner-prompt + screen-edge-arrow UI (scenes/art), and the 2-player verification. The runtime references these functions for its latch/removal decisions.
