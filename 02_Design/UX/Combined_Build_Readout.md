---
tags: [design, ux]
type: spec
status: draft
---
# UX Spec — Combined Build Readout

**Status:** draft (design-ahead) · **Phase:** 2 · **Owner:** Director · Serves [[Shared_Progression]] · Bound by [[UX_Readability_Standards]]

## One-sentence pitch
See how your two builds combine, and whether you have a hole (like no damage), at a glance.

## Surfaces
1. **Side-by-side build panels** (shop phase): each player's archetype, key stat biases, weapons, and notable items, in their identity color.
2. **Active-synergies list:** named team synergies currently live (from [[Shared_Progression]]), each with a one-line "what it does."
3. **Gap warnings:** a quiet, plain flag when the team build has an obvious hole, most importantly the "two low-damage kits, who is your damage?" trap flagged by the [[Anchor_Tank]] / [[Medic_Healer]] / [[Conduit_Support]] anti-synergy note.
4. **In-wave minimalism:** during waves, only a tiny "synergy active" glyph; the full readout is shop-phase only.

## Readability plan (pillar 2)
- Full detail lives in the shop phase where there is screen room; in-wave it collapses to a single non-intrusive glyph (respects the effects budget).
- Identity colors keep "which build is whose" instant.
- Synergy and gap cues are informational UI, never danger-colored, and never occlude the play space.
- Plain language over jargon (pillar 5): a newcomer reads "you both deal low damage" not a stat soup.

## Pillar Test
- [x] Coordination [x] Readability [x] Story [x] Seamlessness [x] Simplicity → **PASS.**

## Acceptance criteria (testable in a 2-player run)
- [ ] Both build panels are accurate and live (match real stats/weapons/items).
- [ ] Active synergies are listed correctly and clear when they end.
- [ ] The "no damage" gap is surfaced in plain language when both builds are low-damage.
- [ ] In-wave shows only the minimal glyph; full detail is shop-phase only.

## Implementation notes
Pure read over the [[Shared_Progression]] team-build layer (host-authoritative build summaries online; per-player, never assume player 0). Fail soft: a readout error never affects the builds themselves.
