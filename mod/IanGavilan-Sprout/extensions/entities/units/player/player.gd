extends "res://entities/units/player/player.gd"

# =============================================================================
# IanGavilan-Sprout  ·  player extension
# -----------------------------------------------------------------------------
# Registers each spawned player with the Sprout CoopItemsSystem so the co-op item
# runtime can read live player nodes (positions for Buddy System, etc). Same
# proven pattern as ShopAdvisor's GEEKED player extension.
#
# Purely additive and fail-soft: if the system node is absent, this does nothing
# but call the vanilla _ready. Never edits vanilla behavior.
#
# # VANILLA-COUPLING: extends res://entities/units/player/player.gd (_ready).
# # CO-OP: registration is per-player via player_index; never assumes player 0.
# =============================================================================

const COOP_ITEMS_PATH := "/root/ModLoader/IanGavilan-Sprout/Sprout/CoopItems"


func _ready() -> void:
	._ready()
	var sys = get_node_or_null(COOP_ITEMS_PATH)
	if sys != null:
		sys.on_player_ready(self)
