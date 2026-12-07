# REVIEW: the shared kit (7 Dec 2026, SETTLED-2026-12-07.md "THE BIG OUTSIDE REVIEW", Order step 1)

This was a look-and-consistency pass. No number, price or rule changed, nothing new is saved, and old saves work as
before. The redesigned pages now draw their states, cards, buttons and glass from ONE shared file, `ui_states.gd`, so
from now on a change there reaches every page.

## What the kit is (ui_states.gd, seven parts)

1. **One state language.** Each state has a sign as well as a colour:
   - done: lit and filled, with a tick
   - in use: filled and warm, with the gold "equipped" mark (a gold disc with a tick)
   - next: an outline that pulses slowly, with "N to go"
   - locked: dark, with a padlock AND one line saying what opens it (never a padlock alone)
   - final form: a gold frame
   - SELECTED (the thing you are looking at): a lit cool frame and a slight lift. It never looks like "in use".
2. **One info card.** It has the name and one chip, the level bar with milestone ticks, up to three stat tiles, one
   "Next:" line, and one gold button. The gold button shows what you have and what you get.
3. **One rail / socket button.** This is the dark glass square the Heroes rail uses. The Base card's swap and "i"
   buttons now use it too.
4. **One glass.** Dark glass with ONE thin cyan edge. Small gold corners sit ONLY on a page's main action (LEVEL UP,
   UPGRADE, CRAFT, PLAY, COLLECT). A main action that is switched off loses its corners along with its gold.
5. **Motion tiers.** Idle motion goes only on the page's star. It runs slowly (3-6 s), parks when the screen is left
   alone, and stops in Battery saver. Taps answer in under 0.25 s. Achievement moments use the house moment and can
   be skipped. Every idle loop on these pages now goes through the kit.
