# Review of w2_polish (the menu polish sweep), 11 Dec, night

Branch `review-w2_polish` = m487e + the builder's branch (worktree-wf_1e40cc0e-01b-5) + two small fixes of mine.
Verdict: **good to merge.**

## What I checked, and how

- **The whole change, line by line, against m487e.** Only the files of the task moved (gear.gd, hub.gd one line + one
  check, mode_page.gd, modes.gd, quests.gd, research_page.gd, star_chart.gd, store.gd, tab_kit.gd, ui_kit.gd, plus
  test tools). battle.gd, base_tab.gd, stage_map.gd were not touched. No price, reward, unlock, odds, enemy or
  timing number changed: every edit is wording, layout, a page's memory of where it was, or a new read-only sheet.
- **The unlock wording is true.** Each "Clear stage N" now on screen was checked against the rule that opens the
  thing: Sparks (Heroes.gate_open), Ranks (Promotion.rank_open), Season, Deals, Repeat quests, Contracts, the
  Store's packs and spin. All open when stage N is *cleared*, so "Clear stage N" is right everywhere.
- **Back keeps your place, with real presses** (new tool tools/dev/rv_w2_back.gd: real touches in a window, and the
  Back button tapped TWICE, two frames apart, every time). 4 of 4 passed at 480 x 960, 480 x 854 and 480 x 640:
  - Heroes > Base, list scrolled down > Lab > Back x2: back on Heroes > Base at the same place (121 px at 854 tall,
    335 px at 640 tall), only one page change.
  - Same with the phone's Back key on the Lab.
  - Heroes with Frost in view (Rook on duty) > Star Chart > Back x2: back on Heroes, Frost still in view.
  - Store > Supplies, scrolled to the bottom (640 tall) > Season Pass > Back x2: back on Supplies at the same place
    (197 px). At 960 and 854 tall that list does not scroll at all with this save, so only the tab could be checked.
- **Gift box (item 4):** only Home's daily gift box is made deaf for 250 ms (one call in hub.gd; smoke checks it).
  The first-minutes code in hub.gd is untouched.
- **Pictures** at 480 x 960, 480 x 854 and 864 wide, on an early save, a veteran save, a fresh (first-minutes) save
  and a new RICH save (half the Lab, 16 Chart stars, three buildings at level 6, pilot rank 3, three heroes), which
  the builder never had: his "rich" picture had an empty Lab and Chart, so the sheet's main use was never seen.

## What I changed

The "All bonuses" sheet showed two different numbers for the same bonus, one above the other, on a real save:

| | before (bonus_lab_rich.png) | after (bonus_lab_rich_fixed.png) |
|---|---|---|
| Attack, Star Chart row | +4% (the table under it: +4.5%) | **+4.5%** |
| Hero health, Star Chart row | +5% (the table under it: +6%) | **+6%** |

- Small bonuses (under 10%) now show their half step, as the table does (TabKit.ledger_pct).
- The Star Chart's hero-health row is now the Chart's own bonus; what is left goes into "Other" (14% instead of
  15%). Every card's rows still multiply exactly to its total (smoke checks it on a rich save).
- New smoke block `rv_w2_polish` (last): those two numbers, the rows adding up with every source in play, a stale
  return mark cleared by the next page, and only one deafened sheet in hub.gd. **SMOKE OK (0 failures).**

## Is it more premium?

- **All bonuses:** yes, clearly. Before, on any save short of a big Lab, it was an empty sheet with three headings.
  Now it is three tidy cards, a gold total each, dim rows for what adds nothing yet and a thin bar for each source.
  It reads well at 480 and at 864. It is long on a rich save (the Lab table moves below the fold; it scrolls).
- **Locks:** a consistency fix more than a visual one. The Modes teaser and the Ranks row now wear the padlock
  chip; the Store and the Quests "Next" card only changed their words. No bare grey boxes were found.
- **Steady numbers:** invisible when it works, which is the point; checked on the builder's probe, not by me again.
- **Back:** a real gain; it is what a player expects and it worked every time, also with a double tap.

## Not checked

- Nothing on a phone; no tap by hand. The Recruit page's Back from the Store was not driven (only Season Pass).
- The pay checks were not run again: my change is display-only (the ledger sheet) and the builder's before/after
  pay runs were identical. modes_check was not run again for the same reason (the builder's run: 78 of 78).
- Reduce motion: read in the code only (the Star Chart's new Back uses the house page change, which already
  respects it).
- Smoke prints some "Lambda capture ... was freed" lines; I did not check whether m487e prints them too.

## Open for Rudy (adds to the builder's three)

- On a rich save the bonus sheet is long: keep the dim "–" rows (they show where power *can* come from), or hide
  rows that add nothing yet?
- "Base health" counts the base's hull only; the Lab's and Chart's Base shield bonus is in the table below but not
  in the card. Fine as it is, or a fourth card for the shield?

Pictures: captures_review/rv_w2_polish/ (bonus_lab_rich.png before my fix, bonus_lab_rich_fixed.png after,
bonus_lab_rich_854.png, bonus_chart_rich.png, bonus_chart_rich_864.png, modes_fresh.png, store_fresh_864.png,
back/, back854/, back640/ = a picture after each Back test). Saves: captures_review/rv_w2_polish/saves/ (rich.json
made by tools/dev/rv_w2_richsave.gd).
