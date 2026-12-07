# Heroes page: the left column (7 Dec 2026)

This follows SETTLED-2026-12-07.md, "HEROES PAGE, CHANGE", and its GRAMMAR ADDENDUM.
Only the Hero tab of the Heroes page changed (gear.gd), plus the quick check (tools/dev/smoke.gd).
Base, Drone, Forge and the Weapon page were not touched.

- No number, price or rule changed.
- Nothing new is written to the save, so old saves open as before.
- Quick check: **SMOKE OK**, with a new block called "COLUMN".
- Pictures are in captures_review/column/ (not in git). Each was taken at 480 x 800, 480 x 960 and 480 x 1100, inside the real Home with its bottom bar.

## What changed

**The bottom grid is gone. The Hero tab now fits one screen.**
- At 960 and 1100 the page does not scroll.
- At 800 it does not scroll either.
- The gold LEVEL UP never sits under the bottom bar (`hub_800.png`, `hub_960.png`, `hub_1100.png`).

**The left column (about 76 px wide)**
- It holds only the heroes you own, in the usual order. Each face sits in Luna's rarity frame with "Lv.N" on a small tab at its foot.
- When you own more heroes than fit, the column scrolls with your thumb. A small arrow under it says more faces wait below.
- The rows are sized so whole faces show, never a face cut through its level.
- The gold quest mark, the ascend badge, the Spotlight tag and NEW all stay on the faces.
- Tapping a face puts that hero on duty and shows him, the same as the old grid did.

