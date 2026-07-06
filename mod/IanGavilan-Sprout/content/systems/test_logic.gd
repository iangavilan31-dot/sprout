extends SceneTree

# =============================================================================
# IanGavilan-Sprout  ·  archetype pure-logic test runner
# -----------------------------------------------------------------------------
# Headless unit tests for the transport-agnostic, Brotato-free archetype logic
# under content/systems/logic/. NO RunData, NO Keys, NO TempStats, NO window:
# pure math, so this runs anywhere Godot 3.5/3.6 exists. Same contract as
# net/test_net.gd (extends SceneTree, exit code == number of failed assertions).
#
# RUN (from a project where these files sit at res://... , or the mod's unpacked
# dir; both candidate bases are tried):
#     godot --path <project> --no-window -s res://content/systems/test_logic.gd
# (Godot 3.5 uses --no-window; --headless is the 4.x spelling.)
# Exit code == number of failed assertions (0 = all green).
# VERIFIED: 79/79 pass in Godot 3.6.stable (2026-07-05). Covers link / guard /
# mend / synergy / revive / bulwark / clinger / coop-items (Set 2) pure logic.
#
# These tests are also the written self-review: each case states the hand-traced
# expected value, so the reconcile hand-off logic is reviewable by reasoning.
# =============================================================================

var _pass := 0
var _fail := 0


func _init() -> void:
	var L = _load_logic("link_logic.gd")
	var G = _load_logic("guard_logic.gd")
	var M = _load_logic("mend_logic.gd")
	var S = _load_logic("synergy_logic.gd")
	var R = _load_logic("revive_logic.gd")
	var B = _load_logic("bulwark_logic.gd")
	var C = _load_logic("clinger_logic.gd")
	var CI = _load_logic("coop_items_logic.gd")
	var CI3 = _load_logic("coop_items_set3_logic.gd")
	var CC = _load_logic("coop_characters_logic.gd")
	var SE = _load_logic("shared_economy_logic.gd")
	var EN = _load_logic("coop_encounters_logic.gd")
	var WP = _load_logic("coop_weapons_logic.gd")
	var PAL = _load_logic("coop_palette_logic.gd")

	if L == null:
		push_error("[test_logic] could not load link_logic.gd; run from a project with the mod's logic/ dir")
		quit(1)
		return

	_test_link_share(L)
	_test_link_plan(L)
	if G != null:
		_test_guard(G)
	if M != null:
		_test_mend(M)
	if S != null:
		_test_synergy(S)
	if R != null:
		_test_revive(R)
	if B != null:
		_test_bulwark(B)
	if C != null:
		_test_clinger(C)
	if CI != null:
		_test_coop_items(CI)
	if CI3 != null:
		_test_coop_items_set3(CI3)
	if CC != null:
		_test_coop_characters(CC)
	if SE != null:
		_test_shared_economy(SE)
	if EN != null:
		_test_encounters(EN)
	if WP != null:
		_test_weapons(WP)
	if PAL != null:
		_test_palette(PAL)

	print("\n[test_logic] %d passed, %d failed" % [_pass, _fail])
	quit(_fail)


# --- LinkLogic.share_amount ---------------------------------------------------
func _test_link_share(L) -> void:
	# 50% of 40 -> 20
	_expect(L.share_amount(40.0, 50) == 20, "share 50%% of 40 -> 20")
	# floor: 50% of 45 -> 22 (not 22.5)
	_expect(L.share_amount(45.0, 50) == 22, "share floors 22.5 -> 22")
	# a debuffed/negative source transfers nothing (never saps the partner)
	_expect(L.share_amount(-30.0, 50) == 0, "negative source -> 0 (no sap)")
	# zero share pct -> 0
	_expect(L.share_amount(100.0, 0) == 0, "0%% share -> 0")


# --- LinkLogic.plan_transfer (the idempotent reconcile / hand-off) ------------
func _test_link_plan(L) -> void:
	# First link: nobody -> partner 1 gets full values.
	var ops1 = L.plan_transfer(-1, {}, 1, { "dmg": 20, "as": 15 })
	_expect(_total_for(ops1, 1) == 35, "first link applies full 20+15 to partner 1")
	_expect(ops1.size() == 2, "first link emits exactly 2 add ops")

	# Steady same-partner delta: dmg rose 20->24, as unchanged -> one +4 op only.
	var ops2 = L.plan_transfer(1, { "dmg": 20, "as": 15 }, 1, { "dmg": 24, "as": 15 })
	_expect(ops2.size() == 1, "unchanged channel emits no op")
	_expect(ops2[0]["delta"] == 4 and ops2[0]["channel"] == "dmg", "only the changed channel moves (+4 dmg)")

	# Partner hand-off (3-4p: nearest ally switches 1 -> 2). Old fully released,
	# new fully applied, release ordered before apply.
	var ops3 = L.plan_transfer(1, { "dmg": 20, "as": 15 }, 2, { "dmg": 18, "as": 12 })
	_expect(_signed_total_for(ops3, 1) == -35, "hand-off fully releases old partner 1 (-35)")
	_expect(_signed_total_for(ops3, 2) == 30, "hand-off fully applies new partner 2 (+30)")
	_expect(_release_precedes_apply(ops3, 1, 2), "release of old partner precedes apply to new")

	# Link drops (Conduit downed / partner out of range): fully release, apply none.
	var ops4 = L.plan_transfer(2, { "dmg": 18, "as": 12 }, -1, {})
	_expect(_signed_total_for(ops4, 2) == -30, "link drop fully releases partner 2 (-30)")
	_expect(_only_touches(ops4, 2), "link drop touches only the ex-partner")

	# Idempotent steady state: no change -> no ops.
	var ops5 = L.plan_transfer(1, { "dmg": 20, "as": 15 }, 1, { "dmg": 20, "as": 15 })
	_expect(ops5.size() == 0, "steady state emits zero ops (idempotent)")


