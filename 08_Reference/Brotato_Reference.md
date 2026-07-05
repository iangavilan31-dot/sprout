---
tags: [reference]
type: reference
status: living
---
# Brotato Reference (facts we build on)

A cheat-sheet of vanilla facts, read from the real decompiled source at `../brotato-shop-advisor/decomp/Brotato` (game v1.1.15.4, Godot 3.5). Every value below cites its source file. Only items marked **VISUAL TODO** still need a human to open a PNG/scene and sample.

> [!note] This replaces the old "measure, do not guess" TODO list. The numbers here are read from source, not guessed. When you touch a value, keep the citation.

## Co-op facts (confirmed from `singletons/coop_service.gd`)
- **Native local co-op exists in vanilla.** `CoopService` handles device-based join, up to **4 players** (`get_max_players()` returns 4; 2 on Nintendo). We build on this, we do not reinvent it.
- **Per-player colors** (`player_colors`): P1 `#a1fced`, P2 `#f2ad87`, P3 `#a9fca1`, P4 `#fcf08f`. CoopService boosts saturation (+0.5) for borders/styleboxes via `get_player_color(index, value)`. Use these exact colors for all per-player UI so we match vanilla. See [[UX_Readability_Standards]].
- **Shared economy:** materials and XP are shared. `additional_enemies_per_coop_player`, `additional_enemy_health_per_coop_player`, `additional_enemy_damage_per_coop_player` scale the wave per extra player; `ADDITIONAL_MATERIALS_FACTOR = 0.8` and `get_additional_materials_per_coop_player()` compensate the economy. Do not build a parallel purse.
- **Per-player state access:** `RunData.get_player_count()`, `RunData.get_player_effects(player_index)`, `RunData.get_player_weapons_ref(player_index)`. Everything is already keyed by `player_index`. This is the ground truth for our "never assume player 0" rule: it is how the game itself works.

### Implication for the netcode gate
Because vanilla co-op already gives us per-player state, a shared run, a shared shop, and enemy/economy scaling, the online task (GATE 0) is **"network the inputs and reconcile state on top of vanilla co-op,"** not "build co-op from scratch." The shared-screen KILL fallback is essentially free (it is vanilla). This materially lowers the GATE 0 risk. See ADR-015 in [[DECISIONS]].

## Movement constants (confirmed from `entities/units`)
- **Base player speed = 450** (px/s). Source: `entities/units/player/player_stats.tres:9` (`speed = 450`).
- Velocity model (`unit/unit.gd`): `get_move_input() = _current_movement.normalized() * get_move_speed()`, and `get_move_speed() = max(0, current_stats.speed + bonus_speed + decaying_bonus_speed)`. So **speed is a pixels/second magnitude applied directly to a normalized input vector** (no acceleration ramp; effectively instant to max in vanilla).
- **Speed stat is a percent:** `player.gd:352` -> `max_stats.speed = stats.speed * (1 + speed_stat% / 100)`.
- **Knockback:** `knockback_vector.linear_interpolate(Vector2.ZERO, 0.1)` per physics frame (10%/frame decay), scaled by `(100 - knockback_resistance*100)` (`unit.gd:230-238`).
- This ratifies [[Movement_And_Feel]]: for online prediction, the own-potato sim is `pos += dir.normalized() * 450_scaled * delta` with instant response, so client-side prediction is straightforward (no acceleration state to reconcile).

## The 14 vanilla stats (confirmed from `singletons/keys.gd`)
Effect `key` strings are `stat_<name>`: `max_hp`, `hp_regeneration`, `life_steal`, `damage` (base, split into) `melee_damage` / `ranged_damage` / `elemental_damage`, `attack_speed`, `crit_chance`, `engineering`, `range`, `armor`, `dodge`, `speed`, `luck`, `harvesting`. Level-up biases use `custom_key = "stats_on_level_up"` (see any character in the mined `data/characters.json`).

## Content model + registration (confirmed from `singletons/item_service.gd`)
- **Items:** `ItemService.add_mod_item(item: ItemParentData)` appends to `ItemService.items` and registers `item.my_id_hash` in `ProgressData.items_unlocked` if `unlocked_by_default`. This is the native mod hook. `remove_mod_item()` reverses it.
- **Weapons / characters / enemies:** push the built `Resource` onto `ItemService.weapons` / `ItemService.characters` / `ItemService.entities` respectively, and register the unlock hash in the matching `ProgressData.*_unlocked` array. `init_unlocked_pool()` rebuilds the tiered shop pools from unlocked content, so register before it runs (or call it after).
- **Content array fields on ItemService:** `items, weapons, characters, consumables, upgrades, sets, effects, stats, elites, bosses, entities, difficulties, icons, backgrounds`.
- **Mined vanilla counts** (`data/_summary.json`): 50 characters, 197 items, 63 weapons, 15 sets. Scope calibration: our whole expansion is a small, curated addition next to these.

