---
tags: [standards, code]
type: standard
status: living
---
# Code Standards

> [!important] The engineer (Claude Code / Codex) follows this on every change. The goal is a mod that is stable, update-resilient, and readable months from now.

## Platform reality
- **Engine:** Godot 3.5, GDScript. (Confirm exact patch from the installed game.)
- **Loader:** the Brotato ModLoader fork. Mods are loaded from `res://mods-unpacked/Author-ModName/` in dev, packed to a zip for release.
- **Content:** use ContentLoader for adding items, weapons, characters, and enemies where possible instead of hand-wiring registries.
- **Modifying vanilla behavior:** use **script extensions**, never edit or redistribute vanilla files. A script extension `extends "res://path/to/vanilla.gd"` and overrides methods, calling the parent with the Godot 3.x `.method()` syntax.
- Register every extension in `mod_main.gd` via `install_script_extension(...)` inside `_init`.

## Non-negotiables
1. **Never edit vanilla files.** All changes go through script extensions or ContentLoader. This is what keeps the mod alive across game updates.
2. **Extend, then call up.** In an override, call the vanilla method (`.method_name(args)`) unless you deliberately replace it, and comment why when you do not.
3. **Fail soft.** If our code errors, the base game should keep running. Guard against missing nodes and null references; a mod crash is worse than a missing feature.
4. **Co-op safety by default.** Any state we add must be **per-player-aware**. Never assume a single player index. Iterate players; key state by player id. This is the most common bug source in a co-op mod.
5. **No hard dependence on internal vanilla details we can avoid.** Prefer public-ish methods and signals. Every place we reach into vanilla internals is a future breakage; annotate it with `# VANILLA-COUPLING:` so we can find them all when the game updates.
6. **Friend Pack is a compile-time-optional module.** Core code must never import or reference friend-pack code. See [[Friend_Pack_Charter]]. The pack is gated behind a single feature flag checked at load.

## Style
- Follow GDScript conventions: `snake_case` for functions and variables, `PascalCase` for classes and nodes, `CONSTANT_CASE` for constants.
- Prefix all our globals, signals, and node names with a short project tag (for example `sprout_`) to avoid collisions with vanilla and other mods.
- One responsibility per script. Systems (revive, trading, shop) live in separate files.
- Comment the *why*, not the *what*. Especially mark `# VANILLA-COUPLING:` and `# CO-OP:` hotspots.

## Structure (inside the mod folder)
```
IanGavilan-Sprout/
  mod_main.gd            # entry: installs extensions, registers content, wires systems
  manifest.json          # ModLoader manifest
  extensions/            # script extensions mirroring vanilla paths
  systems/               # revive, trading, shop, progression (our logic)
  content/               # ContentLoader definitions for items/weapons/enemies
  assets/                # sprites, icons, sfx (ship-ready, post-review)
  friend_pack/           # firewalled optional content, gated by a flag
```

## Definition of "done" for code
A change is done when it also satisfies [[Definition_of_Done]]. In short: it works in a 2-player run, it does not touch vanilla files, it fails soft, co-op state is per-player, coupling is annotated, and it is committed with the handoff files updated.

## Testing
- Use Brotato's **DebugService** to spawn items/weapons and jump to waves for fast iteration.
- Every co-op feature must be verified in an **actual 2-player session**, not just P1. Solo-only verification does not count as tested.
- Keep a short manual test list per system in that system's spec.
