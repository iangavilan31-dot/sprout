---
tags: [vision, scope]
type: foundational
status: living
---
# Scope

## The one scope decision that shapes everything
**Target: native local shared-screen co-op, 2 players as the design center (support up to 4 where it comes for free).**

Rationale (confirmed via research): base Brotato ships local shared-screen co-op for up to 4 with a shared economy and shared XP. There is no true online mode; players go "online" through Steam Remote Play Together or Parsec, which stream the host's screen. Building real netcode into a ModLoader mod is a massive, fragile undertaking (see the community "Brotatogether" mod, still unstable years in).

**Therefore online netcode is a [[Non_Goals|non-goal]].** We design for shared screen. Because Remote Play mirrors the host screen, everything we build for couch co-op automatically works "online" too, for free. This is a feature, not a compromise: it means our readability work benefits remote players directly.

> [!warning] This is a locked assumption. If Ian wants true online, that is a different project with a different budget. Flag it in [[DECISIONS]] before changing.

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
