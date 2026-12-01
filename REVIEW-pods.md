# Supply Pods, free crystals and what a fight pays (1 December 2026)

Branch `worktree-agent-a70121b718cf833a5`. Everything here was measured with the same economy model as
`REVIEW-economy.md` (`tools/dev/economy_check.gd`), run before and after. Nothing has been on a phone.

**Read "Round 2" first.** It is the slower pace Rudy chose on 2 December and it replaces the day-one, pods-a-day
and income numbers in the sections under it. Everything else below still stands.

## Round 2 (2 December): "slow to 7-9 weeks", a sure 60 on day one, fewer Uncommon pods

Three changes, all measured with the model after merging the newest main.

| What | Where | Round 1 | Round 2 |
|---|---|---|---|
| The income dial | `stage_data.gd` `COIN_PAY` | stage 8: 1.0, 20: 0.6, 30 to 40: 0.45, 41 to 45: 0.65, 46 to 55: 0.45, 60: 0.3 | stage 8: 1.0, 20: 0.5, 30: 0.3, 40: 0.25, 41 to 45: 0.42, 46 to 55: 0.25, 60: 0.17 |
| Uncommon Pod, its 6% roll | `store.gd` `KEY_CHESTS` "u" rolls | 15 crystals | 3 Cells (the Uncommon Pod holds no crystals now) |
| Daily Challenge, second step | `promotion.gd` `daily_step_reward` | an Uncommon Keycard | Alloy (4 + a fifth of the stage) |

Hero XP was not touched: coins alone did it. No price, enemy number or level-cost curve changed.

**Day one** is a sure 60 for the 20-minute player: 25 trophies, 15 star chests, 10 career, 5 Daily Challenge,
5 daily quests. I took the crystal roll out of the Uncommon Pod for good, not only on day one: it was the one
first-day source that was luck, it paid about one crystal an open, and a rule that changes after a day is
harder to explain than "Uncommon pods hold parts and coins, crystals start at Epic".

**Uncommon pods a day:** 2.6 (20 minutes) and 3.0 (an hour), from 3.4 and 4.0. A day never has only the free
one for a player who claims three daily quests. Epic pods: 1.9 and 2.8 a week.

**Crystals earned (nothing spent)**

| | 20 min: at the start | round 1 | round 2 | Hour: at the start | round 1 | round 2 |
|---|---|---|---|---|---|---|
| End of day 1 | 120 | 75 | 60 | 292 | 132 | 132 |
| End of day 7 | 982 | 601 | 651 | 1,513 | 691 | 714 |
| End of day 30 | 2,865 | 1,486 | 1,403 | 4,049 | 1,634 | 1,466 |

A steady day with everything claimed is 34 crystals (53 with the whole weekly event). Day 30 is now a little
under the 1,500 I was first asked for, because the slower player has cleared fewer one-time milestones by
then; he has 1,813 on the day he finishes.

**One won fight, 20-minute player**

| Stage | Coins: start / round 1 / round 2 | Fights for the next hero level: start / round 1 / round 2 | Next weapon level, round 2 | Next Ascend, round 2 |
|---|---|---|---|---|
| 5 | 366 / 366 / 366 | 2.1 / 1.8 / 1.8 | 2.3 | 27 fights |
| 15 | 1,198 / 963 / 904 | 1.7 / 1.8 / 2.0 | 2.2 | 11 |
| 30 | 2,573 / 1,291 / 970 | 1.7 / 3.4 / 4.5 | 5.1 | 31 |
| 45 | 2,022 / 1,543 / 1,169 | 4.1 / 5.3 / 7.0 | 7.3 | 68 |
| 60 | 10,713 / 3,746 / 2,437 | 1.3 / 3.8 / 5.4 | 5.7 | 33 |

In between: stage 10 is 1.6 fights, stage 20 is 2.6, stage 40 is 5.6, stage 50 is 6.3.

**Fights between two purchases of any kind, round 2:** 20 minutes: 0.5 / 0.5 / 1.3 / 2.7 / 3.8 for stages
1-10 / 11-20 / 21-30 / 31-45 / 46-60. An hour: 0.7 / 0.5 / 1.8 / 3.3 / 4.9.

**Days to reach a stage**

