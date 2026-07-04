---
tags: [reference, code]
type: reference
status: living
---
# Tech Architecture

Grounded reference for how the mod is built. Confirm version-specific details against the installed game before relying on them.

## The base game
- **Engine:** Godot 3.5. **Language:** GDScript.
- **Co-op:** native local shared-screen, up to 4 players, **shared economy and shared XP**. Screen splits only during shop/upgrade; during waves it is one shared camera that zooms to fit (a fixed-zoom option exists). No true online mode; players go online via Steam Remote Play Together or Parsec, which stream the host screen.

## The modding stack
- **ModLoader:** the Brotato-specific fork of Godot ModLoader (do not update it from upstream). It lets mods change scripts, scenes, and resources without editing or redistributing vanilla files.
- **Distribution:** mods ship as zips via Steam Workshop (through the modding branch + uploader tool) or Thunderstore. Workshop image target is 512 x 512.
- **ContentLoader:** utility mod for registering new items, weapons, characters, and enemies without hand-wiring registries. Prefer it for content.
- **DebugService:** in-game tool to spawn items/weapons and edit run state for fast iteration.

## How we change vanilla behavior: script extensions
We never edit vanilla files. Instead a script extension inherits the vanilla script and overrides methods:
```gdscript
# res://mods-unpacked/IanGavilan-Sprout/extensions/.../some_vanilla.gd
extends "res://.../some_vanilla.gd"

func some_method(args):
    # our logic
    return .some_method(args)   # Godot 3.x parent call syntax
```
Register it from `mod_main.gd`:
```gdscript
func _init(modLoader = ModLoader):
    modLoader.install_script_extension(
        "res://mods-unpacked/IanGavilan-Sprout/extensions/.../some_vanilla.gd")
```

## Our mod layout
```
IanGavilan-Sprout/
  manifest.json
  mod_main.gd        # installs extensions, registers content, wires systems
  extensions/        # mirrors vanilla paths; behavior overrides
  systems/           # revive, trading, shop, progression (our own logic)
  content/           # ContentLoader definitions
  assets/            # ship-ready art/sfx (post art-review)
  friend_pack/       # firewalled optional module, flag-gated
```

## Co-op engineering rules (the big ones)
- **Per-player state always.** Iterate players; key everything by player id. Never assume player 0. This is the top bug source.
- **Fail soft.** Guard nulls/missing nodes; a mod error must not crash the base game.
- **Annotate coupling.** Mark every reach into vanilla internals with `# VANILLA-COUPLING:` so updates are surveyable.
- **Test in 2-player.** Solo-only verification does not count.

## Networking (if GATE 0 PASSes)
The authority model is specified in the [[Host_Authority_Contract]] and the feel model in [[Movement_And_Feel]], both engine-first and matching the spike code in `net/`. Host owns truth; clients predict only their own potato; positions are lossy snapshots (quantized, interpolated), discrete outcomes are reliable events. On PASS, fold the ratified numbers into this file.

## Known risks
- Vanilla updates can break script extensions that lean on internal details. Mitigate with coupling annotations and thin extensions.
- Remote Play is host-streamed; performance under heavy waves is a real constraint. Readability work (pillar 2) directly helps remote players.

## To confirm before Phase 1
- Exact Godot patch and ModLoader fork version installed.
- Whether the installed co-op build is stable (community reports of co-op regressions exist around some updates).
- Real method/signal names for the systems we will extend (revive, shop, player spawn).
