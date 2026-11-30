# A new player's first 30 minutes

Written 2026-11-30, on the build after dev369 (local main of that day). It follows on from
`REVIEW-first-hour.md` (2026-11-25); several of that review's findings were fixed since, and this
one checks what is left, minute by minute.

How it was done. A brand-new save, walked from first launch to the end of stage 12 three times:

- **Walk A, before my changes.** A test player flies by hand. After every fight it opens Home
  (what pops up and the goal line are logged), then does what a sensible new player does: claims
  what has a red dot, buys the cheapest upgrade on offer until the coins run out.
- **Walk B, after my changes.** The same, and it also follows the new goal line ("win a Trial").
- **Walk C, after my changes, on AUTO.** Stages 1 to 3 by hand (AUTO opens after stage 3), then
  the autopilot flies every fight.

Then, with the saves Walk B left behind (so the hero, weapon and base a new player really has at
that stage): a player who never touches the screen, and stages 6 to 9 again with tougher bugs.
About 110 real fights in all, 17 screens captured and looked at.

The test player dodges better than a person does. Real hands will take more hits than these numbers.

---

## 1. The timeline, minute by minute (Walk B, after the changes)

Minutes are the fight lengths measured, plus my estimate for the menus (20 s for a win screen and a
look at Home, 30 to 60 s when there is something to buy, 90 s for the first Store visit).

| Minute | What happens | Fight | Home when he returns | Goal line on Home | Coins in / what he buys |
|---|---|---|---|---|---|
| 0:00 | First launch. Home: stage name, one line, a gold PLAY marked FREE, three round buttons. No pop-up. | | calm | "Win your first fight" | 0 coins |
| 0:10 | **Stage 1.** Commander's briefing, then the fight. One card for the Scout, one tip under the hero ("HOLD TO FIRE, DRAG TO FLY"). First card pick at 14 s, second at 25 s. | 54 s, won, untouched, 2 picks | **nothing pops up** | "A quest reward is waiting" | +25. The quest pays 100: **first level-up (90)** |
| 1:55 | **Stage 2.** New enemy: Drifter. First evolution pick at 24 s. | 44 s, won, untouched, 4 picks | HERO ABILITY | "Level up Rook" | +47 to +199 (a salvage drop is luck). Hero Lv.3, weapon Lv.2 |
| 3:30 | **Stage 3.** New enemy: Spitter. First runner lane. The ability button works. | 48 s, won, untouched, 5 picks | AUTO PILOT | "A free supply pod is waiting" | First Store visit: about 1,900 coins and 120 crystals, free. **Hero Lv.3 to Lv.10 (his cap) in one go**, weapon Lv.3 |
| 6:40 | **Stage 4.** New enemy: Diver. 7 waves. | 76 s, won, untouched, 9 picks | TRIALS ("the first win pays 10 of his shards, and 5 shards let him ASCEND past Lv.10") | "A star chest is waiting", then **"Rook needs shards: win a Trial"** | +307. Star chest, Daily Spin. Weapon Lv.5 |
| 9:15 | **The Energy Trial, step 1.** The first fight that pushes back. | 196 s, won, shield down to 69% (52% on AUTO), 20 picks | nothing pops up | "Clear stage 5: The Base" | +1,098 and 10 Rook shards. **ASCEND to Uncommon**, cap 20. Hero Lv.11 |
| 13:30 | **Stage 5, the first mini-boss.** | 114 s, won, shield 81%, hull 78% | THE BASE (the stage offer waits in the Store with a dot) | "Level up Rook" | +356. Shield Generator Lv.2, hero Lv.13 |
| 16:40 | **Daily Challenge** (the goal line sends him). | 75 s, won, shield 90% | EXPEDITION | "Level up Rook" | +462. Hero Lv.15 |
| 18:40 | **Stage 6.** 11 waves, supply drops, the first armoured bugs, 5 power a fight from here. Patrol, hero contracts, daily deals and bounties open, quietly. | 111 s, won, untouched, 14 picks | DRONE | "Level up Rook" | +591. Hero Lv.16 |
| 21:15 | **Stage 7.** | 108 s, won, untouched | CORE PULSE | "A star chest is waiting" | +646. First contract: 4 shards. Hero Lv.18 |
| 24:00 | **Stage 8.** First special waves. Season Pass button appears, quietly. | 117 s, won, shield 96% | WORKSHOP ("Weapon Lv.10 asks for Void Cores: three Plasma Cells make one") | "Level up Rook" | +688. Hero Lv.20 (cap), weapon Lv.6 |
| 26:55 | **Stage 9.** | 124 s, won, shield 96% | ELITE | "A base slot is free: build on it" | +751. Weapon Lv.7 |
| **29:50** | **Stage 10, the Hive Mother.** | 156 s, won, shield 71%, hero down to 82%, two stars | DAILY TWISTS | "A base slot is free: build on it" | +1,072 and the planet's star chest. Repair Bay built, weapon Lv.9 |
| 33:30 | **Stage 11, Scrap Belt.** New planet, new enemies, a hazard, a twist. | 138 s, won, shield 54%, hero 73%, two stars | nothing pops up | "Clear stage 12: Research Lab" | +924. Armory built |
| 36:40 | **Stage 12.** | 116 s, won, shield 95%, hero 93% | nothing pops up; the Research button appears with a dot | "Season rewards are waiting" | +1,105 |

