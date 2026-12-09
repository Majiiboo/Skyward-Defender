# Heroes page: the refinement pass (8 Dec 2026, key "heroes1")

This builds the seven Heroes rows Rudy approved in DESIGN-DECISIONS.md 0.1 (R1 to R7), and nothing else.
The left column, the stage and the right rail stay where they were. It is a refinement, not a redesign.

- No price, stat or drop rule changed.
- Nothing new is written to the save. Old saves open as before.
- Quick check: **SMOKE OK**, with a new block called "HEROES1". Three older checks were updated (see the end).
- Long check: **MODES OK: 78 of 78**.
- Touch check: 0 small controls at 960 and 1100. At 800 one, in Settings (not this work, see "Not mine").
- Pictures: captures_review/heroes1/ (not in git), 16 of them, taken inside the real Home with its bottom bar
  at 480 x 800, 960 and 1100.
- Not pushed. Two commits on the branch: R1 alone, then R2 to R7.

## R1. Looking at a hero is not the same as flying him

**Before:** tapping a hero you own put him on duty at once. You could not look at Sparks' weapon without
swapping your fighter.

**Now:**
- A tap on a face (the column, the All heroes drawer, a link from Home or Quests) only **shows** him.
- A small dark **Equip** pill sits beside his element and stars. One tap, free, no question. It is never gold.
- The hero who fights shows the gold tick and the words **On duty** in that place instead.
- Weapon, Stats, Ability, Loadout (hero chips), Cards, Looks and the big figure all follow the hero you are
  looking at. Level him, upgrade his weapon, fit his chips: it all goes to HIM, and your fighter is untouched.
- Home, fights and every other page only ever see the equipped hero.
- Opening Heroes always starts on the equipped hero.
- Unlocking a hero shows his moment with one gold button, **EQUIP**, and a quiet "Later". He is not put on duty
  by himself any more.
- Picking a Look does not equip its hero.
- Applying a saved kit still equips the kit's hero (unchanged).
- The wingmate is still tied to the equipped hero.

Pictures: `heroes1_1_equipped.png` (On duty), `heroes1_2_viewed_real_tap.png` (Sparks in view, Rook still wears the
tick; reached by a real press and release sent through the window, the log says "view sparks, on duty rook").

**How it is kept safe.** The page hands the sums a COPY of the save with the viewed hero in the duty seat. That
copy carries a mark, and the page's save function refuses anything with that mark, so it can never be written
back. Every write names its hero. One function on the page changes who is on duty (`_equip_hero`).

**One choice I made:** Home's new-hero moment has the button "FLY WITH HIM". Pressing that is asking for him, so
it still equips him. Every other link only shows the hero.

## R2. A bigger hero who does not jump

- At 960 and taller he grows with the stage, up to 1.16 times his old size: about 335 px tall at 960 and at 1100, with
  the bottom bar there (`heroes1_1_equipped.png`, `heroes1_7_equipped_1100.png`). He was about 290.
- At 800 he is the size he was (`heroes1_6_equipped_800.png`, `heroes1_10_viewed_800.png`).
- Wide poses stop growing at 320 px across, so they stay between the faces and the rail
  (`heroes1_8_solstice_960.png`, `heroes1_13_berg_960.png`, `heroes1_14_cinder_960.png`). Nobody is made smaller
  than before: a wide hero only grows less. I used 320, not 330: the gap is 344 and at 330 Solstice's wing touched
  the lit edge of a selected face.
- The card is now the same height for LEVEL UP, ASCEND and MAX, so the hero and his name stay put when you
  switch between heroes. Before, Rook (Ascend) stood 28 px lower than Sparks (Level Up).

## R3. A quieter platform

All tint and code. None of Luna's pictures changed.
- The pool under his feet is tinted darker (dark metal instead of a bright pool of his colour).
- His element's light is softer and pooled under his feet. The glow that climbed his legs is gone.
- The outer ring is soft (it was the brightest thing on the stage). No shimmer on the rings.
- Half the beads, moving slower. The light column is nearly gone.
- A dark veil of the background colour sits over the sky behind him, fading out to nothing at its edges, so the
  planets and lines behind him are darker and greyer.
- Battery saver gets a plain flat veil.

## R4. Thin borders on the faces

- A thin border in the rarity colour replaces the heavy metal frame, in the column and in the drawer. The
  portrait now fills nearly the whole tile. Luna's frame pictures stay in the repo, unused. Her portraits are
  untouched.
- **Viewed** = a selection-blue outline outside the border, with a dark gap between, on a small lift and halo.
- **Equipped** = the gold tick. The warm gold fill round the frame is gone: it looked like a Legendary border.
- Both show together on the equipped hero in view (`heroes1_5_allheroes.png`, Rook).
- Every locked face gets one dark treatment: the same dark tint, then a grey veil. No per-hero colour.
- The Spotlight mark is a small soft-gold pill on the top edge. No pink.

