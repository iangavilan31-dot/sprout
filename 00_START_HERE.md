---
tags: [meta, index]
type: entrypoint
---
# 00 START HERE

> [!important] Read this file at the start of every session. It is the boot sequence for the whole project.

**Project:** *Sprout* (internal codename). A co-op expansion for Brotato.
**North star:** Content indistinguishable from an official Blobfish expansion.
**Owner:** Ian. **Producer / Creative Director:** Claude. **Engineer:** Claude Code / Codex.

---

## What this project is (in one breath)
A cooperative expansion that redesigns Brotato around two players saving each other, built as a ModLoader mod for the Godot 3.5 base game. The base game already has native local co-op (vanilla `CoopService`, up to 4 players); the expansion adds co-op-first content on top of it and targets **true online co-op** (ADR-005), with vanilla local shared-screen as the guaranteed fallback. Not a reskin. The natural next evolution of the game.

## The boot sequence (every session)
1. Read this file.
2. Read [[Design_Pillars]] (how we decide) and [[Player_Experience]] (what we decide for). Every decision defers to the five pillars and must earn a moment.
3. Read [[STATE]] to see exactly where the project stands right now.
4. Read [[CURRENT_TASK]] to see the active work item. If empty, pull the top of [[Backlog]].
5. Follow [[Session_Protocol]] for how to work and how to hand off. **Implementation is the default; do not write new specs for completeness** (see the Working priority block below and in `CLAUDE.md`).
6. At session end, update [[STATE]], append to a new [[Session_Log]] entry, and log any choices in [[DECISIONS]].

> [!tip] If you only read two files, read [[Design_Pillars]] and [[STATE]]. The first tells you what "good" means. The second tells you where you are.

## Working priority (the current bottleneck is shipping, not planning)
The design vault is mature. Default to building, not documenting.
- **Implementation is the default.** Loop: read the vault -> highest-priority buildable task -> code -> test -> fix -> update docs it touched -> commit -> repeat.
- **Sufficient beats complete.** Do not write a new design doc solely to raise completeness. A spec is done when a competent engineer could build from it without guessing.
- **Developer judgment overrides the docs.** If a doc is inconsistent, outdated, or worse than what the real Brotato source shows is possible, fix the doc first, then build. A stale vault is a liability.
- Real Brotato source (read-only reference) lives at `../brotato-shop-advisor/decomp/Brotato`. Use it for exact class/method names and constants.

## Map of the vault
| Folder | What lives here | Read when |
|---|---|---|
| `01_Vision` | Pitch, pillars, scope, non-goals | Deciding *what* to build |
| `02_Design` | System, archetype, and content specs | Designing a feature |
| `03_Standards` | Art, code, writing, UX, naming rules | Building anything |
| `04_Production` | Roadmap, backlog, definition of done, pipeline | Sequencing work |
| `05_AI_Pipeline` | Agent roles, session protocol, asset pipeline, live handoff files | Every session |
| `06_Templates` | Copy-paste spec templates | Creating a new spec |
| `07_Friend_Pack` | The optional inside-jokes pack and its firewall rules | Building friend content |
| `08_Reference` | Tech architecture, Brotato facts, glossary | Checking how the game works |
| `99_Attic` | Cut ideas, kept for the graveyard | Reviving or citing a cut idea |

## Current phase
**Phase 0 complete; design-ahead track complete; now in implementation.** All 17 Ready specs (Phases 1 to 4) are Pillar-PASS. Implementation is underway against the real Brotato source: the mod skeleton, content data/effect scripts, script extensions, vanilla-constant reference, and net/ tests are buildable now. The one hard gate is GATE 0 (the two-machine online-netcode RUN); everything transport-agnostic is being built in parallel and only its final in-game verification waits on the game. See [[STATE]] for the live line.

## Hard rules that never bend
- Nothing ships that a player could tell was AI-generated or fan-made. See [[Art_Style_Guide]] and [[Writing_Tone_Guide]].
- The core expansion must stand fully on its own without the [[Friend_Pack_Charter|Friend Pack]].
- Readability wins over feature richness, always. See [[UX_Readability_Standards]].
- Every feature must pass the Pillar Test in [[Design_Pillars]] and earn a moment in [[Player_Experience]] before it enters the backlog.
- Never edit vanilla files; script extensions + ContentLoader / `ItemService.add_mod_item` only.