So **30 minutes is the end of stage 9 or the start of the first boss**, with a hero at level 20, one
Ascend done, a weapon at level 7, the base with two buildings, and about eleven things opened.

Card picks: 2 in the first fight, 4 to 5 in stages 2 and 3, 9 to 10 in stages 4 and 5, 14 in stages
6 to 9, 17 to 18 from stage 10. The first pick of a fight comes after 14 s in stage 1 and after
4 to 7 s in every later stage; from stage 6 a pick comes about every 8 seconds.

### The same walk before my changes (Walk A), where it differed

| After stage | Before | Now |
|---|---|---|
| 1 | **"NEW: WORKSHOP"** full screen, the first thing the game ever announces. Red dot on Heroes for a merge. Goal: "Clear stage 2". Nothing affordable. | No pop-up. Goal: "A quest reward is waiting", then the first level-up. |
| 2 | Goal "Clear stage 3" with 220 coins in hand | "Level up Rook" |
| 4 | PROMOTION. Goal: "A star chest is waiting", then "Clear stage 5". Rook at his cap, ASCEND grey, "0 / 5 shards", **"Collect what is in red"**. | TRIALS, which says what it pays. Goal: "Rook needs shards: win a Trial". The grey button says "His shards come from Modes > Trials and Quests > Career". |
| 4 to 9 | **Rook stuck at Lv.10 for six stages, about 14 minutes.** He ascends after stage 9, when the first contracts pay. | He ascends after the Trial, minute 13, and levels a little after every fight until stage 8. |
| 5 | The paid stage offer takes the visit; the Base is announced one visit late | THE BASE; the offer waits in the Store with a red dot |
| 6 | PATROL | DRONE (Patrol opens quietly) |
| 8 | DRONE | WORKSHOP |
| 9 | DAILY CHALLENGE, four stages after he first played it | ELITE |
| 12 | EXPEDITION, seven stages late. **Six more announcements still waiting** (Season, event, Research, repeat quests, Elite, Loadouts). | Nothing waiting. |
| every visit | 13 Home visits, 13 full-screen pop-ups | 14 visits, 10 pop-ups; the first visit, the one after the Trial and the last two are calm |

(In the big table above, the fights and coins are Walk B's and the pop-up on each visit is Walk C's,
because the order of the moments was settled between the two walks.)

---

## 2. The fights: who wins

### With the kit a new player really has (Walk B's saves)

