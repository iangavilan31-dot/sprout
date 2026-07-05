extends "res://items/global/effect.gd"

# =============================================================================
# IanGavilan-Sprout  ·  CoopDisplayEffect
# -----------------------------------------------------------------------------
# A display-only Effect: it renders a fixed co-op tooltip line and does NOTHING
# on apply/unapply. The real, CONDITIONAL buff is driven at runtime by
# CoopItemsSystem (content/systems/coop_items.gd), which reads item ownership and
# partner state each tick. This keeps the three Co-op Items (Set 1) genuinely
# conditional (proximity / partner-HP / revive) instead of static stats, per
# 02_Design/Content/Coop_Items_Set_1.md.
#
# It subclasses the real vanilla Effect (res://items/global/effect.gd) so it
# serializes and lives in the item's `effects` array like any vanilla effect.
# Registered once into ItemService.effects so a saved run can re-instantiate it.
# =============================================================================

var display_text := ""


static func get_id() -> String:
	return "sprout_coop_display"


func setup(text: String) -> void:
	display_text = text


func apply(_player_index: int) -> void:
	pass


func unapply(_player_index: int) -> void:
	pass


func get_text(_player_index: int, _colored: bool = true) -> String:
	return display_text


func serialize() -> Dictionary:
	var data = .serialize()
	data["display_text"] = display_text
	return data


func deserialize_and_merge(effect: Dictionary) -> void:
	.deserialize_and_merge(effect)
	if effect.has("display_text"):
		display_text = effect["display_text"]