| | Stage 20 | Stage 40 | Stage 60 |
|---|---|---|---|
| 20 minutes: start / round 1 / round 2 | 4 / 4 / 4 | 12 / 17 / 23 | 26 / 39 / 51 |
| Hour a day: start / round 1 / round 2 | 2 / 2 / 2 | 7 / 11 / 15 | 14 / 22 / 33 |
| Skilled, hour a day: round 1 / round 2 | 2 / 2 | 5 / 5 | 11 / 14 |
| Careless, hour a day: round 1 / round 2 | 2 / 2 | 10 / 12 | 40 / 56 |
| Never finds Trials or the Forge: round 1 / round 2 | 2 / 2 | 11 / 15 | 33 / 32 |

**Against what was asked**
- 20 minutes a day: stage 60 on day 51, which is 7.3 weeks. That is the low end of 50 to 60, not the middle.
  I stopped there on purpose: the next hero level already costs 7.0 fights at stage 45, and every further
  cut pushes the late levels past the "up to about 7" you set. Reaching day 55 with coins alone would mean
  about 8 fights a level on planet 5.
- An hour a day: day 33, inside 4 to 5 weeks (it lands on 32 or 33 from run to run).
- First hour: something bought every fight. Stage 20 on day 4.
- From stage 10 a level costs 1.6 to 2.6 fights; past stage 30 it costs 4.5 to 7.
- Rarity steps: Rare about 2 days, Epic about 6, Legendary about 12 for the 20-minute player.
- Nobody is stuck: the careless player finishes on day 56 and the one who never finds Trials or the Forge on
  day 32. The careless player is the one to watch: on planet 6 he goes 8.7 fights between purchases, because
  he never saves for the Ascend.
- The slowdown is spread: the dial falls evenly from stage 8 to stage 40, with one step up on stages 41 to 45
  (they pay unusually few coins) and one fall over the last five stages (they paid double).

**The 20-minute player's kit on arrival** (for the difficulty builder's "real player")

| Stage | Day | Hero | Weapon | Base (four buildings) |
|---|---|---|---|---|
| 20 | 4 | Rook Lv.20, Uncommon | Lv.9 | 4 / 4 / 4 / 4 |
| 30 | 11 | Lv.26, Rare | Lv.12 | 5 / 5 / 5 / 5 |
| 40 | 23 | Lv.30, Epic | Lv.14 | 6 / 6 / 6 / 6 |
| 50 | 35 | Lv.35, Epic | Lv.16 | 7 / 7 / 7 / 7 |
| 60 | 51 | Lv.39, Epic | Lv.18 | 8 / 8 / 8 / 8 |

Buildings are Shield Generator, Repair Bay, Armory, Med Bay. Read this table with care: the test player
moves on the moment his kit reaches what the model ASSUMES a stage needs (the 25 November table plus 20%).
So these kits are "the weakest kit the model lets through", not a measurement of what wins. The hour-a-day
player arrives with the same kit, give or take a level.

**Not checked in round 2:** no fight was re-run with the new dial; nothing on a phone; `REVIEW-difficulty-final.md`
arrived with the merge and I did not rebuild the model's difficulty assumption from it; the opening and the
Store were not re-captured (nothing in them changed).

## What the player sees

**Opening a pod is now a hand of cards, not a list.**
1. The pod drops in, its lock lights round and it opens (as before).
2. Every reward flies out of the pod as a CARD, face down, into a fanned stack.
3. The top card turns over: the plainest first, the best last. Tap for the next card. If you do nothing,
   they turn by themselves. Each turned card slides down into a row under the stack.
4. A card of Epic grade or better is SHOWN OFF: it lifts out of the stack, trembles, flips in a burst of
   rays in its colour, grows to the middle of the screen with its grade written above it, and waits for
   you. Legendary is bigger and longer, with a flash and a shake.
5. It ends on one sheet with everything you won, how many you now hold, and ONE gold button.
- "Skip" jumps straight to the sheet at any moment.
- A single Uncommon pod with three plain cards reaches its sheet in about 3.8 seconds untouched, or in two
  taps (Skip, Collect). The second pod of the same kind in a session plays half as fast again.
- **Open 10** is one run: the same thing from all ten pods is one card whose number counts up, plain cards
  go by quickly, and only Epic and better stops the flow. Ten Epic pods untouched take about 14 seconds.
