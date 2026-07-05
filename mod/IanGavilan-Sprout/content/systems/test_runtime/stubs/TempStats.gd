extends Node

# Test-only stub of the Brotato TempStats autoload for test_runtime.gd. Records
# every add/remove so the wiring test can assert the runtime applied the right
# buff to the right player index. NOT part of the shipped mod.

var calls := []  # each entry: ["add"|"remove", stat_hash, value, player_index]


func add_stat(h, v, i):
	calls.append(["add", h, v, i])


func remove_stat(h, v, i):
	calls.append(["remove", h, v, i])


func reset():
	calls.clear()
