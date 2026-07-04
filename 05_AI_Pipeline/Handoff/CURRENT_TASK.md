---
tags: [pipeline, handoff]
type: live-state
status: living
---
# CURRENT_TASK — the one active, frozen spec

> [!note] Only one task lives here at a time. The Engineer builds strictly from this. If it is empty, there is no approved active build; promote a [[Backlog]] item per [[Session_Protocol]].

**Status:** EMPTY (no active build task)

**Resume here:** N/A. Next step is Phase 0 sign-off by Ian, then scoping the Phase 1 vertical slice. See [[STATE]].

---
## Template when filled
- **Task:** (name)
- **Spec:** (link to the frozen spec in 02_Design)
- **Pillar Test result:** (pass, with any notes)
- **Acceptance criteria:** (what "done" means, testable in a 2-player run)
- **Files expected to change:** (paths)
- **Do not:** (guardrails, e.g. do not touch vanilla files)
- **Progress log:** (Engineer appends timestamped notes)
