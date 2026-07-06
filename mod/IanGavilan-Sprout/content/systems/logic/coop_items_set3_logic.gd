extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  CoopItemsSet3Logic  (pure logic, Co-op Items Set 3)
# -----------------------------------------------------------------------------
# The transport-agnostic, Brotato-free decision core for the third set of co-op
# items (Coop_Expansion_Brief features 14 to 21). Same contract as Set 1/2: the
# items are data markers whose buffs are CONDITIONAL, so the runtime ticks vanilla
# co-op state and applies/removes vanilla temp stats. This file owns ONLY the pure
# "given this co-op state, what is desired?" math, so it runs headless
# (content/systems/test_logic.gd) with no RunData / Keys / TempStats.
#
# TWO CLASSES of item here (mirrors Set 1/2 and the Backlog "additive vs gated"
# split):
#   * TICK-READABLE (additive, buildable + wired now): produce a logical-stat buff
#     dict each tick, merged into CoopItemsSystem's per-stat reconcile.
#       14. Split Focus  (self) : you and partner on DIFFERENT targets -> +Damage
#       17. Twin Engines (self) : +Engineering scaled by partner turret count
#       19. Tag Team     (self) : a path-cross grants BOTH a short Speed burst
#       21. Rally Banner (CROSS): while YOU are low, your PARTNER gets +Damage
#   * EVENT-DRIVEN (combat-flow interception; logic built now, runtime gated per
#     the CLAUDE.md "intercept vanilla combat flow" rule): the pure math is here
#     and tested; the Brotato-facing hook is a guarded, dormant shell.
#       15. Overwatch        : +damage vs an enemy that is attacking your partner
#       16. Sympathetic Crit : your crits stack decaying +Crit Chance on partner
#       18. Second Heart     : once/run, survive a lethal hit if partner is alive
#       20. Shared Reserves  : partner overheal spills to you as shield
#
# Every co-op item must be WORTHLESS without a partner (Design Pillar 1 / Set 1
# rule): each function takes an explicit partner guard and returns an empty/no-op
# result when it is false. All magnitudes scale per `copies` (Brotato items stack).
# =============================================================================

# --- tuning (TUNE; tests assert the LOGIC, not the balance) -------------------
# 14. Split Focus
const SPLIT_FOCUS_DMG_PCT := 18       # +Damage while you and partner hit different targets

# 17. Twin Engines
const TWIN_ENGINES_PER_TURRET := 4    # +Engineering per partner turret/structure
const TWIN_ENGINES_TURRET_CAP := 6    # counts at most this many partner turrets

# 19. Tag Team
const TAG_TEAM_SPEED_PCT := 25        # +Speed burst on a path-cross
const TAG_TEAM_CROSS_PX := 44.0       # "crossing paths": closer than this triggers a cross
const TAG_TEAM_REARM_PX := 140.0      # must separate past this before another cross can fire
const TAG_TEAM_BURST_SEC := 2.0       # burst duration after a cross

# 21. Rally Banner
const RALLY_BANNER_DMG_PCT := 25      # +Damage granted to the PARTNER while you are low
const RALLY_BANNER_HP_THRESHOLD := 0.30

# 15. Overwatch
const OVERWATCH_DMG_PCT := 35         # +% damage vs an enemy attacking your partner

# 16. Sympathetic Crit
const SYMPATHETIC_CRIT_PER_STACK := 3   # +Crit Chance per stack granted to the partner
const SYMPATHETIC_CRIT_MAX_STACKS := 5  # cap (5 * 3 = +15% Crit Chance)
const SYMPATHETIC_CRIT_DECAY_SEC := 4.0 # a stack falls off this long after the last crit

# 20. Shared Reserves
const SHARED_RESERVES_SHIELD_CAP := 15  # most shield you can be holding from partner overheal


# --- 14. Split Focus (tick-readable, self) ------------------------------------
# +Damage while you and your partner are engaging DIFFERENT targets (spreading the
# aggro instead of doubling up). `targets_differ` is decided by the runtime from
# each player's nearest enemy; solo -> no living partner -> {} (dead pick).
static func split_focus_desired(has_living_partner: bool, targets_differ: bool, copies: int) -> Dictionary:
	if copies <= 0 or not has_living_partner or not targets_differ:
		return {}
	return { "damage": SPLIT_FOCUS_DMG_PCT * copies }


# --- 17. Twin Engines (tick-readable, self) -----------------------------------
# +Engineering scaled by how many turrets/structures your PARTNER is fielding, so
# an engineering build is rewarded for a partner who commits to turrets. Capped so
# a turret-spam partner cannot run it away. Solo -> no partner turrets -> {}.
static func twin_engines_desired(has_living_partner: bool, partner_turret_count: int, copies: int) -> Dictionary:
	if copies <= 0 or not has_living_partner or partner_turret_count <= 0:
		return {}
	var counted = int(min(partner_turret_count, TWIN_ENGINES_TURRET_CAP))
	return { "engineering": TWIN_ENGINES_PER_TURRET * counted * copies }


