---
tags: [pipeline, handoff]
type: live-state
status: living
---
# REVIEW_QUEUE — built, awaiting review

Items land here when the Engineer or Art Director finishes them and they need a Director/Art review pass against the standards before being marked shipped in [[STATE]].

> [!note] Empty during Phase 0.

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
