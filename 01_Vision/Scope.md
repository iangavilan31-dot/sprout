---
tags: [vision, scope]
type: foundational
status: living
---
# Scope

## The one scope decision that shapes everything
**Target: true online co-op, 2 players as the design center (support up to 4 where it comes for free).** Updated 2026-07-04 (ADR-005 in [[DECISIONS]]). The original shared-screen-only assumption was overridden by Ian.

Context: base Brotato ships local shared-screen co-op (shared economy and XP) and has no native online mode; Remote Play and Parsec only stream the host screen. Real netcode in a Godot 3.5 ModLoader mod is a large, higher-risk undertaking (see the community "Brotatogether" mod, still unstable years in). Ian accepts that risk: online is the goal.

**Implications:** netcode is now the central technical challenge. [[Tech_Architecture]] and [[Code_Standards]] must define the networking model (host authority, state sync, latency handling, drop-in/out) before Phase 1 content. Shared-screen and Remote Play may remain a fallback, but they are no longer the design center. The archived `brotato-coop-expansion` vault already sketched a host-authoritative ENet approach and is a useful reference.

> [!warning] Netcode feasibility is unproven in this stack. A netcode spike should gate Phase 1: prove two machines can share one authoritative game state at playable latency before building content on top of it.

## In scope (the expansion)
- Co-op-aware **shop and shared decision making** (see [[Systems]])
- **Revive** mechanics and the down/rescue loop
- **Team-based builds** and cross-player synergy
- **Item trading** between players
- **Support** and **tank** archetypes; **healing** as a real axis
- **Cooperative bosses** and **co-op-exclusive enemies**
- **Combo weapons** (weapons that do something special in a pair)
- **Shared progression** extensions on top of vanilla's shared economy
- **Native-feeling UI** for all of the above
- Official-quality **pixel art, animation, icons, particles**
- Optional **[[Friend_Pack_Charter|Friend Pack]]** (toggleable, firewalled)

## Explicitly out of scope
See [[Non_Goals]] for the full list with reasons.

## Stretch (only if the core is flawless)
- 3 to 4 player tuning pass beyond "it works"
- Co-op-specific difficulty modifiers / danger dial
- A dedicated co-op endless mode
- Localization of new strings

## Scope discipline
The backlog is not a wishlist. Anything that does not pass the [[Design_Pillars#The Pillar Test|Pillar Test]] goes to [[99_Attic]], not the backlog. When in doubt, cut. Polish over quantity.
