# Heroes page rebuild (7 Dec 2026)

Built from SETTLED-2026-12-07.md, section "HEROES PAGE" (and "THE PAGE GRAMMAR"), with Rudy's notes in
PHONE-NOTES-2026-12-07.md section 3. Only the Hero tab of the Heroes page changed (gear.gd). Base, Drone, Forge and
the Weapon page were not touched.
Quick check: SMOKE OK, with a new block "HEROES PAGE 7 DEC".
Pictures were taken at 480 x 960 on the PC. They are in captures_review/heroes/ (not in git):
the `before_*.png` files are today's page, the `after_*.png` files are the new one.

## What changed, top to bottom

**Title row**
- Back, HEROES and your coins only. POWER and crystals are gone from this page: one currency a page.
- The other tabs (Base, Drone, Forge) still show coins and crystals as before.

**The stage** (`after_sparks.png`, `after_ember.png`)
- It is about 45% of the screen (432 px on a 960 px screen; it was 350).
- The hero stands about 290 px tall on Luna's platform (he was about 230).
- His name, his element chip and his stars sit just above him. The element chip still opens the element sheet.
- Idle life is drawn in code over Luna's still picture. None of her art was redrawn.
  - A slower, deeper breath (1.2% instead of 0.5%).
  - An effect for each element:
    - Electric: crackling arcs and sparks.
    - Ice: frost motes drifting down.
    - Fire: embers rising from his feet.
    - Laser: four-point glints on him.
    - Void and Dark: motes slowly circling in.
- The element effect stops when the page is still for 8 s, when the page is off screen, and in Battery saver. The hero
  and the platform also stop working out and drawing anything while they are off screen (another tab, or scrolled away).
- **Not done: the floating weapon.** His weapon is part of Luna's single pose picture, so it cannot hover without new
  art. That needs Luna (the weapon as its own piece, or idle frames).

**The side rail** (one style now)
- Every button is the same 56 px lit square with a picture, and its name underneath.
- Left, under a small "COMBAT": Weapon, Loadout, Ability.
- Right, under a small "PROGRESSION": Talents, Stats, Cards.
- **Looks** is now a small round hanger in the stage's top-right corner.
- **Weapon:** the tile no longer says "Lv.10". The Weapon page shows that.
- **Ability:** it is no longer faded, and no longer shows "4/10". It has a red dot when an upgrade can be paid.
- **Loadout:** this is now the home of his **Hero Chips**.
  - Tapping it opens the chip drawer, now titled "Loadout".
  - Once kits are open (stage 13), the drawer has the three kits on top. Tap one to put it on; tap the one in use to
    rename it or save over it.
  - Holding the Loadout button still opens the kit's save / rename sheet.
  - The button shows a small "1/2" while one of his open chip slots is empty, and a red dot when a chip you own could go in.

**The info card** (`after_sparks.png`)
- The card's border is his rarity colour. The "Common hero" chip is gone.
- **The level row:** "Lv.6" and the level bar. The bar has a gold diamond every 5 levels:
  - levels he has passed are lit;
  - the next one pulses;
  - later ones are faint.
  - The star's level cap is at the end of the bar, as before.
- **Three tiles:** ATTACK, HEALTH, DEFENCE. Defence was not on the page before (the five shields Rudy read as defence
  were the Hero Chip slots). The numbers are the ones the LEVEL UP sheet already works out. A tap on a tile opens Stats.
- **One "Next:" line** shows what the next level really gives, for example "Next: +6% Attack · +5 Health at Lv.23".
  - On a milestone level, it names the perk instead.
  - At the cap, it reads "Next: ascend to ★★, cap Lv.20" in gold.
- When a level needs hero parts (from Lv.5), they show as a small have / need chip under the line, as on the sheet.
  Tapping the chip says where to find them.
- **One gold LEVEL UP** with the coin price.
  - **It levels him at once.** There is no sheet any more for a plain level.
  - Holding it keeps levelling, with the old sheet's hold timing.
  - Each level plays an energy burst on him: a ring of his element runs out over the platform, sparks rise, he swells a
    little and the platform flares. A milestone level plays a bigger burst. While you hold, the burst comes at most
    every 0.4 s (`after_burst.png`).
  - The three numbers count up to their new values, and the tile that changed pulses.
  - If you are short of coins, the price turns red.