| Stage | By hand | On AUTO | Never touching the screen |
|---|---|---|---|
| 1 | won, untouched | (AUTO not open) | **won 3 of 3**, but the hull is down to 10% |
| 2 | won, untouched | | lost 3 of 3 (the base falls in wave 4) |
| 3 | won, untouched | | lost 3 of 3 (the hero falls in wave 3 or 4) |
| 4 | won, untouched | won, untouched | lost 3 of 3 |
| Trial 1 | won 4 of 4, shield low 54 to 87% | won 4 of 4, shield low 42 to 92%, hull 83% twice | not run |
| 5 | won, shield 81%, hull 78% | won, untouched | lost 3 of 3 |
| 6 | won 3 of 3, shield 96 to 100% | won 3 of 3, shield 95 to 100% | lost 3 of 3 |
| 7 | won 3 of 3, shield 90 to 100% | won 3 of 3, shield 90 to 100% | |
| 8 | won 3 of 3, shield 96 to 100% | won 3 of 3, untouched | |
| 9 | won 3 of 3, shield 96 to 100% | won 3 of 3, untouched | |
| 10 (boss) | won, shield 71%, hero 82% | won, shield 75% | |
| 11 | won, shield 54%, hero 73% | won, shield 100%, hero 84% | |
| 12 | won, shield 95%, hero 93% | won, shield 89%, hero 92% | |

What this says:

- **Stages 1 to 5 are always won.** That is the target.
- **You must play.** A player who never touches the screen wins only the first fight. Good.
- **Nobody loses anything in the first 37 minutes**, by hand or on AUTO.
- **The first fight that pushes back is the Trial (minute 9), and only if he goes there.** On the
  campaign itself the first push is the boss at stage 10, minute 30. The target was stage 6 to 8.
- **Stages 6 to 9 are a walkover: four fights, almost eight minutes, with the shield never under 90%**
  by hand or on AUTO. This is the dull stretch, and it sits right in the middle of the first half hour.
- From `REVIEW-first-hour.md` (not run again): a player who never spends a coin still wins stages
  1 to 9, loses stage 10 once and stage 11 four times out of four.

### What tougher bugs on stages 6 to 9 would do (a what-if, not in the game)

I added a dial that is OFF (`StageData.EARLY_HP`, 1.0): extra bug health on stages 6 to 9 only,
half of it at stage 6, most at 7, all at 8 and 9. Stage 10 and everything after are not touched.
Two fights each, by hand and on AUTO, with Walk B's kit:

| Stage | As it is | Bugs +30% health | Bugs +60% health |
|---|---|---|---|
| 6 | 4 of 4 won, shield low 95 to 100% | 4 of 4, 100% | 4 of 4, 100% |
| 7 | 4 of 4, 90 to 100% | 4 of 4, 95 to 96% | 4 of 4, 95 to 100% |
| 8 | 4 of 4, 100% | 4 of 4, 83 to 100% | 4 of 4, 80 to 100% |
| 9 | 4 of 4, 96 to 100% | 4 of 4, 93 to 100% | 4 of 4, 100% |

(Each cell is two fights by hand and two on AUTO. The hero was never hit in any of the 48.)

**Tougher bugs do almost nothing.** Even 60% more health leaves the shield above 80% and the fights
no longer. The reason is the kit, not the bugs: by stage 6 the hero is level 15 and by stage 8 he
is level 20, twice what these stages were built against, and three evolutions arrive in every
fight. So bug health is the wrong lever for these stages. The levers that would work are the size
of the day-one free haul (point 2 in section 5) and how many bugs come at once (the crowd dial in
`battle.gd`, which is off through stage 5 and only half on by stage 10). The dial stays in the code, off.

---

## 3. The problems, checked one by one

