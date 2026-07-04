---
tags: [friend-pack]
type: charter
status: locked
---
# Friend Pack Charter

The rules that let inside-jokes exist without ever compromising the expansion. This charter is locked; changes are logged in [[DECISIONS]].

## The firewall (non-negotiable)
1. **Core stands alone.** With the pack disabled, the expansion is complete, professional, and self-contained. Nothing core references pack content.
2. **One flag.** The pack is toggled by a single load-time feature flag. Off means fully off: no items, tooltips, cosmetics, events, or achievements appear.
3. **Isolated module.** All pack code and assets live in `friend_pack/` (see [[Code_Standards]] and [[Tech_Architecture]]). Core code never imports pack code.
4. **No shared balance.** Pack content must not be required for any core build to function. It is additive garnish, never a dependency.

## Quality bar (still applies)
Friend content may be more in-jokey, but it still:
- Obeys clarity and the **no em dashes** rule ([[Writing_Tone_Guide]]).
- Meets the [[Art_Style_Guide]] (a goofy item is still on-grid, on-palette, official-looking).
- Never makes the core look amateur when enabled.

## What lives here
Humorous items, goofy tooltips, cosmetics, rare events, and achievements inspired by the friend group. Store specs in `07_Friend_Pack/Content` using the normal templates, tagged `friend-pack`.

## Test
Disable the flag. Play a full run. If anything from the pack is visible, or any core system misbehaves, the firewall is broken and it is a release-blocking bug.
