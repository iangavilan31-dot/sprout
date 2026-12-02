---
tags: [design, content]
type: spec
status: draft
---
# Item Spec — Co-op Items, Set 3 (Brief features 14 to 21)

**Status:** Pure logic + data + tick-runtime IMPLEMENTED + headless-verified 2026-07-05 (session 10). Event-driven subset: pure logic built + tested, runtime gated. · **Phase:** 3 (content) · **Owner:** Engineer

> [!note] The eight items of the [[Coop_Expansion_Brief]] "Items" block. Built in the proven `CoopItemsSystem` pattern (reads vanilla co-op state, applies vanilla `TempStats`). Split into two classes, exactly per the Backlog "additive vs gated" line:
> - **Tick-readable (wired now):** Split Focus, Twin Engines, Tag Team, Rally Banner. Fully additive: they read vanilla state each tick and apply temp stats, so they are shipped through the same reconcile as Sets 1 to 2. Verified in `test_logic.gd` (pure) **and** `test_runtime/` (node wiring).
> - **Event-driven (logic now, runtime gated):** Overwatch, Sympathetic Crit, Second Heart, Shared Reserves. These intercept vanilla combat flow (a hit, a crit, a lethal blow, a heal), which per the integration rules is the real gate. The pure decision math is built + tested (`coop_items_set3_logic.gd`); the Brotato-facing hook is a thin driver to add at the first in-game boot.
>
> Code: `content/registry.gd` (8 new `ItemData`), `content/systems/logic/coop_items_set3_logic.gd` (pure decisions), `content/systems/coop_items.gd` (the tick-readable four wired into the per-stat reconcile, incl. a cross-player grant path for Rally Banner). Verified: `test_logic.gd` = **109/109**, `test_runtime/` = **24/24**. Remaining: the four event hooks at boot, a 2-player feel pass + the TUNE knobs, and real icons (art-gated).

Design rule (carried from Sets 1 to 2): every co-op item must be **worthless without a partner**. Each function is guarded so a solo run gets nothing (verified by the "dead pick" tests). Set 3 deliberately opens NEW co-op axes (different-targets, turret-scaling, path-crossing, self-sacrifice, guardian-fire, crit-sharing, the impossible-save, overheal-sharing) so the sets combine into build variety, not overlap.

---
## Tick-readable (wired + verified)

### 14. Split Focus  ·  `sprout_item_split_focus`  ·  common
- **Effect (exact):** While a partner is alive and you and your nearest partner have a **different nearest enemy**, you gain +18% Damage. Holder-only. Nothing solo or when you share a target.
- **Co-op angle (pillar 1):** Rewards dividing the aggro instead of doubling up. "You left, me right." Pairs against Overwatch (which rewards converging on one threat), so a duo picks a doctrine.
- **Player Experience:** Emotion: coordinated control of the arena. Moment: the wordless split as a wave breaks around you both. Legibility: felt; no screen effect, and target choice is already visible.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Runtime:** reads live `EntitySpawner.enemies`, nearest-enemy per player, fail-soft to no-bonus if the source is unavailable.

### 17. Twin Engines  ·  `sprout_item_twin_engines`  ·  uncommon
- **Effect (exact):** +4 Engineering for each turret/structure your partner is fielding, counting up to 6. Holder-only. Nothing solo or with a turret-less partner.
- **Co-op angle (pillar 1):** Bonds an engineering build to a turret-committing partner: the shared turret wall. The cap stops a turret-spam partner from running it away (depth through a ceiling, pillar 5).
- **Player Experience:** Emotion: two engineers building one fortress. Moment: your Engineering climbing as your partner drops another bot. Legibility: felt in the shop/wave, decided calmly.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Runtime:** reads the vanilla `RunData.get_nb_structures(partner_index)` (structures + pocket-factory + structure pets).

### 19. Tag Team  ·  `sprout_item_tag_team`  ·  common
- **Effect (exact):** When you and your partner cross paths (pass within ~44px), you both gain +25% Speed for 2 seconds. Edge-triggered with hysteresis (re-arms only after you separate past ~140px). Nothing solo.
- **Co-op angle (pillar 1):** The high-five dash: an active reason to weave your movement together, not just orbit apart. Both potatoes get the burst on the same cross.
- **Player Experience:** Emotion: playful, kinetic sync. Moment: the deliberate swap-sides dash mid-wave for the speed pop. Legibility: a short Speed burst both feel at once; a small cross spark can telegraph it (UX pass).
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Runtime:** symmetric partner distance drives the edge; burst timer in the tick. Both sides fire the same tick.

