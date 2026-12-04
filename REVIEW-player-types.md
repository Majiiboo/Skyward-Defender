# Different kinds of players, six months (2026-12-03)

Rudy asked: there is no fixed pace any more. Players differ. The game must be fun for every kind of player,
with plenty to do in and outside the fight. Spenders can spend. A free player can play for a lifetime.
So: how do different kinds of players get on today, over six months?

**No game file was changed.** This is a model of today's game (dev462), not a playtest.

## The short answer

1. **Nobody gets stuck.** Every kind of player clears stage 60. A 10-minute player takes 2-3 months, a 2-hour
   player about 2-3 weeks.
2. **The real problem is what comes after stage 60.** Everyone runs out of new things to do long before six
   months. The order: the campaign ends, then buildings and the Lab are full, then the weapon, then the main
   hero. After that the player is only replaying stage 60.
3. **Coins are the only real brake.** Alloy, Cells, Cores and essences pile up into the tens or hundreds of
   thousands. Crystals pile up too: 4,300-5,600 at six months, even after buying all 12 heroes and four
   Season passes.
4. **All 12 heroes are owned by about day 60**, bought with free crystals. All 12 cost 3,150 crystals in
   all. The test player never levels them, so 11 of them stay at their first step.
5. **Money buys speed only. Confirmed.** Every level has the same ceiling for everyone. A big spender
   (about $650 in 6 months) ends the six months **below** a free player who plays 2 hours a day.
6. **Skill matters more than money.** A skilled player clears stage 60 two to three times sooner than a
   less skilled player who plays the same hour. The small spender is only 2-5 days ahead of the same free
   player.
7. **Rewarded ads give nothing outside the fight** (code: ads only refresh or double a fight card, or mend
   both at an Expedition station). Watching every ad helps a little in the fight: about 3-4 days sooner.
8. **Very little time goes on things outside the fight:** about 2-6 minutes a day. Customising, the other
   pillar Rudy wants, has almost nothing in it yet (Rook's two skins).

## How this was measured

- Tool: `tools/dev/economy_check.gd`, extended in a scratch copy for this study (not committed; the copy is
  in the worktree this study ran in). The test player plays **Rook only**, the way the existing tool always
  has. Every price, drop and timer is read from the game's own code. Time passes by moving the save's clocks.
- New things the test players now do: claim the 30-day track (the day-30 hero), take the first boss's gift
  (Sparks), buy heroes with crystals (cheapest first) or with spare coins, buy the Season premium track when
  they have 800 crystals, and keep playing to day 180 after stage 60 (replaying it).
- **Two answers for each player.** "Model" judges a fight by the hero's full damage number (Lab, Star
  Chart and mastery count). "Careful" counts only the hero, weapon and buildings. REVIEW-realistic-kit.md
  shows real fights at 50-60 are harder than the model says, so **the truth is nearer "careful"**.
  The kit tables below use "careful".
- Skill: "skilled" wins with a kit 15% weaker and spends smartly; "less skilled" needs a kit 15% stronger;
  "careless" buys at random and never saves for a star step. The ad watcher is modelled as 5% stronger in
  the fight (better card picks).
- Spenders (real money is switched off in the game today, so these are made-up but priced from store.gd):
  - **Small:** 20 minutes a day, the Starter Pack ($1.99) and the paid Monthly Pack every 30 days
    (assumed $4.99: 300 crystals and a Legendary pod). About $32 in 6 months.
  - **Big:** an hour a day, the 4,500-crystal pack ($49.99) every 14 days. Crystals go on heroes, the
    Season pass, up to 4 Fuel refills a day, Legendary pods and coins. About $650 in 6 months.
- Fuel (60 tank, one every 6 minutes), daily quests, the free pods, Patrol, events, trials and the Daily
  Challenge are all played as the game has them. **Not played:** Elite, Horde, Boss Rush, Expeditions,
  levelling a second hero, Looks.
- Two runs, 22 test players, 180 days each. Save folder `skybound_sim_players`.

## 1. The day each player clears stage 30 and stage 60

| Player | Plays | Stage 30 (model / careful) | Stage 60 (model / careful) |
|---|---|---|---|
| Casual | 10 min a day | day 14 / 23 | day 58 / **96** |
| Light | 20 min a day | 12 / 18 | 43 / 68 |
| Weekend | Sat + Sun, 2 x 45 min | 15 / 22 | 51 / 78 |
| Small spender | 20 min a day, ~$32 | 10 / 15 | 41 / 63 |
| Regular | 1 hour a day | 7 / 12 | 24 / 38 |
| Ad watcher | 1 hour, every ad | 6 / 8 | 21 / 34 |
| Less skilled | 1 hour | 9 / 15 | 32 / 55 |
| Careless | 1 hour, buys at random | 9 / 16 | 28 / 53 |
| Skilled | 1 hour | 4 / 4 | 12 / 19 |
| Big spender | 1 hour, ~$650 | 5 / 8 | 15 / 27 |
| Heavy grinder | 2 hours a day | 4 / 6 | 11 / 18 |

