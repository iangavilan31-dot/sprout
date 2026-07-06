---
tags: [design, ux, readability]
type: spec
status: draft
---
# UX Spec — Co-op Readability + Legibility Pass (Brief E)

**Status:** Palette + glyph-role logic IMPLEMENTED + headless-verified 2026-07-05 (session 10). HUD surfaces consume it; visual polish is Ian's. · **Phase:** cross-cutting · **Owner:** Engineer

> [!note] The UX polish pass for the whole co-op expansion. Readability is Pillar 1: hundreds of enemies plus two players' effects must stay legible, and Ian strongly prefers **visual over text** (a title + one short tag at most). The pure data + math (colorblind-safe per-player colors, distinctness/contrast checks, which glyph a co-op state uses) is in `content/systems/logic/coop_palette_logic.gd` and tested (`test_logic.gd` +9, 198/198); the HUD nodes ([[Revive_Prompt]], [[Trading_UI]], [[Shared_Shop_Surface]], [[Combined_Build_Readout]], the voice speaking-glyph) consume it.

## Principles (from the brief)
1. **Per-player colorblind-safe colors.** The 2-player center is P1 blue / P2 amber, separated in BOTH hue and luminance, so they hold under deuteranopia/protanopia/tritanopia and in grayscale. Verified: `distinct()` and a luminance-delta assertion on the P1/P2 pair; all four players pairwise distinct.
2. **Glyphs, not paragraphs.** Every co-op state is a shape tinted the player's color: in-range ◆, spread ◇, speaking 🔊, downed ✚ (a hopeful cross, not a skull), reviving ◐, low-HP ❢, Beacon totem ✦. One glyph reads instantly in a crowd with no tooltip.
3. **A new co-op enemy/mechanic is legible the FIRST time.** Each new enemy (Warden aura ring, Siphon beam line, Grappler pull line, Mirror facing tell, Splitter Twins link) telegraphs its verb visually before it can kill you (Pillar 2: never die to something you could not parse).
4. **Clear, hopeful revive/downed prompts.** The downed glyph and revive channel read as "help is coming," not "game over"; the prompt is controller-first (DualSense).
5. **Duck-and-indicate for voice.** Game audio ducks slightly while a partner speaks, and the speaking glyph shows WHO, in their color, by their potato.
6. **Contrast on the field.** `readable_on()` auto-picks an outline so a player glyph stays visible over any background (never a color on itself).

## Pillar Test
- [x] Readability (the entire point) · [x] Seamlessness (Okabe-Ito reads first-party) · [x] Coordination (colors/glyphs identify who + what) · [x] Simplicity (a shape + a color) · [x] Story (you can SEE the save coming). → **PASS.**

## Build status
- **Done + verified headless:** `coop_palette_logic.gd` — per-player colors (wrap-safe, neutral fallback), glyph roles, relative luminance, `distinct()` (luminance OR channel delta), `readable_on()` contrast. `test_logic.gd` 198/198.
- **Gated (art/feel, Ian):** applying the palette + glyphs across the HUD nodes, the enemy telegraphs (rings/lines/tells), the DualSense prompt art, and the subjective legibility judgment in a real crowded wave. These are the visual-polish walls.

See [[Coop_Expansion_Brief]], [[UX_Readability_Standards]], [[Design_Pillars]], and [[Voice_Chat]] (the speaking glyph).
