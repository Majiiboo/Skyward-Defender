# Drawer fix and first-time guide overhaul (drawerfix, 2026-12-03)

From Rudy's notes on dev464 (S25 Ultra).

## 1. The "choose a building" drawer closed by itself

**What he saw:** Heroes > Base > Loadout: tap pod 1, 2 or 3 and the drawer flashes and goes. Hold it and it
stays only until the finger lifts.

**The real cause (phone only):** on a phone one touch arrives twice: first as the mouse press Godot makes from it,
then as the screen touch itself. Godot 4.7's buttons answer both. The Base pods open their drawer on the PRESS
(the first event), so the drawer and its dim were already on screen when the second event, the touch itself,
arrived. The dim (a full-screen button) caught that touch, and its lift counted as "a tap outside", so the
drawer closed. A PC mouse sends only the first event, which is why no PC test ever saw it.

**The fix, in the house drawer code (sheet_drag.gd, ui_kit.gd sheet_frame), so every drawer gets it:** a drawer
that is built while a finger is down keeps the rest of that touch away from its own dim and buttons until the
finger lifts. Only a tap that starts after it opened can close it. Nothing else changes (drag to close, Back,
tap outside all work as before).

**Reproduced and checked:**
- New probe `tools/dev/sheet_tap_probe.gd` taps a real Base pod the way the phone does. Before: drawer there
  while the finger is down, gone after the lift (both tap and hold). After: it stays.
- Pictures: `captures_review/drawerfix/before_base_pod_tap.png` (no drawer after the tap) and
  `after_base_pod_tap.png` (the drawer is open).
- New smoke check: a drawer opened by a tap survives that tap's lift, a held one stays when the finger lifts,
  and a NEW tap outside still closes it. Proven to fail without the fix.

**Every drawer checked (by how it opens):**
- Opened ON PRESS or by a long press, so they had the bug and are now fixed: the Base pods (Loadout), and the
  Loadout button's long press on the Hero page ("Loadout 1/2/3" sheet).
- Opened when the finger lifts, so they never had it: Base Change / Details / Buildings cards / Themes / Core,
  the Drone tab drawers, the weapon drawer and its sheets, the Store pod sheet and other Store sheets, Home
  sheets (fuel, Welcome back, pods, elements), the Expedition map and station (taps count on the lift), the
  Campaign trail, the Lab, the Forge (its slot press opens no drawer), the "where do I get this" sheets.

## 2. First-time guides (hints.gd)

**Before:** the box was a full-width card stuck to the top or bottom of the screen, far from the hand; its
"GOT IT" was small text; on the elements panel the box sat over the panel until he tapped outside.
(`before_hero_guide.png`, `before_forge_guide4.png`, `before_elements_guide2.png`)

**Now:**
- The box sits right beside the control it is about, on the side with more room, with a small tail pointing at
  it. It stays on screen on 480x960 and 480x1040, clear of the status bar and the gesture strip.
- One big gold button (NEXT, or GOT IT on the last step), 44 px tall, right next to the pointer.
- It moves on by its button, by a tap on the box, or by a tap on the ringed control itself (that tap still does
  what the control does, for example opens the elements panel).
- A drawer opened over the page hides the guide in the same frame (it used to cover it for up to 0.15 s) and it
  comes back when the drawer closes.
- The pointer presses gently onto the control, a gold ripple spreads where it lands, then it lifts and rests.
  It runs as a Motion ambient loop, so it parks when nobody touches the screen (MOTION-STANDARD 3.8).
- Luna's new pointer drops in with no code change: the code loads `icons/tutorial_pointer.png` (and
  `tutorial_pointer_tap.png` while it presses) when they exist, else the current hand. The fingertip is found
  in the picture itself (its lowest solid point), so her pointer lands on the control whatever its shape.
  Best if she paints it pointing DOWN.
- Pictures (`captures_review/drawerfix/after_*.png`): hero element guide (1040 and 960), Forge steps 1, 2, 4
  (1040 and 960), elements panel steps 1 and 3.
- New smoke check: the box is beside the control (never on it), on screen, has its tail and a finger-sized
  button near the pointer; a sheet hides it at once; a tap on the control ends it and the control still answers.

## Checks
- Smoke: SMOKE OK. Modes check: MODES OK, 78 of 78 (own save folder).
- Motion lint ratchet: no new tweens (hints.gd uses Motion only).

## Not checked
- On a real phone (the fix is proven with the phone's event order sent by hand, not on the S25 itself).
- The guide's pointer motion was seen only in still pictures, not watched moving.
- Luna's new pointer pictures do not exist yet; only the fallback (her old hand) was seen.
- The leak warnings at the end of smoke (2 to 6 objects) were there before this change too.

## Fixed after review (drawerfixfix)
- The guide's button is no longer gold: it is the house second button (dark, cyan rim), so a page keeps ONE gold
  button. The Forge lines say "The bottom button makes..." instead of "The gold button".
- The elements guide's first step points at the "+20% / -10%" line, not the whole list, so its box no longer
  covers the sheet's tabs. Any very tall target is pointed at by its top band.
- The pointer no longer jumps to the right end of wide rows; a step names its tap point. The Forge "What you
  need" step taps the row's left end, so the have / need numbers stay readable.
- Details and pictures: REVIEW-drawerfixfix.md, captures_review/drawerfixfix/.
