# Motion, phase 4: sheets, drawers and the frost (2026-12-03)

MOTION-STANDARD.md is the plan (section 2.3 "Sheet / drawer" and "Dialog", 3.1, phase 4). Phases 1, 2, 3 and 7 were
already in. This round makes every drawer of the game one object on springs, puts a real frosted glass behind it
(on the phone too), and moves the last hand-made sheets and pop-ups onto the house ones.

## What changed, in plain English

1. **A drawer is now an object you hold, not a clip that plays.** (`sheet_drag.gd`, rebuilt)
   - It opens by its own height on the house spring (SPATIAL) and the first step is in the very picture of your tap:
     it moves on the next frame instead of three frames later.
   - Your finger takes it after 10 units and moves it exactly with you, from the move that took it (as Android's own
     drawers do: no jump by the "slop", no frame of nothing). Above its rest it stretches like a rubber band.
   - Let go: it closes if it is more than 30 % down or moving down faster than 600 u/s. The speed is read the way
     the lists read it (a straight-line fit of your last tenth of a second; a finger that rested 40 ms before
     lifting has no speed). Closing or springing back STARTS AT YOUR FINGER'S SPEED: a flick does not stop and
     restart at the lift.
   - Grab it while it opens, while it springs back, or **while it is going away** (after a tap outside, Back or a
     pull): it stops under your finger with no jump. A drawer you caught on its way out is a drawer again (its
     buttons answer, its "on close" does not run). One closed by its own button (Buy, Take...) cannot be caught.
   - Back, a tap outside, the X: it goes down from wherever it is, keeping any speed it has (Back half-way through
     the opening turns it round smoothly, no snap).
   - The dim and the frost behind it are not animated on their own any more: every frame they are worked out from
     how far the drawer has risen, so they are always exactly in step with it, whatever moves it.
   - When it is out of sight it hides at once and its pieces are freed in the next frame (so the last frame of the
     motion never pays for freeing a long sheet).
2. **The frost: a frozen blur, also on phones.** (`frost.gd`, `frost_kawase.gdshader`, `frost_dim.gdshader`)
   Before, every dim copied the whole screen and blurred it with ten samples EVERY frame it was up (which is why
   phones got the plain tint instead). Now the page behind is photographed ONCE when the dim shows, shrunk to a
   quarter on each side, blurred in four small passes (a Kawase blur), and the dim lays that still picture under its
   navy tint. A fine grain in the shader keeps the dark gradient from banding on an 8-bit screen. It is ON for
   phones now (it was off), off only in battery saver. The passes are kept and reused (two at most), and made at
   start, so opening a sheet sets the frost up in 0.02 ms.
3. **Luna's soft shadows.** `ui/shadow_sheet_top.png` lies over every drawer's top edge (tinted dark, fading with the
   dim), `ui/shadow_card.png` around every dialog card (confirm, Home's menu drop-down, the rewards card). They
   replace the boxes' own flat shadows.
4. **Moved onto the house drawer / dialog:**
   - the **Expedition station sheets** (healing, supply, works, card, prize...): UIKit.sheet_frame, locked: they still
     stay until you take what they offer (no tap-outside, Back goes to the board as before), but a pull now stretches
     them and they settle back, and they rise by their own height over the frosted board (they rose a fixed 460);
   - the **weapon drawer** of the Heroes page (its hand-made copy of the drawer is gone): mastery, chips. A chip
     sheet rebuilt in place keeps its frost picture (a new photo would have had the old drawer in it). The drawer
     that dropped away after fitting a chip now leaves the house way;
   - the **rewards card** (Daily gift, Patrol, Season, Event, Expedition prize, Jackpot): a UIKit.dialog with the
     frosted dim, the card's soft shadow and the dialog's open and close springs. A tap before all tiles are in
     still lands them all first; the coins still fly to the wallet once the card has faded;
   - the **rarity moment** (Ascend, the drone body): a UIKit.dialog on the moment's own lit backdrop; its face and
     rays pop on POP springs; the first 0.9 s cannot be skipped (as before), then a tap or Back closes it.
5. **Lighter builds of Home's sheets** (they were most of a sheet's first frame): Welcome back reads the save once
   (it read it once per gift tile) and builds its rows with one box and no extra margin node; the Commander's
   picture is looked up once; Home finds its pod button with the engine's search (the script walk over all of Home
   ran twice for every Home sheet); a picture already loaded skips the look on disk (UIKit.ic); the title now loads
   Welcome back's pictures while the logo plays.

## Numbers (this PC, 480 x 960 window, save_rich, MP_ONLY=sheet; three runs)

