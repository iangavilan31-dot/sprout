---
tags: [design, content]
type: spec
status: draft
---
# Item Spec — Co-op Items, Set 1

**Status:** IMPLEMENTED (code written + self-reviewed, UNRUN pending a 2-player run). · **Phase:** 3 · **Owner:** Engineer

> [!note] Implemented 2026-07-04 as the first real content, ahead of GATE 0. The buffs read vanilla co-op state directly (`RunData`, `TempStats`), so these items never actually needed the netcode gate. Code: `mod/IanGavilan-Sprout/content/registry.gd` (ItemData + registration), `content/effects/coop_display_effect.gd` (tooltip), `content/systems/coop_items.gd` (conditional-buff runtime), `extensions/entities/units/player/player.gd` (player registration). Remaining: run in a real 2-player session to verify feel + the marked TUNE knobs (BUDDY_RANGE_PX, wave-scoped Second Wind), then add real icons (art-gated).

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
## Shared implementation notes (as built)
All three read partner state through vanilla getters (`RunData.get_player_current_health/max_health`, live player nodes for proximity), never a shadow copy; players are iterated by id. Buffs are idempotent: `CoopItemsSystem._reconcile()` applies only the delta between desired and currently-applied `TempStats`, so re-evaluation each tick never double-stacks. Fail soft: a missing partner or a bad read yields "no buff," never a crash. Registered via the native `ItemService.add_mod_item`. Online (post-GATE-0) only adds that the buff is authored host-authoritatively; the per-player reads and idempotent apply are already correct for that. Icons are placeholders until art lands.