# --- GuardLogic (Anchor damage-redirect) --------------------------------------
func _test_guard(G) -> void:
	# 30% of a 20-dmg hit -> anchor eats 6, partner takes 14.
	var r = G.split_hit(20, 30, 100)
	_expect(r["redirected"] == 6 and r["remaining"] == 14, "guard 30%% of 20 -> 6 eaten / 14 taken")
	# Per-hit cap: 30% of 100 = 30, capped to 10 -> anchor eats 10, partner takes 90.
	var r2 = G.split_hit(100, 30, 10)
	_expect(r2["redirected"] == 10 and r2["remaining"] == 90, "guard cap limits redirect to 10")
	# A hit of 1 with 30% rounds to 0 redirect (never round a chip hit up onto the anchor).
	var r3 = G.split_hit(1, 30, 100)
	_expect(r3["redirected"] == 0 and r3["remaining"] == 1, "tiny hit floors redirect to 0")
	# Conservation: redirected + remaining always equals the original hit.
	_expect(r["redirected"] + r["remaining"] == 20, "guard conserves total damage")


# --- MendLogic (Medic heal-over-time + overheal-to-shield) --------------------
func _test_mend(M) -> void:
	# Accumulate a fractional rate until a whole HP is available: 2.5 hp/s over
	# 0.15s ticks -> 0 until enough accrues, then 1s -> ~2 whole hp.
	var acc = M.accrue(0.0, 2.5, 0.15)
	_expect(acc["heal"] == 0 and acc["carry"] > 0.0, "sub-1hp accrual carries, heals 0")
	var acc2 = M.accrue(0.0, 2.5, 1.0)
	_expect(acc2["heal"] == 2 and _approx(acc2["carry"], 0.5), "1s at 2.5/s -> heal 2, carry .5")
	# Overheal-to-shield: partner at full (missing 0), heal 5 -> 0 healed, 5 to shield.
	var ov = M.route_heal(5, 0, 10)
	_expect(ov["healed"] == 0 and ov["shield"] == 5, "full-HP partner routes all heal to shield")
	# Partial: missing 3, heal 5 -> 3 heal, 2 shield.
	var ov2 = M.route_heal(5, 3, 8)
	_expect(ov2["healed"] == 3 and ov2["shield"] == 2, "partial heal fills HP then shields the rest")
	# Self-heal reduction: 10 heal at 50% self-mult -> 5.
	_expect(M.self_heal(10, 50) == 5, "self-heal reduced 50%% -> 5")


# --- SynergyLogic (Shared Progression) ----------------------------------------
func _test_synergy(S) -> void:
	var conduit = { "archetype": "conduit", "damage": 5 }
	var as_carry = { "archetype": "", "attack_speed": 70, "damage": 80 }
	var glass_cannon = { "archetype": "", "damage": 90, "max_hp": 2 }
	var anchor = { "archetype": "anchor", "damage": 5, "max_hp": 60 }
	var medic = { "archetype": "medic", "damage": 3 }

	# Conduit + attack-speed carry -> Feed the Muzzle (directional, self=conduit).
	var d1 = S.directional_synergies(conduit, as_carry)
	_expect(_has_id(d1, "feed_the_muzzle"), "conduit + AS carry -> Feed the Muzzle")
	# Reverse direction (carry as 'self') yields nothing (carry is not an archetype).
	_expect(S.directional_synergies(as_carry, conduit).size() == 0, "carry->conduit direction is empty")

	# Anchor + glass cannon -> Human Shield (needs BOTH high dmg AND low max_hp).
	var d2 = S.directional_synergies(anchor, glass_cannon)
	_expect(_has_id(d2, "human_shield"), "anchor + glass cannon -> Human Shield")
	# A tanky high-damage partner is NOT glass -> no Human Shield.
	_expect(not _has_id(S.directional_synergies(anchor, { "damage": 90, "max_hp": 40 }), "human_shield"), "high-HP carry is not glass (no Human Shield)")

	# Medic + damage carry -> Field Medic.
	_expect(_has_id(S.directional_synergies(medic, glass_cannon), "field_medic"), "medic + carry -> Field Medic")

	# evaluate_pair dedups and is order-independent for the pair result.
	var pair = S.evaluate_pair(conduit, as_carry)
	_expect(_has_id(pair["synergies"], "feed_the_muzzle"), "evaluate_pair surfaces the synergy either order")

	# Team warning: two low-damage kits -> No Kill Button (symmetric).
	var warn = S.team_warnings(conduit, medic)
	_expect(_has_id(warn, "no_kill_button"), "conduit + medic (no carry) -> No Kill Button warning")
	# A pair WITH a carry does not warn.
	_expect(S.team_warnings(conduit, as_carry).size() == 0, "a pair with a carry raises no warning")


