# Fixes after the review of "fewer daily chores + a weekly track" (2026-12-04)

The weekly track and the Store changes (REVIEW-fz-chores.md) were checked by a reviewer. Four things were wrong;
all four are fixed. Nothing in the fight or the modes changed.

## What changed

| # | Problem | Before | After |
|---|---|---|---|
| 1 | A player who only plays at the weekend could never finish "daily quests" for the week, so never reached the top prize (8 daily quests a day, at most 16 in two days) | Finish **20** daily quests | Finish **14** daily quests (two days, 7 of 8 each) |
| 2 | The Store could show two red dots for free packs (Offers and Supplies) | up to 2 pack dots | **1**: Offers lights only when nothing daily is left on Supplies |
| 3 | "Where to find it" never mentioned the weekly track | no line | a line "Quests > Daily > Week: the week's goals (after stage 5)" for crystals, Suit Patches, Uncommon Keycards, coins, pilot XP; its Go opens the Week tab |
| 4 | "Beat 4 bosses" also counted mini-bosses | "Beat 4 bosses" | "Defeat 4 bosses or mini-bosses" (same words as the daily quest) |

Rewards did not change: the week still pays 3,600 coins, 900 pilot XP, 20 crystals, 2 Uncommon Keycards and
2 Suit Patches for all six goals. The daily totals are unchanged. Only the goal size (20 -> 14) is easier.

How the dots work now: on a new day the dot sits on Supplies (pack and spin). Once both are taken, a waiting
weekly or monthly free pack moves the dot to Offers. One dot at a time, as before the change.

## Checked

- SMOKE OK, with a new block of 8 checks (`_check_fz_chores_fixes`): the goal fits two days, the boss words,
  the dot never on both tabs, the source line for three items, and its Go opening Daily > Week.
- Pictures in the scratchpad folder fz_caps/choresfx/: store_dots_day_free.png (one dot, Supplies),
  store_dots_day_taken.png (one dot, Offers), quests_week_link.png (the Week tab opened by the link; the new
  goal names fit), sources_suitpatch.png (the new line in the sheet).
- The long modes check was not run: nothing in the fight or the modes changed.

## Not checked

- On a phone.
- Whether 14 feels right over a real week (two days need nearly every daily quest done).

## Question for Rudy

- Should a weekend player be able to finish ALL six week goals in two days? Now the daily-quest goal fits; the others
  (12 wins, 60 minutes of fighting...) probably fit two long sessions, but that was not measured.
