---
tags: [design, content]
type: spec
status: draft
---
# Archetype Spec — Conduit (support)

**Status:** Link runtime IMPLEMENTED (2026-07-05, logic verified headless, node parse-verified, UNRUN + DORMANT until the character is registered) · **Phase:** 1 · **Owner:** Director · **id:** `sprout_char_conduit`

> Transport-agnostic. Nothing here depends on the netcode RUN. Online adds only that the Link target, the buff application, and the material-share are host-authoritative (the host owns the truth of who is linked and what stats transfer). The player-facing design is identical shared-screen or online. This is the support archetype of the Phase 1 vertical slice (revive + one support + one co-op enemy).

**Name:** shipping name is provisional. Default **Conduit** (abstract-noun, sits beside vanilla's Golem / Lich / Cyborg / Technomancer). Alternates for Ian: **Patron**, **Second**, **Wingman**. Approval waits for Ian per the Asset Pipeline; the mechanic below does not change with the name.

## Fantasy
You are the multiplier, not the muzzle. Alone you are a weak potato with a good idea. Next to a partner you are the reason they delete the screen. The feeling is a pit-crew high: you read your partner's build, you feed it, and their power spikes are yours to take credit for. This is for the player who would rather enable a monster than be one.

## The partnership hook (pillar 1)
The Conduit's offensive stats do not fight for the Conduit. They flow down a **Link** into whoever the Conduit is linked to. Solo, most of the kit is dead weight (the buff has no recipient and the material-share never triggers), so the character is deliberately under-powered without a partner. With a partner it is the strongest force-multiplier in the set. There is no way to play it as "a solo character with a spectator": the whole kit is the relationship.

## Kit
**Starting stats / bias (starting values, mirror vanilla grammar, expect playtest changes):**
- +8 Max HP (it needs to survive being protected, not to trade blows)
- -25% Damage (self)
- -20% Attack Speed (self)
- +15% Speed (it must reposition to hold the Link and stay in range)
- +3 Luck
- Starts with one weak weapon slot bias (support, not carry)

**Signature mechanic (Link):**
- The Conduit projects a persistent **Link** to one ally (v1: the nearest ally in range; see 3 to 4 player note). Link range is generous but finite, so staying in formation is the cost.
- While linked, a share of the Conduit's offensive stats is granted to the linked partner as a buff: the partner gains **+X% Damage and +X% Attack Speed** (starting split: the partner receives an amount scaled from the Conduit's own Damage and Attack Speed stats, so leveling the Conduit's "own" offense is really leveling the partner's). The Conduit does not benefit from this buff.
- **Material feedback:** when the linked partner kills an enemy, the Conduit gains a small material trickle (respecting vanilla's shared purse: this is a personal pickup bonus layered on top, not a second economy, see [[Brotato_Reference]]). This makes feeding the carry the Conduit's own way to farm.
- One sentence for a first-timer: "Stay linked to your partner and your damage becomes theirs."

**Weaknesses the partner must cover:**
- Low personal damage and attack speed: the Conduit cannot clear a wave alone. The partner is the team's kill button.
- Fragile-by-position: to hold the Link the Conduit must stay near the fight, but it is not a tank. The partner must keep space clear around it or peel for it.
- If the Conduit goes down (see [[Revive_System]]), the Link drops and the partner instantly loses the buff, a felt power cliff mid-wave. Protecting the Conduit is protecting your own damage.

## Team synergy
- **On-hit and high-attack-speed partners:** every extra hit carries the buff, so attack-speed carries (SMGs, fast melee) scale hardest. The Conduit's +Attack Speed transfer compounds with theirs.
- **Life-steal / sustain partners:** pushing the Conduit's damage into a life-steal build turns raw output into survivability, letting the pair overextend on purpose for a rescue story.
- **Crit / burst partners:** the Damage share raises the ceiling of big single hits.
- **Explicit non-synergy (kept out of v1 for simplicity):** the buff applies to the linked player's own weapons only, not to their turrets/minions. Engineer-style summon scaling is a tempting v2 lever but would need its own readability and balance pass; logged as an Icebox thought, not built.

## Readability (pillar 2)
- The **Link beam** renders in the Conduit's fixed player-identity accent color (defined in [[Art_Style_Guide]], reserved, never a danger hue). It is a thin, steady, gently pulsing tether, visually calm. It must never read as a laser, a chain-attack, or an enemy tether.
- The **buff aura** on the linked partner is a soft, low-contrast ring in the same accent color: present enough to confirm "you are empowered," quiet enough to never compete with danger telegraphs.
- **Degrade gracefully:** if many effects stack (both players popping, a crowded wave), the Link thins rather than thickening, and the buff aura is the first thing to dim. Critical danger telegraphs always draw above it (draw-priority per [[UX_Readability_Standards]]).
- Colorblind safety: the Link is backed by shape and connection (a literal line between two known-position potatoes), not color alone, so friend/foe is never carried by hue.

## Balance intent
Tuned for the couch duo, not the top 0.1% (per [[Non_Goals]]). Target: a linked pair's **combined** offensive output lands roughly at "two solid solo characters," but front-loaded onto the carry. The point is not raw power, it is the coordination tension the front-loading creates: one player becomes precious, one becomes the muzzle, and both feel the swing when they separate. If early playtests show the Conduit feels like pure chore with no personal agency, the material-trickle and the +Speed are the first knobs to raise so the Conduit still has a fun job (reposition, feed, survive).

## Co-op count note (ADR-006)
Design center is 2. In 3 to 4 players, v1 keeps it simple: the Link auto-targets the nearest ally and can only empower one at a time, so the Conduit must choose a horse by positioning. A player-chosen Link target (aim/cycle to pick who to buff) is a clean v2 upgrade and is logged as an Icebox thought, not built in v1.

## Interaction with other Phase 1 slice pieces
- **Revive:** the Link dropping on down-state (above) ties the archetype directly into the signature revive beat. No new rules needed; it falls out of the two systems coexisting.
- **Co-op enemy (Bulwark, see [[Bulwark_Flanker]]):** the Conduit is a natural "bait" in the flank puzzle: it holds position and Link while the empowered partner circles to the exposed back. The two Phase 1 pieces already teach each other.

## Data / state model
Per-player, never assume player 0. Conduit-owned state: `link_target_id` (or none), `link_active: bool`, `linked_stat_snapshot` (the Damage/Attack-Speed amounts currently being transferred), `in_range: bool`. The buff on the partner is stored on the partner keyed by `source_conduit_id` so multiple sources (future) never collide. Fail soft: if Link logic errors, drop the Link cleanly (no buff, no crash) rather than freezing either player's stats. Online: `link_target_id`, buff values, and the material trickle are host-authoritative; the beam is a cosmetic prediction on each client that snaps to the host's truth.

## Pillar Test
- [x] **Coordination:** the entire kit is the partnership; it is deliberately weak solo. Strongest possible yes.
- [x] **Readability:** the friendly-coded Link and quiet aura stay out of the danger channel; beam clutter in a crowd is flagged as a build-time risk to watch, not a design flaw.
- [x] **Story:** "keep the Conduit alive and close" manufactures protect-the-VIP panic and huge shared power spikes. Yes.
- [x] **Seamlessness:** abstract-noun name in the vanilla set, vanilla stat grammar, a tether beam is well within engine reach; must match vanilla character-select framing exactly. Yes.
- [x] **Simplicity:** "stay linked to your partner and your damage becomes theirs." One sentence. Yes.
**Result: PASS.**

## Acceptance criteria (testable in a real 2-player run)
- [ ] Feels clearly distinct from any vanilla character: playing it is "feed the partner," not "shoot things."
- [ ] A partner build measurably benefits while linked (visible Damage and Attack Speed uplift) and visibly loses it when the Link breaks (out of range, or Conduit downed).
- [ ] The Link beam and buff aura are readable with 100+ enemies present and never read as danger.
- [ ] Weak-solo is felt but not miserable: soloing the Conduit is clearly worse, yet not a soft-lock.
- [ ] All Conduit and buff state is per-player (verified in an actual 2-player session, not P1 only); a Link error fails soft with no crash and no frozen stats.
- [ ] Material trickle layers on the shared purse correctly, with no double-count or economy break.

## Implementation status (updated 2026-07-05)
The Link stat-transfer runtime is **built** (correcting the old "do not build until GATE 0" note, which contradicted ADR-015 and this spec's own "Transport-agnostic" header: content that only reads vanilla co-op state does not need the netcode RUN).
- **Built + verified:** `content/systems/conduit_link.gd` (runtime) + `content/systems/logic/link_logic.gd` (pure transfer/reconcile math). Per-tick recompute: read the Conduit's own Damage% / Attack-Speed% via `RunData.get_stat`, take a `LINK_SHARE_PCT` share, transfer to the nearest partner in range via `TempStats` (idempotent reconcile that cleanly hands the buff off when the nearest ally changes, and drops it when the Conduit is downed/out of range). Iterates players by id, never index 0. The math is unit-tested headless (14 cases in `content/systems/test_logic.gd`, 23/23 with Guard+Mend); the node parse-verifies in Godot 3.6.
- **Still gated (do NOT do blind):** registering the `CharacterData` (the character is DORMANT until then — do not register a half-character before its kit is verified in a 2p run + art lands); the visual Link beam + buff aura (art); the material-trickle-on-kill reward (needs the partner on-kill signal wired); and all balance tuning (`LINK_RANGE_PX`, `LINK_SHARE_PCT`) which is a 2-player playtest job. Registration is a trivial data step once verified: the stat bias above + `starting_weapons`/`starting_items`, added through `content/registry.gd`.