# --- ReviveLogic (Revive loop state machine) ----------------------------------
func _test_revive(R) -> void:
	# Wave-band tuning (spec table).
	_expect(R.bleed_out_for_wave(3) == 20.0 and R.bleed_out_for_wave(8) == 15.0 and R.bleed_out_for_wave(15) == 10.0, "bleed-out bands 20/15/10")
	_expect(R.channel_time_for_wave(3) == 2.0 and R.channel_time_for_wave(8) == 2.5 and R.channel_time_for_wave(15) == 3.0, "channel bands 2.0/2.5/3.0")
	# Return HP: 40% of max, floored, min 1.
	_expect(R.return_hp(100) == 40, "revive returns 40%% of 100 -> 40")
	_expect(R.return_hp(1) == 1, "revive returns at least 1 HP")

	# Reviver in range completes the channel -> ALIVE + revived.
	var t1 = R.tick_downed(18.0, 1.8, 0.3, true, 2.0)
	_expect(t1["revived"] and t1["state"] == R.ALIVE, "channel completes -> ALIVE + revived")

	# No reviver, bleed-out expires -> DEAD_THIS_WAVE.
	var t2 = R.tick_downed(0.1, 0.0, 0.2, false, 2.0)
	_expect(t2["dead_this_wave"] and t2["state"] == R.DEAD_THIS_WAVE, "bleed-out expiry -> DEAD_THIS_WAVE")

	# Reviver out of range: channel PAUSES (does not decay), state DOWNED.
	var t3 = R.tick_downed(10.0, 1.0, 0.5, false, 2.0)
	_expect(_approx(t3["channel_progress"], 1.0) and t3["state"] == R.DOWNED, "out of range pauses channel, stays DOWNED")

	# Reviver in range but not yet done -> REVIVING (bleed still ticking = a race).
	var t4 = R.tick_downed(10.0, 0.5, 0.3, true, 2.0)
	_expect(t4["state"] == R.REVIVING and t4["bleed_remaining"] < 10.0, "in range mid-channel -> REVIVING, bleed still ticks")

	# Race won on the wire: channel lands the same tick bleed-out would hit 0 -> revive wins.
	var t5 = R.tick_downed(0.1, 1.9, 0.2, true, 2.0)
	_expect(t5["revived"] and not t5["dead_this_wave"], "revive completion beats simultaneous bleed-out")

	# Party wipe: no ALIVE player.
	_expect(R.is_party_wipe([R.DOWNED, R.DEAD_THIS_WAVE]), "all-down -> party wipe")
	_expect(not R.is_party_wipe([R.ALIVE, R.DOWNED]), "one alive -> not a wipe")
	_expect(not R.has_live_player([R.REVIVING, R.DOWNED]), "a REVIVING player is not a live player")

	# Wave-end soft catch-up.
	_expect(R.wave_end_state(R.DEAD_THIS_WAVE) == R.ALIVE, "wave end auto-revives DEAD_THIS_WAVE")
	_expect(R.wave_end_state(R.DOWNED) == R.DOWNED, "wave end leaves other states unchanged")


# --- BulwarkLogic (co-op enemy pincer verb) -----------------------------------
func _test_bulwark(B) -> void:
	# Nearest facing target, deterministic tie-break to lowest index.
	_expect(B.nearest_index(Vector2.ZERO, { 1: Vector2(10, 0), 2: Vector2(3, 0) }) == 2, "faces the nearest potato")
	_expect(B.nearest_index(Vector2.ZERO, {}) == -1, "no players -> -1 (holds last facing)")
	_expect(B.nearest_index(Vector2.ZERO, { 2: Vector2(5, 0), 1: Vector2(-5, 0) }) == 1, "equal distance breaks to lowest index")

	# Capped turn: cannot snap; moves at most turn_rate*delta along the short arc.
	var f = B.step_facing(0.0, PI / 2.0, PI, 0.1)  # max step 0.314 rad
	_expect(_approxf(f, 0.314, 0.01), "turn is capped (18deg step toward 90deg)")
	# Snaps to target once within a step.
	_expect(_approxf(B.step_facing(0.0, 0.1, PI, 1.0), 0.1), "snaps to target within one step")
	# Shortest arc: from +0.1 toward -0.1 goes negative, not the long way around.
	_expect(B.step_facing(0.1, -0.1, PI, 1.0) < 0.1, "turns along the shortest arc")

	# Front arc is reduced (the shield), the exposed back is full (the flank).
	_expect(B.is_front_hit(0.0, 0.0, 120.0), "dead-front hit is a front hit")
	_expect(not B.is_front_hit(0.0, PI, 120.0), "hit from behind is not a front hit")
	_expect(_approxf(B.damage_multiplier(0.0, 0.0, 120.0, 80.0), 0.2), "front hit takes 20%% (80%% reduced)")
	_expect(_approxf(B.damage_multiplier(0.0, PI, 120.0, 80.0), 1.0), "back hit takes full damage")
	_expect(_approxf(B.damage_multiplier(0.0, PI, 120.0, 80.0, 50.0), 1.5), "back bonus makes the flank juicier")


# --- ClingerLogic (co-op enemy back-watch verb) -------------------------------
func _test_clinger(C) -> void:
	# Leaps onto the nearest un-clung candidate.
	_expect(C.pick_latch_target(Vector2.ZERO, { 0: Vector2(9, 0), 1: Vector2(2, 0) }) == 1, "latches the nearest free player")
	# One-per-player: an already-clung player is not a valid latch target.
	_expect(C.can_latch(1, {}), "a free player can be latched")
	_expect(not C.can_latch(1, { 1: true }), "an already-clung player cannot be re-latched")
	# The defining co-op rule: partner frees you, your own weapons cannot.
	_expect(C.can_remove(0, 1), "the partner (different index) can knock it off")
	_expect(not C.can_remove(1, 1), "the victim cannot remove it from their own back")
	# Solo fail-soft: detaches on a timer, never a soft-lock.
	_expect(C.should_detach_solo(6.0, 5.0, true), "solo victim is released after the detach timer")
	_expect(not C.should_detach_solo(6.0, 5.0, false), "in co-op it does NOT auto-detach (partner must free)")


