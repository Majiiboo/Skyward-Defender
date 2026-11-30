# One weapon per hero (2026-11-30)

Branch `worktree-agent-a3a6f658f5e08a655`. This file first described "one signature weapon with four firing
modes" for the six new heroes; the owner then decided ONE WEAPON PER HERO for all twelve, and that is what
is built and described here. The four-modes work is gone except for what carried over (Orbit's sniper round,
the five twists, the names).

## What changed for the player

- Every hero carries the one weapon he was designed with. There is no pistol / twins / rifle / cannon to
  switch between, nothing to unlock, no row of four tiles.
- The weapon grows: its level, three EVOLUTIONS at Lv.10 / 20 / 30 that change what it fires, three chip
  slots, mastery. The Weapon page shows one big weapon, its three evolutions (locked ones dimmed with their
  level), the chip slots, mastery, Try, Upgrade, and the Specialty weapon with its rule.
- The Specialty weapon opens when the hero reaches LEGENDARY (it was: all four weapons at mastery step 3).
- A save from before: everything spent on the weapons a hero loses comes back, his one weapon takes the
  highest level he had on any of them (see "Older saves").
- Each hero's element now shows on the weapon he keeps (see "Elements").

## The twelve weapons and how each grows

Underneath, a weapon still has a class (it decides the shot's shape, the level steps, chip pace, mastery
key), so the fight and old saves keep working. `Arsenal.SETS` holds the one class a hero has.

| Hero | Weapon (class) | Lv.1: what it fires | Lv.10 | Lv.20 | Lv.30 |
|---|---|---|---|---|---|
| Rook | Ion Pistol (sidearm) | Quick energy bolts, every 5th charged (x3). BUILD-UP: each hit on the same bug hits 5% harder, six deep | Quick charge: every 4th bolt charged | Lance shot: charged bolts fly through every bug | Prism: a bug killed by a charged shot bursts into bolts |
| Sparks | Arc Welders (twin) | Pairs of ball lightning; every 3rd arcs to a second bug | Packed shots: they burst and slow the bugs around | Third hand: every other volley a third shot | Overvolt: arcs jump to one more bug |
| Frost | Frost Sprayer (main) | A steady short-range stream that slows | Ice lock: now and then it freezes a bug solid | Deep freeze: slows twice as much, freezes twice as often | Frostbite: slowed bugs take 25% more |
| Hollow | Pulse Cannon (heavy) | Slow black orbs that burst and pull bugs in. DRAIN: a shell that lands heals him 0.4%, each bug in the blast 0.1% | Wide blast: a third further | Full blast: the blast hits as hard as the shell | Singularity: pulls three times as hard |
| Nyx | Dread Rifle (main) | NEW: bursts of three shade blades (not a stream; Ember keeps the stream). The last blade of every 4th burst MARKS its bug: every hit on a marked bug is a crit | Four blades: bursts of four | Long blades: they fly on through a bug, marks last longer | Dread: a marked bug is slowed |
| Ember | Sun Thrower (main) | A stream of fire that sets bugs burning | Hotter flame: burns twice as hard | Flashover: the fire leaps to a bug nearby | Scorch: burning bugs take 25% more |
| Orbit | Longshot Rifle (main) | One sniper round about every second, through every bug in its line; its shock hurts the bugs beside its path. FOCUS: a bug already hit or caught by the shock takes more from the next round | Steady hand: every 4th round charged (+60%) | Splinter round: the first bug struck bursts into five feathers | Unblinking: every 3rd round a sure crit |
| Patch | Junk Hopper (heavy) | A gear that rolls through the first bug and bursts into shrapnel on the second, with four loose nuts and bolts thrown wide; every 3rd gear knocks a coin loose | Big gear: rolls through two | Saw teeth: what it rolls through takes half again | Scrapyard: four more pieces of shrapnel |
| Tundra | Berg Cannon (heavy) | A slow, huge ice shell: a wide blast that chills, then a ring of eight icicles | More icicles: twelve | Long icicles: they fly on through a bug | Glacier: four more icicles |
| Inkwell | Ink Sprayer (main) | A stream that coats (slowed, +15% damage taken); every 14th bolt leaves a short puddle that slows | Thick ink: slows 40%, puddles more often and wider | Blinding: a coated bug cannot shoot | Tar: coated bugs take another 10% |
| Mirage | Foxfire Pistol (sidearm) | Wisps that curve toward a bug, every 5th charged; every 3rd shot is fired again by a decoy beside him, and what the decoy hits burns in ghost-flame | Quick decoy: every 2nd shot | Two decoys: one on each side | Split tail: a charged wisp splits into two seekers |
| Blaze | Sunfire Gauntlets (twin) | Each forearm throws a short, wide fan of two flame-claws (340 px); every 3rd claw sets its bug alight and shoves it back | Long claws: a fifth further | Fifth claw: every other volley | Maul: every claw scorches and shoves |