# --- 19. Tag Team (tick-readable, self, stateful edge) ------------------------
# A "high-five dash": when you and your partner cross paths (pass within CROSS_PX)
# both get a short Speed burst. Edge-triggered with hysteresis so a burst fires on
# the CROSS, not continuously while adjacent, and re-arms only after you separate.
#
# `armed`   : may a new cross fire? (false right after one, until you re-separate)
# Returns the NEXT edge state so the runtime stays stateless about the rule:
#   { "fire": bool, "armed": bool }
static func tag_team_edge(dist: float, armed: bool) -> Dictionary:
	var fire := false
	var next_armed := armed
	if armed and dist <= TAG_TEAM_CROSS_PX:
		fire = true
		next_armed = false
	elif not armed and dist >= TAG_TEAM_REARM_PX:
		next_armed = true
	return { "fire": fire, "armed": next_armed }


# The burst's self-buff while it is active (runtime keeps the timer; this keeps the
# magnitude in one place). copies stack the burst.
static func tag_team_desired(burst_active: bool, copies: int) -> Dictionary:
	if copies <= 0 or not burst_active:
		return {}
	return { "speed": TAG_TEAM_SPEED_PCT * copies }


# --- 21. Rally Banner (tick-readable, CROSS-player) ---------------------------
# "I'm the bait, you're the DPS": while YOU are below the HP threshold, your
# PARTNER (not you) gets +Damage. The runtime applies this to the partner index.
# Solo -> no partner to receive it -> {} (dead pick). self_hp_frac in [0,1].
static func rally_banner_partner_grant(has_living_partner: bool, self_hp_frac: float, copies: int) -> Dictionary:
	if copies <= 0 or not has_living_partner:
		return {}
	if self_hp_frac >= RALLY_BANNER_HP_THRESHOLD:
		return {}
	return { "damage": RALLY_BANNER_DMG_PCT * copies }


# --- 15. Overwatch (event-driven; runtime gated) ------------------------------
# Bonus MULTIPLIER (as a percent added to 100) applied to a hit when its target is
# an enemy currently attacking/targeting your partner. Returns 0 when it does not
# apply, so the caller does `dmg * (100 + bonus) / 100`. Solo -> no partner -> 0.
static func overwatch_bonus_pct(has_living_partner: bool, target_is_attacking_partner: bool, copies: int) -> int:
	if copies <= 0 or not has_living_partner or not target_is_attacking_partner:
		return 0
	return OVERWATCH_DMG_PCT * copies


# --- 16. Sympathetic Crit (event-driven; runtime gated) -----------------------
# Your crit adds one stack of +Crit Chance onto your PARTNER, up to a cap; stacks
# decay after SYMPATHETIC_CRIT_DECAY_SEC without a refresh. These two pure helpers
# let the runtime stay a thin driver.
static func sympathetic_add_stack(current_stacks: int, copies: int) -> int:
	if copies <= 0:
		return current_stacks
	return int(min(current_stacks + 1, SYMPATHETIC_CRIT_MAX_STACKS))


# The +Crit Chance the partner should currently hold for `stacks` (0 clears it).
static func sympathetic_crit_bonus(stacks: int) -> int:
	return int(max(stacks, 0)) * SYMPATHETIC_CRIT_PER_STACK


# --- 18. Second Heart (event-driven; runtime gated) ---------------------------
# Once per run, a hit that would kill you is survived (left at 1 HP) if a partner
# is still alive. Pure gate: is this the moment the charge is spent?
static func second_heart_should_save(is_lethal: bool, partner_alive: bool, charge_used: bool, copies: int) -> bool:
	return copies > 0 and is_lethal and partner_alive and not charge_used


# --- 20. Shared Reserves (event-driven; runtime gated) ------------------------
# Your partner's OVERHEAL (heal beyond their missing HP) spills to YOU as shield,
# up to a running cap. Returns how much NEW shield you gain from this heal event.
#   heal_amount     : the heal the partner just received
#   partner_missing : partner HP missing before the heal (overheal = heal - missing)
#   my_current_shield : shield you already hold from this source
static func shared_reserves_spill(heal_amount: int, partner_missing: int, my_current_shield: int, copies: int) -> int:
	if copies <= 0 or heal_amount <= 0:
		return 0
	var overheal = heal_amount - int(max(partner_missing, 0))
	if overheal <= 0:
		return 0
	var room = (SHARED_RESERVES_SHIELD_CAP * copies) - int(max(my_current_shield, 0))
	if room <= 0:
		return 0
	return int(min(overheal, room))
