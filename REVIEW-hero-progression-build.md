# Hero progression: the build (HERO-PROGRESSION-PLAN.md, section 13)

Balance is on hold (Rudy, 4 Dec): each step is built with the plan's first numbers, then checked to
keep the game working. No balance runs, no retuning.

---

## Step 1: Rarity and stars are separate (4 Dec)

**What changed for the player**
- Each hero has a **rarity**: how rare he is to find. It never changes. The 12 heroes follow the plan's map:
  Rook and Sparks Common; Patch, Tundra and Inkwell Uncommon; Orbit, Frost, Mirage and Blaze Rare;
  Hollow and Nyx Epic; Ember Legendary.
- **The star ladder shows only stars now:** gold ★ to ★★★★★, then "Red ★" to "Red ★★★★★". Common, Rare,
  Mythic and the other rarity words no longer name a star. This applies to every place that showed a
  star name: the hero page chip, the Level Up sheet, the Ascend moment, the drone's star chip, the
  Specialty rule ("Unlocks at ★★★★★") and the "Raise any hero to 5 stars" achievement.
- **The rarity frame:** each roster portrait has a ring in its rarity colour. It is a little bolder than
  before (2.2 px, 90% opacity). The ring of the hero on duty stays cyan, and the hero you are looking
  at stays white. The hero page shows two chips: his stars (gold or red), then "Rare hero" in the
  rarity colour.
- **Arrive-with stars:** Common and Uncommon heroes start at 1 star, Rare and Epic at 2, and Legendary at 3.
  Every hero still starts at Lv.1.
- **The rarity edge:** a rarer hero gets a small bonus to attack and health. It is largest when he arrives
  and shrinks in a straight line to red 5: Uncommon 4 to 1%, Rare 7 to 2%, Epic 11 to 4%, Legendary 13 to 5%.
  Common heroes get no edge. The edge is always smaller than the +20% element bonus. The power number
  on the Heroes page and the ATK line include the edge.
- **Nothing new on the fight screen.**

**Old saves (plan section 12)**
- The save version goes from 1 to 2. When a version-1 save loads (SaveIO._migrate -> Heroes.convert_stars), each hero's
  saved star count is rewritten so that **his star stays the same**. This applies to every owned hero and to
  every hero with a saved count. Orbit may gain a star: he now arrives at 2, where he used to start at 1.
  Levels, shards, coins and the rest are left as they were. Saves without a hero block and new players
  are not touched.
- The converted save gets the marker `hp_convert: 1`. Step 2 gives the welcome part stock and step 5 gives
  the one free open-10 to saves that carry it.
- The old start steps are kept in `Heroes.OLD_GRADE` and are used only for this conversion.

**In code**
- heroes.gd: `RARITIES` replaces `GRADES` (name, colour, arrive star, edge, chip slots). ROSTER uses the key
  `"rarity"` instead of `"grade"`. New functions: `rarity`, `rarity_key`, `rarity_name`, `rarity_color`, `arrive_star`,
  `arrive_slots` (for step 6), `edge` and `convert_stars`. `tier()` = saved count + arrive star - 1. The edge is
  applied in `stats()` (damage, hp) and in `power()`.
- gates.gd: `step_name` returns the star text ("Red " in front of a red star). `step_color` is gold or red.
  The old `STEP_NAMES` and `STEP_KEYS` are removed.
- arsenal.gd `raw_star`, events.gd (weekly loadout kit), rewards.gd (the colour of a shard card now follows
  rarity) and the tools (balance_sim, economy_check, modes_check, hero_check, range_dps) use the new calls.
- save_io.gd: VERSION 2 and the conversion step.
- smoke.gd: `_check_ascend` was rewritten to cover stars only, the rarity map, the arrive stars, the edge
  numbers, that the edge stays under the element bonus, and that the edge reaches the fight. A new
  `_check_star_convert` checks that every owned hero keeps his star across the load (Orbit the same or
  higher), that the step runs only once, and that saves without heroes and new saves are left alone.

**Checked**
- Smoke: SMOKE OK. The motion lint ratchet is part of smoke and did not go up (no new tweens).
- tools/dev/modes_check.gd: MODES OK, all 78 cases passed.
- Captures at 480x1040 are in captures_review/hp1/. I made them from a version-1 test save that the game
  converted when it loaded, and looked at each one:
  - hero_page_frost.png: Frost keeps 3 stars (cap Lv.30). The chips read "★★★" and "Rare hero", and the
    roster rings show the rarity colours.
  - level_sheet_frost.png: the star chip "★★★" and the star track.
  - level_sheet_nyx.png: Nyx keeps red 1 ("Red ★", cap Lv.60).
  - ascend_moment_frost.png: three gold stars where the rarity name used to be.
- What I noticed in the captures: the colour of the two chips is only a faint tint (that is how
  UIKit.chip draws). The Rare blue ring is close to the cyan "on duty" ring. For the hero on duty, his rarity
  shows only on the chip. Luna's rarity frames will fix this.
- Not related to this step: capture.gd CAP_META="gear_hero=nyx" fails (script error "Nonexistent 'String'
  constructor"). I captured Nyx with a save in which she is selected instead.

**Not checked / left for later steps**
- The rarity frame is a coloured ring drawn by the game. Luna's five rarity frames (brief 4) are not
  painted yet. When they arrive they should replace the ring.
- Hero chip slots by rarity are only stored (`arrive_slots`); they come with hero chips in step 6.
- Shard unlocks, beacons, hero parts: steps 2 to 5. Heroes are still bought as before.
- Balance: no runs. Arrive-at stars move some heroes down: Nyx, Mirage and Blaze start at 2 stars
  instead of 4, Inkwell at 1 instead of 3, Ember at 3 instead of 4. These heroes are therefore weaker
  on the day they are bought than they were. This follows the plan and is to be measured in step 8.
- The drone page also shows its star chip as stars now. Drones keep their own "grade" (drone_data.gd);
  the plan does not cover them.
