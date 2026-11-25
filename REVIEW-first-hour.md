# The first hour, as a new player meets it (build dev369)

Written 2026-11-25. I started from no save at all and walked to the end of stage 12.
After each fight I did what a sensible new player does: read the one line on Home, claimed
what was free, spent coins where the game pointed. A test player flew the fights by hand
(no AUTO). I ran the walk twice: once sensibly, once as a player who never spends a coin.
Everything below was seen in the game itself: 13 Home visits logged, 45 screens captured.

Lines that start with "For the lead" name the file and the place, so the fix is quick to find.

Storyboards (three pictures, eight screens each, in order, with captions):

- `C:\Users\rudyd\AppData\Local\Temp\claude\30314be37bb6d026\8faeb47c-860d-4a83-b3d1-4a24b49bef14\scratchpad\hour_agent\storyboard_1_first_fights.png`
- `C:\Users\rudyd\AppData\Local\Temp\claude\30314be37bb6d026\8faeb47c-860d-4a83-b3d1-4a24b49bef14\scratchpad\hour_agent\storyboard_2_menus_open.png`
- `C:\Users\rudyd\AppData\Local\Temp\claude\30314be37bb6d026\8faeb47c-860d-4a83-b3d1-4a24b49bef14\scratchpad\hour_agent\storyboard_3_the_wall.png`

---

## (a) The five things that most need fixing before launch

### 1. Rook stops growing at level 10, and the way out is broken

This is the big one. Rook is the hero everyone starts with.

- A sensible player has Rook at level 10 **after stage 3 or 4**. Level 10 is his cap.
- The gold button on the Heroes page then reads **ASCEND**. It is greyed out.
- Under it: three small pills. `0/5` with a shard picture, `0/2` with a picture and no name,
  `2000` coins. Below: **"Collect what is in red"**. Nothing says what the items are or where
  they come from.
- The shards come from hero contracts (Quests > Career). They only open after stage 6.
  By stage 9 I had 13 of 5. That part works, once you find it.
- The unnamed item is **Energy Spark**. I ended stage 12 with 0 of 2. No stage, chest, bounty,
  Patrol or Store tile pays it. They all pay the essence of the planet you are on (Solar Flare on
  planet 1), and Rook needs his own. No planet in the whole game pays Energy Spark.
- One fight is meant to pay it: **Modes > Trials > Energy**. I played it five times and won five
  times. The win screen says "FIRST CLEAR: 300 coins + 2 Energy Spark + 10 Rook shards".
  The coins and shards arrive. **The Energy Sparks do not.** The save is the same before and after.
- The only other way is the Workshop: 10 Plasma Cells + 2 Void Cores + 1,000 coins for one
  spark. Two sparks come to about 32 Plasma Cells' worth of parts and 2,000 coins. After stage 12
  I held about 37 cells' worth in all. So it is only just possible by then, it empties you, and
  nothing tells you it exists.

Why it matters so much: almost everything hangs off the hero's level.

- His weapon cannot pass level 10 either.
- New cards and new evolutions unlock with hero level. So from stage 4 to stage 12 every fight
  offered the **same three evolutions** (Crossfire, Storm Volley, Railshot).
- After stage 12 I had 2,334 coins and nothing worth buying.

For the lead:
- The bug: `battle.gd`, `_end_run`, the element-trial block near the top. The reward is given, then
  the save is written with the trial progress, coins, crystals and hero, but **not the materials**.
  The Daily Challenge, Boss Rush and bounty blocks just below it all include the materials. One word to add.
- The Ascend sheet: `gear.gd`, `_level_sheet`. Each pill needs its name, and one line saying where to
  get it ("Rook shards: Quests > Career", "Energy Spark: Modes > Trials"). A tap that takes you there is better still.
- The Trials card in Modes says only "Shards for your heroes": `modes.gd`, the "trials" card. It should name the essence too.
- Worth a thought: let the first planet's boss stages pay one Energy Spark, so the starter hero is never stuck.

