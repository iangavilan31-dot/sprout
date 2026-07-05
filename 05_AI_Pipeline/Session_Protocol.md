---
tags: [pipeline]
type: process
status: living
---
# Session Protocol

The fixed loop every working session follows. Following it is what lets any future session resume instantly with no re-planning.

## Start of session (Producer hat, ~2 min)
1. Read [[00_START_HERE]] then [[Design_Pillars]].
2. Read [[STATE]]. This tells you the phase, what is done, what is in flight, and what is next.
3. Read [[CURRENT_TASK]]. If it holds an active task, continue it. If empty, pull the top item from [[Backlog]] and promote it (see below).
4. Skim [[REVIEW_QUEUE]] and [[DECISIONS]] for anything blocking.

## Promoting a task (Director hat)
When starting fresh work:
1. Take the top [[Backlog]] item.
2. Write or finalize its spec using the right template in [[06_Templates]].
3. Run the [[Design_Pillars#The Pillar Test|Pillar Test]] and record the result in the spec.
4. If it passes, copy the frozen spec into [[CURRENT_TASK]] and mark it `in_progress` in [[STATE]].
5. If it fails, cut it to [[99_Attic]] with a note, and pull the next item.

## Doing the work
> [!important] Implementation is the default. The vault is design-mature (see the Working priority block in [[00_START_HERE]] / `CLAUDE.md`). Prefer building a Ready spec over writing a new one. Only write a new spec when a buildable feature genuinely lacks one; never write a doc purely for completeness.

The default loop: **read the vault -> pick the highest-priority buildable task -> code -> test -> fix -> update the docs it touched -> commit -> repeat.**

- **Build work (the default):** implement from [[CURRENT_TASK]] / the top Ready [[Backlog]] item, following [[Code_Standards]], grounded in the real Brotato source (`brotato-shop-advisor/decomp/Brotato`, read-only reference). Self-review against the [[Design_Pillars]] and [[Player_Experience]] before committing.
- **Developer judgment:** if the spec is inconsistent, outdated, or clearly worse than what the real game code shows is possible, **stop and fix the spec first**, then build. Do not improvise silently and do not build to a spec you know is wrong.
- **Design work (only when needed):** produce/refine a spec when a buildable feature lacks one. Keep it to "enough to build confidently," then build.
- **Art work:** follow [[Asset_Pipeline]] generate-review-integrate.

## Definition of done
Nothing is "done" until it passes [[Definition_of_Done]]. Move completed items into [[REVIEW_QUEUE]] for a Director/Art review pass before marking them shipped.

## End of session (Producer hat, ~3 min) — mandatory
Never end a session without this. It is the difference between a resumable project and a pile of half-memories.
1. Update [[STATE]]: what changed, what is now in flight, what is next.
2. Append a new [[Session_Log]] entry (copy the template) recording what was done, decisions made, and the exact next step.
3. Log any real choices in [[DECISIONS]].
4. Update [[CURRENT_TASK]] (clear it if the task finished, or leave it with a precise "resume here" note).
5. Commit everything to Git, handoff files included, so the next machine/session inherits the truth.

## The resume test
Before closing, ask: "If a stranger opened this vault tomorrow with no memory of today, could they continue in under five minutes?" If not, the handoff files are not done yet.
