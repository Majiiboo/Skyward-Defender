# Heroes sweep, 2 December (the Heroes page, kits, the card book, the weapon ladder)

One area of the "go over everything" sweep: the Heroes page and what opens from it. Five reported bugs
were checked one by one (all five were real and are fixed), four open items were built, and three more
problems found on the way were fixed. Smoke: SMOKE OK (0 failures), with two new checks (one of them builds
the real Heroes page). Pictures: captures_review/sweep_heroes/ (a made-up save: Rook Lv.6, his weapon just
at Lv.10, 3 shards).

## Bugs reported (all five real, all fixed)
1. **A saved kit never brought its hero back** (loadouts.gd). The kit wrote the hero down, but reading a
   kit dropped him, and saving or renaming any kit wiped the hero from the other kits too. Before: tap kit 1
   (saved with Rook) while Sparks flies: weapon and drone switch, Sparks stays. After: Rook is put back on
   duty, and the page shows him at once (showcase, roster, panel, Weapon tile).
   On the way: **a kit kept only the old turret mounts, not the base.** The sheet promises "Hero, weapon and
   base in one tap", but since the base replaced the turrets a kit did nothing to the base. A kit now saves
   the buildings on the four pods and puts them back (only buildings you still have, on pods that are open;
   a building it moves swaps pods with the one it pushes off, so nothing is lost; a pod the kit left empty
   keeps what stands on it). Kits saved before this keep working; save them again to add the base.
2. **Unlocking a hero left the page on the old hero** (gear.gd). He went on duty but stayed a black
   shadow, and the Weapon tile and Weapons page still showed the old hero's weapon, so an UPGRADE there
   could level the wrong weapon (or charge coins for nothing). After: the page switches to him exactly as a
   tap on an owned hero's face does.
3. **Holding the Loadout square with no kit in use opened "Loadout 0"** (gear.gd). It showed the third
   kit's name, and SAVE said "saved" while storing nothing. After: it opens kit 1. "Rename only" is hidden
   on an empty kit (nothing to rename; SAVE names it).
4. **The Weapons page's UPGRADE could look lit and do nothing** (gear.gd). It copied a hidden button's state
   that was only updated elsewhere. After buying a mastery step or a chip that left you short, the gold
   UPGRADE stayed lit and a tap did nothing at all. After: it is worked out from your coins every time, and
   a chip bought in the drawer updates it (and the red coin price) at once.
5. **The Star Chart's Back went to Home instead of Heroes** (gear.gd). After: Back returns to the Heroes tab,
   like the Forge and the Research Lab.

## Built
1. **The ability hint comes when it is useful.** "Spend his shards to power up his move" used to show on
   the first visit after stage 2, when nobody has shards. Now it waits for the visit on which he can pay
   his next ability upgrade.
2. **LEVEL UP shows its price.** The Heroes page's gold button now reads LEVEL UP, a coin and the number,
   the same way the LEVEL UP sheet does (a touch paler when you are short). At the cap it still says ASCEND.
3. **The Ability square says what it costs.** While nothing is bought and he cannot pay yet, the square
   shows his shards against the first price ("3/10") instead of three empty dots. In the Ability sheet the
   shard count is now "have/need" in green or red, a tap on it opens "Where to find it" (every place shards
   come from), and the line under the button says "7 more shards. His hero quests give them." When he can
   pay, it still says "Shards also pay for Ascend."
4. **NEW chips in the card book and on the weapon ladder** (the gold chip the other pages use):
   - Card book: a card that opens (a hero level, a Star Chart star, the drone, the Core Pulse) wears NEW on
     its tile, on its sub-tab (in place of the count) and on the Cards square of the Heroes page, until you
     tap the card. Each hero has his own list; the first look at a hero's book counts everything already
     open as seen, so an old save (or a hero who just joined) is not covered in chips.
   - Weapon ladder: when his weapon reaches a row (Lv.10, 15, 20, 30, or his Specialty at Legendary), the
     Weapon tile wears NEW; opening the Weapons page shows NEW on that row for the visit and clears the tile.
   - Saved in "new_seen" like every other NEW chip (Unlocks.news), lists "card:<hero>" and "wstep".

## Also fixed on the way
- **NEW chips showed through pop-ups.** The kit lifts its NEW chip above everything, so the chip on the
  Cards square floated over the Weapons page's weapon picture, and chips showed through the dimmed
  background of every sheet. Every NEW chip on the Heroes page (tabs, roster faces, Looks, Cards, Weapon
  tile, the ladder) and in the card book now stays under pop-ups. Other pages still have it: see below.
- **The Heroes page left pieces behind on every visit** (a small memory leak): a hidden "choose a gear"
  grid from before the heroes, rebuilt with six tiles on every tap and never freed, and one unused name
  label. Both gone; measured: one visit used to leave about 150 objects behind, now none (three visits
  in a row, then the page with its Weapons page, card book and Loadout sheet opened: nothing left).

## Rejected
- None. All five reported bugs were real.

## Not checked
- On a phone (only 480 x 960 pictures on the PC), and nothing by hand in a real playthrough.
- The pictures do not show a kit switching heroes or the base (checked by smoke only), the Loadout sheet,
  the Star Chart's Back (checked by reading the code and a smoke check of the code), or a hero being unlocked
  (the confirm box cannot be pressed in a test; the fix is the same call a tap on an owned hero makes).
- The long check (modes_check.gd) was not run: nothing in the fight was touched.
- Luna's Rook Neon Runner renders were not looked at: that is the lead's job in this session.

## For other areas (not my files)
- ui_kit.gd `UIKit.pin_new` sets `p.z_index = 3` on the NEW chip. That lifts it over any sheet or page
  opened later on the same screen (Home, Store, Modes NEW chips under a pop-up's dim). Suggested: drop that
  line (the chip is the host's last child, so it already draws over the host); check that no chip that hangs
  over its card's edge gets covered by the next card.

## Small questions for Rudy
- Kits now carry the base. Fine, or should a kit leave the base alone?
- The weapon ladder's NEW goes as soon as the Weapons page is opened (it is shown for that visit). Fine, or
  should it stay until the new chip is fitted?
