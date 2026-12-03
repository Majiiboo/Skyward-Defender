# Motion, phase 3: every list scrolls like your phone (2026-12-03)

MOTION-STANDARD.md is the plan; this round built its phase 3, "KineticScroll everywhere", on top of phases 1 and 2.
You will FEEL this one on every page that scrolls: the Store, the Heroes page, Quests, Modes, Settings, the Research
Lab, the Season track, the Star Chart, the Forge, the card book, every drawer, the Campaign trail and the Expedition
board.

## What changed, in plain English

1. **One list for the whole game (`kinetic_scroll.gd`).** Godot's own scroll list is gone from every menu (21 places,
   plus the two lists on the fight's end screen and card list). The new list:
   - **follows your finger exactly**, to the screen pixel (Godot's list moved in steps of a whole game unit, about
     2.25 pixels on your S25);
   - **glides after a flick like One UI**: it keeps the speed your finger had in its last tenth of a second and slows
     down smoothly; how far it glides is exactly your release speed x 0.32 s (the standard's TAU), at 30, 60 or 120
     frames a second alike. A finger that rests before lifting does not fling;
   - **stretches at its ends** (the Android 12 / One UI "stretch", never more than 6 %), and springs back; a flick
     that runs into the end goes into the stretch instead of stopping dead. The two maps (Campaign trail,
     Expedition board) pull a little past their ends instead of stretching;
   - **a tap on a gliding list only stops it.** Nothing under your finger is pressed (no buy, no claim, no stage):
     that is the "catch" of the standard. A list moving slower than 80 u/s just stops and your tap goes through;
   - **a scroll that starts on a card or a button never presses it** (the card does not dent: phase 2's 90 ms delay
     in lists now covers these lists too);
   - **one direction per touch**: up-down or sideways is decided once, after 10 units of travel. A sideways list
     inside a page (a hero roster row) gets the sideways swipes, the page gets the up-down ones; at the end of a
     sideways list the swipe goes to the tabs around it; a list inside another list hands the rest of a pull to
     the outer one at its end;
   - **a thin scroll bar that only shows while it moves** (3 units wide, soft white, fades out 0.6 s after the list
     stops). It no longer takes room: the old fat bar ate 8 units on the right of the Store, the Season track and
     Quests (wherever a list was long enough to show it), so the cards now sit with equal margins (see the pictures);
   - **remembers where you were** (`scroll_memory.gd`): each Store tab, each Settings tab, each Forge tab, each kind in
     the card book, Quests, Modes, the Research Lab and the Heroes page come back where you left them, for the
     session (until the game is closed);
   - code jumps glide: the Campaign opens just below your next stage and glides up to it (it was a 0.6 s timed
     slide), and a touch stops that glide at once.
2. **Drawers (the house sheets): the hand-over at the top.** A drawer's list scrolls as before; when it reaches its
   top and your finger keeps pulling down, the drawer itself takes the pull and follows your finger (Gesture decides
   who owns the touch, so they never both move).
3. **The Campaign trail is cut in pieces.** It was one big picture that drew everything on screen again on every
   frame it scrolled. Now each planet is a piece that draws once and is then only MOVED; a piece draws again only
   when something in it changes (a chest claimed, a note read) or breathes on screen (the next stage's gold glow,
   the spark on the path into it, a ready chest, an unread note). Pieces far from the screen are hidden until they
   come near. It looks exactly as before (pictures below).
4. **The Expedition board follows the hero.** When he hops or flies along a lane or a slipstream, the board now
   follows him with a spring (it used to run a fixed 0.3-0.85 s slide to where he would land); a touch stops it. He
   lands at the same moment as before.
5. **Two bugs found by the probe and fixed on the way:**
   - Godot 4.7's buttons answer the screen touch itself, not only the mouse events made from it. So "a touch that
     only stops the list" still pressed the button under it (a buy on a gliding Store list). The list now keeps the
     whole touch, and the "finger left" message every drag sends (Gesture) also lets go of the touch.
   - On the PC, that "finger left" message ended the real mouse "finger" in Motion and with it the owner of the
     touch, in the middle of a scroll. Motion now ignores it.
6. **Old helpers deleted:** `UIKit.smooth_scroll` (made every card let drags through), `UIKit.tap_fix` (a 14-pixel
   dead zone on every list), `UIKit.hold_scroll` and `gear.gd _ws_keep_scroll` (put a list back after a refill, a
   few frames late) and `UIKit.TAP_SLOP`. The new list does all of that itself: `keep_across_refill()` keeps the
   place through a refill with no frame at the top, the "anchor row" rule keeps the row on show still when a picture
   arrives above it.

## Before and after (this PC, Balanced; the probe drives real screen touches)

"Work" = the main thread's worst frame during the motion (the PC budget in the standard is 1.5 ms). Latency = pictures
from the touch to the first one that moved (target 1). Rows are the judged warm round of `tools/dev/motion_probe.gd`
(MP_ONLY=scroll); "loops paused" = Home's own per-frame loops are paused for the frames watched, as in phase 2 (they
are phase 8's job); the list itself is never paused.

| What | Before (dev462 + phases 1-2) | After (phase 3) | Verdict |
|---|---|---|---|
| Store list, drag then glide: latency | 1 picture | 1 picture | PASS |
| Store list, drag then glide: worst work a frame | 2.7 ms (Home's loops on; the only way the old probe measured) | 0.5-0.6 ms (loops paused); 4.6 ms with Home's loops on | PASS (loops paused) |
| How far the Store glides after the lift | 507 px after a 252 px drag, over about 70 frames (Godot's own fixed slow-down) | exactly release speed x 0.32 s: 278.9 u at 872 u/s, 267.1 u at 835 u/s | PASS |
| A scroll that starts on a card | (not measured) | 0 presses | PASS |
| A tap on a list gliding at about 1000-2700 u/s | (old list: the tap stopped nothing and pressed the card under it) | the list stops where it is, 0 presses, the touch is caught | PASS |
| Pull past the top of the Store | (old list: hard stop) | stretches to 1.047 (at most 1.06), latency 1, worst 0.8 ms; back at rest in 0.43 s | PASS |
| A drawer's list scrolled 160 u, pulled down 360 u | (not measured) | the list reaches its top, then the drawer follows the rest of the pull (168 u) | PASS |
| Campaign trail, drag then glide | (not measured by the old probe) | latency 1, worst 0.2-0.4 ms (loops paused); 5.8 ms with the page's own sky / hero loops on | PASS (loops paused) |
| Campaign trail scrolled 15 u a frame for 2 s (scratch script, page loops on) | mean 1.80 ms a frame, p95 2.2 ms; 135 draw calls | mean 0.79 ms, p95 0.85 ms (it only moves its pieces); 300 draw calls | better on the CPU |
| Campaign: the first frame of a far jump (from stage 27 to planet 2) | 22.8 ms | 29.9 ms (two planet pieces drawn at once) | see "Not checked" |

The "loops on" numbers are Home's and the Campaign page's own per-frame loops (the far-off battle, the PLAY reactor,
the sky's drifting specks, the hero's bob): phase 8 parks them. They vary run to run on this PC by a few ms; phase 2
judged its rows the same way (loops paused).

Unit checks (`tools/dev/motion_unit.gd`, in smoke): the fling glides v0 x TAU within 2 % for 300, 1500, 4000 and
8000 u/s at 30, 60 and 120 fps, and follows y0 + v0 TAU (1 - exp(-t / TAU)) within 0.5 % on the way; speeds above
8000 u/s are capped, under 60 u/s do not fling; a pull past an edge grows ever slower and never passes 6 % of the
view; easing back is 1:1; the stretch is at most 1.06 and anchored at the pulled edge (top or bottom); let go, it is
back within 1 % in the EDGE time (0.30 s) and rests; a 3000 u/s fling into the end stretches v / (e sqrt(k)) = 49.4 u
at most (within 2 %) and comes back to rest at the end; a map rubber-bands by moving (no scale); `scroll_vertical`
still reads and jumps; a remembered place waits for the content to grow.

`tools/dev/scroll_test.gd` (rewritten for the new list, PC window): on the Store, a drag from 15 places all over the
list moves it (15 of 15), and the same flick ten times glides the same each time (spread 2.5 % in distance, 0.4 % in
time, each glide = its release speed x TAU).

The lint ratchet (old-style motion in menu code) went down: `ScrollContainer.new(` 19 -> 0, `scroll_vertical =` 11 -> 0, set_trans 129 -> 125, timed tween_property 176 -> 174, create_tween 128 -> 127 (tools/dev/motion_lint.txt lowered).

## Pictures (captures_review/, not in git)

`captures_review/p3_before/` and `p3_after1/` (every page at its top and scrolled 600 u, tools/dev/capture.gd with
CAP_SCROLL), `p3_before2/` and `p3_after2/` (the Campaign trail at its opening place and scrolled 1500 u and 4000 u,
the Expedition board, the Season track at "you are here", the Research Lab scrolled). I looked at all of them:
- Every page shows the same content in the same place. The one visible change is wanted: the old fat scroll bar (and
  the 8 units it took on the right) is gone from the Store, Quests and the Season track; the cards
  now have equal margins and the bar only appears while the list moves.
- The Campaign trail at its opening place is identical before and after (the planet pieces draw exactly what the one
  big trail drew). Scrolled 1500 u and 4000 u (Plasma Storm, Crystal World) the stages, paths, locks, banners and the
  boss shadow are all there. (The "before" pictures of the scrolled trail could not be taken: the old page's opening
  slide overrode the capture's scroll.)
- The Expedition board and its first card sheet look the same (a new roll of the layout, as every start rolls one).
- The Home page's Store tab: its lists still get Home's theme (a check script found all three Store lists' content
  on game_theme.tres; Godot does not pass a theme down through the list's mover by itself, so the list hands it on).

## Decisions taken on the way (tell me if you want them otherwise)

- **No bar on the two maps** (Campaign trail, Expedition board); they had none before either. Every other list has
  the thin fading bar, the Forge too (it had none: "no bar over the tiles"; the new one is 3 units and only shows while
  it moves).
- **The maps' pull past their ends** is at most 6 % of the screen (about 48 units), the same limit as the stretch.
- **The text stays sharp**: the list snaps its place to the nearest screen pixel on every frame (the standard says "at
  rest"; on every frame is how Android scrolls, and it avoids shimmering text at slow speeds). Pixel snapping of the
  menus themselves stays ON (phase 0 decides that on the phone); the list moves its content under a Node2D, whose
  place is not rounded to whole units, as the standard's fallback says.
- **A remembered place** is kept for the session only (not in the save).
- **The Season track** opens at "you are here" as before; after a claim it now stays where you were (it used to jump
  back to "you are here" after every claim).
- **The Heroes page** keeps one place per page it was opened on (Hero, Base, Drone ...): its tabs share one scroll.
- **The fight's end screen and card list** use the new list too (they relied on the deleted tap_fix for their drag);
  nothing in the fight itself changed.

## Not checked

- **Nothing on the phone.** Every number here is the PC. TAU (0.32 s) has not been compared with One UI Settings side
  by side; that is the phone test of this phase.
- The Heroes page did not scroll with the test save (the page fits the window), so "a drag from a card scrolls the
  Heroes page" was checked on the Store only (and by smoke on the page logic). The sideways hand-over between a
  sideways list and the tabs was not driven by the probe: the twelve-hero roster is a grid now, so no page in the game
  has a sideways list today (the old roster row is converted but unused).
- The Campaign pieces: the main thread does less than half the work while the trail scrolls, but the GPU gets more
  draw calls (300 against 135 on this PC: a piece is a whole planet, drawn even where it is off the screen), and a far
  JUMP (not a scroll) that brings two new planets on at once costs one slower frame (30 ms here, 23 ms before). Both
  are for the phone (motion_meter): if they show, the pieces can be cut smaller (per 800 u, the standard's other
  choice).
- The Expedition board's follow was seen in code and pictures, not in a hop played by the probe.
- Long check (modes_check.gd, every way into a fight, the Expedition on its real board included): MODES OK, 78 of 78. Smoke: SMOKE OK.

## What must be felt on the phone

1. Fling the Store, Quests and Settings next to One UI Settings: the same length of glide and the same slowing down?
   (If ours glides too far or too short, TAU is the one number to change, between 0.26 and 0.40.)
2. Tap a fast-gliding Store list on a tile: it must stop and buy NOTHING. Tap a list that is barely moving: the tap
   should go through.
3. Start a scroll on a card or a button anywhere: no dent, no click, nothing pressed.
4. Pull past the top and the bottom of a list: the stretch (never more than a little), then the spring back; the
   Campaign trail and the Expedition board pull a little and spring back.
5. Open a drawer with a long list, scroll it down, then pull down: the list goes to its top, then the drawer follows
   your finger down (and closes past a third).
6. Text and icons while a list moves slowly: sharp, no shimmer; at rest: as sharp as before.
7. The Campaign trail flung from planet to planet: smooth at 120 Hz (it was the heaviest list to draw).
8. Leave the Store on its Offers tab half-way down, go Home, come back: it is where you left it.

## Fixed after review (2026-12-03, code review of phase 3)

Seven findings, all real, all fixed (kinetic_scroll.gd, quests.gd, research_page.gd, gear.gd, store.gd,
hero_cards.gd, sheet_drag.gd, stage_map.gd). Measured on this PC (480 x 960 window, save_rich).

1. **A page opened at a place that belonged to another tab.** Quests, Research and Heroes kept ONE place for the whole
   page, so Trophies scrolled to 1800 then a hero's "Quests n/10" chip opened Career > Heroes 1800 down. Now the
   place is kept per tab and sub-tab: `quests/<tab>` (Career and Collection per sub-tab), `research/<group>`,
   `heroes/<page>`, `store/<tab>/<section>`. A tab change gives the list the new tab's key WITHOUT moving it
   (KineticScroll.rekey: the old key keeps where it was, the pager's re-base has already placed the page). A page
   opened by a link (quests_tab / quests_sub / quests_hero / book_cat, gear_page / gear_hero, store_tab / offers_tab /
   shop_tab / supply_tab) opens at the top of what was asked for. Research has no link: it opens on the running or
   suggested group, where THAT group was left.
2. **A waiting place could snap the list under the finger, and a stale one was stored.** A touch on the list now
   clears a waiting place (remember / keep_across_refill), and so does a drag when it claims; a re-layout during a
   drag, a fling or a glide no longer applies one at all. A rest or a page exit now stores where the list IS (a
   waiting place only while the list is hidden, i.e. its content may not be laid out yet).
3. **Entrances shifted a scrolled list for good.** The anchor-row rule compared a row's live place, which
   UIKit.reveal / slide_in / swap_in move by hand for a moment. Rows are now compared by where the last sort put them
   (a row not yet placed is never the anchor). Check: a list scrolled to 1000, reveal, a re-sort mid-rise: before it
   moved by the rise, now it stays at 1000.00.
4. **The card book's memory.** The open kind's place is now stored when the sheet closes (and at every rest), and the
   kind it opens on comes back where it was (the list's own remember, the same as the other pages). Check: Rook's
   book scrolled to 200, closed, reopened: 200.
5. **A flick back out of a stretch stretched the far edge.** Let go inside a stretch with a flick toward the content,
   the stretch now springs home from rest and the flick glides the list; and the edge spring can never paint past 0
   to the other side (its only overshoot case). Unit check: pulled 200 u past the top, released at 1500 u/s: the far
   edge never stretches and the list glides (over 300 u).
6. **The Campaign page at rest redrew whole planets.** The trail is now a piece per STAGE (its deck and the path up
   from it; banners and notes stay per planet, same stacking order), so at rest only the next stage and the path into
   it redraw, and only the stages near the screen are drawn at all. New tools/dev/trail_rest_probe.gd (3 runs each,
   phase-3 trail -> now): at rest, main thread mean 5.1 -> 3.2 ms (worst 6.3 -> 4.2), draw calls 551 -> 519; the open
   (frames 2-20) worst main thread 13.3 -> 10.0 ms. motion_probe's trail drag + glide: draw calls 531 -> 374 (PASS).
   Pictures of the trail at its opening place and scrolled 1500 / 4000 / 6000 u: identical, pixel for pixel. (The
   one-canvas trail from before phase 3 cannot run any more: it used the deleted smooth_scroll; not compared.)
7. **A list inside a drawer lost the pull down to the drawer.** Before taking a pull down, the drawer now looks once
   per press for a vertical list inside its body under the finger that is scrolled down; then the touch is that
   list's (Star Chart "All bonuses", Home's stage intel).

Checks: tools/dev/scroll_memory_check.gd (new, real pages in a window): a link opens at the top, a plain open comes
back, a tab change keeps the place under the new key, the card book on close / reopen, the entrance re-sort: SCROLL
MEMORY OK. Unit checks in smoke (motion_unit.gd: drag vs a waiting place, rekey, the flick out of a stretch): SMOKE OK.
motion_probe scroll rows: all PASS. Long check: MODES OK, 78 of 78. Pictures: captures_review/p3fix_before and
p3fix_after (Campaign, Quests, Research, Heroes, Heroes > Base, Store, Store > Offers, the card book; at the top and
scrolled 600 u) and p3fix_before2 / p3fix_after2 (the trail): the same, the only differing pixels are the pointing
hand's and a breathing glow's animation.
Not checked: the phone (the at-rest and open numbers above are the PC proxy); finding 7 was read in code and smoke,
not driven with a real nested list by the probe; the "same place per tab" behaviour has not been felt by hand.