## 2. Where each player stands (careful model)

Stage reached, main hero (level and star step), weapon level, building level.
The tops: hero Lv.100 (Mythic V), weapon Lv.30, buildings Lv.10, drone Lv.20.

| Player | Day 7 | Day 30 | Day 60 | Day 90 | Day 180 |
|---|---|---|---|---|---|
| Casual | st.19, Lv.20 Rare, w9, b4 | st.32, Lv.30 Epic, w13, b6 | st.46, Lv.37 Epic, w17, b8 | st.57, Lv.42 Leg, w19, b8-9 | st.60, Lv.54 Mythic I, w25, b10 |
| Light | st.24, Lv.21 Rare, w9, b4 | st.40, Lv.33 Epic, w15, b6-7 | st.55, Lv.40 Leg, w19, b8 | st.60, Lv.47 Leg, w22, b9 | st.60, Lv.61 Mythic II, w28, b10 |
| Weekend | st.22, Lv.20 Rare, w9, b4 | st.37, Lv.32 Epic, w14, b6 | st.50, Lv.40 Epic, w18, b8 | st.60, Lv.44 Leg, w20, b9 | st.60, Lv.55 Mythic I, w25, b10 |
| Small spender | st.26, Lv.24 Rare, w11, b5 | st.41, Lv.34 Epic, w16, b7 | st.57, Lv.42 Leg, w19, b8-9 | st.60, Lv.47 Leg, w22, b10 | st.60, Lv.62 Mythic II, w29, b10 |
| Regular | st.26, Lv.24 Rare, w11, b5 | st.50, Lv.40 Epic, w18, b8 | st.60, Lv.49 Leg, w23, b10 | st.60, Lv.59 Mythic I, w27, b10 | st.60, Lv.81 Mythic IV, w30, b10 |
| Ad watcher | st.29, Lv.26 Rare, w12, b5 | st.53, Lv.40 Epic, w18, b8 | st.60, Lv.49 Leg, w23, b10 | st.60, Lv.59 Mythic I, w27, b10 | st.60, Lv.81 Mythic IV, w30, b10 |
| Less skilled | st.24, Lv.25 Rare, w11, b5 | st.41, Lv.37 Epic, w17, b8 | st.60, Lv.48 Leg, w22, b10 | st.60, Lv.58 Mythic I, w27, b10 | st.60, Lv.80 Mythic IV, w30, b10 |
| Careless | st.25, Lv.20 Uncommon, w12, b5 | st.42, Lv.30 Rare, w19, b8 | st.60, Lv.40 Epic, w25, b10 | st.60, Lv.50 Leg, w26, b10 | st.60, Lv.81 Mythic IV, w30, b10 |
| Skilled | st.40, Lv.30 Rare, w14, b4-6 | st.60, Lv.41 Leg, w19, b8-9 | st.60, Lv.50 Leg, w24, b10 | st.60, Lv.60 Mythic I, w28, b10 | st.60, Lv.82 Mythic IV, w30, b10 |
| Big spender | st.29, Lv.28 Rare, w12, b6 | st.60, Lv.46 Leg, w21, b9 | st.60, Lv.57 Mythic I, w26, b10 | st.60, Lv.65 Mythic II, w30, b10 | st.60, Lv.90 Mythic V, w30, b10 |
| Heavy grinder | st.37, Lv.31 Epic, w14, b6 | st.60, Lv.49 Leg, w23, b10 | st.60, Lv.66 Mythic II, w30, b10 | st.60, Lv.80 Mythic IV, w30, b10 | st.60, **Lv.100 Mythic V**, w30, b10 |

Drone (model): the light player Lv.4 on day 7, Lv.6 on day 30, Lv.8 on day 60, Lv.12 on day 180; the regular
player Lv.8 on day 30, Lv.16 on day 180; the heavy grinder Lv.20 (the top) on day 180.
The Lab (40 levels) is full by about day 60 for hour players. All 14 weapon chips are owned by day 60-90.

### Heroes owned (model)

| Player | Day 7 | Day 30 | Day 60 | Day 90 | Day 180 |
|---|---|---|---|---|---|
| Casual | 5 | 9 | 11 | 12 | 12 |
| Light / small spender | 6-7 | 10 | 12 | 12 | 12 |
| Weekend | 5 | 8 | 9 | 9 | 12 |
| Regular, ad watcher, skilled | 7 | 10 | 12 | 12 | 12 |
| Heavy grinder | 8 | 11 | 12 | 12 | 12 |
| Big spender | **12** | 12 | 12 | 12 | 12 |

