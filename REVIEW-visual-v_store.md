# Visual check: Store, rewards, Season, Forge (night of 2026-12-03, round 3)

What the player SEES on the Store (every tab), the daily gift and 30-day track, pod openings, the reward
moments, the crystal "are you sure" sheet, the Daily Spin, the Season page and the Forge. Every page was
captured at 480 x 960 (normal phone) and most at 480 x 800 (short phone), and every picture was looked at.
Pictures: `captures_review/v_store/` (not in git). Save used: tools/dev/save_rich.json with the tips
switched off (`out/save_nh.json`) so a tip bubble does not cover the page.

Overall: the pages hold up well. Nothing cut off, nothing off screen on the short phone, one gold
button a screen, no plain flat page. The fixes are wording and one number that read like a fault.

## Fixes

1. **Hero shards card said "31 / 5".** In a reward card (Season rewards, pods, deals) the shards bar showed
   "have / needed for the next star". With more than enough it read "31 / 5", which looks broken.
   Now: when he already has enough, the card says "Now 31" like every other card.
   Before `rw_cardbig_800.png`, after `rw_cardbig_after_960.png`. (rewards.gd)
2. **30-day track said "Day 0 of 30"** before the first day counts. Now "0 of 30 days".
   Before `store_main_800.png`, after `store_main_after_800.png`. (store.gd)
3. **Event tab header was long:** "Earn them in the weekly event (Modes). Scrap Rush: 6d 17h left."
   Now "Earn them in Scrap Rush (Modes). 6d 17h left." (one line instead of two).
   Before `event_960.png`, after `event_after_960.png`. (store.gd)
4. **Forge, Merge tab: the "where parts drop" line was two lines.** Now one plain line:
   "Alloy: every fight. Cells: tough enemies, boss stages. Cores: bosses."
   Before `forge_960.png`, after `forge_after_960.png`. (forge.gd)
5. **Forge, Craft tab said the same thing three times** (goal line, the machine's screen, and
   "Recipes turn spare parts into what high levels and stars ask for."). The third is gone; a picked
   recipe still shows its own line there. Before `forge_craft_960.png`, after `forge_craft_after_800.png`. (forge.gd)
6. Two capture hooks added to store.gd for this check: `_dbg_confirm` (the crystal "are you sure" sheet)
   and `_dbg_moment|chip:<id>` / `hero:<id>` / `speed` (the Store's unlock moments).

## Looked at, fine
Store tab top to bottom (`store_main_*`, `store_s700_960`), Supplies Parts / Special / Looks
(`sup_*`), Offers Daily / Weekly / Monthly / Stage (`off0..3_*`), Event (`event_*`), 30-day picks
(`month30_960` heroes, `month14_800` chips), crystal confirm (`confirm_*`), Daily Spin (`spin_*`),
pod openings (`pod_*`: Uncommon deal, Epic main card, Epic bonus find, the unlock beat, Legendary summary,
ten Epic opens, also on 800), reward card small / medium / big (`rw_*`), Star chest (`rw_star_e_960`),
unlock moments (`m_chip_960`, `m_hero_800`, `m_speed_960`), Season (`season_*`), Forge Merge / Craft /
filled / recipe / the flash (`forge_*`).

## For other files (not mine, exact change)
- events.gd line 234: `"2 Power Cores"` -> `"2 Void Cores"` (the picture and every other page call it Void Core).
- spin_sheet.gd line 172: `UIKit.popup_title("Daily spin")` -> `"Daily Spin"` (the Store tile and the tip say "Daily Spin").

## For Luna
Nothing new. Her pods, keycards, coins, parts, the Forge machine, the season trophy and the hero faces all
read well at phone size.

## Small things left for Rudy (taste, not faults)
- In ten pod opens two crystal cards can sit side by side (x160 from the pods, x150 bonus find); only the
  last one says "Now" (built that way on purpose).
- The Offers > Weekly sub-tab holds one tile on a big empty page.
- The Craft tab keeps an empty line where the note was until a recipe is picked (so the list does not jump).

## Not checked
- Not on a phone; no taps by hand; no sound.
- The Season page with XP and claimable tiers (the test save has none), the Premium-owned look.
- The Store with real money crystals on (REAL_MONEY is off).
- The small reward (coins flying to the counter) ended before the frame was taken.

## Fixed after review
- Event tab header went back to "Earn" ("Earn them in Scrap Rush (Modes). 6d 17h left."): a lost event
  fight still pays 5 points, and every point is a token (events.gd points_for / add_points), so "Win"
  was not quite true. Still one line.
- Skipped: making the Daily gift ("Day 1 of 7") and the 30-day track ("0 of 30 days") the same shape.
  They count different things: the gift names the day you are on (the next one to claim, 1..7), the track
  counts days already claimed (0..30). "1 of 7 days" would read as one claimed when none is, and
  "Day 0 of 30" was the line that read like a fault. Each says what is true as it stands.
