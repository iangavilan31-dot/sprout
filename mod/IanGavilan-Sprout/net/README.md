# net/ — Cotato netcode spike (GATE 0)

Host-authoritative online co-op plumbing. The spike is now **code-complete for the dummy-arena proof**. Only the two-machine RUN and (separately, later) the real-Brotato adapter remain. Status is honest about what is verified vs what is untested.

## The insight that unblocks the RUN
The netcode model (transport, host authority, own-potato prediction, remote interpolation, bandwidth discipline) can be proven with **dummy entities in a bare Godot 3.5 + GodotSteam project**. It does NOT need the Brotato decompile. Hooking the proven model into real Brotato is a separate step that comes only after PASS.

## Files
- `protocol.gd` — message types, reliable/unreliable channels, pixel quantize, framing. Pure logic, trustworthy.
- `interp_buffer.gd` — snapshot interpolation buffer (remote entities render about 100 ms back). Pure logic, trustworthy.
- `transport.gd` — GodotSteam P2P: lobby, session accept, send/recv on 2 channels. WRITTEN, UNTESTED. Verify every `Steam.*` signature against your installed GodotSteam version (targets the classic P2P API).
- `sync.gd` — host-authoritative sync engine, game-agnostic via a provider object. Host owns truth and sends 15 Hz snapshots; client predicts its own potato and interpolates remotes. WRITTEN, logic reviewable.
- `spike_harness.gd` — STANDALONE runnable dummy arena (120 chasers + 2 potatoes) that implements the provider and draws a bandwidth HUD. WRITTEN, UNTESTED.
- `reconcile.gd` — own-potato reconciliation math (deadzone / ease / snap, "nudge never snap"). Pure math, reviewable; realizes `02_Design/Systems/Movement_And_Feel.md`. Not yet wired into `sync.gd` (`sync.gd`'s `reconcile_local` provider hook is where it plugs in; the harness can adopt it at the RUN).
- `snapshot.gd` — snapshot schema + delta compression (send only new/moved rows vs the last acked base). Pure logic, reviewable; realizes the delta note in `protocol.gd`. Delta safety needs an acked base / periodic keyframe, left as a transport concern for the RUN.
- `test_net.gd` — headless unit tests for the four pure-logic files above (quantize/framing, interpolation, reconcile deadzone/ease/snap, snapshot delta+apply). No Steam, no Brotato, no window. Run: `godot --path <project> --no-window -s res://net/test_net.gd` (Godot 3.5 flag; `--headless` is 4.x). Use a project where these sit at `res://net/` (`snapshot.gd` preloads `res://net/protocol.gd`). Exit code = failed assertions (0 = green). **VERIFIED 2026-07-04: 22/22 pass in Godot 3.5.3-stable.**

## How to RUN (this is the GATE 0 judgment)
1. Bare Godot 3.5 project with GodotSteam installed. Init Steam at startup.
2. Copy these `.gd` files to `res://net/` (matches the preload paths). When later integrated into the mod, repath preloads to `res://mods-unpacked/IanGavilan-Sprout/net/`.
3. Scene = a Node2D running `spike_harness.gd`. Run on TWO machines. One presses H to host, the other joins (wire the join to a Steam invite/overlay; see the VERIFY note in `transport.gd`).
4. Judge PASS/KILL by feel and the HUD numbers, per `../../05_AI_Pipeline/Handoff/CURRENT_TASK.md`.

## Still remaining
- **RUN it** on two machines and judge PASS/KILL. Cannot be done from a design/AI session (no two machines, no human perception of "smooth"). This is the real gate.
- **After PASS only:** a `brotato_provider.gd` that backs the same `sync.gd` provider interface with real Brotato entities (via ModLoader script extensions). Needs the decompile for real class/method names.
