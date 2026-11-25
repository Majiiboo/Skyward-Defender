# Heroes and weapons against the crowd, and the test player's kit (dev369, 2026-11-25)

284 fights by the test player, all by hand ("human"), none on AUTO, none on a phone.
Two things changed: the way the test player builds his kit (the test tool only), and one number on the rifle.

"Shield low" = the lowest the base shield got in a fight (100% = never touched, 0% = gone and the hull
was taking hits), averaged over the fights; the worst single fight is in brackets.

## What matters

1. **The "walls" at stages 35 and 50 were the test player's kit, not the game.** The old kit was rebuilt
   from nothing for every stage and paid a hero ascend first, so at stages 13, 22, 35 and 50 it lost 2 to
   10 weapon levels and one or two levels on every building. Now he plays the stages in order and keeps
   what he bought. Stage 50 went from 8 wins of 12 (shield low 16%) to 6 of 6 (52%); stage 35 from 2 of 3
   to 6 of 6.
2. **The launcher is far ahead of the other three weapons, for every hero and at every stage:** 35 fights,
   35 won, shield low 60 to 91%, where the pistol and the twin pistols sit mostly between 30 and 67%.
   Not changed (see section 4).
3. **The rifle was the one weapon that fell behind late, and I changed one number on it.** Level with the
   pistol at stage 20, but from stage 45 it lost fights the pistol won (Frost at stage 55: 0 of 3). It now
   fires a little faster with every weapon level. Stage 45 is back in the pack for all three heroes; stage
   55 is better but still its weak spot.
4. **Legendary is out of reach by stage 60 on the coins the game really pays**, unless the player starves
   his weapon and base. The smoothed test player has 28,000 of its 40,000 coins saved at stage 60. The old
   kit only "had" Legendary at stage 50 by dropping ten weapon levels. Worth a look at the price.
5. **Three fights a cell is too few.** The very same fight (Rook, pistol, stage 20) gave a shield low of
   67%, 19%, 8% and 37% in four sets. Read the tables for wins and losses and for gaps over about 30 points.

## 1. The test player's kit, before and after

How he spends now: after every stage, half of the coins he just earned are the hero's (his next level;
at his level cap they are saved for the ascend, which he takes when the savings cover it), the other half
is for the weapon and the base, which take turns (one weapon level, then the cheapest next building
level). A new building is bought the moment a slot is free and his whole wallet covers it. Same income
as before to the coin (the tool checks it), same real prices.

Hero step: Common, Uncommon, Rare, Epic, Legendary. Buildings: Shield Generator, Repair Bay, Armory, Med Bay.

| Stage | BEFORE: hero, weapon, buildings | AFTER: hero, weapon, buildings | After: coins not spent (saved for the ascend) |
|---|---|---|---|
| 5  | Lv.5 Common, 2, none        | Lv.4 Common, 3, none        | 76 |
| 10 | Lv.10 Common, 4, 2-2        | Lv.9 Common, 4, 2-2         | 578 |
| 15 | Lv.15 Uncommon, 5, 2-2-2    | Lv.11 Uncommon, 6, 3-2-2    | 722 |
| 20 | Lv.20 Uncommon, 9, 3-3-3-3  | Lv.19 Uncommon, 9, 3-3-3-2  | 1,383 |
| 25 | Lv.28 Rare, **8**, 3-3-3-3  | Lv.20 Uncommon, 12, 4-4-3-3 | 6,228 (5,639) |
| 30 | Lv.30 Rare, 13, 4-4-4-4     | Lv.26 Rare, 14, 4-4-4-4     | 1,990 |
| 35 | Lv.33 Epic, **9**, 4-4-4-4  | Lv.30 Rare, 16, 5-5-4-4     | 5,518 (4,148) |
| 40 | Lv.40 Epic, 14, 5-4-4-4     | Lv.30 Rare, 18, 5-5-5-5     | 14,295 (12,117) |
| 45 | Lv.40 Epic, 20, 6-5-5-5     | Lv.36 Epic, 20, 6-6-5-5     | 2,395 |
| 50 | Lv.43 Legendary, **12**, 4-4-4-4 | Lv.40 Epic, 22, 6-6-6-5 | 8,225 (6,112) |
| 55 | Lv.50 Legendary, 16, 5-5-5-5 | Lv.40 Epic, 23, 7-6-6-6    | 21,796 (17,618) |
| 60 | Lv.50 Legendary, 21, 6-6-6-6 | Lv.40 Epic, 25, 7-7-6-6    | 30,168 (28,448) |

The drops in the old kit, stage to stage: 12 to 13 weapon 5 to 3. 21 to 22 weapon 9 to 6, buildings 4 to 3.
34 to 35 weapon 15 to 9, buildings 5 to 4. 49 to 50 weapon 22 to 12, buildings 6 to 4. (Smaller ones at 6,
11 and 19.) After stage 35 the weapon needed until stage 42 to get back to where it had been.
In the new kit nothing drops at any of the 60 stages, for any of the six heroes (I checked all of them).
The weapon climbs about one level every two stages. Rook ascends at stages 15, 26 and 42.

