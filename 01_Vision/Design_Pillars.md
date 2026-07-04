---
tags: [vision, pillars]
type: foundational
status: locked
---
# Design Pillars

> [!important] These five pillars are the constitution of the project. When any decision is unclear, the pillars decide. If a feature cannot be justified against them, it does not get built. Changing a pillar is a formal decision logged in [[DECISIONS]].

## The five pillars

### 1. Two brains, one run
Every core system should reward coordination, not merely allow co-presence. If a feature plays identically whether your partner is paying attention or asleep, it is not a co-op feature, it is a solo feature with a spectator.
- **Apply it:** shop, kits, revive, enemies, and bosses should each create a decision that is better when two people talk.
- **Violate it:** adding a stat that only helps the player who picked it, with no reach across the partnership.

### 2. Readable chaos
The screen can hold hundreds of enemies and stay perfectly legible. Readability is a designed feature with a budget, not a nice-to-have. A player should never die to something they could not see or parse in time.
- **Apply it:** new enemies telegraph clearly; co-op UI never occludes the play space; two players' effects stay distinguishable.
- **Violate it:** a boss attack that is invisible under a crowd, or a support effect that looks like an enemy attack.

### 3. Stories, not stats
Design for the moment two players will retell, not for the spreadsheet. The best mechanics manufacture near-death saves, ridiculous synergies, and shared panic.
- **Apply it:** ask of every feature, "what is the story this creates?" If the answer is "a number went up," push harder.
- **Violate it:** a mechanic that is optimal but generates no memorable moments.

### 4. Invisible seams
Our content is indistinguishable from official content in art, tone, UX, and feel. A player cannot tell where Brotato ends and *Sprout* begins.
- **Apply it:** every asset passes [[Art_Style_Guide]]; every string passes [[Writing_Tone_Guide]]; every screen passes [[UX_Readability_Standards]].
- **Violate it:** an icon that is one shade too saturated, a tooltip that is one joke too clever, a menu that is one pixel misaligned.

### 5. Depth through simplicity
Every mechanic is easy to grasp and hard to master. If a mechanic makes the game more confusing without making it more fun, it does not exist.
- **Apply it:** a new system should be explainable in one sentence to a first-timer, yet reward experts who master its edges.
- **Violate it:** stacking rules-on-rules that need a wiki to understand a single item.

## The Pillar Test
Before anything enters [[Backlog]] as "designed," it must pass all five as yes/no questions:

- [ ] **Coordination:** does it get better when two players cooperate?
- [ ] **Readability:** does it stay legible in a crowded wave?
- [ ] **Story:** does it create a moment worth retelling?
- [ ] **Seamlessness:** could it plausibly ship as official content?
- [ ] **Simplicity:** can a newcomer understand it in one sentence?

A single hard "no" is a redesign or a cut. Two or more is an automatic cut to [[99_Attic]]. Record the result in the feature's spec (see [[Feature_Spec]]).

## Tie-breaker order
When two pillars conflict, resolve in this order: **Readability > Seamlessness > Coordination > Simplicity > Story.** A legible, official-feeling game that coordinates well beats a clever story that muddies the screen.