| Looked for | Found | What I did |
|---|---|---|
| Two unlock moments in one visit | Never. One a visit is the rule and it holds. | |
| Every visit opens with a pop-up; a queue builds | Yes: 13 of 13 visits, six still waiting after stage 12, some announced four to seven stages late | **Fixed.** Seven small ones open quietly now (below). |
| The first thing announced is wrong | Yes: WORKSHOP after the first fight (it opened as soon as you held 3 Alloy) | **Fixed.** It opens after stage 8. |
| An unlock with nothing affordable in it | The Ability square on the Heroes page appears after stage 2; its first upgrade costs 10 shards, which nobody has before minute 13 | Listed for the lead |
| A purchase always just out of reach | Stage 1 pays 25 coins, the first level costs 90. Stage 2 pays about 47 unless a salvage drop (one fight in three) adds 150. | **Fixed by the goal line**: a daily quest is nearly always done after fight one and pays 60 to 100. No reward number changed. |
| A goal line that points somewhere useless or repeats | "Clear stage n" with coins in hand (stages 2, 3). Nothing about the stuck hero for six stages. "The Base + base slot 2" said one thing twice. | **Fixed.** |
| A stretch with nothing new | None. The opposite: stage 5 opens four things, stage 6 changes the fight and opens four more. | Quiet unlocks help; moving things is Rudy's call (section 5) |
| A stage a new player loses often | None in 1 to 12 | |
| A boring walkover of 3+ minutes | Stages 6 to 9, eight minutes | Measured tougher bugs: no effect. Rudy's call (section 5) |
| A confusing first card pick | No. Rapid Pulse "Fire rate +10%", Heavy Bolts "Bolt damage +15%", Aegis "+30 HP and a light shield". One line each. Seen in a capture. | |
| An evolution pick with nothing to choose | Yes, still: stage 2, at 24 s, "EVOLUTION. Three hero cards earned it · choose one" with one card, and "Refresh (1 left)" under it, which would be wasted | Listed for the lead (`battle.gd`) |
| A currency shown before it can be spent | Power "60/60" from the first second; nothing costs power until stage 6. Crystals show 0 until the first Store visit, then can be spent at once. | Listed (hub top bar; another builder is on it) |
| A red dot that cannot be cleared | Before: a dot on Heroes after fight one, for a Workshop merge. Now gone. The Store dot for the stage offer clears when the Stage tab is opened. | **Fixed** with the Workshop |
| A page that shows eight things at once | Modes after stage 5: seven cards. Home's side column: three buttons at first, six by stage 12. | Home: one dead button removed |
| Words never explained | **shard**: now said in the Trials moment and on the grey Ascend button. **Ascend**: said in the Trials moment; its sheet shows "Common to Uncommon, level cap 10 to 20". **chip**: the hint now starts "A chip is a power-up for the weapon". **keycard**: the Daily Challenge text said "a key"; now "a keycard for a supply pod". **essence**: not met in the first 30 minutes (the first Ascend asks for none). **bond**: only on a card in the fight once a building is Lv.3; not met before stage 12. | **Fixed** where it was in my files |
| The second hero | Sparks costs 2,500 coins and 12 Alloy, or 60 crystals. A new player has 120 crystals after his first Store visit (minute 6), so **he can afford a second hero before stage 4 and nothing tells him**, or what a second hero is for (he flies as a wingmate at once). | **Half fixed**: the goal line names him when the coins are there ("A second hero is in reach: Sparks", from stage 6). The crystal price and the first-hero moment are Rudy's call (section 5). |
| The first fight | One tip, seen in a capture. Before, three boxes stood on screen in the first four seconds (the enemy card, "EARN 3 STARS" with three lines, the tip). | **Fixed**: the stars card stays away in the very first fight |
| Is the ability button noticed (stage 2)? | Yes: from stage 3 it shows a ring and a countdown. In stages 1 and 2 it is there, dim. | |
| Is AUTO noticed (stage 3)? | **Not in the fight.** The AUTO button looks the same in stage 4 (open) as in stage 1 (locked): a grey circle. Only the Home moment says it opened. | Listed for the lead (`battle.gd`, `_draw_auto_btn`: a pulse the first time it is open) |

---

## 4. What I changed

Small, and mostly words and order. The quick check prints "SMOKE OK".

**The unlock moments (`unlocks.gd`)**

- The Workshop no longer opens as soon as you hold three Alloy. It opens after stage 8, as its
  table always said.
- Seven systems open on their stage as before but **without a full-screen moment** ("quiet"):
  Daily Challenge, Season Pass, Research Lab, Weekly event, Patrol, Repeat quests, Loadouts. Each is
  one a player is led to anyway: a goal line on Home, a button with a red dot that appears on Home,
  a hint card on its own page, or (Patrol) the Welcome back sheet, which is when it matters.