## Resource schemas (confirmed; class files under `items/global`, `items/characters`, `entities/units/enemies`)
- **`ItemParentData`** (base): `my_id`, `name`, `icon` (Texture), `tier` (enum), `value` (price), `effects` (Array of `Effect`), `tracking_text`, `unlocked_by_default`, `can_be_looted`, `is_lockable`, `is_cursed`, `curse_factor`. `my_id_hash` auto-generated via `Keys.generate_hash(my_id)`.
- **`ItemData`** (extends ItemParentData): `+ max_nb` (-1 = unlimited), `item_appearances`, `tags` (Array String), `replaced_by`.
- **`WeaponData`** (extends ItemParentData): `weapon_id`, `type` (MELEE/RANGED), `sets` (Array), `scene` (PackedScene, **needs the editor**), `stats` (WeaponStats), `upgrades_into`, `add_to_chars_as_starting`.
- **`CharacterData`** (extends ItemData): `wanted_tags`, `banned_item_groups`, `banned_items`, `banned_upgrades`, `starting_weapons` (Array Resource), `starting_items` (Array Resource).
- **`EnemyData`**: `my_id`, `zone_id`, `scene` (PackedScene, **needs the editor**).

## Effect model (confirmed from `items/global/effect.gd`)
- An item's behavior is its `effects` array. A **stat-granting effect is pure data**: an `Effect` with `key = "stat_max_hp"`, `value = 5`, `storage_method = SUM`. `apply(player_index)` does `RunData.get_player_effects(player_index)[key_hash] += value` then `Utils.reset_stat_cache(player_index)`. `unapply()` reverses it.
- `storage_method`: `SUM` (default numeric), `KEY_VALUE`, `REPLACE`, `APPEND_KEY`, `APPEND_KEY_VALUE`.
- **Custom behavior = subclass `Effect`** (override `static func get_id()` to a unique string, `apply`/`unapply`, `get_text`). For runtime hooks (on hit, on wave start, on kill) Brotato uses `effect_behaviors/` (`player_effect_behavior.gd`, `unit_effect_behavior.gd`) and `EffectBehaviorService`.
- **Reuse before writing:** ~40 concrete effect classes exist under `effects/items` and `effects/weapons` (e.g. `linear_scaling_effect`, `percent_damage_effect`, `convert_stat_effect`, `weapon_type_bonus_effect`, `projectile_effect`, `structure_effect`, `pet_effect`, `burn_chance_effect`, `temp_stats_per_interval_effect`). Check these before authoring a new effect.

## Tiers + colors (confirmed from `singletons/item_service.gd`)
- `Tier` enum: `COMMON, UNCOMMON, RARE, LEGENDARY, DANGER_4, DANGER_5, NIGHTMARE`.
- Tier colors: COMMON/`DANGER_0` `#e6e6e6`, UNCOMMON `#5abeff`, RARE `#ad5aff`, LEGENDARY `#ff3b3b`, DANGER_4 `#ff773b`, DANGER_5 `#d0c142`. (Dark variants exist for panels.)

## Writing / stat-line grammar (confirmed from `effect.gd`, `item_parent_data.gd`)
- Effects render through `Text.text(key_text, args, signs)`; sign drives color (positive/negative/neutral). Tooltip lines join with `\n`.
- Tracking/secondary lines: `[color=#<SECONDARY_FONT_COLOR>]...[/color]`, numbers via `Text.get_formatted_number(n)`.
- Inline stat icons: `[img=WxW]<path>[/img]` where `W = 20 * ProgressData.settings.font_size` (`item_parent_data.gd:172`).
- Match this grammar exactly so our tooltips are indistinguishable from vanilla. See [[Writing_Tone_Guide]].

## Still visual-only (open a PNG/scene to sample; genuinely game/asset-gated)
- **VISUAL TODO** exact native item/weapon icon pixel dimensions (icons are small pixel-art Textures; inline display is 20px * font_size). Open any `items/all/<item>/icon.png`.
- **VISUAL TODO** enemy sprite dimensions per class, outline weight, shading-ramp depth, and idle/attack/death frame counts. Open the enemy `.tscn` + spritesheets under `entities/units/enemies/`.
- **VISUAL TODO** a real vanilla palette swatch file (sample the PNGs). The per-player and tier colors above are exact; the art palette still needs sampling for [[Art_Style_Guide]].

## Useful sources
- The decompile itself (authoritative): `../brotato-shop-advisor/decomp/Brotato`.
- Mined, machine-readable vanilla data: `../brotato-shop-advisor/mods-unpacked/Gavilan-ShopAdvisor/data/*.json` (characters, items, weapons, sets).
- Brotato Wiki + BrotatoMods GitHub + ModLoader wiki for community context.
