extends Node2D

# Test-only Brotato player double for test_runtime.gd. A Node2D so global_position
# works for the range checks; carries the few fields/methods the runtime systems
# touch (player_index, dead, on_healing_effect). NOT part of the shipped mod.

var player_index := 0
var dead := false
var heals := []  # records heals applied, so the Mend test can assert them


func on_healing_effect(v, _k = 0, _t = false):
	heals.append(v)
	return v
