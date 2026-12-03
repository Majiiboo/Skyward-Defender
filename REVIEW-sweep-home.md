# Home sweep, 2 December (Home, its top bar, the side buttons, fuel)

One builder went over Home: three problems a checker had reported, five small jobs, and a red error
line that showed up when switching pages. Smoke: SMOKE OK (0 failures), with a new check that builds
Home on a test save and tries each fix (it was also run with the three fixes taken out: it failed on
all three, so it really catches them). Pictures in this worktree: captures_review/sweep_home_*.png.

## The three reported problems (all real, all fixed)
1. **The coin counter on Home did not move** (hub.gd). Home refreshes its top bar every 2 seconds, but
   only the crystals and the power were redrawn; the coins kept the number Home was built with.
   - Before: spend 3,000 of 5,000 coins on the Heroes tab, come back with the Battle tab: Home still
     says 5,000 (tap it and the sheet says 2,000). The Welcome back gift and coins claimed on Quests
     never showed either.
   - After: the coins follow the save like the crystals, within 2 seconds.
2. **The pod snapped shut under its own sheet** (hub.gd). Tapping the pod button opened the pod and
   then opened the sheet, and opening a sheet first closes any pod that is open. So the pod jumped
   open with no lift and shut again 0.4 s later, with the sheet still up.
   - After: the sheet comes first, then the pod opens and stays open until the sheet goes (Close, a tap
     outside, Back or one of its buttons). Picture: sweep_home_pod_stays_open.png (frames 0.03 s,
     0.3 s, 0.6 s and 1 s after the tap: the doors stay apart behind the sheet).
3. **PLAY could take the fuel and start nothing** (hub.gd). PLAY pays first, spins for 0.3 s, then
   starts the fight. A tap on a bottom tab or on the stage name in those 0.3 s won the race: the fight
   never started, the fuel was gone, and PLAY stayed greyed out until the next change of screen.
   - After: while a page is changing, PLAY does nothing and takes nothing. Once it has paid, the launch
     owns the screen: a tab tap waits, a page button does nothing, and the fight always starts.

## Built
1. **A word under every side button.** Pods, Patrol, Season, Daily and Gifts now wear the same small
   tag as the Lab (LAB / time left / DONE). Picture: sweep_home_column_words.png.
   **The calendar and the gift show only when they hold something.** Daily appears while a daily
   mission waits to be claimed; Gifts while the Store has a gift waiting (the daily gift, the 30-day
   track, the free spin, a new stage offer). Otherwise they are not on Home at all.
   Also fixed on the way: Gifts always opened Store > Offers, but the daily gift and the 30-day track
   sit on the first Store tab. It now opens the tab where the gift is (Offers > Stage for a stage offer).
2. **The fuel counter waits until fights cost.** A new player sees only coins and crystals. The counter
   appears with stage 5: since 30 November stages 1-4 are free and stage 5 is the first that costs (the
   job said "stage 6", which was the old rule). It also shows as soon as Patrol is open (collecting costs
   fuel). Pictures: sweep_home_early.png (stage 3, no counter), sweep_home_stage26.png (counter back).
3. **The enemy chip says "Enemies".** To a new player it was a row of "?" faces. Picture:
   sweep_home_enemies_chip.png.
4. **"Power" the currency is now "Fuel"** (same lightning icon). One word in one place: Energy.WORD
   in energy.gd. Home's counter sheet says Fuel, the "Not enough fuel" sheet and its gold button
   "+30 FUEL · 50 CRYSTALS" too (sweep_home_fuel_sheet.png, sweep_home_not_enough_fuel.png). The hero's
   POWER rating and the power cards keep their names. Four other screens still say "power" for the
   currency; they belong to other areas and are listed for the lead to change after the merge:
   the lost-bounty line at the end of a fight (battle.gd), the Campaign's PLAY button (stage_map.gd),
   the "where do I get this" name (sources.gd), two Settings developer lines (settings.gd).
5. **The red line "Lambda capture at index 0 was freed"** comes from the unlock moment (moment.gd, the
   full-screen "NEW" splash), not from Home or the pages. Each moment sets a 1.5 s timer to calm the
   frame rate again; when the moment is gone before that (a quick "Later", or the capture tool clearing
   it), the timer still runs and Godot prints the error. Harmless, but it fills the log. Proved: with a
   one-line change in moment.gd the page-switch capture runs with no error at all. moment.gd is not a
   Home file, so the change is handed to the lead, not made here. The Elements sheet (elements_chart.gd)
   has the same pattern with its 0.45 s guide timer; the same kind of change is handed over for it.

## Rejected
None. All three reported problems were real.

## Not checked
- Nothing was tried on a phone. The PLAY race was proved by the smoke check (PLAY pressed while a page
  is changing takes no fuel), not by racing two fingers by hand.
- The Daily button showing up was checked by the smoke check only: no picture, because no test save
  had a finished daily mission. Gifts opening the right Store tab was checked the same way, not tapped.
- The moment.gd and elements_chart.gd changes are described, not applied, so the red line still shows
  in this branch until the lead makes them.
- "What's new" was not touched (not this job's to edit): the Fuel rename may deserve a line there.
- The old, unused Home layout got the same changes so the two stay alike, but it was not run.
- Luna's Rook Neon Runner renders were not looked at here (not part of this job).

## Fixed after review
One finding, real, but not in a Home file, so it is handed to the lead and not edited here:
- **Two names for one currency.** Home now says Fuel, but three screens still call it power: the
  Campaign's PLAY button ("PLAY · 5 power"), the "where do I get this" sheet (title "Power") and the
  lost-bounty line at the end of a fight ("Your 5 power is back."). Checked in this branch: all three
  are still there. Changes for the lead (only the shown words; the id "power" stays everywhere):
  - stage_map.gd:1169 `"PLAY   ·   %d power" % cost` -> `"PLAY   ·   %d %s" % [cost, Energy.WORD.to_lower()]`
  - sources.gd:23 NAMES `"power": "Power"` -> `"power": Energy.WORD`
  - battle.gd:3854 (end screen, not the fight HUD) `"Not this time. Your %d power is back." % back`
    -> `"Not this time. Your %d %s is back." % [back, Energy.WORD.to_lower()]`
  - settings.gd:229 and 248 are developer-only lines and can stay.
Smoke: SMOKE OK after the merge of main and the Home builder's branch.
