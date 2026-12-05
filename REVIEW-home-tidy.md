# Home tidy: the top of Home from six rows to four (2026-12-05)

Rudy said "Yes, tidy it" to Luna's proposal (SETTLED-2026-12-05.md, "From Luna's dev478 review").

## Before
The top-left of Home stacked seven lines over an empty middle:
1. STAGE 26 · MAGMA WORLD (the small stage line)
2. Ember Vent (the big stage name)
3. Enemies and their faces
4. Standard / Elite and the arrows
5. Today's modifier chips (Sharpshooter, Swift enemies, +20%)
6. "Rook is ready to ASCEND >"
7. NEXT Crystal World · after stage 30 (a banner pill of its own)

## After
1. STAGE 26 · MAGMA WORLD
2. **Ember Vent**, with a small quiet line under it in the same block: "Next  Crystal World · after stage 30"
   (a little planet picture, "Next" in cyan, the rest in soft grey, no pill)
3. Enemies
4. Standard / Elite
5. The modifier chips, one row, as before

So under the stage line there are four rows, and the middle of the screen is clear for the fight behind Home.

**Ascend left Home.** When a hero can ascend (he is at his level cap and has everything for the next star), the
HEROES button of the bottom bar wears a **gold disc with a dark up-arrow and a soft gold glow that slowly swells**.
It is not the red dot: the red dot means "something to collect", the gold arrow means "a hero can go up a star".
While the gold arrow shows, the Heroes red dot is hidden under it (one badge per button). The same gold arrow
sits on that hero's face in the roster on the Heroes page, so you see WHO can ascend.

Tapping HEROES opens the Heroes page on the hero on duty, as it always did; when he is the one who can ascend, the
gold ASCEND button is right there. When it is a different hero, only his face carries the arrow: opening the page
on him would have put him on duty without being asked (an owned face tapped = on duty), so we do not do that.

Nothing you must act on is hidden: the ascend is on the button you go to for heroes, and on the hero himself.

## Pictures (captures_review/home_tidy/, 480x960, save tools/dev/save_ascend.json)
- before_home.png, after_home.png: Home before and after.
- stage_block_before_after.png: the top-left block side by side.
- nav_badge_zoom.png: the bottom bar before (red dot) and after (gold arrow on Heroes).
- after_heroes.png, roster_badge_zoom.png: the Heroes page, Rook's face with the gold arrow.

## What changed in the code
- heroes.gd: `Heroes.ascend_ready(save, h, id)` and `Heroes.ascend_hero(save)` (the hero on duty first, then the
  roster order; only heroes you really own).
- goals.gd: the "ready to ASCEND" goal carries `"ascend": true`.
- hub.gd: the goal line hides for that goal (no other goal takes its place, so the top stays four rows); the NEXT
  slot moved into a new "NameBlock" under the stage name and uses `UIKit.next_line`, repainted only when it
  changes (it used to be rebuilt every 2 seconds); `ascend_mark(s)` puts the badge on the Heroes button.
- ui_kit.gd: `UIKit.ascend_badge(button, on, px, inset)` (the gold arrow, breathing through the house `breathe`)
  and `UIKit.next_line(info)` (the quiet NEXT line).
- gear.gd: the roster faces wear the badge.
- tools/dev/smoke.gd: `_check_home_tidy` (the rules, the badge replacing and giving back the red dot, Home built
  on an ascend-ready save: no goal line, NEXT inside the name block, at most four rows under the stage line, the
  badge on Heroes and gone once nobody can ascend, the roster badge only on the ready hero). SMOKE OK.
- tools/dev/save_ascend.json: save_rich.json with Rook at Lv.20, 2 stars, enough shards, essence and coins.

## Not checked
- On a phone (only 480x960 on this PC).
- No lesson or hint ever pointed at the Home ascend line (only the goal line itself did), so there was nothing
  to re-point.
- When the hero is NOT ready to ascend, Home still shows its one goal line ("Level up Rook", "Clear stage 30" and
  so on) as before: in that case the top is five rows under the stage line. Say if that line should move too.
- The gold arrow is drawn in code as a UI mark, like the red dot. If Luna would rather paint it, it is one place
  to swap (UIKit.ascend_badge).

## Second look (review, 2026-12-05)
- Fixed: after you ASCEND on the Heroes page, the gold badge stayed on that hero's face until you left the page
  (the roster row is not rebuilt on a tap, only repainted, and the repaint did not know the badge). The same
  quick repaint now also lights the badge when a hero becomes ready while the page is open. Two smoke checks
  added; they fail without the fix.
- Checked and fine: the bar badge shows exactly while some owned hero can ascend and goes on the next 2-second
  tick after he does; the red dot comes back underneath; no lesson or hint ever pointed at the old Ascend line;
  the goal line, Recruit beacon, pods, Patrol, Season, Lab and Gifts are all still on Home.
- Layout looked at 480x960 and on a shorter 480x854 screen, with and without a hero ready: nothing overlaps the
  side column or the PLAY button. With nobody ready the goal line ("A free supply pod is waiting") makes it five
  rows, as noted above.
