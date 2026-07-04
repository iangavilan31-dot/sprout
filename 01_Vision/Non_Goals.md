---
tags: [vision, scope]
type: foundational
status: living
---
# Non-Goals

Explicit anti-scope. Naming these protects the project from drift. Each has a reason. Revisiting one is a [[DECISIONS|logged decision]].

| Non-goal | Why not |
|---|---|
| ~~True online netcode~~ **(NOW IN SCOPE)** | Overridden 2026-07-04 (ADR-005 in [[DECISIONS]]): Ian chose true online co-op. This is no longer a non-goal, it is the target. See [[Scope]]. |
| **Solo rebalance** | We do not touch the solo experience. Our content is co-op-gated so vanilla solo stays pristine. |
| **Total conversion** | This is an evolution of Brotato, not a new game. If it stops reading as Brotato, we have failed pillar 4. |
| **Content quantity race** | We are not trying to out-number vanilla. Fewer, flawless additions beat a large mediocre pile. |
| **New engine features** | We work within Godot 3.5 and the ModLoader fork. No forking the game, no custom engine. See [[Tech_Architecture]]. |
| **Balancing around top 0.1% play** | We tune for the couch-co-op friend group, not tournament optimizers. |
| **Friend Pack as a dependency** | Core must never rely on friend content. See [[Friend_Pack_Charter]]. |
| **Story campaign / narrative mode** | Brotato has no narrative spine; bolting one on breaks the tone. Humor lives in items and tooltips, not cutscenes. |

> [!note] A non-goal is not "never." It is "not this project." Ideas that hit these bars go to [[99_Attic]] with a note, not the trash.
