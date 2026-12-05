# Fewer daily chores and a weekly track (2026-12-04, freeze item 7, label fz-chores)

Rudy: "cap the daily list at about 6-8 things" and add a weekly track (LONGEVITY-MAP.md item 7, decision 5).
Rewards were moved, not cut: no daily reward went down.

## 1. The daily list, before and after

Before, about ten separate daily stops:

| # | Stop | Where |
|---|---|---|
| 1 | Daily quests (8) | Quests > Daily |
| 2 | Today's Mission | Modes |
| 3 | Daily gift | Store tab |
| 4 | Free Uncommon pod | Store tab |
| 5 | Free Daily Pack | Store > Offers > Daily |
| 6 | Daily Spin | Store > Offers > Daily |
| 7 | Today's three deals | Store > Supplies |
| 8 | Patrol, up to 3 collects | Home |
| 9 | Forge daily crafts | Heroes |
| 10 | Research timers | Heroes |
| 11 | Expedition | Modes |

After: **8 stops**, and the Store's two count as one visit:

| # | Stop | What changed |
|---|---|---|
| 1 | Daily quests | Unchanged. The new **Week** goals sit next to them and do not need a daily visit. |
| 2 | Today's Mission | Unchanged |
| 3 | Store tab: gift + free pod | Unchanged |
| 4 | **Supplies > Today**: Daily Pack + Daily Spin + the three deals | The pack and the spin moved here from Offers. All of it is under one header with one red dot. |
| 5 | Patrol, **2 collects** | It was 3. The best day pays the same. |
| 6 | Forge daily crafts | Unchanged |
| 7 | Research timers | Unchanged |
| 8 | Expedition | Unchanged |

(The Fuel refill, the welcome-back gift and the daily twists are not chores. Nothing to tap.)

## 2. Store: the spin goes in with the deals

- Supplies now opens on a **Today** section with the Daily Pack and the Daily Spin side by side (a little shorter
  than before) and the three deals of the day below them. "New in 1h 07m" still sits on the header.
- **One red dot** for the day's free things, on Supplies. Before, the Offers tab had it.
- **Offers** keeps only Weekly, Monthly and Stage. While none of those is open (before stage 10, real money off),
  the Offers tab is hidden, as the Looks and Crystals tabs already are when empty.
- Links now go to Supplies: the Home goal "A free pack is waiting" for the daily pack, the Gifts button for the free
  spin, and the "where do I get this" lines for the pack and the spin. The spin hint now says "in Supplies".
- Same prizes, same odds, same prices: things only moved.

## 3. Patrol: 2 collects instead of 3

The store is bigger and stays at full speed longer. The daily ceiling (12 hours counted a day) is unchanged.

| | Before | After |
|---|---|---|
| Collects a day | 3 | **2** |
| Full speed | first 2 h | first **3 h** |
| Half speed | to 6 h | to 6 h |
| Quarter speed / store full | to 8 h | to **12 h** |
| Red dot | at 4 h | at **6 h** |
| Best day (in hours of full-speed loot) | 9 (3 collects, 4 h apart) | **9** (2 collects, 6 h apart) |
| Two collects a day | 8 | **9** |
| One collect a day | 4.5 | **6** |
| Fuel spent on collecting (5 a collect) | 15 | **10** |

The best day is the same. Lighter players get a little more, which fits the "no rush" rule. The sheet's bar now
reads "/ 12h".

## 4. The weekly track (Quests > Daily > Week)

- From stage 6 (the first boss beaten), the Daily tab has two sub-tabs: **Today | Week**.
- Six goals for the whole week. They count from any day of it, so missing days costs nothing; four good days
  finish them all:
  Finish 14 daily quests, Win 12 fights, Destroy 1,000 enemies, Defeat 4 bosses or mini-bosses, Fight 60 minutes, Buy 10 upgrades.