6. **Element medallions (a slot for Luna's art).** `UIKit.element_icon(el)` uses Luna's round medallion once its file
   exists, and today's element icon until then. Every element icon on these pages already goes through it.
7. **The currency test.** Coins, crystals, Fuel, Star Dust, Marks and event tokens are currencies. Parts, shards and
   Look Shards are materials. A page's wallet shows only the currency that page spends.

## What moved onto it, page by page

- **Heroes (hero tab):** the level bar is the kit's bar, and its milestone ticks use the state language. The three
  stat tiles are the kit's tiles. "Next:" is the kit's line. LEVEL UP has the gold corners and a small
  "ATK +132% -> +138%" line (have -> get). The faces in the column and the drawer use the kit's SELECTED and IN USE
  marks, and the rail squares and the Looks hanger use the kit's rail look. The card's border is still his rarity
  colour.
  The wallet now shows **coins only** on all four tabs: Hero, Base, Drone and Forge all spend coins. Before, Base,
  Drone and Forge also showed crystals.
- **Weapon screen:** the track's dots come from the kit's states. A dot in use now also wears the gold equipped mark.
  The tapped dot is ringed in cool light (it was white). The track card is the kit's glass. The "IN USE" chip under
  the track is warm gold (it was the element colour). UPGRADE has the gold corners. The chip sockets' "picked" ring
  is cool light. An open socket's pulsing plus now runs on the idle tier, so it parks in Battery saver. Before, it
  ran for ever.
- **Base tab:** the pod card is the kit's info card. The level bar is the kit's bar (Lv.5 perk and Lv.10 evolution
  as state ticks). Swap and "i" are rail squares. The Next strip pulses at the kit's slow pace. LEVEL UP / BUILD have
  the gold corners.
  In the pickers, a picked building is SELECTED in cool light. Before, it was drawn in its own colour, which could
  read as "in use". A building standing on a pod shows its pod number on a warm gold pill (it was cyan).
- **Drone tab:** the card is the kit's info card. The three numbers are now the kit's stat tiles with a word under
  each (ATTACK, FIRE RATE, RANGE). A tap on a tile opens the ladder, as the strip above does. The level track's dots
  use the kit's states and pulse. LEVEL UP shows "ATK 3.2 -> 3.5" when the gun's attack grows. The selected socket is
  in cool light, and a part in use in a drawer wears the equipped mark.
- **Forge:** the recipe card the machine shows is SELECTED through the kit. The machine's frame is the kit's glass.
  CRAFT has the gold corners.
- **Modes tiles, mode pages, Patrol (the cheap part):** the Campaign banner, the mode tiles, the mode pages' blocks
  and Patrol's rate strip use the kit's glass. PLAY and COLLECT have the gold corners.

## Slot for Luna (nothing changes until the file exists)
- `icons/el_medal_<element>.png`, six round medallions: dark sci-fi metal, the element as light inside, our sigils.
  The game first tries the element's word (`el_medal_laser`, `_electric`, `_ice`, `_void`, `_dark`, `_fire`), then
  its id (`el_medal_ion`, `_scavenger`, `_frost`, `_void`, `_nightmare`, `_solar`). After adding the files, run
  `--headless --import`.

## Pictures (captures_review/kit/, 480x800, 480x960 and 480x1100, a save with hints off)
- `before/` and `after/`: hero, base, drone, forge, weapon, modes and patrol at each size.
- Device pass: nothing new sits under the bottom bar and no text is cut. The controls the kit touched are at least 44
  units (stat tiles 52, the swap and "i" squares 44, the gold buttons 54-56). Other targets were not measured again.
- The Drone page's stage is about 20 px shorter at 800 because the tiles now carry their words. The drone still has
  his room.
- The "Turrets retired" note seen on the Base pictures is a one-time message from the test save. It shows in the
  before pictures too.

## Checks
- SMOKE OK (0 failures). One old check was updated: the hero's element life is now registered through the kit
  (`UIStates.idle`), which still uses Motion's idle loop.
- A new KIT block in tools/dev/smoke.gd covers the six states, SELECTED vs IN USE, the lock line, the equipped mark,
  the stat tile, have -> get, the gold corners, the glass edge, the medallion slot, the currency rule, and that each
  page reaches the kit.

## Not done / not checked
- The long modes check (modes_check.gd) was NOT run this time. Nothing about a fight changed.
- The Base card's gold button has no have -> get line. The big line right above it already says it
  ("Shield +8% -> +16%"), and a second copy would be noise. The Weapon's UPGRADE already said "ATK ..." in its own
  words, so it is unchanged.
- The Research tree, the Ranks climb and the Campaign route are not on the kit yet (Order steps 2-4).
- The pages' achievement moments still call the house moment directly. The kit's `achievement()` is the same call,
  ready for new work.
- No real phone touch test, and nothing was heard.
- Taste question for Rudy: the mode tiles now all carry the thin cyan edge. If the grid looks busier, the tiles can go
  back to a faint edge.

## Review (7 Dec 2026, a second pair of eyes before the merge)

I checked this against SETTLED-2026-12-07.md (THE PAGE GRAMMAR, the GRAMMAR ADDENDUM, THE BIG OUTSIDE REVIEW and the
page sections), on main plus this branch. The pictures are in captures_review/rv_kit/ (not in git). They use their own
save folder and hints are off. I took Hero, Weapon, Base, Drone, Forge, Modes and Patrol at 480 x 800, 960 and 1100.
I also took the Base picker, the Drone body drawer (800 and 1100), All heroes, a locked hero, the Horde page and Rook
below his cap (to see LEVEL UP with have -> get).

**Three things were wrong. All three are fixed.**
1. **The Drone drawer ran off a short phone.** On a 480 x 800 screen, the Chassis drawer (owned bodies, the ones for
   sale, Warden, the comparison, UNLOCK and "or 280 crystals") was taller than its 70% limit. The UNLOCK button was cut
   off at the bottom edge (`dronepart_800.png` before the fix). This came from the Drone build, not the kit; the device
   pass found it. Now the part cards sit in the house list and scroll only when they must. The comparison and the one
   button always stay in view under them (`dronepart_800.png` / `_1100.png` after). The quick check has a new line: on
   an 800-high page the body drawer fits its limit and its parts scroll.
2. **The empty pod's CHOOSE A BUILDING had no gold corners.** It is that card's one main action, so it has them now.
3. **The Drone's ASCEND (when ready) had no gold corners.** It takes LEVEL UP's place at the cap, so it has them now.

**Checked and fine**
- The state language is drawn one way (ui_states.gd) and never by colour alone. Done has a tick. In use has the gold
  equipped mark (column faces, weapon track, drawer cards) or a gold pod-number pill. Next pulses, with its progress in
  words (the Base Next strip's "4 levels to go", the weapon track's "Ascend first"). Locked is a silhouette or a padlock with one requirement line ("Hangar on your
  base", "Pilot Lv.20", "Lv.20"). Final is a gold frame (the Specialty).
- SELECTED is never like IN USE. Selected is cool: the weapon track's tapped node, the Forge's recipe card, the drawer's
  picked body and the Base picker. In use is warm with a mark. Where one thing is both (Rook in the column), both signs
  show.
- Idle motion: the stars (hero aura, weapon, deck, drone, forge, Patrol header) run through `UIStates.idle`. That parks
  when the screen is left alone and stops in Battery saver. The other loops are NEXT pulses only. Buttons, tiles,
  rails and cards stay still.
- One currency per page: Hero, Base, Drone and Forge show coins only, Patrol shows Fuel, and the Weapon screen and
  mode pages show none. The drone body's crystal price stays in its drawer, red when you are short.
- One gold action a page: LEVEL UP / ASCEND / UPGRADE / CRAFT / COLLECT / START. A dark (off) main action loses its
  corners. Drawers and pickers are their own surface, with their own one gold button.
- Have -> get: "ATK +94% -> +98%" sits under LEVEL UP's price without crowding at 800 (`herolv_800.png`).
- Luna's art is used as it is. The kit draws only marks, rings and frames, and the padlock is her `ui_padlock`. The
  medallion slot only loads her file once it exists.
- Old saves: nothing new is saved. The review fixes save nothing either.
- Back: no route changed. The drawer still closes on Back first (the quick check's existing line passes).
- Touch: the kit's controls are at least 44 (squares 44, tiles 52/60, gold buttons 54-56, drawer Close 44).
- Nothing sits under a bottom bar: the Heroes, Weapon, Modes, mode and Patrol pages have no bottom bar, and their
  lowest control ends inside the screen at 800.

**Open (for Rudy / Luna, not changed here)**
- The rules disagree a little. The state language says "next = pulsing outline", and the addendum says "idle only on
  the star". The kit keeps the NEXT pulse as that state's sign: slow, low contrast, parks. The Base card now has two
  slow pulses, the Lv.5 tick on its bar and the Next strip's edge. If that reads as busy, the bar's tick can stand
  still and leave the pulse to the strip.
- A drone with no gun shows two tiles with no word under them (the job and the body's job). The gun drone's three
  tiles have words.
- Seen and left alone: the Modes Campaign banner has a small speck at its lower right corner (it was there before the
  kit). The locked hero's card line is still his description, not a requirement (open since the column review).
- The quick check prints six "Lambda capture ... was freed" messages in the Home block. The kit does not touch Home.
  It still prints SMOKE OK, but I did not trace them.
- The Home picture was covered by the "new hero joins you" moment from the test save, so the Home bottom bar was not
  seen again. The kit does not touch Home.
- No real phone touch test.

**Checks:** SMOKE OK (0 failures) and MODES OK (78 of 78) after the fixes.
