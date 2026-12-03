# Sweep: the shared pieces under every page (2026-12-02, branch worktree-wf_674b2b3d-d8a-14)

Area: the parts every page stands on. Pop-ups and buttons (`ui_kit.gd`), screen changes (`flow.gd`), the
drag-down drawers (`sheet_drag.gd`), Luna's motion extras (`motion_fx.gd`), performance and resting
(`perf.gd`, `perf_idle.gd`), sound and music, the save (`save_io.gd`), Settings, cloud, AppGuard (the phone's
Back button and the spare copy of the save), the Privacy and Licences sheets, store achievements, ads.

## In one paragraph

The bug finder reported three bugs here. All three were real and are fixed. Reading the area found two
more: the spare copy of the save was written the unsafe way, and the store achievement for owning every
hero still said "six". A few small weak spots were closed too. Smoke has a new block of checks. Each check
was run against the old code first, and each one failed there, so they really guard the fixes.

## Bugs fixed

**1. The stand-in ad never ended (`ads.gd`).**
- Before: with Dev mode on, three buttons showed a dark "AD 1 of 1" screen that never went away:
  "Refresh · watch an ad" and "x2 · AD" in a fight's card pick, and "Watch an ad: mend BOTH" at an
  Expedition healing station. The screen covered everything and swallowed every touch. In a fight, Back did
  nothing either. Only closing the app got you out, and the reward never came. The cause: the little loop
  that counts the ads down called an empty stand-in of itself.
- After: each stand-in ad lasts 1.4 s, then the screen goes and the reward is paid. Its timer belongs to the
  ad screen itself, so nothing keeps running if that screen goes some other way.
- Players never saw this: a store build shows no ad buttons yet (no ad network). Dev-mode testing hit it.

**2. A double tap on a pop-up button could do its job twice (`ui_kit.gd`).**
- Before: a pop-up's gold or dark button closes the pop-up, then does its job. While the pop-up slid away
  (about 0.2 s), its buttons still worked, so a quick second tap did the job again. Example: on "Not enough
  power" with crystals for two refills, a double tap on "+N POWER · M CRYSTALS" took the crystals twice.
  Every pop-up on Home worked the same way.
- After: once a pop-up starts to close, nothing inside it answers a finger. The pop-up still catches the tap,
  so nothing behind it is pressed by accident. Hand-built pop-ups close through the same door, so they are
  covered too. A pop-up that stays open on purpose (a "+1" button) still takes every tap.

**3. Privacy named the wrong Settings tab (`legal.gd`).**
- Before: "You can turn it off under Fight in Settings." The Vibration switch is under General.
- After: "...under General in Settings." I checked it in a picture of the Privacy sheet.

**4. The spare copy of the save could be left cut short (`app_guard.gd`, `save_io.gd`).**
- Before: the save itself was written safely: first to a temp file, checked, then swapped in. But the spare
  copy (`.bak`) was not. AppGuard refreshes it at every start and every time the app goes to the background,
  and it wrote that copy the plain way. Opening a file for writing empties it first. So if the phone died at
  that moment, or the phone's storage was full, an empty or half `.bak` replaced the good one. That copy is
  what brings a save back when the main file breaks.
- After: one new call, `SaveIO.backup()`. It copies only a save that reads, through its own temp file. The
  copy is checked for its full size, then swapped in. The same copy twice in a row is skipped (going to the
  background sends two notices, so the copy used to be written twice). If everything else is gone, a
  finished temp copy also counts as a spare. The developer reset removes it too. AppGuard's own copy code is
  gone, and so is an unused restore path that wrote the main save the plain way. SaveIO does both now.

**5. "Full Squadron" asked for six heroes (`achievements.gd`).** There are twelve. The text and the goal now
say twelve (id `heroes_12`). Nothing is live yet (no store account), so nothing changes for anyone.

## Small weak spots closed (nothing triggers them today)

- `motion_fx.gd`: a spark or a shield ripple called before the fight's effect pools are set up wrote past an
  empty list (a script error). The pools now count as empty until set up. Another builder's new smoke check
  (fight area) already hit this in a test fight.
- `UIKit.reveal`: called on a list that is not on screen, it made the rows see-through and then stopped, so
  they would stay invisible. It now leaves the rows alone until the list is on screen.