Every hero other than Rook stays at his first star step (the test player never levels him).

## 3. Piles: what players have nothing left to do with

| At day 180 (model) | Light (20 min) | Regular (1 h) | Heavy (2 h) |
|---|---|---|---|
| Coins | ~20,000 | ~33,000 | **2.4 million** (nothing left to buy) |
| Crystals (after all 12 heroes + 4 Season passes) | 4,300 | 4,600 | 7,100 |
| Alloy | 89,000 | 326,000 | 786,000 |
| Plasma Cells | 9,600 | 44,000 | 111,000 |
| Void Cores | 170 | 840 | 2,100 |
| Essences (all kinds) | 550 | 2,000 | 5,000 |

- **Alloy and Cells pile up from the first month** (regular: 23,000 Alloy on day 30). They are never what a
  player waits on.
- **Keycards never pile up.** Every pod is opened at once (Uncommon about 3.5 a day, Epic about 1.8 a week).
- **Crystals pile up once the 12 heroes are bought** (day 60). The Season pass at 800 a month does not
  use them up.
- **Coins pile up once everything is full.** Only the heavy grinder gets there inside six months (his main
  hero is at the very top on day 180).

## 4. Walls: where each player waits

| When | Who | The wall |
|---|---|---|
| Week 1 | every 1-hour and 2-hour player | **Fuel.** 15-19 minutes a day with nothing to play in week one, about 5-10 in weeks 2-4, then never. The 10- and 20-minute players never run out. |
| Weeks 1-8 | 10- and 20-minute players, weekend | **Coins for levels.** Most of their days. A soft wall: each day moves them on. |
| Star steps | the careless player | **Saving up for the star step** (10,000 coins for Rare, 30,000 for Epic, 80,000 for Legendary). He spends as he goes and sits at a step for days. |
| About stage 50-54 | regular, weekend, ad watcher (careful model) | **The Legendary step needs 20 Energy Sparks and a Prime Coil.** Several days of waiting on essence. |
| Stages 45-60 | anyone whose favourite hero hits one bug at a time | **Hero choice** (REVIEW-realistic-kit.md): Rook, Nyx, Mirage and Blaze win 0 of 6 at stage 60 with a normal kit, while Frost and Patch win 5. This model cannot see that (it judges a damage number). **Rook is the hero every player starts with.** |
| After stage 60 | everyone | **Nothing new.** Only replays of stage 60, the modes, and levelling the next hero. |

### Dead zones (the campaign is over, the upgrades are full)

| Player | Campaign done (careful) | Buildings Lv.10 | Weapon Lv.30 | Main hero at the top |
|---|---|---|---|---|
| Casual | day 96 | between day 90 and 180 | after day 180 (Lv.25) | far off (Lv.54) |
| Light | day 68 | between day 90 and 180 | after day 180 (Lv.28) | far off (Lv.61) |
| Regular | day 38 | day 60 | between day 90 and 180 | after day 180 (Lv.81) |
| Heavy grinder | day 18 | day 30 | day 60 | **day 180** |
| Big spender | day 27 | day 60 | day 90 | after day 180 (Lv.90) |

## 5. Time spent outside the fight

| Player | Fighting a day | Menus a day (estimate) | Waiting on Fuel a day |
|---|---|---|---|
| Casual | 12 min | 2 min | 0 |
| Light, small spender | 22-27 min | 2-3 min | 0 |
| Weekend (per play day) | 85-95 min | 3-6 min | 8 min in week 1 |
| Regular, ad watcher, careless, skilled | 45-66 min | 2-3 min | 15-19 min in week 1, then 0-10 |
| Heavy grinder | 125-140 min | 4-6 min | 1 min |

The menu time is a rough estimate: a minute a sitting to collect the free things, 4 s a purchase, 8 s a pod,
3 s a quest. It does not count browsing. Even so, **upgrades and pods fill only a few minutes a day.** There
are few choices outside the fight: the best buy is almost always obvious.

## 6. Skill against play time against money

The hour-a-day player, careful model, the day stage 60 falls:

| Same hour a day | Day |
|---|---|
| Skilled (wins with 15% less, buys smartly) | 19 |
| Ad watcher | 34 |
| Regular | 38 |
| Careless buyer | 53 |
| Less skilled (needs 15% more) | 55 |

- **Skilled against less skilled: about 3 times faster** for the same time.
- **The small spender ($32)** against the free 20-minute player: day 63 against 68 (model 41 against 43).
  About a week at most.
- **The big spender ($650)** against the free hour player: day 27 against 38. Against the free 2-hour player
  he is slower (27 against 18) and ends six months lower (hero Lv.90 against Lv.100).
- In the fight, the hero matters most late on: on stage 60 a well-chosen hero wins 5 of 6 and a poorly
  chosen one 0 of 6 with the same kit (REVIEW-realistic-kit.md).

