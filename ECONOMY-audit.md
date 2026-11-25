# Economy audit (build dev369, 25 November 2026)

This replaces `ECONOMY.md`, which describes the game as it was at dev109 (gear sets, turrets). Every number here was read from the game's own tables by `tools/dev/economy_check.gd`, or measured by playing real fights with `tools/balance_sim.gd`. Nothing in the game was changed.

## Can a player finish the game without paying?

**Yes.** Nothing a player needs to clear stage 60 is sold for real money, and coins are never the thing that stops him: a test player who claims his quests clears stage 60 in 7 to 13 days of play without spending a single crystal.

There is one real danger to that "yes". It is problem 1 below. A player who does not find two particular pages gets stuck near stage 25 for good.

How sure am I? The prices, rewards and timers are exact. Whether a given kit wins a given stage comes from about 320 simulated fights played today, three per case. The test players never lose a fight they are strong enough for. A real player will lose some, so read the day counts as "at best".

## The problems, most serious first

### 1. Rook's first rarity step asks for something no stage drops

**What happens.** Rook is the hero everyone starts with. He is capped at level 10 until he ascends. He reaches level 10 at about stage 9, in the first half hour. The Ascend then asks for 2 Energy Sparks. No stage, no chest, no pack and no Store item gives an Energy Spark, because those all follow the weakness of the planet you are on, and no planet is weak to Energy. Crystals cannot stand in for it either.

Energy Sparks come from two places only. One is Modes > Trials > Energy (2 per step, 5 steps, once each). The other is Workshop > Craft (10 Cells + 2 Cores + 1,000 coins). Nothing on the Ascend sheet or on Home says so. The Trials card says "Shards for your heroes". The Home goal line shows the "Short of 2 Energy Spark" message only after every "Clear stage N" goal, so in practice never.

A player who knows gets there easily. The Energy trial's first step was won 3 times out of 3 by a level 4 Rook.

A player who does not know is stuck. I ran that player: every free thing claimed, but no Trials and no Workshop. He reaches stage 21 on day 2, stage 24 on day 4, stage 26 on day 14, stage 27 on day 24, and never reaches stage 30 in 240 days. By then he holds 10 million coins and 14,600 crystals that cannot help him. His weapon is stuck too, because the weapon cap follows the hero's step.

The Scout drone has the same problem. Its first step asks for 2 Energy Sparks as well.

Rook also has no shard planet. Every other hero's shards drop on a planet (Sparks has two). Rook's come only from his contracts (193) and his trial ladder (115), once. After that only the event store gives them (30 a week).

**Recommended fix.**
- First step asks for no essence: in the hero ladder change the essence for step 2 from **2 to 0**. Do the same for the drone ladder.
- Give Energy a home planet: make the Sentinel World (planet 6) weak to **Energy** instead of Electric. Electric keeps the Scrap Belt. Then every element has exactly one planet, and Rook's shards and sparks drop there like everyone else's.
- One line of text on the Ascend sheet: "Energy Sparks: Modes > Trials, or Workshop > Craft".
- Optional, and the code is already there: a cleared trial step can already pay 1 essence and half the coins on a replay, but the Trials sheet only ever offers the next step. Letting cleared steps be replayed would give every hero a steady essence source.

### 2. Real-money prices are on the Store page

**What happens.** The Store's first tab has a "Crystals" section with seven tiles that show dollar prices. A tap says "Opens with the Google Play release". The Offers > Weekly tab has a "Weekly bundle, SOON" tile and a line about a paid bundle. The launch build has no purchases, so these are things a player can see and never have.

**Recommended fix.** Hide them for launch. The exact places are in the list further down.

### 3. Stage 5 is a free, endless farm

**What happens.** Stages 1 to 5 cost no power. Stage 5 is a boss stage. Every win on a boss stage pays an Uncommon key, an essence, hero shards, Cells and sure salvage. That is every win, not only the first. I confirmed it with a real fight.

So stage 5 can be replayed for nothing: about 30 wins an hour, 30 keys an hour. Opened as Uncommon chests that is about 27,000 coins and 41 crystals an hour, on top of 10,000 coins from the fights. If three keys are crafted into an Epic key each time, it is about 237 crystals an hour. Power tokens do not limit any of it.

**Recommended fix.** Free stages **5 to 4**. Stage 5 then costs 5 power like every other boss stage. A new player's first sitting loses one fight.

### 4. The Expedition pays crystals without limit

