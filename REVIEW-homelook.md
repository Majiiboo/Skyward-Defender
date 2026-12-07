# REVIEW: Home look (7 Dec phone notes, Home items 1, 2, 9, 15, 16)

Built from SETTLED-2026-12-07.md ("Home") and PHONE-NOTES-2026-12-07.md. Quick check: SMOKE OK (with a new HOMELOOK
block). Looked at on the PC in a 480 x 960 window (pictures in captures_review/homelook/). Not seen on a phone.

## 1. The planet at the top of Home
- Before: Home had no planet at the top (the dark crescent only shows in Campaign fights); the top was stars and clouds.
- Now: the current stage's planet hangs at the top centre as a quarter disc, cut by the top edge of the screen, about
  half of Luna's brightness, with a soft haze in the planet's own colour on its rim. The top bar and the stage block sit
  over it; the Home fight's bugs are always brighter (the picture is capped darker than the fight's shade). When the
  stage moves to another planet the old planet fades into the new one.
- No new art: cut from Luna's Expedition planet paintings (the same six the fight crescent uses: Hive 7, Scrap 5,
  Magma 2, Crystal 4, Plasma 10, Sentinel 12) by tools/cut_planet_crowns.gd (`CROWNS=home`) into
  skies/crown_home_<planet>.webp, two pixels a screen pixel so it stays sharp on a phone.
- Code: afk_wallpaper.gd draw_home_planet, backdrop.gd crown_home / draw_home_planet (HOME_R, HOME_SHOW, HOME_HAZE).
- The planet along the bottom (the ground you defend) stays as it was.
- To tune: HOME_R (size), HOME_SHOW (0.6 = a quarter shows), HOME_DARK / HOME_LUMA_MAX (brightness), HOME_HAZE_A
  (rim haze) in the cutter; re-run it and `--import`. Scrap's painting is very dark, so on Scrap worlds mostly the rim
  haze shows.

## 2. The floating rocks
- Before: a rock every 4-7 s, drawn in code as a dark-blue shape with a faint cyan outline (what Rudy saw).
- Now: gone. Luna's painted floaters (eight a planet) are the only drifting pieces.

## 9. The Home pod
- Before: the pod button bobbed up and down (about 2-3 px on the phone).
- Now: it stands still. The Patrol drone keeps its float. (hub.gd _prop_button sets `still` for the pod.)

## 16. The Recruit beacon
- Before: its glow followed only the luck counter; holding beacons changed nothing but the count badge.
- Now: while any beacon is held (any kind, 1 or 10, same glow) it pulses brighter: a soft aura behind it, a bigger and
  brighter dome light, a swelling ground ring and soft rings rising off the dome. The luck hum still adds on top near
  the lucky open; the red dot and the count badge stay. Code glow only; Luna's picture is not changed.

## 15. What's New as a timeline
- Before: one sheet with this build's eight lines.
- Now: this build's card on top, open, with a NEW chip (still WhatsNew.NOTES, eight lines at most). Under it "Earlier
  builds": one row a build ("dev472 · Three days of building"), a tap opens its lines (built only then), a second tap
  folds it. Each line has a small picture for its kind: hero (helmet), world (planet), fix (wrench), balance (arrows).
  At most four lines a build, then "and N more".
- The history comes from README-RUDY.md: tools/make_whats_new.gd reads its "## devNN:" blocks from dev442 on, sorts
  them, leaves out developer lines (REVIEW- files, script names, checks, "not seen") and writes whats_new_history.gd.
  **Run it at every push, after the README block is written** (the quick check fails when a README block is missing
  from the history). It is not yet a step of tools/dev/bump_build.sh (not my file; worth adding).
- Today's history: dev442, 445, 449, 457-462, 472. The test builds dev473-479 have no README block: they are this
  build's card.
- A store build (BuildInfo store / REAL_PURCHASES) shows only this build's notes.
- The lines are picked by the tool from the README's wording, so a few read plainly or carry only a head (for example
  "The fight does less work a frame"). Better README heads give better lines.

## Not checked
- On a phone (planet brightness on an OLED screen, the beacon pulse, sharpness of the planet).
- The planet cross-fade was not captured (the code path is the same one the world fade uses).
- Tablet / very wide screens: the planet scales with the width; not looked at.
- Battery saver / "Remove animations": the planet is still art and draws there too; the beacon then shows its brighter
  still glow without the pulse (by reading the code, not seen).

## Art slots
None: everything uses existing pictures.

## Review (7 Dec, second pair of eyes)
Checked: the whole diff against SETTLED "Home" (planet, rocks, pod still, Recruit glow, What's New timeline), null paths
(missing crown picture, empty world, a stage change on the same planet), old saves (nothing new is saved), Back paths
(none changed), the rules (no fight-screen text, one gold button on the sheet, Luna's art not redrawn, cards not flat).
Looked at Home on stages 3, 20 and 26 and at the What's New sheet closed, opened and scrolled
(captures_review/rv_homelook/). Quick check: SMOKE OK.
Fixed:
- Build titles ran out of their row ("The big code sweep, Luna's new bar ic..."): the tool now cuts a title over 38
  letters at a comma or an "and" ("The big code sweep", "The balance pass (round 2)"); history re-generated.
- A line's kind matched the start of any word, so "looked at" counted as a hero Look: hero words now match whole
  words or plurals only ("fixed" still counts as a fix).
- On a wide screen (a tablet) the planet grew with the width without a limit: capped at 1.2x (Backdrop.HOME_K_MAX).
Still open:
- On Scrap worlds the planet is nearly black: mostly its rim haze shows (a dark ring). Fits "not too bright"; Rudy to
  judge on the phone.
- dev459 / dev461 lines are review-round talk ("Every page was captured and looked at"): the history shows only in
  test builds, so left as the README says it.
- Not seen on a phone; the cross-fade on a planet change still not captured; make_whats_new.gd is not yet a step of
  bump_build.sh.
