# The Forge, rebuilt (7 Dec 2026)

From your phone notes (section 4, note 6) and SETTLED-2026-12-07.md "FORGE". Files: forge.gd (the page and the
machine), hints.gd (the Forge guide's wording only), tools/dev/smoke.gd (one new block, "FORGE 7 DEC").
No number, price, daily limit or rule changed. Old saves open as before.

## What changed

**One page, no Merge / Craft tabs.** Top to bottom:

1. **What you need** is now the headline. It shows two rows at most, short ones first: his next weapon level,
   his next hero level, his next star, the building to level next. Red means short. Tap one to see where it drops.
2. **The machine is a short wide stage.** It was 291 px tall; now it is at most 200 px. It reads left to right:
   - what goes in sits in the two left sockets;
   - the coins sit bottom right;
   - what comes out waits in the top-right socket (the output tray);
   - a lit pipe runs from the chamber to the tray.
   It answers what you pick: tap Load on a card and the ingredients hop from the card into the sockets, with the
   product ghosted in the chamber. One line under it says what comes out ("x1 Scrap Barrel · 10 left today"). For
   Essence, that line holds the six element buttons. The "?" sits in the stage's corner.
3. **READY NOW**, with a count badge. It lists everything you can make this minute, refine steps included. Each
   card shows the recipe in pictures ("10 [Alloy] + 200 [coin] -> 1 [Barrel]"), "Make up to 4" and its own Load
   button. Recipes you need come first, with a NEED tag.
4. **REFINE** (teal; this is the old Merge) is a ladder: Alloy -> Cells -> Cores. Each step shows "3 -> 1", how
   much is spare and a Refine button. The reserve rule is kept: "Keeps 30 Alloy for the Shield Generator's next
   levels." "All spare" refines every spare set in one go.
5. **CRAFT** (amber) shows the recipes in four groups: Weapon parts, Drone parts, Hero parts, Pods & Essence.
   Each card says "Up to 4" in teal, or what is missing in red ("Need 2 Scrap Barrel"), or "Back tomorrow" once
   the daily limit is used. The recipe's description moved into its "i" sheet, which also has "Where to find it".
6. **One gold button** at the bottom ("CRAFT x1 · 200" / "MAKE 3 CELLS + 3 CORES"). Minus and plus now work for
   a refine step too (one set more or less).

**The moment** keeps everything it had: pictures fly down the pipes, the chamber spins up, flash and rays, and a
tap skips. There is more motion around it:
- the ingredients first leave their card for the sockets;
- the product slides out to the output tray and on to its card, and the card's count ticks up.

When a craft completes a need, a short gold chip appears over the needs: "Ready: Rook's weapon Lv.11 · Go". Go
opens the Hero tab, or the Base tab for a building.

**Other changes:**
- The goal line ("Turn spare parts into ...") shows only until the first-time guide has played.
- "Elements" shows only while Essence is picked.
- Speed: Materials.craft_max copies the whole save. It is now asked once per save read, not on every repaint.

## Art slot (Luna)
- `res://forge/forge_wide.png`: her 3:1 forge (two input sockets left, the chamber, an output tray right, no
  screen). About 1200 x 400 px would do; the stage shows it about 450 x 168 on a phone.
- Until it exists, the stage shows the middle band of her current machine (sockets and chamber, without the
  top vents and the screen), so nothing is redrawn.
- When she delivers it, its socket and chamber positions (ForgeBox.W_SOCKS / W_MOUTH, as shares of the picture)
  must be measured against it. Her machine has a light layer; the wide forge has none yet, so its own glow layer
  would be a second file if wanted.

## Pictures (captures_review/forge/, 480 x 960)
- Before: `before_embedded.png` (Merge), `before_craft.png` (Craft).
- After:
  - `after_open.png`: the page as it opens on the needed Scrap Barrel;
  - `after_scroll1.png`: the REFINE ladder;
  - `after_scroll2.png`: the CRAFT groups;
  - `after_refine.png`: opened from a "merge" link, the refine plan in the machine;
  - `after_essence.png`: Essence picked, the element row and Elements;
  - `after_moment_in.png`, `after_moment_out.png`: the moment;
  - `after_chip.png`: the "Ready: ... · Go" chip after two Barrels completed his weapon level.

## Checks
- Smoke: SMOKE OK. It has a new block of 24 Forge checks: the stage size, what is ready, the sockets, the ladder,
  red / Back tomorrow, the "i" sheet, the goal line, the craft_max cache, the chip, an empty old save.
- The old Forge checks (the reserve, the plan, "All spare", the guide) still pass unchanged.

## NOT checked
- On a phone: touch sizes are 40-44 px, but nothing was tried by finger; nor scrolling the list while holding a card.
- The long check (modes_check) was not run (it does not touch the Forge).
- The chip's "Go" was only tested to show. Opening the Hero / Base tab from it was not seen in a picture.
- How the stage looks with Luna's wide forge (the picture does not exist yet).
- Sound by ear.

## Small questions for you
- The card button says **Load** (it fills the machine; the gold button makes). Would you rather it said "Make"
  and crafted at once?
- The chip leads to the Hero tab for a weapon need. If the new weapon page gets its own way in, the chip can go
  straight there.

## Review (7 Dec, a second pair of eyes)
I merged the build onto today's main, read the page against SETTLED-2026-12-07.md (the page grammar, its addendum
and the Forge section) and looked at 20 pictures of it (captures_review/rv_forge/: 480 x 800, 960 and 1100; the
Forge tab of the Heroes page and the Forge on its own; a rich save and an empty one) next to the old screens
(captures_review/base_now/forge_merge.png, forge_craft.png).

