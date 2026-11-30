# Supply Pods, free crystals and what a fight pays (1 December 2026)

Branch `worktree-agent-a70121b718cf833a5`. Everything here was measured with the same economy model as
`REVIEW-economy.md` (`tools/dev/economy_check.gd`), run before and after. Nothing has been on a phone.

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
