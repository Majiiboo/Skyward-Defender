# REVIEW-menudec: Rudy's menu decisions of 2026-12-03

Four things Rudy decided, built and checked in pictures. Pictures: `captures_review/menudec/` (480 x 1040
unless the name says otherwise; that folder is not in git).

## 1. "Energy" is now "Laser" (Rook, Orbit)
- The player sees **Laser** wherever the element is named: element chips, the Elements chart, the Home
  "weak to" line, trials ("Laser Trial"), sheets that print an element name, the shot words on the
  Weapons screen ("Laser bolts", "Laser beam"). Short tag NRG -> LSR.
- Code ids stay `ion` (and the icon file `el_energy`), so every save keeps working.
- The fuel counter is not touched: it is "Fuel" (Energy.WORD), a different thing.
- Picture: `elements_before_after.png` (left before, right after).

## 2. Every essence is "<Element> Essence"
- Laser Essence, Electric Essence, Ice Essence, Void Essence, Dark Essence, Fire Essence
  (were Energy Spark, Arc Charge, Frost Core, Void Fragment, Dark Ember, Solar Flare).
- Material ids unchanged (`ess_ion` ...). Blaze's Specialty weapon keeps the name **Solar Flare**.
- The Elements chart said "Arc Charge (essence)"; with the new names that read "Electric Essence (essence)",
  so the "(essence)" was dropped there.
- Two smoke checks that spelled the old names were updated.

## 3. Store: a ready FREE is the gold button (mock-up B, now the real behaviour)
- Store tab: a ready free pod open is the page's one gold button; today's gift square above it becomes the
  dark square with a gold edge and gold number; a waiting 30-day prize keeps its dark look with gold words.
  When no free pod open is ready, today's gift takes the gold again (as before).
- Offers tab: the first ready FREE pill (Daily Pack, else Daily Spin; Weekly Pack, Monthly Pack on their own
  tabs) is gold; any other ready FREE is a dark pill with gold words. No mint buttons left on these pages.
- Pictures: `store_before_after.png` (store tab before/after, offers before/after),
  `after_store_used.png` (pod already opened: the gift is gold; Daily Pack taken: the Spin is gold),
  `after_store_weekly.png`.

## 4. Home: the hero stands in the sky over PLAY
- (REMOVED 2026-12-03, Rudy did not like it: REVIEW-homeafk.md) New `home_pose.gd` (HomePose): the hero on duty's showcase pose (his tier's, or his worn look's, exactly
  as the Heroes page picks it: PilotRig.pose_path) stands between the stage block and PLAY, his soles just
  above the PLAY ring, on a soft pool of his element colour with a shadow and a thin lit rim. It sits behind
  every button.
- The tiny flying soldier (and his bolts) is not drawn while the pose shows; the far-off bugs still drift.
- It follows the hero and look: when Home shows again after the Heroes page it re-reads the save.
- Sizes itself to the room there is each frame (at most 330 tall); it keeps clear of the side column; if
  there is less than 170 px of room it hides and the flying soldier comes back.
  - 480 x 1040: full size. 480 x 960: a little smaller, clear of the "NEXT" line and of PLAY.
    480 x 800: hidden, the soldier flies as before.
- Motion: one gentle settle when a pose appears or changes (fade FADE_SLOW + a 14 px drop with SETTLE,
  both Motion springs). Nothing loops, so the menu still parks. No new tweens; the lint ratchet is unchanged
  (smoke checks it).
- Pictures: `home_before_after.png` (before; after at 1040; 960; 800), `after_home_heroes.png` (Rook,
  Tundra, Rook 5 stars = t3 pose, Rook in Neon Runner).

## Checks
- Smoke: SMOKE OK. Modes check: MODES OK 78 of 78 (own save folder).

## Not checked
- A real phone (sizes, the pool's glow on an OLED screen, frame time with the pose drawn).
- The settle seen moving (pictures are taken after it ends); reduced motion.
- A hero with no pose (every hero has one today, so the "no pose -> soldier stays" branch only ran on the
  800-tall screen).
- The Elite tint over Home with the pose (the pose sits above the tint, so it is not purpled).
- Store pages other than Store and Offers (the Event tab has no FREE claims of this kind).
- Text inside Luna's pictures (none says Energy as far as seen).
