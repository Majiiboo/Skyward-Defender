# Overnight fixes: menus (2026-12-05)

Six problems were found in how the menus answer a finger. Five are fixed; one is left for a phone measurement.
No new features, no balance numbers changed, nothing on the fight screen.

## Fixed

1. **A quick flick on a list could do nothing, or a list could scroll under a pop-up** (kinetic_scroll.gd, `_ours_now`).
   On a phone the game's idea of "what is under the finger" can be left over from an EARLIER touch. Two cases:
   you tap a bottom-bar tab and at once flick the Store list: the list thought the touch belonged to the bar
   button and ignored the whole flick. Or you scroll a list, open a pop-up, and drag on the pop-up: the list
   under it scrolled and the pop-up's button let go. Now the list ignores a leftover "under the finger" that is
   not where this touch landed, and it also checks whether something is drawn over it there (a pop-up, a guide's
   card). The same fix the page swiper and the sub-tab row got on 4 Dec.

2. **"Remove animations" did not snap after a finger let go** (motion.gd, motion_spring.gd).
   With the phone's Remove animations setting on, menus should jump, not glide. But the swiping pages, the
   drawers, the list stretch at the ends, the map and the research bench still glided and bounced with the
   speed of your finger. Fixed in one place: in that mode every moving part lands at once, whatever speed it
   was given.

3. **With a mouse, a list could scroll with the pointer alone** (kinetic_scroll.gd).
   PC/editor only: after a drawer took a drag, moving the mouse with no button pressed could still scroll the
   list under it. A move with no button down now ends the touch. Players on phones never saw this.

4. **A bottom-bar tap during a pod opening was lost** (hub.gd).
   Your rule: a tap is never lost. While a pod opening was on screen, a tap on the bar did nothing, and you had
   to tap again afterwards. Now the tap is kept and carried out the moment the opening closes (after an "open
   again", when the last one closes).

5. **Each hint and guide left a small dead helper on its page** (hints.gd).
   Every hint or first-time guide hooked a little watcher onto its page and never removed it. Harmless one at a
   time, but long-lived pages (Home, Heroes) piled them up. They are now removed when the hint or guide goes.

## Not fixed (needs your phone)

6. **The first frame of a sub-tab swipe may hitch** (tab_strip.gd, `_sw_snap_take`).
   When you swipe between sub-tabs (Base Loadout/Buildings/Themes/Core, Store sections, Forge, Quests), the game
   takes a picture of the whole screen at that moment so the old page can slide away. On a phone that picture
   may cost tens of milliseconds, right as the pages should start following the finger. It is not measured:
   the PC does it cheaply and the tests run without a screen. The real fixes (keep the old page alive while it
   slides, or picture only that part of the screen) change how pages build their sub-tabs: too big for the
   freeze without a measurement first. Next step: measure a sub-tab swipe on the S25 with the motion meter; if
   it hitches, do the bigger fix then.

## Checked

- Smoke: SMOKE OK, with a new "overnight menus" block that drives a real list: a flick with a hover left on a
  bar button, drags on a pop-up laid over a list (on the old hovered row and away from it), plain mouse moves
  on a list left pressed, a flicked spring with Remove animations on (and off), the queued bar tap, and the
  hint and guide watchers going away. Run against the old list code, the list checks fail (5 of them), so they
  really catch the problems.
- A probe of the real Store, Modes and Quests lists: the new "something drawn over the list" check says free
  everywhere a finger should scroll (no list was wrongly blocked). Store page re-captured: unchanged.

## Not checked

- Nothing on the phone: the stale-hover case is a phone-only behaviour, tested here by feeding the list the
  touch directly. Worth a quick feel on the S25: tap a bar tab and flick the list at once; open a pop-up over a
  list and drag on it.
- Remove animations was tested on the spring itself, not by turning the setting on in the phone.
- The queued bar tap during a pod opening was checked in the code, not by tapping through an opening.
