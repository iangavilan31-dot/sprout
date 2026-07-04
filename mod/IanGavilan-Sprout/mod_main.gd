extends Node

# Sprout mod entry point.
# Rule: never edit vanilla files. Register script extensions and content here.
# See ../../03_Standards/Code_Standards.md and ../../08_Reference/Tech_Architecture.md

func _init(modLoader = ModLoader):
	# Example (uncomment and point at a real vanilla path in Phase 1):
	# modLoader.install_script_extension(
	#     "res://mods-unpacked/IanGavilan-Sprout/extensions/singletons/some_vanilla.gd")
	print("[Sprout] mod_main _init: ready for Phase 1")

func _ready():
	# Wire systems (revive, trading, shop) here once they exist.
	print("[Sprout] loaded")