**What happens.** One Expedition start costs 5 power for all eight stops. Every won run pays 30 to 80 crystals plus an Epic key, and it can be repeated all day. With the key opened that is about 56 crystals a run on planet 1 and 106 on planet 6. Nothing else in the game pays crystals at that rate. Fourteen planet-1 runs pay for the Season premium track.

**Recommended fix.** Pay the crystals and the Epic key on the **first won run of the day**. Later runs that day pay the coins and Uncommon keys only.

### 5. Losing a bounty on purpose farms coins for no power

**What happens.** A lost bounty gives its 5 power back. The coins, parts and pilot XP picked up in that fight are kept. So a player can fight most of a stage, lose on purpose, and repeat: about 30,000 coins an hour at stage 30 and 50,000 at stage 60, for no power.

**Recommended fix.** Keep the refund. A lost bounty fight keeps **none** of its coins and parts.

### 6. Money runs out of things to buy in the third week

**What happens.** After the campaign a regular player earns 45,000 to 60,000 coins a day. By day 30 he has bought nearly everything Rook can use: all 40 talents, 33 of the 40 research levels, his weapon at 30, the base at 10. He then sits on 265,000 coins and about 46,000 Alloy. The heavy player sits on 4.3 million coins. Everything left is locked behind shards, and shards come at about 30 a week.

The cause is the same as problem 7: income is far ahead of the cost curve from the first day.

**Recommended fix.** Not needed for launch. Later: a daily coin deal for shards, **10 shards of the hero on duty for 25,000 coins**.

### 7. The campaign is short

**What happens.** All 60 first clears together are 2.5 hours of fighting. The 20-minutes-a-day player clears stage 60 on day 13. The regular player on day 7. The two-hours-a-day player on day 3. The project notes aim at 30 to 40 hours.

The test player is always about eight stages stronger than he needs to be. One reason is the free Epic chest. It pays about 2,700 coins and 24 crystals every day from day one, when stage 1 pays 25 coins.

**Recommended fix.** This is a balance choice for you, not a launch blocker. If you want it slower, the cleanest single step is the free Epic chest: **once a week instead of once a day**. The Weekly Pack already gives an Epic key.

### 8. Four talent stars do nothing

**What happens.** Talent nodes 2, 12, 22 and 32 give "Turret damage +2%". Turrets left the game on 10 November and nothing reads that number. The four nodes cost 70,080 coins, a Core, four essences and a Coil.

**Recommended fix.** Change those four to **Drone damage +2%**, or to bolt damage +1%.

### 9. Counters that stop meaning anything

- **Pilot XP.** The pilot level stops at 60. A regular player is there on day 7. All 60 first clears alone give level 51. The highest door in the game is level 55. So the pilot-level doors, meant as the brake on money, do not brake, and "+PILOT XP" on the end screen is an empty number after week one.
- **Season XP.** The 30 tiers need 3,000 XP. A regular player earns about 480 a day and is done in a week of a 30-day season. Recommended: **250 XP a tier instead of 100**. That is 16 days for a regular player and 25 for a light one.
- **Ember's coin price.** Ember is crystals only. The coin and parts price written for her is never used. Her shards and Solar Flares drop from stage 5 for a hero the player cannot have for about a week. Harmless.

### 10. The device clock

The game is offline, so every timer trusts the phone's clock. Setting the clock forward a day refills power and re-arms the free chests, the spin, the calendar, the daily quests and Patrol. I read this from the code; I did not test it. It cannot be fixed without a server. With the planned sign-in and cloud save it becomes worth a second look.

## Real-money things to hide for launch

| What the player sees | File | Function |
|---|---|---|
| Store > Store tab > "Crystals": seven tiles with prices ($0.99 to $49.99, Starter Pack $1.99, Speed Pack $2.99), each tap "Opens with the Google Play release", and the line under them | `store.gd` | `_fill_main` calls `_fill_crystals_clean`; the list is `PACKS` |
| Store > Offers > Weekly: the "Weekly bundle, SOON" tile and the line "The paid bundle opens with the Google Play release." | `store.gd` | `_fill_offers2`; the words are `PACKS_FREE` "paid" |

Not shown today, but the same text sits in code that is switched off. Remove it when you tidy up: `store.gd` `_fill_crystals`, `_fill_offers` ("Paid: ... coming soon") and `_fill_exchange` / `_fill_exchange_clean`; `hub.gd` `_build_home` (the crystal pop-up says "crystal packs come with the Google Play release").