- What still gets a moment, in this order: Hero ability (2), AUTO (3), Trials (pilot level 5, about
  stage 4), the Base (5), Expedition (5), Drone (pilot level 8), Core Pulse (7), Workshop (8),
  Daily twists (10), Elite (pilot level 10).
- The Promotion moment is now TRIALS and says what the first win pays and what it is for.
- The Workshop moment says the one thing a new player needs it for (Void Cores for weapon Lv.10).

**The goal line (`goals.gd`)**

- After fights two and three: "Level up Rook" when the coins are there, "A quest reward is waiting"
  when a daily quest is done, else the stage goal as before.
- New: "Rook needs shards: win a Trial" (hero at his cap, short of shards, first Trial not won), then
  "Rook needs shards: Quests > Career" once contracts are open.
- New: "A base slot is free: build on it" when a slot is empty and the next building can be paid.
- New: "A second hero is in reach: Sparks" when he owns one hero and can pay for another (from stage 6).
- "Clear stage 5: The Base + base slot 2" is "Clear stage 5: The Base".

**Hints (`hints.gd`)**: the chip hint explains what a chip is; the ability hint names both places shards come from.

**Outside my own files, each one small and in one place** (the lead may want to look):

- `hub.gd`, three spots. (1) A stage offer no longer takes the visit when a new system is waiting to
  be announced; it goes to the Store with its red dot, the same rule the game already uses for
  "What's new" and "Welcome back". (2) The "Starter" round button is not built while the Store sells
  nothing for real money (`store.gd REAL_MONEY`): it led to a page with no Starter pack on it.
  (3) The Standard / Elite switch and the two stage arrows are hidden until the first fight is won.
- `battle.gd`, one line: the "EARN 3 STARS" card does not show while the first-fight tip is up.
- `gear.gd`, one line: the hint under a grey ASCEND button says where shards come from.
- `stage_data.gd`: the what-if dial `EARLY_HP` (off; changes nothing at 1.0).
- `tools/dev/smoke.gd`: its unlock and goal checks follow the changes above.

No reward, price, enemy or wave number was changed.

---

## 5. Three changes I would make next (Rudy decides)

**1. Should the campaign push back at stage 6 to 8?** Today the first real fight on the campaign is
the boss at stage 10, half an hour in; stages 6 to 9 are eight quiet minutes by hand and on AUTO.
I measured the obvious fix, tougher bugs, and it does not work (section 2): +60% health changes
nothing, because the hero is far ahead of these stages. What would work is more bugs at once on
stages 6 to 9 (the crowd dial in `battle.gd` starts at stage 6 and is only half on by stage 10;
starting it at stage 4 and finishing by stage 10 is the thing to measure next), together with
point 2 below. I did not touch it: it is in another builder's file and it is your difficulty call.

**2. The day-one Store haul ends the levelling game in one visit.** The first Store visit hands out
about 1,900 coins, 120 crystals and two keycards for free (daily, weekly and monthly packs, both
free pods, the gift calendar). Levels 2 to 10 cost 1,890 coins together. So Rook goes from level 3
to his cap in a single sitting at minute 6, and the "fight, earn, level up" loop the first two stages
teach is over before stage 4. Options: hold the weekly and monthly packs and the free Epic pod back
until stage 5 or 10; or let the first rarity step cap at level 15. I would hold the packs back.

**3. The second hero has no moment.** Sparks costs 60 crystals and a new player holds 120 at minute 6,
but nothing says a second hero exists, that crystals buy him, or that he fights beside you as a
wingmate. Either give the first purchase a moment ("A second hero flies as your wingmate") after
stage 5, or make the first one a reward (say the planet 1 boss) so every player has two heroes when
planet 2 starts. I would do the reward: it is the strongest "look what I got" beat available in the
first 30 minutes and there is none today.

### Smaller things for the lead (not mine to change)

- `battle.gd`, the card pick: an evolution pick with one card still says "choose one" and still
  shows Refresh. With one card: "Your first evolution", no Refresh.