PC proxy budget for sheets (section 3.9): latency 1 frame, main-thread work <= 1.5 ms a frame while it moves, the
build <= 5 ms. "Moved" = the sheet's top edge on screen changed (a drawer below the screen edge has not moved).

| Row | Before (phase 1) | After (3 runs) | Verdict |
|---|---|---|---|
| Open Fuel, cold: latency / build | 3 frames / 5.9-7.0 ms | 1 / 3.2-3.5 ms | PASS x3 |
| Open Welcome back, cold | 3 / 14.2-14.3 ms | 1 / 4.7-4.8 ms | PASS x3 (thin: 0.2 ms) |
| Open Fuel, warm | (as cold) | 1 / 3.2-4.0 ms | PASS x3 |
| Open Welcome back, warm | | 1 / 3.8-4.6 ms | PASS x3 |
| Work a frame while it opens | | 0.2-0.5 ms | PASS |
| Close (Back): latency / work while it moves | not measured | 1 / 0.3-0.4 ms | PASS x3 |
| Drag: latency / 1:1 | | 1 / 96 u for 96 u | PASS x3 |
| Flick to close: first step after the lift | | 37.7-39.5 u (a spring at the finger's speed: 38.4-38.7; from rest: 23) | PASS x3 |
| Back three frames into the opening: latency, biggest step | | 1, no bigger than a plain opening's | PASS x3 |
| Frost set-up on the main thread | a screen copy + 10-tap blur every frame | 0.02 ms once per open | |
| The screen's GPU time (Intel Arc) | | 0.41 ms Home alone, 0.45-0.53 ms with a frosted sheet up | |
| The frame that frees a closed sheet | in the last frame of the motion | the frame after (1-1.4 ms for Welcome back) | |

Also checked: smoke SMOKE OK (with new checks: a locked drawer only stretches and stays, its dim does nothing, a
flick's release speed is the finger's); modes_check MODES OK 78 of 78; the dialog and toast probe rows still PASS.
The motion lint went down (gear 16 -> 11 tweens, rewards 9 -> 5, run_map 11 -> 9, sheet_drag 4 -> 0; ratchet lowered).

"Cold" means a sheet's first open after the title's loading (the real way into Home; the probe opens Home directly,
so it loads the title's list itself). Opened with nothing warmed at all, Welcome back's first build is about 15 ms on
this PC: the first loads of its eight pictures from disk. The title now loads them.

## Pictures (captures_review/motion4, tools/dev/sheet_capture.gd)

Every sheet open (strips: before, 1, 2, 4, 7, 12, 30 frames), held 96-120 u down, let go, and closed: Fuel, Welcome
back (flick), Back mid-open, a drawer caught on its way out, Home's menu drop-down, a confirm, the rewards card, the
weapon mastery drawer, the chip drawer and a chip sheet rebuilt in place, the rarity moment, the Expedition healing
station (pulled: it only stretches) and card station. Looked at: the frost is a soft, even blur with no banding or
blockiness on this screen, the grain is not visible; the drawers' top shadow is subtle (the page behind is dark);
the rarity moment and rewards card look as before.

## Decisions taken on the way (tell me if you want them otherwise)

- **The opening starts at the sheet's height, not height + 40.** The 40-unit "lip" is the part under the screen
  edge; starting below it only delayed the first visible frame. Closing still goes to height + 40.
- **The first step is taken in the frame of the tap** (the standard's "answers on the first frame after the touch"),
  measured one screen frame long, never the build's own length.
- **A drawer you dismiss runs its "on close" when it has gone** (about 0.15-0.25 s later), not at the tap: needed so
  a drawer caught on its way out can stay without having closed.
- **Which dims get the frost:** every sheet, dialog and rewards card, and any other dim that fades IN over a page
  (the fight's pause, card pick and supply screens: the fight is paused under them). A dark wash that is already up
  and only fades away while the page moves again (the fight's wash after a pick) keeps the plain tint: a frozen
  picture would hide the fight coming back under it.
- **The drawer's dim strength** of each moved sheet is kept (weapon drawer 0.45, stations 0.5, the rest 0.66).

## What must be felt on the phone (S25 Ultra)

1. Open a drawer (the fuel counter on Home): it should start moving the instant you tap; drag it, let it go
   half-way, flick it down: no jump at the lift, the flick's speed carries it out.
2. Tap outside a drawer and grab it again while it slides away: it should stop under your thumb and stay.
3. The frost: Home behind Fuel and Welcome back, the Heroes page behind the weapon drawer, the Expedition board
   behind a station: it should look like frosted glass, with no blocky steps or bands in the dark areas (section 6
   item 7), and the open frame should not stutter (target <= 4 ms of GPU on the open frame).
4. The very first sheet after starting the game (the passes are made 1 s after start: no hitch then either).
5. Haptics: a light "gesture start" tick when your finger takes a drawer, "gesture end" when you let it go.

## Not done, not checked

- Not measured on a phone: everything above. The GPU time of the blur passes themselves is not readable on this PC
  (one-shot viewports report 0); the whole screen's GPU time with the frost up is.
- On Android the frost reads the screen's own picture (the root viewport's texture); this works on the PC and in
  Godot's Compatibility renderer generally, but is not yet SEEN on the phone.
- Predictive back on drawers (phase 7 left it for later) is still not built.
- The frost is frozen: something changing behind an open drawer (the wallet after a buy) shows when the drawer goes,
  not through the frost while it is up.
- Still hand-built, not on the house pieces: the Try window and the talents and weapon full-screen layers in the
  Heroes page (not drawers), and the sheet picture's small bounce and the rewards tiles' pops (tweens, phase 8).
- Luna's grain tile (`ui/grain.png`) is not needed: the grain is made in the shader.
- The welcome cold build passes by only 0.2 ms on this PC; the content of the sheets (not the drawer, 0.5 ms) is
  what is left.
- Home's old menu glass (`frost.gdshader`, hub.gd `_frost`) is never shown any more; left as it was.

## Files

frost.gd, frost_kawase.gdshader, frost_dim.gdshader (new); sheet_drag.gd (rebuilt); ui_kit.gd (sheet_frame options,
close_sheet, dialog holder + shadow, surface / hook use the frost, the screen-copy helper gone); rewards.gd (card);
gear.gd (weapon drawer, rarity moment); run_map.gd (station sheet); motion.gd (frost passes do not count as a fight
preview; passes made at start); welcome.gd, commander.gd, hub.gd, title.gd (lighter builds); tools/dev/motion_probe.gd
(the sheet rows), tools/dev/sheet_capture.gd (new), tools/dev/smoke.gd (drawer checks), tools/dev/motion_lint.txt.

## Fixed after review

Five findings from the review of this round, all real, all fixed:

1. **The Daily spin could be pulled away mid-turn** (`sheet_drag.gd`). The rebuilt drawer no longer looked at the
   switched-off dim the spin uses to say "stay": a pull or a flick during the 3.8 s turn closed the sheet, and the
   prize (already paid and written) was never shown. A sheet whose dim is off now takes no drag (it is still the top
   sheet, so nothing under it answers either). Smoke: a dim-off sheet does not take a drag and a long flick leaves it.
2. **The frost froze the old sheet behind the new one** (`frost.gd`, `ui_kit.gd`). When one sheet or pick closes and
   the next opens in the same frame (Home > profile > Change picture, a pick owed right after a pick, an Expedition
   sheet replacing another), the frame before still showed the old one fully open, and that was the picture. Now a
   dim shown in the same frame as one going (its layer closing since this frame, freed, or its frost let go this
   frame) shares the going one's picture (the page behind it) instead of taking a new one; checked again just before
   the frame is drawn, for an old one closed after the new one was built. Seen: Change picture before = a dark
   blurred copy of the old profile sheet over the top half; after = Home, blurred, as on the first open (one picture
   taken for both sheets, not two).
3. **A refreshed pick lost its frost** (`battle.gd` `_open_cards`): the new dim of a refresh is built at full opacity,
   so the hook gave it the plain tint and the backdrop jumped from blurred to sharp. A refresh now frosts its new dim
   when the old one had the frost; it shares the old picture (point 2). Not seen in a picture (no fight capture run).
4. **A tap on a drawer still settling was lost** (`sheet_drag.gd`). A press while its spring moved took the sheet at
   once (buzz, the control told the finger left). Now the press only stops the spring; nothing is taken before the
   10-unit slop, so a lift is a tap (the button fires) and the drawer settles on from where it stopped. Past the slop
   it is a drag as before (also upwards, for a sheet stopped part way up).
5. **A drawer closed under the finger could stay open and deaf** (`sheet_drag.gd`). Back or a close from code while a
   finger held the sheet left the drag running: the lift sprang it back to open with every control deaf. Closing now
   lets the finger go (the drag ends, the leave spring alone moves it), and a lift on a leaving sheet carries it on out.
   Smoke: a sheet closed under the finger lets it go and the finger no longer moves it.

Checked: smoke SMOKE OK (with the new checks), modes_check MODES OK 78 of 78, motion_probe sheet rows (three runs and
three runs of the code before these fixes for comparison: the build rows now wobble 4.5-6.6 ms on this PC either way,
and the "latency none seen" row comes and goes on both; the fixes add no work to an open: the frost set-up is still
0.02-0.03 ms), sheet_capture home and station strips looked at. Not checked: on a phone; a tap on a settling drawer by
a real finger; the battle pick refresh in a picture.