Not real money, so they can stay:
- The Speed Pack for 300 crystals (`store.gd` `OFFERS`). Only its $2.99 twin in `PACKS` goes.
- The Season premium track, 800 crystals (`season.gd` `unlock_premium`).
- Stage offers, 90 to 420 crystals (`stage_offers.gd`).
- Ember, the one "premium" flag in the game (`heroes.gd` `ROSTER`, read through `Gates.premium`). It means crystals only: 650. That is 5 to 8 days of play.

## If rewarded ads come at launch

I was told mid-audit that the launch build will have rewarded video ads and platform sign-in, and that real-money purchases still come later. So the list above still holds. There is no ad code in dev369, so this is advice, not a finding.

- Today a player never needs anything an ad could give. Coins and crystals overflow (problems 6 and 7). An ad reward will be ignored unless the free taps are tightened first (problems 3, 4 and 7).
- An ad should take the place of a crystal price, not add a new gift. Good places, with sizes that fit today's numbers: **+15 power, 3 a day** (the crystal refill is 30 power for 50 crystals); **the three extra spins** (30 crystals each today); **one extra card refresh a fight**.
- Do not put an ad on anything from problem 1. A hard stop behind an ad reads as a paywall.

## What a fight pays

One won fight, measured. A replay pays the same coins, parts and drops. Only the first-clear pilot XP is missing. A lost fight keeps the coins and parts picked up.

| Stage | Seconds | Coins | Alloy | Cells | Pilot XP (first / replay) | Power | Also, every win |
|---|---|---|---|---|---|---|---|
| 1 | 56 | 25 | 3 | 0 | 130 / 50 | 0 | |
| 3 | 45 | 172 | 3 | 0 | 209 / 89 | 0 | |
| 5 | 95 | 336 | 8 | 2 | 373 / 213 | 0 | key, Solar Flare, 2 Ember shards |
| 8 | 126 | 428 | 12 | 0 | 709 / 489 | 5 | |
| 10 | 150 | 728 | 18 | 3 | 913 / 653 | 5 | key, Solar Flare, 3 Ember shards |
| 15 | 151 | 1,290 | 37 | 2 | 1,785 / 1,425 | 5 | key, Arc Charge, 2 Sparks shards |
| 20 | 190 | 1,924 | 47 | 3 | 2,534 / 2,074 | 5 | key, Arc Charge, 3 Sparks shards |
| 30 | 187 | 2,317 | 71 | 10 | 3,267 / 2,607 | 5 | key, Frost Core, 3 Frost shards |
| 40 | 188 | 2,991 | 87 | 19 | 4,377 / 3,517 | 5 | key, Void Fragment, 3 Hollow shards |
| 45 | 139 | 2,212 | 83 | 14 | 3,671 / 2,711 | 5 | key, Dark Ember, 2 Nyx shards |
| 50 | 160 | 2,970 | 132 | 20 | 5,520 / 4,460 | 5 | key, Dark Ember, 3 Nyx shards |
| 60 | 156 | 3,715 | 175 | 22 | 6,207 / 4,947 | 5 | key, Arc Charge, 3 Sparks shards |

All 60 first clears together: 116,800 coins, 180,700 pilot XP (pilot level 51), 4,000 Alloy, 600 Cells, 11 Cores, 2.5 hours of fighting. The script prints every stage.

Cores almost never drop. They are made in the Workshop, 3 Cells each. Elite (8 power, from pilot level 10) adds 3 shards a win and, on a 5th stage, an Epic key and 2 essences.

## What things cost

| Thing | Cost |
|---|---|
| Hero levels | 1,890 coins to level 10; 6,840 to 20; 14,790 to 30; 39,690 to 50; 154,440 to 100 |
| Ascend to Uncommon | 2,000 coins, 5 shards, 2 essences, pilot level 5 |
| Ascend to Rare | 6,000 coins, 15 shards, 5 essences, pilot level 12 |
| Ascend to Epic | 15,000 coins, 40 shards, 10 essences, pilot level 20 |
| Ascend to Legendary | 40,000 coins, 100 shards, 20 essences, 1 Coil, pilot level 28 |
| Mythic I to V | 60,000 to 220,000 coins each; 150 to 500 shards each; 30 to 80 essences each |
| One hero to the very top | 733,000 coins, 1,710 shards, 297 essences, 21 Coils, pilot level 55, plus the 154,440 for levels |
| Heroes | Sparks 2,500 coins + 12 Alloy, or 60 crystals. Frost 8,000 + parts, or 160. Hollow 18,000 + parts, or 320. Nyx 40,000 + parts, or 650. Ember 650 crystals only |
| Weapon levels | 5,400 coins to level 10; 22,800 to 20; 52,200 to 30. Level 30 also needs 88 Cores, 190 Cells, 1,053 Alloy, 45 Barrels, 18 Lenses, 5 Coils |
| Weapon mastery | 400, 1,200, 3,000, 7,000, 15,000 coins per weapon |
| Chips | 800 to 45,000 coins each; all 14 are 115,200 |
| One building to level 10 | 25,650 coins, 63 Alloy, 10 Cells, 3 Cores |
| Research, all of it | 280,000 coins and 9 days of lab time |
| Talent map, all 40 | 910,200 coins, 22 Cores, 52 essences, 22 Coils |

