---
tags: [design, content]
type: spec
status: draft
---
# Archetype Spec — Medic (healer)

**Status:** Mend heal-over-time core IMPLEMENTED (2026-07-05; shield + self-heal-reduction math tested, runtimes game-gated) · **Phase:** 3 · **Owner:** Director · **id:** `sprout_char_medic`

> Transport-agnostic. Online adds only that healing applied to the partner and overheal-to-shield conversion are host-authoritative reliable-ish state (HP is truth on the host). Player-facing design is identical.

**Name:** default **Medic** (plain occupation, on-tone with Fisherman / Chef / Engineer). Must be kept visually and thematically distinct from vanilla's **Doctor** (a life-steal glass-cannon, not a partner-healer): different silhouette, no overlap in kit read. Alternates for Ian if the Doctor overlap worries him: **Chaplain**, **Nurse**, **Gardener** (plant-heal, on theme with the potato world). Approval waits for Ian.

## Fantasy
You keep the run alive. Your partner can play greedy, overextend, take the fight they should not, because you will patch them back up. Healing is not a stat you sit on, it is permission for your partner to be aggressive. For the player whose fun is enabling recklessness and never letting a run die to chip damage.

## The partnership hook (pillar 1)
The Medic heals the **partner** strongly and itself weakly. Self-sustain is deliberately poor, so soloing the Medic is a slow, toothless slog. The value only exists when there is a partner to keep topped up, healed through danger, and shielded. There is no solo build hiding in here.

## Kit
**Starting stats / bias (starting values, vanilla grammar, expect playtest changes):**
- +5 HP Regeneration
- +15 Max HP
- -30% Damage (self)
- +10% Speed (must reach the partner)
- +2 Luck
- Weak self-heal: healing effects on the Medic itself are reduced (starting: -50% effectiveness on self)

**Signature mechanic (Mend):**
- **Mend:** a steady heal directed at the partner while in range (a soft beam/aura, friendly-coded). Restores partner HP over time.
- **Overheal to shield:** healing a partner already at full HP converts to a small temporary **shield** (decays over a few seconds), so the Medic is never useless and rewards proactive healing before the hit lands.
- One sentence: "You keep your partner healed, and top-ups become a shield."

**Weaknesses the partner must cover:**
- Near-zero offense: cannot clear waves; the partner is the damage.
- Fragile-ish and dependent: the Medic must be protected while it protects, and must stay in range. Positioning is the cost.

## Team synergy
- **Aggressive / overextending partners:** the Medic makes greedy play viable; the more reckless the carry, the more the Medic shines (pillar 3, near-death saves).
- **Anchor ([[Anchor_Tank]]):** heal the wall so it soaks forever. Flag: this pair can get too durable; balance watch with the Anchor spec's note (tune heal throughput + Guard share together).
- **Glass cannons:** raw sustain lets a fragile high-damage partner live in the danger zone.
- **Anti-synergy:** Medic + Conduit or Medic + Anchor with no real carry leaves the team unable to kill; the combined build readout should surface "who is your damage?" (pillar 5).

## Interaction with other pieces
- **Revive ([[Revive_System]]):** the Medic does not replace revive (down-state is a bleed-out, not chip damage), but pre-healing and shields prevent downs in the first place, and post-revive top-up shortens the vulnerable window. Optional v2 hook: Mend slightly slows a partner's bleed-out; logged as Icebox, not v1 (keeps revive rules clean).
- Pairs naturally with any co-op item that rewards staying near the partner.

## Readability (pillar 2)
- **Mend beam/aura:** friendly-coded in the Medic's identity color, unmistakably a heal, never resembling an enemy attack (a heal that looks like a hit is a stated pillar-2 failure in [[UX_Readability_Standards]]).
- **Heal numbers/particles** are visually distinct from damage numbers (color, motion), so a glance reads "healing" not "taking damage."
- **Shield** shows as a clear thin overlay on the partner in the Medic's color; its decay is visible so players know the window.
- Never uses reserved danger hues.

## Balance intent
Couch-duo tuned. Target: sustain that meaningfully extends fights and enables aggression without trivializing damage (a Medic + carry should still lose to bad positioning). Weak self-heal and low offense are the guardrails that stop the Medic from being a selfish sustain-solo pick. Overheal-to-shield gives the Medic something to do at full partner HP so play stays active, not idle.

## Co-op count note (ADR-006)
Center is 2. In 3 to 4 players, Mend v1 targets the nearest injured partner (triage by proximity, simple and readable); a multi-target or lowest-HP-priority heal is an Icebox v2 idea.

## Data / state model
Per-player, never assume player 0: `mend_target_id` (nearest injured partner in range or none), `mend_rate`, `self_heal_mult`, and per-partner `shield_hp` + `shield_decay`. Fail soft: if Mend errors, no heal is applied (no crash, no negative HP). Online: HP, heals, and shield are host-authoritative; the beam is a cosmetic client prediction that follows the host's truth.

## Pillar Test
- [x] **Coordination:** heals the partner, not the self; useless solo, essential in a duo.
- [x] **Readability:** friendly heal read, distinct from damage and from danger telegraphs.
- [x] **Story:** the clutch pre-shield and the "stay alive, I've got you" saves.
- [x] **Seamlessness:** plain-occupation name, vanilla stat grammar; kept distinct from vanilla Doctor.
- [x] **Simplicity:** "keep your partner healed, top-ups become a shield." One sentence.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Mend heals the partner over time in range and stops out of range; self-heal is clearly weaker.
- [ ] Healing a full-HP partner grants a visible, decaying shield.
- [ ] Heal visuals never read as danger, and heal numbers are distinct from damage numbers.
- [ ] Feels distinct from vanilla Doctor in silhouette and kit read (naive-viewer check).
- [ ] All state per-player; a heal error fails soft. Verified in a real 2-player session.

## Implementation status (updated 2026-07-05)
The Mend heal-over-time **core is built** (correcting the old "do not build until GATE 0" note; this is additive — it only CALLS the vanilla heal, so it needs neither the netcode RUN nor combat-flow interception).
- **Built + verified:** `content/systems/medic_mend.gd` (runtime) + `content/systems/logic/mend_logic.gd` (pure accrual/routing math). Per-tick: pick the nearest injured partner in range, accrue the fractional heal rate into whole HP (carry preserved so the long-run rate is exact), and apply via the vanilla `player.on_healing_effect(value)` (caps to missing HP, fires the vanilla `healed` signal). Iterates players by id. Math unit-tested headless (in `test_logic.gd`); node parse-verified in Godot 3.6.
- **Still gated (touch vanilla damage/heal flow → need live side-effect verification):** overheal-to-shield needs a custom absorb layer on `take_damage` (same interception class as the Anchor Guard); weak self-heal needs a `player.gd` `on_healing_effect` extension to scale the Medic's own intake. Both have their pure math already written + tested (`MendLogic.route_heal`, `MendLogic.self_heal`), ready to wrap at the game. Plus: `CharacterData` registration (dormant until then; do not register a half-character), heal visuals/particles (art), and tuning (`MEND_RATE_PER_SEC`, `MEND_RANGE_PX`).
