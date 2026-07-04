---
tags: [production]
type: process
status: living
---
# Production Workflow

How a single feature travels from thought to shipped. This is the human-facing companion to [[Session_Protocol]] (which is the per-session loop).

## The pipeline
```
Idea
  -> Icebox (Backlog)
     -> Pillar Test  ── fail ─> 99_Attic (with a note)
        │ pass
        -> Spec written (06_Templates)
           -> Ready (Backlog)
              -> Promote to CURRENT_TASK (freeze the spec)
                 -> Build (Engineer) / Create (Art Director)
                    -> Definition of Done met
                       -> REVIEW_QUEUE (Director/Art review)
                          -> Shipped (recorded in STATE)
```

## Stage responsibilities
| Stage | Owner | Output |
|---|---|---|
| Idea -> Icebox | anyone | a line in [[Backlog]] |
| Pillar Test | Director | pass/cut, recorded in spec |
| Spec | Director | a filled template in `02_Design` |
| Freeze | Producer | spec copied to [[CURRENT_TASK]] |
| Build/Create | Engineer / Art Director | working code / reviewed asset |
| Review | Director / Art Director | approve or bounce |
| Ship | Director / Ian | update [[STATE]] |

## Anti-drift guardrails
- One active build at a time in [[CURRENT_TASK]]. Finish before starting.
- Specs freeze before building. Reality contradicting the spec stops work and returns to design.
- Cuts are cheap and encouraged. A clean [[99_Attic]] is a sign of health, not waste.
- Every session ends resumable ([[Session_Protocol]] end-of-session steps).