### 2. Every player can switch on "DEV MODE: unlock everything"

Settings is one tap from Home (menu, top right). The first thing on the page is a switch:
**"DEV MODE · UNLOCK EVERYTHING. Every hero, building, drone, weapon, mode and trial open;
upgrades and unlocks free; no power cost."** It is there in every build, also with the developer
flag off. One tap and the whole game is free.

Two more test switches sit on the same page: "New hero motion. The penguin from above, in moving
parts. Off = the old look" and "Show frame counter. A small fps number in battle, for testing".

For the lead: `settings.gd`, the DEV MODE card at the top of the page is not tied to
`BuildInfo.DEV`; the "DEVELOPER" section lower down is. Hide the card and the two test switches the same way.

### 3. A new player is shown "What's new, build dev369"

Win your first fight, go back to Home, and a sheet slides up: **"What's new. Build 1.0-dev369"**.
Eight notes about evolutions, hero signatures, bounties, the Base page. None of it means anything
after one fight. It is the first thing the game ever shows on Home.

For the lead: `whats_new.gd`, `due`. A save that has never seen any build should be stamped with
the current build quietly (in `hub.gd`, `_ready`), not shown the list.

### 4. Nothing sends a new player to the upgrades, until a wall at stage 11

Three things add up here.

- **The win screen's gold button is "Next stage".** It starts the next fight at once. Home, with
  its goal line and every announcement, is the small grey button beside it ("Back to Hub").
- **When you do go Home after a win, the stage you just beat is still selected.** PLAY replays it.
  From stage 6 that costs 5 power. You must tap the goal line or the small arrow to move on.
  Seen on every visit: after stage 8, Home said "STAGE 8 · Dust Veil".
- **You do not need upgrades for a long time.** My second walk never spent a coin: hero level 1,
  weapon level 1. It won stages 1 to 9 first try, three stars each. Stage 10 fell once, then was won
  with the hull at 6%. **Stage 11 was lost four times out of four**: the base falls in wave 5 of 13,
  about a minute in, with 27 to 29 bugs on screen. By then 5,311 coins sat unspent.
- **The loss screen does not help.** It says "BASE LOST" (also when it was the hero who fell),
  three red crosses, "Reached wave 5 of 13", and two buttons: "Retry" and "Back to Hub".
  Each retry costs 5 power; after four losses I had 10 power left.

For the lead:
- `hub.gd`, `_load_save`: after a first clear, select the next stage. (Or set it in `battle.gd`, `_end_run`.)
- `battle.gd`, `_show_end`: on a loss, one line that says what to do ("Level up Rook on the Heroes page")
  and a button that goes there. Say "HERO DOWN" when it was the hero. "Hub" is called Home everywhere else.

### 5. The "NEW" announcements cannot keep up

Home announces one new thing per visit. That rule is good: I never saw two full screens in a row.
But 17 things open in the first 12 stages, there were only 13 visits, and three of those went to
"What's new" and two paid offers. So a queue builds up, and it was in a poor order.

What I saw before I changed the order:

| Thing | It opened | It was announced |
|---|---|---|
| Workshop | meant for stage 8 | after stage 4 (it opens as soon as you hold 3 Alloy) |
| The Base | stage 5 | one visit late (a paid offer took its visit) |
| Daily Challenge | stage 5 | after stage 6, after I had already played it |
| Expedition | stage 5 | after stage 9 |
| Patrol | stage 6 (its button is on Home from then) | after stage 11 |
| Drone (it flies with you from pilot level 8, about stage 7) | stage 7 | not yet by stage 12 |
| Daily twists (they change every fight from stage 11) | stage 10 | not yet by stage 12; about stage 18 at that pace |
| Promotion, Elite, Weekly event, Loadouts | stages 4 to 12 | not yet by stage 12 |

After stage 12, seven announcements were still waiting.

