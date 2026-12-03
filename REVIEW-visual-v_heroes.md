# Visual check: the Heroes pages (night of 2026-12-03, round 3)

What I did: took pictures of every Heroes page on a normal phone (480x960) and a short phone (480x800),
both on their own and inside Home with the bottom bar, looked at each one, fixed what was clearly wrong,
and took the pictures again. Pictures are in `captures_review/v_heroes/` (not in git). A name ending in
`_960` / `_800` is the phone height; `hub_` / `hubw` pictures are inside Home with the bottom bar.

Pages looked at: Heroes page (Rook, Cpt. Frost, Blaze, locked Nyx), LEVEL UP sheet, the sheet at the
level cap (ASCEND), the ascend moment, Looks drawer (Basic, Five-star, Ceremonial, Neon Runner with its
Arcade / Toxic dots, worn and not owned), weapon page, its steps ladder and the Mastery sheet, the
ability sheet, Stats, card book (all seven sub-tabs and one card's sheet), Base tab (Loadout, Buildings,
Themes, Core), Drone tab (all four sub-tabs), Star Chart (two constellations and All bonuses), Research
Lab (three sub-tabs), Elements guide (both tabs), a Loadout sheet.

## Fixed

1. **Short phone: the weapon page had no UPGRADE button.** Inside Home on a 480x800 phone the page did
   not scroll, so the cost row and the gold UPGRADE button sat under the bottom bar where no finger can
   reach them. Now the weapon, its card, the chip slots and the steps scroll, and the cost row and
   UPGRADE stay fixed at the bottom. On a tall phone nothing changes (nothing needs to scroll).
   Before: `hubw_800.png`. After: `hubw_fix_800.png`, `hubw_fix_960.png` (tall phone unchanged).
2. **The weapon card said "every 5th is charged" while the step in use says "every 4th".** Rook's pistol
   card read "Fast bolts that build up; every 5th is charged" right above the Quick charge step
   "Every 4th bolt is charged (IN USE)". The card now reads the live number, so it says every 4th once
   Quick charge is reached (and every 5th before).
   Before: `weapon_960.png`. After: `weapon_fix_960.png`, `weapon_fix_800.png`.
   (`weapon_fix_800.png` is the stand-alone harness view: there the gear scene's own root is taller than
   the window, so the page does not scroll and UPGRADE sits cut off at the bottom edge. It shows fix 2
   only. The game always shows this page inside Home; for fix 1 on the short phone see `hubw_fix_800.png`.)
3. **A locked hero's price ran into his passive.** "Crit rate +5% · 40.0k coins + 20 Cell, 6 Core,
   6 Dark Ember" on one line read as one thing. Now the flavour line, the passive and the price are three
   short lines. Before: `hero_nyx_locked_960.png`. After: `hero_nyx_fix_960.png`, `hero_nyx_fix_800.png`.
4. **Elements guide, All elements tab: "Cpt. Frost" lost its first and last letters** under the small
   face. Long names now use a size smaller and a little more room. Before: `elements_1_960.png`.
   After: `elements_1_fix_960.png`, `elements_1_fix_800.png`.
5. **Stats sheet wording.** "Hull (fortress HP)" is now "Hull" (the base is not called a fortress
   anywhere else), and the base's "Damage taken -0%" (nothing cuts it yet) now reads "100%".
   Before: `stats_960.png`. After: `stats_fix_960.png`.

Also added two capture hooks in gear.gd for pictures only (`_dbg_elements`, `_dbg_loadout`).

## Fixed after review

A second reader checked the fixes above; four of five findings were real.

- **The charged-shot count left out the mastery step.** The card counted only the weapon's step (Quick
  charge). The fight also takes one off for the sidearm mastery step Hair trigger (never below every 2nd).
  The card now counts both, by the fight's own rule, and says "2nd" / "3rd" / "4th" properly (it would
  have printed "3th").
- **The weapon page jumped to the top after every UPGRADE** (and after a chip or mastery step) on a short
  phone, because the page is rebuilt. It now keeps where the player had scrolled to. Checked inside Home at
  480x800: scrolled to the bottom (90 px), rebuilt, still at 90 px with the ladder in view
  (`captures_review/v_heroesf/hubw_rebuilt_scrolled_800.png`).
- **Stats, Base "Damage taken" changed meaning** (100% with nothing built, then "-5%" once something cut
  it). It now always shows the share the base takes: 100%, then 95%.
- **The report's after picture for fix 1** (`weapon_fix_800.png`) is the stand-alone view that does not
  scroll; the note under fix 2 now says so and points to the in-Home picture.
- Not changed: **Elements guide, long planet names on the short phone.** Taken at 480x800 with a save past
  stage 60 (real planet names): the longest lines ("Strong on Sentinel World  Weak on Plasma Storm") end
  about 15 px clear of the hero faces, nothing is pushed wider or cut
  (`captures_review/v_heroesf/elements_1_late_800.png`).

## For Luna

- **Star Chart skies** (`talents/sky_rifle.png`, `sky_dome.png`, probably also `sky_watcher.png` and
  `sky_hive.png`): the cloud fills the picture right to its edges, so on the chart it shows as a bright
  RECTANGLE with straight sides in the middle of black space (`star_0_960.png`, `star_1_960.png`, the
  left and right sides are the worst). The code already fades the outer 7% of the picture; a wider fade
  (I tried 15%) does not hide it. Ask her for the same skies with the cloud fading softly into plain
  black well before every edge (a ragged, natural cloud edge, about a fifth of the picture of pure black
  border on every side), plain black background.

Nothing else looked wrong in her art on these pages.

## Seen, not changed (for Rudy)

- **Short phone, Heroes page inside Home:** the hero row (the round faces) starts under the bottom
  bar; you have to scroll to pick another hero (`hub_heroes_800.png`, scrolled: `hub_heroes_scrolled_800.png`).
  Shrinking the hero would push his side squares (Weapon, Looks, Talents, Stats, Cards, Ability) into the
  panel, so I left it. Worth a look on a real short phone.
- **Drone "Lv.6 ... 2":** with an old save the drone shows Lv.6 on a bar that ends at 2 (the body's star
  cap), with ASCEND offered (`drone_0_960.png`). This is the known "level of the body on duty" work in
  drone_data.gd ("NOT IN USE YET"), not a drawing fault, so I did not touch it.
- **Spelling:** the card book says "Offense" / "Defense"; everywhere else (level sheet, Stats, Research
  Lab, Star Chart) says "Defence". See outside_my_files.
- Viewing a locked hero, the Weapon square still shows the hero on duty's weapon (`hero_nyx_fix_960.png`).
  True (it is the weapon you fly with) but could confuse.
- The "Turrets retired: 13.6k coins back" note from an old save covers the Base tab's LEVEL UP cost for
  a few seconds (`hub_base0_800.png`). One-time, old saves only.

## Not checked

- A real phone (only the PC window at 480x960 and 480x800).
- Motion: every picture is a still frame; slides, count-ups and the ascend moment's animation not judged.
- The Forge tab (not in my list), Wingmate, Try window, the chip sheets, building and drone part sheets,
  base Level-up and evolve moments, Research running / rush / collect states, Star Chart charting.
- Heroes other than Rook, Frost, Blaze and Nyx; Looks of heroes other than Rook.