# --- CoopItemsLogic (Co-op Items, Set 2) --------------------------------------
func _test_coop_items(CI) -> void:
	# Covering Fire: spread out (>= 220px) with a living partner -> +Dmg +Range.
	var cf = CI.covering_fire_desired(true, 300.0, 1)
	_expect(_geti(cf, "damage") == 12 and _geti(cf, "range") == 15, "covering fire: spread out -> +12 dmg / +15 range")
	# Clumped (within the spread threshold) -> nothing (Buddy's job, not this).
	_expect(CI.covering_fire_desired(true, 100.0, 1).size() == 0, "covering fire: too close -> no bonus")
	# Solo (no living partner) -> nothing, even at huge distance (co-op rule).
	_expect(CI.covering_fire_desired(false, 9999.0, 1).size() == 0, "covering fire: no partner -> dead pick")
	# Stacks per copy.
	var cf2 = CI.covering_fire_desired(true, 300.0, 2)
	_expect(_geti(cf2, "damage") == 24 and _geti(cf2, "range") == 30, "covering fire: 2 copies double the bonus")

	# Kindred: distinct shared TYPES, dedup on either side.
	_expect(CI.shared_type_count(["a", "b", "c"], ["b", "c", "d"]) == 2, "kindred: 2 shared types")
	_expect(CI.shared_type_count(["a", "a", "b"], ["a", "b", "b"]) == 2, "kindred: duplicates count once (by type)")
	_expect(CI.shared_type_count(["a"], []) == 0, "kindred: no partner items -> 0 shared")
	_expect(_geti(CI.kindred_desired(["a", "b", "c"], ["b", "c", "d"], 1), "damage") == 12, "kindred: 2 matches -> +12 dmg")
	_expect(CI.kindred_desired(["a"], [], 1).size() == 0, "kindred: solo -> dead pick")
	_expect(_geti(CI.kindred_desired(["a", "b"], ["a", "b"], 2), "damage") == 24, "kindred: 2 copies double per-match")

	# Last Stand: partner slot existed, all partners down, you're alive -> burst.
	var ls = CI.last_stand_desired(true, true, true, 1)
	_expect(_geti(ls, "damage") == 30 and _geti(ls, "attack_speed") == 20 and _geti(ls, "speed") == 15, "last stand: last one up -> full burst")
	_expect(CI.last_stand_desired(false, true, true, 1).size() == 0, "last stand: no partner slot (solo) -> never triggers")
	_expect(CI.last_stand_desired(true, false, true, 1).size() == 0, "last stand: a partner still up -> no bonus")
	_expect(CI.last_stand_desired(true, true, false, 1).size() == 0, "last stand: you are down -> no bonus")

	# merge_desired: sums same-stat contributions, tolerates empty dicts.
	var merged = CI.merge_desired([{ "damage": 12, "range": 15 }, {}, { "damage": 30, "attack_speed": 20, "speed": 15 }])
	_expect(_geti(merged, "damage") == 42, "merge: same-stat contributions sum (12+30=42)")
	_expect(_geti(merged, "range") == 15 and _geti(merged, "attack_speed") == 20 and _geti(merged, "speed") == 15, "merge: distinct stats pass through")


