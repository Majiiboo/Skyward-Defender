# Core tap: one tap, two timers (freeze cycle, LONGEVITY-MAP.md)

Built 2026-12-04, as you and Luna decided. Not on a phone yet.

## What changed
- **The round ability button bottom left is gone.** You tap the glowing core instead.
- **One tap fires both layers, and each has its own timer:**
  - **Your hero's move** fires whenever its timer is full. It works from stage 1, as before, and keeps every cooldown cut (buildings, Lab, cards, talents, chips). It still bursts from the hero.
  - **The base layer** joins the same tap whenever its own timer is full. It works from stage 7, as before. This is the Core Pulse: the wall, the stun, Pod 1's extra and the theme bonus. It still rolls out from the core.
  - If only one timer is full, the tap fires just that one. The other keeps charging.
- **Two rings round the core, no text.**
  - The inner ring is the hero's move, in his element's colour.
  - The outer ring is the base layer. It is in the base's colour while charging and gold when full.
  - Both full: the core breathes with a bright gold glow.
  - One full: a steady glow (the hero's colour, or gold for the base).
  - None full: the core's light is dimmed.
- **Theme bonus on the core now grows:**
  - 2 buildings of a theme add a small taste of that theme's power: 25% strength.
  - 3 buildings add a strong taste: 50% strength.
  - 4 buildings give the full power, as before. It still replaces Pod 1's extra.
  - The taste comes on top of Pod 1's extra. Only one theme gives a taste: the one with the most buildings fielded.
  - Starfall cannot half-clear the screen, so its taste takes health from every bug instead: 10% (2 buildings) or 20% (3 buildings).
- **The tap is snug to the core** (38 px). A touch that starts as a drag (steering the hero) never fires it. A phone sends each touch twice (once as a touch, once as a mouse click); that pair counts as one tap. A second finger can tap the core while the first steers.
- **AUTO taps the core.**
  - When the hero's move is ready, AUTO taps on a crowd or a boss, as before.
  - When only the base is ready, AUTO taps when the shield is low and bugs are close, as before.
  - Whatever else is ready joins that tap, exactly as for a person.
- **The stage-1 ability lesson now points at the core.** Luna's hand and the gold rings are on the core.
- **The Wingmate's small ring now circles the hero.** The Wingmate is still switched off; this only keeps it working if it is ever turned on.
- **Words:**
  - Core tab: "Tap the core: your hero's move fires, the base adds on top". A theme taste shows as "+ Bastion Burst, small/strong".
  - Unlock cards: "Your hero's big move: tap the glowing core." and "Your core tap now also shields the base and stuns enemies near it."
  - Settings, Left-handed: "Moves AUTO to the left." (only AUTO moves now)
- **Modes:** where the pulse is off (the "no pulse" bounty, the "Base offline" twist, before stage 7), the tap still fires the hero's move. The "no ability" bounty fires the pulse alone. The Try window is unchanged.

## Numbers before / after
| | Before | After |
|---|---|---|
| Hero move cooldown | 40 s base, all cuts | same |
| Pulse cooldown | 70 s, all cuts | same |
| Buttons on the fight screen | ability (bottom left) + core | core only |
| Theme with 2 / 3 buildings | stat bonus only | stat bonus + 25% / 50% taste of its power (first guess) |
| Theme with 4 | its power | same |

The taste numbers are first guesses for the big balance pass: `CORE_THEME_K` and `CORE_STAR_HP` in battle.gd.

## Checked
- The quick check passes (SMOKE OK), with 23 new checks in one block:
  - One tap with two timers.
  - Each layer firing alone.
  - The no-pulse and no-ability bounties, the Base offline twist, and the early stages.
  - A click, a touch with its mouse copy (in either order), a drag, a drag that ends on the core, a tap beside the core, and a second finger tapping while the first steers.
  - Theme tastes at 2 and 3 buildings, and none with 4 or with 1.
  - The new words.
- The long check passes: MODES OK, 78 of 78.
- The stage-1 lesson test passes. The tap on the core ends the lesson and it is remembered.
- Real clicks pushed through the game window: a click on the core fired both layers, and a drag starting on the core fired nothing.
- Pictures in the scratchpad folder fz_caps/core:
  - rings_none_hero_base_both.png (the four ring states)
  - rings_both_breathing.png
  - rings_early_stage3_charging_full.png (before stage 7: the hero ring alone)
  - tap_sequence.png (one tap: the hero bursts, the pulse wave and Bastion taste roll from the core, bugs stunned)
  - lesson00000040.png (the hand on the core)
  - coretab00000059.png (the Core tab with a 3-building Fortress)

## NOT checked
- **Not on a phone.** It has not been checked by feel whether 38 px is easy to hit with a thumb but hard to hit by accident. Two-finger play has not been tried on a real phone either.
- **Balance:** the theme tastes add power to bases with 2-3 buildings of a theme. This was not measured with balance_sim; the big pass will measure it. The sims now tap the core too (one tap fires whatever is ready), so their numbers may move a little.
- The Wingmate ring circling the hero was not seen in a picture (the Wingmate is off).
- No picture is missing. Everything uses existing art, plus rings and glows the game already draws.

## Questions for you
1. Two heroes share a colour with the base (Rook's cyan is close to the Shield Generator's blue). The base ring turns gold when full, so they read apart. Is gold right for "base ready", or would you rather Luna paints a small base sign?
2. The theme taste: 25% / 50% of the full power. Too much, too little, or fine to leave for the balance pass?

## Fixed after review (2026-12-04, details in REVIEW-fz-corefx.md)
- A touch the phone takes away (gesture-bar swipe, notification shade, palm) no longer counts as a core tap.
- Old saves (yours included) that learned the old bottom-left button get the lesson once more, on the core, in their next campaign fight. The lesson is now remembered under a new name.
- Starfall with 3 buildings was about as strong against a boss as the full Nova Burst. Its small version now allows for Nova's longer wait, so 2 < 3 < 4 again.
- The outer (base) ring now has its own colour: dim gold while it fills, bright gold when ready. It is never the building's colour, so it never matches the hero's ring. A Solar hero's ring turns flame orange so it never looks like the base's gold.
- Before stage 7 (and wherever only one layer works), a ready hero move glows in the hero's colour, not gold. Gold now always means "the base is ready".
- Core tab: "Pod 1 is empty / no extra" no longer shows above a theme bonus line.