- **When he cannot level, the button opens the old LEVEL UP sheet** (unchanged). That happens:
  - at the cap (ASCEND);
  - when he is short of coins or parts (the sheet shows what is missing and where to get it).
- ASCEND at the cap works as before, with a red dot when everything is in hand (`after_cap_ascend.png`).
- **The Quests chip is gone** from the card. See "A quest mark on his face" below.

**A hero you do not own** (`after_locked.png`, `after_locked2.png`)
- He shows no side rail and no hanger. **This fixes the bug** where his Weapon tile and Stats described the hero on duty.
- He stands as a dark shape. The platform now glows in **his** element colour (it showed the hero on duty's).
- The card shows one line (who he is; for Sparks before the first boss, "Beat the first boss (stage 10): he joins you
  free"), his shard bar with "0 / 75", and one button:
  - Recruit (to the Beacon Platform) while his shards are short;
  - Unlock (gold) once they are in.
- The card keeps the owned card's height so the grid does not jump while you tap along. The locked content sits in its
  middle.

**The grid** (`after_grid.png`, `after_filter_owned.png`, `after_filter_sheet.png`)
- **Four filter chips on top:** Element and Rarity open a small sheet ("All" plus each choice); Owned and Locked are
  toggles. Only one of Owned or Locked can be on at a time.
- **Faces are bigger:** 96 px, four to a row (they were 60 px, six to a row). Each is in Luna's rarity frame.
  - A locked hero's frame keeps its rarity colour now. Before, it was greyed and you could not tell a Legendary.
- A hero you own has "Lv.N" at the bottom of his face.
- A locked hero's face is dark, with a padlock and one line: "Stage 10" (Sparks), "Recruit", or "Unlock" in gold once his
  shards are in. His shard bar sits just above that line.
- The hero on duty keeps his cyan edge and now breathes: a soft glow of his element that parks like the other idle motion.
- **A quest mark on his face:** a small gold "!" in the corner, only when his quest ladder has a step ready. Tapping it
  opens his ladder in Quests.
- The Spotlight tag moved to the top of the face, so the bottom can carry the level or the line.
- With no filter on, the order is the same as before (Heroes.list()).

## Art slots for Luna (each loads only if the file exists; until then today's code-drawn shape shows)
| Path | Size | What |
|---|---|---|
| res://icons/rail_talents.png | 128 x 128 | the Talents rail icon |
| res://icons/rail_stats.png | 128 x 128 | the Stats rail icon |
| res://icons/rail_cards.png | 128 x 128 | the Cards rail icon |
| res://icons/rail_loadout.png | 128 x 128 | the Loadout rail icon (his chips; replaces the code shield and the kit number) |
| res://icons/rail_looks.png | 128 x 128 | the Looks hanger |
| res://icons/rail_quest_mark.png | 64 x 64 | the gold quest mark on a roster face |

- The Weapon rail button already uses her weapon side views (gear/wpn_side_<id>.png), and Ability uses her element icons.
- The element effects and the burst are code over her pictures. A painted burst ring (white, tinted per element in code)
  would match her style better if she has time.

## Not changed (on purpose)
- Every number, price and rule.
- The LEVEL UP sheet, the ASCEND moment, the Stats sheet, the ability sheet, the card book, the Looks drawer and the chip
  drawer's own workings.
- Old saves: nothing new is written to the save. The filters live only while the page is open.

## What was NOT checked
- On a phone. All pictures are from the PC, and nothing was checked by touch or by feel.
- Hold-to-level was not checked by a real finger. Smoke presses the button once, and the hold loop is the sheet's loop,
  copied.
- The element effects were not watched in motion over time. The stills show them faintly; the burst picture shows the burst.
- Battery saver was not checked by eye. The code parks every new loop through Motion.ambient, which never runs in
  Battery saver.
- A 480 x 800 phone (shorter screen) was not captured. The stage then shrinks to 380 px, and the hero keeps his size.
- The quest mark was checked in smoke only (on Sparks with a step ready). It was not captured in a picture.
- Hollow's locked silhouette shows a dark block at his feet (`after_locked2.png`). It looks like the smoke of his pose,
  drawn dark. It is not new, but worth a look with Luna.

## Review (7 Dec 2026, a second pair of eyes before the merge)
Read against SETTLED-2026-12-07.md (THE PAGE GRAMMAR, HEROES PAGE and the GRAMMAR ADDENDUM). New pictures at 480 x 800,
480 x 960 and 480 x 1100 are in captures_review/rv_heroes/ (not in git); the old page is in captures_review/heroes_now/.

**Checked and right**
- Title row: Back, HEROES, coins only on the Hero tab; the other tabs still show coins and crystals.
- The stage, the name / element / stars over him, the six rail buttons in one style (COMBAT left, PROGRESSION right),
  the hanger in the corner, the card (rarity border, Lv + bar with milestone diamonds, three tiles, one Next line,
  hero-part chips, one gold LEVEL UP with its price), ASCEND and a short-of-something level opening the old sheet.
- A hero you do not own: no rail, no hanger, a dark shape on a platform of HIS element, one line, his shard bar,
  Recruit or Unlock.
- The grid: four filters, four a row in Luna's frames, Lv on owned faces, dark locked faces with a padlock and one line.
- Luna's art is not redrawn: the effects and the burst are drawn over her pictures in code; the rail and the hanger load
  her icons once she paints them (the art slots above).
- The fight is untouched (only gear.gd and the smoke check changed). Nothing new is written to the save.
- The gold quest mark, now seen in a picture (`quest_mark.png`: Rook and Sparks with a step ready), in the face's
  top-left corner, clear of the ascend badge (top right) and the Spotlight tag (top middle).
- Quick check SMOKE OK; long check MODES OK, 78 of 78 cases.

**Fixed in this review**
1. **LEVEL UP paid the moment a finger landed on it.** The Heroes page scrolls, so a drag that started on the gold
   button (to scroll down to the grid) spent coins and levelled him before it turned into a scroll. Now a tap pays when
   the finger lifts (a scroll cancels it, as for every other button), and hold-to-level starts after 0.4 s only while
   the finger is still on the button. Smoke checks that a touch that becomes a scroll spends nothing.
2. **On a short phone (480 x 800) the hero was too big for his stage.** The stage shrinks to 380 px there, but he kept
   his full 290 px, and Sparks' raised blaster and Blaze's fist ran over the element chip (a button) above them. He now
   scales with the stage below the 960 screen (about 255 px at 800); at 960 and taller nothing changes
   (`sparks_800.png` before, `fix_sparks_800.png` after; `locked_800.png` / `fix_locked_800.png`).
3. **The duty face in the grid breathed.** The grammar addendum keeps idle motion on the star only (faces and buttons
   are still until touched), so his element glow round the frame is now still.
4. **Battery saver showed more than the ring.** The hero's small swell on a level-up still played; now only the ring.

**Still open (for the follow-up or for Rudy)**
- The LEFT COLUMN change (SETTLED, "HEROES PAGE, CHANGE") is not in this build; it follows this merge as planned. At
  480 x 960 the grid starts at the bottom edge, so the page scrolls to reach it: the left column fixes that.
- The SELECTED state of the addendum (lit frame + a slight lift, cool light) is not built: in the grid the hero on duty
  is edged in cyan (cool) and the one you look at in white, while the addendum wants IN USE warm and filled. Best done
  with the left column, the same in every menu.
- A locked hero's card line is his short description, not a requirement; the requirement is his shard bar (or "Stage 10"
  for Sparks). The card keeps the owned card's height, so it has empty room above and below.
- A tap now levels on release, not on the landing finger (fix 1); not felt on a phone.
- Everything the builder listed as not checked is still not checked: a phone, a real finger, Battery saver by eye, the
  effects in motion over time, Hollow's dark block at his feet.