- The same opening is used by the Store, the Home pod, the star chests and the 30-day Legendary pod.

**The Store's pod card** has two buttons: OPEN (one Keycard) and, only while you hold ten, OPEN 10. With
no Keycards the button is the crystal price, and "10" appears beside it only when you can pay for ten.
After an opening the gold button on the sheet says OPEN ANOTHER (or OPEN 10 MORE) while you can still
open one, with a quiet "Done" under it.

**The counter** stays on the pod card as a goal: "37 / 50 to an Epic find". The words "pity item" are gone;
the card that comes from it is labelled BONUS FIND.

**No plain surfaces** (the new rule 7): the screen behind the opening is a deep gradient with a soft glow in
the pod's colour; cards and tiles are lit from the top and cast a shadow; the summary sits on a raised
sheet; the Store's pod cards are lit in their pod's colour with a glow behind the picture.

**Pod pictures are sized by the pod's body.** The Legendary pod in the Store was smaller because its rings
widen its picture; it is now as big as the others and its rings run past the tile edge.

## Pods: what changed

| What | Where | Old | New |
|---|---|---|---|
| Free Epic Pod | `store.gd` `KEY_CHESTS` "e" free | one a week after stage 10 | none: it is earned |
| Uncommon counter | `store.gd` `POD_COUNTER` "u" | Epic haul every 10 opens | every 50 opens |
| Epic counter | `store.gd` `POD_COUNTER` "e" | Legendary haul every 10 opens | every 30 opens |
| Lucky bonus find on any open | `store.gd` `POD_LUCKY` | none | 2% Uncommon, 1% Epic |
| Uncommon counter prize | `KEY_CHESTS` "u" `pity_reward` | Core, essence, Epic salvage | the same plus an Epic Keycard |
| Uncommon Pod crystal roll | `KEY_CHESTS` "u" rolls | 6% for 25 crystals | 6% for 15 |
| Keycard of the day | `progress.gd` `DAILY_KEY_AT`, `DAILY_KEY` | none | the 3rd daily quest claimed pays an Uncommon Keycard (shown on the Quests bonus tile as its first step) |
| Boss stage Keycard | `materials.gd` `stage_drop` | Uncommon on every win | first clear only: Epic on the planet's big boss (every 10th stage), Uncommon on the mini-boss |
| Elite boss stage Keycard | `materials.gd` `stage_drop` | Epic first clear, Uncommon on replays | Epic first clear, nothing on replays |
| Elite win, not a boss stage | `materials.gd` `ELITE_KEY_CHANCE` | 30% Uncommon Keycard | 15% |
| Craft an Epic Keycard | `materials.gd` `RECIPES` | 3 Uncommon + 500 coins | 5 Uncommon + 1,500 coins |
| Daily Pack | `store.gd` `PACKS_FREE` | 300 coins + Uncommon Keycard | 300 coins + 3 Alloy |
| Weekly Pack | `store.gd` `PACKS_FREE` | 3 Cells + Epic Keycard | 3 Cells + 2 Uncommon Keycards |
| Weekly event track | `events.gd` `TRACK` | 340 points: Epic Keycard; 400: 100 crystals + Epic Keycard | 340: 2 Uncommon Keycards; 400: 50 crystals + Epic Keycard |
| Event store | `events.gd` `SHOP` limits | 5 Uncommon, 2 Epic Keycards, 2 x 40 crystals a week | 2, 1 and 1 |
| 30-day gift, day 7 | `monthly.gd` `KEYS_REWARD` | 3 Epic + 5 Uncommon Keycards | 1 Epic + 3 Uncommon |
| Daily deal "Epic Keycard" | `deals.gd` | 55 crystals | 80 |

Left alone: pod prices (40 / 120 / 300 crystals), the Legendary Pod (crystals only, plus day 21 of the
30-day gifts), the free Uncommon open once a day, the Daily Challenge's Keycard, the spin wheel's Keycards.

**Old saves:** opens already counted stay counted (a save at 7 of 10 is now at 7 of 50). No Keycard is
taken away. A smoke check covers both.

**What the model's players opened**

