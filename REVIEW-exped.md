# Expedition: Back, Leave and the planet picker (7 Dec 2026)

Rudy's Modes notes 4 and 5, SETTLED-2026-12-07.md Modes point 8. Plain English first, details after.

## What changed

1. **Back goes to Modes.** Both Back buttons on the Expedition page (the planet picker and the running board), and
   the phone's own Back key, now open Home on the **Modes** tab. Before: they went to plain Home.
2. **Leave goes back to the board.** Leaving an Expedition fight from the pause menu now lands on that expedition's
   board, where the attempt lives. Before: it went to Home. (The rule that leaving costs a life is unchanged.) Every
   other mode's Leave still goes Home.
3. **The planet picker.** With no attempt running, the Expedition page is no longer a list. It shows ONE big planet,
   painted by Luna, in the middle of the screen:
   - the globe itself stays still (her light is painted on it) and only breathes and bobs gently;
   - her cloud ring turns slowly over it, half see-through so the planet reads;
   - the planet's extra moves by its kind (table below);
   - round arrows at its sides, or a sideways swipe, change the expedition; while it slides the layers part a
     little (clouds and extra move a bit further than the globe), which gives depth.
   Under the planet: "EXPEDITION 3", the name, three chips "3 stages · 3 lives · 24 h", the "Recommended Lv"
   pill, the prize as ONE picture (Luna's pod in the colour of the best thing inside, with a small "x8" count; a tap
   opens a sheet with everything in it), then the gold START or a box saying when it opens. Dots under the planet
   show where you are (or "11 / 15" once there are more than 14).
   - **Beaten:** full colour, a green tick seal on the planet, a green "Beaten" bar instead of START, the prize
     picture faded (its sheet says "Collected").
   - **Locked:** the same picture darkened (a tint, nothing redrawn), a padlock on it, and "Clear stage 30" (or
     "Beat Expedition 3" when the stage is already cleared).
   - It opens on the expedition you can play next; the arrows go back to Expedition 1 (beaten) and forward to two
     past the open one (at least all twelve paintings).
   - Past Expedition 12 the twelve paintings repeat until Luna paints more.
   - Only the planet on show and its two neighbours are loaded.
   - An attempt already running still opens straight on its board; START, the board and the end card are
     untouched.
4. **The cutter** `tools/cut_exp_planets.gd` turns Luna's 36 paintings (art_src/planets, 1024 px on black) into
   game pictures in `planets/`: black made clear, all three layers of a planet cropped to ONE box centred on the
   globe so they still line up, every globe 560 px wide. The three ring planets (1, 4, 12) have their ring cut in
   two along its long axis: the far half is drawn behind the globe, the near half in front, so the ring wraps it.
   Planet 10's extra is plain black: skipped. Planet 11's globe has a lighthouse on top: the globe is measured by
   its width so the tower does not shift it.

## How each extra moves (I looked at every one)

| Planet | Name | Her extra | How it moves | Behind / front |
|---|---|---|---|---|
| 1 | Quiet Threshold | teal glowing ring | ring: rocks a little | wraps the globe |
| 2 | Ember Crossing | three meteors | drift: fly across up-left, fade in and out, every 9 s | front |
| 3 | Hollow Meridian | two grey moons | orbit: swing slowly to and fro round the globe | behind |
| 4 | Glass Horizon | ring of ice crystals | ring: rocks a little | wraps the globe |
| 5 | Iron Lullaby | a small old satellite | orbit: swings slowly | behind |
| 6 | Drifting Lantern | paper lanterns | float: bob and sway | behind |
| 7 | Broken Compass | rocks with green cracks | float: bob and sway | behind |
| 8 | Pale Furnace | two golden light wisps | swirl: turns slowly, breathes | behind |
| 9 | Silent Armada | a wrecked fleet | float: bob and sway | behind |
| 10 | Storm Ledger | (none: her picture is blank) | - | - |
| 11 | Last Lighthouse | the lighthouse beam | beam: sweeps a little from the lamp, flickers | front |
| 12 | Zero Parallel | a gold ring | ring: rocks a little | wraps the globe |

