---
tags: [design, content]
type: spec
status: draft
---
# Item Spec — Co-op Items, Set 2

**Status:** IMPLEMENTED + headless-verified (UNRUN pending a 2-player run). · **Phase:** 3 · **Owner:** Engineer

> [!note] Built 2026-07-05 (session 09) in the proven `CoopItemsSystem` pattern, the same additive/read-only class as [[Coop_Items_Set_1]] (reads vanilla co-op state, applies vanilla `TempStats`; no combat-flow interception, so buildable now per ADR-017). Code: `content/registry.gd` (three new `ItemData`), `content/systems/logic/coop_items_logic.gd` (pure decisions), `content/systems/coop_items.gd` (runtime, now summing all items per stat before it reconciles). Verified: `content/systems/test_logic.gd` = **79/79** (pure) and `content/systems/test_runtime/` = **18/18** (stub-autoload wiring). Remaining: a real 2-player run to verify feel + the TUNE knobs, then real icons (art-gated).

> Same as Set 1: each item is transport-agnostic, host-authoritative where it changes shared truth, and reads the partner through vanilla getters. A curated trio (polish over quantity per [[Non_Goals]]).

Design rule (carried from Set 1): every co-op item must be **worth less, or worthless, without a partner**. Each item below is guarded so a solo run gets nothing (verified by the "dead pick" tests). Set 2 deliberately covers **different co-op conditions** from Set 1 so the two sets combine into real build variety, not overlap:

| Set 1 | condition | Set 2 | condition (new axis) |
|---|---|---|---|
| Buddy System | near partner | **Covering Fire** | FAR from partner (the mirror) |
| Guardian Instinct | partner low HP | **Kindred** | matching builds (shop axis) |
| Second Wind | after a revive | **Last Stand** | partner down, you are the last up |

---
## 1. Covering Fire
**id:** `sprout_item_covering_fire` · **Tier:** common

- **Concept (one line):** Split up and hold the flanks.
- **Effect (exact):** While a partner is alive and you are **spread out** from them (farther than the spread threshold from your nearest ally), **you** gain +12% Damage and +15% Range. Affects only you. No effect solo (no living partner) or while clumped.
- **Co-op angle (pillar 1):** The positioning MIRROR of Buddy System. Buddy rewards clumping; Covering Fire rewards covering separate ground. A duo running both must commit to a formation. Between the two thresholds (160px Buddy, 220px Covering Fire) is a neutral dead-band, so you cannot cheese both at once by hovering the line.
- **Tooltip string:** "+12% Damage and +15% Range while spread out from your partner."
- **Player Experience:** Emotion (both): confident division of labor. Satisfaction: the felt reach/damage the moment you break apart. Readability: the gain is felt, not a screen effect; distance is already visible. Co-op moment: "you take the right, I've got the left." Instant legibility: yes, spread-out is self-evident.
- **Pillar Test:** [x] Readability [x] Seamlessness [x] Coordination [x] Simplicity [x] Story → **PASS.**
- **Acceptance:** [ ] Applies only when spread from a LIVING partner; [ ] does nothing solo or clumped; [ ] holder-only; [ ] indistinguishable from a vanilla item in name/tooltip/icon.

---
## 2. Kindred
**id:** `sprout_item_kindred` · **Tier:** uncommon

- **Concept (one line):** Build as one.
- **Effect (exact):** **You** gain +6% Damage for each item **type** you and your partner both own (a duplicate counts once; the best-matched partner counts for 3 to 4 players). Affects only you. Solo it is a dead pick (no partner, no shared items).
- **Co-op angle (pillar 1):** Rewards shopping in tandem, so it plugs directly into the shared-shop negotiation ([[Shared_Shop_Surface]] / [[Item_Trading]]): "let's both go crit." It is the "matching-set bonus" blessed in the Icebox, realized.
- **Tooltip string:** "+6% Damage for each item you and your partner both own."
- **Player Experience:** Emotion (both): the satisfaction of a shared plan paying off. Satisfaction: your damage climbs as you both commit to the same items. Readability: a number, but the decision is made in the calm of the shop, not mid-swarm. Co-op moment: the shop pact, "mirror my build." Instant legibility: the tooltip says it; the beat is felt at the counter.
- **Pillar Test:** [x] Readability [x] Seamlessness [x] Coordination [x] Simplicity [x] Story → **PASS.** (Simplicity note: it reads item ownership only, no new currency or stat.)
- **Acceptance:** [ ] Counts distinct shared TYPES (dedup per side); [ ] scales with the best-matched partner in 3 to 4 player; [ ] does nothing solo; [ ] holder-only.

---
## 3. Last Stand
**id:** `sprout_item_last_stand` · **Tier:** uncommon

- **Concept (one line):** Finish it for both of you.
- **Effect (exact):** While your partner is down (dead / out for the run) and **you are the last one standing**, you gain +30% Damage, +20% Attack Speed, +15% Speed. Affects only you. Can never trigger in a solo run (there was never a partner slot).
- **Co-op angle (pillar 1):** Turns the worst moment (your partner is gone) into a defiant comeback window, feeding the "we barely made it" story. It needs a partner to have EXISTED, so it is worthless solo by construction. Reads vanilla death directly (a dead player is out for the run, ADR-016), so no revive runtime is required to ship it.
- **Tooltip string:** "While your partner is down and you are the last one standing: +30% Damage, +20% Attack Speed, +15% Speed."
- **Player Experience:** Emotion (actor): defiant, heroic desperation. Satisfaction: a big, immediately-felt power spike exactly when you need it. Readability: felt, not a screen effect; the partner-down state is already loud. Co-op moment: the 1-vs-the-world clutch after your partner falls, "I've got this, watch." Instant legibility: yes, the surviving player feels the surge.
- **Pillar Test:** [x] Readability [x] Seamlessness [x] Coordination [x] Simplicity [x] Story → **PASS.**
- **Acceptance:** [ ] Fires only when every partner is down and the holder is alive; [ ] never triggers solo (player count 1); [ ] holder-only; [ ] stacks per copy.

---
## Shared implementation notes (as built)
Same additive, per-tick, per-player pattern as Set 1. The three items are display-only `ItemData` markers; the CONDITIONAL buffs are driven by `CoopItemsSystem`, which now **sums every item's desired contribution per stat and reconciles each stat once** (so Buddy + Covering Fire + Kindred all landing on Damage stack correctly, instead of clobbering each other). Set 2's decisions are pure functions in `logic/coop_items_logic.gd` (headless-tested), keeping the "which stat" mapping in the runtime and the "how much, when" math testable without Brotato. All reads are guarded (missing partner / bad read yields "no buff", never a crash). Building the runtime wiring test surfaced and fixed a real boot bug (a `max()` int/float return-type mismatch that would have failed the script load); see ADR-019. Icons are placeholders until art lands. Provisional names (Covering Fire / Kindred / Last Stand) await Ian, tracked in [[REVIEW_QUEUE]].