| | Uncommon pods | Epic pods |
|---|---|---|
| 20 minutes a day | 3.4 a day | 2.5 a week |
| An hour a day | 4.0 a day | 2.8 a week |

Epic is inside the 2 to 4 a week I was asked for. Uncommon is a little above the 2 to 3 a day target: the
free open, the quest Keycard and the Daily Challenge Keycard are three already, and the first clears, the
Weekly Pack and the event add the rest. To bring it down, take the Keycard out of the Daily Challenge
(`promotion.gd` `daily_step_reward`, step 2).

**Pay-back (no profit loop).** Crystals back from one pod bought with crystals: Uncommon 0.9 of 40 (was
1.4), Epic 15 of 120 (was 23), Legendary 40 of 300 (unchanged). A smoke check now fails if any pod ever
pays back more than a third of its price.

## Free crystals: what changed

| What | Where | Old | New |
|---|---|---|---|
| Trophies, bronze / silver / gold | `progress.gd` `TROPHY_REWARD` | 10 / 25 / 60 | 5 / 15 / 40 |
| Attendance week | `progress.gd` `ATTEND` | 5, 10 and 25 crystals | 5, 5 and 15 |
| Career: stage 5, planet 1, pilot level 10, 30 stars, 5 perfect stages | `progress.gd` `CAREER` | 10 / 20 / 20 / 15 / 15 | 5 / 15 / 10 / 10 / 5 |
| Star chests of a planet | `campaign.gd` `CHEST_CRYSTALS` | 10 / 20 / 40 | 5 / 10 / 30 |
| Daily Challenge | `promotion.gd` `DAILY_CRYSTALS` | 6 (plus the streak) and 4 | 3 (plus the streak) and 2 |
| Daily Spin | `spin.gd` `SEGMENTS` | 10 and 50 crystals | 5 and 30 |
| Welcome-back gift | `welcome.gd` `GIFT_DAY` | 5 a day away | 2 |
| Season, free row | `season.gd` `reward` | 15 + tier on every fifth, 100 at the end | 5 + tier, 60 at the end |
| Weekly event track | `events.gd` `TRACK` | 20 / 40 / 100 | 10 / 20 / 50 |
| Monthly Pack | `store.gd` `PACKS_FREE` | 30 | 20 |

No feature was removed and nothing requires crystals.

**Before and after (crystals earned, never spending one)**

| | 20 min, before | 20 min, after | Hour a day, before | Hour a day, after |
|---|---|---|---|---|
| End of day 1 | 120 | 75 | 292 | 132 |
| End of day 7 | 982 | 601 | 1,513 | 691 |
| End of day 30 | 2,865 | 1,486 | 4,049 | 1,634 |
| A steady day, everything claimed, no event | 60 | 37 | | |
| With the whole weekly event | 102 | 57 | | |

Day 1 lands at 75, not 60. Fifteen of those were one lucky Uncommon Pod roll; without it, 60. The 30-day
figure is just under the 1,500 to 1,800 I was asked for. Totals swing by a few hundred from run to run
because pods are rolled.

## Part E: what a fight pays

**The model says income was NOT tight enough.** Before this change the 20-minute player bought something
with coins more often than once a fight all the way to stage 30, and the next hero level never cost more
than about two fights until stage 45. So I added one dial.

**The dial:** `stage_data.gd` `COIN_PAY`, a table of [stage, share]. A fight's coins are multiplied by it.
Stages 1 to 8 are untouched (1.0). It slides to 0.6 at stage 20 and 0.45 at stage 30, stays 0.45, is 0.65
on stages 41 to 45 (those stages pay unusually little already), 0.45 again to stage 55, and falls to 0.3 at
stage 60 (the last five stages paid double everything before them). Patrol follows the same dial. To undo
it: one row, `[[1, 1.0]]`. It is applied on one line in `battle.gd` (`_coin_mult`) and one in `patrol.gd`.

Not changed: every price (hero levels, weapon levels, Ascend), enemy numbers, salvage, parts, shards.

**One won fight, 20-minute player**