I changed the order (see "What I fixed"). Things that appear inside the fight now come first.
The queue itself is still there.

For the lead: `hub.gd`, `_announce_new` and the block above it in `_ready`.
- When two or more are waiting, show them as one short list instead of one a visit.
- Do not let a paid offer take the visit when something new is waiting. The offer already has its red dot.
- `unlocks.gd`, `open`: the rule "the Workshop also opens as soon as there are enough parts to merge"
  opens it after the first or second fight. Drop the rule, or wait for stage 5.

---

## (b) The journey, stage by stage

"Home visit" below means: what covered the screen when Home opened, the goal line under the
stage name, and how many announcements were still waiting.

**First launch.** No pop-ups. Home shows "STAGE 1 · HIVE WORLD", "Ember Reach", one line:
"Win your first fight", and a gold PLAY with a "FREE" tag. Calm and clear. Four round buttons on the
right have no names (chest, a pilot, a calendar, a ribbon). The Store tab and the ribbon carry red dots.

**Stage 1** (57 s, won, untouched, 2 card picks).
- The commander's message first: "HIVE WORLD. Planet 1 of 6. Pilot, the swarms come from this
  planet. Hold the base, thin the swarm, and find the Hive Mother." The fight waits for "Launch". Good.
- Then three boxes at once in the first four seconds, while the first bugs arrive: "NEW ENEMY: Scout",
  "STAGE 1 · EARN 3 STARS" with three lines, and "HOLD TO FIRE, DRAG TO FLY". They do not overlap,
  but it is a lot to read with a finger already on the screen.
- First card pick at 16 seconds: "LEVEL 2. Choose a power card". Three cards, one line each,
  "Refresh (1 left)", "Tap a card to take it · hold to read more". Clear.
- It paid 26 coins. The first hero level costs 90.
- Home visit: **"What's new, build dev369"**. Goal line: "Clear stage 2: your hero's ability". Waiting: 0.

**Stage 2** (45 s, won, untouched, 4 picks).
- New enemy: Drifter.
- At 25 seconds: a pick titled **"EVOLUTION. Three hero cards earned it · choose one"** with a single
  card on it (Crossfire). There is nothing to choose. The "Refresh (1 left)" button is still there
  and would be thrown away. A new player meets evolutions here, in the second fight, with no word on what one is.
- Home visit: "HERO ABILITY" (on time). Goal: "Clear stage 3: the AUTO pilot". Waiting: 1.
- The goal line does not mention levelling up, though I had 221 coins and a level costs 90.
  That is by design for the first three stages.

**Stage 3** (46 s, won, untouched, 5 picks). New enemy: Spitter. First runner lane.
- Home visit: "AUTO PILOT" (on time). Goal: "A free chest is waiting". Waiting: 2.
- **The Store, first visit.** Very generous: a daily gift, a free Uncommon chest, a free Epic chest,
  three free packs, and the two keys from the packs open two more chests. In one sitting I had
  about 2,500 coins in hand, 130 crystals, and a pile of parts.
- **Heroes page, first visit.** Clean. One gold "LEVEL UP". The Level Up sheet is good: numbers now
  and next, the next perk, the price in the button, "Hold to keep levelling".
- With the Store's coins Rook went from level 1 to **level 10, his cap,** in that one visit.
  The weapon went to level 3. The levelling game was over after three stages.
- Quests: three daily quests, a trophy and a repeat quest were ready to claim.

**Stage 4** (76 s, won, untouched, 8 picks, 2 evolutions). New enemy: Diver.
- Home visit: **"WORKSHOP"** ("Merge parts into better parts and craft materials"). Early: see finding 5.
  Goal: "A star chest is waiting in the Campaign". Waiting: 2.
- The Daily Spin opened. Pilot level 5 opened Promotion, Trials and Horde in Modes, unannounced.
- The gold button on the Heroes page now says ASCEND, greyed, "0/5", "0/2", "2000". See finding 1.