The Lv.10 / 20 / 30 steps are also the weapon's own chips (as before): they are live while their chip sits in
a slot, and the page rings the ones that are live. Changed or new in this work: Nyx (all four), Orbit (all
four), Frost (Lv.10 and 20 swapped so the visible freeze comes first), Inkwell Lv.10, Mirage Lv.10 and 20,
Blaze (all, with the fans), Rook's and Hollow's Lv.1 element effect. The small steps at Lv.5 / 15 / 25 are
plain numbers; Orbit and Nyx have their own (a longer nozzle means nothing to a sniper or to blades).

## Elements on the one weapon (tools/dev/elements_check.gd, stage 12, weapon Lv.20, 45 s)

Share of watched moments in which at least one bug carried the status.

| Hero | slow | freeze | burn | mark | build-up | drain | coat | ghost | blind | other |
|---|---|---|---|---|---|---|---|---|---|---|
| Rook | | | | | 10% | | | | | |
| Sparks | 29% | | | | | | | | | 70 arcs |
| Frost | 43% | 10% | | | | | | | | |
| Hollow | | | | | | 7% | | | | healed 30 times |
| Nyx | | | | 8% | | | | | | |
| Ember | | | 51% | | | | | | | |
| Orbit | | | | | 0% (see below) | | | | | |
| Patch | | | | | | | | | | coins, no status (as before) |
| Tundra | 56% | | | | | | | | | |
| Inkwell | 63% | | | | | | 55% | | 55% | |
| Mirage | | | | | | | | 60% | | |
| Blaze | | | 33% | | | | | | | |

Moved onto the kept weapon: Rook's build-up (was on the rifle), Hollow's drain (rifle and twins), Mirage's
ghost-flame (twins and ribbon; now on the decoy's shot), Blaze's burn (big shot; now on every 3rd claw).
ORBIT reads 0%: his focus only shows on a bug that survives a round or its shock, and at these stages with a
Lv.20 rifle nothing does (also 0% at stage 30). It is there on tough bugs and bosses (his boss fights are the
fastest of the twelve). If the owner wants it seen on ordinary bugs, the round would have to hit less hard.

## Balance (balance_sim, human player, auto kit, 4 runs a cell)

Stage time / lowest shield / seconds in the boss fight. All fights were won except where noted.

| Hero | Lv.20, stage 20 | Lv.20, stage 30 | Lv.10, stage 20 | Lv.10, stage 30 |
|---|---|---|---|---|
| Rook | 217 s / 53% / 34 | 211 / 73% / 33 | 240 / 35% / 43 | 187 / 30% / 48 (3 of 4) |
| Sparks | 217 / 68% / 50 | 255 / 59% / 80 | 246 / 59% / 71 (3 of 4) | 261 / 63% / 80 |
| Frost | 218 / 74% / 36 | 229 / 81% / 46 | 265 / 25% / 68 | 258 / 65% / 64 |
| Hollow | 204 / 82% / 36 | 194 / 89% / 27 | 248 / 57% / 69 | 255 / 67% / 76 |
| Nyx | 203 / 81% / 32 | 224 / 80% / 49 | 262 / 47% / 72 | 262 / 64% / 71 |
| Ember | 205 / 82% / 28 | 219 / 71% / 33 | 215 / 48% / 29 | 250 / 59% / 47 |
| Orbit | 224 / 68% / 25 | 214 / 71% / 21 | 245 / 37% / 38 | 236 / 25% / 39 |
| Patch | 195 / 86% / 28 | 233 / 63% / 60 | 227 / 73% / 54 | 272 / 49% / 93 |
| Tundra | 207 / 81% / 38 | 194 / 87% / 26 | 223 / 69% / 49 | 230 / 72% / 55 |
| Inkwell | 217 / 69% / 37 | 239 / 73% / 52 | 281 / 48% / 87 | 242 / 26% / 87 (3 of 4) |
| Mirage | 189 / 79% / 34 | 205 / 80% / 43 | 212 / 81% / 50 | 237 / 74% / 68 |
| Blaze | 217 / 86% / 30 | 240 / 77% / 38 | 234 / 72% / 39 | 260 / 70% / 56 |

At Lv.20 the stage times sit between 189 and 255 s (mean about 215, so roughly plus or minus 12%, Sparks at
stage 30 the slowest). Four runs are noisy: the same weapon measured twice moved by up to 10 points of
shield and a quarter of the boss time. Lv.10 at these stages is an under-levelled weapon, so it is harder for
everyone; the spread is wider there (Orbit, Rook, Frost and Inkwell let the shield fall lowest).

What I changed to get here (numbers in battle.gd `HERO_WPN` / `ELEM_WPN`):

- Orbit's first sniper round (4.4, no shock) lost stage 20 every time: a round a second kills one bug a
  second. It now does 3.2 with a shock of 68 px at 95% beside its path; wins 4 of 4, shield 68 to 71%.
- Sparks' welders were the weakest weapon before this work too (stage 30: 289 s, shield 40%, boss 109 s).
  0.52 to 0.64 a bolt for him.
- Blaze's fans as first built (0.31, 300 px, wide) were the weakest (shield 49%, boss 57 s); now 0.44, 340 px,
  tighter: 217 s / 86% / 30 s.
- Patch's gear 2.2 to 1.95 because of the four loose pieces (12% of the gear each).
- Mirage 0.76 to 0.6 (the decoy fires every 3rd shot again at half, plus ghost-flame).
- Rook 0.8 to 0.76 (the build-up). Nyx 0.56 a stream bolt to 0.84 a blade, three blades every 0.45 s (the
  same 5.6 a second), marks cut back twice because on one tough target they made almost every hit a crit.
- Tundra 2.4 to 2.2 (wider blast 68, chill, slower shell). Inkwell unchanged (puddles only).

A second measure, the Try window's firing range (tools/dev/range_dps.gd: no cards, weapon Lv.20, damage a
second on one target that never dies / five that never die / real targets that come back):