- `UIKit.swap_in` / `UIKit.pulse` waited for a signal a control sends only once in its life. They now wait for
  "came on screen", which comes every time.
- `UIKit.count_up`: its note now says the first thing you pass must be the label being counted (see the end).

## Checked and found right (no change)

- **Drawers (`sheet_drag.gd`).** A drawer cannot be closed twice. Every way to close it (drag, tap outside,
  Back, a button) goes through one door that ignores a second call, and a closing drawer ignores fingers.
  "Stuck half open" only happens if the finger's lift never arrives, with the drawer hidden under the finger.
  I found no way a player can do that. A second finger does not press buttons, Back closes the drawer, and
  leaving the app sends a lift.
- **Settings stick after a restart.** Each switch is saved the moment it is flipped. Each one is read back at
  the start of the game (title, Home, fight). A new smoke check proves the game reads back every key the
  Settings page saves.
- **The save (`save_io.gd`).** I walked every step (write, refresh of the `.bak`, putting a broken file back,
  setting a broken file aside), each with a power cut or a full disk at that moment. The main save always
  stays whole or comes back from a spare. A "not a number" value does not break the file either: Godot 4.7
  writes it as empty (null).
- **Music** loops the right length (the files are mono and compressed).
- **Screen changes (`flow.gd`)** cannot get stuck half way: nothing in the game stops time.
- **Scroll lists** add a small watcher each. I measured whether that slows page building: 1500 controls built
  with 0, 5, 10 and 20 lists open took 49, 48, 48 and 51 ms. No real cost, so I left it as it is.

## Rejected

- None of the three reported bugs. All three were real.
- My own ideas, measured or weighed and dropped: replacing the per-list scroll watchers (no cost, see
  above), and making the resting check (`perf_idle.gd`) look for a fight preview less often (small, and
  battery saving is not this sweep's job).

## Smoke checks added (`tools/dev/smoke.gd`: `_check_infra`, `_check_ad_stand_in`)

- A double tap on a pop-up's gold button runs it once. A closing pop-up's buttons stop answering, but the
  pop-up still takes the tap. A pop-up that stays open runs its button on every tap.
- The spare copy: none without a save; it holds the save; no temp file is left; a save that does not read
  never becomes the spare; a finished temp copy brings the save back; the reset removes it; AppGuard's
  start-up copy goes through it.
- Every key the Settings page saves is read back somewhere else in the game.
- The Privacy line names the tab that holds the Vibration switch.
- "Full Squadron" asks for every hero in the roster.
- A motion moment before set-up is skipped.
- The stand-in ad ends by itself after 1.4 s and pays once.

Run against the old code, these checks gave 7 failures (the "pop-up still takes the tap" line was added
after that run). On the new code: SMOKE OK. The long check (`tools/dev/modes_check.gd`, every way into a
fight played to its end) on the final code: 78 of 78 passed, with no script errors in its log.

## Not checked

- **A phone.** Nothing here was tried with real fingers. The double-tap check presses the button twice in
  code; that the buttons go deaf was checked by their setting, not by a real tap on the screen.
- **The stand-in ad in place.** It was checked on its own (one ad), not inside a real card pick or at a real
  healing station.
- **Android's file swap** of the spare copy. It is one step on Android; it was run on Windows only.
- **A real power cut or a full disk.** Those cases were walked through on paper and tested by leaving the
  files the way a death would leave them.

## Outside my files (for the lead)

`UIKit.count_up(host, ...)` runs on a timer that belongs to `host` and writes into a label the caller
names. Four callers pass the whole page as `host` and a label the page rebuilds. If that label is rebuilt
within the count (0.4 to 0.8 s: a second quick tap, a tab switch), every step writes into a freed label. That
is a likely source of the "Lambda capture ... was freed" lines in the log. The fix: pass the label itself.
- `drone_tab.gd` line 196: `UIKit.count_up(self, ...)` -> `UIKit.count_up(lab, ...)`
- `research_page.gd` line 473: `UIKit.count_up(self, was, now, ...)` -> `UIKit.count_up(l, was, now, ...)`
- `research_page.gd` line 734: `UIKit.count_up(self, Research.pct(...` -> `UIKit.count_up(big, Research.pct(...`
- `research_page.gd` lines 679 and 775 (the coin and crystal labels): pass `_coin_l` / `_crys_l` as host.