Every material can be made from Alloy, Cells and coins in the Workshop. Every hero can be unlocked by playing. Energy Spark is the only material with no drop (problem 1).

## Crystals

**Coming in every day, on average:** daily quests 15, Daily Challenge 11, calendar 6, free spin 5, free Uncommon chest 1, free Epic chest 24, the pack keys 6, welcome-back gift 5, Season free track 8. That is about **80 a day**. The weekly event adds about 42 a day if its whole track is filled (about 16 wins a week): **about 120 a day**.

**One time:** career 180, trophies 950, collection book 500, star chests 420, bounties 630, Boss Rush 525, trials 120, codes 50. About 3,400 in all. The gold trophies are months away.

**What crystals buy, in days of play at 80 a day:**

| Price | Days | Thing |
|---|---|---|
| 60 | 1 | Sparks |
| 160 | 2 | Cpt. Frost |
| 320 | 4 | Hollow |
| 650 | 8 | Nyx, or Ember |
| 800 | 10 | Season premium track (it pays 650 back) |
| 300 | 4 | Legendary chest, or the Speed Pack |
| 520 | 7 | Night Bat drone body |
| 50 | under 1 | 30 power |
| 3,060 | 38 | all twelve stage offers together (90 to 420 each) |

**Nothing takes more than a month.** The dearest single thing is the Season premium track at 10 days. The twelve stage offers together are 38 days, but each is bought on its own.

The other side of this: the test players finished the game and spent no crystals at all. They hold 2,500 to 6,000 after 30 days. When billing arrives, crystals will have little pull unless something worth wanting is priced in them.

## Three players, 30 days

Each keeps Rook, claims every free thing, and buys the cheapest next upgrade, as the Home goal line and the buttons push. None does Elite, Horde, Boss Rush, the Expedition or rank trials.

**Light: one sitting of 20 minutes a day (about 7 fights)**

| Day | Stage | Rook | Weapon | Base | Coins | Crystals | Waiting on |
|---|---|---|---|---|---|---|---|
| 1 | 8 | Lv.17 Uncommon | 7 | 4/3 | 458 | 175 | time |
| 3 | 16 | Lv.20 Uncommon | 15 | 6/6/5 | 506 | 555 | time |
| 5 | 23 | Lv.30 Rare | 20 | 6/6/6/5 | 1,386 | 1,068 | time |
| 7 | 32 | Lv.30 Rare | 20 | 8/8/8/8 | 150 | 1,403 | time |
| 10 | 45 | Lv.40 Epic | 25 | all 10 | 4,040 | 1,942 | time |
| 13 | 60 | Lv.40 Epic | 25 | all 10 | 5,437 | 2,338 | done |
| 24 | 60 | Lv.50 Legendary | 26 | all 10 | 1,791 | 3,565 | done |
| 30 | 60 | Lv.50 Legendary | 30 | all 10 | 32,481 | 4,106 | done |

Power never ran out. He ended every day with about 20 or more left.

**Regular: one sitting a day until the power runs out (12 paid fights, about 37 minutes)**

| Day | Stage | Rook | Weapon | Base | Coins | Crystals | Waiting on |
|---|---|---|---|---|---|---|---|
| 1 | 14 | Lv.20 Uncommon | 9 | 4/3/3 | 975 | 402 | power |
| 2 | 23 | Lv.24 Rare | 15 | 5/5/5/5 | 227 | 685 | power |
| 3 | 31 | Lv.30 Rare | 20 | 7/6/6/6 | 3,209 | 947 | power |
| 5 | 49 | Lv.30 Rare | 20 | 10/10/9/9 | 3,139 | 1,225 | power |
| 6 | 58 | Lv.34 Epic | 20 | all 10 | 292 | 1,593 | power |
| 7 | 60 | Lv.40 Epic | 25 | all 10 | 6,387 | 1,819 | done |
| 15 | 60 | Lv.50 Legendary | 29 | all 10 | 5,369 | 3,030 | done |
| 25 | 60 | Lv.60 Mythic I | 30 | all 10 | 50,799 | 4,186 | shards |
| 30 | 60 | Lv.60 Mythic I | 30 | all 10 | 264,853 | 5,035 | shards |

