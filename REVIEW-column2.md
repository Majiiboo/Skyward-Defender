# Heroes column: the Crew Shelf (9 Dec 2026, key "column2")

This builds DESIGN-DECISIONS.md row R8, the left column of the Heroes page, and nothing else.
The stage, the right rail, the card and every number in the game are as they were.

- Nothing new is written to the save. Old saves open as before.
- Quick check: **SMOKE OK**. The new checks are in the COLUMN block (one new function, `_check_column_shelf`).
- Long check: **MODES OK: 78 of 78**.
- Touch check on the Heroes page at 480 x 800, 960 and 1100: 0 small controls.
- Pictures: `captures_review/column_built/` (24 pictures, and a `zoom/` folder with the column three times bigger).
  They are taken inside the real Home with its bottom bar.
- Not pushed.

## What you see now

- **No squares, no frames.** Each hero you own is a free cut-out of Luna's portrait, 58 units, standing 2.5 units
  into a slim dark landing strip.
- **Rarity** is the line of light in the strip. It never changes with any state.
- **Level** is plain pale text under the strip.
- **Equipped** = one small gold tick at the right end of the strip. It does not cover the rarity light.
- **Viewed** = a soft blue light under him, the bust about a tenth bigger and 2 units up, a blue chevron on the right
  edge pointing at the stage, and a wider dark landing (67 units, was 60). The rarity light keeps its width.
- **Ready to ascend** = a gold up-arrow on a dark disc with a thin gold outline, 15 units, at his upper right.
- A faint cool light sits behind every bust, so Hollow and Nyx keep an edge.
- Heroes you are not looking at are at 92% brightness.
- Nothing moves while idle. The old ascend badge "breathed"; in the column and the drawer it is still now.
- **The spine:** one 1-unit line in the border colour down the left edge. It fades over 12 units at both ends. It is
  part of the column, not of the list, so it stays put while the list scrolls. Each strip crosses it with an
  8 x 2 connector and a 3 x 4 node drawn over the line.

Pictures: `column_7_owned_960.png`, `column_viewed_not_equipped_960.png` (Frost viewed, Rook has the tick),
`column_viewed_and_equipped_960.png`, `column_legendary_ascend_ready_960.png` (Ember),
`column_scrolled_half_a_slot_960.png` (the line stayed, the nodes rode with the strips),
`column_before_after_sheet.png` (left: heroes1, right: now, same save).

## Where every mark went

| Mark | Before (frame corners) | Now |
|---|---|---|
| Equipped tick | frame's bottom-right corner | right end of the landing strip |
| Viewed | blue outline round the frame | blue underlight, lift, chevron on the right edge |
| Ascend arrow | top-right corner, solid gold, breathing | upper right of the bust, dark disc, still |
| Spotlight | a "Spotlight" word pill on the top edge | two small soft-gold sparkles at the upper right |
| NEW chip | top-right corner, 6 units outside the column | upper right of the bust, inside the column |
| Quest mark | top-left corner, 20-unit gold disc | upper left of the bust, 16-unit gold disc, same 40 x 40 touch area |
| Red "can join" dot | never on a column face | unchanged: on All heroes under the column, and in the drawer |
| All heroes button | under the list | unchanged |
| "More below" chevron | under the list | unchanged |

**One at a time at the upper right:** NEW, then the ascend arrow, then Spotlight. Ascend-ready beats Spotlight, as
agreed. NEW covers both until he is tapped. Picture: `column_marks_new_quest_spotlight_960.png` (I put NEW and the
quest marks on by hand for that picture).

## Choices I made that you should know

1. **Spotlight has no word in the column.** "Spotlight" at 11 units is 58 wide and sat across the head. It is now two
   small sparkles. My first try, a cross on a disc, read as an "add" button, so there is no disc. A proper small icon
   from Luna would be better. The drawer keeps the word pill.
2. **A short screen shows fewer heroes.** A viewed bust needs an 80-unit row or his head sits on the level of the hero
   above. Rows are now 80 to 100 tall (they were 72 to 92). At 480 x 800 the column shows 3 whole heroes, was 4. At
   960 it shows 5, at 1100 it shows 6.
3. **"Lv.12", not "Lv 12".** The approved render has no dot. The rest of the game writes "Lv.12", so I kept the dot.
   Say so if you want the render's form.
4. **Level text is 11 units**, the kit's smallest. The render used 9.5.
5. **The viewed lift is animated** (about 0.2 s, on the Motion system). With Reduce motion on it is instant: measured,
   the lift is complete one frame after the tap.
6. **The drawer** was not rebuilt. It took the same quiet ascend arrow. It already had the thin rarity line, the same
   gold tick and the one dark locked look. Picture: `column_all_heroes_drawer_960.png`.

## Portraits that are close-ups, not busts

You named Orbit, Mirage and Blaze. I checked all 18 with a new tool (`tools/dev/portrait_probe.gd`). **Nine more
are cut by the edge of their own picture:** Patch, Tundra, Inkwell, Cinder, Tusk, Prism, Arc, Solstice and Berg.
That is 12 of 18. Only Rook, Sparks, Frost, Hollow, Nyx and Ember are true busts.

All 12 get the stopgap: a 6-unit soft fade at the left, right and bottom edges. It is a shader on the drawn bust.
Luna's PNGs are untouched.

- Orbit, Mirage, Blaze, Inkwell, Prism and Arc pass with the fade (`column_closeups_orbit_mirage_blaze_960.png`).
- **Patch, Tundra, Cinder, Tusk, Solstice and Berg do not really pass.** Their pictures fill the whole square, so
  they read as soft-edged squares, not cut-outs (`column_closeups_the_other_nine_1100.png`). They need repaints
  as much as Mirage does.

When a repaint lands in `heroes/<id>/portrait.png` nothing in the code has to change. The list is `COL_SOFT` in
gear.gd; take a hero off it once his bust is in. Several tier-3 portraits (`portrait_t3.png`) are close-ups too.

## The nodes

`COLUMN_NODES := true` in gear.gd. Set it to false for the plain hairline. Picture of the fallback:
`column_nodes_off_fallback_960.png`. My reading of the pictures: with nodes, the line reads as something the strips
are mounted on; without them it reads as a thin margin line. The nodes are small and did not look busy to me.

## Other changes

- Portrait imports now carry mipmaps (49 import files, a setting only). Small busts are cleaner.
- `UIKit.ascend_badge` has a "quiet" option. Home's Heroes button keeps the old gold breathing badge.
- Older checks: the three HEROES1 "R4" checks now say they are about the drawer. None was removed.
- New tools: `tools/dev/column_shots.gd` (all the pictures), `tools/dev/portrait_probe.gd`,
  `tools/dev/column2_run.sh` (runs Godot with its own save folder).

## What I did NOT check

- A phone. All pictures are from the PC at 480 wide, where 1 unit is 1 pixel. On a phone everything is about
  2.25 times sharper, so the sparkles, the nodes and the 1-unit line will look finer than in the pictures.
- The cost of reading each portrait's bottom edge. It is read once per picture per session from its pixels. On the PC
  it is not noticeable; on a phone it was not timed.
- The lift animation by eye. I checked its start and end values and the Reduce motion case, not how it feels.
- A real finger. Taps were sent by code.
- Battery saver on this page.
- The Spotlight sparkles and the quest mark together with a viewed hero on every hero. I looked at one case each.
- Looks (skins) in the column. The column shows the portrait of the look he wears, as before; I did not look at
  pictures of other looks as cut-outs.
- Sound.

## Long check

**MODES OK: 78 of 78 cases passed** (tools/dev/modes_check.gd, in its own save folder, after the last code change).