- `battle.gd`, `_draw_auto_btn`: AUTO looks the same locked and open. A pulse in the first fight it is open.
- `battle.gd`, the loss screen still says "BASE LOST" when the hero fell, and gives no advice.
- `battle.gd`: card picks come every 8 seconds from stage 6 (14 in a 110 s fight). Each one stops
  the fight. Worth a look with Rudy's hands: fewer, bigger picks may feel better.
- `battle.gd`: the stage 5 boss drops "2 Ember shards", a hero the player does not own and cannot
  buy for a long time. Shards of the hero on duty would mean something.
- `gear.gd`: the Ability square appears after stage 2, long before its first upgrade can be paid.
- Hub top bar: the power counter means nothing until stage 6.
- The second Ascend (level 20, about stage 12) asks for 5 Energy Sparks. One Trial win pays 2, a
  replay 1. That is the next wall, just past this review's window.
- `tools/dev/economy_check.gd`: its measured table is from dev369 and was not re-measured here.

---

## 6. What I did not check

- A phone, touch, sound. Everything ran on a PC at 480 by 960.
- Real hands. The test player dodges better than people do.
- Stages 13 and up, Elite, the Expedition, Horde, a Promotion rank trial, the weekly event.
- The Welcome back sheet (it needs four hours away) and "What's new" (a new player is no longer shown it).
- Tapping SHOW ME on each moment to see where it lands.
- After the merge with main only three screens were looked at again (first Home, Home with the
  "win a Trial" line, the grey ASCEND sheet with its new line); the walks and fights were run before it.
- The one-weapon-a-hero change now being built: nothing here points at a second weapon.