**Stage 5, the first mini-boss** (95 s, won, untouched, 9 picks).
- Home visit: **"STAGE 5 OFFER. A bundle worth 270 crystals for 90."** I had 150 crystals, so it can be paid.
  Goal: "Today's challenge is waiting". Waiting: 5 (The Base, Daily Challenge, Expedition, Repeat quests, Promotion).
- Too much opens at once here: the Base page, the Daily Challenge, the Expedition and a paid offer.
- **Daily Challenge** (78 s, won easily). The goal line sent me there before the game had announced it.
  The small hint card on the Modes page did explain it.
- Second Home visit: "THE BASE". Its text said "Your base has its first slot". Two slots are open and
  the first already holds the Shield Generator. Reworded.
- **Base page, first visit.** A good page. Pod 1 already carries a "PULSE" tag, two stages before the Core Pulse exists.
  Repair Bay costs 800; I had 760.

**Stage 6** (110 s, won, untouched, 13 picks, 3 evolutions). A big step in the fight, all at once:
- 11 waves instead of 7. Three supply crates. The first armoured bugs. Bigger groups in formation.
- Each fight now costs 5 power (stages 1 to 5 are free).
- On the menus: Patrol (a new button on Home), hero contracts, daily deals, bounties.
- Home visit: "DAILY CHALLENGE" (already played). Goal: "Clear stage 7: the Core Pulse". Waiting: 4.

**Stage 7** (115 s, won, shield down to 90%, 13 picks).
- Home visit: "CORE PULSE" (on time). Goal: "A star chest is waiting in the Campaign". Waiting: 5.
- Quests > Career now shows "Rook on contract". The first contract paid 4 Rook shards.
- Pilot level 8: the drone starts flying with you. No word about it.

**Stage 8** (124 s, won, 14 picks). First special waves ("rush", "swarm").
- Home visit: "SEASON PASS" (on time). Waiting: 5.
- Goal: **"Clear stage 10: Scrap Belt + game speed x1.5 + base slot 3"**. 411 points wide on a
  480-wide screen. Its end ran in between the side buttons. Shortened: see "What I fixed".

**Stage 9** (133 s, won, shield 96%, 15 picks).
- Home visit: "EXPEDITION" (four stages late). Waiting: 5.
- 13 Rook shards now. The Ascend sheet moved on to "Short of 2 Energy Spark".
- The weapon reached level 9 and stopped: level 10 wants 2 Void Cores and I had none.
  The Workshop turns 3 Plasma Cells into 1 Void Core. Nothing on the Weapon page says so.

