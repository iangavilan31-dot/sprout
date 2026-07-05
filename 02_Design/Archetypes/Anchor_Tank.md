---
tags: [design, content]
type: spec
status: draft
---
# Archetype Spec — Anchor (tank)

**Status:** Guard redirect math IMPLEMENTED + tested (2026-07-05); redirect runtime + Taunt are game-gated (hook vanilla combat flow) · **Phase:** 3 · **Owner:** Director · **id:** `sprout_char_anchor`

> Transport-agnostic. Online adds only that the Guard damage-redirect and taunt targeting are host-authoritative (the host owns who an enemy targets and where redirected damage lands). Player-facing design is identical.

**Name:** default **Anchor** (plain noun, evokes holding the line and the duo; sits beside vanilla's Golem / Bull / Knight). Alternates for Ian: **Aegis**, **Bastion**, **Warden**. Approval waits for Ian; mechanic is name-independent.

## Fantasy
You are the wall the run breaks against. You do not chase kills, you make space and eat hits so your partner can. The feeling is calm under a swarm: enemies pile onto you and you just hold, while your partner works safely behind you. For the player who wants to protect, not to frag.

## The partnership hook (pillar 1)
The Anchor's defense is spent on the **partner**, not hoarded. Two partner-facing mechanics make the kit meaningless solo:
- **Taunt:** enemies within a radius prefer to target the Anchor, pulling heat off the partner.
- **Guard:** while the partner is near, a share of the damage the partner *would* take is redirected onto the Anchor instead (the Anchor literally eats hits for them).
Solo, the taunt has no one to protect and the Guard has no one to guard, so the character is a slow, low-damage brick. With a partner it is the reason the partner never dies.

## Kit
**Starting stats / bias (starting values, vanilla grammar, expect playtest changes):**
- +40% Max HP
- +6 Armor
- -25% Speed (it holds ground, it does not dart)
- -25% Damage (self)
- +3 HP Regeneration

**Signature mechanic:**
- **Taunt aura** (radius around the Anchor): enemies inside prefer the Anchor as their target. Readable friendly ground ring.
- **Guard** (while partner in range): redirect a share (starting: 30%) of incoming partner damage onto the Anchor, capped per hit so a single big hit cannot instantly delete the Anchor.
- One sentence: "You soak the hits your partner would take."

**Weaknesses the partner must cover:**
- Very low damage: the Anchor cannot clear a wave. The partner is the kill button.
- Slow: if the pair separates, the Anchor cannot catch up, and out of range both taunt and Guard lapse. Positioning is the cost.

## Team synergy
- **Glass-cannon / high-damage partners:** the Anchor's whole job is to keep a fragile carry alive while it dumps damage; the archetypal pairing.
- **Healer ([[Medic_Healer]]):** Anchor soaks, Healer tops the Anchor back up, a very sturdy front. Flag: this pair can get *too* durable; balance watch, tune Guard share / heal throughput so it is strong, not immortal.
- **Anti-synergy:** Anchor + Conduit ([[Conduit_Support]]) or Anchor + Healer-only leaves the team with no damage. Two low-damage kits is a trap the combined build readout should make visible (pillar 2/5).

## Interaction with other pieces
- **Revive ([[Revive_System]]):** the Anchor can plant on a downed partner and taunt the swarm off them, buying the reviver time. No new rules; it falls out of taunt + revive coexisting.
- **Bulwark ([[Bulwark_Flanker]]):** the Anchor is a natural bait to hold the Bulwark's facing while the partner flanks.

## Readability (pillar 2)
- **Taunt aura:** a soft ground ring in the Anchor's identity color, clearly friendly, never a danger telegraph. It marks area of protection, not threat.
- **Guard redirect:** when the Anchor eats a redirected hit, a brief tether-flash from partner to Anchor in the Anchor's color, so both players *see* the save happen (pillar 3, the story is visible).
- Guard and taunt never borrow danger colors or shapes; a protected zone must never look like a hazard.

## Balance intent
Couch-duo tuned (per [[Non_Goals]]). Target: the pair's effective survivability rises sharply while damage stays concentrated on the partner, so the tension is positioning (stay in range) and the Anchor's inability to carry. Guard is capped per hit so the Anchor is a wall, not an invincibility button. If the Anchor feels like a boring brick in testing, the first knobs are a small self-reward for eating hits (materials or brief speed) so soaking feels active.

## Co-op count note (ADR-006)
Center is 2. In 3 to 4 players, taunt affects all nearby enemies (helps everyone) but Guard v1 redirects from only the single nearest partner to keep it readable and balanced. Guard-choose-target is an Icebox v2 idea.

## Data / state model
Per-player, never assume player 0: `taunt_radius`, `guard_share`, `guard_cap_per_hit`, `guarded_partner_id` (nearest in range or none). Redirected damage is applied to the Anchor on the same resolution tick as the partner's incoming hit. Fail soft: if Guard logic errors, the partner simply takes their own full hit (no crash, no double-damage). Online: taunt targeting, guarded-partner selection, and redirect are host-authoritative; clients render the tether-flash cosmetically.

## Pillar Test
- [x] **Coordination:** the defense is spent on the partner; useless solo, essential in a duo.
- [x] **Readability:** friendly-coded taunt ring and guard flash, out of the danger channel.
- [x] **Story:** "I've got you, keep shooting" and the visible hit-eating saves.
- [x] **Seamlessness:** plain-noun name in the vanilla set, vanilla stat grammar, taunt/soak are genre staples.
- [x] **Simplicity:** "you soak the hits your partner would take." One sentence.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Feels distinct: playing it is "protect and position," not "shoot things."
- [ ] Taunt measurably pulls enemy targeting off the partner within its radius.
- [ ] Guard redirects partner damage onto the Anchor (capped per hit) while in range, and lapses out of range.
- [ ] Taunt ring and guard flash are readable with 100+ enemies and never read as danger.
- [ ] All state per-player; a Guard error fails soft (partner takes own hit, no crash). Verified in a real 2-player session.

## Implementation status (updated 2026-07-05)
Honest split per the developer-judgment rule: the Anchor's two mechanics BOTH hook vanilla combat flow, so their runtimes are genuinely game-gated (their side effects need live verification) — but the bug-prone math is built + tested so the eventual runtime is a thin, verified wrapper.
- **Built + verified:** `content/systems/logic/guard_logic.gd` — `split_hit(damage, share_pct, cap_per_hit)` splits an incoming hit between the Anchor (redirected, floored so a chip hit is never rounded up, capped per hit) and the partner (remaining), with the invariant `redirected + remaining == damage`. Unit-tested headless (in `test_logic.gd`).
- **Genuinely gated (do NOT build blind):** **Guard** must override the partner's `take_damage` to split the raw hit and re-apply the redirected part to the Anchor. The vanilla `take_damage` is entangled with iframes, dodge-ripostes, and explode-on-hit effects (`entities/units/player/player.gd:412`); forwarding a hitbox to the Anchor risks double-triggering those, which cannot be verified without the running game. **Taunt** is a script extension on enemy target-selection, needing the enemy-AI targeting hook + live verification. Both wrap `split_hit`/targeting once at the game (host-authoritative online). Plus `CharacterData` registration (dormant), art, and tuning (`guard_share`, `guard_cap_per_hit`, `taunt_radius`).
