# test_runtime — runtime WIRING smoke test

Verifies that the runtime system NODES (not just the pure logic in `logic/`)
read the right vanilla state and apply the right effect when ticked. This closes
the gap between:
- `content/systems/test_logic.gd` — the pure math is correct (63/63), and
- the parse-check — the nodes compile in Godot,

by proving the node -> logic -> apply path: e.g. the Conduit runtime reads its own
Damage/Attack-Speed from `RunData`, computes the 50% share, and calls
`TempStats.add_stat` on the PARTNER's index (and `remove_stat` when the partner
leaves range, and never touches its own index).

It uses recording **stub autoloads** instead of real Brotato, so like the other
tests it runs anywhere Godot 3.5/3.6 exists. These files are test-only and are
NOT loaded by the shipped mod.

## What it covers (18 assertions, all green in Godot 3.6)
- Conduit Link applies the correct transfer to the partner; releases it when the
  partner goes out of range; never buffs the Conduit itself.
- Medic Mend heals an injured partner (and not the full-HP Medic).
- Team Synergy activates "Feed the Muzzle" after the debounce window.
- Co-op Items Set 2: Covering Fire pays only when spread out (not when clumped);
  Kindred scales with shared item types; Last Stand fires only as the last one up
  and never in a solo run; and Buddy + Kindred on the same stat sum into ONE
  reconcile op (the buff-stacking fix).

## How to run
The runtime nodes reference the Brotato autoloads by name, so the harness must
register the stubs as autoloads. The `-s` main script (`test_runtime.gd`) is
compiled before autoloads register, so it fetches them from the tree at runtime
(it never names them as globals) — no change needed, just wire the project:

1. Make a bare Godot 3.5/3.6 project. Copy this mod so its scripts sit at
   `res://mods-unpacked/IanGavilan-Sprout/...` (the runtime `preload`s use that
   path). Copy `fake_player.gd` to `res://fake_player.gd` (or leave it here; the
   test tries both locations).
2. Add this `project.godot` autoload block (pointing at the `stubs/` here):

   ```
   [autoload]
   RunData="*res://mods-unpacked/IanGavilan-Sprout/content/systems/test_runtime/stubs/RunData.gd"
   Keys="*res://mods-unpacked/IanGavilan-Sprout/content/systems/test_runtime/stubs/Keys.gd"
   TempStats="*res://mods-unpacked/IanGavilan-Sprout/content/systems/test_runtime/stubs/TempStats.gd"
   ```

3. Run:
   ```
   godot --path <project> --no-window -s res://mods-unpacked/IanGavilan-Sprout/content/systems/test_runtime/test_runtime.gd
   ```
   Exit code == number of failed assertions (0 = all green).

## Scope note
The stubs are approximations, so this proves the runtime's CONTRACT with the game
(which methods it calls, with what values), not the game's real behavior. The
authoritative check is still the first in-game boot + a 2-player run.
