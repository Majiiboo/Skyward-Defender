# REVIEW-fresh: the looks-only fixes of the fresh-eyes audit (11 Dec 2026)

Branch `review-fresh` (worktree `skybound-fresh`), from main d2b32562. Looks, motion, layout and clarity only: no rule,
reward, price, unlock time, difficulty or tutorial-step order was changed. Nothing new on the fight screen. Luna's art is
only placed, scaled, tinted or faded (the pointing hand is untouched).

Pictures: before = `captures_review/fresh_1211/<name>.png` (the audit's), after = `captures_review/fresh_1211/after_*.png`
(taken with the same driver, tools/dev/rv_fm_drive.gd, on a save that has just won stage 1, tools/dev/save_fm_won.json).
SMOKE OK (0 failures), with a new block `_check_fresh` in tools/dev/smoke.gd.

## Fixed

1. **HIGH. The lit bottom-bar button cut its own word in half** (walk steps "base" and "home"). Home now lights the bar
   button TOGETHER with its word (new host answer `walk_lit_rect` in hub.gd, used by guide_walk.gd), and the dim's square
   corners inside the round gold ring are filled with the dim's colour (`_draw_hole_corners`).
   Before: c_04_walk_lit.png, z_c04_hand.png, s_03_walk.png. After: after_c04_walk_lit.png, after_z_c04_hand.png,
   after_s03_walk.png, after_d05_home_step.png (the Battle button on the Base page).
2. **MED. "Your base awaits" lay on the stage card's chip** (480 x 854). For a small control low on the screen the line
   now stands BESIDE the hand, level with it (to the right of the lit tab, over the dimmed FIGHT bar), and Home's
   `walk_clear` names the stage card for the base / pad / home steps too. Before: s_03_walk.png, c_04_walk_lit.png.
   After: after_s03_walk.png, after_c04_walk_lit.png.
3. **MED. A hard seam across the Base page at the top of the lit pad.** Cause found: the kit's surface hook
   (UIKit._surf_auto) had given the one dim pane that once covered the whole screen (the lead) its lit "dim" shader, so that
   pane was lighter than the other three. The four panes are now marked flat (UIKit.flat): one plain colour.
   Before: c_06_next.png, z_s04_seam.png. After: after_c06_pad.png, after_s04_pad.png, after_z_s04_seam.png.
5. **MED. The Commander's "Your base" tip lay over the base it talks about.** On the Base page the tip now stands at the
   foot, under the building card (Hints: `hint_below`, set by gear.gd for the Base tab), and its "OK" is a small outline
   button (commander.gd, every Commander tip). Before: h_02_base.png, z_h02_tip.png. After: after_h02_base.png.
6. **MED. "Show me" for the free pod pointed at nothing.** In this build the Supply Pod moment's SHOW ME opens Home's pods
   sheet, whose one gold button is OPEN UNCOMMON POD · FREE (after_f01_showme_sheet.png). Where that sheet's "All pods"
   leads to the Store, the ready pod's FREE now wears a gold ring that breathes three times and goes (about 2.4 s), and is
   scrolled into view on a short screen (store.gd `_point_free`). Nothing is opened for him. Before: f_01_after_showme.png.
   After: after_f01_store_ring.png (ring on), after_f02_store_later.png (gone). I could not reproduce the audit's exact way
   from SHOW ME straight to the Store; if another path does that, it should set root meta "store_point_free" too.
7. **LOW. The hero's LEVEL UP short of coins stayed gold with a dark-red price.** It now wears the Base page's look in that
   state: dark plate, pale words, the coin in its own colours, the price red. It is NOT disabled: a press still opens the
   LEVEL UP sheet that says what is missing (unchanged). Before: t_01_heroes.png. After: after_t01_heroes.png (50 coins,
   price 90).
8. **LOW. The lone "Swarm" chip on a line of its own.** Threat chips now join the Enemies row on tall screens too when they
   fit (chips that do not fit keep their own row). The row had no width yet on the first paint (32 px), so even short
   screens kept the chip off the row; the card's inner width is used until Home is laid out. Before: t_00_home.png,
   e_01_home.png. After: after_t00_home.png, after_e01_moment.png.
9. **LOW. "New base slot: Slot 2" before slot 1 was filled.** Home's next line names no base slot while no building
   stands; once one does it shows as before. Before: c_02_home_first.png, c_04_walk_lit.png. After: after_c04_walk_lit.png.
10. **MED. The first-building choice at 480 x 854 lost the base picture.** It was 14 px short of room. The choice may now
    come up over the deck's empty foot by up to 72 px (BaseTab.FIRST_OVERLAP), so the pads, the dome and the lit pad 1
    stay on show and BUILD sits under the cards. Before: s_05_choice.png, s_06_picked.png. After: after_s05_choice.png,
    after_s06_picked.png.
11. **LOW. The lower half was an empty dark slab while the building flew.** On BUILD the page under the choice turns to the
    building's own card at once (the save already has it, so it is never the old gold CHOOSE card), the dark lifts and the
    card slides up as the piece flies; pad 1 stays bare until the building lands (as for a building bought later).
    Before: d_02_fly15.png. After: after_d02_fly15.png, after_d03_fly45.png.
12. **LOW. "PILOT LEVEL 2!" beside the fight's "LV 5".** The end card's line wears the pilot-XP wings (the picture of the XP
    tile above it), so it reads as the account's level. No change to the HUD. Before: d_16_end.png, s_11_end2.png.
    After: after_s11_end2.png.
13. **LOW. The hand on the FIGHT step sat on the stage card's chip.** On a wide control (the FIGHT bar) the hand points at
    its right part (76 % across), off the chip. Before: s_08_home_fight.png. After: after_s08_home_fight.png,
    after_c_fight_step_960.png.
14. **LOW. Modes at stage 3 looked unfinished.** A mode tile alone takes the whole row as a wide card (300 px), and the
    Campaign banner above grows to 210 px. Which modes show, and when, is unchanged. Before: h_03_modes.png.
    After: after_h03_modes.png.
15. **LOW. Notched corner tabs on the gold LEVEL UP / CHOOSE.** They were the intended small gold corner accents
    (UIStates.gold_corners), but drawn as square brackets 3 px in, outside the button's 16 px rounding, so they stood over
    the dark like torn corners. They now follow the rounding (short arcs just inside the gold edge). Before: z_h01_lvl.png.
    After: after_z_h01_lvl.png, after_h01_heroes.png.

## Skipped

4. **MED. Two different pointing hands** (the menus' dark glove, the fight's white glove). Art, not code: Luna's open
   repaint ask (one tutorial hand pair). Left alone, no tint or redraw in code.

## Not checked

- Nothing seen on a phone (frame rate, touch, the real dim colours on an OLED screen). Windowed captures on the PC only,
  480 x 960 and 480 x 854; not 480 x 800 or a wide screen (864 x 960).
- The long check (tools/dev/modes_check.gd) was not run; SMOKE only.
- The beside-the-hand line was seen for the Heroes and Battle buttons only; other bar buttons are never walk targets yet.
- Reduce motion / Battery saver for fixes 6, 10 and 11 (the code keeps their still paths: the ring stands then fades; the
  choice closes and the building is simply on its pad).
- The frozen blurred copy of the Supply Pod moment behind the pods sheet (after_f01_showme_sheet.png) is an older Frost
  effect, not touched here.
- The Base page still says "NEW BASE SLOT: Slot 2" under the choice card during the walk (the audit named Home only).