| Stage | Coins before | Coins after | Pilot XP | Fights for the next hero level, before / after | Next weapon level, before / after | Next Ascend, before / after |
|---|---|---|---|---|---|---|
| 5 | 366 | 366 | 246 | 2.1 / 1.8 | 2.3 / 2.3 | 27 / 27 fights |
| 15 | 1,198 | 963 | 1,400 | 1.7 / 1.8 | 2.1 / 2.1 | 8 / 10 |
| 30 | 2,573 | 1,291 | 2,690 | 1.7 / 3.4 | 1.9 / 3.8 | 12 / 23 |
| 45 | 2,022 | 1,543 | 3,086 | 4.1 / 5.3 | 4.2 / 5.5 | 40 / 52 |
| 60 | 10,713 | 3,746 | 5,588 | 1.3 / 3.8 | 1.3 / 3.7 | 11 / 21 |

Other things a fight pays did not change: a boss stage pays 2 or 3 shards and essences, parts as before
(stage 30 about 85 Alloy and 12 Cells, stage 60 about 185 and 36).

**Fights between two purchases of any kind (hero, weapon, building, talent, research, chip)**

| Stages | 20 min before | 20 min after | Hour a day before | Hour a day after |
|---|---|---|---|---|
| 1 to 10 | 0.4 | 0.5 | 0.7 | 0.7 |
| 11 to 20 | 0.6 | 0.5 | 0.5 | 0.5 |
| 21 to 30 | 0.7 | 1.2 | 0.9 | 1.1 |
| 31 to 45 | 1.4 | 1.9 | 1.7 | 2.6 |
| 46 to 60 | 1.4 | 2.6 | 2.2 | 3.5 |

**Days to reach a stage**

| | Stage 20 | Stage 40 | Stage 60 |
|---|---|---|---|
| 20 minutes, before | day 4 | day 12 | day 26 |
| 20 minutes, after | day 4 | day 17 | day 39 |
| Hour a day, before | day 2 | day 7 | day 14 |
| Hour a day, after | day 2 | day 11 | day 22 |
| Skilled, hour a day, after | day 2 | day 5 | day 11 |
| Careless, hour a day, after | day 2 | day 10 | day 40 |
| Never finds Trials or the Forge, after | day 2 | day 11 | day 33 (not stuck) |

**Against the targets**
- First hour, an upgrade nearly every fight: yes (two purchases a fight).
- From stage 10, the next level takes 2 to 3 fights: 1.4 at stage 10, about 2 from stage 15, 2.2 to 2.5 at
  stage 20. A little under at the start of planet 2.
- Past stage 30, 4 to 6 fights: 3.4 to 5.5.
- A rarity step is a goal of several days: Rare about 2 days, Epic 4, Legendary 9 for the 20-minute player.
- Something small most sessions: yes. The player always has several cheap things on other tracks, which is
  why "any purchase" stays under 3 fights while "the next hero level" is 4 to 5.

**Pilot XP was not trimmed.** It gates nothing: the 20-minute player has the pilot level every Ascend asks
for long before the coins. Cutting it would only delay talent nodes. If you want it slower, the place is
the XP of a kill in the fight and the level cap in `turrets.gd`, neither of which is mine.

## What I did not check
- Nothing on a phone. No sound was heard (the opening uses the sounds card, coin, reveal, unlock, claim).
- The opening was seen only through the capture tool with fixed sample rewards and one real Open 10. I
  did not tap through it by hand; taps and Skip were read in the code, not driven.
- The Home pod, the star chest and the 30-day Legendary pod use the same opening but were not captured.
- "Open another" was seen as a button, not pressed.
- The difficulty assumption is the one in `REVIEW-economy.md` (stages past 10 need a kit 20% stronger). If
  the game turns out easier, every day count above is shorter.
- The fight coins in the model are the table measured on 30 November times the new dial. No real fight was
  re-run with the dial on. The fight simulator's "auto kit" still assumes the old income, so the difficulty
  builder's test player is now richer than a real one from stage 9 up.
- Elite, Horde, Boss Rush and the Expedition pay coins through the same dial; their own balance was not
  re-measured.
- Home's pod list still shows the Legendary picture at its old size (`hub.gd`, not my file).
- The summary sheet keeps two tiles for one thing when it came in two grades (plain Cells and Epic Cells).

