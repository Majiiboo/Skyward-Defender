# Combat baseline (COMBAT-PLAN.md, Pass 0)

Made 8 Dec 2026 on build dev482, before any Pass 1 change. Tools only: no game file was changed.
This file is what every later combat pass is compared with. Re-run it with `bash tools/dev/combat_baseline.sh`
(section 5) and put the new tables next to these.

## In short (for Rudy)

1. **Both old test kits were out of date, in opposite directions.** The one the audits used ("auto") was about right
   up to stage 13 and far too weak from stage 20 on. The other one ("expect") was far too strong early. Neither
   knew what today's game really hands a player. Details in section 1.
2. **The test kit is now read from the game itself.** A test player is played through the whole game with the
   game's own prices, rewards, quests, pods, gifts, Patrol and Fuel, and what he owns when he first tries each
   stage is written to a file. The simulator plays with that. After any change to the economy, one command makes
   the file again (section 2).
3. **Stage 12 is not the wall the rhythm audit saw.** With today's kit Rook wins it about 8 times in 10 by hand. The
   old kit sat on a coin flip there (6 of 12), and that audit played 3 fights. The quick losses at stages 40, 52
   and 60 "within 80 seconds" came from the weak old kit: today's kit wins stage 40 every time and stage 60 about
   half the time.
4. **The real walls today are the two planet bosses, stage 10 and stage 20.**
   - Stage 10: a player who gets there in his first sitting wins about 1 fight in 4 with Rook, and 0 of 12 with the
     other two heroes tested. The base always falls while the boss is up, after about 4 minutes 45 seconds. A
     player who comes back the next day (one day of free things stronger) wins about 8 in 10.
   - Stage 20: Rook wins about 4 in 10, the other two 0 to 3 of 12. Here it is mostly **the hero** who falls, to
     the boss. (The plan says "no hero deaths in any simulation": that is no longer true at stage 20.)
     **Review, 9 Dec: this wall is the missing Med Bay.** The fourth building slot opens after stage 18; the test
     player had not yet spent the 2,000 coins on a Med Bay when he reached stage 20. With a level-1 Med Bay in it
     Rook wins 11 of 12 by hand and Patch 6 of 12 (Sparks still 2 of 12). See the Review section at the end.
5. **Stages 1 to 7 cannot really be lost** by hand (252 of 252 fights won on stages 1 to 7, three heroes). Pressure starts at 8 and 9.
6. **The pick flood, measured:** 3 card stops on stage 1, about 4 on stages 2 and 3, 6 to 11 on stages 4 to 9,
   12 to 13 on stages 10 to 12, 16 to 20 from stage 20. From stage 10 there are about 5 stops in the first 30 seconds,
   from stage 20 there are 6. A stop comes every 10 to 20 seconds of play.
7. **First evolution:** never on stages 1 to 3. On stage 4 in about 4 fights of 10, around the 60th second, when
   the stage is almost over (it lasts 74 seconds). From stage 30 on it comes in nearly every fight, 25 to 70 seconds in.
8. **AUTO is clearly worse than playing by hand** where it matters (Rook: stage 8, 5 of 12 against 10; stage 12, 4
   against 10; stage 20, 2 against 7). One cell goes the other way (Rook, stage 11: AUTO 10, hand 7): with 12
   fights that is inside the noise, but it is the cell to look at again. (Review, 9 Dec: looked at again, 36 more
   fights each: by hand 20, AUTO 14. It was noise; AUTO is not safer there.)
9. **Six fights a cell is not enough.** The first run of this baseline used 6 and gave Rook 2 of 6 on stage 12;
   seven runs together give 58 of 72. The tables below use 12. Read section 4 before trusting a small difference.

## 1. The two old kits, and which was out of date

"Kit" = what the test player owns when he walks into a stage: hero level and stars, weapon level, buildings.

| | Old "auto" kit (now `SIM_KIT=walk`) | Old "expect" / "econ" kit | Today (new `SIM_KIT=auto`) |
|---|---|---|---|
| Where it came from | Coins of first clears x 1.5, from an income table measured on 18 Nov, spent at today's prices | The prices of 30 Nov; early stages floored by a table that assumed an early first Trial | The economy model played today (section 2) |
| Stage 5 | hero 4, weapon 3 | hero 11 (2 stars), weapon 3 | hero 6, weapon 3 |
| Stage 10 | hero 9, weapon 4, buildings 2-2 | hero 20 (2 stars), weapon 7, 2-2 | hero 10, weapon 4, 2-2 |
| Stage 12 | hero 10, weapon 4, 2-2-1 | hero 20 (2 stars), weapon 8, 2-2-1 | hero 10 (2 stars), weapon 4, 2-2-2 |
| Stage 20 | hero 16 (2), weapon 7, 3-2-2-2 | hero 20 (2), weapon 9, 3-3-3-1 (econ: 4-4-4-4) | hero 17 (2), weapon 8, 4-4-3 |
| Stage 30 | hero 20 (2), weapon 10, 3-3-3-3 | econ: hero 26 (3), weapon 12, 5-5-5-5 | hero 24 (3), weapon 11, 5-5-5-5 |
| Stage 40 | hero 25 (3), weapon 12, 4-4-3-3 | econ: hero 30 (4), weapon 14, 6-6-6-6 | hero 30 (4), weapon 13, 6-6-6-6 |
| Stage 60 | hero 30 (3), weapon 16, 5-4-4-4 | econ: hero 39 (4), weapon 18, 8-8-8-8 | hero 39 (4), weapon 18, 8-8-8-8 |
| Drone levels, Research, Star Chart, mastery | none | none | what the player really holds |

**Why the old "auto" kit went wrong.** Two mistakes that cancelled out early and did not later:
- Its income table is from 18 November, before the income dial (30 Nov). Since the dial a stage-20 fight pays about
  half of that, a stage-30 fight a third, a stage-60 fight a fifth. So it thought stage coins were far richer
  than they are.
- It knew only stage coins. Quests, pods, gifts, trophies, Patrol, the daily mission, shards from bosses: none
  of it. So it never saw where a real player's coins and stars now mostly come from.
- Its star steps were fixed by hand (2 stars from stage 10, 3 from 20, 4 from 35, 5 from 50). Today's player has 2
  stars at about stage 12, 3 at about 25, 4 at about 40 and never 5 before stage 60.
- It had no drone levels, Research, Star Chart or mastery. At stage 60 those decide the fight: the same hero,
  weapon and buildings WITHOUT them won 0 of 6, with them 12 of 24.

**Why the "expect" kit went wrong.** Its early table gives hero 20 and weapon 8 at stage 12. Today's player has hero
10 to 13 and weapon 4 to 5 there. It makes stages 5 to 15 look much easier than they are. From stage 20 its "econ"
half is still close to today for hero, weapon and buildings (it was copied from the same economy model on 1 Dec),
but it has no drone, Research, Star Chart or mastery, which is why the 3 Dec review saw "stage 60 never".

**The two audits and stage 12.** Both audits used the old "auto" kit: hero 10, weapon 4, buildings 2-2-1. Measured
now, 12 fights each, Rook by hand:

