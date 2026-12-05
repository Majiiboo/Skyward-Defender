# The big balance pass: the plan

Written 5 Dec 2026 (overnight) by Claude, for Rudy to decide in the morning. **No game number was changed.** This is
a plan only. It pulls together LONGEVITY-MAP.md (your decision Q4: stagger the stage 45-60 costs and put one
play-changing unlock there), MEASURE-2026-12-04.md, BALANCE.md, REVIEW-difficulty-final.md, REVIEW-realistic-kit.md,
REVIEW-realistic-modes.md, the freeze notes (REVIEW-fz-*.md) and RESEARCH-TREE-PLAN.md section 13.

Tonight I also ran three small checks on today's build (after the freeze items were merged): the light player's
day-by-day model, the stage-10 boss with a day-one kit, and the stage 45-60 wall with the economy's kit. Their numbers
are marked **[tonight]**. Other tags as in MEASURE: **[fight]** = real test fights, **[model]** = the day-by-day
economy model, **[est]** = my own sums.

Your standing words, which this plan keeps: "patience is key", no rush; money buys speed, never the ceiling; every
player type has fun; free for a lifetime; no fixed pace target, but "leave the pace at 7 weeks until I run a test run".
And the owner rules: more enemies, never harder hits; AUTO never safer than a person; no new text on the fight screen;
ads rewarded only; no free healing.

---

## 1. The short version

1. **Five things are off**, all measured:
   - the **first boss** (stage 10) is a coin flip for a real new player, and is lost every time by one who never replays;
   - the **stage 45-60 wall**: the kit the economy delivers wins those stages 1-3 times in 10, and about ten tracks
     wait on the same coins at once;
   - **after stage 60 the endless Expedition is a walk** (80 of 80 won) while new heroes slow to one a month;
   - **Ember (the Legendary hero) is never reached in 180 days**, and the light player never reaches the weekly
     event's top prize;
   - **four heroes win 0 of 6 at stage 60** (Rook, Nyx, Mirage, Blaze): guns that hit one bug at a time.
2. **The pace itself is about right.** The model's light player clears stage 60 on day 42 (your 7 weeks = 49-51).
   The problem is not the average speed but **where the bumps are**: too steep at stage 10, a pile-up at 45-60, flat
   after 60.
