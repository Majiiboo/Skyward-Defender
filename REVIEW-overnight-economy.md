# Overnight fixes: economy (2026-12-05)

Seven confirmed bugs in the Store, the Quests page and the Recruit Beacons. All fixed. No numbers changed
(the freeze: no balance tonight), no new features.

## What was wrong, and what it does now

1. **The 3-star daily quest said "Win untouched".** The quest counts a 3-star win (base above half AND the
   hero almost unhurt), but its tile still showed the old words. A win with the base under half did not
   count, though the tile said it would. Now the tile says **"Win with 3 stars"**, which is the rule the game
   checks. (quests.gd SHORT)

2. **A week goal claimed just after Monday 00:00 UTC showed coins it never paid.** If the Quests page was
   opened before the week turned and Claim was tapped after, the save rightly paid nothing (the new week's
   goal is not done), but +250 coins and +150 XP still flew to the wallet on screen. The daily quests had the
   same thing at midnight. Now each claim says whether it really paid, and nothing flies when it did not; the
   card simply turns into the fresh, not-done one. (quests.gd _claim_task and the claim helpers)

3. **Setting the phone clock back reset the beacon day limits.** The 10 single and 2 open-10 crystal
   beacons a day could be bought again by moving the date back a day. Now the beacon limit works like every
   other daily limit: a clock set back is not a new day, and moving it forward again does not reset it either.
   The Forge's daily recipe limits had the same hole and are fixed the same way. (beacons.gd state,
   materials.gd daily_left / _count_daily)

4. **"OPEN 10 MORE · 450" after a beacon opening spent crystals with no question.** The house rule is that
   any crystal spend of 100 or more asks once. The bay's own buttons did ask; the button on the opening's
   summary did not. Now it asks, with the same sheet. The pods' "OPEN ANOTHER · 300" (Legendary pod) had the
   same gap from before and asks now too. A single beacon (50) still goes straight through, as the rule says.
   (store.gd _beacon_again, _pod_again_crystals)

5. **No Store-tab dot for a 30-day prize put off with "Later".** Home lit the Store button and the Gifts
   button for it, but inside the Store no tab had a dot. The Store tab now lights for it. (store.gd
   tab_dot_list)

6. **The Gifts drawer hid a prize left over from the last 30-day round.** After day 30's hero pick was put
   off and the next round began, day 30 showed as a plain future pod with no CLAIM for about a month. Now a
   prize still owed shows its gold CLAIM in the drawer, whatever day of the round it is. (store.gd
   _gifts_drawer)

7. **At midnight UTC the Store did not notice the new day.** The gift card kept saying "taken", and for a
   player before stage 7 the Daily Spin kept "Back tomorrow", until the page was left and opened again. Now
   the Store checks the day every 20 seconds and, when it turns, refreshes its pages in place (the list stays
   where it was) and repaints the tab dots. (store.gd _day_watch / _day_check; the sale clock now uses the
   same refresh)

## Checked
- Smoke: a new block "overnight economy" at the end of tools/dev/smoke.gd tests each fix.
- Pictures after the fix: the Gifts drawer with the leftover day-30 prize, the Store tab dot, the Quests
  tile.

## Not checked
- On a phone. The midnight refresh and the week turn were tested by faking the date in the test, not by
  waiting for a real midnight.
- The confirm sheet over the pod / beacon summary was not seen in a picture (it appears after the opening
  has closed, over the Store, the same sheet as the bay's buttons use).