**Heavy: three sittings a day, two hours in all (about 37 fights)**

| Day | Stage | Rook | Weapon | Base | Coins | Crystals | Waiting on |
|---|---|---|---|---|---|---|---|
| 1 | 34 | Lv.30 Rare | 20 | 6/6/6/5 | 787 | 747 | power |
| 2 | 58 | Lv.30 Rare | 20 | all 10 | 6,208 | 1,228 | 15,000 coins for the Epic step |
| 3 | 60 | Lv.40 Epic | 25 | all 10 | 17,502 | 1,680 | done |
| 5 | 60 | Lv.50 Legendary | 27 | all 10 | 1,763 | 2,064 | done |
| 9 | 60 | Lv.60 Mythic I | 30 | all 10 | 2,620 | 2,888 | shards |
| 30 | 60 | Lv.60 Mythic I | 30 | all 10 | 4,329,164 | 6,013 | shards |

Chest luck moves single numbers a little from run to run, and the finishing day by a day at most.

**Two what-ifs on the regular player**

- **Fights and quests only** (no Store freebies, no Patrol, no Daily Challenge, no event): stage 30 on day 3, stage 60 on day 7. The free things are not what carries him.
- **Never finds Trials or the Workshop:** stage 21 on day 2, then stage 24 to 27 for the rest of the month, Rook still level 10. This is problem 1.

## Walls

- **Coins:** none. The first time a test player waits for coins is the Epic step at stage 57 to 58: 15,000 coins, under a day.
- **Too little income:** only if quests are ignored. In the simulator a player with first-clear coins and nothing else loses about half his fights at stages 15 to 25. With half of that he loses everything from stage 15.
- **Hero held on a step** (simulator, 3 fights each): held at Common he wins through stage 20, then 2 of 3 at 22 and 25, 1 of 3 at 28, none at 30. Held at Uncommon he wins through 30, none at 45. At Rare with a maxed base he wins through 45 and 2 of 3 at 50 to 60. At Epic he wins 60 every time. So Rare is the least a player needs to finish, and Epic makes it comfortable.
- **The one real wall** is knowing where Energy Sparks come from (problem 1).

## Power tokens

- A full bar is 60: 12 paid fights, about 35 minutes of play.
- It refills in 6 hours. A day gives 240: 48 fights, about 2.3 hours of play.
- A new player: stages 1 to 5 are free, then 12 paid fights. He first sees "not enough power" after 17 to 18 fights, 35 to 40 minutes in, at about stage 14. After that it is one fight every half hour, or 30 power for 50 crystals. He has 150 to 400 crystals by then.
- The 20-minutes-a-day player never runs out.
- Verdict: reasonable. Power is the pace-setter, as intended. Problems 3 and 5 are the two ways round it.

## Time to finish

| | Stage 30 | Stage 60 | Rook Legendary |
|---|---|---|---|
| Light, 20 minutes a day | day 7 | day 13 | day 24 |
| Regular, one power bar a day | day 3 | day 7 | day 15 |
| Heavy, two hours a day | day 1 | day 3 | day 5 |

**To max one hero** (Mythic V, level 100): coins and pilot level are not the limit. Shards are: 1,710.
- **Sparks:** his shards drop at stages 15, 20, 55 and 60. About 7 weeks for a regular player, 2 to 3 weeks for a heavy one.
- **Rook:** 308 shards by play, then 30 a week from the event store, plus what crystals buy. About 5 months if crystals go on shards, close to a year if not.

## What I could not check

- **Nothing was played on a phone.** Every fight was the simulator's "human" bot.
- **24 of the 60 stages were measured,** three fights each. The rest are read off their neighbours. Salvage is luck, so single stages can be 20% off.
- **The test players never lose.** The rule for "strong enough" is a line fitted to the simulator results. Near that line a real player wins some and loses some.
- **Elite, Horde, Boss Rush, Expedition fights and rank trials were not played.** Their rewards are read from the tables. The time an Expedition run takes is my estimate.
- **The drone, chips, a second hero and a wingmate** are priced in the tables but the test players do not use them.
- **What the screens say.** Problem 1 rests on the words in the code (the Trials card, the goal line, the Ascend sheet). I did not look at the pages.
- **The device-clock trick** (problem 10) is read from the code, not tried.
- **Ads.** There is no ad code in this build. That section is advice.
- **Daily quests** are rolled by the script with the game's own pool, since the game's roll depends on the real date.
