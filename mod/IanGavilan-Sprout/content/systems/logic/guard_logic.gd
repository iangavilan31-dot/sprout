extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  GuardLogic  (pure logic for the Anchor's damage-redirect)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free math behind the Anchor archetype's Guard
# (02_Design/Archetypes/Anchor_Tank.md). While a partner is in range, a SHARE of
# the damage the partner WOULD take is redirected onto the Anchor instead, capped
# per hit so a single big hit cannot instantly delete the Anchor.
#
# Kept separate from the runtime so it references NO Brotato types and can be
# unit-tested headless (content/systems/test_logic.gd). The runtime
# (anchor_guard.gd) supplies the real incoming-damage value and applies the split
# via the partner's damage-taken script extension.
#
# Invariant this file guarantees: redirected + remaining == damage, ALWAYS. The
# Guard splits a hit, it never creates or destroys damage.
# =============================================================================


# Split one incoming hit between the Anchor (redirected) and the partner
# (remaining). Floor the redirect so a chip hit is never rounded UP onto the
# Anchor; clamp to the per-hit cap so the Anchor is a wall, not a delete button.
static func split_hit(damage: int, share_pct: int, cap_per_hit: int) -> Dictionary:
	if damage <= 0 or share_pct <= 0:
		return { "redirected": 0, "remaining": max(0, damage) }
	var redirected = int(floor(float(damage) * float(share_pct) / 100.0))
	if cap_per_hit >= 0 and redirected > cap_per_hit:
		redirected = cap_per_hit
	if redirected < 0:
		redirected = 0
	if redirected > damage:
		redirected = damage
	return { "redirected": redirected, "remaining": damage - redirected }