The table lives in `run_map.gd` PLANET_LOOK (with each extra's size against the globe).

## Before / after

- Before: Back on the Expedition page -> Home. After: -> Modes tab.
- Before: Leave in an Expedition fight -> Home. After: -> the Expedition board.
- Before: a text list (2 beaten rows, a big card with up to 11 prize chips, 3 locked rows), none of Luna's planets
  used. After: one planet at a time, swiped, the prize as one picture.

## Checked

- SMOKE OK (0 failures). New block "EXPED 7 DEC" in tools/dev/smoke.gd: Back/Leave targets, the ladder gone, all
  twelve planets cut with the right layers, the page opens on the open expedition, START only on the open one,
  arrows to 1 and to the end, a swipe to the left goes one on, pictures only for three planets at a time, past 12
  they repeat, a running attempt opens on its board. The old ladder checks (recommended level on the open / locked
  card) were rewritten for the picker.
- Pictures at 480x960 (captures_review/exped/): all twelve planets, beaten, open and locked, and the prize sheet.

## NOT checked

- On a phone (swipe feel, frame rate while the planet animates, memory). The planet animates for 20 s after the last
  touch, then rests (Motion.ambient), like Home's moving pieces.
- The swipe's parallax and the meteors' flight were not looked at in motion, only as still frames.
- The long check (tools/dev/modes_check.gd) was not run; it starts an Expedition through the same `_start`, which is
  unchanged.
- The Leave -> board path was checked in the code and by smoke's text check, not by playing a fight and leaving it.
- The planet pictures add about 16 MB to the project (lossless, the house default for art).

## For Rudy / Luna

- Luna: twelve paintings are in. Past 12 they repeat; more planets whenever she likes (the cutter takes any number
  that follows the same names; add its line to PLANET_LOOK).
- The prize count "x8" is how many kinds of thing are in the prize, not a total. Say if a different number reads
  better (for example the coins).
- How far ahead one can look: the open one + 2 locked (at least the twelve). Easy to change (PLANET_AHEAD).
- Not done here: the Modes card's picture for Expedition (another builder owns the Modes page).

## Review (7 Dec, second pair of eyes)

**Checked:** read the whole change (battle.gd Leave, run_map.gd picker, the smoke block) against SETTLED Modes points
2, 6 and 8 and Rudy's notes 4 and 5; every point is there. The phone's Back reaches `app_back()` (AppGuard closes the
prize sheet first). Leave lands on the board through the existing "left a fight" path (Runs.unland), and a last life
lost by leaving shows the end card. One gold button (START), nothing new on the fight screen, Luna's pictures only
tinted, no save keys added (old saves untouched). Pictures at 480x960 in captures_review/rv_exped/: open, beaten,
locked (both texts), the first expedition before its stage, past 12 ("13 / 15"), the prize sheet, the row held
between two planets, the rubber band past Expedition 1, and planet 2 over 7 seconds (the meteors).

**Fixed:**
- The green tick seal showed a **white square** on a beaten planet seen while sliding (and on any beaten neighbour):
  the tick was loaded fresh inside the drawing and nothing kept it alive. The page now holds it.
- The text under the planet was meant to fade in on a change but faded from 1 to 1 (nothing). It now fades in.
- The three planets' pictures stayed in memory under the running board after START. They are let go now.
- Smoke: three checks for these; `_dbg_pk_at|x` capture hook (the row between two planets).

**Still open (for Rudy / Luna):**
- Planet 2's meteors cross the globe's face in the middle of their flight; over the lava they read as three more
  cracks, and only look like meteors at the start and end of the pass. Taste call: pass them beside the globe or
  behind it.
- The bigger extras (planet 3's moons, planet 5's satellite) touch the screen edge and clip a little as they swing.
- About 110 px of empty sky between the dots and "EXPEDITION n" on a 480x960 screen (more on a taller phone): the
  planet is held at 340 wide so the rings fit the width. Fine to my eye, worth a look on the phone.
- Not on a phone, not in motion (only frames), the long check not run, Leave not played by hand.