# --- CoopItemsSet3Logic (Co-op Items, Set 3, features 14 to 21) ---------------
func _test_coop_items_set3(CI3) -> void:
	# 14. Split Focus: different targets + a living partner -> +Damage; solo dead.
	_expect(_geti(CI3.split_focus_desired(true, true, 1), "damage") == 18, "split focus: different targets -> +18 dmg")
	_expect(CI3.split_focus_desired(true, false, 1).size() == 0, "split focus: same target -> nothing")
	_expect(CI3.split_focus_desired(false, true, 1).size() == 0, "split focus: no partner -> dead pick")
	_expect(_geti(CI3.split_focus_desired(true, true, 2), "damage") == 36, "split focus: 2 copies double")

	# 17. Twin Engines: +Engineering per partner turret, capped, solo dead.
	_expect(_geti(CI3.twin_engines_desired(true, 3, 1), "engineering") == 12, "twin engines: 3 turrets -> +12 eng")
	_expect(_geti(CI3.twin_engines_desired(true, 99, 1), "engineering") == 24, "twin engines: capped at 6 turrets -> +24 eng")
	_expect(CI3.twin_engines_desired(true, 0, 1).size() == 0, "twin engines: no partner turrets -> nothing")
	_expect(CI3.twin_engines_desired(false, 5, 1).size() == 0, "twin engines: no partner -> dead pick")

	# 19. Tag Team: edge-triggered cross with hysteresis, then a timed burst.
	var e_cross = CI3.tag_team_edge(20.0, true)
	_expect(e_cross["fire"] and not e_cross["armed"], "tag team: armed + close -> fires + disarms")
	var e_adj = CI3.tag_team_edge(20.0, false)
	_expect(not e_adj["fire"] and not e_adj["armed"], "tag team: disarmed + still close -> no re-fire (hysteresis)")
	var e_rearm = CI3.tag_team_edge(200.0, false)
	_expect(not e_rearm["fire"] and e_rearm["armed"], "tag team: separated far -> re-arms, no fire")
	_expect(_geti(CI3.tag_team_desired(true, 1), "speed") == 25, "tag team: burst active -> +25 speed")
	_expect(CI3.tag_team_desired(false, 1).size() == 0, "tag team: no burst -> nothing")

	# 21. Rally Banner: while YOU are low, PARTNER gets +Damage; solo dead.
	_expect(_geti(CI3.rally_banner_partner_grant(true, 0.2, 1), "damage") == 25, "rally banner: self low -> partner +25 dmg")
	_expect(CI3.rally_banner_partner_grant(true, 0.5, 1).size() == 0, "rally banner: self healthy -> nothing")
	_expect(CI3.rally_banner_partner_grant(false, 0.1, 1).size() == 0, "rally banner: no partner -> dead pick")

	# 15. Overwatch: +% only vs an enemy attacking your partner; solo 0.
	_expect(CI3.overwatch_bonus_pct(true, true, 1) == 35, "overwatch: enemy attacking partner -> +35%")
	_expect(CI3.overwatch_bonus_pct(true, false, 1) == 0, "overwatch: enemy not on partner -> +0%")
	_expect(CI3.overwatch_bonus_pct(false, true, 1) == 0, "overwatch: no partner -> +0%")

	# 16. Sympathetic Crit: stacks add + cap; bonus = stacks * per-stack.
	_expect(CI3.sympathetic_add_stack(0, 1) == 1 and CI3.sympathetic_add_stack(4, 1) == 5, "sympathetic: stacks climb toward cap")
	_expect(CI3.sympathetic_add_stack(5, 1) == 5, "sympathetic: stacks cap at 5")
	_expect(CI3.sympathetic_crit_bonus(3) == 9 and CI3.sympathetic_crit_bonus(0) == 0, "sympathetic: bonus = stacks*3")

	# 18. Second Heart: saves once, only if lethal + partner alive + charge intact.
	_expect(CI3.second_heart_should_save(true, true, false, 1), "second heart: lethal + partner alive + unused -> save")
	_expect(not CI3.second_heart_should_save(true, true, true, 1), "second heart: already used -> no save")
	_expect(not CI3.second_heart_should_save(true, false, false, 1), "second heart: partner dead -> no save")
	_expect(not CI3.second_heart_should_save(false, true, false, 1), "second heart: non-lethal hit -> no save")

	# 20. Shared Reserves: only overheal spills, capped, never negative.
	_expect(CI3.shared_reserves_spill(10, 4, 0, 1) == 6, "shared reserves: 10 heal - 4 missing -> 6 shield")
	_expect(CI3.shared_reserves_spill(10, 12, 0, 1) == 0, "shared reserves: no overheal -> 0 shield")
	_expect(CI3.shared_reserves_spill(30, 0, 0, 1) == 15, "shared reserves: big overheal capped to 15")
	_expect(CI3.shared_reserves_spill(30, 0, 12, 1) == 3, "shared reserves: existing shield eats the cap room")