**For Rudy:** the Spotlight word is still 11 px. The kit says nothing under 11 on a phone, so the mark got smaller
through its pill (about 58 x 13, it was 66 x 18 and 71 x 20 in the drawer), not through its letters. If you want it
half again, the honest way is a small icon without the word.

## R5. The card says two things on two lines

- **"Lv.17 gives +5% Attack · +3 Health"** in green: what this level buys.
- **"Milestone Lv.20: Damage boost +4%"** in gold: the next milestone.
- At the cap: "Lv.20 is his cap at ★★" and "Next: ascend to ★★★ · cap Lv.30".
- The part a level asks for sits beside the first line with its picture and have / need. A tap opens the
  existing "Where to find it" sheet. Its touch area is 50 tall.
- The card's border is 1 px in a softer mix of the rarity colour (it was 2 px at full colour), with a fainter glow.

**Not done:** the row says "the same card on Heroes, Base, Drone". I changed the Heroes card only. Base and Drone
live in their own files and were not in this task.

## R6. Ascend as an achievement

- The ASCEND button no longer has the light sweeping across it while it waits. LEVEL UP keeps its sweep.
- Pressing ASCEND opens the sheet, which now reads as a preview: **YOU GET** (level cap 20 → 30, Attack, Health,
  Defence now → after, the star and its perk) and **YOU NEED** (shards, parts, coins as have / need; a tap on one
  says where to get it). Nothing is spent by opening it (`heroes1_9_ascend_preview.png`).
- YOU NEED moved into the sheet's foot, right over the gold button. On an 800 phone it was under the fold
  (`heroes1_15_ascend_preview_800.png`).
- After the Ascend, the moment that was already there plays (`heroes1_3_ascend.png`). It now names the cap as
  it was and as it is. A tap closes it after its first beat (0.9 s). No new animation system.

## R7. A locked hero's card leads with how to get him

In this order (`heroes1_4_locked.png`, `heroes1_12_locked_800.png`):
1. "Collect 160 shards to unlock him", and his shard bar.
2. Where the shards really come from, read from the game's own rules: "the Recruit Beacon, by chance (0.5% an
   open) or its Marks shop, your pick (5 for 6 Marks)". Before stage 11 it says when the Beacon opens.
3. His flavour line, smaller and quieter.
4. The button reads **"To the Recruit Beacon"**. It names the place. It does not promise the hero.

Sparks before the first boss still says "Beat the first boss (stage 10): he joins you free". Once the shards are
in, the lead line says so in gold and the one button is Unlock.

## What I checked

The HEROES1 block in the quick check covers, on the real page:
- browse Sparks while Rook is equipped, then leave: Rook is still equipped in the save;
- level Sparks and upgrade Sparks' weapon while Rook is equipped: Sparks gets both, Rook is untouched, each is
  paid once;
- not enough coins on a viewed hero: nothing is bought, nobody changes;
- Weapon, Stats, Ability, Loadout, Cards, Looks and the Level sheet each open for the viewed hero, and coming
  back keeps him;
- a restart: the save says Rook, the page opens on Rook, Sparks kept his levels;
- a saved kit equips its hero;
- a fight started from Home uses Rook with Rook's weapon;
- unlocking offers Equip and does not equip;
- the Equip button is not gold and has a 50 x 50 touch area;
- the card is the same height in three states; the size rule; the width limit; the part chip; the Ascend
  preview spends nothing; the locked card's order and wording.

## What I did NOT check

- A phone. Nothing here ran on a real device.
- Sound.
- A real finger: the "real tap" is a press and release sent through the window on the PC.
- The Looks drawer, the Weapon page and the Stats sheet were opened for a viewed hero by the quick check, but I
  did not look at pictures of each one for a viewed hero.
- Reduce motion and Battery saver on this page were not looked at.
- The touch check opens Heroes on the equipped hero, so it never sees the Equip pill or the part chip. Those two
  are measured in the quick check instead.

## Small things to know

- **The Star Chart:** it is its own page. If you were looking at a hero who is not on duty, coming back shows
  him again.
- **The Forge:** crafting hero shards still pays the EQUIPPED hero, as before.
- **Older checks I updated** because R1 and R5 made them wrong: "a tap on a face puts him on duty" (now: only
  views; Equip puts him on duty), "unlocking puts the page on him" (now: in view, with the Equip offer), "back in
  the column a face puts its hero on duty" and "one Next line" (now two lines).
- **capture.gd** got two small options, CAP_ON and CAP_AT, to call a hook on a page shown inside Home.
  tools/dev/save_heroes1.json is the save the pictures use.
- **Not mine:** at 480 x 800 the touch check lists Settings > General at 186 x 50 "looks 186 x 40". I did not
  touch Settings.

## For Rudy to decide

1. Equip beside the stars: right place, or would you rather have it under the hero?
2. The Spotlight mark: keep the word at 11 px, or a small icon?
3. Is the platform quiet enough, or too quiet? Two numbers set it (`QUIET_POOL`, `QUIET_VEIL` in gear.gd).
4. "FLY WITH HIM" on Home still equips. Keep, or make it "SHOW ME" like the other links?
