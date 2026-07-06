---
tags: [pipeline, handoff]
type: live-state
status: living
---
# REVIEW_QUEUE — built, awaiting review

Items land here when the Engineer or Art Director finishes them and they need a Director/Art review pass against the standards before being marked shipped in [[STATE]].

> [!note] A lot is now built (Co-op Items Sets 1 + 2, the pure-logic layer for the vertical slice), but all of it is UNRUN against real Brotato and DORMANT until first boot; the authoritative review is the in-game boot + 2p run. The only design review open now is a naming sign-off from Ian (below).

## Design awaiting Ian sign-off (names only; mechanics are settled and Pillar-PASS)
| Spec | Provisional name | Alternates offered | Notes |
|---|---|---|---|
| [[Conduit_Support]] (support archetype) | Conduit | Patron, Second, Wingman | Mechanic (Link transfers offense to partner) does not depend on the name. |
| [[Bulwark_Flanker]] (co-op enemy) | Bulwark | Shieldbug, Sentinel, Turtle | Mechanic (always faces nearest, flank the back) does not depend on the name. |
| [[Coop_Items_Set_2]] (item names) | Covering Fire / Kindred / Last Stand | (open) | Built + verified; names are tooltips-only, swappable without touching logic. |

## Format
| Item | Type | Built by | Awaiting | Review notes |
|---|---|---|---|---|
| (example) Revive loop v1 | system | Engineer | Director review | pending |

## Review pass checklist
- [ ] Passes [[Definition_of_Done]]
- [ ] Meets the relevant standard ([[Code_Standards]] / [[Art_Style_Guide]] / [[UX_Readability_Standards]] / [[Writing_Tone_Guide]])
- [ ] Verified in a real 2-player run
- [ ] Pillar Test still holds after implementation
- [ ] STATE and Session_Log updated on approval
