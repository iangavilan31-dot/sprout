extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  MendLogic  (pure logic for the Medic's heal + shield)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free math behind the Medic archetype's Mend
# (02_Design/Archetypes/Medic_Healer.md): a steady heal to the partner in range,
# with over-heal (healing an already-full partner) converting to a small decaying
# shield, and the Medic's OWN heal intake reduced.
#
# Kept separate from the runtime so it references NO Brotato types and can be
# unit-tested headless (content/systems/test_logic.gd). The runtime (medic_mend.gd)
# reads real partner HP, applies the heal, and tracks the shield resource.
#
# Brotato heals in whole HP, so a fractional heal-per-second must accumulate
# across ticks until a whole point is available (accrue). Over-heal is routed
# only AFTER real missing HP is filled (route_heal), so a shield never masks a
# heal the partner actually needed.
# =============================================================================


# Accumulate a fractional heal rate into whole-HP heals. Returns the whole HP to
# apply THIS tick plus the leftover fractional carry to feed back next tick.
static func accrue(carry: float, rate_per_sec: float, delta: float) -> Dictionary:
	if rate_per_sec <= 0.0 or delta <= 0.0:
		return { "heal": 0, "carry": max(0.0, carry) }
	var pool = carry + rate_per_sec * delta
	var whole = int(floor(pool))
	return { "heal": whole, "carry": pool - float(whole) }


# Route a whole-HP heal: fill real missing HP first, convert any overflow to
# shield (capped). This is why over-healing a full partner is never wasted.
static func route_heal(heal: int, missing_hp: int, shield_cap: int) -> Dictionary:
	if heal <= 0:
		return { "healed": 0, "shield": 0 }
	var healed = int(min(heal, max(0, missing_hp)))
	var overflow = heal - healed
	var shield = overflow
	if shield_cap >= 0 and shield > shield_cap:
		shield = shield_cap
	return { "healed": healed, "shield": shield }


# The Medic's own heal intake, reduced by self_heal_pct (0..100). Floors so the
# reduction never rounds a small self-heal back up to its full value.
static func self_heal(heal: int, self_heal_pct: int) -> int:
	if heal <= 0 or self_heal_pct <= 0:
		return 0
	return int(floor(float(heal) * float(self_heal_pct) / 100.0))
