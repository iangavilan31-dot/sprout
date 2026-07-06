extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  CoopPaletteLogic  (pure logic, UX readability pass E)
# -----------------------------------------------------------------------------
# The per-player colors + co-op glyph roles for the UX pass (Coop_Expansion_Brief
# E). Readability is Pillar 1 in a crowded wave: the two players' effects,
# indicators, and prompts must stay legible and distinguishable, including for
# colorblind players, with MINIMAL on-screen text (Ian strongly prefers a shape +
# color over words). This file owns the pure data + math (colors, luminance,
# distinctness, which glyph a state uses) so it is headless-tested in
# content/systems/test_logic.gd; the HUD nodes consume it.
#
# Colors are derived from the Okabe-Ito colorblind-safe set, chosen so the
# 2-player center (P1 vs P2) is separated in BOTH hue and luminance, staying
# distinct under deuteranopia/protanopia/tritanopia AND in grayscale.
# =============================================================================

# Per-player colors, index 0..3 (the 2-player center is [0]=blue, [1]=amber).
const PLAYER_COLORS := [
	Color(0.00, 0.45, 0.70),  # P1 blue
	Color(0.90, 0.60, 0.00),  # P2 amber
	Color(0.00, 0.62, 0.45),  # P3 bluish green
	Color(0.80, 0.47, 0.65),  # P4 reddish purple
]

const NEUTRAL := Color(1, 1, 1)

# Co-op state -> glyph. Shapes, not words: a glyph tinted the player's color reads
# instantly in a crowd without a tooltip. (Unicode chosen for a text HUD; the real
# HUD may swap in sprite icons of the same silhouette.)
const GLYPHS := {
	"in_range": "◆",     # you and your partner are in buff range (clumped)
	"spread": "◇",       # spread out (the Covering Fire / Split Focus state)
	"speaking": "🔊",    # voice: this partner is talking
	"downed": "✚",       # downed, awaiting revive (hopeful cross, not a skull)
	"reviving": "◐",     # a revive channel is in progress
	"low_hp": "❢",       # partner is low (Guardian Instinct / Rally Banner cue)
	"totem": "✦",        # Beacon totem marker
}


static func player_color(index: int) -> Color:
	if index < 0:
		return NEUTRAL
	return PLAYER_COLORS[index % PLAYER_COLORS.size()]


static func glyph_for(state: String) -> String:
	return GLYPHS.get(state, "")


# Perceptual relative luminance (Rec. 709). Used to guarantee the players' colors
# differ in brightness, which is what keeps them apart in grayscale + for the
# hardest colorblind cases.
static func relative_luminance(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


# Are two colors distinguishable? True if they differ enough in luminance OR in a
# single channel (so a same-brightness hue pair still passes). Conservative
# thresholds picked to hold under common color-vision deficiencies.
static func distinct(a: Color, b: Color, min_lum := 0.12, min_channel := 0.25) -> bool:
	if abs(relative_luminance(a) - relative_luminance(b)) >= min_lum:
		return true
	var dr = abs(a.r - b.r)
	var dg = abs(a.g - b.g)
	var db = abs(a.b - b.b)
	return max(dr, max(dg, db)) >= min_channel


# Is a color readable against a background (contrast by luminance delta)? The HUD
# uses this to auto-pick an outline for a player glyph over the play field.
static func readable_on(fg: Color, bg: Color, min_lum := 0.20) -> bool:
	return abs(relative_luminance(fg) - relative_luminance(bg)) >= min_lum
