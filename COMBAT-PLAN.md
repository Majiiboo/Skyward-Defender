# Combat plan (design session 03): APPROVED by Rudy 8 Dec ("Approve as recommended")

Settled 8 Dec 2026 between ChatGPT (design), Luna (art) and Claude (code), from Rudy's brief: combat, power cards,
base and drone are where the fun comes from; it must be "fun, cohesive, and easy enough that you get it and
seamlessly keep playing"; it must never hinder, stop or block the player or leave him not understanding things.
Rudy approved the plan and the four decisions as recommended (section 5). Build status is tracked in IMPLEMENTATION-QUEUE.md. Standing rules kept: no new text on the fight screen; difficulty by more enemies, not harder
hits; no passive healing; cards are for the hero, the base is a loadout; AUTO never safer than hand play; no new
systems (polish milestone).

Luna's line for the bible: "In combat, light is information: filled light is yours, hollow light is coming for you,
and the base's light is its health."

## 1. What today's fight really does (measured in the code of dev482, each claim re-checked)

| # | Finding | How bad |
|---|---|---|
| F1 | Card picks flood the fight: from stage 10 the game stops six times in the first 25-30 seconds; 13-15 stops a stage; about 36 stops in a new player's first 8.5 minutes. | Critical |
| F2 | Coming back from a pick is unsafe: the fight is live the instant a card is tapped, with no grace. | Critical |
| F3 | On AUTO the fight still halts and waits for every card pick. | High |
| F4 | Evolutions cannot be understood in the fight: the recipe lives only in the card book; two wordless badges; the EVOLUTION title can no longer appear; "hold to read more" shows nothing more. | High |
| F5 | The base is what loses fights (no hero deaths in any simulation) and the player cannot read it: one 2-pixel orange arc that never changes; no sound, no edge flash for base hits. | Critical |
| F6 | The base dies in one frame: BASE LOST fades in over a base that still looks whole. | High |
| F7 | Planet-boss warnings last 0.2-0.3 s instead of the intended 0.6 s (0.13-0.2 s on the x1.5 speed button). | Critical |
| F8 | Stages 1-5 are thin by accident and cannot be lost; stage 6 triples the bugs; a fresh kit wins stage 7 two in six and stage 8 none in six; a lost stage gives no Fuel back. | Critical |
| F9 | Core Pulse, supply crates and gems are never taught; Core Pulse makes no sound when ready. | High |
| F10 | The next wave comes 0.12 s after the last: never a breath; nothing marks a wave cleared; a tough bug dies like a scout; the boss phase is 1-3 bugs for two minutes. | High |
| F11 | Your own things vanish: the drone is tiny and unmarked; seven of nine buildings show nothing when they act; 40-70 damage numbers at once. | High |
| F12 | The paid card refresh spends crystals on one tap, no confirm. | High (trust) |
| F13 | Our two test kits disagree about stage 12: one is out of date. | Critical for measuring |
| F14 | Danger warnings are painted on the bottom layer: the hero's glow, explosions and damage numbers can cover them; no shape or colour is reserved for danger. | Critical |

Already good, keep: the stage-1 opening (slowed rush, Luna's hand, no words); the card itself (three big picture
cards, 8-14 words); taking an evolution (card flies into the hero, burst, pose, own sound); the NEW ENEMY cards that
do not stop the fight; the Core Pulse blast, shield shatter, boss entrances; one gold action on the end screens.

## 2. The plan: five passes, a real play test by hand after each

**Pass 0, a trustworthy baseline.** Fix the out-of-date test kit; record today's timings, outcomes and card
progress; Rudy plays by hand on the phone and we listen to the sound for the first time.

**Pass 1, read and respond (fairness and trust).**
- One warning layer just under the HUD; danger is always HOLLOW with a dark outline and only danger shrinks inward;
  your own effects are filled light. Enemy shots: dark core, bright rim, a tail; pickups soft and sparkling.