## 7. Can a free player play for a lifetime?

**Resources never run out. Things to do do.** A free player always earns more than he can spend. What runs
out, in order:

1. **The campaign** (stage 60): day 18 for the grinder, day 38 for the hour player, day 68-96 for the
   20- and 10-minute players.
2. **Buildings and the Lab**: about day 60 for the hour player.
3. **New heroes to buy**: about day 60 (all 12, with free crystals).
4. **The weapon** (Lv.30): between day 90 and 180 for the hour player, day 60 for the grinder.
5. **The main hero** (Lv.100, Mythic V): day 180 for the grinder, much later for everyone else.

What is still there after that, and **not measured here**: levelling the other 11 heroes and their weapons
(each the same climb again), Elite, Horde, Boss Rush, Expeditions (REVIEW-realistic-kit.md: these are too
easy now), events. The other 11 heroes are the biggest store of play, but today nothing pushes a player to
build a second hero once his first one beats everything.

## 8. Does spending buy speed only?

**Yes.** Every top is the same for everyone. Nothing that adds power is sold that play cannot also earn.
The free 2-hour player out-levels the $650 player.
The other side: **after about day 30 a spender has almost nothing worth buying.** The big spender's crystals
went into Legendary pods (24,900 crystals) and coins (40,000 crystals). Both only speed up a road he had
already finished. There is no cosmetic shop worth the name yet (Rook's two skins).

## 9. Recommendations

1. **Fill the time after stage 60 first.** It is the biggest gap for every kind of player. Campaign to 100
   (planned) helps the 10- to 20-minute players most. The hour players finish 100 stages too, so the modes
   need their own reasons as well (SCRAP-ECONOMY-PLAN: every mode has its own "home" part).
2. **Make the other 11 heroes the lifetime track.** Give a reason to build a second and third hero: planet
   or mode challenges that want a certain gun, roster bonuses for several heroes at a star, hero quests.
   A second hero should climb faster than the first (catch-up on coins or levels), so it never feels like
   starting again. Teach this tool to level a second hero before tuning it.
3. **Heroes come too fast by crystals today.** All 12 for 3,150 crystals, so about day 60 for an hour
   player. HERO-PROGRESSION-PLAN.md (shards from beacons, the first Legendary at about week 14) fixes this.
   Make sure crystals cannot buy straight round it.
4. **Give Alloy, Cells, Cores and essences a job, or drop far fewer.** They pile into the hundreds of
   thousands and never hold anyone back. Coins are the only real brake. The new part lines (hero, drone,
   base) should be tuned against these piles, with a Forge exchange (with daily limits).
5. **Build the Looks tab into the main crystal sink.** Customising is the pillar with the least in it, and
   crystals pile up from day 60 (4,300-7,100 at six months). Skins (300) and colourways (120) for every hero,
   base theme looks, drone and weapon looks: these give free players a goal and spenders something worth
   buying, with no power sold.
6. **Soften Fuel in week one for keen players.** 1-hour and 2-hour players lose 15-19 minutes a day in their
   first week, the week they are most keen. After that Fuel never bites. A bigger tank or more free stages
   (Energy.FREE_STAGES is 4) for the first days would fix it. Casual players never notice either way.
7. **Help the weekend player catch up a little.** He misses five days of daily gifts a week (9 heroes on
   day 90 against 12). Let a few missed daily gifts or quests be claimed later, with a small limit.
8. **Close the Rook wall.** Rook is everyone's first and most-built hero, and he wins 0 of 6 at stages 55-60
   with a normal kit (REVIEW-realistic-kit.md). That is where a less skilled or casual player who sticks
   with him will stop. Fix the single-target guns first; then show "a hero who suits this planet" before a
   hard stage.
9. **Decide about ads outside the fight.** Today an ad only helps inside a fight, so a free player who
   likes ads gains 3-4 days in all. If Rudy wants more for free players, a few capped ads a day (a second
   free pod open, double Patrol) keep "ads give extra, never block". This is Rudy's call.
10. **Give more choices outside the fight.** A few minutes a day go on menus, and the best buy is almost
    always obvious. Base themes, hero chips (planned), loadouts per planet and Looks add real choices.

## What was NOT checked

- Real fights. Wins come from a damage number (model) or a smaller one (careful), not from playing each stage.
  REVIEW-realistic-kit.md says stages 50-60 are harder than either for some heroes.
- Elite, Horde, Boss Rush, Expeditions, a second hero, Looks, refreshes bought with crystals.
- The paid Monthly Pack's price (none set in the game; $4.99 assumed). Real money is switched off in the game.
- The menu minutes are an estimate, not a measurement.
- HERO-PROGRESSION-PLAN.md and SCRAP-ECONOMY-PLAN.md are not built yet. Re-run after they are.
