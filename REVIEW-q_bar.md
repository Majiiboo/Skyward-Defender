# q_bar: names under every bar button, and the "lost taps" of the tap test (10 Dec 2026)

Two small menu items. Nothing in a fight was touched; no number, price, reward or rule changed.

## 1. Every bottom-bar button now shows its name

**Before:** only the open tab showed its name (for example STORE). The other four were pictures with no word.

**Now:** all five show their name. The open one looks exactly as before (bright, Oxanium, on its seat). The other four
are quiet: Inter 600, size 11, the grey "secondary text" colour at 86% strength.

| | Before | Now |
|---|---|---|
| Names showing | 1 of 5 | 5 of 5 |
| Open tab's name | Oxanium 12, bright | the same |
| Other names | none | Inter 600, 11, grey at 86% |
| Icon sizes | 56 x 56 button | the same (nothing moved or shrank) |
| Bar height | the same | the same |
| Touch columns | whole column | the same (hub.gd not touched) |

How it works, in one line: the bar always kept an empty row for the names; the open tab's name faded in there and the
others faded out. The quiet names are written into that same row, and each one shows by exactly as much as its bright
twin has faded out, so on a tap the two swap. Nothing new moves by itself.

- Switch: `NavDock.NAMES_ALL` in nav_dock.gd. Set it to false and the bar is exactly as it was.
- Only nav_dock.gd changed for this (nav_icon.gd and hub.gd were not touched).
- It works on the matte bar (today's bar) and on the old crystal bar.

Pictures (captures_review/q_bar/, not in git): `cmp_store_960.png` and `cmp_heroes_854.png` are before | after of the
bar; `after_modes_864w.png` is the 864-wide screen; `cmp_rm_crystal.png` is Reduce motion (left) and the old crystal
bar (right); the full screens are `before_*` / `after_*`.

Checked: 480 x 854, 480 x 960, 864 x 960, matte bar, crystal bar, Reduce motion on (pictures); smoke has a new block
(five names in order, four quiet and one lit on Home, the lit one moves on a tap, each name fits its column and stands
inside the bar, buttons and icons keep their size).

## 2. The "lost taps" of the tap test: the test was wrong, not the game

The tap test (tools/dev/tap_storm.gd) reported 11 to 16 lost taps of about 243. I ran it on dev486 (commit 533a3ca0)
and on main:

| Run | Lost | Which |
|---|---|---|
| dev486 (533a3ca0) | 16 of 219 | the two Store buttons x 5 slide distances, a Heroes 88 x 88 button x 4, 2 bar taps |
| main (before this work) | 11 of 243 | the two Store buttons x 5 slide distances, 1 bar tap |
| this branch (two full runs) | 0 of 243, 0 of 243 | none; no script error |

So it did not begin after dev486: it was already there on dev486. The "0 lost" in REVIEW-pn_menus.md was measured on
that item's own branch, before the Store's gift card and Home's daily gift box (pn_home) were merged in beside it.

What each "lost" tap really was:

1. **Store button 100 x 74** = a day cell of the Daily gifts card ("Day 4"). It is built to let a tap through to the
   card behind it (the card opens the 30-day drawer). The test was listening on the cell, which never fires by design.
   Under a thumb the card opens. Not a fault.
2. **Store button 448 x 150** = a wide card that has its own price button ("300") sitting over its middle. The test
   tapped the middle, so the price button took the tap, as it does under a thumb. Not a fault.
3. **One bar tap "at its centre"** = Home's new-day gift box (pn_home) appears 1.5 seconds after Home shows. The test
   made its first bar tap in exactly that frame, so the tap closed the box instead of opening Heroes. It shows once a
   day, so it cost one tap a run.
4. **The script error** ("process_frame on a null instance", in store.gd): this one WAS in the game. When a Store link
   scrolls the list to a section (for example "Coin packs") and you leave the Store within about a second, the scroll
   went on asking a page that was no longer on screen. Nothing visible happened, but it was an error in the log.
   Fixed: the scroll stops when the Store is gone (store.gd `_scroll_to_section`, two guards).

Fixes to the test (tools/dev/tap_storm.gd):
- it only taps a button the thumb really lands on (it asks the engine what is under the point first), and prints
  once which buttons it skipped and why ("not a tap target: ...");
- it lets Home's gift box have its turn before the first bar tap;
- a lost tap now says what the button is and what was under the thumb, so the next odd result explains itself.

gesture.gd and tab_pager.gd needed no change.

## Not checked

- Not seen on a phone. Size 11 grey names on a small bright screen outdoors may read faint.
- Home itself with the new names was only captured half-way through its opening fade (a "new hero" pop-up covers Home
  on the test save afterwards); the bar is the same node on every tab, and smoke checks Home's names.
- The swap of the bright and quiet name during a tap was not watched as a movie, only its start and end.
- The long fight check (modes_check) was not run: nothing a fight reads was changed.
- The store.gd error did not show in my own runs before the fix either (it depends on timing); the fix is by reading
  the code.

## Open questions for Rudy

1. Quiet names are CAPITALS in Inter (STORE), the lit one capitals in Oxanium. Fine, or should the quiet ones be
   "Store" style?
2. Strength: 86% grey. Brighter, or dimmer? (`NavDock.NAME_K`)
3. Home's daily gift box appears 1.5 s after Home opens. A player who taps the bar in that very moment closes the box
   instead (it then stays away for the day; the gift is still in the Store). Leave it, or make the box ignore taps for
   its first third of a second? (hub.gd, not part of this job.)
