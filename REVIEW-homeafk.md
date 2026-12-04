# Home: the far-off fight made clearer, the big pose gone, Blaze with two blasters (2026-12-03)

Rudy's decisions after the mock-ups: no big hero pose on Home; instead make the little fight behind Home
easier to see, with the hero he has on duty and this planet's bugs; Blaze carries two blasters.

## 1. The big pose on Home is gone
- `home_pose.gd` deleted (nothing else used it). hub.gd no longer adds the HomePose layer or hides the flying
  soldier; afk_wallpaper.gd lost its `hide_soldier` switch. Home looks as before the "menudec" merge.
- The rest of that merge stays: Energy shown as Laser, "<Element> Essence" names, the Store's gold FREE.

## 2. The fight behind Home (afk_wallpaper.gd)
**Was it always Rook?** No. With saves where Ember, Blaze, Tundra or Rook is on duty, the flying figure was
already that hero's own fight figure. What made it LOOK like Rook: he was tiny (about 20 px tall), dimmed to
60-76 %, and every hero fired the same thin cyan line (Rook-blue). So all four looked like "a small blue
shooter".

What changed:
- **Bigger**: the whole far fight is drawn 1.47x bigger (FAR_SCALE 0.34 -> 0.5), so the hero is about 30 px
  and the bugs grow with him.
- **Less dimmed**: the shade went from 0.60-0.76 to 0.86-0.98 (still a touch cool, so it stays background).
- **His own shots**, drawn the way the fight draws them (Shots, by weapon class and his element / own style):
  Rook blue pellets, Ember a stream of fire, Blaze flame-claws from his two blasters in turn, Tundra ice
  shells, and so on (a cone or ray look for heroes who have one). On a light layer, as in the fight.
  Each shape fires at its own pace (pellets 0.32 s, claws 0.24 s, stream 0.07 s, big shell 0.85 s).
- **This planet's bugs**: only the stage's planet family flies in (a planet's first stages also send the
  previous family in the real fight; Home shows whose planet it is). Past stage 60 every family mixes, as in
  the fight. The rare slow heavy bug is now the family's own heavy one (it used to fall back to the Hive
  scout on other planets). The Elite switch works as before.
- Bugs are hit where they are drawn (hit circle 0.19 -> 0.28 of their size), so shots visibly land.
- Shots vanish before they reach the stage block, so nothing of the fight crosses the menu text. The hero is
  kept clear of the PLAY ring on short screens (hub tells the wallpaper where PLAY starts).
- The first bugs come in at once (a fight on the first look, not an empty sky).
- **Cheaper**: the fight now runs as an ambient loop (MOTION-STANDARD.md 3.8): full rate while Home is in
  use, then it parks 20 s after the last touch (shots in the air are cleared, the hero and bugs hold still,
  nothing is redrawn). Battery saver / reduced motion: one still frame. The lists of shots, bugs, sparks,
  rocks and shooting stars are thinned in place: no new lists every frame any more.

Pictures (captures_review/homeafk/): `sheet_s5_1040`, `sheet_s5_960`, `sheet_s25_1040`, `sheet_s25_960`
(Rook, Ember, Blaze, Tundra side by side on the Hive planet, stage 5, and the Magma planet, stage 25),
`home_<hero>_s<stage>_<height>.png` each alone, `strip_<hero>_s25.png` (six frames 0.2 s apart: him fighting).

## 3. Blaze carries two blasters (hero_fight.gd)
- `"left_own": true` removed from his SETS entry: his right arm with its blaster is mirrored to the left, like
  Sparks. Both blasters fire in turn (HeroFight State.hand / shot; the battle's `_muzzle_at` asks the gun
  that fired). His Neon Runner look follows (it builds on his normal entry): two blasters there too.
- The flame-claw shots and his flame cones come from the blaster tips now; they looked right in the captures.
- The code for "keeps his own left arm" stays in hero_fight.gd (unused now), in case a later hero needs it.
- Pictures: `blaze_fight_twin.png` and `blaze_fight_twin_neon.png` (big, still and firing),
  `blaze_firing_strip.png` (in a real fight on AUTO: two cones leave the two blasters).

## Checks
- Smoke: SMOKE OK (0 failures). Long check (modes_check.gd): MODES OK, 78 of 78.

## Not checked
- A real phone: the size on a real screen, the frame time on Home, and that it parks after 20 s.
- Every hero on Home (checked: Rook, Ember, Blaze, Tundra; the rest share the same code path).
- The planets 2, 4, 5, 6 on Home (checked Hive and Magma).
- Switching heroes on the Heroes page and coming back (the wallpaper re-reads the hero when Home shows again;
  not captured).
- Blaze's mirrored left arm in his Neon look is partly behind his mane; it reads fine small, not judged big.
  Luna's top-view blaster for him is still the long thin tube (REVIEW-new-heroes-fight.md "What Luna could
  redo" 1): two of them now show, so that redo matters a little more.

## Fixed after review
- Blaze's Flame Fans came from one gun: both cones started at the blaster that had just fired, nudged 11 px
  each way (a leftover from the old gauntlet, where his forearms sat close). With two blasters now about
  60-80 px apart, that put both cones on the left blaster and none on the right. Now (battle.gd, Flame Fans):
  when he holds two guns (HeroFight.wclass() == "twin") one cone leaves each barrel (`_muzzle_at(0)` right,
  `_muzzle_at(1)` left); with one gun the old two-cones-a-hair-apart stays. Same half-angle, same reach.
  The smoke check for "flame cones on the gun that fired" now looks for the per-barrel line.
- Seen in a real fight on AUTO (stage 26, Blaze, normal and Neon Runner looks): one cone on each blaster tip.
  Pictures in captures_review/homeafkfix/: `blaze_fans_zoom.png`, `blaze_fans_zoom_neon.png` (four frames,
  2.5-2.8x), `blaze_fight_f300.png`, `blaze_neon_fight_f300.png` (whole screen).
- Checks: SMOKE OK (0 failures); MODES OK, 78 of 78.
- Not checked: a phone; the cones while he leans hard left or right (only straight and gently aimed seen).