# --- CoopCharactersLogic (the 6 co-op characters) -----------------------------
func _test_coop_characters(CC) -> void:
	# Shared geometry: point_segment distance + projection parameter.
	var ps = CC.point_segment(Vector2(50, 10), Vector2(0, 0), Vector2(100, 0))
	_expect(_approxf(ps["dist"], 10.0) and _approxf(ps["t"], 0.5), "point_segment: perpendicular 10, midpoint t=.5")
	var ps_off = CC.point_segment(Vector2(-20, 0), Vector2(0, 0), Vector2(100, 0))
	_expect(ps_off["t"] < 0.0, "point_segment: point before A has t<0 (not between)")
	var ps_deg = CC.point_segment(Vector2(3, 4), Vector2(0, 0), Vector2(0, 0))
	_expect(_approxf(ps_deg["dist"], 5.0), "point_segment: degenerate segment -> distance to the point")

	# in_segment_band: only points near AND between the endpoints, index-sorted.
	var pts = { 2: Vector2(50, 10), 0: Vector2(50, 200), 1: Vector2(80, -5), 3: Vector2(-10, 0) }
	var band = CC.in_segment_band(Vector2(0, 0), Vector2(100, 0), pts, 26.0)
	_expect(band == [1, 2], "in_segment_band: keeps near+between (idx 1,2), drops far(0)/before-A(3), sorted")

	# 1. Beacon: cooldown gate + ally-only totem targets (never the planter).
	_expect(CC.beacon_should_place(9.0, true) and not CC.beacon_should_place(3.0, true), "beacon: plants only off cooldown")
	_expect(not CC.beacon_should_place(9.0, false), "beacon: no ally -> never plants")
	var bt = CC.beacon_totem_targets(Vector2(0, 0), { 0: Vector2(10, 0), 1: Vector2(50, 0), 2: Vector2(9999, 0) }, 0)
	_expect(bt == [1], "beacon: buffs the in-range ally, never the beacon (0) or the far ally (2)")
	_expect(_geti(CC.beacon_totem_buff(), "damage") == 20, "beacon: totem grants +20 Damage")

	# 2. Chainbound: enemies on the chain segment; empty without a partner.
	var ch = CC.chainbound_hits(true, Vector2(0, 0), Vector2(100, 0), { 0: Vector2(50, 5), 1: Vector2(50, 300) })
	_expect(ch == [0], "chainbound: only the enemy on the chain line is hit")
	_expect(CC.chainbound_hits(false, Vector2(0, 0), Vector2(100, 0), { 0: Vector2(50, 5) }).size() == 0, "chainbound: no partner -> no chain")

	# 3. Quartermaster: gifts a floored share to the partner; nothing solo.
	_expect(CC.quartermaster_gift(true, 10) == 4, "quartermaster: 40%% of 10 -> 4 gifted")
	_expect(CC.quartermaster_gift(true, 1) == 0, "quartermaster: 40%% of 1 floors to 0")
	_expect(CC.quartermaster_gift(false, 100) == 0, "quartermaster: no partner -> gifts nothing")

	# 4. Vanguard: +Damage per enemy in the corridor, capped; nothing solo.
	var vg = CC.vanguard_desired(true, Vector2(0, 0), Vector2(200, 0), { 0: Vector2(50, 10), 1: Vector2(120, -20), 2: Vector2(100, 300) })
	_expect(_geti(vg, "damage") == 12, "vanguard: 2 enemies between -> +12 Damage (3rd is off-corridor)")
	var vg_cap = CC.vanguard_desired(true, Vector2(0, 0), Vector2(400, 0), { 0: Vector2(50, 0), 1: Vector2(100, 0), 2: Vector2(150, 0), 3: Vector2(200, 0), 4: Vector2(250, 0), 5: Vector2(300, 0) })
	_expect(_geti(vg_cap, "damage") == 30, "vanguard: capped at 5 enemies -> +30 Damage")
	_expect(CC.vanguard_desired(false, Vector2(0, 0), Vector2(200, 0), { 0: Vector2(50, 0) }).size() == 0, "vanguard: no partner -> nothing")

	# 5. Echo: dominant class by count, first-seen tie-break; empty when nothing.
	_expect(CC.echo_dominant_class(["melee", "ranged", "ranged"]) == "ranged", "echo: picks the most-common class")
	_expect(CC.echo_dominant_class(["melee", "ranged"]) == "melee", "echo: ties break to first-seen (melee)")
	_expect(CC.echo_dominant_class([]) == "", "echo: no partner weapons -> nothing to mirror")
	var ed = CC.echo_desired("ranged")
	_expect(ed["mirror_class"] == "ranged" and _geti(ed, "pct") == 25, "echo: mirrors +25%% of the class")
	_expect(CC.echo_desired("").size() == 0, "echo: empty class -> no buff")

	# 6. Sentinel: lowest LIVING ally, never self; ties to lowest index; decay.
	_expect(CC.sentinel_lowest_ally({ 0: 0.9, 1: 0.4, 2: 0.7 }, 0) == 1, "sentinel: shields the lowest ally (1)")
	_expect(CC.sentinel_lowest_ally({ 0: 0.1, 1: 0.4, 2: 0.7 }, 0) == 1, "sentinel: never shields itself (skips 0 even if lowest)")
	_expect(CC.sentinel_lowest_ally({ 0: 0.9, 1: 0.0, 2: 0.5 }, 0) == 2, "sentinel: skips a dead (0 HP) ally")
	_expect(CC.sentinel_lowest_ally({ 0: 0.5 }, 0) == -1, "sentinel: no ally -> -1 (nothing to shield)")
	_expect(_approxf(CC.sentinel_decay(10.0, 1.0), 8.0), "sentinel: shield decays 2/sec")
	_expect(_approxf(CC.sentinel_decay(1.0, 1.0), 0.0), "sentinel: shield decay floors at 0")


# --- SharedEconomyLogic (robustness: host-authoritative economy races) --------
func _test_shared_economy(SE) -> void:
	# Both players buy the LAST item: host order decides, only one gets it.
	var buys = SE.resolve_buys([{ "buyer": 0, "price": 10 }, { "buyer": 1, "price": 10 }], 1, 100)
	_expect(buys["results"][0]["granted"] and not buys["results"][1]["granted"], "contested last item: first buyer wins, second denied")
	_expect(buys["results"][1]["reason"] == SE.REASON_SOLD_OUT, "second buyer told sold_out")
	_expect(buys["stock"] == 0 and buys["purse"] == 90, "one unit sold, purse debited once (no double-spend)")

	# Shared purse can only cover one of two affordable-looking buys.
	var funds = SE.resolve_buys([{ "buyer": 0, "price": 15 }, { "buyer": 1, "price": 15 }], 5, 20)
	_expect(SE.granted_count(funds["results"]) == 1, "shared purse funds only one buy")
	_expect(funds["results"][1]["reason"] == SE.REASON_NO_FUNDS, "second buy denied for funds, not stock")
	_expect(funds["purse"] == 5, "purse debited exactly once")

	# Both spend the last material (all-or-nothing): first wins, second nothing.
	var spend = SE.resolve_spend([{ "buyer": 0, "amount": 5 }, { "buyer": 1, "amount": 5 }], 5)
	_expect(spend["results"][0]["granted"] and spend["results"][0]["spent"] == 5, "first spender takes the last 5")
	_expect(not spend["results"][1]["granted"] and spend["results"][1]["spent"] == 0, "second spender gets nothing (no partial debit)")
	_expect(spend["remaining"] == 0, "balance never goes negative")


