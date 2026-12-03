# Night round 4 (2026-12-03): the phone clock, side modes, the end of the campaign, Back and the last old drawers

Round 4 looked through new lenses: what happens when the phone's clock is moved, what the side modes
(Horde, Boss Rush, Today's Mission, the weekly event, Patrol) do at their edges, what the game shows after
stage 60 is won, and whether every pop-up is the house sheet and listens to the phone's Back button.
25 claims came in from the finders. 24 were real and are fixed; 1 was rejected. No balance number changed.

Pictures (not in git): `captures_review/r4/` (sheet_before.png, sheet_after.png, sheet_wb.png, sheet_short.png).

## A. The phone clock (moving it must never pay twice)

1. **Today's Mission paid again with the clock set back.** Before: win all 3 steps on day D, set the
   phone to D-1, play again: all 3 steps paid again and the streak went up; back on D, paid a third time.
   After: a day already played (saved day ahead of the clock) pays nothing and is no new "first win".
   (promotion.gd daily_won, daily_finish)
2. **Welcome back gift could be farmed.** Before: clock 3 days ahead = 900 coins + 6 crystals; clock back,
   clock ahead again = the same gift again, without end. After: the "last seen" stamp never goes
   backwards, so the next gift waits until real time passes it. (welcome.gd check)
3. **Free Fuel refills.** Before: with a full bar, set the clock back 6 h, play the bar empty, set the
   clock right: full again at once, every time. After: the refill stamp never goes backwards. Normal
   refill timing is unchanged. (energy.gd update, try_spend)
4. **Weekly event, its store and the Season restarted when the clock went back a week (or a month).**
   Before: a fresh track to fill and claim again, fresh store limits (another Epic Keycard), and an honest
   clock glitch wiped this week's points and the whole Season, premium track included. After: only an
   OLDER saved week / season starts fresh; one saved ahead of the clock is kept as it is.
   (events.gd state, shop_bought, shop_buy; season.gd state)
5. **A second set of discounted deals.** Before: buy all three, set the clock back a day: three other
   deals, all buyable. After: while the saved day is ahead, today's deals count as taken. (deals.gd bought)
6. **The lab could be skipped by the clock.** Before: start a 24 h level with the clock set back, set it
   right: done at once, no crystals. And a clock corrected backwards showed "26h" on a 24 h level and asked
   a rush price above a full rush. After: the lab keeps its own "latest time seen" (written on every start,
   collect and rush) and a start counts from it; time left is never shown or charged above one full level.
   (research.gd start, collect, rush, left_s)

Not covered (on purpose): a clock moved FORWARD still finishes waits early in any offline game; these fixes
stop the repeat loops (forward, back, forward) and the set-back tricks, not a single forward jump.

## B. Side modes

7. **Leaving Horde or Boss Rush threw the whole climb away.** Before: Pause > Home > Leave went straight
   Home: no best wave saved, no milestone Keycards, no wave coins, and the pop-up said "You will restart it
   from wave 1". After: in these two modes the pop-up reads "END THE RUN? You keep what you earned." with
   an "End run" button; it ends the run the normal way, so the HORDE OVER / RUSH OVER card shows and pays
   it. Every other mode is unchanged. (battle.gd _confirm_leave)
8. **A peek at Elite cut the Standard stage.** Before: Standard stage 40, tap Elite (ladder at 3), tap
   Standard: stage 3, and 37 taps to get back. After: each ladder keeps its own pick (saved too).
   (hub.gd _set_mode, _write_selection, _load_save)
9. **Weekly event rewards reached but not claimed vanished at the week's end, with no dot to warn.**
   After: on opening Home, a finished week pays what it reached and was not claimed (a short toast says
   so), and the Modes tab wears a red dot while an event reward waits. (events.gd settle_week, hub.gd,
   progress.gd attention "modes")
10. **The Patrol sheet did not show what COLLECT pays.** Before: a weapon icon for "gear" (it is paid as
    coins), and barrels, rotors and essence never shown; a blank row with COLLECT lit. After: every kind it
    will pay has a chip with its own icon; gear shows as a "+" on the coins. (hub.gd _patrol_fill)
11. **Mission streak line one crystal short.** Before: "Streak day 3 · +3 crystals" while the win pays +4.
    After, before today's win: "Win today: day 4 · +4 crystals"; after it: "Streak day 4 · +4 crystals".
    (modes.gd)

## C. After stage 60 is won

12. **The Campaign map still showed stage 60 as "play next".** Before: gold ring, beam, PLAY chip, a
    "First clear +1260 XP" promise that never pays, Elite "9 / 10" after Elite 60. After: the map counts
    the stages really cleared; stage 60 shows cleared, no PLAY chip over the hero, no first-clear line,
    Elite reads 10 / 10. (stage_map.gd `_cleared`)
13. **Profile: "Highest stage 59 / 60" after beating all 60.** After: 60 / 60. (hub.gd, both profile texts)
14. **"1000.0k" just under a million.** Before: 999,970 coins read "1000.0k" (the fight's end card
    "1000k"). After: "1.0M". (ui_kit.gd num, battle.gd _short)

## D. The phone's Back button

Back finds a pop-up by its tap-to-close dim. Four full-screen layers have none, so Back skipped them.
A layer can now name its own Back (`set_meta("back", ...)`, app_guard.gd close_top_sheet); a sheet open
inside it closes first.

15. **Weapon page:** Back left the whole Heroes tab (with the Mastery drawer or the Try window open).
    Now: Back closes the drawer, a second Back closes the page. (gear.gd)
16. **Unlock / new hero moments:** Back said "Press back again to leave" and a second press quit the game.
    Now Back = "Later" / "Got it". (moment.gd)
17. **Pod opening:** same quit risk. Now Back skips to the summary, then closes. (chest_reveal.gd)
18. **Home menu drop-down:** same. Now Back closes it; the drop-down look is kept. (hub.gd)

## E. The last hand-built drawers, now the house sheet (UIKit.sheet_frame)

Each now drags down to close, has its own screen copy behind the dim, keeps its buttons off the
swipe-home strip, scrolls on a short phone, and has Close pinned at the foot. Pictures before and after
at 480x960, Welcome and the pod sheet also at 480x800.

19. **Store pod sheet** (store.gd): Close moved from the top right to the foot, buttons pinned at the foot,
    OPEN / Buy slide the sheet away instead of cutting it.
20. **Level Up and Ability sheets** (gear.gd): lit in the hero's element, LEVEL UP / UPGRADE and Close at
    the foot. After an ability upgrade the open sheet refills in place (no second rise).
21. **Daily spin** (spin_sheet.gd): it had no Close at all; now Close at the foot. While the wheel turns,
    the dim, the drag, Back and Close are all off, so it still cannot close mid-turn.
22. **Welcome back and What's new** (welcome.gd, whats_new.gd): they had no z order, so the
    "A NEW HERO JOINS YOU" moment drew OVER Welcome back (seen in the before picture); now the sheet is on
    top. The hand-sized scroll box is gone: the body scrolls by itself.
23. **Quests sheets** (trophy and Collection entry; quests.gd _sheet): centred title, Close at the foot.
24. **Privacy and Licences** (legal.gd): the gold "CLOSE" is now the outline Close (the gold button is
    for an action).

## Rejected

- **gear.gd dead old pop-ups (_stack_box, _filter_box, _talents_screen and friends):** not removed. They
  still have callers wired up (the TALENTS button at gear.gd ~346 connects to _talents_screen; the clean
  Workshop rows call _filter_box / _stack_box), so "no player can reach them" could not be proven tonight,
  and deleting ~10 functions is not a small, safe fix. Worth a daytime clean-up with the page open.
- (Not a claim, an optional extra the finder offered: clamping the short-Fuel timer text. Not done:) after a clock
  moved forward and back the Fuel timer can show a long wait. It is honest (the refill really waits) and
  only happens to someone who moved the clock.

## Checks

- Smoke: SMOKE OK. New `_check_night_round4` in tools/dev/smoke.gd: the clock cases (Mission, Welcome,
  Fuel, event, event store, Season, deals, lab), the week-end payout, 999,970 = "1.0M", Back on a page with
  a sheet inside, and four of the converted sheets built for real (they must be house sheets and close on
  Back). The older motion check that built the Quests sheet now lets it go with queue_free (the house
  sheet waits one frame to size itself).
- Long check (modes_check.gd): 77 of 78. The one fail was "expedition": a LOST Expedition stop that the check says cost neither a life nor the run. Nothing tonight touches the Expedition (runs.gd, its leave and loss paths are unchanged; the new End-run pop-up is only for Horde and Boss Rush). Run alone again it passed, but that time the run was won, so the loss path was not seen again. Worth a look in the daytime: it may be an older flake.

## Not checked

- Nothing on a real phone: the drag, the gesture inset and Back were checked in code and in headless
  pictures only.
- The Horde / Boss Rush "End run" path was not played by hand; it calls the same end as a fallen base.
- The Patrol chips with barrels / essence were not seen in a picture (the test save had nothing stored).
- The Campaign map after stage 60 and the Elite 10 / 10 were not seen in a picture.
- The event week-end toast was not seen; the payout itself is in smoke.

## Fixed after review

A second look at this round's changes found four problems. All four are fixed; smoke prints SMOKE OK.

1. **Standard and Elite each keep their own stage (hub.gd).** Only the ladder you switched TO was saved, so the
   Standard stage you left could come back as an old one (Standard 21 shown, back from one Elite fight: stage 12).
   Now both ladders are saved every time, the save's live pick (selected_stage, which a win moves on) wins for the
   ladder you are on, and a first clear, "Next stage" and a tap on the Campaign trail also move that ladder's own pick
   (battle.gd, stage_map.gd _select).
2. **Back while the daily wheel turns (spin_sheet.gd).** A switched-off dim made Back skip the wheel and close the
   Store under it (the result, the Jackpot moment and the Store refill were lost; the prize itself was paid). The
   sheet now names its own Back: nothing while the wheel turns, the usual close after. Taps on the dim and the drag
   stay off while it turns.
3. **Elite trail with no next step (stage_map.gd).** The "stage 60 won" test also fired whenever Elite had caught up
   with Standard: no gold stage, no PLAY chip. Now only a fully cleared ladder (stage 60 won) hides them; Elite
   waiting on Standard shows its top stage and PLAY as before. Not added: a "Clear Standard stage N first" line.
4. **Today's Mission on an old save with the clock set back (battle.gd).** The save write read "mission" and
   "daily_day" without defaults and could stop the end card on a save from before 2 Dec. It now reads them safely.
   The clock-back guard itself is unchanged (the end card still shows the steps reached, nothing is paid again).

Not checked: none of the four was seen in a picture or played by hand; smoke only.
