# Motion, phase 2: press, tabs, pop-ups, toasts, numbers (2026-12-03)

MOTION-STANDARD.md is the plan; this round built its phase 2 on top of phase 1's motion engine. This time you
WILL see and feel a difference: every button, every tab strip, the pop-ups, the toasts and the rolling numbers
now move on the same springs.

## What changed, in plain English

1. **The press (every button in the menus).** A button now sinks a little under your thumb and springs back with
   one soft bounce, the same felt depth on every size (a small tile sinks to 95 %, a full-width gold button to
   98 %). Before, every button shrank by the same 5 %, which looked like a lot on wide buttons.
   - Inside a list it waits 90 ms before it sinks (like Android does), so a scroll that starts on a card never
     dents it. A quick tap still shows a whole press (held at least 70 ms).
   - If your thumb turns the tap into a scroll, the button comes back and does nothing: no click sound.
   - The click sound now plays when you LIFT (the tap is confirmed), not when you touch down.
   - A greyed-out button tapped gives a small "no" dip and the soft "no" sound.
   - Buttons no longer swap to a different "pressed" picture for one frame (that was a hard cut, and on a phone the
     "hover" look could stick after a tap). The press is only the sink and a slight darkening.
   - The old MenuAnim (it only reached Home's buttons, with a different feel) is deleted. Every menu button in the
     game now gets the same press automatically, the fight's own buttons excepted (the fight keeps its feel).
2. **Tabs (Heroes, Store, Quests, Settings).** The tab strip is laid out once; the lit pill glides along it.
   The pages under it now sit side by side and SLIDE (a one-page slide even when you jump two tabs: the far page is
   brought next to the current one first). New:
   - **you can swipe sideways between tabs** on those four pages (the pill follows your finger; a quick flick goes
     one tab on);
   - **a tab page is kept**: switching back does not rebuild it, replay its entrance or lose where you had scrolled
     (on Store and Settings each tab remembers its own scroll). If something changed while it was away (you bought
     something on another tab), it is quietly refreshed when you come back, without an entrance.
   - Every tab name is now always written next to its icon on the Heroes strip (it fits; before, only the open tab
     showed its name and the open tab WIDENED, which re-laid the strip out every frame). On a strip too narrow for
     that, the closed tabs show their icon and the open one its name, crossing over.
   - The smaller sub-tab pills (Base, Drone, Research, Star Chart, Forge, Store sections, Quests sub-tabs, card book)
     use the same strip; their pill glides. The pages under THOSE still rebuild on a tap (phase 5 keeps them).
3. **Pop-ups (UIKit.dialog).** One centred card over a dim: opens from 92 % with a soft settle, closes to 96 % and
   fades (quicker out than in). The size is read after the card is laid out, so it can never grow from a corner.
   Uses: the "are you sure?" question (UIKit.confirm, the big crystal spends in the Store: now a centred card, it was
   a drawer) and Home's top-corner drop-down (unfolds from the button's corner; a second tap closes it from where it
   is). Back and a tap outside close them.
4. **Toasts.** A toast rises 16 u and fades in; when a new one comes, the old one is pushed up and out while the new
   one comes in (before: the old one vanished in one frame).
5. **Numbers and bars.** Counters (count_up), bars (glide_bar) and the "this changed" pulse now run on the VALUE and
   POP springs: a second change while one is still rolling keeps rolling to the newest number instead of starting
   over. **The Store wallet rolls** to its new total after a buy (it was rebuilt and swelled), the coin or crystal
   row that changed gives one pulse.
6. **Haptics are wired but silent.** Every place the standard wants a tick (tap, tab settles, "no", buy ...) calls
   Haptic.* (new haptic.gd). They do nothing yet, on purpose: the standard keeps menu vibration off until the
   phone's own crisp system ticks can be played (phase 7, needs the Android bridge). The two old raw buzzes
   (purchase, pod; Settings > Vibration test) go through Haptic now and are unchanged.