| Hero | one | five | real targets | | Hero | one | five | real targets |
|---|---|---|---|---|---|---|---|---|
| Rook | 24 | 30 | 18 | | Orbit | 30 | 47 | 17 |
| Sparks | 32 | 46 | 25 | | Patch | 37 | 60 | 24 |
| Frost | 25 | 25 | 21 | | Tundra | 18 | 36 | 22 |
| Hollow | 16 | 20 | 17 | | Inkwell | 19 | 20 | 18 |
| Nyx | 39 | 49 | 22 | | Mirage | 26 | 28 | 22 |
| Ember | 27 | 28 | 23 | | Blaze | 21 | 35 | 22 |

On real targets they sit between 17 and 25. On a target that never dies Nyx (marks) and Patch (the gear
rolling through the same target) read high; in real fights neither stands out.

## Older saves: four weapons become one (Arsenal.to_one, once, flag "one_weapon")

For every hero: his one weapon takes the highest level any of his four had (never over his step's cap);
general chips from a lost weapon move into free open slots of the kept one, the rest simply stay owned; the
kills of the lost weapons are added to the kept weapon's mastery; an equipped class that is gone falls back
to his weapon. Paid back: the coins, parts and materials of the lost weapons' levels, their unlock prices,
and the coins of their bought mastery steps.

ONLY WHAT WAS REALLY SPENT (the economy review's warning): the very first arsenal copied the old shared
weapons' levels to every hero for free. So (a) a hero the player does not own is paid nothing; (b) a lost
weapon of the same class and level as one already paid back for another hero is taken to be that free copy
and paid nothing; (c) an unlock price comes back only where his hero level could have bought it; (d) the
coins are capped at 200,000 over the whole save. A player who really took the same class to the same level
on two heroes is paid for one of them: rare, and the safe side. Every write of the arsenal before the fold
keeps the old block aside, so nothing can be lost by order of calls. What was paid is left in the save as
"weapon_refund" {coins, parts}. Smoke covers: a save with all four levelled, a read and write before the
fold, a first-migration save with copied levels, a level over the cap, a save from before the arsenal.

## Places that assumed a stream or four weapons, and what I did

| Place | Decision |
|---|---|
| battle `_shot_shape` | from `Shots.shape_of(hero key, class)`: Orbit "lance", Nyx "pellet", the rest the class shape |
| `_weapon()` rate per level | a lance turns it into damage (the one-a-second beat stays); others as before |
| `_weapon()` Lv.25 "wider" | also a fatter round (Orbit) and broader blades (Nyx) |
| Burst Fire | lance and blades behave like the pistol (follow-up shots); the card text falls back to the pistol's lines, which fit |
| Ricochet, Hunter Swarm "every 3rd / 10th of a stream" | lance and blades count as single shots |
| stream effects on hit (ramp, drain, mark, focus, coat, ghost, haze) | only for real streams; Rook, Hollow, Orbit, Nyx get theirs through `ramp_hit` / `drain_hit` / `mark_every` |
| the stream ribbon, ray and cone drawings | not drawn for a lance (it draws its own tracer, `Shots._draw_lance`) |
| Chips "main x3" | Orbit's rifle counts at 0.3, Nyx's at 2.0 (`Chips.RATE_HERO`); the Drill chip does nothing extra on a round that already pierces |
| WeaponSteps main steps and forms | Orbit and Nyx have their own |
| Mastery main step 5 "every 4th bolt pierces" | Orbit: "Fire rate +10% and crits hit 20% harder" |
| manual fire | the sniper holds his round up to 0.45 s for a bug to cross his sights |
| speed | 760 px/s: at 1100 the round stepped over small bugs at 30 frames a second |
| Arsenal.ORDER users (events, balance_sim, modes_check, smoke) | tiny edits: the hero's one class; the Glass Arsenal week is "Ember and her fire stream" |
| run_map.gd lines 1954 and 1991 (NOT mine, not edited) | they ask `Shots.shape(class)` for the card texts; for Orbit and Nyx that still says "stream". One-line fix each: `Shots.shape_of(Heroes.style_of(hero), class)` |
| goals.gd, unlocks.gd, hints.gd | nothing in them listed four weapons; no change needed |
| loadouts.gd | a kit that stored another class simply leaves his one weapon in hand; no change |
| economy_check.gd | prints the old "2nd / 3rd / 4th weapon" line with empty lists; harmless, not edited |

## Mastery pace (not changed: for the owner)

One track per hero's weapon: 60 / 200 / 500 / 1,200 / 3,000 kills, 400 to 15,000 coins. A stage from 20 on
has 350 to 600 bugs, so with every kill on one weapon all five steps are in by about stage 20, and the last
step takes 5 or 6 stages. Proposed if that is too quick: 150 / 500 / 1,500 / 4,000 / 10,000 kills (the last
step then lasts about 20 late stages), prices as they are.

## For other builders (described, not edited)

- The hero ASCEND moment: when the new step is Legendary (`Arsenal.SPECIAL_STAR`), add one line:
  "Specialty weapon unlocked: <Arsenal.special(hero).name>. Fit it in a chip slot on the Weapon page."
- Home: if the save has "weapon_refund", say once "Every hero now carries one weapon. Paid back: N coins
  and parts" and erase the key.
- run_map.gd card texts (above).

## Pictures to ask the artist for (per new hero, two each)

Until they arrive the Weapon page shows the borrowed picture of that class and the fight the borrowed pieces.

| Hero | Fight, seen from above (muzzle up) | Weapon page, side view (muzzle up) |
|---|---|---|
| Orbit | `orbit_top_weapon`: the long thin sniper rifle | `orbit_side_weapon` |
| Patch | `gizmo_top_weapon`: the pipe launcher with its hopper of nuts and bolts | `gizmo_side_weapon` |
| Tundra | `tundra_top_weapon`: the short fat cannon | `tundra_side_weapon` |
| Inkwell | `inkwell_top_weapon`: the ink sprayer, tank and nozzle | `inkwell_side_weapon` |
| Mirage | `mirage_top_weapon`: the slim curved pistol | `mirage_side_weapon` |
| Blaze | `blaze_top_weapon`: one short wide-mouthed forearm blaster (the code mirrors it for the other arm) | `blaze_side_weapon` |

Same size and framing as the first six heroes' weapon pictures (about 1024 px tall, plain black background).
The side view is picked up by name as `heroes/<id>/side_weapon.png`. The top view goes to
`heroes/<id>/fight/top_<class>.png` (main / heavy / sidearm; twin uses the sidearm name).

## Not checked

- Nothing on a phone. The new sounds and recoil of the sniper round are unheard and unseen in motion; the
  round, the decoy, the fans and the blades were seen only as far as the Try window capture of Nyx.
- Stages other than 20 and 30; AUTO; Elite; the special modes with the new numbers.
- modes_check: only the twelve Try cases and seven hero cases were run (all passed), not the whole list.
- Levels 30 (the capstones) were not swept.
