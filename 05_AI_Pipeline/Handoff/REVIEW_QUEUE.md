---
tags: [pipeline, handoff]
type: live-state
status: living
---
# REVIEW_QUEUE — built, awaiting review

Items land here when the Engineer or Art Director finishes them and they need a Director/Art review pass against the standards before being marked shipped in [[STATE]].

> [!note] The built-code queue is empty (nothing is built; still GATE 0). The design-ahead track has produced specs whose only open review is a naming sign-off from Ian (below).

## Design awaiting Ian sign-off (names only; mechanics are settled and Pillar-PASS)
| Spec | Provisional name | Alternates offered | Notes |
|---|---|---|---|
| [[Conduit_Support]] (support archetype) | Conduit | Patron, Second, Wingman | Mechanic (Link transfers offense to partner) does not depend on the name. |
| [[Bulwark_Flanker]] (co-op enemy) | Bulwark | Shieldbug, Sentinel, Turtle | Mechanic (always faces nearest, flank the back) does not depend on the name. |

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
