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
A cooperative expansion that redesigns Brotato around two players saving each other, built as a ModLoader mod for the Godot 3.5 base game, targeting native local shared-screen co-op. Not a reskin. The natural next evolution of the game.

## The boot sequence (every session)
1. Read this file.
2. Read [[Design_Pillars]]. Every decision defers to the five pillars.
3. Read [[STATE]] to see exactly where the project stands right now.
4. Read [[CURRENT_TASK]] to see the active work item. If empty, pull the top of [[Backlog]].
5. Follow [[Session_Protocol]] for how to work and how to hand off.
6. At session end, update [[STATE]], append to a new [[Session_Log]] entry, and log any choices in [[DECISIONS]].

> [!tip] If you only read two files, read [[Design_Pillars]] and [[STATE]]. The first tells you what "good" means. The second tells you where you are.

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
**Phase 0: Foundation.** The production system is being established. No gameplay content is authored yet. When [[Roadmap]] shows Phase 0 complete, move to Phase 1.

## Hard rules that never bend
- Nothing ships that a player could tell was AI-generated or fan-made. See [[Art_Style_Guide]] and [[Writing_Tone_Guide]].
- The core expansion must stand fully on its own without the [[Friend_Pack_Charter|Friend Pack]].
- Readability wins over feature richness, always. See [[UX_Readability_Standards]].
- Every feature must pass the Pillar Test in [[Design_Pillars]] before it enters the backlog.
