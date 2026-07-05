extends "res://entities/units/player/player.gd"

# =============================================================================
# IanGavilan-Sprout  ·  player extension
# -----------------------------------------------------------------------------
# Registers each spawned player with the Sprout coordinator, which fans the
# registration out to every runtime system (co-op items, Conduit Link, and any
# future archetype system) so each can read live player nodes (positions, state).
# Same proven pattern as ShopAdvisor's GEEKED player extension.
#
# Purely additive and fail-soft: if the coordinator is absent, this does nothing
# but call the vanilla _ready. Coupled only to the coordinator, not to each
# system's node path. Never edits vanilla behavior.
#
# # VANILLA-COUPLING: extends res://entities/units/player/player.gd (_ready).
# # CO-OP: registration is per-player via player_index; never assumes player 0.
# =============================================================================

const COORDINATOR_PATH := "/root/ModLoader/IanGavilan-Sprout/Sprout"


func _ready() -> void:
	._ready()
	var coordinator = get_node_or_null(COORDINATOR_PATH)
	if coordinator != null and coordinator.has_method("notify_player_ready"):
		coordinator.notify_player_ready(self)