- Each goal pays 250 coins and 150 pilot XP, plus Season XP like a daily quest.
- A **prize ladder** pays by itself, with a reward card, at 2, 4 and all 6 goals. It uses the daily bonus's pod
  pictures; nothing new was drawn.
- Resets **Monday 00:00 UTC**. The card says "New goals in 2 d 1 h". (The event week turns on Thursdays.)
- Red dots: a finished week goal lights the **same** Daily dot (and Home's Daily button). No new dot. Inside the
  tab, the Today / Week sub-tabs carry small dots, as Career's sub-tabs do. No NEW chip; a one-line hint shows
  the first time Week is opened ("Goals for the whole week. Any day counts.").

### Totals (moved value, nothing cut)

| | Before | After |
|---|---|---|
| Daily quests, gift, pack, spin, deals, pods | as they were | **unchanged** |
| Patrol best day | 9 h of loot | **9 h of loot** (same) |
| Weekly track, a full week | none | **3,600 coins, 900 pilot XP, 20 crystals, 2 Uncommon Keycards, 2 Suit Patches, 120 Season XP** |

The weekly track is **new value** on top: about 3 crystals a day more (crystal income is about 34 a day, so about
+8%). All the numbers are named dials (Progress.WEEKLY, WEEKLY_LADDER) for the big balance pass.

## Checked

- SMOKE OK. A new block of 23 checks, `_check_fz_chores`, covers:
  - Patrol: two collects pay the old best day, the third collect is refused.
  - The week starts on Monday.
  - Goals count from the week's start, a goal claims once, and the ladder pays at 2.
  - A clock set back does not reset the week, and a new week starts fresh.
  - A daily claim moves "Finish 14 daily quests".
  - No new red-dot key.
  - The Store: Supplies opens on Today with pack + spin + sale, one dot on Supplies, no Daily under Offers.
  - Quests: the sub-tabs, the ladder, one gold button, and the old layout before stage 6.
- Old checks were updated where they pinned the old places: Gifts and the Daily Pack goal point to Supplies, and the
  daily bonus card's source text.
- The long modes check (modes_check.gd) was run because the end of a fight now also starts the week's count: **MODES OK, 78 of 78** (own save folder skybound_sim_fz_chores).
- Pictures (480 x 1040), in the scratchpad's fz_caps/chores/: store_supplies_today.png, store_offers.png,
  quests_week.png, quests_today.png, patrol_sheet.png. Everything fits at 480 wide; one gold button a screen.

## Not checked

- On a phone (touch, swiping between Today and Week, frame times).
- A real week of play: whether the goal sizes feel like "four good days" for a light player (my estimate, not
  measured). Kills per fight vary a lot by stage.
- The economy tools (economy_check.gd, balance_sim.gd) were not re-run. They do not model the weekly track yet.

## Questions for Rudy

1. Should the daily gift and the free pod also move to Supplies > Today, so the whole Store day is ONE tab? I left them
   on the Store tab, where the pods are.
2. Is +8% crystals from the weekly track all right, or should part of it come out of the daily all-done bonus
   (fewer crystals a day, more a week)? That is the "forgiving" version, but it would lower the daily total.

## Fixed after review (2026-12-04, REVIEW-fz-choresfx.md)

1. "Finish 20 daily quests" is now **"Finish 14 daily quests"**: 8 a day, so two days (7 of 8 each) finish it. A
   weekend player can now reach the top of the prize ladder.
2. The Store shows **one** free-pack dot again: Offers (weekly / monthly free pack, stage offer) lights only once
   nothing daily waits on Supplies (store.gd tab_dot_list).
3. "Where to find it" has a line **Quests > Daily > Week** for what the week pays (crystals, Suit Patches, Uncommon
   Keycards, coins, pilot XP); its Go opens the Week sub-tab.
4. The boss goal reads **"Defeat 4 bosses or mini-bosses"**, as it counts both (same words as the daily quest).
