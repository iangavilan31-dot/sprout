---
tags: [vision, experience]
type: foundational
status: locked
---
# Player Experience

> [!important] The [[Design_Pillars]] are how we decide. This file is what we are deciding **for**. Games are not remembered for their architecture. They are remembered for moments. Every feature must earn a moment.

## Prime directive
Two friends will not remember our netcode, our shop refactor, or our clean per-player state. They will remember the time one of them got latched by a Clinger with 2 HP left and the other one sprinted across the whole arena, weaving through a swarm, to free them one frame before the wave ended. That is the product. Everything else is plumbing that exists to manufacture that story.

If a feature is mechanically correct, passes all five pillars, and creates **no moment**, it is not done. Push harder or cut it.

## The feeling we are selling
Co-op Brotato should feel like:
- **Shared panic that resolves into shared triumph.** The screen is chaos, you are both one hit from death, and then you pull it off together.
- **"Did you SEE that?"** Reactions out loud, to each other, in the same room or over voice.
- **Earned trust.** By wave 10 you know your partner will catch you, and you play braver because of it.
- **Legible spectacle.** Hundreds of enemies, two players' effects, and you can still read every threat. Chaos you can surf, not chaos that kills you blind.

The feeling we are NOT selling: two people playing solo runs next to each other. Co-presence is not co-op.

## The Player Experience Test
Runs alongside the [[Design_Pillars#The Pillar Test|Pillar Test]]. Every feature spec answers these in a **Player Experience** section. A feature can pass the pillars and still fail here; if it does, redesign until it earns a yes on at least the first three.

- [ ] **Emotion:** what specific emotion does this create, and for which player (the actor, the partner, or both)?
- [ ] **Satisfaction:** is the payoff physical and immediate (a sound, a pop, a screen-read), not just a number moving?
- [ ] **Readability:** in the worst-case crowded wave, can both players parse what is happening in time to react?
- [ ] **Co-op moment:** does it create a beat two friends would retell later? Name the beat.
- [ ] **Instant legibility:** would two new players understand it the first time it happens, with no tooltip?
- [ ] **Funny / spectacle (bonus):** is there a "HOLY SHIT" or a laugh in here? Not required for every feature, but our best ones have it.

## The moments each system must manufacture
Concrete target beats. If the implementation does not produce these, it is not tuned yet.

- **Revive ([[Revive_System]]):** the cross-arena rescue. The downed player is tense but not bored (short, readable, hopeful). The rescuer feels heroic. The beat: "I got you, hold on, HOLD ON." Failure state must sting without feeling cheap.
- **Conduit ([[Conduit_Support]]):** the human battery. The support player watches their own numbers pour into their partner and sees the partner become a god. The beat: "dump everything into me, I'll melt them."
- **Anchor ([[Anchor_Tank]]):** the bodyblock. One player physically eats a hit meant for the other. The beat: "get behind me."
- **Medic ([[Medic_Healer]]):** the clutch top-off at 1 HP mid-swarm. The beat: "you're good, you're good, GO."
- **Relay Blaster ([[Weapon_Relay_Blaster]]):** the combo detonation. You mark, they pop it, the screen clears. The beat: the synchronized "NOW." Two players timing one explosion.
- **Bulwark ([[Bulwark_Flanker]]):** the pincer. Unkillable from the front, so you split and hit its back together. The beat: "flank it, I'll hold its face."
- **Clinger ([[Clinger_Latcher]]):** the rescue-or-lose gamble. Only the partner can free you. The beat above, in the prime directive.
- **Wishbone ([[Boss_Wishbone]]):** the coordinated crack. Both arms, same instant, or it heals. The Snap climax is the retold moment. The beat: the countdown you both feel.
- **Shared shop ([[Shared_Shop_Surface]]) / trading ([[Item_Trading]]):** the negotiation. "You take the damage, I'll tank" as a real, spent decision. The beat: gifting your partner the weapon that wins the run.

## How this plugs into the workflow
- Every new or revised feature spec includes a **Player Experience** section answering the test above (the [[Feature_Spec]] and content templates carry the block).
- Existing Ready specs are being retrofitted with the block; a spec without it is not considered current.
- At implementation time (not just design time), the question is: "did the moment actually happen when I ran it?" That judgment is part of [[Definition_of_Done]] and only fully closes in a real 2-player session.

## Tie with the pillars
Player Experience does not override the pillar tie-breaker (Readability > Seamlessness > Coordination > Simplicity > Story). A moment that muddies the screen is cut. But among features that pass the pillars, the ones that manufacture the loudest, most legible, most retellable moments win the roadmap. See [[Vision]] and [[Design_Pillars]].
