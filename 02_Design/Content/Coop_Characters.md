---
tags: [design, content, characters]
type: spec
status: draft
---
# Character Spec — The 6 Co-op Characters (Brief "Characters" block)

**Status:** Signature LOGIC + data + partial runtime IMPLEMENTED + headless-verified 2026-07-05 (session 10). Registration authored (GEEKED-proven schema) but GATED behind `REGISTER_CHARACTERS` until first-boot + art. · **Phase:** 3 · **Owner:** Engineer

> [!note] The six characters of the [[Coop_Expansion_Brief]]. Each is a real `CharacterData` (stat-bias effects + a vanilla starter weapon + placeholder icon), authored in `content/registry.gd _build_characters` using the exact schema GEEKED shipped for this game. Registration is gated (`REGISTER_CHARACTERS := false`) per the project's "no half-characters before a 2p verify + art" rule; flip it at the first in-game boot once the schema + starter weapons load and art lands.
>
> Signature mechanics live in `content/systems/logic/coop_characters_logic.gd` (pure, headless-tested) with the Brotato-facing runtime in `content/systems/coop_characters.gd`:
> - **Wired + verified now (additive, position-only reads):** Vanguard, Beacon.
> - **Logic built + tested, runtime gated (combat / economy / heal / weapon-class hooks):** Chainbound, Quartermaster, Echo, Sentinel.
>
> Verified: `test_logic.gd` = **136/136** (incl. 27 character-logic cases), `test_runtime/` = **28/28** (incl. Vanguard corridor-scaling + Beacon ally-only totem). The signature is DORMANT until a player actually plays that character (`RunData.get_player_character(idx).my_id`), so the runtime is mounted harmlessly before registration.

Every signature is worthless solo (Design Pillar 1): each is guarded so a lone player gets nothing.

---
## 1. Beacon  ·  `sprout_char_beacon`  ·  WIRED
- **Signature:** Plants a stationary totem at its position on an 8s cooldown. Allies within 180px of the totem (never the Beacon) gain +20% Damage / +15% Attack Speed while they hold the corner. "Hold this corner, I'll melt them."
- **Stat bias:** +HP, +Range, +Engineering, -Damage (a team enabler, weak alone).
- **Co-op moment (pillar 3):** the anchored kill-zone your partner fights inside while you reposition it.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Runtime:** totem position tracked + re-placed on cooldown; buff reconciled onto in-range allies. Totem VISUAL is art/scene-gated.

## 2. Chainbound  ·  `sprout_char_chainbound`  ·  logic + gated runtime
- **Signature:** A chain links you to your partner; enemies crossing the chain line (within 26px of the segment, between you both) are shredded each tick. Swing the crowd like a jump rope.
- **Stat bias:** +Melee Damage, +HP, +Armor, -Speed (a tethered bruiser).
- **Co-op moment:** the two of you rotating to drag the chain through a pack.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** the geometry (`chainbound_hits`) is tested; the runtime dealing damage to on-chain enemies needs an enemy-damage hook + a chain VFX (art).

## 3. Quartermaster  ·  `sprout_char_quartermaster`  ·  logic + gated runtime
- **Signature:** Overflows materials, gifting 40% of what it harvests to the partner; weak attack. "I'll fund you, go nuts."
- **Stat bias:** +Harvesting, +Luck, -Damage (a bankroll, poor solo).
- **Co-op moment:** your partner's shop swelling on your dime.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** the split (`quartermaster_gift`) is tested; the runtime crediting the partner needs a material-gain hook.

## 4. Vanguard  ·  `sprout_char_vanguard`  ·  WIRED
- **Signature:** Stronger the more enemies stand in the corridor between you and your partner: +6% Damage per enemy (cap +30%). "Get behind me, I'll open a lane."
- **Stat bias:** +HP, +Armor, +Melee Damage, -Speed (a front-liner).
- **Co-op moment:** you plant yourself between your partner and the swarm and erupt.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Runtime:** reads `EntitySpawner.enemies` + the partner position; corridor count via the shared `in_segment_band` geometry; +Damage reconciled onto the Vanguard.

## 5. Echo  ·  `sprout_char_echo`  ·  logic + gated runtime
- **Signature:** Each wave mirrors the partner's strongest weapon class (+25% to that class). Mirrored twin builds.
- **Stat bias:** +Damage, +Attack Speed, +Luck (adaptable).
- **Co-op moment:** picking your build around what your partner is going to become.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** the dominant-class pick (`echo_dominant_class`) is tested; the runtime needs a confirmed WeaponData class read + a wave-start apply.

## 6. Sentinel  ·  `sprout_char_sentinel`  ·  logic + gated runtime
- **Signature:** Projects a decaying shield (max 10, bleeds 2/s) onto whoever is lowest, useless on itself. "You're covered, push."
- **Stat bias:** +HP, +Armor, +Regen, -Damage (a pure guardian).
- **Co-op moment:** your partner diving in knowing the shield always finds the one about to die.
- **Pillar Test:** [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**
- **Gate:** lowest-ally pick + decay (`sentinel_lowest_ally` / `sentinel_decay`) are tested; the runtime needs a shield-grant hook (the same flow Medic Mend's overheal-to-shield uses).

---
## Implementation notes (as built)
Pure signature logic in `logic/coop_characters_logic.gd`, sharing one `point_segment` / `in_segment_band` geometry helper (Chainbound + Vanguard). The runtime `coop_characters.gd` gathers each signature's desired buff per target then reconciles each target once (same summing-then-reconcile invariant as `CoopItemsSystem`, so a Vanguard self-buff and a Beacon totem buff never clobber). All vanilla reads are guarded/fail-soft. Character registration mirrors GEEKED's shipped `_register_character` (CharacterData + stat-bias effects + starter weapon + `_generate_hashes` + `ProgressData.characters_unlocked`); it is per-character-guarded and re-init-safe, but held behind `REGISTER_CHARACTERS` until first boot. Icons are vanilla placeholders; real portraits/sprites are the art pass. Provisional names await Ian ([[REVIEW_QUEUE]]). See [[Coop_Expansion_Brief]].
