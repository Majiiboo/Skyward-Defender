# REVIEW: the Weapon page rebuilt (7 Dec 2026, from SETTLED-2026-12-07.md "WEAPON PAGE")

You open this page from the Weapon tile on the Heroes page. It now has three bands, top to bottom, and each band does one job.

## What changed

1. **The stage (top, about 40-45% of the screen).** The stage stays put and no longer scrolls away. The weapon is drawn
   bigger. It floats up and down by 3 pixels, and every five or six seconds a band of light runs along it. Under the
   weapon is the shot's name, e.g. "Laser bolts ›". Tap the name to open a small drawer that says how the weapon fires.
   (That used to be the separate "How it fires" card.) Preview stays in the top-left corner. The Mastery button is now
   a small icon with "0/5" in the top-right corner.
   The floating and the light band stop when the screen is left alone, when the page is off screen and in Battery saver.
2. **The sockets (middle).** These are the same chip slots as before, in one quieter row: your weapon's three hex
   slots, then the round "Any chip" slot.
3. **The track (below).** Lv.5, 10, 15, 20, 25 and 30 are dots on one line, and the Specialty is the last dot. The line
   lights up as far as the weapon's level. Each dot shows its state in the same way as everywhere else:
   - done: filled in the element colour, with a tick;
   - in use (its chip sits in a slot): filled, with a glowing ring;
   - next: an outline that pulses, with "3 Lv. to go" under it ("Ascend first" when the level cap is in the way);
   - locked: dark, with a padlock.
   Lv.10, 20 and 30 are the chip steps, drawn as bigger hexagons.
   Tap any dot: ONE panel under the track shows its name and what it does. A reached chip step that is not in a slot
   gets a FIT button. Any locked step gets **Preview**. Lv.15 also shows its "Ability wait -5%" bonus.
4. **Preview a locked step.** This opens the fight window you already know, with the weapon at that step's level and
   that step fitted. The Specialty's Preview shows the final form: Lv.30, its best shape, the capstone and the
   Specialty firing. Nothing is saved.
5. **The Specialty** is the gold end of the track, with Luna's own Specialty picture from the fight (Rook's target
   mark, Sparks' coil, Frost's globe, and so on).
   - Until it is earned, the picture is a dark shape on dim gold, with a small padlock.
   - Once it is earned, it shows in full colour with a slow gold shimmer.
   - The first time you open the page after earning it, a "SPECIALTY UNLOCKED" moment plays, then its dot swells and
     sends out a gold ring.
   It is gold now, not red: the chip colour for the Specialty was the red Mythic colour, and is now the Legendary gold.
   It still counts as Mythic inside the game: no price or rule changed.
   Its socket shows the same picture.
6. **One gold button.** ATK, the "Strong here" pill and the price now sit in one line just above UPGRADE.
7. **The Mastery drawer** now holds only mastery, the level-cap line and Reset. The Lv.5/15/25 steps moved onto the
   track, and "how it fires" moved behind the caption.
8. **Arc's Specialty is renamed** from "Tesla Coil" to "**Storm Pylon**", so it no longer shares a name with Sparks'
   Tesla Coil. Its line now says "A pylon beside him..." instead of "A coil beside him...". What it does is unchanged.
9. **Ready for Luna's art (nothing extra shows until a file exists):**
   - `gear/wpn_side_<hero>_final.png`: the fully upgraded weapon. It shows as a faint ghost over the end of the track,
     and becomes the stage picture once the weapon is Lv.30.
   - `gear/wpn_side_<hero>_<look>.png`: a weapon look. It is used on this page and on the Weapon tile while the hero
     wears that look. The game tries the colourway first (e.g. `neon_red`), then the theme line (`neon`).
   - `fx/special/icon_<hero>.png`: a Specialty picture painted for this page. Ember, Cinder, Tusk, Prism, Arc,
     Solstice and Berg have none, so their dot shows a gold star drawn in code until then.

No number, price or rule changed. Old saves work as before: nothing new is saved.