# --- CoopEncountersLogic (5 co-op enemies + 4 co-op bosses) --------------------
func _test_encounters(EN) -> void:
	# 22. Splitter Twins: stay dead only if both die within the window.
	_expect(EN.twins_stay_dead(10.0, 11.0, 1.5), "twins: deaths 1s apart -> both stay dead")
	_expect(not EN.twins_stay_dead(10.0, 13.0, 1.5), "twins: deaths 3s apart -> survivor revives")
	_expect(not EN.twins_stay_dead(10.0, -1.0, 1.5), "twins: one still alive -> not permanently dead")
	_expect(EN.twin_should_revive(13.0, true, 10.0, 1.5) and not EN.twin_should_revive(11.0, true, 10.0, 1.5), "twins: revive only outside the sync window")
	_expect(not EN.twin_should_revive(13.0, false, 10.0, 1.5), "twins: a dead twin cannot revive")

	# 23. Warden: shields nearby enemies; killing it exposes the pack.
	var sh = EN.warden_shielded(true, Vector2.ZERO, { 0: Vector2(50, 0), 1: Vector2(500, 0), 2: Vector2(10, 10) }, 160.0)
	_expect(sh == [0, 2], "warden: shields the two enemies in aura, not the far one")
	_expect(EN.warden_shielded(false, Vector2.ZERO, { 0: Vector2(10, 0) }, 160.0).size() == 0, "warden: dead warden -> pack exposed")

	# 24. Grappler: drags the victim directly away from the partner.
	var pull = EN.grapple_pull(Vector2(10, 0), Vector2(0, 0), 5.0)
	_expect(_approxf(pull.x, 5.0) and _approxf(pull.y, 0.0), "grappler: pulls victim away from partner (+x)")
	_expect(EN.grapple_pull(Vector2(3, 4), Vector2(3, 4), 5.0) == Vector2.ZERO, "grappler: coincident -> no pull")

	# 25. Siphon: partner on the beam line blocks the drain.
	_expect(EN.siphon_beam_blocked(Vector2(0, 0), Vector2(100, 0), Vector2(50, 5), 20.0), "siphon: partner on the line cuts the beam")
	_expect(not EN.siphon_beam_blocked(Vector2(0, 0), Vector2(100, 0), Vector2(50, 300), 20.0), "siphon: partner off the line does not block")
	_expect(EN.siphon_drains(false) and not EN.siphon_drains(true), "siphon: drains only while the beam is unblocked")

	# 26. Mirror: only the vulnerable player's angle damages it.
	_expect(EN.mirror_takes_damage(1, 1) and not EN.mirror_takes_damage(0, 1), "mirror: only the vulnerable player's shots land")

	# 27. Gemini: one shared HP pool across two bodies.
	_expect(EN.gemini_apply(100, 30) == 70 and EN.gemini_apply(20, 50) == 0, "gemini: shared pool drains, floors at 0")
	_expect(EN.gemini_defeated(0) and not EN.gemini_defeated(5), "gemini: defeated at 0 shared HP")

	# 28. The Maw: rescue vs timeout race.
	_expect(EN.maw_state(60, 50, 3.0, 8.0) == "rescued", "maw: enough damage in time -> rescued")
	_expect(EN.maw_state(10, 50, 9.0, 8.0) == "lost", "maw: timer expired first -> lost")
	_expect(EN.maw_state(10, 50, 3.0, 8.0) == "pending", "maw: still inside -> pending")

	# 29. Metronome: vulnerable on the beat, cracked when both strike together.
	_expect(EN.metronome_on_beat(0.1, 2.0, 0.4) and not EN.metronome_on_beat(1.0, 2.0, 0.4), "metronome: on-beat window near the beat")
	_expect(EN.metronome_cracked(0.1, 0.3, true, 0.4), "metronome: both strike close + on beat -> crack")
	_expect(not EN.metronome_cracked(0.1, 0.3, false, 0.4), "metronome: off-beat strikes do not crack")
	_expect(not EN.metronome_cracked(0.1, 1.0, true, 0.4), "metronome: strikes too far apart do not crack")

	# 30. The Tribunal: three phases by HP fraction.
	_expect(EN.tribunal_phase(0.9)["verb"] == "flank", "tribunal: phase 0 is flank")
	_expect(EN.tribunal_phase(0.5)["verb"] == "simultaneous_crack", "tribunal: phase 1 is simultaneous crack")
	_expect(EN.tribunal_phase(0.1)["verb"] == "protect_the_carrier", "tribunal: phase 2 is protect the carrier")