Pictures: `C:\Users\rudyd\AppData\Local\Temp\claude\30314be37bb6d026\8faeb47c-860d-4a83-b3d1-4a24b49bef14\scratchpad\firsthour\shots\`
(home_fresh, home_after1, home_after4, fight1_start_f90, fight1_pick, fight2_evo, fight4_auto_f60 and more).
The walk logs in short lines are `a_sum.txt`, `b_sum.txt` and `c_sum.txt` one folder up.

---

## 7. Follow-up, same day: the second hero is the reward for the first boss

Rudy: "make the first hero unlock after you beat the first boss". He chose the planet 1 boss, the
Hive Mother at stage 10. Built on top of main as it stood that evening (one weapon a hero, Today's
Mission, the cut day-one haul).

### What a player meets now

- **Before the boss.** Sparks stands in the roster as a dark shape with a padlock. Tapped, his page
  says "Not for sale" and "Beat the first boss (stage 10): he joins you for free"; there is no
  crystal button. From stage 8 the goal line on Home reads **"Beat the Hive Mother: a new hero joins you"**.
- **The win.** He is the player's the moment stage 10 is won, so "Next stage" can already be flown
  with him. The win screen shows "SPARKS JOINS YOU" and his face first among the loot.
- **The moment on Home.** Full screen: his picture, A NEW HERO JOINS YOU, SPARKS, "A scrap-belt
  robot with twin welders: every third pair of shots arcs to a second bug. The machines of Scrap
  Belt are weak to him. He is yours, free, at Lv.10." One gold button, FLY WITH HIM, opens the
  Heroes page with him on duty; "Later" keeps Rook. Seen at 480 x 800 and 480 x 1040.
- **After it.** The goal line says "Scrap Belt is weak to Sparks: fly him" on the planet's first
  three stages, or "…: level him up" when he is behind and the coins are there. A hint on the Heroes
  page: "Each planet is weak to one element. Tap a locked face to see what a hero costs." When the
  coins and parts for another hero are in hand: "You can afford a new hero: Orbit".
- **Old saves.** A save that already owns Sparks is not touched and sees nothing. A save past
  stage 10 without him gets him, and the moment, on its next Home visit.

Two choices of mine, easy to change (`heroes.gd`, `GIFT_STAGE` and `GIFT_LEVEL`):

- **He arrives at Lv.10, not Lv.1.** A level-1 hero next to a level-20 Rook is a present nobody
  uses. At Lv.10, with Scrap Belt's weakness to him, he hits about as hard there as Rook at Lv.20.
- **FLY WITH HIM puts him on duty.** It is what a tap on his face does anyway.

### Measured

Kit of a new player after stage 9 on this build: Rook Lv.20, weapon Lv.7, Shield Generator Lv.3.

| Stage 10, the Hive Mother | Result |
|---|---|
| That kit, by hand | **8 of 8 won**, shield low 75 to 100%, hero hit once |
| That kit, on AUTO | 4 of 4 won, shield low 71 to 75% |
| Rook only Lv.10 (never found the Trial), by hand | 6 of 6 won, shield low 10 to 74%, hull 83% once, hero down to 49% once |
| Rook only Lv.10, on AUTO | 4 of 4 won, shield low 42 to 74% |
| Rook only Lv.6, by hand | 4 of 4 won, shield low 36 to 74% |
| What-if: her health x2 (wall 3.0) | 4 of 4 won, shield 75% |
| What-if: health x2, attacks twice as often, broods come 1.7x as often | 4 of 4 won, shield low 28 to 75% |
| What-if: health x3.3, attacks 2.5x, broods 2.5x | 4 of 4 won, but shield 0 to 7% in three, hull 27% in one, hero down to 45% |

| Stage 11, first stage of Scrap Belt | Result |
|---|---|
| Rook Lv.20 | 3 of 3 won, 107 to 110 s, shield low 91 to 99% |
| Sparks as given (Lv.10, his weapon Lv.1) | 3 of 3 won, 108 to 135 s, shield low 90 to 93%, hero down to 45% once |

**The fight is not yet the learning curve Rudy asked for.** The target was "won most first tries
but it can be lost". With the test player it cannot be lost: not with the sensible kit, not with a
hero ten levels behind. The lesson is all there to be seen (the NEW ENEMY card at stage 5 says "Hit
her while she lays: she is weak then!", the gold reticle and "WEAK POINT x2.5" show when to shoot,
and stage 5's young Hive Mother is the rehearsal), but nothing punishes ignoring it. I did not
change the boss: difficulty belongs to another builder. The last what-if row is where the fight
starts to be lost by real hands; my suggestion for the difficulty builder is to start from the row
above it for stage 10 only (dials `SIM_BOSS_WALL`, `SIM_BOSS_ATK`, `SIM_BOSS_LAY`) and test with Rudy's hands.

Sparks on Scrap Belt is usable from the first fight but a little behind Rook (his own weapon
starts at Lv.1). "Fly him" is fair; "he is better" would not be yet.

### The small faults from section 5, now fixed

- An evolution pick with one card: the card stands in the middle, the line reads "Three hero cards
  earned it · tap to take it", no Refresh. Seen in a capture.
- AUTO, once open, has a cyan ring and white letters, and a ring breathes out from it for five
  seconds in the fights up to stage 6. Locked stays grey.
- The loss screen says HERO DOWN when the hero fell, BASE LOST when the base did, and gives one
  gold line: the upgrade he can pay for right now, else what went wrong (the boss's gold ring, the
  hero, the base). Not seen in a capture.
- Boss shards: the heroes builder's fix only covered a hero the player owns. With none of that
  element owned, the stage 5 and 10 bosses still paid Ember shards. They now pay the hero on duty.
- The Ability square is dim until its first upgrade can be paid (its red dot already waited for that).

### Files

`heroes.gd` (the gift, the lock, boss shards), `hub.gd` (the moment and its place in the visit),
`moment.gd` (a bigger picture for a hero), `goals.gd`, `hints.gd`, `gear.gd` (the locked page and
face, opening on a given hero, the dim Ability square, the hint hook), `battle.gd` (the gift at the
win and on the win screen, the loss line and title, the lone evolution pick, the AUTO button),
`tools/dev/smoke.gd`. No Store price, free pack or enemy number was changed.

### Not checked

- The win screen with "SPARKS JOINS YOU" and the loss screen with its new line: built and run in
  fights without error, not looked at in a capture.
- The AUTO ring in motion: one still looked at (stage 4, the ring is there), not a recording.
- A save from before this build that is past stage 10: the rule is in the quick check, not walked.
- Sparks' own Trial (it opens now that the player owns a hero of his element) was not played.
