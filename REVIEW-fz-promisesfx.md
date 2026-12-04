# Keep the promises: fixed after review

Written 4 Dec 2026 by Claude. A review of freeze item 3 (REVIEW-fz-promises.md) found five small things. Two were the same problem. All are fixed.

## What changed

1. **The Veteran look row on the quest card** (two findings, one fix). The row could say "Yours" and show a Looks button when only Luna's small portrait had been cut, while the Looks drawer still had no Veteran look (it needs the big pose picture). Now the row shows her art, "Yours" and the button only when the Looks drawer really has the look. Until then it keeps saying "Coming soon".
2. **The Lv.95 Veteran edge could double a chip.** If a hero's built-in chip was the same chip you had fitted (Blaze with Overload), about every 30th shot got both: x6.25 damage instead of x2.5. Now each chip works once per shot. The built-in copy still fires on its own shots, so the Lv.95 gift still adds something.
   - Before: Overload twice on one shot = 10 damage -> 62.5. After: 10 -> 25 (the normal Overload).
3. **The "Untouchable" achievement** said "Win 10 stages without taking damage". It really counts 3-star wins, and the third star is now "lose under 10% health". It now reads **"Win 10 stages with 3 stars."** (The store plan in store_listing/ADS-ACCOUNTS-PLAN.md says the same now.)
4. **Mission step 3's words** were typed in as "10%" on the Mission page, while the rule reads one number. If you change that number (question 1 of the first report: a quarter?), every page now follows it: the Mission page, its fight objectives, "Still open today", and the campaign stage sheet.
   - Found while fixing: the **campaign stage sheet still said "Take no damage"** for the third star. It now says "Lose under 10% health", like the fight.

## Pictures checked (PC captures, 480 x 960)
- mission_step3.png: Today's Mission: step 3 "Lose under 10% health".
- stage_sheet_star3.png: stage 12's sheet: the third star reads "Lose under 10% health" (was "Take no damage").

## Checks
SMOKE OK (new block _check_fz_promisesfx at the end); long check MODES OK, 78 of 78.

## What was NOT checked
- The Veteran row with real art: no hero has the picture yet. The rule is checked by smoke; the screen with art was never seen.
- The Veteran edge in a real fight at Lv.95 with the same chip fitted: checked with a direct one-shot test, not watched in play.
- On a phone.

## Question for Rudy
None new. The first report's questions still stand (third star at a quarter? spare-shard button beside LEVEL UP or at the Forge?).

## Where it lives (for Claude)
hero_quests.gd veteran_tex (null unless veteran_ready); quests.gd _hq_veteran; battle.gd _chip_shot (each id once a shot);
achievements.gd perfect_10; promotion.gd untouched_text / daily_step (read these, never DAILY_STEPS[i]); battle.gd
objectives and "Still open today", modes.gd mission sheet, stage_map.gd GOALS row; smoke _check_fz_promisesfx.