**What holds up.** Everything the Forge section settled is there: one page; READY NOW with its count and its own
Load on each card; the teal REFINE ladder with the reserve line and "All spare"; the amber CRAFT groups with what is
missing in red and "Back tomorrow"; the short stage (200 px instead of 291) that answers a pick; the moment flying
from the card and back. No price, limit or rule changed. The save is written before anything moves, the button is
off while the moment plays and a full-screen catcher takes every tap, so nothing can be paid twice. An old empty
save opens. Luna's machine is not redrawn: the stage shows a crop of her picture. The fight is untouched (no fight
file changed).

**Fixed:**
1. **The machine stands at the top again, the needs right under it.** The build put the needs strip above the
   machine; the grammar's first rule gives the top of every page to its star.
2. **The picked card wore warm amber** (the colour of IN USE). It now wears the house SELECTED look: a cyan frame
   and a slight cool lift, whatever its section's colour (the addendum's sixth state; cyan = selected in UIKit).
3. **The "Ready: ... · Go" chip was a second gold button** on a page that keeps one. It is now dark with a gold
   edge and gold words.
4. **The machine's idle motion now parks.** Its breathing ran every frame for as long as the page was open (a third
   of the frames under Battery saver). It is now one of Motion's ambient loops: it runs while the screen is in use,
   stops a few seconds after the last touch, and never runs under Battery saver or reduced motion. A tap still
   makes it answer, and the moment plays as before.
5. **Touch targets** the build had shrunk are back to a finger's size (44, the device pass): the six element
   buttons (the small pill stays, the touch area round it is 44), Elements, the "i" on the recipe cards, Refine,
   All spare, the chip, the sheet's Close. The "?" is 36 again, as before the build.
6. **"Merge" left in other pages' words:** the where-to-find line now says "Forge: refine 3 Alloy Scrap", and the
   Forge's unlock line and the daily quest say Refine (sources.gd, unlocks.gd, quests.gd).
7. Smoke: new checks. The chip's Go on the real Heroes page opens the Base tab for a building and the Hero tab for
   his weapon (now seen working, not only shown), and the machine's idle loop is registered with Motion.
   SMOKE OK.

**Still open (not this area's, or needs a phone):**
- The Heroes page's top bar on the Forge tab shows crystals as well as coins (gear.gd: the Heroes page's area).
- At 480 x 800 the list shows about two and a half cards under the machine and the needs; it scrolls and nothing is
  hidden, but a short phone should be tried by finger.
- The Load buttons are the house dark second button, not teal; the cards' left stripe carries the section colour.
- Not tried on a phone, sound not heard, modes_check not run (the Forge is not on a fight path).
- Luna's 3:1 forge is still an art slot; its socket positions must be measured when it comes.
