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

## Working priority: build, don't over-design
The pipeline above is real, but the vault is now design-mature. The failure mode to guard against is no longer "building without a plan," it is "planning forever and never building." So:

- **Implementation is the default work.** When you sit down, the first question is "what is the highest-priority thing I can build right now," not "what can I spec next." The loop is read -> build -> test -> fix -> update docs -> commit -> repeat.
- **Sufficient beats complete.** A spec is done when a competent engineer could build the feature from it without guessing. Do not keep polishing specs, and do not write new design docs purely to raise a completeness score. See the "Working priority" block in [[00_START_HERE]].
- **Developer judgment governs the docs.** If the spec is wrong, outdated, or worse than what the real game code shows is possible, fix the spec first, then build. Never build to a spec you know is wrong. A stale vault is a liability.
- **Buildable now vs gated.** Separate work that needs only the real Brotato source (buildable now: content data, effect scripts, script extensions, references, tests) from work that needs the running game, two machines, real art, or Ian (gated). Finish all buildable-now work before treating a gate as a stopping point.

## Anti-drift guardrails
- One active build at a time in [[CURRENT_TASK]]. Finish before starting.
- Specs freeze before building. Reality contradicting the spec stops work and returns to design (see developer judgment above: fix the spec, then continue).
- Cuts are cheap and encouraged. A clean [[99_Attic]] is a sign of health, not waste.
- Every session ends resumable ([[Session_Protocol]] end-of-session steps).
