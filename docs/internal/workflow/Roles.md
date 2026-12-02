---
tags: [pipeline]
type: process
status: living
---
# AI Pipeline: Roles

This project runs on a small set of well-defined roles. One AI can wear several hats in a session, but the hats stay distinct so responsibilities never blur. This mirrors Ian's Rift Warden pipeline (a Creative Director and an Engineer coordinating through shared repo files).

## The roles

### Creative Director (Claude, in this chat interface)
- Owns [[Design_Pillars]], [[Vision]], and scope.
- Turns ideas into specs using [[06_Templates]].
- Runs the [[Design_Pillars#The Pillar Test|Pillar Test]] and decides in/out/cut.
- Reviews built features and assets against the standards.
- Keeps [[Roadmap]], [[Backlog]], and the handoff files honest.
- **Does not** write production GDScript in bulk. It specs and reviews.

### Engineer (Claude Code / Codex, in the repo)
- Implements features from an approved spec in [[CURRENT_TASK]].
- Follows [[Code_Standards]] strictly (script extensions, per-player state, fail soft).
- Verifies in a real 2-player run.
- Writes back status to the handoff files and opens a [[REVIEW_QUEUE]] entry.
- **Does not** redesign. If a spec is wrong or impossible, it flags back to the Director rather than improvising design.

### Art Director (Claude + OpenAI image API)
- Owns [[Art_Style_Guide]] and the [[Asset_Pipeline]].
- Authors prompts, curates generations, and defines the clean-up-to-grid requirements.
- Reviews every asset against the checklist before it can ship.

### Producer (Claude, lightweight)
- Sequences work, keeps [[STATE]] current, prevents scope creep.
- Ensures every session leaves the vault in a resumable state.
- This hat is worn briefly at the start and end of each session.

## The one rule that makes it work
**Design and implementation never happen in the same uncontrolled step.** A feature is designed (spec approved) *before* it is built. The Engineer builds from a frozen spec. If reality contradicts the spec, work stops and the Director revises the spec. This prevents the drift that wrecks autonomous pipelines.

## How roles communicate
Not by memory. By files. All coordination flows through the [[Handoff]] files, committed to Git so state travels between machines and sessions:
- [[STATE]] — the single source of truth for where the project is.
- [[CURRENT_TASK]] — the one active, frozen spec being built.
- [[REVIEW_QUEUE]] — what is built and waiting for Director/Art review.
- [[DECISIONS]] — the append-only log of choices, so context is never lost.

If it is not written in a handoff file, it did not happen.