## Pictures (captures_review/weapon/ in this worktree, 480x960)
- Before: `before_lv10.png`, `before_lv17.png`, `before_lv30.png`.
- After:
  - `after_lv10.png`: Lv.10 at the cap, Lv.15 says "Ascend first".
  - `after_lv17.png`: the next step pulsing, "3 Lv. to go".
  - `after_lv30.png`: everything done, the Specialty earned and gold.
  - `after_spec_moment.png`: the one-time SPECIALTY UNLOCKED moment.
  - `after_tap_spec_locked.png`: the locked Specialty tapped, with its panel and Preview.
  - `after_preview_spec.png`: the final form firing in the Preview window.
  - `after_fire_drawer.png`: the drawer behind the caption.
  - `after_mastery_drawer.png`: the slimmed Mastery drawer.
  - `after_sparks.png`: twin pistols.
  - `after_arc_spec.png`: Storm Pylon with the star stand-in.
  - `after_lv17_short760.png`: a short phone. The stage stays put and the track scrolls.

## Checks
- The smoke check prints SMOKE OK. It has a new WEAPON PAGE block: the stage is fixed and about 40%, the track's
  states, the tap targets, the one panel, a Preview's level and chips, the Specialty's final form, a Preview leaves the
  real save alone, the slimmed Mastery drawer, the gold colour, no two Specialties share a name, and the pictures.
- The old "round5" check, which looked for the Lv.5/15/25 steps in the Mastery drawer, now looks for them on the track.

## Not checked
- Nothing has been tried on a phone: the feel of the hover and the light band, the size of the tap targets on the
  track (each dot has a 60 px wide target), and the frame rate while the track pulses.
- The page inside Home with the bottom bar showing. It was captured as the Heroes scene on its own.
- The drawers' blurred background. In the captures, the Mastery and fire drawers show the Heroes page blurred behind
  them, not the weapon page. They are opened in the same frame as the page, so this is probably a capture-only effect.
  I did not check whether the old drawer did the same. Worth one look on the phone.
- The long modes check was not run. The fight only sees the new name "Storm Pylon".
- Earning the Specialty by really ascending a hero and then opening the page. It was tested with a save that marks it
  as new.

## Review (7 Dec, a second look before merging)

I merged this work on top of main, ran the smoke check and took fresh pictures (480x800, 480x960 and 480x1100, a save
with hints off, in captures_review/rv_weapon/). I compared them with the old page (captures_review/heroes_now/weapon_screen.png).

**Settled points: all done.** The stage stays put and takes 40-45% of the screen. The weapon is bigger, with the shot
name under it. The sockets are one row. The track shows Lv.5 to 30 and the Specialty, in the done / in use / next /
locked looks, with the milestones bigger. The Specialty is a gold end node with Luna's picture, dark until earned, and
it has its moment. Arc's Specialty is renamed Storm Pylon. Preview works on any locked step. Weapon looks and the final
form picture load once Luna paints them. None of Luna's art is redrawn: the code draws only the track and a stand-in star.

**Fixed in this review:**
1. **Show the value before spending** (the grammar addendum). The gold button said only "UPGRADE", so you could not see
   what the next level gives. It now says "UPGRADE · ATK +108%", with today's "ATK +102%" just above it. The smoke
   check tests this.
2. **The Specialty lighting up in Battery saver.** Its swell and gold ring only redrew while the idle pulse ran, so in
   Battery saver nothing showed. The node now redraws itself while it lights up.
3. **FIT on a Specialty with no slot.** A hero at Legendary whose weapon is still under Lv.10 has no open slot. His
   Specialty panel offered FIT, which then failed in the chip drawer. It now says "Slot at Lv.10".
4. Two comments in battle.gd still called Arc's Specialty "Tesla Coil". They now say Storm Pylon.

**Checked and fine:** a Preview is a deep copy, so the real save is never changed. Old saves work, and the first look
does not mark old steps as NEW. The Specialty moment plays once. Upgrading on the page never shows two moments at once.
Back and the drawers work as before. The fight only gets the new name. The hover and the light band are an ambient
loop, so they stop in Battery saver, off screen and when the screen is left alone.

**The blurred Heroes page behind the drawers:** this only happens in the captures. I opened the Mastery drawer 0.6 s
after the page (`mastery_late.png`), and the weapon page showed blurred behind it. Phones show no blur anyway.

**Left as they are (small, for Rudy to judge):**
- On a tall phone (1100) there is an empty band between the track and ATK. It looks fine, just airy.
- The Mastery icon has a red dot in the stage's corner. The grammar keeps the top half clear except for one rail, but
  the addendum says "secondary, never hidden", so I kept it.
- A twin-pistol hero's final form picture (`_final`) will be drawn twice, like his side view. Luna should paint it as one pistol.
- Locked track steps show a padlock, the level, and the step's name and Preview on a tap. The Specialty also shows a
  dark silhouette.
- Still not checked on a phone: how the hover and the pulse feel, the tap sizes, and the frame rate.