## For Rudy to decide
1. **Day one: 75 or 60?** To get a sure 60, the Uncommon Pod's crystal roll can go (`KEY_CHESTS` "u").
2. **The counters, 50 and 30.** At 3 to 4 Uncommon pods a day the Epic find comes about every two weeks; at
   2 to 3 Epic pods a week the Legendary find comes about every three months. My opinion: 50 is right, 30 is
   on the long side for Epic; 20 would be about every two months. 100 for both would mean a month and most
   of a year.
3. **What the Epic counter gives.** Today a Legendary haul (150 crystals, 3 Cores, 3 essences, coins). It
   could be a free Legendary Pod instead, which is the bigger show.
4. **How slow is right.** Stage 60 is now about 6 weeks at 20 minutes a day and 3 weeks at an hour. The
   earlier target in our notes was 7 to 9 weeks. One number moves it: the 0.45 rows of `COIN_PAY`.
5. **Uncommon pods a day**: 3 to 4 now. Take the Keycard out of the Daily Challenge to reach 2 to 3?

## Where things are, for the next builder
- Local "no plain surface" recipes, to be swapped for the shared ones in `ui_kit.gd`: `Rewards.Sheen`
  (a rounded panel lit from the top), `Rewards.lift` (a tinted shadow), `Rewards.Glow` (in `rewards.gd`), and
  `ChestReveal.PodSky` (the screen behind the opening, in `chest_reveal.gd`). They are used in
  `Rewards.tile`, `ChestReveal._make_card`, the summary sheet in `ChestReveal.Opening._ready`, and
  `store.gd` `_chest_card`.
- Pod shapes: ONE table at the top of the shape section of `home_prop.gd`: `POD_BODY` (the three-piece pod
  on Home and in the opening), `POD_PIC` (the one-piece closed picture in the Store), next to `CORE`, `LOCK`
  and `LOCK_R`. When the pods are repainted, re-tune only there. Nothing else depends on their shape; the
  card backs show the closed picture whatever it looks like.
- Capture hook: `store.gd` `_dbg_pod("tier:what:stop")`, for example `u:three:deal`, `e:main:show`,
  `l:main:show`, `u:three:sum`, `e:ten:sum`, `u:bonus:show`.
- The model: `ECON_PAY="8:1,20:0.6,60:0.4"` tries another income dial without touching the game. It now
  prints fights per upgrade, pods opened, and a line at stages 5, 10, 15, 20, 30, 40, 45 and 60.

## Pictures Luna would need
None are required. Optional, and only worth doing together with the pod repaint:
- `card_back_u.webp`, `card_back_e.webp`, `card_back_l.webp`, 512 x 704, plain black background: the back of
  a reward card for each pod (a pod-metal plate with the pod's glowing seam and lock in green, purple and
  gold). Today the back is a plain frame with the closed pod picture dimmed on it.

## Pictures (captures_review/pods/ in the main checkout)
`u3_deal.png` (three-card Uncommon opening, second card up), `stack_dealt.png` (the fanned stack),
`e_show.png` and `e_show_small_phone.png` (Epic shown off), `l_show.png` (Legendary shown off),
`u_bonus.png` (a bonus find), `u3_sum.png` (summary with Open another), `u10_sum.png` and `e10_sum.png`
(Open 10 summaries), `open10_mid_run.png`, `open10_bonus_find.png`, `store_card.png` (both buttons).

## The keycard unlock (2 December, branch `worktree-agent-a06a42141d61d0c4f`)

Rudy: "build something that will accept the key... the card goes in, and then an animation of it unlocking",
then the orb that "could glow and grow with the animation". Luna's keycard pods arrived the same day and are in.

### What the player sees
Every pod opening (Store, Open 10, the Home pod, star chests, modes, quests, season, the 30-day pod: all go
through `ChestReveal`, whose call did not change) now starts with an unlock:
1. The pod drops in, closed and locked: the orb asleep, the small light by the slot red.
2. The Keycard of that pod's colour comes up from the bottom of the screen, turns until its gold contacts
   point at the slot in the pod's foot, and slides UP into it. It is cut off at the slot's edge, so it gets
   shorter as it goes in. A click, and the pod is nudged.
3. The slot light goes from red through white to the pod's colour. Light runs along the foot and up the seam
   into the orb. The orb lights up and grows by a third (a little past that and back). A glint on each bolt,
   a rising hum, a short hold. Legendary has a second ring and a small shake.
