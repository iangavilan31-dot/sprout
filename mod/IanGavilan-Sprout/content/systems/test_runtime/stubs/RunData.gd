extends Node

# Test-only stub of the Brotato RunData autoload for test_runtime.gd. Serves
# canned per-player character / stats / health so the runtime systems can be
# driven without the real game. NOT part of the shipped mod.

class StubChar:
	var my_id := ""

var characters := {}   # player_index -> my_id String
var stats := {}        # "index:hash" -> value
var health := {}       # player_index -> [current, max]


func reset():
	characters = {}
	stats = {}
	health = {}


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
	return []
