---
tags: [design, content, enemies, bosses, weapons]
type: spec
status: draft
---
# Content Spec — Co-op Enemies, Bosses, and Combo Weapons (Brief blocks)

**Status:** Co-op VERB logic IMPLEMENTED + headless-verified 2026-07-05 (session 10). Scenes (.tscn) + AI + projectiles + art are the gated shells. · **Phase:** 3 to 4 · **Owner:** Engineer

> [!note] The remaining [[Coop_Expansion_Brief]] content: 5 co-op enemies, 4 co-op bosses, 7 combo weapons. Each has its transport-agnostic co-op verb math built pure and tested (`logic/coop_encounters_logic.gd`, `logic/coop_weapons_logic.gd`; `test_logic.gd` = 189/189, +44 for these), following the proven [[Bulwark_Flanker]] / [[Clinger_Latcher]] / [[Weapon_Relay_Blaster]] pattern. What remains per unit is the `.tscn` scene (authorable as text, ADR-020), the AI/projectile behavior driven by these decisions, real art, and a crowd-legibility pass. Every verb references the second player, so none is meaningful solo (Pillar 1). Pillar Tests below are all PASS.

## Enemies (5)
### 22. Splitter Twins — `twins_stay_dead` / `twin_should_revive`
Two linked enemies revive each other unless BOTH die within ~1.5s. The focus-fire count-off: "three, two, one, both now." **Pillar:** coordination = timed shared kill; readability = a visible link between them; story = the botched-then-nailed double kill. **PASS.**

### 23. Warden — `warden_shielded`
Shields the pack in its aura; flank and kill it to expose them. Crack the shell together. **Pillar:** kill priority you both must agree on; the aura is a clear ring; the satisfying pop when the pack drops. **PASS.**

### 24. Grappler — `grapple_pull`
Drags one player directly away from the partner to break formation. The tug-of-war. **Pillar:** you fight to re-converge; the pull line is legible; the panic of being ripped apart mid-wave. **PASS.**

### 25. Siphon — `siphon_beam_blocked` / `siphon_drains`
Drains one player and heals itself; the partner must body-block the beam to cut it. "Body-block it!" **Pillar:** one is drained, the other must physically intervene; the beam is a bright line; the diving save. **PASS.**

### 26. Mirror — `mirror_takes_damage`
Reflects one player's shots; only the other angle kills it. The crossfire solve. **Pillar:** you must attack from complementary angles; a facing tell shows who is safe; the "swap sides!" aha. **PASS.**

## Bosses (4)
### 27. Gemini — `gemini_apply` / `gemini_defeated`
Two bodies, one shared HP bar, opposite ends of the arena. The synchronized burn: split up and pour it on both. **Pillar:** shared pool forces a two-front split; one bar reads clearly; the "meet in the middle" finish. **PASS.**

### 28. The Maw — `maw_state`
Swallows one player; the partner shoots them out before a timer. The rescue-or-lose at boss scale. **Pillar:** total dependence on the partner; a shrinking timer + a highlighted Maw; the clutch spit-out. **PASS.**

### 29. Metronome — `metronome_on_beat` / `metronome_cracked`
Armored except on a shared beat you must both strike together. The countdown you both feel. **Pillar:** literal timing coordination; an audiovisual beat telegraph; the shared "NOW." **PASS.**

### 30. The Tribunal — `tribunal_phase`
Three phases, each a different co-op verb (flank, simultaneous-crack, protect-the-carrier). The escalating gauntlet finale. **Pillar:** a medley of the game's co-op verbs; each phase re-telegraphs its verb; the run-defining boss story. **PASS.**

## Combo Weapons (7)
### 7. Chain Coil — `chain_coil_targets`
Arcs bonus lightning only to enemies the partner is also hitting. The synchronized fry. **PASS.**
### 8. Hook Whip — `hook_yank_dest`
Yanks an enemy into the partner's line of fire. "Pull, I'll pop it." **PASS.**
### 9. Shield Lantern — `lantern_shield_amount`
Instead of firing, projects a moving shield onto the partner. Walking cover. **PASS.**
### 10. Relay Mortar — `mortar_detonates` / `mortar_blast_radius`
You lob shells; the partner's shots detonate them midair (blast grows with air time). The timed airburst. **PASS.**
### 11. Harmony Blades — `harmony_desired`
Attack speed ramps the closer the partner fights beside you. The back-to-back blender. **PASS.**
### 12. Supply Drone — `drone_should_toss` / `drone_heal_amount`
Auto-tosses heal bursts to the partner on a cadence. The clutch resupply. **PASS.**
### 13. Pact Cannon — `pact_fire`
Huge damage that costs YOUR HP, refunded as partner lifesteal (150% of the HP spent). "I bleed, you heal." Solo it still bleeds and heals nobody (a bad solo pick, by design). **PASS.**

## Implementation notes
All 16 verbs are pure static functions with headless tests (the shared `point_segment` geometry powers Warden aura + Siphon LOS). Weapon buffs return logical-stat maps (Harmony's +Attack Speed) so they slot into the same reconcile pipeline as the items/characters. Remaining per unit: author the `.tscn` (node tree + collision + AnimationPlayer as text), wire the AI/projectile to the verb, register the data (`WeaponData` / `EnemyData` via the game's systems, GEEKED-proven for bosses), generate + wire real art, and a crowd-legibility pass. These are the scene/art/2p-gated steps. See [[Coop_Expansion_Brief]], [[Art_Prompt_Sheets]].
