# All twelve heroes with a realistic kit (2026-12-03)

Rudy asked: "Could you try the stages and Expeditions with different heroes, built up the way a regular person would
be?" Yes. This is the first round: every hero, eight stages, with the kit the economy model says a player owns when
he reaches that stage. About 900 campaign fights and 180 Expeditions were played by the test player. **No game file
was changed.** This file is the result and a proposed plan for you to decide on.

## The short answer

1. **No hero wins stage 60 every time.** The best are Frost and Patch, 5 of 6. Your target is 1-2 of 6.
2. **The heroes are far apart late.** At stage 60, four heroes win 0 of 6 (Rook, Nyx, Mirage, Blaze) and six win 4-5
   of 6. Guns that hit many bugs at once (splash, pierce, side shots, the heavy cannon, chill) keep up with the bigger
   crowds. Guns that hit one bug at a time (pistols, twins, Nyx's burst) fall behind from about stage 45.
3. **Early on it is the other way round.** Six heroes lose stage 10 or 20 most of the time, because they cannot kill
   the boss before the base falls.
4. **Expeditions are now far too easy.** All 144 attempts were cleared, and 2 fights were lost out of about 2,200. The
   old note "Expeditions 5-12 too hard" is out of date.
5. **AUTO is never safer than playing by hand.** That rule holds everywhere.
6. Almost every lost fight is **the base falling in the waves**. The hero going down or the boss winning is rare.

## How it was measured

- Test player: `tools/balance_sim.gd`, `SIM_KIT=econ`, each hero with his own weapon, true fire pace on (as in the
  game), 6 fights per cell. Expeditions: `tools/dev/expedition_sim.gd`, 4 attempts each.
- **The kit** (the same for every hero; it comes from the economy model of the 20-minutes-a-day player):

| Stage | Hero level (stars) | Weapon | Buildings (4) |
|---|---|---|---|
| 10 | 20 (2) | 7 | only 2, Lv.2 |
| 20 | 20 (2) | 9 | Lv.4 |
| 30 | 26 (3) | 12 | Lv.5 |
| 40 | 30 (4) | 14 | Lv.6 |
| 45 | 32 (4) | 15 | Lv.6 |
| 50 | 35 (4) | 16 | Lv.7 |
| 55 | 37 (4) | 17 | Lv.7 |
| 60 | 39 (4) | 18 | Lv.8 |

- The sim has no separate "regular player, 1 hour a day" kit. That player reaches each stage sooner, but with about
  the same kit per stage, so this table is the best stand-in we have.
- The kit leaves out the Research Lab, the Star Chart, the drone, mastery and chips. **A real player is a little
  stronger than this kit**, so real win rates will be a little higher than the tables show.
- Stage 10 uses the sim's older "expected" kit (only two buildings).
- Heroes of grade 3 and 4 (Hollow, Inkwell, Nyx, Ember, Mirage, Blaze) always fight at their own star step (3 or 4),
  even where the kit says 2 stars. That makes them look stronger at stages 10-20 than a real player's copy would be.
  Few real players own a grade-4 hero by stage 10.

## 1. Every hero, every stage (by hand)

Fights won out of 6. Stage 60 target: **1-2**.

| Stage | Rook | Sparks | Frost | Nyx | Ember | Hollow | Orbit | Patch | Tundra | Inkwell | Mirage | Blaze | All (of 72) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 10 | 6 | **0** | 1 | 6 | 6 | 5 | 1 | **0** | 1 | **0** | 5 | 6 | 37 (51%) |
| 20 | 6 | 1 | **0** | 5 | 6 | 5 | 1 | 3 | 2 | 4 | 6 | 5 | 44 (61%) |
| 30 | 5 | 6 | 6 | 5 | 6 | 5 | 3 | 6 | 6 | 6 | 6 | 6 | 66 (92%) |
| 40 | 5 | 6 | 6 | 2 | 6 | 6 | 4 | 6 | 5 | 6 | 2 | 3 | 57 (79%) |
| 45 | 3 | 6 | 6 | 3 | 6 | 6 | 5 | 6 | 6 | 6 | 5 | 2 | 60 (83%) |
| 50 | 1 | 5 | 6 | 2 | 5 | 6 | 6 | 6 | 4 | 5 | 2 | 1 | 49 (68%) |
| 55 | **0** | 4 | 5 | **0** | **0** | 6 | 5 | 6 | 5 | 4 | 1 | **0** | 36 (50%) |
| 60 | **0** | 3 | 5 | **0** | 3 | 4 | 4 | 5 | 4 | 4 | **0** | **0** | 32 (44%) |

How the lost fights ended:
- **Stages 10 and 20:** almost always the base fell **while the boss was up**. These heroes kill the boss too slowly.
  Their whole boss kill would take about 200-300 s, against Rook's 95-145 s.
- **Stages 40-60:** almost always the base fell **in the waves**, long before the boss. At 55 and 60 the weak heroes
  lose it as early as waves 4-8.
- Hero down: a handful of fights in all. A boss that was never killed: a few slow killers at 50-60 (Hollow, Tundra,
  Inkwell, Patch), cut off by the sim's 600 s limit. The game itself has no such timer.

### The AUTO checks

| Stage | Rook | Sparks | Frost | Nyx | Ember | Hollow | Orbit | Patch | Tundra | Inkwell | Mirage | Blaze | All |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 20 | 5 | 1 | 1 | 2 | 6 | 1 | 1 | 0 | 0 | 1 | 2 | 5 | 25/72 |
| 40 | 1 | 6 | 6 | 0 | 6 | 5 | 1 of 12 | 3 | 2 | 6 | 0 | 2 | about 38/72 |
| 60 | 0 | 0 | 2 | 0 | 0 | 1 | 0 of 12 | 0 | 1 | 1 | 0 | 0 | 5/72 |

- **"AUTO never safer than by hand": holds.** In no cell does AUTO beat the hand result by more than one fight (Frost
  at stage 20: 1 against 0, which is noise). AUTO is far worse late on (5 of 72 at stage 60, against 32 by hand).
- **"An under-levelled AUTO player must not win stage 20": NOT tested in this round.** These runs used the on-pace
  kit, not a kit 8 stages behind. The last check (after the fire-pace fix) found 2 of 12, so this rule was already
  shaky.
- Rook, Ember and Blaze win stage 20 on AUTO with an on-pace kit. That is allowed ("AUTO may win when well
  levelled").

## 2. The difficulty curve, 10 to 60

| Stage | 10 | 20 | 30 | 40 | 45 | 50 | 55 | 60 |
|---|---|---|---|---|---|---|---|---|
| All heroes, by hand | 51% | 61% | 92% | 79% | 83% | 68% | 50% | 44% |

Where it jumps:
- **10 and 20 are harder than 30.** That is the wrong way round. It comes from the six heroes who are slow on the
  boss (Sparks, Frost, Orbit, Patch, Tundra, Inkwell). Between 20 and 30 the kit grows a lot (hero 20 to 26, a third
  star, weapon 9 to 12), and they all start winning.
- **30 to 40: the first drop (92% to 79%).** The crowd grows again past 30 (count x2.1 at 30, x2.65 at 40). Nyx,
  Mirage and Blaze drop to 2-3 of 6 here.
- **50 to 55: the biggest drop (68% to 50%).** Stage 55 is on the Sentinel planet, and the new enemy family arrives
  in full. Stage 55 is about as hard as stage 60, even though it has 13 waves against 16. Ember loses all 6 at 55
  but wins 3 at 60, so stage 55 may suit some guns badly. This was not looked into.
- 60 is the hardest stage, as it should be, but only by a little over 55.

## 3. The outliers at 50-60, and why

**Too hard (0 of 6 at 60):**

| Hero | Gun | Element on the Sentinel planet | What the numbers show |
|---|---|---|---|
| Rook | pistol (one bug at a time; his build-up only grows on one target) | ion, the planet is weak to it (x1.2) | Fine to 40, then falls: 3, 1, 0, 0. The base falls in waves 5-7. Even the element bonus does not save him. |
| Mirage | pistol | nightmare, resisted (x0.9) | 2 of 6 already at 40. Her dodge saves the hero, not the base. Base falls in waves 3-8. |
| Blaze | twins, 4 bolts | solar, no bonus | Falls from 40: 3, 2, 1, 0, 0. Base falls in waves 5-8. |
| Nyx | rifle firing bursts of 3, slow (0.45 s) | nightmare, resisted (x0.9) | 2 of 6 from 40 on, 0 at 55-60. Base falls in waves 4-7. |
| Ember (stage 55 only) | rifle | solar, no bonus | 5-6 of 6 up to 50, 0 at 55, 3 at 60. |

The pattern: **guns that hit one bug at a time cannot clear the bigger crowds of 45-60.** The base dies to the
number of bugs, not to how hard they hit. The element counts for a little (Nyx and Mirage are resisted on planet 6),
but Rook has the bonus there and still loses everything. So the gun is the main cause.

**Above the target (4-5 of 6 at 60):**

| Hero | Gun | Why he copes |
|---|---|---|
| Frost (5) | fast rifle + chill | The true fire pace gave his rifle the biggest lift (measured: 3 of 9 to 8 of 9 at 60). Chill slows whole crowds. |
| Patch (5) | heavy cannon | Big shots, steady through 30-60 (6, 6, 6, 6, 6, 5). |
| Hollow (4) | heavy cannon, pierces every 5th shot | 6 of 6 from 40 to 55. Slow on the boss (median about 300 s at 50-60), which is where he loses. |
| Tundra (4) | heavy cannon, extra defence | Also slow on bosses (median 376 s at 50). |
| Orbit (4) | slow sniper with splash | The fastest boss killer. Weak early (1 of 6 at 10 and 20), strong late. |
| Inkwell (4) | rifle + side shots (40%) | The side shots cover the crowd. 0 of 6 at stage 10. |

Sparks and Ember sit near the middle (3 of 6). The old note "Sparks and Nyx weak at stage 60" is half true now: Nyx
yes, Sparks no.

## 4. Expeditions 1-12

Measured with Rook, Ember and Sparks, by hand, 4 attempts each. The kit is the one a player has at the campaign
stage where each Expedition opens (`runs.gd OPEN_AT`: 16, 20, 24 ... 58). The game really does lock each Expedition
until that stage, so this is the case players will meet.

| Expedition | Opens at stage | Enemies borrowed from stage (`Runs.DIFF`) | Rook | Ember | Sparks | Lives left (of 3) |
|---|---|---|---|---|---|---|
| 1 | 16 | 11 | 4/4 | 4/4 | 4/4 | 3-4 |
| 2 | 20 | 15 | 4/4 | 4/4 | 4/4 | 3 |
| 3 | 24 | 19 | 4/4 | 4/4 | 4/4 | 2-4 |
| 4 | 27 | 20 | 4/4 | 4/4 | 4/4 | 3 |
| 5 | 31 | 23 | 4/4 | 4/4 | 4/4 | 3-4 |
| 6 | 35 | 26 | 4/4 | 4/4 | 4/4 | 3-4 |
| 7 | 38 | 27 | 4/4 | 4/4 | 4/4 | 4 |
| 8 | 42 | 29 | 4/4 | 4/4 | 4/4 | 3 |
| 9 | 46 | 30 | 4/4 | 4/4 | 4/4 | 3-4 |
| 10 | 50 | 32 | 4/4 | 4/4 | 4/4 | 3-4 |
| 11 | 54 | 33 | 4/4 | 4/4 | 4/4 | 3-4 |
| 12 | 58 | 34 | 4/4 | 4/4 | 4/4 | 3-4 |

(Lives left shows 4 in a few runs, so a life can be won back during a run.)

- **144 of 144 cleared.** 2 fights lost out of about 2,200 (both Rook, Expedition 3). Every Champion and every
  Enraged pack was won.
- **Why:** the enemies are borrowed from a stage far below the one that opens the Expedition. Expedition 12 opens at
  stage 58 but fights like stage 34. The gap grows from 5 stages (Expedition 1) to 24 (Expedition 12).
- A fight lasts 30-50 s (elites 40-75 s). A whole Expedition is 7-8 minutes of fighting early, 15-22 minutes late.
- An extra check: when Sparks fights each Expedition with a kit about as strong as the stage the enemies come from,
  he clears only about 2 in 3 (23 of 36). So the enemy table itself is fine. **It just points at stages far below the
  player's kit.**

## 5. Proposed tuning plan (least risky first)

Nothing here is done. Each step is small, can be undone, and is measured before the next.

**Step 1. Expeditions: point the enemies at stages closer to where each Expedition opens.** (`runs.gd DIFF`)
- This affects the Expedition mode only, so it is the safest change.
- A first try: keep 1-4 a little easy and close the late gap to about 6-8 stages.

| Expedition | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Now | 11 | 15 | 19 | 20 | 23 | 26 | 27 | 29 | 30 | 32 | 33 | 34 |
| Try | 12 | 16 | 19 | 21 | 25 | 28 | 31 | 35 | 38 | 42 | 46 | 50 |

- Expected: Expeditions 1-4 stay friendly. From 5 on, a hero loses a life or two and sometimes the whole run.
- Re-measure: `expedition_sim` with at least Rook, Mirage, Blaze (weak late), Frost (strong late) and Sparks, 8
  attempts each. Aim for about 2 in 3 cleared on the first try (your call: decision 1).

**Step 2. Stages 10 and 20: a little less boss health.** (`battle.gd BOSS_FIRST_HP` 1.4 -> about 1.15;
`BOSS_TUNE` stage 20 health 0.85 -> about 0.7)
- This changes boss health only, not the crowd and not the hits.
- Expected: the six slow heroes kill the boss about 20% sooner and move from 0-1 of 6 to about 3 of 6. Rook, Ember
  and Blaze stay at 5-6 of 6.
- Sparks matters most here. He is the gift hero at stage 10, and a new player meets the stage 10 boss with him.
- Risk: the AUTO rule "an under-levelled AUTO player must not win stage 20" gets harder to keep. Re-measure that rule
  (kit 8 stages behind, 12+ fights), plus stages 10, 19, 20 and 21 for the six slow heroes.

**Step 3. Give the four one-target heroes a late answer to crowds.** (per hero, `battle.gd HERO_WPN`, or a
`weapon_steps.gd` milestone at weapon Lv.15, which the kit reaches at about stage 45)
- Rook: his pistol shots pierce one bug from weapon Lv.15. Mirage: the same, or her shots chain to a second bug.
  Blaze: his 4 bolts spread a little wider and each hits harder late. Nyx: a burst of 4 from Lv.15, or a smaller
  interval.
- These are tied to the weapon level, so early stages, where these heroes are already strong, do not change.
- Expected: Rook, Mirage, Nyx and Blaze go from 0 to about 1-3 of 6 at 55-60. Stages 10-30 stay the same.
- Risk: medium. Horde and Boss Rush (crowds and bosses) change for these heroes too.
- Re-measure: the four heroes at 40-60 (12 fights a cell), and a quick Horde and Boss Rush with each.

**Step 4. Then pull the whole field into 1-2 of 6 at stage 60, with more bugs.** (`battle.gd CROWD_LATE` 20 -> about
15, or a planet-6 count lift in `stage_data.gd FAMILY_COUNT` 0.9 -> about 1.0)
- Do this only after step 3. Doing it before would sink the four weak heroes further, and they are already at 0.
- This is your rule: more bugs on screen, not harder hits.
- Expected: everyone loses about 1-2 of 6 at 55-60. Frost and Patch go from 5 to about 3, and the middle heroes go
  from 3-4 to about 2. The kit leaves out the Lab, Chart and drone, so a real player lands a little higher. That is
  the "challenge for players beyond the kit" you asked for.
- Risk: medium-high. It touches every hero and every mode that borrows these stages (Expeditions after step 1, Boss
  Rush).
- Re-measure: all 12 heroes at 50, 55 and 60 by hand (12 fights a cell), AUTO at 60, and a run with a kit 5 stages
  ahead for the best two heroes.

**Step 5. Only if a hero is still 5-6 of 6 after step 4: trim him alone.**
- Frost first: his rifle's rate gain a level, `rate_per_level` 0.015 -> 0.010. This was already on the table after
  the fire-pace fix.
- Then Patch, if needed (heavy-cannon damage on his own overlay).

**Not proposed:**
- Boss changes at 50 and 60. Nobody loses to those bosses, except the slow killers, who lose by taking long.
- Harder hits anywhere.
- Easing stages 45-60 for everyone. That would make the strong heroes even easier.

## 6. What was not measured, and how sure the numbers are

- **6 fights a cell.** One fight is 17 points. A single cell of 3 of 6 could really be anywhere from about 1 to 5. The
  big gaps are real: 0 against 5 at stage 60, and the 72-fight stage totals. A gap of one or two wins between two
  heroes is not.
- Stages in between (for example 49 or 59) were not played, and neither were other ways of spending coins (weapon-
  first, base-first and so on, see REVIEW-difficulty-final.md section 12).
- The Lab, Star Chart, drone, mastery and chips are not in the kit. A real player is a bit stronger.
- There is no "regular 1 hour a day" kit in the sim (see decision 5).
- The test player dodges almost every boss shot. A person is hit more often. But late fights are lost by the base
  falling, not the hero, so this matters less than it sounds.
- Not run: the under-levelled AUTO rule at stage 20. The over-levelled run (kit 5 stages ahead) was planned only for a
  hero who won 6 of 6 at stage 60, and none did.
- Expeditions: 3 heroes only, by hand only, 4 attempts each, the "mixed" path only.
- Horde, Boss Rush and the other modes are in REVIEW-realistic-modes.md, not here.
- Nothing was played on a phone.

## Decisions for Rudy

1. **Expeditions: make them harder (step 1)?** They are trivial now. **My pick: yes**, with the "Try" row, aiming for
   about 2 in 3 cleared on the first try.
2. **Stage 10 and 20 bosses: less health (step 2)?** Six heroes, including your gift hero Sparks, mostly lose there.
   **My pick: yes**, and check the AUTO rule straight after.
3. **The four heroes at 0 of 6 (Rook, Nyx, Mirage, Blaze): give each a late crowd tool on his own weapon (step 3), or
   leave them weak?** Your target says every hero should win 1-2 of 6 at 60, and that a favourite hero should beat
   every planet. **My pick: give each a tool on his own weapon**, not easier stages.
4. **Then more bugs on planets 5-6 for everyone (step 4), with Frost trimmed only if he stays on top (step 5)?** **My
   pick: yes, in that order.** It keeps "difficulty by more enemies".
5. **Which player is "realistic"?** Today's kit is the 20-minutes-a-day player without the Lab, Chart or drone. **My
   pick: add a "regular" kit (1 hour a day, with Lab, Chart and drone levels from the economy model) to the sim before
   step 4.** That costs about an hour of building, and the final numbers then fit the players you mean.
