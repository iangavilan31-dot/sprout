extends Node

# Test-only stub of the Brotato RunData autoload for test_runtime.gd. Serves
# canned per-player character / stats / health so the runtime systems can be
# driven without the real game. NOT part of the shipped mod.

class StubChar:
	var my_id := ""

class StubItem:
	var my_id := ""

var characters := {}   # player_index -> my_id String
var stats := {}        # "index:hash" -> value
var health := {}       # player_index -> [current, max]
var items := {}        # player_index -> Array of item-id String
var structures := {}   # player_index -> turret/structure count (Twin Engines)
var player_count := 2  # runs default to a duo in the wiring tests


func reset():
	characters = {}
	stats = {}
	health = {}
	items = {}
	structures = {}
	player_count = 2


func get_nb_structures(idx):
	return int(structures.get(idx, 0))


func get_player_count():
	return player_count


func get_player_character(idx):
	if characters.has(idx):
		var c = StubChar.new()
		c.my_id = characters[idx]
		return c
	return null


func get_stat(h, idx):
	return float(stats.get(str(idx) + ":" + str(h), 0))


func get_player_current_health(idx):
	return int(health.get(idx, [0, 0])[0])


func get_player_max_health(idx):
	return int(health.get(idx, [0, 0])[1])


func get_player_items(idx):
	var out := []
	for id in items.get(idx, []):
		var it = StubItem.new()
		it.my_id = id
		out.append(it)
	return out