- The hero always readable inside his own effects (thin dark outline). Damage numbers summed and capped near 20.
- The base readable: a thick hull arc that turns orange then red, a notch at half; base hits answer at the BOTTOM of
  the screen (hero hits answer round the hero) with their own sound; Luna's cracks, smoke and windows going dark; a
  gentle critical light (not a fast flicker). The edge flash is an event, never a constant frame.
- A 1-1.5 second base fall before BASE LOST (outcome already decided, nothing more can be lost in it).
- Boss warnings last their 0.6 s in real time, tied to when the attack lands.
- Core Pulse: charging, a steady unmistakable READY with a sound and a buzz, fired; kept at the core so it never
  looks like danger. The white full-screen boss flash softened.
- The paid refresh asks to confirm with its price (free refreshes stay instant).

**Pass 2, make combat feel good.**
- End the pick flood: fewer stops (targets to test: 2 on stage 1, 2-3 on stage 2, 3-4 on stage 3, about 5-8 from
  stage 10) WITHOUT cutting the power the cards give: several earned picks shown in one stop. Play starts at once.
- A safe return from every pick: about half a second to get the thumb back, no damage in it, cannot be abused.
- A breath of 0.6-1.0 s after a real wave, with a small wave-cleared sound; bigger deaths for bigger enemies, tinted
  by who made the kill; escorts trickling through boss fights; bosses in readable phases.
- Sound judged by ear; phone buzz only on hero hit, base hit, Core Pulse and evolution; hit-stop only on those.
- The drone marked (a thin ring in the hero's colour, an eye-light on its target) and each building's action given a
  visible spark, but only for things that really happen (no animation that implies a power it does not have).
- New enemy behaviours first appear with room around them before joining a crowd. No slow motion for enemies.
- Stages 1-8 smoothed: the accident in stages 1-5 fixed and re-tuned so pressure rises instead of jumping at 6.

**Pass 3, discover and master.**
- On the pick screen only, with the card pictures we own: the third pip shows the evolution it leads to; a small
  recipe hint only when the card feeds an evolution you can reach; holding a card shows A + B = C in pictures; the
  EVOLUTION title returns when one is on offer.
- The evolution moment refined, not rebuilt: keep the card flight, burst and pose; add a short hush and the new
  weapon firing one signature volley; afterwards every shot is visibly the evolved weapon. Skippable.
- A first evolution reachable by about stage 3-4, by guiding which cards are offered early (earned, not handed out).
- One lesson each for Core Pulse, the first crate and the first gem, in the stage-1 pattern (the world slows, the
  hand points, any touch skips), spaced apart. This is the only slow motion in the plan.
- Measure whether cards really give different ways to play, and how AUTO compares with playing by hand, before
  changing AUTO or removing weak cards.

**Pass 4, continue the journey.** Victory hides the fight behind it; defeat shows what broke through, pictured
large, only where the game truly knows, with one real next step read from the fight.

## 3. Cut or deferred
Manual-only rewards; slow motion for enemies; custom card decks; an encounter director; a reserved danger colour;
new base-theme mechanics; painted evolution sets (until the code version has been judged).

## 4. Art from Luna (little, by design)
Two dome crack overlays, one smoke wisp, one hostile-shot sprite (dark core). A base-fall burst only if the reused
shield shards read flat. Everything else is code, tuning and art we already own.

## 5. Rudy decided 8 Dec: all four YES, as recommended
1. A lost Campaign stage gives Fuel back: 2 of 5, on uncleared Standard Campaign stages only (check for abuse).
2. On AUTO a card picks itself after 3 seconds (never spends crystals; the player can still pick first; no auto-pick in manual).
3. Warnings keep their full real time on the speed button.
4. A first evolution reachable by about stage 3-4, earned through the cards offered, never handed out.

## 6. Not checked by anyone
A phone in the hand, a thumb over the buttons, sound, the other 17 heroes (every number used Rook), the other modes.
