extends Reference

# =============================================================================
# IanGavilan-Sprout  ·  SharedEconomyLogic  (pure logic, robustness pass D)
# -----------------------------------------------------------------------------
# Host-authoritative resolution of contested shared-economy actions in co-op
# (Coop_Expansion_Brief D: "Shared-economy races -- both buy the last item, both
# spend the last material -- resolved host-authoritative"). The host receives both
# players' requests in some order and resolves them SEQUENTIALLY against the shared
# stock/purse: the order IS the tiebreak, so the outcome is deterministic and both
# machines agree once the host broadcasts it. NO Brotato, NO transport: pure math,
# tested headless in content/systems/test_logic.gd.
#
# The point is that a naive "each client buys locally" both-succeed race (the classic
# co-op economy dupe/overspend bug) is impossible here: exactly one grant per unit
# of stock, exactly one debit per unit of purse, decided in one place.
# =============================================================================

const REASON_OK := "ok"
const REASON_SOLD_OUT := "sold_out"
const REASON_NO_FUNDS := "insufficient_funds"


# Resolve contested BUY requests against shared stock + a shared purse.
#   requests : ordered Array of { "buyer": int, "price": int } (host receive order)
#   stock    : units available of the contested item
#   purse    : shared materials available to spend
# Returns { "results": [{ "buyer", "granted": bool, "reason": String }],
#           "stock": int (remaining), "purse": int (remaining) }.
static func resolve_buys(requests: Array, stock: int, purse: int) -> Dictionary:
	var results := []
	for r in requests:
		var buyer = int(r.get("buyer", -1))
		var price = int(r.get("price", 0))
		if stock <= 0:
			results.append(_r(buyer, false, REASON_SOLD_OUT))
		elif price > purse:
			results.append(_r(buyer, false, REASON_NO_FUNDS))
		else:
			stock -= 1
			purse -= price
			results.append(_r(buyer, true, REASON_OK))
	return { "results": results, "stock": stock, "purse": purse }


# Resolve contested SPEND requests (materials) against a shared balance. An
# all-or-nothing spend (a reroll, a heal): a request that cannot be fully covered
# is denied and spends nothing (never a partial debit that desyncs).
#   amounts : ordered Array of { "buyer": int, "amount": int }
# Returns { "results": [{ "buyer", "granted": bool, "spent": int }], "remaining": int }.
static func resolve_spend(amounts: Array, available: int) -> Dictionary:
	var results := []
	for a in amounts:
		var buyer = int(a.get("buyer", -1))
		var amt = int(a.get("amount", 0))
		if amt >= 0 and amt <= available:
			available -= amt
			results.append({ "buyer": buyer, "granted": true, "spent": amt })
		else:
			results.append({ "buyer": buyer, "granted": false, "spent": 0 })
	return { "results": results, "remaining": available }


# How many of a resolved result set were granted (helper for callers / tests).
static func granted_count(results: Array) -> int:
	var n := 0
	for r in results:
		if r.get("granted", false):
			n += 1
	return n


static func _r(buyer: int, granted: bool, reason: String) -> Dictionary:
	return { "buyer": buyer, "granted": granted, "reason": reason }
