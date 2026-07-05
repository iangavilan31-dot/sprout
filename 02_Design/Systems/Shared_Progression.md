---
tags: [design, system]
type: spec
status: draft
---
# System Spec — Shared Progression v1 (Team Synergy)

**Status:** data layer + synergy recognition IMPLEMENTED (2026-07-05; logic verified headless, node parse-verified); only the on-screen readout is gated · **Phase:** 2 · **Owner:** Director

> Transport-agnostic. Online adds only that each player's build summary is host-authoritative state mirrored to the partner. Shared-screen reads it locally. Player-facing design is identical.

## Purpose
Vanilla co-op already shares materials and XP, so both players level together, but each build is an island: the game never recognizes that your builds combine. This system makes the team a first-class build unit so coordinated building is rewarded (pillar 1) and "we found a combo" becomes a story (pillar 3). Per [[Brotato_Reference]]'s explicit steer, it **extends vanilla's sharing with cross-player build visibility and synergy, never a parallel economy or second currency.**

## What it provides
1. **Team-build data layer.** A live, per-player build summary (archetype, key stat biases, equipped weapons, notable items) exposed in a stable read-only shape. This is the substrate that lets co-op items and archetypes key off "what is my partner running" (see [[_Content_Index]] co-op items) and that feeds the [[Combined_Build_Readout]] UX.
2. **Synergy recognition.** A small set of named **team synergies** (for example Conduit + a high-attack-speed carry, or a Tank soaking for a glass-cannon partner) are detected from the team-build layer and surfaced with a clear, quiet indicator. Recognition rewards through the build power that already exists, made legible and intentional, not through new stats.

## Player-facing loop
1. As either player levels, buys, or equips, their build summary updates.
2. When two builds form a recognized synergy, both players get a brief, unmistakable "synergy active" cue (identity-colored, non-danger) and can see it in the combined readout.
3. Players lean into it: they choose upgrades and buys knowing the partner's build and the combos it enables.

## States and transitions
Per run: each player's build summary is continuously recomputed. Synergy states are derived (ACTIVE / INACTIVE) from the two summaries; entering ACTIVE fires the one-shot cue. No blocking states; purely additive recognition.

## UI surfaces (see [[Combined_Build_Readout]])
- The combined build readout screen (shop phase) shows both builds side by side and lists active synergies.
- In-wave: only a minimal "synergy active" glyph, never clutter (pillar 2 budget).

## Edge cases
- Solo (one player): the layer still exists but reports no partner and no team synergies; nothing breaks.
- 3 to 4 players (ADR-006): synergies evaluate pairwise in v1 (keep it simple and readable); team-wide synergies are an Icebox v2 idea.
- A synergy that toggles rapidly (build in flux mid-shop): debounce the cue so it does not flicker.
- Fail soft: if synergy detection errors, builds still function; only the recognition overlay is lost.

## Data / state model
Per-player, never assume player 0: `build_summary` keyed by player id, recomputed from vanilla stat/inventory reads (do not shadow-copy the economy). Synergy rules are a small data table (`condition on my build` + `condition on partner build` -> `named synergy`). Online: build summaries are host-authoritative and mirrored; the synergy table is deterministic so both machines agree.

## Pillar Test
- [x] **Coordination:** rewards building around your partner; the core of team play.
- [x] **Readability:** quiet in-wave glyph, full detail only in the shop readout.
- [x] **Story:** "we stacked a combo" is a retold moment.
- [x] **Seamlessness:** extends vanilla shared XP/economy; adds no foreign currency or grind.
- [x] **Simplicity:** "build around your partner and the game shows your combos."
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Each player's build summary is accurate and live (matches their actual stats/weapons/items).
- [ ] A defined synergy (e.g., Conduit + attack-speed carry) is detected and cued when both builds qualify, and clears when they no longer do.
- [ ] The synergy cue is quiet in-wave and detailed only in the shop readout; never reads as danger.
- [ ] No second currency or parallel economy is introduced (verified against [[Brotato_Reference]]).
- [ ] Solo and 3 to 4 player cases do not error; detection failure fails soft.

## Implementation status (updated 2026-07-05)
Built — this is additive and read-only against vanilla state (it never duplicates the economy), so it needed neither the netcode RUN nor combat-flow interception.
- **Built + verified:** `content/systems/team_synergy.gd` (runtime) + `content/systems/logic/synergy_logic.gd` (pure, data-driven rule table + evaluator). The runtime builds each player's summary from vanilla reads (`RunData.get_player_character` + `RunData.get_stat`), evaluates every pair on a slow cadence, debounces to prevent flicker (per the edge-case note), fires a one-shot `synergy_activated` cue, and exposes a read-only API (`get_build_summary`, `get_active_synergies`) for the readout + in-wave glyph. v1 synergies: **Feed the Muzzle** (Conduit + attack-speed carry), **Life Conduit** (Conduit + life-steal), **Human Shield** (Anchor + glass cannon), **Field Medic** (Medic + damage carry), plus the **No Kill Button** team warning ("who is your damage?"). The matcher + rules are unit-tested headless (8 cases in `test_logic.gd`, 31/31 total); the node parse-verifies in Godot 3.6. The synergy table is data-driven: new archetypes/items add a rule row, no code change.
- **Still gated:** the on-screen [[Combined_Build_Readout]] surface (art/scene) and the in-wave synergy glyph consume this layer; and 2p verification that the summaries match real builds. The data substrate they read is ready.
