# Visual check: Home, the title and the Home sheets (3 December, night round 3)

What the player SEES on Home. Every picture was taken in the game window at 480x960 (normal phone) and
480x800 (short phone) and looked at one by one. Pictures: `captures_review/v_home/` (not in git);
the "before" pictures of the one sheet that changed are in `captures_review/v_home/before/`.
Smoke: SMOKE OK (0 failures).

## Looked at
- Title screen (title_960 / title_800): logo, the four heroes, TAP TO START, build number. Clean on both.
- Home at stage 3 (home_early_*), stage 16 (home_mid_*), stage 58 with a rich save (home_late_*).
- Pods sheet, Patrol sheet, Fuel sheet, Not enough fuel, What's new, Welcome back, Continue your fight,
  the profile sheet, the menu, unlock moments (Patrol, Research Lab, Elite), the new-hero moment
  (Sparks), the stage offer moment, the Next up card, and the bottom bar with Store, Heroes, Modes and
  Quests open.

## Fixed (welcome.gd, hub.gd)
1. **Welcome back ran off the top of a short phone.** With every row it can list (8: Patrol loot, Lab,
   free pod, free spin, Mission, Season, Quests, event) the sheet was taller than a 480x800 screen, so
   the Commander and "Welcome back" were cut off. Now the rows sit in a scroll box that takes the room
   the screen has left; on a normal phone all 8 still show without scrolling.
   Before: before/welcome_800.png (6 rows already reach the top). After: welcome_long_after_800.png,
   welcome_long_after_960.png.
2. **The gift tiles clipped their "Now ..." line.** "Now 1239.0k" was cut on both sides. The tiles
   are 10 px wider now and the line fits. Before: before/welcome_960.png. After: welcome_long_after_800.png.
3. **The Lab row of Welcome back used a crosshair icon.** It now uses the Lab's own flask, the same
   picture as the Lab button on Home (after: welcome_long_after_*.png).
4. New capture hook `_dbg_welcome` on Home (hub.gd): opens Welcome back with the longest list, for checks.

## Looked fine (no change)
Title; Home top bar, stage block, side column with its foot tags, PLAY and the bottom bar at both
heights; Pods, Patrol, Fuel, Not enough fuel, What's new (scrolls on the short phone), Continue your
fight, unlock moments, the Sparks moment. One gold button a screen everywhere checked.

## Needs a change outside my files
- ui_kit.gd `UIKit.num`: one million and more prints as "1239.0k" (Store wallet "1238.1k", the Welcome
  gift tile). Suggested: `if n >= 1000000: return "%.1fM" % (n / 1000000.0)` before the k line.
- unlocks.gd / UIKit.next_card: the Next card says "Reactor · stage 16" while you stand on stage 16. It
  means "clear stage 16"; "after stage 16" would read clearer. Taste call, not changed.

## For Luna
- Nothing clearly wrong. One small question for Rudy: the Patrol unlock moment shows a radar dish while
  the Patrol button on Home shows the drone (moment_patrol_960.png). Both are hers; if he wants them to
  match, ask her for nothing new: point the moment at the drone picture (unlocks.gd pic).

## Not checked
- A phone (all pictures are from the PC window). Motion (pods opening, sheets sliding) only seen as stills.
- Season and Lab pages themselves, and Store / Quests / Heroes pages beyond their first screen (other
  checkers own them). The Starter button (hidden until real-money packs exist).
- The test saves are made-up: the "?" enemy faces, 0 stats on the profile and "Rank 0" come from them,
  not from the game.

## Fixed after review
1. **A drag on a Welcome back row did not scroll.** The rows are PanelContainers, which stop the touch, so on a
   phone only the thin scroll bar moved the list. The scroll box now gets `UIKit.smooth_scroll` (rows pass the drag
   on, the same as every other scroll list).
2. **Nothing showed there were more rows.** The box ended flush on a row. It now counts a row as 62 px (measured)
   and ends half way down a row, so the cut row is the cue: 480x800 shows five rows and half of "Season rewards to
   claim" (captures_review/v_homef/welcome_after_800.png).
3. **The 960 after-picture was retaken with the final code** (captures_review/v_homef/welcome_after_960.png): tiles
   88 wide, "Now 1238.1k" fits, all 8 rows, LET'S GO and the Commander header on screen, no scroll box.
Smoke: SMOKE OK (0 failures). Not checked: a real finger drag (only the code path; smooth_scroll is the shared helper).