### 21. Rally Banner  ·  `sprout_item_rally_banner`  ·  uncommon  ·  (cross-player)
- **Effect (exact):** While **you** are below 30% HP, your **partner** (not you) gains +25% Damage. The nearest living partner receives it. Nothing solo.
- **Co-op angle (pillar 1):** Inverts the panic: your near-death makes your partner the threat. "I'm the bait, you're the DPS." The only Set 3 item that buffs across the partnership, so it needed the reconcile's new cross-player grant path.
- **Player Experience:** Emotion: heroic sacrifice + trust. Moment: you kite at 1 HP while your partner erupts. Legibility: the low-HP state is already loud; a small banner glyph over the buffed partner (UX pass) sells the hand-off.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Runtime:** contributes a grant into the recipient's desired map before reconcile, so it stacks cleanly with the partner's own Damage buffs.

---
## Event-driven (logic built + tested, runtime gated)

### 15. Overwatch  ·  `sprout_item_overwatch`  ·  uncommon
- **Effect (exact):** +35% Damage against enemies that are currently attacking/targeting your partner (`enemy.current_target == partner`). Nothing solo.
- **Co-op angle (pillar 1):** The guardian-angel snipe: you are paid to watch your partner's back, not your own. The doctrinal opposite of Split Focus.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** needs a per-hit damage hook that reads the struck enemy's `current_target`. Pure `overwatch_bonus_pct` is tested; hook is a thin driver at boot.

### 16. Sympathetic Crit  ·  `sprout_item_sympathetic_crit`  ·  uncommon
- **Effect (exact):** Each of your critical hits grants your partner one decaying stack of +3% Crit Chance, up to +15% (5 stacks); a stack falls off ~4s after your last crit. Nothing solo.
- **Co-op angle (pillar 1):** The crit cascade: a high-crit player powers their partner's crit, rewarding a shared crit build (ties to Kindred).
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** needs a crit event hook. Pure stack-add / decay / bonus math is tested; runtime applies the partner's temp Crit Chance from the current stack count.

### 18. Second Heart  ·  `sprout_item_second_heart`  ·  rare
- **Effect (exact):** Once per run, a hit that would kill you leaves you at 1 HP instead, **if a partner is still alive**. Consumed on use. Nothing solo.
- **Co-op angle (pillar 1):** The impossible save: your partner staying alive is literally what keeps you alive. A shared-fate lifeline, the item embodiment of "don't you dare die on me."
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** needs the lethal-damage interception (same flow the Revive system hooks). Pure `second_heart_should_save` gate is tested; runtime clamps HP to 1 and marks the charge spent.

### 20. Shared Reserves  ·  `sprout_item_shared_reserves`  ·  uncommon
- **Effect (exact):** Your partner's **overheal** (healing beyond their missing HP) spills to you as shield, up to 15. Nothing solo.
- **Co-op angle (pillar 1):** Overflow armor: a healing partner's waste becomes your protection, making a Medic/heal build valuable to a full-HP ally. Pairs with the Medic archetype and Mend.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** needs a heal-event hook on the partner (same flow Medic Mend's overheal-to-shield uses). Pure `shared_reserves_spill` (overheal, cap, room) is tested; runtime grants the shield.

---
## Shared implementation notes (as built)
Same additive, per-tick, per-player pattern as Sets 1 to 2. Items are display-only `ItemData` markers; conditional buffs are driven by `CoopItemsSystem`. The tick loop is now two-stage: gather each player's self-buff map, fold in cross-player grants (Rally Banner), then reconcile each stat once per player, so all same-stat contributions across all items sum instead of clobbering. Engineering was added to the logical-stat -> hash map. All reads are guarded (missing partner / bad read / missing enemy source yields "no buff", never a crash). The four event-driven items keep their decision math pure and tested so their eventual runtime is a thin, low-risk driver. Icons are placeholders until art lands; provisional names await Ian (tracked in [[REVIEW_QUEUE]]). See [[Coop_Items_Set_1]] and [[Coop_Items_Set_2]] for the sibling sets and [[Coop_Expansion_Brief]] for the full 30-feature slate.