**Stage 10, the Hive Mother** (140 s, won, shield 80%, hero untouched, 15 picks).
- The win screen here says "NEW SUIT: COMMANDER ARMOUR. Switch suits in Gear". There is no Gear page.
- Home visit: **"STAGE 10 OFFER"** (360 crystals' worth for 120). Waiting: 7.
- Planet 1's third star chest: 1,200 coins, 40 crystals, an Epic key.

**Stage 11, Scrap Belt** (132 s, won, shield down to 55%, hero down to 75%, 18 picks, two stars).
- Commander's message, new enemies Mite and Hulk, the first shielded bug, the first planet hazard,
  and the first daily twist on a stage. The twist had not been announced.
- The first stage that pushed back. 21 bugs on screen at the worst moment.
- Home visit: **"PATROL"**, five stages after its button appeared. Its text promised "spare gear",
  which no longer exists. Reworded. Waiting: 6.

**Stage 12** (132 s, won, shield down to 42%, hero down to 79%, 15 picks, two stars).
- Home visit: "RESEARCH LAB" (on time). Goal: "Season rewards are waiting". Waiting: 7.
- End state: hero 10 of 10 (stuck since stage 4), weapon 9, three buildings at level 5,
  2,334 coins, 472 crystals, 19 Rook shards, 0 Energy Sparks.

**Every one of the 13 Home visits opened with something full-screen.** Never two. But never none.

### Pages on their first visit

| Page | What a new player sees | Verdict |
|---|---|---|
| Home | One goal line, PLAY, unnamed round buttons (four at first, six by stage 8) | Clear. The buttons could use names. |
| Heroes | Rook, one gold button, Weapon tile, Talents / Stats / Cards | Clear |
| Level Up sheet | Now and next numbers, price in the button | Good |
| Ascend (same sheet at the cap) | Three unnamed pills, "Collect what is in red" | Dead end (finding 1) |
| Weapon | The gun, three locked chip sockets "Lv.10 / Lv.20 / Lv.30", four weapon tiles, UPGRADE | Clear. A locked tile says "Hero Lv.5" but not that it then costs 2,000 coins. |
| Base (after stage 5) | The base with four pods, one building card, a grid of buildings | Good |
| Workshop | Your parts, "Merge 3 into 1" | Clear |
| Store | Gift strip, three chests, coins, then real-money tiles | Good at the top. The money tiles do nothing (see below). |
| Store > Offers | Daily / Weekly / Monthly / Stage | Clear. "Daily Spin: Stage 4" means "after stage 4". |
| Store > Event | "0 event tokens. The weekly event opens after stage 10." and six things to buy with tokens | A whole tab for something locked until stage 10 |
| Modes (stage 1) | Campaign, and Expedition "Locked. Opens after stage 5" | Clear |
| Modes (stage 6) | Seven cards. The weekly event card is titled only "Borrowed Wings" | Promotion, Trials, Horde never introduced |
| Quests | Five daily quests, a done / 5 bar | Clear. Day-one quests can ask for things not met yet (a boss, Spitters). |
| Campaign map | The story note "First contact" opens by itself | Fine |
| Settings | DEV MODE first (finding 2) | Must be cleaned for release |

---

## (c) The fights

The test player flies by hand, decides four times a second and misses about one decision in three.
It dodges better than a person. Real players will take more hits than these numbers show.

### The sensible player (follows the goal line, spends coins)

| Stage | Result | Stars | Shield low | Hull low | Hero health low | Seconds | Card picks | Evolutions | Hero / weapon level |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Won | 3 | 100% | 100% | 100% | 57 | 2 | 0 | 1 / 1 |
| 2 | Won | 3 | 100% | 100% | 100% | 45 | 4 | 1 | 1 / 1 |
| 3 | Won | 3 | 100% | 100% | 100% | 46 | 5 | 1 | 1 / 1 |
| 4 | Won | 3 | 100% | 100% | 100% | 76 | 8 | 2 | 10 / 3 |
| 5 (mini-boss) | Won | 3 | 100% | 100% | 100% | 95 | 9 | 2 | 10 / 5 |
| Daily Challenge | Won | none | 100% | 100% | 100% | 78 | 9 | 2 | 10 / 6 |
| 6 | Won | 3 | 100% | 100% | 100% | 110 | 13 | 3 | 10 / 7 |
| 7 | Won | 3 | 90% | 100% | 100% | 115 | 13 | 3 | 10 / 7 |
| 8 | Won | 3 | 100% | 100% | 100% | 124 | 14 | 3 | 10 / 8 |
| 9 | Won | 3 | 96% | 100% | 100% | 133 | 15 | 3 | 10 / 9 |
| 10 (boss) | Won | 3 | 80% | 100% | 100% | 140 | 15 | 3 | 10 / 9 |
| 11 | Won | 2 | 55% | 100% | 75% | 132 | 18 | 3 | 10 / 9 |
| 12 | Won | 2 | 42% | 100% | 79% | 132 | 15 | 3 | 10 / 9 |

- No loss in twelve stages. The hull was never touched. The hero was never hit before stage 11.
- Twelve stages took 20 minutes of fighting. With menus, "the first hour" reaches well past stage 12.
- First card pick: 5 to 16 seconds in. First evolution pick: 19 to 38 seconds in, from stage 2 on.
- Energy Trial, step 1 (the way out of finding 1): won 5 of 5, about 195 seconds each, shield low 42% to 100%.

### The player who never spends a coin (hero level 1, weapon level 1 throughout)

| Stage | Result | Stars | Shield low | Hull low | Seconds | Card picks |
|---|---|---|---|---|---|---|
| 1 | Won | 3 | 100% | 100% | 58 | 2 |
| 2 | Won | 3 | 100% | 100% | 51 | 4 |
| 3 | Won | 3 | 96% | 100% | 45 | 5 |
| 4 | Won | 3 | 100% | 100% | 84 | 8 |
| 5 | Won | 3 | 78% | 100% | 105 | 8 |
| 6 | Won | 3 | 79% | 100% | 138 | 11 |
| 7 | Won | 3 | 89% | 100% | 140 | 11 |
| 8 | Won | 3 | 53% | 100% | 149 | 12 |
| 9 | Won | 3 | 67% | 100% | 153 | 12 |
| 10, first try | Lost (base) | 0 | 0% | 0% | 190 | 13 |
| 10, second try | Won | 2 | 0% | 6% | 181 | 12 |
| 11, four tries | Lost four times (base, wave 5 of 13) | 0 | 0% | 0% | 60 to 69 | 6 |

- Stages 1 to 9 can be won with nothing upgraded. Stage 11 cannot.
- So the first real "no" comes about 22 minutes in, and it comes without advice.

---

## (d) What I fixed

Only words and order, in three files. No numbers, prices or rules. The smoke check still ends "SMOKE OK".

### The order of the "NEW" announcements (`unlocks.gd`)

Home shows the first waiting one in the table, so the table's order is the queue's order.
New order: what appears inside the fight first (hero ability, AUTO, Core Pulse, daily twists),
then what appears with no other pointer (the Base, Promotion and Trials, the drone, Patrol),
then the modes that have their own hint card, then the small ones.

Replaying my 13 Home visits against the new order:

| After stage | Before | Now |
|---|---|---|
| 2 | Hero ability | Hero ability |
| 3 | AUTO pilot | AUTO pilot |
| 4 | Workshop | Promotion (now also says where Ascend items come from) |
| 5 | paid offer | paid offer |
| 5, second visit | The Base | The Base |
| 6 | Daily Challenge | Patrol (the stage its button appears) |
| 7 | Core Pulse | Core Pulse |
| 8 | Season Pass | Drone (it has just started flying with you) |
| 9 | Expedition | Daily Challenge |
| 10 | paid offer | paid offer |
| 11 | Patrol | Daily twists (the first stage that has one) |
| 12 | Research Lab | Expedition |

Season Pass, Research, Expedition and the Daily Challenge now come later than before. Each of them
has a goal line or a hint card of its own, so they are not left unexplained.

### Words in the announcements (`unlocks.gd`)

| Announcement | Before | Now |
|---|---|---|
| The Base | "Your base has its first slot. Build on it: each building gives one kind of help, and you field four." | "Two slots are open on your base. The Shield Generator stands on the first; build on the second. Each building gives one kind of help." |
| Patrol | "…coins, parts, spare gear." | "Patrol farms your furthest stage while you are away: coins and parts. Collect them with the drone button on Home." |
| Drone | "…level it in Gear > Drone." | "A sidekick that flies with you and shoots. Pick one and level it in Heroes > Drone." |
| Loadouts | "Save three kits of gear, turrets and drone…" | "Save three kits of hero, weapon and drone and switch in one tap." |
| Promotion | "Rank trials in Modes: one very hard stage each. Win once and you are stronger for good." | "Two new cards in Modes. Promotion: one very hard stage; a win makes you stronger for good. Trials: a ladder for your hero's element; it pays his shards and the essence his Ascend needs." |
| Daily twists | "From here every stage carries one advantage and one disadvantage…" | "From stage 11 most stages carry one advantage and one disadvantage that change each day, and pay 20% more coins. Home shows them under the stage name." |
| Workshop | "Merge parts into better parts and craft materials." | "Heroes > Workshop: merge three parts into a better one, and craft materials." |
| Repeat quests | "Goals that come back bigger every time you claim them." | "Quests > Career, at the bottom: goals that come back bigger every time you claim them." |

Note: the new Promotion text promises the essence from Trials. That is the game's design and what
its own win screen says. It only becomes true once the bug in finding 1 is fixed.

### Words in the small hint cards (`hints.gd`)

| Hint | Before | Now |
|---|---|---|
| Today's deals | "Shop > Today: three offers a day…" (there is no Shop tab any more) | "Offers > Daily: three deals a day, a third or more off, each once." |
| Daily Spin | "One free spin a day, under Offers." | "Offers > Daily: one free spin a day." |
| Your base | "Field four buildings. Each gives a bonus, a perk at Lv.5, and some pairs link for more." (two slots are open at first) | "Up to four buildings; slots open at stages 5, 10 and 18. Each gives a bonus and a perk at Lv.5." |
| Ability upgrades | "…bought with his own shards." | "Three upgrades for his special move, bought with his own shards. Shards come from Quests > Career." |
| Hero contracts | "…They pay his own shards." | "…They pay his own shards, which his Ascend needs." |

### The goal line on Home (`goals.gd`)

"Clear stage 10: Scrap Belt + game speed x1.5 + base slot 3" was 411 points wide and ran in under
Home's side buttons. It now reads **"Clear stage 10: Scrap Belt + base slot 3"**. The same rule keeps
the lines for stages 20, 30, 40 and 50 short. Seen in a capture after the change.

---

## (e) What I propose but did not change

Most important first. All of these are in files I was asked not to touch, or are more than wording.

**Broken or a dead end**

1. Finding 1: the Energy Trial does not save its Energy Sparks. `battle.gd`, `_end_run`.
2. Finding 1: the Ascend sheet names nothing and points nowhere. `gear.gd`, `_level_sheet`.
3. Finding 2: DEV MODE and two test switches in Settings. `settings.gd`.
4. Finding 3: "What's new" for a brand-new player. `whats_new.gd`, `due`; `hub.gd`, `_ready`.
5. Finding 4: Home keeps the beaten stage selected. `hub.gd`, `_load_save`.
6. Finding 4: the loss screen gives no advice and says BASE LOST when the hero fell. `battle.gd`, `_show_end`.
7. The weapon stops at level 9 for want of 2 Void Cores, and the page does not say the Workshop makes
   them. `gear.gd`, `_weapons_screen`: a line or a button to the Workshop when a part is red.
8. An evolution pick with one card still says "choose one" and still offers Refresh, which is then
   wasted. `battle.gd`, `_open_cards`: hide Refresh and say "Your first evolution" when there is one card.

**Says "coming soon", or leads nowhere**

9. Store, lower half: "Starter Pack $1.99", five crystal packs ($0.99 to $49.99) and a second
   "Speed" tile. A tap answers "Opens with the Google Play release". For launch they must work or go.
   `store.gd`, `_fill_crystals_clean`. The "Starter" round button on Home leads to the same place.
10. Home's menu pop-up: "Mail, log-in rewards and community come with the online update (2.0)."
    `hub.gd`, `_menu_popup`. Better to say nothing.
11. Store > Event is a full tab from the first minute; the event opens after stage 10. `store.gd`: hide the tab until then.
12. Modes: the locked weekly-event card is titled only with the week's theme ("Borrowed Wings").
    `modes.gd`: add "Weekly event".

**Words about things the game no longer has**

13. Daily quest "Upgrade gear 2 times". There is no gear; it counts hero, weapon and drone upgrades. `progress.gd`, `DAILY_POOL`: "Level up a hero, weapon or drone 2 times".
14. Stage 10 win screen: "NEW SUIT: COMMANDER ARMOUR. Switch suits in Gear". No Gear page. `battle.gd`, `_show_end`.
15. The Wrecker's card (stage 15): "Grabs one of your turrets and holds it. Shoot it off before it wrecks
    the mount!" It grabs a base pod now. `stage_data.gd`, the "wrecker" entry: "Grabs one of your base pods and drains the shield while it holds on. Shoot it off!"
16. Loadouts still store the old turret slots and not the buildings on the base. `loadouts.gd`, `save_slot` and `apply`.
    Either store the base slots or leave my new wording ("hero, weapon and drone") as the truth.
17. "Back to Hub" on the win, loss and pause screens. Everywhere else it is Home. `battle.gd`.

**Too much at once**

18. The first four seconds of stage 1 show three boxes together. `battle.gd`: hold the "EARN 3 STARS" card
    back until stage 2, or show it after the "DRAG TO FLY" tip has gone.
19. Stage 5 opens the Base, the Daily Challenge, the Expedition and a paid offer together. Stage 6 changes
    the fight (11 waves, supply crates, armoured bugs, power cost) and opens Patrol, contracts, deals and
    bounties. Moving the Expedition to stage 8 and bounties to stage 10 would thin both out. (`runs.gd` `RUN_FROM`, `bounties.gd`.) This changes when things open, so it is the owner's call.
20. Pod 1 on the Base page carries a "PULSE" tag from stage 5; the Core Pulse opens after stage 7. `base_deck.gd`.

**Smaller**

21. The goal line never says "Level up Rook" during stages 2 and 3, even with the coins in hand. And from
    stage 5 "Today's challenge is waiting" hides the stage goal until the challenge is played. `goals.gd`, `next`
    (order). I left the order alone: it is a design choice.
22. Day-one daily quests can ask for a boss (first at stage 5), 15 Spitters (first at stage 3), 10 Divers
    (stage 4), a building (stage 5). `progress.gd`, `_roll_daily`: pick only from what the player has met.
23. The round buttons on Home's right side have no names: four at first, six by stage 8.
24. A locked weapon tile says "Hero Lv.5" but not the 2,000 coins that follow. `gear.gd`.
25. The free Store haul after stage 3 takes Rook from level 1 to his cap in one visit. If finding 1 is fixed
    this matters less, but the level-up loop is very short either way.
26. Stages 1 to 10 are easy even with nothing upgraded. That is a difficulty question for the owner's
    own playtest; I changed no numbers.

---

## (f) What I could not check

- **A phone.** Everything was run on a PC at 480 by 960. Touch, heat, text size in the hand: not seen.
- **Sound and music.** I cannot hear.
- **A real person's hands.** The test player dodges better than people do, so the fights above are a best case.
- **AUTO.** I flew every fight by hand. An AUTO-only new player was not walked.
- **Stages 13 and up, Elite, the Expedition, Horde, Promotion's rank trial, the weekly event.**
  Only the Energy Trial's first step and one Daily Challenge were played.
- **Screens I did not open:** the chest opening, the spin wheel, the Patrol pop-up, the Season page,
  the Research page, the supply-crate choice, the pause menu, the stage sheet on the Campaign map.
- **The "Chip slots" hint on the Weapon page.** It did not show in either of my two captures of that
  page. It may be removed too early by the page building itself. Worth a look on a phone.
  (`hints.gd`, `show`, the rule that sends a hint away when the page adds a child.)
- **Tap-through.** I logged what each Home visit shows, but did not tap "SHOW ME" on each announcement
  to see where it lands.
- **Welcome back.** It needs four hours away. Not reached in one sitting.
- **The planet hazard and the twist banner inside the fight** (stage 11): they happened, I did not capture them.

The twelve saves, one after each stage, are kept beside the storyboards as `stage_01.json` to `stage_12.json`.