4. The doors slide apart, light pours out of the chamber (Luna's lit orb, used as light), and the cards are
   dealt as before.
- **How it was paid decides the card.** A Keycard: that card. The free open: the card with a small FREE tag.
  Crystals: a crystal flies in and becomes the card on the way. A pod that was a prize (star chest, quests,
  season, 30-day pod): the plain card.
- **Open 10** plays it once: a fan of three cards with an "x10" tag, going in one after the other.
- **Length:** 0.9 s Uncommon, 1.1 s Epic, 1.4 s Legendary. "Open another" plays it at 0.6 of that. A tap
  anywhere skips it straight to the doors opening (a second tap skips to the cards, as before).
- **Battery saver:** no card flies; the light fades from red to the pod's colour and the orb lights (0.45 s).
- **Cost in time:** the unlock took the place of the old "lock ring lights round" (0.4 / 0.6 / 0.85 s), so an
  opening is about half a second longer: the first card leaves the pod at 1.7 s (Uncommon), 1.9 s (Epic),
  2.5 s (Legendary), from 1.2 / 1.4 / 1.95 s. These are sums of the timings in the code, not stopwatch times.
- **Sounds** (nobody has heard them; no new sound was added): "tap" low for the click, "upgrade" for the hum
  (lower for richer pods), "gem" when the crystal becomes the card, then the opening's own sounds.

### The new pods
`tools/cut_pods2.gd` cuts Luna's pictures (`art_src/pods/pod2_<t>_*`) into `icons/pod2_<t>_frame`,
`_door_l`, `_door_r`, `_orb` (lit) and `_glass` (the sleeping orb in its socket). All three tiers are cut with
ONE box, so the Uncommon pod is the smallest on screen and the Legendary the biggest, as she painted them.
The script also rewrites `chest2_<t>_closed`, `chest2_<t>_open`, `chest_closed` and `chest_open`, so every
page that shows a pod as one picture has the new pod with no code change: the Store's pod cards, the sheets,
the Home pod list, the card backs in the deal, pack pictures, the star chests on the campaign map, the supply
drop in a fight. The old dome pods (`icons/pod_<t>_*`) stay in the repo, unused.

**Still the old look** (small flat icons, for a later Luna brief): `ic_chest_u`, `ic_chest_e`, `ic_chest_l`,
`ic_key`, and the bottom bar's Store icon.

**What did not fit in her delivery, and what the cutter does about it (nothing is repainted):**
1. `pod2_<t>_bolt` is not a bolt alone. It is a round patch of the top-left corner (frame metal and part of
   the bolt), and the frame has a black round patch in each corner where it was taken out. Mirrored to the
   other corners the patch does not line up. So no bolt picture is used: the cutter fills the frame's four
   black patches back in from her whole picture, and **the bolts do not pull back; they only glint.**
2. The doors' round cut-out sits about 28 pixels higher than the socket on the whole picture, and carries the
   socket ring on its lower half only. So the cutter takes the whole socket (ring and sleeping glass) out of
   the whole picture as one disc and lays it over the closed doors; it fades as the doors part. At rest the
   pieces rebuild her whole picture (mean difference 0.1% to 0.4%, measured by the cutter with
   `PODS2_CHECK=<folder>`). While the doors slide, each shows a half ring with a gap above it.
3. The Legendary pod is black armour on a black page: part of its foot was lost in the keying. The cutter
   takes the outline from the other side of the pod (it is symmetric).

### The one table (`home_prop.gd`)
`SLOT2` has one row per tier for the keycard pods; `SLOT` has the same for the old dome pods, which a tier
falls back to if its `pod2_` pictures are missing (the card then goes down into the lock ring and a glow at
the lock stands in for the orb). All numbers are shares of the pod's box.

| Key | What it is | How it is measured |
|---|---|---|
| `at`, `w` | middle and width of the slot's dark opening | BY EYE, in `cut_pods2.gd` `EYE` "slot" (pixels on her 1024 picture) |
| `dir`, `depth` | which way the card goes in ((0, -1) = up), how much of it | chosen |
| `light`, `light_r` | the red light by the slot (a bar of light is drawn over it and changes colour) | found by the cutter (red pixels) |
| `seam` | the path the light runs: from the light to the slot, then up into the orb | from `at` and `orb` |
| `orb`, `orb_r` | middle and radius of the socket's glass | BY EYE, `EYE` "glass" |
| `socket_r` | radius of the disc that takes the whole socket | BY EYE, `EYE` "socket" |
| `orb_grow` | how big the lit orb gets (1.35) | chosen |
| `bolts`, `bolt_r` | the four bolts (glints today) | the cutter: her bolt piece, mirrored about the pod's middle |
| `bolt_pull` | how far the bolts pull outward: 0 today | set to about 0.03 once a clean bolt exists |
| `door` | how far each door slides (0.30 of the box) | chosen; also `DOOR` in the cutter for the "open" picture |

After a new delivery: fix the `EYE` numbers per tier if the shapes moved, run the cutter, paste the rows it
prints into `SLOT2`, run `--import`, look at the check pictures. `POD2_H` (1.25) is how tall the pods' box is
against the control that holds a pod.

### Capture hook
`store.gd` `_dbg_pod("tier:what:stop:flags")`: stop `key@0.5` holds the unlock at half way (`key@1.28` is the
doors apart); flags `free`, `crystals`, `again`, `lite`. Example: `CAP_CALL="_dbg_pod|e:main:key@0.5:crystals"`.

### What I did not check
- Nothing on a phone; no sound heard; nothing tapped by hand. The tap that skips the unlock was read in the
  code, not driven. "Open another" was captured only through the hook's `again` flag, on the old pods.
- Seen in captures: the unlock of all three pods, crystals, FREE, Open 10, battery saver, the Store page, the
  Home pod list. NOT seen: the star chest (its gold star now fades as the card arrives), the 30-day pod, pods
  from modes / quests / season, the small Home pod button (only blurred behind its sheet), the campaign map's
  star chests and the supply drop in a fight (both changed picture; a pop-up covered the map in my capture).
- The path for a clean bolt picture and for a pod with no `_glass` picture was run only with throwaway test
  pieces, before her set arrived.
- The long check (`modes_check.gd`) was not run. Smoke passes.
- With the rich test save the Quests page throws an error in `quests.gd` line 242 (`_reward_chips`, the daily
  bonus tile). It is not in a file I changed; I only saw it while capturing.

### For Rudy to decide
1. A prize pod (star chest, quests, the 30-day pod) shows the plain Keycard. It could wear the FREE tag instead.
2. The opening is half a second longer than before. If that is too much, the lengths are one line
   (`chest_reveal.gd` `UNLOCK`).
3. The lit orb is a plain bright ball that covers the socket when it grows. It works, but a richer lit orb
   from Luna would lift the moment (below).

### Pictures Luna would need (all 1024 x 1024, black background, same canvas as the pod's whole picture)
- `pod2_u_bolt.webp`, `pod2_e_bolt.webp`, `pod2_l_bolt.webp`: ONLY the top-left bolt itself (the hexagon clamp),
  complete, with nothing of the frame or door round it. Needed before the bolts can pull back.
- `pod2_u_frame.webp`, `pod2_e_frame.webp`, `pod2_l_frame.webp`: the same frame, but with its four corners
  painted complete (today each corner has a round black patch where the bolt was).
- `pod2_u_door_l.webp`, `pod2_u_door_r.webp` and the same for `e` and `l` (6 pictures): the round cut-out for
  the socket in the same place as on the whole picture (it is about 28 pixels too high), with the socket ring
  all the way round (top half too), and no bolt on the door.
- Optional, `pod2_u_orb.webp`, `pod2_e_orb.webp`, `pod2_l_orb.webp`: the lit orb as glass full of light (her
  sleeping glass, lit), not a plain ball, in the socket's place.
- Optional, the Legendary set: a hair of gold rim light along the bottom of the foot, so the black foot does not
  melt into the black page.

### Pictures (`captures_review/keycard/` in the main checkout)
`1_uncommon_keycard.png`, `2_epic_crystals.png`, `3_legendary.png` (each: locked, card on its way, in the
slot, light to the orb, orb grown, doors apart, and for two of them the deal), `4_free_and_open10.png`,
`5_battery_saver_and_pages.png` (battery saver, the Store page, the Home pod list),
`pod2_<t>_built_whole_diff.png` (the pieces put together, her whole picture, their difference).
