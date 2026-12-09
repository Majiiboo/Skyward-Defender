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

## Review (behaviour and save integrity)

A second, independent pass over R1 only ("looking at a hero is not flying him"), done to break it: could a hero
you only look at leak into the save, a fight, Home, a kit or the wingmate, and could a purchase land on the wrong
hero or be paid twice.

**Result: R1 holds. Four things were wrong or weak and are fixed. SMOKE OK, MODES OK: 78 of 78, touch check 0 small
at 960 and 1100 (800: the same Settings button as before, not this work).**

### How it was tested
- I read every place the page writes the save (about 45) and checked which hero each one names.
- A test script pressed every buy and equip path with one hero in view and another on duty, and after each press
  listed every value in the save that had changed. Nothing changed for the equipped hero in any of them:
  level, DEF, Ascend (card and sheet), weapon level, weapon chips, hero chips, ability, looks, cards, unlock.
- Each cost was taken once (coins, shards, crystals compared before and after).
- A real fight was started after browsing: it flew the equipped hero with his own weapon level.
- The real Home was opened, Heroes entered from the bar, a hero browsed, Home entered again: Home, the save and
  the hero figure were the equipped hero's (`rv12`, `rv13`).
- An old save (the gear layout of before each hero had his own weapon, a kit without a hero in it) opens, a hero is
  browsed and upgraded, the old kit is worn: fine.

### Fixed
1. **A kit saved while looking at another hero saved the wrong hero.** In Sparks' Loadout drawer, "+ Save" stored
   Rook (the one on duty) and marked that kit "in use". Before this pass the same taps gave a Sparks kit, because
   looking at Sparks used to equip him. Now a kit saved from the page holds the hero **in view** and his weapon. If
   he is not on duty the kit is not marked "in use" (a tap on it puts him on duty, as kits always did), the button
   reads **SAVE WITH SPARKS** and the note says "Loadout 1 saved with Sparks". With the equipped hero in view
   nothing changed (`rv7_viewed_kitbox_960.png`).
2. **A paid weapon level could be lost.** Two old functions (merging spare gear copies) re-read the page's weapon
   from the save, which is the equipped hero's. With Mirage in view and Rook on duty (both carry a sidearm), the
   next save wrote Rook's weapon level over Mirage's: Mirage went from Lv.3 back to Lv.2 in my test. No button
   reaches those functions today (the Gear sub-tab is gone), so no player lost anything, but it was one line away.
   Fixed, with a check.
3. **A link to a hero arrived a third of a second late.** Coming back from the Star Chart (and from Home, Quests,
   the Store, the Recruit Beacon), the page first showed the equipped hero and switched 0.35 s later. A LEVEL UP
   sheet opened in that moment kept the first hero's face and spent on the second. Now a linked hero you own is in
   view from the first frame, and if you have already tapped another face the link no longer overrides you
   (`rv14_link_owned_960.png`).
4. **The level sheet now spends only for the hero it shows.** If the hero in view ever changes under an open
   sheet, its button does nothing (belt and braces for point 3).

### Checked and found right (no change)
- The copy of the save used for the sums can never be written: it is marked, and the page's save refuses it.
- The Weapon page, Stats, Looks, Loadout and the Level sheet follow the hero in view (pictures `rv3` to `rv8`).
- Equip pressed with a real tap: the tick moves, "On duty" replaces the button (`rv9_equip_pressed_real_960.png`).
- Unlock: he joins, Rook stays on duty; EQUIP in his moment puts him on duty.
- A locked hero in view: LEVEL UP, DEF, the ability and Equip do nothing.
- Home's "FLY WITH HIM" equips (`rv16`); a link to a locked hero shows his card (`rv15`).
- Wingmate: tied to the equipped hero (the feature is switched off in the game anyway).
- The Try window on the Weapon page uses the hero in view and writes nothing.
- Quests and stats: one "upgrade" counted per upgrade, whoever it was for.

### New checks in the quick check (HEROES1 block)
Same weapon class on the viewed and the equipped hero; the gear merge; parts bought with crystals while the view
moves; DEF, ability and Ascend in the sheet; a sheet whose hero is no longer in view; hero chips; weapon chips;
looks; the three kit cases; a locked hero; unlock then EQUIP; the Star Chart round trip (in view from the first
frame, next visit on the equipped hero); the real Home round trip; an old save. I undid fixes 1 and 2 on purpose
and the checks failed, so they do test what they say.

### Not checked
- A phone, a real finger, sound.
- The fight was started by a script, not through the FIGHT button with a finger. The long check (78 fights) passed.
- Dev mode (it "owns" every hero) was not walked through.
- An element trial's borrowed hero together with browsing on this page.
- The Ability sheet and the Cards book for a viewed hero were opened by the quick check; I took no picture of them.

### For Rudy
- **Kits:** is "a kit holds the hero you are looking at" what you want? The other choice is "a kit always holds
  the hero on duty". I chose the first because it is what the same taps did before R1.
- **The Forge tab** talks about the hero on duty ("Rook's"), also while you look at Sparks on the Hero tab. It names
  him, and no recipe makes hero shards any more, so nothing can go to the wrong hero. Say if it should follow the
  hero in view instead.
- With a locked hero in view, the old (hidden) weapon button would still upgrade the equipped hero's weapon. No
  button on today's page reaches it.