| Kit | Stage 10 | Stage 12 |
|---|---|---|
| Old "auto" (walk) | 2 of 12 | 6 of 12 |
| Old "expect" | 9 of 12 | 11 of 12 |
| Today, first-sitting player ("regular") | 14 of 60 (all runs together) | 58 of 72 (all runs together) |
| Today, 20-minutes-a-day player ("light", arrives a day later) | 19 of 24 | 7 of 12 |

So on stage 12 the old kit was a coin flip. One audit played 3 fights and lost 3, the other played 2 and won 2.
Neither was wrong; both samples were too small, and the kit was missing the second star and the third building
level that today's player has by then.

Later stages, Rook by hand, 6 fights each with the old kits (12 to 24 with today's):

| Stage | Old "auto" (walk) | Old "econ" | Today | Today without drone / Research / Chart / mastery |
|---|---|---|---|---|
| 20 | 5 of 6 | 6 of 6 | 19 of 48 | - |
| 30 | 4 of 6 | 6 of 6 | 17 of 18 | 4 of 6 |
| 40 | 1 of 6 (lost in 51-89 s) | 6 of 6 | 24 of 24 | - |
| 52 | 0 of 6 (lost in 48-69 s) | 4 of 6 | 4 of 6 | - |
| 60 | 0 of 6 (lost in 33-47 s) | 1 of 6 | 12 of 24 | 0 of 6 |

Stage 20 is odd: the weak old kit wins more often than today's. The old kit has a fourth building (Med Bay) at 20,
today's player has three stronger ones and no Med Bay yet, and at stage 20 it is the hero who dies. Forcing the
three buildings up or down a level changed nothing (7 to 10 of 18 in six variants). Worth a look in the balance
pass; nothing was changed here.
(Review, 9 Dec: explained. It IS the Med Bay: today's kit with a level-1 Med Bay added wins 11 of 12. Review section.)

## 2. Today's kit: where it comes from

**The source.** `tools/dev/economy_check.gd` is the economy model built on 25 Nov: it plays a test player day by
day through the whole game. It never copies a rule: every price, reward, quest, pod, gift, door, timer, Fuel cost
and Patrol payout is called from the game's own code, so it follows dev480-482's changes (Fuel 60 with 5 a stage
and 1 back every 6 minutes, the income dial, the stars-only ladder, shard unlocks, parts from level 5, the Research
tree) by itself. New on 8 Dec: with `ECON_KITLOG=1 ECON_KITFILE=res://tools/kits_today.json` it writes down what
the player owns the first time he tries each stage. `tools/balance_sim.gd` with `SIM_KIT=auto` reads that file.

**The test players** (`SIM_PLAYER`):
- `regular` (the default, used for every table below): one sitting a day, until the Fuel runs out, an hour at
  most. He reaches stage 13 in his first sitting, stage 20 on day 2, 30 on day 6, 40 on day 11, 50 on day 15, 60 on
  day 22. He buys the cheapest useful thing first and saves for the next star when it is open to him.
- `light`: 20 minutes a day. Stage 10 on day 2, 20 on day 4, 30 on day 10, 60 on day 42. The same kit as the
  regular player at almost every stage; stronger on stages 10 to 13 only, because he meets them a day later.
- `regular_rush`, `light_rush`: the same two never held back by their kit (they try every next stage at once and
  are counted as winning it). This is the weakest kit the economy can leave a player with. Equal to the others
  up to about stage 20, far below after (stage 60: hero 27, 3 stars, weapon 12, buildings 5-5-5-5).

**What a real player of today's economy owns** (regular player; the light player in brackets where he differs):

| Stage | Day | Hero level (stars) | Weapon | Buildings | Drone | Research nodes | Star Chart | Mastery |
|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 1 (1) | 1 | none (the base opens after stage 5) | - | 0 | 0 | 0 |
| 5 | 1 | 6 (1) | 3 | none | 1 | 0 | 0 | 0 |
| 8 | 1 | 8 (1) | 3 | 2-2 | not open yet | 0 | not open yet | 0 |
| 10 | 1 [2] | 10 (1) [13 (2)] | 4 [5] | 2-2 [3-3] | 2 | 0 | not open yet | 0 [1] |
| 12 | 1 [2] | 10 (2) [13 (2)] | 4 [5] | 2-2-2 [3-3] | 2 | 0 | not open yet | 0 [1] |
| 20 | 2 [4] | 17 (2) [18 (2)] | 8 | 4-4-3 [4-4-4] | 4, 2 stars | 0 [1] | 3 [4] | 1 |
| 30 | 6 [10] | 24 (3) | 11 | 5-5-5-5 | 4, 2 stars | 1 | 6 | 2 |
| 40 | 11 [20] | 30 (4) | 13 | 6-6-6-6 | 6, 3 stars | 2 [8] | 9 | 2 |
| 50 | 15 [30] | 34 (4) | 16 | 7-7-7-7 | 6, 3 stars | 7 [12] | 12 | 3 |
| 60 | 22 [42] | 39 (4) [38 (4)] | 18 | 8-8-8-8 | 8, 4 stars | 8 [19] | 15 | 3 |

(Review, 9 Dec: "not open yet" = the game does not show it at that stage. The drone opens after stage 9, the Star
Chart after stage 12, Research after stage 16. The kit file still holds a drone level and one Star Chart star in the
rows of stages 7 to 12, because the model bought them early; the simulator now leaves them out until their stage.)

Every stage from 1 to 60 is in `tools/kits_today.json` (one line a stage). `bash tools/dev/combat_baseline.sh
kits` makes the file again and prints all sixty.

**Two things set by hand, and why:**
- Stages 1 and 2 are a brand-new save (hero 1, weapon 1). The model opens its free pod before the first fight; a
  real new player cannot, because Home shows nothing to claim until stage 2 is cleared (hub.gd quiet_home).
- A building is only counted where the game would let it stand (its slot open, its stage reached).

**Another hero** (`SIM_HERO`) gets the same levels as Rook. A hero of a higher grade keeps his own star step, and
the weapon is capped by the step as in the game. Sparks is only owned from stage 10 in the real game; her rows for
stages 1 to 9 are there to compare weapons, not because a player has her.

**What the kit still does not know** (the honest list):
- From about stage 27 the model's player only moves on when his kit number says he can win, and that number
  comes from a table measured on 25 Nov (x 1.2). So late kits are partly "the kit that was once needed", not purely
  "what the economy gives". The rush players show the other end.
- The model's coins-per-fight table is from 2 Dec. Compared with today's fights it is right up to stage 30 and
  about a quarter too rich at stages 40 to 60, so the late kit may be about one level too generous.
- The model does not fit chips into the weapon (it buys them and leaves them in the bag), plays only Rook, and
  never plays Elite, Horde, Boss Rush or Expeditions.
- The model is not the same twice: it reads the clock (events, daily rolls), so two runs differ by a level here
  and there. The file in the repo is the fixed one; the baseline always plays with the file.

## 3. The baseline tables

Build dev482, 8 Dec 2026. Kit: `SIM_KIT=auto`, the regular player. Twelve fights a cell (1,224 fights). Heroes:
Rook (sidearm), Sparks (twin pistols), Patch (`gizmo`, heavy cannon). "By hand" = the test player who flies under
the bugs and dodges with a quarter-second reaction and one dodge in three missed (`SIM_PILOT=human`); AUTO = the
game's own autopilot. AUTO opens after stage 3, so it has no rows for stages 1 and 2.

How to read the columns:
- **Ended by:** what lost the fight. "base" = the hull reached zero, "hero" = the hero's health did, "sim time
  limit" = the simulator's own 600-second stop (the game has no such timer).
- **Card stops:** how many times the fight stopped for a card pick. **Seconds a stop** = fight seconds divided
  by stops. **Shortest / longest gap** = between two stops, over all the fights of the cell (0 = two in one moment).
- **First evolution:** seconds into the fight, averaged over the fights that got one.
- **Most bugs on screen:** the highest count in any fight of the cell.

### rook, by hand

| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 (1*) / 1 / none | 12 of 12 | 58 | - | - | - | 3.0 | 20 | 1.0 | 10 / 26 | 19 | none | 11 | 100 |
| 2 | 1 (1*) / 1 / none | 12 of 12 | 42 | - | - | - | 3.8 | 14 | 2.2 | 4 / 18 | 11 | none | 7 | 100 |
| 3 | 6 (1*) / 2 / none | 12 of 12 | 43 | - | - | - | 4.7 | 13 | 2.8 | 3 / 15 | 9 | none | 6 | 100 |
| 4 | 6 (1*) / 3 / none | 12 of 12 | 74 | - | - | - | 6.6 | 12 | 2.9 | 2 / 25 | 11 | 60 (3 of 12 fights) | 7 | 100 |
| 5 | 6 (1*) / 3 / none | 12 of 12 | 117 | - | - | - | 7.7 | 13 | 2.4 | 0 / 51 | 15 | 61 (8 of 12 fights) | 8 | 100 |
| 6 | 7 (1*) / 3 / 2 | 12 of 12 | 132 | - | - | - | 10.2 | 12 | 3.0 | 2 / 24 | 13 | 69 (10 of 12 fights) | 17 | 100 |
| 7 | 7 (1*) / 3 / 2 | 12 of 12 | 147 | - | - | - | 10.1 | 12 | 2.8 | 4 / 28 | 15 | 94 (10 of 12 fights) | 31 | 98 |
| 8 | 8 (1*) / 3 / 2-2 | 10 of 12 | 154 | 109 | base 2 | 7.5 of 11 | 9.4 | 13 | 2.7 | 1 / 33 | 16 | 100 (8 of 12 fights) | 52 | 89 |
| 9 | 9 (1*) / 3 / 2-2 | 7 of 12 | 168 | 103 | base 5 | 6.8 of 11 | 8.9 | 13 | 2.3 | 4 / 32 | 16 | 83 (7 of 12 fights) | 43 | 100 |
| 10 | 10 (1*) / 4 / 2-2 | 3 of 12 | 286 | 287 | base 9 | 11.0 of 11 | 12.2 | 10 | 4.9 | 1 / 142 | 24 | 63 (10 of 12 fights) | 35 | 13 |
| 11 | 10 (1*) / 4 / 2-2-1 | 7 of 12 | 159 | 108 | base 5 | 8.2 of 13 | 11.7 | 8 | 4.5 | 0 / 32 | 12 | 81 (9 of 12 fights) | 44 | 93 |
| 12 | 10 (2*) / 4 / 2-2-2 | 10 of 12 | 161 | 124 | base 2 | 10.0 of 13 | 13.3 | 8 | 5.3 | 0 / 26 | 12 | 55 (10 of 12 fights) | 42 | 92 |
| 20 | 17 (2*) / 8 / 4-4-3 | 7 of 12 | 332 | 287 | base 2, hero 3 | 14.4 of 16 | 17.6 | 7 | 5.8 | 0 / 71 | 18 | 74 (10 of 12 fights) | 31 | 85 |
| 30 | 24 (3*) / 11 / 5-5-5-5 | 11 of 12 | 270 | 251 | base 1 | 16.0 of 16 | 18.1 | 7 | 6.0 | 0 / 80 | 15 | 59 (12 of 12 fights) | 43 | 100 |
| 40 | 30 (4*) / 13 / 6-6-6-6 | 12 of 12 | 276 | - | - | - | 18.2 | 8 | 6.0 | 0 / 67 | 15 | 34 (12 of 12 fights) | 43 | 100 |
| 50 | 34 (4*) / 16 / 7-7-7-7 | 8 of 12 | 335 | 217 | base 4 | 13.5 of 16 | 17.2 | 8 | 6.0 | 0 / 107 | 17 | 46 (12 of 12 fights) | 77 | 95 |
| 60 | 39 (4*) / 18 / 8-8-8-8 | 6 of 12 | 324 | 105 | base 6 | 7.2 of 16 | 15.9 | 5 | 6.0 | 1 / 104 | 13 | 23 (12 of 12 fights) | 81 | 89 |

### rook, auto

| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 | 6 (1*) / 2 / none | 12 of 12 | 48 | - | - | - | 5.0 | 13 | 3.0 | 1 / 15 | 10 | none | 8 | 100 |
| 4 | 6 (1*) / 3 / none | 12 of 12 | 78 | - | - | - | 7.0 | 12 | 2.9 | 3 / 25 | 11 | 59 (6 of 12 fights) | 7 | 100 |
| 5 | 6 (1*) / 3 / none | 12 of 12 | 117 | - | - | - | 8.2 | 12 | 3.0 | 3 / 40 | 14 | 71 (11 of 12 fights) | 10 | 100 |
| 6 | 7 (1*) / 3 / 2 | 12 of 12 | 138 | - | - | - | 10.2 | 11 | 3.0 | 1 / 27 | 13 | 87 (10 of 12 fights) | 19 | 100 |
| 7 | 7 (1*) / 3 / 2 | 10 of 12 | 144 | 104 | base 2 | 7.5 of 11 | 9.3 | 11 | 2.8 | 5 / 26 | 15 | 81 (9 of 12 fights) | 30 | 100 |
| 8 | 8 (1*) / 3 / 2-2 | 5 of 12 | 154 | 82 | base 7 | 5.7 of 11 | 7.1 | 11 | 2.5 | 5 / 33 | 16 | 88 (1 of 12 fights) | 48 | 89 |
| 9 | 9 (1*) / 3 / 2-2 | 3 of 12 | 173 | 77 | base 9 | 5.2 of 11 | 6.1 | 11 | 2.4 | 5 / 39 | 17 | 72 (1 of 12 fights) | 49 | 95 |
| 10 | 10 (1*) / 4 / 2-2 | 1 of 12 | 294 | 276 | base 4, hero 7 | 11.0 of 11 | 12.6 | 9 | 5.4 | 0 / 124 | 22 | 74 (12 of 12 fights) | 41 | 13 |
| 11 | 10 (1*) / 4 / 2-2-1 | 10 of 12 | 171 | 140 | base 2 | 10.0 of 13 | 12.6 | 8 | 4.6 | 0 / 31 | 13 | 61 (10 of 12 fights) | 47 | 90 |
| 12 | 10 (2*) / 4 / 2-2-2 | 4 of 12 | 161 | 128 | base 7, hero 1 | 9.2 of 13 | 11.0 | 8 | 5.1 | 1 / 35 | 13 | 69 (9 of 12 fights) | 45 | 99 |
| 20 | 17 (2*) / 8 / 4-4-3 | 2 of 12 | 382 | 312 | base 2, hero 8 | 16.0 of 16 | 18.2 | 7 | 6.1 | 0 / 103 | 18 | 66 (12 of 12 fights) | 29 | 96 |
| 30 | 24 (3*) / 11 / 5-5-5-5 | 9 of 12 | 307 | 124 | base 3 | 8.7 of 16 | 15.8 | 8 | 5.8 | 0 / 104 | 17 | 51 (9 of 12 fights) | 42 | 100 |
| 40 | 30 (4*) / 13 / 6-6-6-6 | 10 of 12 | 306 | 131 | base 2 | 9.0 of 16 | 17.0 | 7 | 6.0 | 1 / 87 | 16 | 23 (11 of 12 fights) | 56 | 100 |
| 50 | 34 (4*) / 16 / 7-7-7-7 | 7 of 12 | 398 | 131 | base 5 | 9.0 of 16 | 15.2 | 7 | 6.0 | 0 / 121 | 19 | 32 (12 of 12 fights) | 65 | 96 |
| 60 | 39 (4*) / 18 / 8-8-8-8 | 5 of 12 | 345 | 92 | base 7 | 6.3 of 16 | 13.8 | 5 | 6.1 | 0 / 30 | 14 | 27 (11 of 12 fights) | 78 | 97 |

### sparks, by hand

| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 (1*) / 1 / none | 12 of 12 | 57 | - | - | - | 3.0 | 20 | 0.9 | 6 / 26 | 19 | none | 11 | 100 |
| 2 | 1 (1*) / 1 / none | 12 of 12 | 40 | - | - | - | 3.3 | 13 | 2.0 | 4 / 16 | 12 | none | 8 | 100 |
| 3 | 6 (1*) / 2 / none | 12 of 12 | 42 | - | - | - | 4.2 | 13 | 2.8 | 3 / 16 | 10 | none | 6 | 100 |
| 4 | 6 (1*) / 3 / none | 12 of 12 | 73 | - | - | - | 6.1 | 14 | 2.5 | 2 / 24 | 12 | 58 (5 of 12 fights) | 8 | 100 |
| 5 | 6 (1*) / 3 / none | 12 of 12 | 165 | - | - | - | 7.7 | 12 | 2.5 | 0 / 114 | 22 | 88 (7 of 12 fights) | 7 | 100 |
| 6 | 7 (1*) / 3 / 2 | 12 of 12 | 129 | - | - | - | 9.2 | 13 | 2.5 | 4 / 29 | 14 | 81 (11 of 12 fights) | 14 | 100 |
| 7 | 7 (1*) / 3 / 2 | 12 of 12 | 136 | - | - | - | 9.2 | 13 | 2.7 | 2 / 25 | 15 | 84 (4 of 12 fights) | 28 | 100 |
| 8 | 8 (1*) / 3 / 2-2 | 11 of 12 | 149 | 96 | base 1 | 7.0 of 11 | 9.2 | 13 | 2.4 | 4 / 39 | 16 | 112 (9 of 12 fights) | 39 | 96 |
| 9 | 9 (1*) / 3 / 2-2 | 10 of 12 | 166 | 99 | base 2 | 7.0 of 11 | 9.6 | 12 | 2.5 | 3 / 31 | 16 | 115 (8 of 12 fights) | 45 | 91 |
| 10 | 10 (1*) / 4 / 2-2 | 0 of 12 | - | 286 | base 12 | 11.0 of 11 | 11.5 | 11 | 5.1 | 1 / 26 | 25 | 59 (9 of 12 fights) | 32 | - |
| 11 | 10 (1*) / 4 / 2-2-1 | 7 of 12 | 145 | 134 | base 4, hero 1 | 10.2 of 13 | 11.8 | 9 | 4.7 | 0 / 30 | 12 | 69 (7 of 12 fights) | 48 | 96 |
| 12 | 10 (2*) / 4 / 2-2-2 | 10 of 12 | 147 | 143 | base 2 | 10.5 of 13 | 11.8 | 9 | 4.7 | 1 / 32 | 12 | 57 (9 of 12 fights) | 53 | 100 |
| 20 | 17 (2*) / 8 / 4-4-3 | 0 of 12 | - | 322 | base 2, hero 10 | 16.0 of 16 | 16.2 | 8 | 5.8 | 0 / 119 | 20 | 66 (11 of 12 fights) | 20 | - |
| 30 | 24 (3*) / 11 / 5-5-5-5 | 12 of 12 | 304 | - | - | - | 17.0 | 9 | 5.9 | 0 / 123 | 18 | 69 (10 of 12 fights) | 39 | 100 |
| 40 | 30 (4*) / 13 / 6-6-6-6 | 12 of 12 | 344 | - | - | - | 17.1 | 8 | 6.0 | 0 / 136 | 20 | 30 (12 of 12 fights) | 43 | 100 |
| 50 | 34 (4*) / 16 / 7-7-7-7 | 11 of 12 | 419 | 466 | hero 1 | 16.0 of 16 | 17.8 | 7 | 6.0 | 0 / 203 | 24 | 40 (12 of 12 fights) | 50 | 100 |
| 60 | 39 (4*) / 18 / 8-8-8-8 | 12 of 12 | 388 | - | - | - | 19.0 | 5 | 6.1 | 0 / 29 | 20 | 34 (12 of 12 fights) | 72 | 100 |

### sparks, auto

| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 | 6 (1*) / 2 / none | 12 of 12 | 46 | - | - | - | 4.5 | 12 | 2.9 | 3 / 20 | 10 | none | 8 | 100 |
| 4 | 6 (1*) / 3 / none | 12 of 12 | 79 | - | - | - | 6.7 | 12 | 2.8 | 4 / 20 | 12 | 70 (5 of 12 fights) | 8 | 100 |
| 5 | 6 (1*) / 3 / none | 12 of 12 | 168 | - | - | - | 8.4 | 12 | 2.8 | 2 / 93 | 20 | 87 (10 of 12 fights) | 9 | 100 |
| 6 | 7 (1*) / 3 / 2 | 12 of 12 | 139 | - | - | - | 9.4 | 12 | 2.6 | 3 / 29 | 15 | 95 (11 of 12 fights) | 21 | 100 |
| 7 | 7 (1*) / 3 / 2 | 11 of 12 | 154 | 132 | base 1 | 9.0 of 11 | 9.2 | 12 | 2.8 | 3 / 31 | 16 | 86 (9 of 12 fights) | 30 | 94 |
| 8 | 8 (1*) / 3 / 2-2 | 2 of 12 | 152 | 95 | base 10 | 6.6 of 11 | 5.8 | 11 | 2.4 | 6 / 39 | 18 | 101 (1 of 12 fights) | 43 | 100 |
| 9 | 9 (1*) / 3 / 2-2 | 6 of 12 | 172 | 82 | base 5, hero 1 | 5.5 of 11 | 7.6 | 11 | 2.4 | 6 / 37 | 17 | 70 (1 of 12 fights) | 45 | 100 |
| 10 | 10 (1*) / 4 / 2-2 | 0 of 12 | - | 283 | base 11, hero 1 | 11.0 of 11 | 11.2 | 9 | 4.8 | 1 / 35 | 25 | 80 (9 of 12 fights) | 41 | - |
| 11 | 10 (1*) / 4 / 2-2-1 | 9 of 12 | 162 | 112 | hero 3 | 9.3 of 13 | 11.8 | 9 | 4.7 | 1 / 30 | 13 | 69 (11 of 12 fights) | 49 | 100 |
| 12 | 10 (2*) / 4 / 2-2-2 | 10 of 12 | 159 | 117 | base 2 | 8.5 of 13 | 11.6 | 9 | 4.9 | 0 / 32 | 13 | 74 (10 of 12 fights) | 44 | 94 |
| 20 | 17 (2*) / 8 / 4-4-3 | 0 of 12 | - | 299 | base 1, hero 11 | 16.0 of 16 | 16.0 | 8 | 5.8 | 0 / 155 | 19 | 65 (11 of 12 fights) | 26 | - |
| 30 | 24 (3*) / 11 / 5-5-5-5 | 12 of 12 | 349 | - | - | - | 16.5 | 9 | 5.9 | 0 / 130 | 21 | 83 (12 of 12 fights) | 41 | 100 |
| 40 | 30 (4*) / 13 / 6-6-6-6 | 12 of 12 | 362 | - | - | - | 16.8 | 8 | 5.8 | 0 / 159 | 22 | 34 (12 of 12 fights) | 42 | 100 |
| 50 | 34 (4*) / 16 / 7-7-7-7 | 6 of 12 | 507 | 428 | base 1, hero 5 | 15.7 of 16 | 16.8 | 6 | 5.7 | 1 / 229 | 28 | 44 (12 of 12 fights) | 68 | 100 |
| 60 | 39 (4*) / 18 / 8-8-8-8 | 4 of 12 | 490 | 358 | base 2, hero 6 | 13.6 of 16 | 17.2 | 6 | 6.0 | 1 / 252 | 23 | 48 (10 of 12 fights) | 98 | 89 |

### gizmo, by hand

| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 (1*) / 1 / none | 12 of 12 | 55 | - | - | - | 3.0 | 17 | 1.0 | 10 / 23 | 18 | none | 11 | 100 |
| 2 | 1 (1*) / 1 / none | 12 of 12 | 42 | - | - | - | 3.8 | 11 | 2.2 | 5 / 18 | 11 | none | 6 | 100 |
| 3 | 6 (1*) / 2 / none | 12 of 12 | 43 | - | - | - | 4.6 | 12 | 2.9 | 3 / 17 | 9 | none | 7 | 100 |
| 4 | 6 (1*) / 3 / none | 12 of 12 | 74 | - | - | - | 6.6 | 12 | 2.8 | 3 / 21 | 11 | 60 (6 of 12 fights) | 7 | 100 |
| 5 | 6 (1*) / 3 / none | 12 of 12 | 166 | - | - | - | 8.7 | 12 | 2.9 | 4 / 85 | 19 | 79 (4 of 12 fights) | 8 | 100 |
| 6 | 7 (1*) / 3 / 2 | 12 of 12 | 125 | - | - | - | 9.6 | 12 | 3.0 | 2 / 25 | 13 | 69 (10 of 12 fights) | 14 | 100 |
| 7 | 7 (1*) / 3 / 2 | 12 of 12 | 122 | - | - | - | 9.8 | 12 | 2.8 | 5 / 22 | 13 | 79 (10 of 12 fights) | 23 | 100 |
| 8 | 8 (1*) / 3 / 2-2 | 12 of 12 | 128 | - | - | - | 10.2 | 11 | 2.8 | 4 / 26 | 13 | 71 (7 of 12 fights) | 34 | 100 |
| 9 | 9 (1*) / 3 / 2-2 | 12 of 12 | 137 | - | - | - | 10.9 | 12 | 3.0 | 2 / 26 | 13 | 82 (10 of 12 fights) | 33 | 100 |
| 10 | 10 (1*) / 4 / 2-2 | 0 of 12 | - | 280 | base 12 | 11.0 of 11 | 12.0 | 9 | 5.1 | 1 / 79 | 23 | 78 (10 of 12 fights) | 24 | - |
| 11 | 10 (1*) / 4 / 2-2-1 | 12 of 12 | 133 | - | - | - | 13.2 | 8 | 5.2 | 0 / 20 | 10 | 79 (11 of 12 fights) | 36 | 100 |
| 12 | 10 (2*) / 4 / 2-2-2 | 12 of 12 | 130 | - | - | - | 13.1 | 7 | 5.3 | 0 / 20 | 10 | 64 (10 of 12 fights) | 34 | 100 |
| 20 | 17 (2*) / 8 / 4-4-3 | 3 of 12 | 341 | 310 | base 2, hero 7 | 16.0 of 16 | 17.4 | 6 | 6.1 | 1 / 82 | 18 | 87 (12 of 12 fights) | 23 | 41 |
| 30 | 24 (3*) / 11 / 5-5-5-5 | 12 of 12 | 293 | - | - | - | 17.7 | 7 | 6.0 | 0 / 138 | 17 | 66 (12 of 12 fights) | 40 | 100 |
| 40 | 30 (4*) / 13 / 6-6-6-6 | 12 of 12 | 322 | - | - | - | 18.1 | 7 | 6.1 | 0 / 159 | 18 | 41 (12 of 12 fights) | 35 | 100 |
| 50 | 34 (4*) / 16 / 7-7-7-7 | 12 of 12 | 464 | - | - | - | 18.3 | 7 | 6.0 | 0 / 255 | 25 | 44 (12 of 12 fights) | 41 | 100 |
| 60 | 39 (4*) / 18 / 8-8-8-8 | 12 of 12 | 413 | - | - | - | 19.9 | 4 | 6.2 | 1 / 261 | 21 | 40 (12 of 12 fights) | 54 | 100 |

### gizmo, auto

| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 3 | 6 (1*) / 2 / none | 12 of 12 | 46 | - | - | - | 4.7 | 11 | 2.9 | 2 / 19 | 10 | none | 6 | 100 |
| 4 | 6 (1*) / 3 / none | 12 of 12 | 77 | - | - | - | 6.7 | 12 | 2.8 | 2 / 18 | 12 | 60 (6 of 12 fights) | 7 | 100 |
| 5 | 6 (1*) / 3 / none | 12 of 12 | 169 | - | - | - | 8.7 | 11 | 2.9 | 2 / 93 | 20 | 102 (6 of 12 fights) | 8 | 100 |
| 6 | 7 (1*) / 3 / 2 | 12 of 12 | 131 | - | - | - | 9.8 | 11 | 2.8 | 3 / 27 | 13 | 73 (7 of 12 fights) | 16 | 100 |
| 7 | 7 (1*) / 3 / 2 | 12 of 12 | 140 | - | - | - | 9.7 | 11 | 2.9 | 6 / 27 | 14 | 79 (8 of 12 fights) | 27 | 100 |
| 8 | 8 (1*) / 3 / 2-2 | 10 of 12 | 150 | 92 | base 2 | 7.5 of 11 | 9.5 | 11 | 3.0 | 4 / 28 | 15 | 106 (8 of 12 fights) | 39 | 94 |
| 9 | 9 (1*) / 3 / 2-2 | 10 of 12 | 162 | 153 | base 2 | 9.5 of 11 | 10.6 | 11 | 3.0 | 4 / 33 | 15 | 104 (8 of 12 fights) | 46 | 78 |
| 10 | 10 (1*) / 4 / 2-2 | 0 of 12 | - | 272 | base 6, hero 6 | 11.0 of 11 | 11.9 | 9 | 5.2 | 1 / 26 | 23 | 97 (9 of 12 fights) | 35 | - |
| 11 | 10 (1*) / 4 / 2-2-1 | 12 of 12 | 151 | - | - | - | 13.4 | 7 | 5.1 | 1 / 26 | 11 | 68 (9 of 12 fights) | 43 | 99 |
| 12 | 10 (2*) / 4 / 2-2-2 | 11 of 12 | 144 | 118 | hero 1 | 10.0 of 13 | 12.6 | 8 | 5.0 | 1 / 27 | 11 | 67 (9 of 12 fights) | 43 | 100 |
| 20 | 17 (2*) / 8 / 4-4-3 | 0 of 12 | - | 300 | hero 12 | 16.0 of 16 | 17.1 | 6 | 6.0 | 1 / 83 | 18 | 89 (11 of 12 fights) | 28 | - |
| 30 | 24 (3*) / 11 / 5-5-5-5 | 12 of 12 | 327 | - | - | - | 17.8 | 7 | 6.0 | 0 / 150 | 18 | 75 (12 of 12 fights) | 36 | 100 |
| 40 | 30 (4*) / 13 / 6-6-6-6 | 12 of 12 | 378 | - | - | - | 18.3 | 6 | 6.1 | 0 / 207 | 21 | 62 (12 of 12 fights) | 47 | 100 |
| 50 | 34 (4*) / 16 / 7-7-7-7 | 3 of 12 | 496 | 498 | base 1, hero 8 | 16.0 of 16 | 18.2 | 6 | 6.0 | 0 / 243 | 27 | 105 (12 of 12 fights) | 65 | 100 |
| 60 | 39 (4*) / 18 / 8-8-8-8 | 2 of 12 | 536 | 400 | hero 10 | 16.0 of 16 | 19.6 | 4 | 6.6 | 1 / 245 | 22 | 40 (12 of 12 fights) | 61 | 100 |

## 4. How much to trust a number

- (Review, 9 Dec: on a coin-flip stage make that **5 fights or less**. Playing the same thing twice, 12 fights each,
  gave differences of 4 and 5 in about one cell in ten. See the Review section.)
- **A cell is 12 fights. A difference of 3 fights or less between two cells means nothing.** The proof is in this
  file: the first run (6 fights a cell) gave Rook 2 of 6 on stage 12 and 1 of 6 on stage 20; the same kit and the
  same code played again gave 11 of 12 and 7 of 12. Stage 20 with six near-identical kits gave 7, 8, 9, 9, 10 and 10
  of 18.
- The stages that sit on a coin flip are the ones that swing most: 9, 10, 11, 20, 50 and 60. To judge one of them
  after a change, play it 18 to 24 times: `BL_STAGES=10 BL_RUNS=24 BL_HEROES=rook bash tools/dev/combat_baseline.sh`.
- Fights do not depend on the fights played before them in the same run (checked: stage 12 alone 15 of 18, after
  stages 1 to 11 in the same process 11 of 12).
- Card stops, fight length and bugs on screen barely move from run to run. Those columns can be compared closely.
- All Rook-by-hand fights of this session with today's kit, added up (the best estimate of where Rook stands today):
  stage 9: 23 of 42. Stage 10: 14 of 60. Stage 12: 58 of 72. Stage 20: 19 of 48. Stage 40: 24 of 24.
  Stage 50: 18 of 24. Stage 60: 12 of 24.

**What the baseline says about the plan's findings** (COMBAT-PLAN.md section 1):
- F1 (pick flood): confirmed, see the "Card stops" and "Stops in first 30 s" columns. Pass 2's targets (2 on stage
  1, 2-3 on stage 2, 3-4 on stage 3, about 5-8 from stage 10) are measured against 3 / 3.3-3.8 / 4.2-4.7 / 12-13.
- F5 ("the base is what loses fights, no hero deaths"): true on stages 8 to 12 and 50 to 60 by hand. NOT true on
  stage 20, where the hero falls in most lost fights, and not true for AUTO at 10, 20, 50 and 60.
- F8 (stages 1-5 cannot be lost, stage 6 jumps): the jump in bugs on screen is 8 (stage 5), 14-17 (6), 23-31 (7),
  34-52 (8). With today's kit the first losses come at stage 8, not 7.
- F13 (the two kits): settled in section 1.
- Decision 4 (a first evolution by about stage 3-4): today none on stages 1-3, 3 to 6 fights of 12 on stage 4.

## 5. Running it again

```
bash tools/dev/combat_baseline.sh              # the whole baseline: about 1,200 fights, 20-25 minutes, then the tables
bash tools/dev/combat_baseline.sh quick        # Rook only, 2 fights a stage: a sanity check
bash tools/dev/combat_baseline.sh table        # only build the tables again from the logs already there
bash tools/dev/combat_baseline.sh kits         # make tools/kits_today.json again, then print the kit of all 60 stages
```

- The logs and `tables.md` go to `captures_review/c0base/baseline/` (not in git). Copy the tables into this file
  under a new heading with the pass and the date; keep the old ones.
- **A combat pass that does not touch the economy must NOT run `kits`:** the point is the same kit before and
  after. Run `kits` only after a change to prices, rewards, income, Fuel or unlock stages, and then run the whole
  baseline once more BEFORE the next combat change, so the kit change and the combat change are never mixed.
- The exact fight command, one per hero and pilot (the script runs these six side by side, each in its own save
  folder `skybound_sim_c0base_<n>`; it never touches the real save and refuses to start while an `override.cfg`
  is lying there):
  `SIM_KIT=auto SIM_HERO=<rook|sparks|gizmo> SIM_PILOT=<human|auto> SIM_STAGES=1-12,20,30,40,50,60 SIM_RUNS=12
  godot --headless --path . --script res://tools/balance_sim.gd`
- Settings: `BL_RUNS`, `BL_STAGES`, `BL_HEROES`, `BL_PILOTS`, `BL_JOBS`, `BL_OUT`, `GODOT`. Any `SIM_*` setting
  passes through, for example `SIM_PLAYER=light`, `SIM_EXTRAS=0`, `SIM_KIT=walk` (the old kit), `SIM_BLV=3,3,3,3`,
  `SIM_GATES=0` (the kit row exactly as the model wrote it, things not yet open included; review, 9 Dec).
- Every fight prints one `BL` line (tools/balance_sim.gd `_finish`); the tables are built from those lines only.
- The kit file is checked by the smoke test (block C0BASE): it must be there, hold all four players for all 60
  stages, never go down from one stage to the next, and name only buildings and Research nodes the game still has.
- Found on the way: `SIM_STAGES` with a range and single stages in one list ("1-12,20,30") used to be read as one
  range ending at stage 122,030,405,060 and filled the PC's memory. Fixed; a mixed list works now.

## 6. Rudy's hand test (the part no simulator can do)

The numbers above say how fights END. They cannot say whether a fight can be READ or FELT. Nobody has yet played
with the phone in the hand and the sound on (COMBAT-PLAN.md section 6). This is that test, before Pass 1 is judged.

**Set-up**
- Phone in the hand, the way you really hold it. Build dev482 or later. **Sound ON**, media volume at half or
  more, no headphones first (then once with, if you like).
- **By hand: AUTO off the whole time.** AUTO appears at stage 3; leave it alone. Normal speed (no x1.5).
- Do not read the Field Guide or the card book first. Play as a stranger would.

**What to play (about 25 minutes)**
1. **A fresh save** (your wife's phone, or a fresh install): stages **1, 2, 3, 4, 5 and 6** in one go. Stage 5 has
   the first mini-boss; stage 6 is where the bugs triple.
2. **Stage 8 or 9** on the same save, if the Fuel lasts: the first stages that can be lost.
3. **Stage 10** (the first planet boss) once, on whichever save has it. Losing it is fine: question 9 needs a loss.
4. **One fight on your own save at your highest stage**, for the crowded late fight.

**Answer YES or NO after each block, with a word on why when it is NO.** (ChatGPT's twelve observations.)

| # | Did the player (you, or the person you watched)... | Stages 1-6 | Stage 8-10 | Late stage |
|---|---|---|---|---|
| 1 | understand how to move and how he attacks, without being told? | | | |
| 2 | recognise danger before it hit him (shots, divers, boss attacks)? | | | |
| 3 | find the kills satisfying (the look, the sound, the feel)? | | | |
| 4 | understand what the base is and that it is the thing he protects? | | | |
| 5 | notice when his ability was ready, and use it? | | | |
| 6 | choose cards for a reason (not the first one, not at random)? | | | |
| 7 | notice his weapon getting stronger during the fight? | | | |
| 8 | tell the hero from the drone and from the base's own shots at a glance? | | | |
| 9 | understand why he lost, when he lost? | | | |
| 10 | know what to do next after a win? | | | |
| 11 | go on to the next fight without being prompted? | | | |
| 12 | play by hand because he wanted to, rather than reach for AUTO? | | | |

**Also write down, in your own words**
- Every moment you thought "what just happened?" or "that was not fair" (the stage and roughly when).
- Every sound that annoyed you, was too loud or too quiet, or that you could not match to what it was for. And
  every thing that happened with NO sound where you expected one (the base being hit is the one we suspect).
- How the card stops felt: too many, about right, too few? Did you ever pick without reading?
- Whether your thumb covered something you needed to see.

A NO in rows 2, 4, 8 or 9 on stages 1-6 is exactly what Pass 1 is meant to fix. A NO in rows 3, 6, 7 or 12 is
Pass 2 and Pass 3. After Pass 1 is built, play the same blocks again and fill in a second copy of the table.

## 7. Not checked

- A phone, a hand, a thumb, sound: section 6 is the plan for it; nothing in this file replaces it.
- The other 15 heroes. Three weapon classes were played (sidearm, twin pistols, heavy cannon); no rifle.
- The other modes (Expedition, Horde, Boss Rush, Today's Mission, Trials, Elite).
- The light player's kit and the rush kits were only spot-checked (section 1), not run as full baselines.
- Whether the economy model's player spends the way real people do. It is a careful, sensible spender who claims
  every free thing every day. A player who ignores his pods, quests and buildings is weaker than this kit.
- No pictures were taken: nothing on screen was changed.

## Review (9 Dec 2026, an independent check before merging)

Checked in the code and by running it again. Result branch: `review-c0base` (main + the baseline work + the fixes
below). SMOKE OK and MODES OK: 78 of 78, both on that branch.

**In short**
- The work holds. No game file was changed (only `tools/` and this document differ from main). The kit comes from
  the game's own rules, the baseline numbers come out again within noise, the hand test sheet has all twelve
  observations.
- Three things were corrected, and two findings are new: the stage 20 wall is the missing Med Bay, and the fights
  came out differently on the Pass 1 "seeing" branch (see "For whoever merges Pass 1").

**What was checked, and how**
1. *No game code.* `git diff --stat main review-c0base` lists six files: this document, `tools/balance_sim.gd`,
   `tools/dev/combat_baseline.sh`, `tools/dev/economy_check.gd`, `tools/dev/smoke.gd`, `tools/kits_today.json`.
   `tools/*` and `*.md` are left out of the APK.
2. *The two audits.* Their own logs (captures_review/combat_audit) show both played stage 12 with the same old kit
   (hero 10, weapon 4, buildings 2-2-1): the rhythm audit lost 3 of 3, the cards audit won 2 of 2. So there never
   were two kits at stage 12, only two tiny samples of one coin flip. Section 1 says this correctly.
3. *The kit.* The economy model was run again from scratch into a scratch file. At stages 20, 30, 40, 50 and 60
   it gave the same hero level, stars, weapon level and building levels as the file in the repo. The Fuel numbers
   (60, 5 a stage, one every 6 minutes), the income dial and the building slots (after stages 5, 10, 18) were read
   in the game's code and match. The older reviews' "the economy gives hero 35 / weapon 16 at stage 50" matches
   too (the file: 34 / 16).
4. *The "compile error" the model prints at start* (store.gd, "Motion" not found): harmless. Three error lines in
   the whole run, and the pods it opens pay real amounts (an Uncommon pod 536 coins on average).
5. *The baseline numbers.* Re-run on `review-c0base` with the documented script: stages 7 to 11, 20, 40 and 60,
   three heroes, by hand and AUTO, 12 fights a cell (576 fights); stage 12 Rook by hand 72 fights; stage 11 Rook
   72 fights; stage 20 with a Med Bay 72 fights. Logs in captures_review/rv_c0base/ (not in git).

**The baseline, played again** (Rook by hand; section 3 first, this review second)

| Stage | Won | Fight length, won (s) | Card stops | Most bugs on screen |
|---|---|---|---|---|
| 7 | 12 of 12 / 12 of 12 | 147 / 150 | 10.1 / 9.8 | 31 / 26 |
| 8 | 10 of 12 / 9 of 12 | 154 / 163 | 9.4 / 9.5 | 52 / 38 |
| 9 | 7 of 12 / 9 of 12 | 168 / 173 | 8.9 / 9.7 | 43 / 43 |
| 10 | 3 of 12 / 2 of 12 | 286 / 288 | 12.2 / 12.6 | 35 / 38 |
| 11 | 7 of 12 / 6 of 12 | 159 / 161 | 11.7 / 11.8 | 44 / 48 |
| 12 | 58 of 72 / 53 of 72 | 161 / 157 | 13.3 / 12.6 | 42 / 43 |
| 20 | 7 of 12 / 5 of 12 | 332 / 334 | 17.6 / 18.4 | 31 / 28 |
| 40 | 12 of 12 / 12 of 12 | 276 / 270 | 18.2 / 18.2 | 43 / 45 |
| 60 | 6 of 12 / 5 of 12 | 324 / 317 | 15.9 / 16.1 | 81 / 85 |

Over all 48 cells played again (three heroes, both pilots), 44 are within 3 fights of section 3. The largest
differences: Sparks on AUTO at stage 9 (6 then 1 of 12) and Sparks by hand at stage 11 (7 then 11). Card stops are
within one stop and fight length within about ten seconds wherever the win counts are close. Stage 10 for Sparks
and Patch came out 0 of 12 again, stage 20 0 or 1 of 12 again. Stage 7 by hand: 36 of 36 again.

**Corrected**
1. *The kit held two things a real player cannot have yet.* The economy model let its player buy drone levels by
   pilot level (the old gate) and Star Chart stars with no gate. So the rows of stages 7 to 12 hold one Star Chart
   star (bolt damage +1.5%) although the Star Chart opens after stage 12, and a drone level at stages 8 and 9
   although the drone opens after stage 9. Fixed twice: the simulator now leaves out the drone, the Star Chart and
   Research until the stage that opens them (`SIM_GATES=0` gives the old behaviour), and the model now asks the
   game's own gates, for the next time the file is made. The file itself was NOT made again (the baseline stands
   on it). Does it move the numbers? No: stage 12, Rook by hand, 36 fights each, 27 with the star, 26 without.
2. *The script waited a blind 6 seconds* for Godot to read its save-folder file before the next run could replace
   it. On a busy PC that can be too short. It now waits for Godot's first printed line. (A run that missed it would
   have stopped itself, not touched the real save: both tools refuse a folder that is not a test folder. But its
   table would have been silently empty; the script now says so.)
3. *"A difference of 3 fights or less means nothing" was too kind.* Playing the same cell twice gave differences of
   4 and 5 fights. One cell shows how far 12 fights can mislead: Rook on AUTO at stage 11 won 10 of 12 in section 3,
   10 of 12 again here, then 14 of 36 (by hand in the same run: 20 of 36, so AUTO is not safer there). Rule from
   now on: on the coin-flip stages (8, 9, 10, 11, 12, 20, 50, 60) a difference of 5 or less at 12 fights means
   nothing; judge a change there on 36 fights or more.

**New: the stage 20 wall is the Med Bay**

Section 1 left one thing unexplained: at stage 20 the weak old kit wins more often than today's. The old kit has a
Med Bay; today's test player does not, because the fourth slot only opens after stage 18 and he had not yet put
2,000 coins into it. (When the model was run again for this review he HAD built it by stage 20; in the file he
builds it at stage 21. It is that close.) Today's kit with a level-1 Med Bay added, 12 fights each:

| Stage 20 | Without Med Bay (section 3 / played again) | With a level-1 Med Bay |
|---|---|---|
| Rook, by hand | 7 of 12 / 5 of 12 (19 of 48 in section 4) | 11 of 12 |
| Rook, AUTO | 2 of 12 / 1 of 12 | 4 of 12 |
| Sparks, by hand | 0 of 12 / 0 of 12 | 2 of 12 |
| Sparks, AUTO | 0 of 12 / 0 of 12 | 1 of 12 |
| Patch, by hand | 3 of 12 / 1 of 12 | 6 of 12 |
| Patch, AUTO | 0 of 12 / 0 of 12 | 1 of 12 |

So for Rook by hand the stage 20 boss is no wall for a player who fills his new slot (about 9 in 10), and a wall
for one who does not (4 in 10). "The hero dies at stage 20" is the same thing seen from the other side: nothing
heals him. Sparks and Patch stay weak there either way, and so does AUTO. For the balance pass, not for the combat
passes: should the game point at the empty fourth slot before the stage 20 boss? Nothing was changed.
The command: `SIM_BASE="shield_gen,repair_bay,armory,medbay" SIM_BLV=4,4,3,1 BL_STAGES=20 bash tools/dev/combat_baseline.sh`

**For whoever merges Pass 1 (the "seeing" branch, review-c1warn)**

By accident this review first ran on a tree that also held the Pass 1 "seeing" work. That pass is meant to change
only what is drawn. The fights came out differently there:

| Rook, by hand | On main + this baseline | With the Pass 1 "seeing" branch on top |
|---|---|---|
| Stage 8 | 10 of 12, 9 of 12 | 5 of 12, 5 of 12 |
| Stage 12 | 58 of 72, 53 of 72 | 41 of 72, 27 of 48 |
| Stages 10, 20, 40, 60 | 2-3, 5-7, 12, 5-6 of 12 | 2-3, 6, 12, 7 of 12 (the same) |

This is not proof that Pass 1 makes stages 8 and 12 harder: the stage 11 cell above shows how far two honest
samples of the same code can sit apart. But it is the largest difference seen in this review, and it is in a pass
that should not move outcomes at all. Before review-c1warn is merged, run on it
`BL_STAGES=8,12 BL_RUNS=36 BL_HEROES=rook BL_PILOTS=human bash tools/dev/combat_baseline.sh`
and compare with what the baseline gives here: stage 8 about 19 of 24, stage 12 about 111 of 144.
`review-c0base` itself does NOT contain the Pass 1 work.

**Still open (nothing done about it)**
- Stages 1 and 2 are played as a brand-new save. Since the Home refinements (H1) the Supply Pod card shows after
  the first win, so a real player may already have a few hero levels at stage 2. Stage 2 is won 36 of 36 at
  level 1, so it changes no result.
- The model's player claims his daily gift before his first fight (the game shows it after stage 2). Small.
- The late kit is partly circular and may be a level generous at stages 40 to 60 (section 2, the honest list). Not
  re-examined: the kit made again agreeing with the file says the file is stable, not that the model is right.
- Twelve fights of one stage are played one after the other in one program. Whether they are truly independent
  of each other was not settled (stage 11 on AUTO: 20 of 24 in two programs that had played stages 7 to 10 first,
  14 of 36 in a program that played only stage 11). Worth one look before a later pass is judged on win rates;
  card stops and fight lengths do not have this problem.
- IMPLEMENTATION-QUEUE.md has no row for the COMBAT-PLAN passes; none was added (a shared file).
- The other 15 heroes, the other modes, the light and rush players as full baselines, a phone, sound: as section 7.
