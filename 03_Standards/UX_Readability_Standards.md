---
tags: [standards, ux, readability]
type: standard
status: living
---
# UX & Readability Standards

> [!important] Pillar 2 (Readable chaos) is enforced here. Co-op doubles the information on screen. This document is how we keep it legible at 200+ enemies.

## The core promise
No player ever dies to something they could not see or understand in time. If a death feels unfair because of visual noise or an unreadable UI, that is a bug, not difficulty.

## Screen real estate
- Base Brotato is shared-screen: during waves both players share one camera that zooms to fit; the screen only splits during the shop/upgrade phase. Design for **one shared play space**.
- Co-op UI (health, prompts, ownership) must **frame the action, never cover it.** Reserve the edges and corners for HUD; keep the center clear.
- Two health bars, two build states, two sets of prompts: place them so a glance tells each player their own status without hunting.

## Player identity
- Consistent **P1/P2 accent colors** everywhere (cursors, revive prompts, owned drops, support beams). Defined once in [[Art_Style_Guide]] and never reused for danger.
- Each player can always answer instantly: "which one am I, where am I, what is my status."

## The danger channel is sacred
- Enemy and hazard telegraphs get a **reserved visual language** (color, shape, timing) that nothing friendly ever borrows.
- Support, healing, and buff effects must be **unmistakably friendly** and never resemble an incoming attack. A heal that looks like a hit is a pillar-2 failure.

## Telegraphs and layering
- New enemy attacks telegraph clearly and early enough to react even under a crowd.
- Establish a **draw-priority order** so critical information (revive prompts, boss telegraphs, low-health warnings) always renders above the swarm, never buried under it.
- Cap simultaneous flashy effects. If both players pop screen-filling effects at once, the game must degrade gracefully to stay readable.

## Co-op-specific UI surfaces (design each to native quality)
- **Revive prompt / down state:** unmissable, clearly owned, shows progress and risk.
- **Trading UI:** clear who is giving what, confirmable, hard to fat-finger.
- **Shared shop decisions:** shows both players' intent without a wall of text.
- **Combined build readout:** a way to see how two builds interact, at a glance.

## Readability review (every visible feature)
- [ ] Legible with 100+ enemies on screen
- [ ] HUD frames the action, does not occlude it
- [ ] P1 vs P2 instantly distinguishable
- [ ] Friendly effects never read as danger, and vice versa
- [ ] Critical prompts render above the swarm
- [ ] A new player understands the surface in one sentence (pillar 5)

## Accessibility notes
- Do not rely on color alone for P1/P2 or friend/foe; back it with shape or position too (colorblind safety).
- Respect vanilla's camera-zoom options; our UI must survive both zoomed and fixed camera modes.