Two things to know about the new kit:
- At the stages the old kit was sound (8, 12, 20, 30, 45) the new one is nearly the same kit, so old and
  new numbers can be compared there. At 36 to 41 it is, on paper, a little weaker than the old one (he is
  still saving for Epic, which the old kit bought at 35 with the weapon's coins); at 60 it is Epic Lv.40
  with weapon 25 instead of Legendary Lv.50 with weapon 21.
- A switch for a player who puts his hero first: `SIM_HERO_SHARE=0.65` (two thirds to the hero) makes
  Rook Legendary at stage 56, with 3 to 4 weapon levels less all the way (17 instead of 20 at stage 45).
- Not counted, as before: what a hero costs to buy (Nyx 40,000 coins) and what a weapon costs to unlock
  (launcher 10,000). Every weapon gets the same level, so the weapon comparison is fair.

## 2. The new baseline (Rook, pistol, by hand)

| Stage | Won | Shield low (worst) | Hero health low (worst) | Seconds | dev369 said |
|---|---|---|---|---|---|
| 8  | 6 / 6   | 87% (65%) | 100% (100%) | 129 | 90% |
| 12 | 6 / 6   | 38% (0%)  | 73% (51%)   | 134 | 57% |
| 20 | 11 / 11 | 35% (0%)  | 88% (84%)   | 191 | 30 to 45% |
| 30 | 6 / 6   | 49% (0%)  | 91% (91%)   | 191 | 48% (dev361) |
| 35 | 6 / 6   | 28% (0%)  | 81% (55%)   | 158 | 35%, won 2 of 3 |
| 45 | 9 / 9   | 61% (29%) | 89% (76%)   | 136 | 81% |
| 50 | 6 / 6   | 52% (19%) | 90% (90%)   | 171 | 16%, won 8 of 12 (dev361) |
| 55 | 3 / 3   | 45% (23%) | 88% (84%)   | 146 | - |
| 60 | 6 / 6   | 56% (1%)  | 82% (77%)   | 150 | 57% |

(The first three fights of each stage, the "3 runs" line: 94, 44, 67, 69, 49, 78, 50, 57%, all won.)

How it differs from dev369:
- Every stage is won every time: 59 of 59. The hull was touched in 4 fights (stages 12 and 20) and never fell.
- Stages 35 and 50 are no longer walls. 35 is still the tightest stage (shield low 28%), but it is won.
- Stage 45 is not as soft as it read: 61% over nine fights (the 81% came from three).
- 8, 20, 30 and 60 read the same as before. From 12 to 60 the pressure is now fairly even: the shield
  drops to between a quarter and two thirds, then recovers. The hero is never in danger.

## 3. Heroes and weapons, stages 20 and 45

Each cell: won, shield low (worst), hero health low, seconds. The rifle rows are from BEFORE the change.
Elements: the stage 20 planet is weak to electric (Sparks hits 35% harder) and resists void (Hollow hits
25% softer). The stage 45 planet is weak to dark (Nyx +35%) and resists ice (Frost -25%).

| Hero, weapon | Stage 20 | Stage 45 |
|---|---|---|
| Rook, pistol        | 11 / 11, 35% (0%), 88%, 191 s  | 9 / 9, 61% (29%), 89%, 136 s |
| Rook, twin pistols  | 11 / 11, 31% (0%), 90%, 192 s  | 9 / 9, 67% (37%), 90%, 139 s |
| Rook, rifle         | 11 / 11, 34% (0%), 89%, 192 s  | **8 / 9, 35% (0%)**, 84%, 151 s |
| Rook, launcher      | 11 / 11, **72%** (45%), 91%, 178 s | 9 / 9, **90%** (66%), 90%, 120 s |
| Frost, pistol       | 3 / 3, 15% (0%), 90%, 205 s    | 3 / 3, 52% (3%), 89%, 149 s |
| Frost, twin pistols | 3 / 3, 38% (6%), 90%, 206 s    | **4 / 9, 16% (0%)**, 84%, 174 s |
| Frost, rifle        | 2 / 3, 31% (0%), 72%, 198 s    | **2 / 9, 0% (0%)**, 87%, 186 s |
| Frost, launcher     | 3 / 3, 60% (30%), 93%, 186 s   | 3 / 3, **87%** (77%), 92%, 127 s |
| Ember, pistol       | 3 / 3, 37% (30%), 95%, 194 s   | 2 / 3, 52% (0%), 95%, 134 s |
| Ember, twin pistols | 3 / 3, 42% (30%), 96%, 198 s   | 3 / 3, 55% (42%), 95%, 148 s |
| Ember, rifle        | 3 / 3, 16% (0%), 93%, 196 s    | **2 / 3, 0% (0%)**, 92%, 162 s |
| Ember, launcher     | 3 / 3, **72%** (58%), 96%, 177 s | 3 / 3, **84%** (76%), 95%, 129 s |
| Sparks, pistol      | 3 / 3, 65% (53%), 88%, 191 s   | 3 / 3, 84% (58%), 90%, 126 s |
| Hollow, pistol      | 3 / 3, 37% (0%), 87%, 204 s    | 3 / 3, 76% (61%), 90%, 139 s |
| Nyx, pistol         | 3 / 3, 87% (78%), 91%, 185 s   | 3 / 3, 67% (56%), 89%, 134 s |

Because stage 45 resists Frost, I also ran stages 35 and 55, where no element is in play for these heroes
(3 fights a cell, won and shield low):

| Hero, weapon | Stage 35 | Stage 55 |
|---|---|---|
| Rook, pistol        | 6 / 6, 28% | 3 / 3, 45% |
| Rook, twin pistols  | 3 / 3, 88% | 3 / 3, 66% |
| Rook, rifle         | 3 / 3, 45% | **2 / 3, 0%** |
| Frost, pistol       | 3 / 3, 57% | 3 / 3, 51% |
| Frost, twin pistols | 3 / 3, 50% | **1 / 3, 2%** |
| Frost, rifle        | 3 / 3, 56% | **0 / 3, 0%** |
| Frost, launcher     | -          | 3 / 3, 91% |
| Ember, twin pistols | -          | **1 / 3, 23%** |

What it says:
- **All six heroes win 20 and 45 with the pistol** (Ember lost one of three at 45). No hero is broken.
  Every loss in this whole review was the base falling; no hero ever died (health low never under 51%).
- **Launcher:** the best weapon in every row. A crowd in formation is exactly what a blast wants.
- **Pistol and twin pistols:** level with each other for Rook at 20, 35, 45 and 55.
- **Rifle:** level at stage 20, the weakest from 45 on, for all three heroes. At weapon Lv.10 and Lv.20 the
  other three weapons each gain something against a crowd (the pistol's charged shot flies through every
  bug, the twins burst, the launcher's blast grows); the rifle's two steps still work on one bug at a time
  (Frost: a stronger slow, then a freeze; Rook: a build-up on one bug).
- **Frost and Ember with twin pistols lose stage 55 (1 of 3 each) where Rook wins 3 of 3.** They are the two
  bulky heroes, who move 12 to 15% slower under the finger. The test player's thumb has a top speed, so
  some of this may be the test player and not the game: a real finger simply drags further. Not changed.
- **Frost at stage 45** loses with twins and rifle because the planet resists ice. That is the element
  rule doing its job (Home says "Resists Ice"), not a fault.

## 4. What I changed in the game

One number, in the weapons table at the top of `battle.gd`:

| Weapon | Number | Old | New |
|---|---|---|---|
| Rifle (the stream, row `frost_rifle`) | fires faster per weapon level (`rate_per_level`) | none | 0.015 = 1.5% a level |

That is +12% at weapon Lv.9, +29% at Lv.20, +33% at Lv.23. The launcher already had the same rule (1.2% a
level), so this is not new behaviour. It lifts the rifle late, where it was behind, and hardly moves it
early, where it was level.

| Rifle cell | Before | After |
|---|---|---|
| Rook, stage 20  | 11 / 11, 34% | 6 / 6, 45% |
| Rook, stage 45  | 8 / 9, 35%   | 6 / 6, 50% |
| Rook, stage 55  | 2 / 3, 0%    | 4 / 6, 18% |
| Frost, stage 45 | 2 / 9, 0%    | 3 / 3, 53% |
| Frost, stage 55 | 0 / 3, 0%    | 2 / 3, 24% |
| Ember, stage 45 | 2 / 3, 0%    | 3 / 3, 51% |

At 20 and 45 the rifle is now in the pack with the pistol and the twins. At 55 it is better but still the
weakest; I stopped there rather than push a number I could not test more.
Tried first and thrown away: more damage a shot (0.56 to 0.64). It made stage 20 easier (34% to 49%) and
left stage 55 lost half the time, so it was the wrong lever.

Not changed, on purpose:
- **The launcher.** It is the strongest by a wide margin but the shield is not untouched (72% at stage 20),
  and it is the dearest weapon (hero Lv.15 and 10,000 coins). Why it is so strong: its blast reaches 62
  pixels (82 from weapon Lv.10) and bugs in a formation fly 46 pixels apart, so one shell hits the whole
  group; from weapon Lv.20 the blast hits as hard as the shell itself. If you want it nearer the others
  after you feel it, that Lv.20 step ("Full blast") is the number to lower.
- **Twin pistols and the two slow heroes at stage 55.** Needs your phone first (see section 3).
- **No hero number.**

## 5. What was not run

- AUTO. Everything here was played by hand.
- Sparks, Hollow and Nyx with anything but the pistol, and only 3 fights a cell for them.
- The rifle after the change in any cell not in the table above: not for Sparks, Hollow or Nyx (each has
  his own stream effect), and not at weapon Lv.30 (+44%), which only a Legendary hero reaches.
- Heroes and weapons at stages other than 20 and 45 (35 and 55 only for the cells shown). The launcher
  for Rook at 35 and 55.
- Elite, the modes, bounties.
- A phone. The slow-hero question in particular cannot be settled by the test player.
- Most cells have 3 fights; see finding 5 before trusting a single one.

The test player's own save folders were used for every run (one per process); the real save was not touched.