7. **Two speed fixes found on the way** (the probe showed them):
   - when a motion came to rest, the motion engine searched the WHOLE scene for "SubViewport"s (2-3 ms on this PC,
     about 8 ms on the phone: a dropped frame at the end of every motion). It now keeps a count instead.
   - Home's 2-second "power / red dots" refresh costs 1.5-3.7 ms (a dropped frame every 2 s on the phone). It now
     skips its turn while something is moving (the next turn catches up).
8. **Answer on the very next picture.** A spring started by a touch now takes its first step in the same frame
   (latency 1 frame, the standard's target); before this round a tap answered one frame later (latency 2).

## Before and after (this PC, Balanced, 60 Hz; motion_probe.gd, the judged warm round)

"Work" = the main thread's worst frame DURING the motion (the PC budget is 1.5 ms). Latency = pictures from the touch
to the first one that moved (target 1).

How it is measured now: Home and the Heroes / Store pages run per-frame loops that are not motions (the far-off
battle, the PLAY reactor, the pods, the hero's idle bob, the wallpaper, Home's 2-second refresh): 0.5-2 ms of this
PC every frame whether anything moves or not. Those are phase 8's job (they will park). So the judged rows pause
them for the frames watched and measure the motion itself; the probe prints both (MP_LOOPS=1 = with the loops).

| What | Before (phase 1, loops on) | After: the motion itself | After, loops on | Verdict |
|---|---|---|---|---|
| Button press: latency / worst work | 1 / 3.9-6.8 ms | 1 / 0.2-0.4 ms | 1 / 2.0 ms | PASS |
| Press released after sliding off | 1 / 3.9 ms | 1 / 0.2-0.3 ms | 1 / 2.2 ms | PASS |
| Heroes > Base (warm) | 1 / 2.5 ms (instant swap) | 1 (0 = still settling) / 0.8-1.0 ms | 2.5 ms | PASS |
| Heroes > Drone | 1 / 2.1 ms | 1 / 0.7-0.8 ms | 2.3 ms | PASS |
| Heroes > Hero | NONE SEEN / 5.5 ms | 1 / 0.7 ms | 2.7 ms | PASS |
| Store > Offers | 1 / 4.5 ms | 1 / 0.4-0.5 ms | 1.2 ms | PASS |
| Store > Event | 1 / 1.5 ms | 1 / 0.5-0.6 ms | 1.1 ms | PASS |
| Store > Store | 1 / 1.4 ms | 1 / 0.4-0.6 ms | 2.7 ms | PASS |
| Settings > each of 4 tabs (new rows) | (not measured) | 1 / 0.4-0.6 ms | 0.8-1.0 ms | PASS (also with loops) |
| Menu drop-down open | 1 / 3.5 ms | 1 / 0.3-0.4 ms (build 1.0 ms) | 2.3 ms | PASS |
| Menu drop-down close | 1 / 3.6 ms (it just vanished) | 1 / 0.3-0.6 ms | 2.2 ms | PASS |
| Toast in | 1 / 3.6 ms | 1 / 0.1-0.2 ms (build 0.5 ms) | 2.3 ms | PASS |
| Idle frame, loops paused: Home / Heroes / Store / Settings | | 0.1 / 0.1 / 0.2 / 0.1 ms | 1.8-2.0 / 1.1 / 0.7 / 0.5 ms | |

- The FIRST visit of a tab (cold round, not judged) builds its page in the tap's frame: 3-11 ms on this PC
  (Heroes > Base 10.7 ms, its first build). The slide starts on the next picture anyway; on the phone that build is
  one or two missed frames before anything moves. Phase 5 builds pages in slices in the background.
- The Forge "tab" opens its own page (84-114 ms): a page change, phase 6. The probe now files it under "page".
- Unchanged families (bottom bar, sheets, fling, reward, page change, parked Home) still FAIL as in phase 1: they
  are phases 3-8. Parked Settings and Research still draw nothing (PASS); the fight is unchanged (cap 60, 60 drawn).
- The "lint ratchet" (old-style animations left in menu code) went down: create_tween 142 -> 128, bouncy
  TRANS_BACK 33 -> 28, set_trans 142 -> 129, timed tween_property 194 -> 176, scroll_vertical jumps 12 -> 11.

## Pictures (captures_review/, not in git)

tools/dev/tab_capture.gd (new) taps every tab of Heroes, Store, Quests, Settings, Research, Star Chart and the Forge
with real touches, swipes the pages, and saves a strip of pictures per tap (before, then 1, 2, 4, 7, 11, 30 frames
after). I looked at them: pages slide in from the side the tab lies on, the pill travels between tabs, a two-tab
jump slides one page wide, a swipe follows the finger and settles, rebuilt sub-tab rows glide their pill from the
old tab. The same script on the phase-1 build (before) shows the old instant swap with a widening pill and a fade.
TC_ONLY=dialog pictures the drop-down, the confirm card, the toast push and the press.
Found and fixed by looking: the tab names were cut to nothing at first (a clipped label in a row), and the pill
was missing on the very first picture; in a confirm card fading in, its words and buttons did not draw at all (see
"Decisions").

## Decisions taken on the way (tell me if you want them otherwise)

- **The first picture after a touch moves.** The standard's "a new spring waits one frame" rule now applies to
  springs started by building something, not to springs started by a finger (otherwise a tap could never answer on
  the next picture, the standard's own target).
- **No "one picture" fades yet.** The standard fades a pop-up as one picture (canvas-group mode). On this PC (GL
  Compatibility) a card in that mode drew only its box: the words and buttons were invisible until the fade ended.
  Motion.group_fade is a plain fade for now (GROUP_MODE = false); half-way through, a little of the card shows
  through its buttons. Phase 0 spike (b) on the phone, or the fallback (a real CanvasGroup node), decides.
- **Quests' and Heroes' whole page still scrolls as one** (the tabs scroll away with it), so after sliding to a
  SHORTER tab the page keeps the taller height until your next touch (some empty room at the bottom). Changing the
  height during the slide re-laid the whole page out mid-slide (a dropped frame).
- **The confirm question is a centred card, not a drawer** (the standard lists confirm under the dialog family).
- **All tab names shown on the Heroes strip** (Hero, Base, Drone, Forge each with its icon; they fit).
- The disabled-button "no" also plays the existing soft "locked" sound.

## Not checked

- **Nothing on the phone.** Every number above is the PC.
- The probe's "motion itself" rows pause the pages' own loops; with them running the same rows read 1-2.7 ms on this
  PC, i.e. over budget, until phase 8 parks those loops.
- The swipe between tabs was only driven by the picture script (a mouse-emulated finger), not by a real thumb.
- The four pages that keep their tabs were checked by smoke, the long check and pictures; the other pages with
  sub-tabs only by pictures and smoke.
- Long check (modes_check.gd, every way into a fight): MODES OK, 78 of 78 (run on the second commit; the plain-fade
  change and the picture script came after it, smoke OK after them). Smoke: SMOKE OK.

## What must be felt on the phone

1. Tap tabs quickly twice in a row (Store, Heroes): the pages should change their mind mid-slide, never stop and
   restart, never flash.
2. Start a scroll ON a card in the Store or Quests: the card must not dent and must not buy or claim anything.
3. Swipe sideways on Store, Quests, Settings and Heroes: the pages follow the thumb; a flick goes one tab; the hero
   roster row (a sideways list) and sliders must still get their own sideways drags.
4. The press on big and small buttons: one soft bounce, never rubbery; is 90 ms in lists too slow to feel the press?
5. Buy something in the Store: the wallet rolls; buy again mid-roll: it keeps rolling.
6. The "Buy ...?" question for a big crystal spend (100+): the centred card, then Back.