Pictures: captures_review/rv_heroes1a/ (16, not in git).

## Review (visual and device)

A third pass, on the look only (R2 to R7): every hero on every screen size, measured and looked at, inside the real
Home with the bottom bar.

**Result: the look holds. Three things were wrong and are fixed. SMOKE OK, MODES OK: 78 of 78, touch check 0 small at
800, 960 and 1100.**

### How it was tested
- A new tool, `tools/dev/heroes_probe.gd`, opens the real Home on Heroes, puts each of the 18 heroes in view and
  measures the PAINTED part of his picture against the faces, the rail, his name row and the card. It also takes a
  picture of each. Run at 480 x 800, 960 and 1100, once with everybody owned and once with 16 heroes locked.
- I looked at all 18 owned heroes on all three screens (as sheets of 18, the wide ones also full size), the 16
  locked heroes on the 800 screen as a sheet (the 960 and 1100 locked ones were measured, one looked at), and about
  25 pictures of sheets and states.
- The same tool presses nothing but measures every finger area in five states the normal touch check never opens:
  a viewed hero, a locked hero, the All heroes drawer, the Ascend sheet.

### What the numbers say
| | 800 | 960 | 1100 |
|---|---|---|---|
| Rook's height | 242 (as before) | 332 | 336 |
| Tallest (Patch) | 248 | 340 | 345 |
| Widest (Solstice, Berg, Cinder, Ember) | 268 | 320 | 320 |
| Nearest a pose comes to a face's blue outline | 28 | 2 | 2 |
| Nearest a pose comes to a rail square | 32 | 6 | 6 |
| Gold button's foot to the bottom bar | 1 | 3 | 38 |

- **No shift.** His feet, his name and the card's top are at the same height, to the pixel, for all 18 heroes, for
  LEVEL UP, ASCEND and a locked hero, on all three screens.
- **No overlap** with the faces, the rail, his name row or the card, for any hero on any of the three screens.
- The four widest heroes stop 2 px from the selection outline of a face. It is not a touch, but it is close: at
  1100 Ember's wing tip sits right beside his own lit face (`rv_heroes1b/all/h1100_ember.png`). Solstice cannot be
  made narrower without making him smaller than he was before this work (he was already 320 wide).

### Fixed
1. **The "1/2" mark on the Loadout square sat on the word "Weapon" above it.** Clearly on an 800 phone, touching at
   960. It was there before this work; the bigger look made it easier to see. It now sits inside its own square.
2. **The four filter chips in the All heroes drawer were 44 tall to a finger** (Element, Rarity, Owned, Locked), on
   every screen. Now 50. Nothing moved; only the finger area grew.
3. **The part chip on the card ("20/1") was 48 tall to a finger on an 800 phone.** The stat tiles sit 7 px over it
   there and took the rest. Its finger area now leans down into the free row under it: 50 on every screen.

### Looked at and found right (no change)
- **R3, platform and sky:** each element still reads at a glance: blue (Laser), green (Electric), pale blue (Ice),
  purple (Void), red-violet (Dark), dim amber (Fire). Fire is the faintest of the six.
- **R4, the faces:** all five rarity colours read on the thin border. "Viewed" is never mistaken for a rarity: it is
  a second ring outside the border with a dark gap, on a lit plate. I checked the two risky cases: a Rare hero (his
  border is blue, close to the selection blue) shows two rings when viewed and one when not; a Legendary hero on duty
  and in view (Berg) shows a gold border, the blue ring and the gold tick, three different things.
- **Locked faces:** all ten in the drawer look alike, Ember included. The left column only holds heroes you own.
- **R5, the card:** the two lines and the chip fit on all three screens for all 18 heroes.
- **R6:** the waiting ASCEND button does not move (I compared frames 1.6 s apart: not one pixel changed). The
  moment cannot be skipped in its first 0.9 s and can after that, by a tap or Back (now a check).
- **R7:** a locked hero's card fits over the bottom bar on all three screens, for all 16 locked heroes.
- **One gold button** on each state: LEVEL UP or ASCEND on the card, ASCEND in the sheet, none on a locked card until
  his shards are in.

### Not checked
- A phone, a real finger, sound. The "real tap" is still a press and release sent through the window on the PC.
- Only each hero's first look. His star looks and skins have other pictures; the width limit covers them on 960 and
  taller, but I did not look at each one.
- Battery saver and Reduce motion on this page.
- The Base and Drone cards (R5's "same card on Heroes, Base, Drone") are still not done. Not in this task.

### For Rudy
- **R8 is not in this build.** You approved the "Crew Shelf" column after this work was handed out. The left
  column here still has R4's thin-border squares. R8 replaces them; it is its own job.
- **Spotlight mark:** still the word at 11 px on a small soft-gold pill (58 x 13, it was 66 x 18). That is about
  two thirds of the old one, not half. Half needs an icon instead of the word. On an 800 phone the pill touches the
  "Lv" tab of the face above it.
- **Fire's platform** is the quietest of the six. Say if you want it a touch warmer.

Final pictures for the outside reviewer: captures_review/heroes1_final/ (9 pictures and a before/after sheet against
captures_review/heroes02). My working pictures: captures_review/rv_heroes1b/. Neither folder is in git.