**Two states that never look alike** (the addendum's SELECTED and IN USE):
- **SELECTED** is the hero you are looking at. His frame is lit in cool light and lifted a little over a soft shadow.
- **IN USE** is the hero on duty. He gets a warm gold fill round his frame and a gold tick (the equipped mark).
- Usually both are the same hero, so his face shows both.
- When you peek at a hero you do not own, the column shows only the gold tick on your hero, and no face is lit (`peek_960.png`).

**"All heroes" ends the column**
- With only a few heroes, it sits right under the last face (`two_hub_960.png`).
- It has a red dot when a hero you do not own can join.
- It opens a drawer, a proper collection screen (`drawer_960.png`, `drawer_lock_960.png`, `drawer_sheet_960.png`). The drawer has:
  - "7 of 18 heroes";
  - the four filters (Element, Rarity, Owned, Locked);
  - every hero four to a row in Luna's frames, with his name under him;
  - "Lv.N" on the heroes you own;
  - for the others, a dark silhouette plus one requirement line with a small padlock ("Stage 10", "Recruit"), or "Unlock" in gold once his shards are in.
- **A tap is a peek.** The drawer slides away and the stage shows him. For a hero you do not own, that means his dark shape, his shard bar and Recruit/Unlock. For a hero you own, he goes on duty.

**One compact rail on the right (60 px)**
- Order from the top: Weapon, Loadout, Ability, then a visible gap with a short hairline, then Talents, Stats, Cards.
- Each button is a 40 px lit square with a small label under it. The old "COMBAT" and "PROGRESSION" words did not fit a 60 px rail, so the gap shows the two groups.
- Looks stays the hanger in the stage's top corner, now beside the rail.

**The hero keeps his room**
- He stands in the middle, about 312 px between the column and the rail. His platform runs a little under both.
- He is 290 px tall from the 960 screen up.
- On a tall phone his name comes down with him, and the extra air goes above the name.
- The stage takes whatever height the card leaves, so there is no empty band at the bottom.

## Decisions I made (say if you want them the other way)

1. **The hero is a little smaller on a 480 x 800 phone.** He is about 240 px tall instead of 255. That keeps the gold LEVEL UP above the bottom bar with no scrolling. The card is also a little tighter there (stat tiles 52 instead of 60, smaller gaps, a 24 px name). The LEVEL UP button itself keeps its size, so it still matches the Base tab's.
2. **A tap in the column still puts the hero on duty**, as before. Splitting "look at" from "put on duty" would mean every rail button, sheet and price has to follow the hero you look at, not the one on duty. That is a bigger change, so it was not made here.
3. **The peek is the stage itself.** The drawer closes and the page shows him. I did not build a small preview inside the drawer.

## Fixed on the way

A hidden bug: the old ghost "TALENTS" button and the rail's Talents button shared one name in the code. Any resize after the rail was placed threw Talents to the top of the stage. It was invisible before only because nothing resized the stage after it was built. It is fixed.

## Art slots for Luna (each loads only if the file exists; until then today's drawing shows)

| Path | Size | What |
|---|---|---|
| res://icons/rail_all_heroes.png | 128 x 128 | the All heroes icon (today: four small coloured frames) |

The earlier slots (rail_talents, rail_stats, rail_cards, rail_loadout, rail_looks, rail_quest_mark) still work. They are now drawn at the smaller 40 px square.

## Smoke checks changed and added

**Updated, because their page moved:**
- The old "six rail buttons, COMBAT left, PROGRESSION right" check now asks for one right rail with a gap between the groups.
- The grid, filter, red-dot and locked-tap checks now open the All heroes drawer first.

**New "COLUMN" block checks:**
- The column holds only owned heroes, at about 76 px wide.
- Faces and All heroes are finger-sized (at least 44).
- The rail is at most 64 wide, and the hero has at least 290 px.
- The SELECTED and IN USE states.
- The drawer has its four filters and every hero, with the can-join dot.
- A peek from the drawer leaves the column with no SELECTED face, the rail gone and the column still there.
- Tapping back in the column works.
- The page has nothing left to scroll.

## Not checked

- On a real phone, by touch:
  - scrolling the column inside the page;
  - the drawer's drag;
  - how the lift and the gold tick read at arm's length.
- The long check (modes_check.gd) was not run. This change does not touch any fight.
- Seven rail buttons (the Wingmate is switched off in the game today). The code shortens the buttons to fit, but no picture shows it.
- Still open from the heroes review:
  - a locked hero's card line is his short description, not a requirement;
  - Hollow's dark block at his feet.

## Review (7 Dec 2026, a second pair of eyes before the merge)

Checked against SETTLED-2026-12-07.md (THE PAGE GRAMMAR, the GRAMMAR ADDENDUM, THE BIG OUTSIDE REVIEW, HEROES PAGE and
its CHANGE) on main + this branch. Pictures in captures_review/rv_column/ (not in git), own save folder, hints off:
Home with its bottom bar at 480 x 800, 960 and 1100; the drawer at 800 and 1100; a peek at a locked hero at 800; two
heroes only at 960; a link to a hero low in the column at 800; the drawer with a filter on.

**Two things were wrong. Both are fixed.**
1. **A hero put on duty from elsewhere could be out of sight in the column.** A link from Home or Quests (or a tap in
   the drawer) to a hero low in the list, on a 480 x 800 phone, opened the page with the column at its top. The column
   then showed nobody lit and nobody on duty (`deep_800.png` before the fix). Now the column scrolls to him and stops on
   whole rows, so no face is cut through its Lv tab. The quick check has a new line for it (nine heroes owned, the
   last one put on duty: his face must be in view, whole).
2. **The drawer's Owned and Locked filters told "on" by colour only.** The rule says never by colour alone. A filter
   that is on now carries a small tick (`lockfilter_960.png`). Element and Rarity already showed their pick by name or
   picture.

**Checked and fine**
- Every point of HEROES PAGE, CHANGE is in: the column of owned heroes (76 wide, scrolls, Lv on each, the gold quest
  mark), one right rail of six with a visible gap, the Looks hanger on the stage, All heroes at the column's foot with
  the drawer (four filters, every hero, one requirement line, a peek on tap), the hero 290 px tall from 960 up.
- SELECTED and IN USE never look alike: selected = a cool lit frame + a lift + a shadow; in use = a gold edge + the
  gold tick. In a peek the column has no lit face, only the tick on the hero on duty (`peek_800.png`).
- Idle motion: nothing in the column, the rail or the drawer moves by itself (no loops on faces, dots, marks or the
  chevron). Only the hero lives.
- One currency (coins) in the top bar; one gold action (LEVEL UP). The gold tick and gold edge are marks, not buttons.
- Luna's art: her rarity frames and portraits are used as they are. Only the All heroes icon is a code stand-in, with
  its art slot (`icons/rail_all_heroes.png`).
- Old saves: nothing new is saved (the drawer's filters live only while the page is open).
- Back: the drawer and the filter sheet are ordinary drawers, so the phone's Back closes them first, then leaves the
  page. After a peek, Back leaves the page and the hero on duty comes back as before.
- Touch: faces 76 x 72 or more, All heroes 76 x 54, rail buttons 60 x 57 at 800 (60 x 60 above), filter chips 44
  tall, Close 44, the hanger 44.
- Nothing under the bottom bar at 800, 960 or 1100; the page does not scroll.
- Quick check: SMOKE OK. Long check (modes_check.gd): MODES OK, 78 of 78.

**Not changed (for Rudy, small)**
- At 480 x 1100 a band of about 30 px is left between the card and the bottom bar: the stage stops growing at 600 px.
  It reads as air, not as a hole.
- The rail's labels are 10 px (the old rail used 11). Readable in the pictures; worth a look on the phone.
- On a short phone the "Spotlight" tag over a face touches the foot of the face above it.
- Still open from before: a locked hero's card line is his short description, not a requirement; seven rail buttons
  (the Wingmate) not seen in a picture; nothing tried by a real finger on a phone.
