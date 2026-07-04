---
tags: [design, content]
type: spec
status: draft
---
# Item Spec — Co-op Items, Set 1

**Status:** draft (design-ahead; implementation waits on GATE 0 + environment) · **Phase:** 3 · **Owner:** Director

> Transport-agnostic. Each item's effect is host-authoritative where it changes shared truth (buffs, HP), and reads the partner's state through the [[Shared_Progression]] team-build layer. Player-facing design is identical shared-screen or online. A curated trio (polish over quantity per [[Non_Goals]]); more co-op items live in [[_Content_Index]] Icebox.

Design rule for every co-op item: it must be **worth less, or worthless, without a partner**, so it reads as genuinely co-op and passes pillar 1. Solo it should be a weak or dead pick, never a stealth-solo power item.

---
## 1. Buddy System
**id:** `sprout_item_buddy_system` · **Tier:** common

- **Concept (one line):** Fight better back-to-back.
- **Effect (exact):** While you are within a short distance of your partner, **you** gain +15% Damage. Affects only you. No effect with no partner in range.
- **Co-op angle (pillar 1):** Rewards staying in formation and creates a real positioning tension against spreading out to cover the arena.
- **Tooltip string:** "+15% Damage while close to your partner."
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.** (Readability: a small "in range" glyph, identity-colored, non-danger.)
- **Acceptance:** [ ] Buff applies only in range and only to the holder; [ ] clearly does nothing solo; [ ] indistinguishable from a vanilla item in name/tooltip/icon.

---
## 2. Second Wind
**id:** `sprout_item_second_wind` · **Tier:** uncommon

- **Concept (one line):** Come back swinging.
- **Effect (exact):** When your partner revives **you** (see [[Revive_System]]), you gain +25% Attack Speed until the end of the wave. Affects only you. Never triggers solo (there is no one to revive you).
- **Co-op angle (pillar 1):** Turns the signature rescue beat into a build payoff; makes saving you actively rewarding, not just damage control (pillar 3).
- **Tooltip string:** "After your partner revives you, gain +25% Attack Speed for the rest of the wave."
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Acceptance:** [ ] Buff fires on revive-complete, lasts to wave end; [ ] cannot trigger solo; [ ] stacks/refreshes sanely on multiple revives in one wave.

---
## 3. Guardian Instinct
**id:** `sprout_item_guardian_instinct` · **Tier:** uncommon

- **Concept (one line):** Run when it matters.
- **Effect (exact):** While your partner is below 30% HP, **you** gain +20% Speed. Affects only you. No effect solo.
- **Co-op angle (pillar 1):** Mechanically pushes you toward the rescue: when your partner is in danger, you move faster to reach and save them, feeding revive and the "we barely made it" story.
- **Tooltip string:** "+20% Speed while your partner is below 30% HP."
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.** (Readability: the speed gain is felt, not a screen effect; the partner-low state is already surfaced by the revive/health UI.)
- **Acceptance:** [ ] Speed applies only while the partner is below the threshold; [ ] reads off the partner's real HP (per-player, never assume player 0); [ ] does nothing solo.

---
## Shared implementation notes (for after GATE 0 resolves)
All three read partner state through the [[Shared_Progression]] team-build layer / vanilla getters, never a shadow copy; iterate players by id. Buffs are applied host-authoritatively online and are idempotent (re-evaluated each tick or on the triggering event, never double-stacked). Add via ContentLoader. Fail soft: a missing partner or a read error yields "no buff," never a crash. Do not build until GATE 0 resolves.
