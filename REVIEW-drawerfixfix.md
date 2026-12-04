# First-time guide: fixes after review (drawerfixfix, 2026-12-03)

Three findings on the new guide box (hints.gd), all real, all fixed. Pictures: `captures_review/drawerfixfix/`
(before_* and after_*, 480x1040; after_*_960 at 480x960).

## 1. Two gold buttons on one screen
**Was:** the guide's NEXT / GOT IT was gold, so the Hero page showed GOT IT and ASCEND both gold. On the Forge the
text "The gold button makes..." then seemed to mean the guide's own button (the Forge button was grey).
**Now:** the guide's button is the house second button (dark, cyan rim, title font), still 44 px tall and next
to the pointer. The page's main button stays the one gold button. The two Forge lines now say "The bottom
button makes...", which is true whether it is gold or grey. (`after_hero_guide.png`, `after_forge_guide4.png`)

## 2. Box over the elements panel's tabs
**Was:** step 1 ringed the whole six-row list; with no room below, the box went above it, over the
"This planet / All elements" tabs and the "+20% / -10%" line the step explains, and blocked the tabs.
**Now:** step 1 points at the "+20% / -10%" line itself; the box sits below it, the tabs stay clear and
tappable. As a safety net for any page: a target taller than 40% of the screen is pointed at by its top 90 px.
(`after_elements_guide1.png`, `after_elements_guide1_960.png`)

## 3. Pointer over the Forge's have / need numbers
**Was:** a wide, short target was always tapped at its right end, where the Forge's "9/5" and "2/2" are.
**Now:** no guessing from the size. The middle by default; a step can say "tip": "left" or "right". Forge
"What you need" taps the row's left end ("Rook's weapon Lv.11"), so the numbers stay readable.
(`after_forge_guide2.png`, `after_forge_guide2_960.png`)

## Checks
- New smoke checks: a page's gold button plus the guide = one gold button; on a tall target the box stays below
  its top; the Forge "What you need" step taps the row's left end.
- Smoke: SMOKE OK. Modes check: MODES OK, 78 of 78 (own save folder).
- No new tweens (motion lint in smoke passed).

## Not checked
- On a real phone. The pointer's motion watched moving (still pictures only).
- On the Forge "What you need" step the resting pointer now partly covers the line above the row
  ("3 of the same part...") while it shows; the numbers it explains are clear.