# --- CoopWeaponsLogic (7 combo weapons) ---------------------------------------
func _test_weapons(WP) -> void:
	# 7. Chain Coil: bonus arcs only to shared targets (dedup'd intersection).
	_expect(WP.chain_coil_targets([1, 2, 3], [2, 3, 4]) == [2, 3], "chain coil: arcs to enemies both players hit")
	_expect(WP.chain_coil_targets([1, 1, 2], [2, 2]) == [2], "chain coil: shared targets dedup")
	_expect(WP.chain_coil_targets([1], []) == [], "chain coil: solo -> no shared targets")

	# 8. Hook Whip: yanks the enemy in front of the partner's aim.
	var dest = WP.hook_yank_dest(Vector2(0, 0), Vector2(1, 0), 40.0)
	_expect(_approxf(dest.x, 40.0) and _approxf(dest.y, 0.0), "hook whip: pulls enemy 40px along partner aim")
	_expect(WP.hook_yank_dest(Vector2(5, 5), Vector2.ZERO, 40.0) == Vector2(5, 5), "hook whip: no aim -> partner position")

	# 9. Shield Lantern: shields the partner only while raised + with a partner.
	_expect(WP.lantern_shield_amount(true, true) == 12, "lantern: raised + partner -> shield 12")
	_expect(WP.lantern_shield_amount(false, true) == 0 and WP.lantern_shield_amount(true, false) == 0, "lantern: lowered or solo -> no shield")

	# 10. Relay Mortar: partner shot detonates a nearby shell; blast grows with air time.
	_expect(WP.mortar_detonates(Vector2(0, 0), Vector2(10, 0), 20.0) and not WP.mortar_detonates(Vector2(0, 0), Vector2(50, 0), 20.0), "mortar: detonates only when the shot is close")
	_expect(_approxf(WP.mortar_blast_radius(2.0, 30.0, 10.0, 80.0), 50.0), "mortar: blast grows with air time")
	_expect(_approxf(WP.mortar_blast_radius(99.0, 30.0, 10.0, 80.0), 80.0), "mortar: blast radius capped")

	# 11. Harmony Blades: attack speed ramps as the partner closes; dead stick solo.
	_expect(_geti(WP.harmony_desired(true, 40.0), "attack_speed") == 40, "harmony: point-blank partner -> full +40 AS")
	_expect(WP.harmony_desired(true, 400.0).size() == 0, "harmony: far partner -> no bonus")
	_expect(_geti(WP.harmony_desired(true, 160.0), "attack_speed") == 20, "harmony: mid distance -> half bonus")
	_expect(WP.harmony_desired(false, 40.0).size() == 0, "harmony: solo -> dead stick")

	# 12. Supply Drone: tosses a heal on cadence, only with a partner.
	_expect(WP.drone_should_toss(true, 5.0, 4.0) and not WP.drone_should_toss(true, 1.0, 4.0), "drone: tosses only when the cadence elapses")
	_expect(not WP.drone_should_toss(false, 99.0, 4.0), "drone: solo -> never tosses")
	_expect(WP.drone_heal_amount() == 6, "drone: heal burst is 6")

	# 13. Pact Cannon: HP cost always, partner heal only in co-op.
	var pact = WP.pact_fire(100, true)
	_expect(pact["damage"] == 100 and pact["hp_cost"] == 20 and pact["partner_heal"] == 30, "pact cannon: 20 HP cost -> partner heals 30")
	var pact_solo = WP.pact_fire(100, false)
	_expect(pact_solo["hp_cost"] == 20 and pact_solo["partner_heal"] == 0, "pact cannon: solo still bleeds, heals nobody")


# --- CoopPaletteLogic (UX readability, colorblind-safe per-player colors) ------
func _test_palette(PAL) -> void:
	# The 2-player center (P1 vs P2) must be distinct in both hue and brightness.
	var p1 = PAL.player_color(0)
	var p2 = PAL.player_color(1)
	_expect(PAL.distinct(p1, p2), "palette: P1 and P2 are distinguishable")
	_expect(abs(PAL.relative_luminance(p1) - PAL.relative_luminance(p2)) >= 0.12, "palette: P1/P2 differ in luminance (grayscale-safe)")

	# All four players are pairwise distinct.
	var all_ok := true
	for i in range(4):
		for j in range(i + 1, 4):
			if not PAL.distinct(PAL.player_color(i), PAL.player_color(j)):
				all_ok = false
	_expect(all_ok, "palette: all 4 player colors are pairwise distinct")

	# Index wraps and an invalid index yields a neutral (never a crash).
	_expect(PAL.player_color(4) == PAL.player_color(0), "palette: index wraps past 4 players")
	_expect(PAL.player_color(-1) == PAL.NEUTRAL, "palette: invalid index -> neutral white")

	# Glyph roles resolve for the co-op states; unknown state -> empty (no crash).
	_expect(PAL.glyph_for("downed") != "" and PAL.glyph_for("speaking") != "", "palette: downed/speaking glyphs exist")
	_expect(PAL.glyph_for("nonsense") == "", "palette: unknown state -> empty glyph")

	# Contrast check: a player color reads against a dark field, not against itself.
	_expect(PAL.readable_on(PAL.player_color(1), Color(0.05, 0.05, 0.05)), "palette: amber reads on a dark field")
	_expect(not PAL.readable_on(p1, p1), "palette: a color is not readable on itself")


# --- helpers ------------------------------------------------------------------
func _geti(d: Dictionary, key: String) -> int:
	return int(d.get(key, 0))


func _approxf(a: float, b: float, eps := 0.01) -> bool:
	return abs(a - b) <= eps


func _has_id(items: Array, id: String) -> bool:
	for it in items:
		if it["id"] == id:
			return true
	return false


func _load_logic(file: String):
	for base in ["res://content/systems/logic/", "res://mods-unpacked/IanGavilan-Sprout/content/systems/logic/"]:
		var s = load(base + file)
		if s != null:
			return s
	return null


func _total_for(ops: Array, partner: int) -> int:
	var t := 0
	for o in ops:
		if o["partner"] == partner:
			t += abs(int(o["delta"]))
	return t


func _signed_total_for(ops: Array, partner: int) -> int:
	var t := 0
	for o in ops:
		if o["partner"] == partner:
			t += int(o["delta"])
	return t


func _only_touches(ops: Array, partner: int) -> bool:
	for o in ops:
		if o["partner"] != partner:
			return false
	return true


# True if every op that RELEASES the old partner appears before every op that
# APPLIES to the new partner (release-before-apply ordering guarantee).
func _release_precedes_apply(ops: Array, old_partner: int, new_partner: int) -> bool:
	var last_release := -1
	var first_apply := ops.size()
	for i in range(ops.size()):
		if ops[i]["partner"] == old_partner:
			last_release = i
		elif ops[i]["partner"] == new_partner and first_apply == ops.size():
			first_apply = i
	return last_release < first_apply


func _approx(a: float, b: float, eps := 0.01) -> bool:
	return abs(a - b) <= eps


func _expect(cond: bool, label: String) -> void:
	if cond:
		_pass += 1
		print("  ok   " + label)
	else:
		_fail += 1
		printerr("  FAIL " + label)