3. **The plan, in order:** first make the test player honest (give him the Lab, Star Chart, mastery and drone the real
   player has; about an hour of tool work), then fix the funnel, then the wall (stagger costs + a crowd tool at weapon
   Lv.15 that is also the wall's play-changing unlock), then the heroes' spread, then post-60 (Expedition, Heat,
   event, beacons), then the modes' pay. **Small steps, each measured before the next, each one commit you can undo.**
4. **Six questions** for you at the end (section 8). The biggest: should the first boss be won by most new players
   on the first or second try (my pick: yes), and should the wall be closed by giving the player more kit or by
   easing the stages (my pick: more kit + staggered costs, no easing for the strong heroes).

---

## 2. What is off today (measured)

### 2a. The early funnel (stages 1-12)

| What | Number | Source |
|---|---|---|
| A player who only clears each stage once: stage 10 boss | **0 of 16** (hand and AUTO), first losses at stage 8 | MEASURE 1a [fight] |
| Day-one kit (Rook Lv.11, two stars, weapon 5): stage 10 boss | 5 of 10 by hand, 5 of 10 AUTO (MEASURE); **8 of 12 by hand, 7 of 12 AUTO [tonight]**. Together: **13 of 22 by hand, 12 of 22 AUTO** | [fight] |
| How the stage-10 losses end | Every one: the base falls while the Hive Mother is still alive. Boss kill takes 98-247 s (median about 140 s) [tonight] | [fight] |
| Day-one kit on AUTO at stages 8-9 | 4 of 10 and 3 of 10, where the person wins 10 of 10 and 9 of 10 | MEASURE [fight] |
| A lost boss try | about 4 minutes, a fifth of a light player's day | [fight] |
| The gift hero Sparks (and five other "slow boss killers") at stage 10 | 0-1 of 6 with the on-pace kit | REVIEW-realistic-kit [fight] |
| Stage 20 for the same six heroes | 0-3 of 6 (Rook, Ember, Blaze 5-6) | REVIEW-realistic-kit [fight] |
| Under-levelled AUTO at stage 20 (target 0) | 5 of 32 | BALANCE.md problem 7 [fight] |

### 2b. The middle (stages 20-45)

| What | Number | Source |
|---|---|---|
| Coins a won fight, light player | stage 10: 895, stage 20: 1,184, **stage 30: 842**, stage 40: 1,467, stage 45: 1,523, stage 50: 2,145, stage 60: 1,885 | [tonight][model] |
| Fights to pay for one upgrade | stages 1-20: 0.4-0.5; 21-30: 1.1; 31-45: 1.4; 46-60: 1.9 | [tonight][model] |
| The five-star Ascend | 80,000 coins = **37-55 fights** at stages 40-60; it takes the light player from day 21 to day 49 | [model] |
| All heroes, by hand, realistic kit | stage 10: 51%, 20: 61%, **30: 92%**, 40: 79% | REVIEW-realistic-kit [fight] |
| Days the light player needs | stage 20 day 4, 30 day 11, 40 day 21, 45 day 25 | [tonight][model] |

Two oddities: **stage 30 pays fewer coins than stage 20** (the income dial falls faster than the stage reward
rises), and **stages 10-20 are harder than stage 30** for most heroes (the kit jumps between 20 and 30).

### 2c. The stage 45-60 wall

| Stage | Economy kit, no Lab / Chart / mastery: by hand | AUTO | Kit the stages are tuned for: by hand |
|---|---|---|---|
| 40 | 9/10 | 3/10 | 7/10 |
| 45 | **3/10** | 2/10 | 7/10 |
| 50 | **1/10** | 2/10 | **3/10** |
| 55 | **1/10** | 1/10 | 9/10 |
| 60 | **2/10** | 1/10 | 10/10 |

(MEASURE 4a [fight]; tonight's re-run on the merged build: see section 2g.)

- Every loss is **the base falling in the waves**, mostly by wave 6-11 of 13-16, long before the boss.
- The model counts the Lab, Star Chart and mastery as about +20% kit and says the light player clears stage 60 on
  **day 42** (with only 0.6 hours of lost tries in all) [tonight][model]. The fight sim cannot give a kit those three,
  so **nobody knows whether the real wall is a few days or several weeks.** This is the biggest hole in our numbers.
- From day 25 to day 42 the light player's days end on "coins for levels" 11 days in 17. Ten tracks wait on the same
  coins: hero levels, the five-star Ascend, weapon 15-20, buildings 7-10, drone, Legendary and Mythic chips (none
  bought from day 25 to about day 90), mastery 5, Lab tiers 4-5, Elite 51-60, Expeditions 10-12 [model].
- **Nothing play-changing lands in the stretch**: weapon Lv.15's step is a small number (crit +20% hit, fire rate
  +5%); shape III is at Lv.20 (the light player has Lv.18 at stage 60); five stars (Specialty) is day 49.
- **Stage 50 is the hardest stage of the stretch** for every kit (tuned kit 3 of 10); Stormheart is the one boss that
  is slow on her own (170-326 s for Rook, never killed by Nyx).
- **The heroes are far apart:** at stage 60, Rook, Nyx, Mirage and Blaze win 0 of 6; Frost and Patch 5 of 6; the rest
  3-4. One-target guns cannot clear the bigger crowds (REVIEW-realistic-kit [fight]).
- Spending path matters: the same coins spent weapon-first win stage 50 5 of 6; base-first and "toys" (drone, Lab,
  Chart) 0-1 of 6 (REVIEW-difficulty-final 12 [fight]).
- One AUTO doubt: in the Heat note, plain stage 60 with a strong kit was **AUTO 5 of 8, by hand 2 of 8**. If real,
  that breaks "AUTO never safer". Must be re-checked.

### 2d. After stage 60

| What | Number | Source |
|---|---|---|
| Endless Expedition (12-50), light kits of day 42-180 | **80 of 80 won, not one fight lost**, by hand and AUTO. Its only cost is time (13-28 min) | MEASURE 3a [fight] |
| Expeditions 1-12 at the stage they open | 144 of 144 cleared (enemies borrowed from 5-24 stages below the opening stage) | REVIEW-realistic-kit 4 [fight] |
| Heroes owned, light player | 6 by day 42, then **one a month, almost only from the 30-day gift**; without it 6-7 for months | MEASURE 2b [model+est] |
| Ember | **0 of 100 runs in 180 days**, every player type | MEASURE 2b [est] |
| Weekly event top tier (400 points) | never reached by the light player (1 event fight a day) in 180 days, nor by the regular (2 a day) in 120; the heavy (4 a day) 11 times in 13 weeks | MEASURE 3b [model] |
| Pilot level | last door (Lv.55) on **day 17**: not a gate | [model] |
| Hero Cores | not the wall: Servo Joints pile up (171 spare on day 180); coins slow the hero | [model] |
| Heat (built, after stage 60) | planet 1: a good ladder. **Planet 6: a strong late kit wins Heat 2 a quarter of the time, Heat 3 never** (Swift enemies arrive at 3) | REVIEW-fz-heat [fight] |
| Heat AFTER THE OVERNIGHT FIXES (5 Dec) | **Easier, and not measured since.** (1) Planets 1-3: bug health now follows the "Like stage N" exactly (planet-1 Heat 10 x8.7 -> x5.7, about 35% less; planets 2-3 less too). (2) The sky ceiling (stage 60's field cap, about 69 at once): on planets 5-6 the crowd is already at it before Heat multiplies, so the extra Heat bugs make the fight LONGER, not the sky fuller: Heat's "more enemies on screen" pressure is gone there. The Heat rows above are from before both. | REVIEW-overnight.md "Second look" |
| Horde and Boss Rush (rebuilt in the freeze) | now climb with the kit: Horde wave 30 (stage-20 kit) to 60 (post-60 kit) | REVIEW-fz-modes [fight] |

### 2e. The modes' pay

| Mode | What is off | Source |
|---|---|---|
| Horde | **about 3x a campaign stage's coins** for the same 5 Fuel, win or lose (the wave purse: 20 + 4 x wave); strong kits now fight longer runs and earn more (stage-60 kit about 7,900 a run) | REVIEW-realistic-modes, REVIEW-fz-modes [fight] |
| Today's Mission | **84 of 84 won**, even at stage 59 (no campaign crowd); pays 1.5-2x a stage | REVIEW-realistic-modes [fight] |
| Bounties | 48 of 48 won to the mid game (the rule barely bites); 2-3 of 12 at stages 57-59 (the wall) | REVIEW-realistic-modes [fight] |
| Rank trials | open 10-15 stages ahead of the player; Pulsar (x2.0) easier than Nova (x2.4) before it | REVIEW-realistic-modes [fight] |
| Boss Rush | fair; slow heroes (Tundra) can drag a run past 30 minutes | REVIEW-realistic-modes [fight] |

### 2f. The Lab (Research Tree)

- 131 levels, **38.9 days** of lab time on one bench (was 24.5 before the levels inside nodes).
- The light model has 58 of 131 levels on day 42 and all 131 by about day 180 [model]. The Lab is not the brake;
  coins are. It spent only 24,300 coins on research by day 42 (against 134,350 on hero levels) [tonight][model].
- Not measured: whether players stall on the level-3 waits, and where the keystones (the play-changing nodes) land.

### 2g. Tonight's re-run of the wall

On the merged build, economy kit, by hand, 8 fights a stage: stage 45 **5/8**, 50 **3/8**, 55 **1/8**, 60 **2/8**
(table in section 9). Same picture as MEASURE: the wall is still there after the freeze, and stage 55 now loses the
base earliest (wave 8 of 13).

---

## 3. The goals of the pass

A target per player and per stretch of the game. "First try" = the first attempt at a stage with the kit the player
really holds on that day. All are first targets for you to change.

### 3a. By stretch (light player, 20 minutes a day, the main yardstick)

| Stretch | Target | Today |
|---|---|---|
| **First session** (stages 1-9, about 20 min) | Nothing lost by hand before stage 8; at most one loss in stages 8-9 for a player who replays nothing | First losses at stage 8 (6 of 8), stage 9 5 of 8 |
| **First boss** (stage 10, day 1-2) | Day-one kit: **7-8 of 10 first try** by hand; a once-only player: **3-5 of 10** (one or two replays close it: patience, not luck). AUTO a little below hand | 13 of 22 / 0 of 16 |
| Stage 20 boss | On-pace kit, every hero: at least 3 of 6 (Sparks too). Under-levelled AUTO: at most 2 of 16 | Six heroes 0-3 of 6; AUTO 5 of 32 |
| **Stages 20-45** | First try 60-80%, never a stage that is easier than the one 10 before it; no coin trough (a stage never pays less than the stage 10 before it) | 30 easier than 10 and 20; stage 30 pays less than 20 |
| **The wall, 45-60** | Real kit: first try 40-60% at 45, 30-50% at 50-55, 20-40% at 60; a lost stage is won within 1-3 days of play; **no more than 3 long tracks stalled at once**; one play-changing unlock inside it | 1-3 of 10; ten tracks stalled; none |
| Stage 60 by day | Light 45-55 (your 7 weeks), regular 25-32, heavy 11-16 | 42 / 24 / 11 (model, optimistic) |
| Every hero at stage 60 | Realistic kit: **every hero 1-3 of 6**, none at 0, none at 5-6 | four at 0, two at 5 |
| **Post-60** | A play-changing unlock within 14 days through month 6 (LONGEVITY target 1, the part balance can reach); a new hero every 3-4 weeks to month 6; Ember for a light free player in **month 5-7** (rare, but reached) | one hero a month, Ember never |
| Endless Expedition | First-try clear **60-75%** for the light kit of that day; a lost fight costs a life, a lost run is rare | 100% |
| Heat | Planet 1 Heat 10 and planet 6 Heat 5 both reachable within about 3 months of stage 60; no single step a cliff (no step more than about 30 points of win rate below the one before) | planet 6 cliff at Heat 3 |
| Weekly event | Regular reaches the top most weeks; light about 1 week in 2 | never / never |

### 3b. By player type

| Player | Goal of the pass |
|---|---|
| Light (20 min) | Wins the first boss in his first two days; never more than about a week stuck on one stage; always something worth chasing within 2 weeks |
| Regular (1 hour) | Reaches the event top tier most weeks; the endless Expedition is a real fight he usually wins |
| Heavy (2 hours) | Has a hard goal after day 30: Heat 7-10 on late planets, deep Expedition numbers, Horde past wave 60 |
| Pusher | The wall is a climb with steps (each lost try teaches; one more level wins it), not a cliff |
| Collector | Sees a new hero about every 3-4 weeks; Ember is a long-term goal, not a myth |
| Mode player | Horde, Boss Rush and Heat grow with him; no mode is "free coins" |
| AUTO user | AUTO wins early stages when well levelled, never better than by hand, and is not punished harder than a person at stages 8-9 (the first place he meets it) |
| Spender (once paid paths are on) | Buys speed (Fuel, beacons, rush), never a stage he could not win with his kit. Not part of this pass beyond a check |

---

## 4. The levers

Every lever is a named number. Ranges are where I would start measuring, not final values. "Why" says which goal it
serves. File: constant.

### 4a. The first boss and the funnel

| Lever | Today | Proposed range | Why |
|---|---|---|---|
| battle.gd `BOSS_FIRST_HP` (Hive Mother's health) | 1.4 | **1.15-1.25** | The losses are the base falling during a 140 s boss. About 15% less health takes about 20 s off her, which is what the day-one kit is short of. Touches stage 10 only. |
| battle.gd `CROWD_EARLY` (extra crowd on stages 6-17, top at 9-10) | 0.9 | **0.7-0.8** | Stages 8-9 are where AUTO and the once-only player start losing; it also thins the waves before the stage-10 boss. Still more enemies than stage 5 |
| battle.gd `BOSS_TUNE[20]` health | 0.85 | **0.7-0.8** | Sparks (the gift hero) and five slow killers lose stage 20. Watch the under-levelled AUTO rule |
| stage_data.gd `COIN_PAY` first point (stages 1-8 at 1.0) | 1.0 | unchanged | Early income is already fast (0.4 fights an upgrade); the fix is the fight, not more coins |

### 4b. The middle: no trough

| Lever | Today | Proposed range | Why |
|---|---|---|---|
| stage_data.gd `COIN_PAY` point [30] | 0.335 | **0.37-0.40** | Stage 30 pays 842 a win, less than stage 20 (1,184). Smooth the drop |
| stage_data.gd `COIN_PAY` point [40] | 0.305 | **0.32-0.34** | Same, smaller |
| (the [41]-[45] bump 0.48, then 0.29 at 46) | 0.48 | keep for now; re-shape in 4c | It is the old "lift before the wall"; it makes stage 45 pay more than 46-55 |

These two raise income in stages 25-40 by about 5-15%. To keep the 7-week pace, they are paid for in 4c (the costs
past stage 60 go up) or by a small cut at [56]-[60].

### 4c. The wall: stagger the costs (your Q4), and give it one play-changing unlock

The idea: the same total coins over the game, but **not all ten tracks asking at once at stages 45-60**. Move part of
the price of the big one-off steps to before or after the wall, where income is free.

| Lever | Today | Proposed range | Why |
|---|---|---|---|
| gates.gd `NEED.hero.coins` five stars (index 3) | 80,000 | **50,000-60,000** | The single biggest wait of the wall: 37-55 fights, day 21 to 49. Five stars = Specialty + look, the best payoff in the game; it should land inside the wall, not after it |
| gates.gd `NEED.hero.coins` red 1-2 (index 4-5) | 120,000 / 170,000 | **135,000-150,000 / 180,000-195,000** | Pays for the cut above; red stars are post-60, where the Expedition and Heat pay coins |
| weapon_steps.gd Lv.15 step, per class (`STEPS`) | crit +20% hit / fire rate +5% / range / rate | **a crowd tool for one-target guns**: sidearm "shots pierce one more bug"; twin "bolts spread a little wider"; Nyx's burst +1 shot; Mirage's shot chains to a second bug | The play-changing unlock Q4 asks for, at the level the light player reaches at about stage 45-48 (weapon 15 on day 25). It is also REVIEW-realistic-kit step 3 (the four heroes at 0 of 6). Uses effects the fight already draws (pierce, chain, spread): no new art, no new fight text. |
| base.gd `LEVEL_CUBE` (buildings) | 20 | **14-17**, for levels 7-10 only if the curve allows it | Buildings 7-10 are on the same coins and win little late (base-first 0 of 6 at 50). Cheaper late levels make the base a fair choice, not a trap |
| gear_data.gd `UPGRADE_CUBE` (weapon) | 2.0 | keep, or **1.8-1.9** only if the wall still needs it after the steps above | Weapon-first already wins; the weapon is the strongest lever and must not get cheaper than the rest without need |
| heroes.gd `LEVEL_CUBE` | 0.2 | keep | Hero levels are capped by stars anyway |
| chips.gd Legendary / Mythic prices (18,000 / 45,000) | as is | keep; check they are bought by day 60 after the steps above | None bought from day 25 to 90 |
| stage_data.gd `COIN_PAY` [46]-[55] | 0.29-0.31 | **0.31-0.34** only if, after the cost moves, the real kit still loses 45-55 more than 7 times in 10 | Last resort for income at the wall |

### 4d. The heroes' spread at 45-60 (after 4c)

| Lever | Today | Proposed range | Why |
|---|---|---|---|
| The Lv.15 crowd tools above | none | see 4c | Lifts Rook, Nyx, Mirage, Blaze from 0 of 6 |
| battle.gd `CROWD_LATE` (how fast the crowd grows past stage 30) | 20 | **16-18**, only after the four weak heroes are lifted | Pulls Frost and Patch (5 of 6) back to the field with **more bugs**, your rule |
| stage_data.gd `FAMILY_COUNT` planet 5-6 | 0.62, 0.9 | **0.65-0.7, 0.95-1.0** | The same, per planet; stage 55 is as hard as 60 today |
| Frost's rifle `rate_per_level` | 0.015 | **0.010-0.012**, only if he stays at 5-6 of 6 | Trim a single outlier alone |
| battle.gd `BOSS_TUNE[50]` health (Stormheart) | 1.15 | **1.0-1.05**, after Nyx's fix | She is the one boss that is slow on her own |
| battle.gd `SIGP_*` (the 12 signature powers) | first numbers | each signature 18-25% of the damage after it is taken | Measured at stage 30-40 only, 2 runs a hero |

### 4e. After stage 60

| Lever | Today | Proposed range | Why |
|---|---|---|---|
| runs.gd `DIFF` (Expeditions 1-12: the stage the enemies come from) | 11 ... 34 | **12, 16, 19, 21, 25, 28, 31, 35, 38, 42, 46, 50** (REVIEW-realistic-kit "Try" row) | 144 of 144 cleared; the gap grows to 24 stages |
| runs.gd `LATE_HP` (extra health an expedition past 12) | 0.04 | **0.08-0.12**, or make the base stage past 12 follow the player's best stage minus 10-15 (like Heat) | 80 of 80 endless runs won; expedition 50 is a stage-34 fight |
| runs.gd `PRIZE_LATE` | 3 beacons, 2 Hero Cores, 8,000 coins ... | keep, re-check once it can be lost | A harder run earns its pay |
| FIRST, before any Heat lever: re-measure Y10 on today's code | - | - | The overnight fixes made Heat easier (2d); the cliff below may be gone or moved |
| battle.gd `HEAT_CAP_STAGE` / `_field_top` (the Heat sky ceiling) | stage 60's field cap (about 69) for every step | let the ceiling grow a little with the Heat step up to a number **timed on a phone** (a plain stage 60 reaches about 45 at once) | Heat should press with more bugs on screen (the difficulty rule), within what a phone can draw |
| heat.gd `TWISTS` (Swift at 3) | 3 | **4** | Planet 6: Heat 3 is a cliff (0 of 8 for a strong kit) |
| heat.gd `COUNT_STEP` | 0.06 | **0.04-0.05** on planets 5-6 only, if 4 alone is not enough | Same cliff |
| heat.gd `FIRST` | same for every planet | **+1 beacon on planets 4-6 from step 5** (your Heat Q3) | Later planets are harder; same pay feels wrong |
| events.gd `TRACK` top tier | 400 points | **300-340** (or `EVENT_WIN` 20 -> 25) | Light plays about 7 event fights a week = about 175-210 points. 300 = reachable with about 10-12 wins: a regular every week, a light player who plays 2 event fights on some days |
| beacons.gd `LUCK_EVERY` (Legendary shards every N opens) | 100 | keep **100** (your 4 Dec choice); fix Ember's path through the event instead | You made Legendary rarer on purpose. With the event top tier reachable, its Legendary-tagged beacon every 4th week gives a light player about 15 Ember shards a month |
| beacons.gd `LUCK_SHARDS` | 25 | **25-35**, only if Ember still sits past month 8 after the event fix | Second lever, same goal |
| beacons.gd `SINGLE` / `BONUS` odds | 42/30/22/5/1 | keep | Your call of 4 Dec |
| Post-60 beacons a week (event, Keycard pods, 30-day track) | about 3.2 a week without Expedition | aim for **6-8 a week** with one Expedition every second day or some Heat | One hero a month is the "grow the roster" warning sign; this is mostly the Expedition and Heat pay, already built |

### 4f. The modes' pay

| Lever | Today | Proposed range | Why |
|---|---|---|---|
| battle.gd Horde wave purse (line ~1414, `20.0 + 4.0 x wave`; to become a named constant) | 20 + 4 x wave | **10 + 2 x wave** to **14 + 3 x wave** | 3x a stage's coins for the same Fuel |
| tools/dev/economy_check.gd | no Horde | add Horde runs (tool only) | The model misses the biggest coin farm |
| battle.gd `_crowd()` for Today's Mission | 1 (no crowd) | **0.4-0.6 of the campaign crowd** | 84 of 84 won; it should be lost now and then late (your call, question 5) |
| promotion.gd rank trials: open levels | Lv.13 / 23 / 28 for Pilot / Comet / Meteor | **about Lv.20 / 33 / 38** | Opens 10-15 stages early: a wall, not a goal |
| promotion.gd Nova / Pulsar counts | x2.4 / x2.0 | swap or smooth (x2.2 / x2.4) | Each rank harder than the one before |
| bounties.gd Swift limit | 300 s | **220-250 s** | The rule barely bites to the mid game |
| bossrush.gd `LATE_HP` | 1.22 | **1.15-1.18** | Slow heroes drag runs past 30 minutes |

### 4g. The Lab

| Lever | Today | Proposed | Why |
|---|---|---|---|
| research.gd `WAIT_S` | 1 min ... 48 h (38.9 days in all) | **keep** | The model finishes the tree about day 180; it is not the brake, and you want patience. Re-check only the level-3 waits of tiers 2-3 for stalls |
| research.gd `COST` | 500 ... 20,000 a node | keep | 24,300 coins by day 42: small |
| The "release valve" (open the next node at level 2) | not built | only if the model shows stalls on level-3 waits | Planned in RESEARCH-TREE-PLAN 13 |
| Keystone timing | unknown | measure: the first keystone should land inside the wall (day 25-45) | A play-changing node inside the wall helps Q4 for free |

### 4h. Not levers in this pass (on purpose)

- **Enemy hits** (`HIT_HERO`, `HIT_HERO_STAGE`): your rule. The base falls to numbers, not hits.
- **Beacon odds**: your decision of 4 Dec stands.
- **Pilot level**: not a gate; giving it a use is the planned overflow reward (LONGEVITY item 11), not balance.
- **Fuel**: only hurts the keen player in week 1.

---

## 5. How we measure each change

### 5a. First, make the test player honest (step 0, tool only, about an hour)

`tools/balance_sim.gd` gets a **"real" kit** (`SIM_KIT=real`): the economy kit **plus** the Research levels, Star
Chart talents, mastery, drone level and chips the light model holds at that stage (read from economy_check's day
lines). The sim can already give Research and talents (the "toys" build) and force a drone, so it is mostly wiring.
And a **regular kit** (1 hour a day) from the regular model. Without this the wall cannot be judged.

### 5b. The yardstick runs (before every step and after it)

"Hand" = the test pilot; "AUTO" = the game's autopilot. Each run in its own save folder.

| Yardstick | Run | Fights | Pass line |
|---|---|---|---|
| Y1 Funnel | stages 1-12, `SIM_KIT=auto SIM_WEALTH=1.0` and the day-one kit, hand + AUTO | 12 a stage | Day-one kit: stage 10 at least 8 of 12 by hand; once-only kit 3-6 of 12; stages 1-7 never lost by hand; AUTO at or below hand at every stage |
| Y2 Gift hero | Sparks and the other five slow killers, stages 10 and 20, on-pace kit | 8 a cell | each at least 3 of 8 |
| Y3 Under-levelled AUTO | stage 20, kit 8 stages behind, AUTO | 16 | at most 2 of 16 |
| Y4 Middle | stages 20, 25, 30, 35, 40, real kit, hand | 12 a stage | 60-85% each; no stage more than 15 points easier than the stage 10 before it |
| Y5 The wall | stages 45, 50, 55, 60, real kit, hand + AUTO | 16 a stage hand, 8 AUTO | 45: 40-60%, 50-55: 30-50%, 60: 20-40%; AUTO at or below hand |
| Y6 Every hero | all 12 heroes, stages 40, 50, 60, real kit | 8 a cell | at 60 every hero 1-3 of 8 is the target (0 is a fail; 6+ is a fail) |
| Y7 Pace | economy_check light 180 days, regular 120, heavy 90 | 1 each | stage 60: light day 45-55, regular 25-32, heavy 11-16; no more than 3 tracks stalled on the same day between stages 45 and 60; five stars inside the wall |
| Y8 Endless | expedition_sim, light kits of day 42, 60, 120 (`SIM_KIT=real`), expeditions 13-30 | 6 attempts a cell | 60-75% cleared first try; AUTO at or below hand |
| Y9 Expeditions 1-12 | Rook, Mirage, Blaze, Frost, Sparks, kit at each opening stage | 6 attempts | about 2 in 3 cleared first try |
| Y10 Heat | planets 1 and 6, steps 1-5 and 10, post-60 kits | 8 a cell | no step a cliff (more than 30 points below the one before) |
| Y11 Roster | the beacon opener (MEASURE 2b method), 100 runs | | light: hero every 3-4 weeks to month 6; Ember median month 5-7 |
| Y12 Modes | Horde and Boss Rush at kits 20/40/60; Mission at 40/60; rank trials at their opening kit | 4 a cell | Horde coins a minute within 1.5x a stage's; Mission lost now and then late (2-4 of 28) |
| Always | smoke.gd; modes_check.gd after any fight change | | SMOKE OK; MODES OK 78 of 78 |

**How sure:** 8 fights = about 15 points either way; 16 = about 10. A change counts only if it moves the number by
more than that, or two separate sets agree.

**Writing it down:** every change gets a row in BALANCE.md's change log (old, new, why, measured before and after)
and its own commit, so any one can be undone alone.

---

## 6. Order of work (small steps, each measured)

| Step | What | Levers | Measure | Time (Claude) |
|---|---|---|---|---|
| 0 | Honest test player: `SIM_KIT=real` and a regular kit | tools only | Y5, Y7 with the new kit = **the real baseline** | 1 hour + runs |
| 0b | Your own test run (your words: "leave the pace at 7 weeks until I run a test run") | | your notes | |
| 1 | The first boss and stages 8-9 | `BOSS_FIRST_HP`, `CROWD_EARLY` | Y1, Y3 | half a day |
| 2 | Stage 20 and the gift hero | `BOSS_TUNE[20]` | Y2, Y3 | half a day |
| 3 | No middle trough | `COIN_PAY` [30], [40] | Y4, Y7 | half a day |
| 4 | Stagger the wall's costs | five-star coins, red 1-2 coins, buildings `LEVEL_CUBE` late | Y7 (tracks stalled, day of five stars), Y5 | 1 day |
| 5 | The wall's play-changing unlock: Lv.15 crowd tools | weapon_steps.gd `STEPS` (+ per-hero rows) | Y6 (the four weak heroes), Y5, Horde / Boss Rush quick check with each | 1-2 days |
| 6 | Pull the field together at 50-60 | `CROWD_LATE`, `FAMILY_COUNT`, Frost trim, Stormheart | Y6, Y5, Y8 | 1 day |
| 7 | Expeditions 1-12 and endless | `DIFF`, `LATE_HP` | Y8, Y9 | 1 day |
| 8 | Heat cliff and pay | `TWISTS`, `COUNT_STEP`, `FIRST` | Y10 | half a day |
| 9 | Event and Ember | `TRACK`, maybe `LUCK_SHARDS` | Y11, Y7 | half a day |
| 10 | Modes' pay | Horde purse, Mission crowd, rank opens, Bounty limit, Boss Rush late | Y12, Y7 | 1 day |
| 11 | Re-run everything together | | Y1-Y12, modes_check | 1 day (runs in background) |

About 8-10 days of Claude's work, plus your test run. Steps 1-3 are small and independent; 4-6 belong together; 7-10
are post-60 and can wait for your notes. **Steps 1-3 can start as soon as you say yes; 4-6 wait for your test run**,
as you asked.

---

## 7. Risks

| Risk | What could happen | Guard |
|---|---|---|
| The test player is not a person | He dodges almost every boss shot, reacts in 0.25 s. A person is hit more and may lose differently | Late fights are lost by the base, not the hero, so this matters less; your test run and the friends' test (closed track) are the real check |
| Real kit still unknown | If the Lab, Chart and mastery are worth less than the model's +20%, the wall is much worse than day 42 | Step 0 first; no wall change before it |
| Pace drifts | Easing the funnel and the trough speeds up the first weeks; the wall changes may make stage 60 come too early | Y7 after every step; costs moved, not removed |
| AUTO rule | Easier bosses help AUTO too; the under-levelled AUTO rule (stage 20) is already shaky | Y3 after steps 1-2 |
| One hero runs away | A Lv.15 crowd tool or a signature power is too strong | Y6 per hero; trim one hero alone |
| Modes borrow the campaign | Expeditions, Elite, Bounties, Boss Rush use campaign stages; a crowd change at 50-60 moves them | Y8, Y9, Y12 after step 6 |
| Coin farm moves | Halving Horde can push players to another farm (Boss Rush, Mission) | Y12 coins a minute for every mode side by side |
| Old saves | Price cuts are fine; price rises at red 1-2 hit players mid-climb | Rises only on steps nobody can have reached yet in a test build; no refunds needed today (no players) |
| Noise | 8 fights swing about 15 points | 16 at the wall; two sets must agree before a number is kept |
| Too many changes at once | Can't tell which one did what | One lever group a commit, measured alone |

---

## 8. Questions for Rudy (my pick first)

1. **The first boss.** Should most new players win it on the first or second try (my targets: day-one kit 7-8 of 10;
   a once-only player 3-5 of 10, so a replay or two closes it)?
   **My pick: yes.** It is 20 minutes into the game; losing it 4 minutes at a time is where people quit. Patience
   still matters: the once-only player still loses it more than half the time.
2. **The wall: more kit or easier stages?** (a) Stagger the costs (five stars cheaper, red stars dearer), cheaper
   late buildings, and a crowd tool at weapon Lv.15, and only then, if needed, a little more income at 46-55.
   (b) Fewer bugs at 45-60 for everyone.
   **My pick: (a).** It keeps "more enemies", keeps the strong heroes challenged, and gives the wall a play-changing
   step, as your Q4 asked.
3. **The play-changing unlock at the wall:** the weapon's Lv.15 step becomes a crowd tool for one-target guns (pierce
   one more, a wider spread, one more shot in Nyx's burst, Mirage's chain), using effects the fight already draws.
   **My pick: yes**, for the four weak heroes; the heroes who already clear crowds keep their small number (or get a
   small boss-damage step instead, so nobody feels left out).
4. **The endless Expedition: a real fight (60-75% first try), or a relaxed daily reward that only costs time?**
   **My pick: a real fight.** Heat now covers "hard goals", but the Expedition pays the most beacons and Hero Cores
   after stage 60; a walk that pays the most is the wrong signal.
5. **Today's Mission and Horde pay.** Give the Mission a light crowd so a late Mission can be lost now and then, and
   cut Horde's wave purse to about half?
   **My pick: yes to both.** If you would rather keep the Mission a relaxed daily ritual that cannot be lost, I only
   cut Horde.
6. **Ember and the event.** Keep your rarer Legendary odds and make the event's top tier reachable (300-340 points
   instead of 400), so a light player meets Ember around month 5-7?
   **My pick: yes.** It keeps Ember special, uses a path that rewards playing (not luck), and fixes "the light player
   never sees the top prize" at the same time.

---

## 9. Tonight's runs [tonight]

Today's build (main of 5 Dec, the freeze merged: core tap, signatures, Heat, Horde and Boss Rush, chores), its own
save folder, nothing changed.

- **Economy model, light player, 180 days** (`ECON_ONLY=light ECON_DAYS=0 ECON_MAX=180 ECON_KITS=0`): stage 20 day 4,
  30 day 11, 40 day 21, 45 day 25, 50 day 31, **60 day 42**, the same as MEASURE. Kit at stage 60: Rook Lv.39 four
  stars, weapon 18, buildings 8/8/8/8, 58 of 131 Research levels, 15 Star Chart talents, 2,063 crystals unspent.
  What held him back: coins for hero levels 21 days, play time 15 days, coins for the Ascend 2 days, essence 3 days.
  Coins spent by day 42: hero levels 134,350, buildings 115,920, talents 73,200, weapon 65,180, Ascends 42,000,
  chips 34,200, research 24,300.
- **Stage 10 boss, day-one kit** (`SIM_KIT=auto SIM_HLV=11 SIM_STAR=2 SIM_WLV=5 SIM_STAGES=10 SIM_RUNS=12`): by hand
  **8 of 12** (4 losses: the base), AUTO **7 of 12** (2 base, 3 hero). The boss reached in every fight; a whole kill
  takes a median 144 s by hand, 137 s on AUTO; the shield ends at 0% in most fights. With MEASURE's 10 + 10:
  13 of 22 by hand, 12 of 22 AUTO. The freeze did not change the coin flip.
- **The wall, economy kit, by hand** (`SIM_KIT=econ SIM_STAGES=45,50,55,60 SIM_RUNS=8`, Rook, no Lab / Chart /
  mastery):

| Stage | Won | Average wave reached | Lost by | Boss / mini-boss kill when reached | Coins the kit left unspent |
|---|---|---|---|---|---|
| 45 | **5/8** | 12.0 of 13 | base, 3 times | 55 s (mini-boss) | 2,795 |
| 50 | **3/8** | 11.4 of 16 | base, 5 times | **226 s** (Stormheart) | 16,124 |
| 55 | **1/8** | 8.3 of 13 | base, 7 times | 17 s (mini-boss) | 33,106 |
| 60 | **2/8** | 9.5 of 16 | base, 6 times | 209 s | 2,017 |

  Together with MEASURE's 10 a stage: 45: 8 of 18, 50: 4 of 18, 55: 2 of 18, 60: 4 of 18. The hero never died; the
  base fell every time. **Stage 55 is the hardest by waves** (the base falls by wave 8 of 13), stage 50 the
  slowest boss. The test kit leaves 16,000-33,000 coins unspent at 50-55, so a player who spends everything is a
  little stronger (a known bend of the sim, REVIEW-realistic-modes).

Not run tonight: AUTO at the wall, other heroes, Expeditions, Heat, the modes. Raw outputs stayed in the session's
scratch folder.

## 10. Rudy's notes of 5 Dec (add to the pass)
- **Supply crates came too often** (shoot one: heal or bounty). Done now as a first step: a crate every fifth wave
  (waves 3, 8, 13; was every third: 5 on a long stage, now 3). Rudy: if they stay common, heal less (Medkit 40%,
  Shield patch 30%). Measure the late stages with the new rate before touching the heal.
- **Thornwing's wall gap narrower** (done: 124 -> 96 px, the hero is about 28 wide). Re-measure stage 5's boss fight
  (REVIEW-hive-miniboss.md table) by hand and on AUTO.
- **More target marks at once, later on** (Rudy's idea). Today a boss's AIM puts ONE mark on the hero (it follows him
  for BOSS_LOCK, stops, then the shots come; battle.gd "WHAT A BOSS FIRES"). Idea: from a later planet, a boss (or two
  shooters together) can put 2 marks down, rarely 3, so the safe space shrinks. None in the early stages. Claude's
  view: good, and it fits "harder by more on screen, not harder hits". Each mark keeps its full warning time, the
  marks never land on top of each other, and the autopilot already keeps out of every stopped mark (_boss_marks), so
  AUTO stays fair. A lever: MARKS_BY_PLANET, e.g. 1 on planets 1-3, up to 2 on 4-5, up to 3 on 6 and in Heat.
- **Expedition 1 felt easy** (Rudy beat it with Sparks fairly levelled and some research done; the final boss hit him
  but he dodged enough). Matches the measured note that the Expedition is too easy (section 2). Expedition 2+
  difficulty rises with the expedition, not with the player, so check that the ladder outgrows a player who levels
  as he goes: measure expeditions 1-4 with the kit a player has when each one opens (OPEN_AT stages).
