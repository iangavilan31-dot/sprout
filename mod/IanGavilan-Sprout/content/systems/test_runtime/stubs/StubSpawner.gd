extends Node

# Test-only stand-in for the Brotato EntitySpawner node. Only the public `enemies`
# Array is read by CoopItemsSystem._gather_enemies (Split Focus). NOT part of the
# shipped mod. A plain scriptless Node cannot carry an arbitrary `enemies`
# property, so the wiring test uses this script to mirror the real spawner's field.
var enemies := []
