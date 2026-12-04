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

---

## Step 2: The hero part line (4 Dec)

**What changed for the player**
- **Three new parts for heroes:** Suit Patch, Servo Joint and Hero Core (plan section 5).
- **Hero levels ask for parts from Lv.5.** Levels 1 to 4 cost coins only. After that: Suit Patches, then Servo Joints
  from Lv.25, then Hero Cores from Lv.45, in the plan's bands. To Lv.40 that is 45 Patches and 25 Servos. To Lv.100 it is
  45 Patches, 95 Servos and 125 Cores. The coin prices did not change.
- **The Level Up sheet** shows the parts of the next level as have / need chips under the perk, the same chips the
  Ascend step uses. A chip is red when you are short, and a tap shows where to find the part. When parts are short the
  gold button turns pale and the hint says "Collect what is in red". The LEVEL UP button on the hero page dims a
  little when you are short of coins or parts, as it already did for coins.
- **Hero stars ask for Hero Cores where they asked for Prime Coils** (1 at star 5 up to 6 at red 5). Prime Coils are
  for weapons only now.
- **Where the parts come from** (plan section 9, first numbers only):
  - Campaign: about every other win pays a Suit Patch from stage 3. A boss stage always pays a Suit Patch and a Servo Joint.
  - Elite: twice the Campaign drop.
  - Expedition (the line's home): every prize pays Suit Patches, Servo Joints from expedition 3 and Hero Cores from 6.
    The prize row on the expedition card now wraps onto a second line when it is long.
  - Boss Rush: a Hero Core at every first-time milestone, shown on the prize track.
  - Patrol: a slow trickle of Suit Patches from stage 3.
  - Today's Mission: on Thursdays the middle step pays Suit Patches (and a Servo Joint from stage 25) in place of
    Alloy. The other weekdays and lines come with step 3.
  - Pods: a Suit Patch extra in the Uncommon Pod, 2 in the Epic Pod, a Servo Joint in the Legendary Pod.
  - Forge: Servo Joint = 3 Suit Patches + 400 coins, Hero Core = 3 Servo Joints + 1 Void Core + 800 coins. No daily
    limit, as the plan says. The Suit Patch from Alloy, which has a daily limit, comes with the other tier-1 recipes in step 3.
  - "Where to find it" lists all of these, read from the same tables as the game.
- **Nothing new on the fight screen.**

**Old saves (plan section 12)**
- The save version goes from 2 to 3. A save that step 1 brought over (it carries `hp_convert`) gets, once (`hp_stock`):
  as many Hero Cores as the Prime Coils it holds (the Coils stay for weapons), plus the hero parts of the next 10 levels
  of the highest-level hero it owns. A version 2 save without the mark, and a new player, get nothing.
- Test (capture): a version 1 save with Rook at Lv.23 and 2 Prime Coils loaded with 14 Suit Patches, 11 Servo Joints,
  2 Hero Cores and its 2 Coils. Version 3, marked once.
- The welcome stock for the weapon, drone and building lines (also in section 12) comes with step 3. Step 3 is
  where those lines change.

**In code**
- materials.gd: `suitpatch`, `servojoint`, `herocore` in KINDS / ORDER / LINES ("hero"); `hero_need(level)`;
  the drops in `stage_drop` are rolled last, so the old draws keep their order (`HERO_PARTS_FROM`, `PATCH_CHANCE`);
  two recipes.
- heroes.gd: `level_parts`, `why_not_level`, `can_level`; `level_up` pays coins and parts through `Parts.pay`;
  `welcome_parts` (the old-save stock).
- gates.gd: the hero NEED row `coil` is now `herocore` (turrets keep coil).
- goals.gd, battle.gd (`_loss_fix`), gear.gd (the hero page and the Level Up sheet) ask `can_level`, so nothing points
  at a level that is short of parts.
- patrol.gd, runs.gd (prize), bossrush.gd (mile_reward), modes.gd (the prize track shows the Core), store.gd (pod extras),
  promotion.gd (`hero_day`, the `d` parameter of `daily_step_reward` / `daily_reward`), rewards.gd (KIND_RARITY),
  sources.gd (Thursday line), run_map.gd (the prize row wraps), save_io.gd (VERSION 3).
- smoke.gd: a new `_check_hero_line` covers names, icons, the bands and totals, a refused and a paid level, the star
  price, the drops (stage 3 on, boss stages, Elite x2), Expedition, Boss Rush, Patrol, the Thursday mission, the
  recipes and the old-save stock (given once, not to unmarked saves). The old Prime Coil star checks now read Hero Cores.
  I also fixed a "+7%" in a step 1 smoke message, which printed a formatting error.

**Checked**
- Smoke: SMOKE OK (0 failures). The motion lint ratchet is part of smoke and did not go up (no new tweens).
- tools/dev/modes_check.gd: MODES OK, all 78 cases passed.
- economy_check, light player only (a quick check that nothing absurd happened, no tuning): stage 60 on day 42
  (it was day 43 before), with the hero at Lv.37. There is no wall. At the end he holds 153 Suit Patches and 22 Servo
  Joints. Suit Patches are plentiful with these first numbers, and Servo Joints are the part that runs short. This goes to step 8.
  (The tool prints a compile error for store.gd: the `Motion` autoload is missing in a --script run. It happened before this step too, and the tool
  ran on.)
- Captures at 480x1040 in captures_review/hp2/, each looked at:
  - level_short.png: Rook Lv.12 with 1 Suit Patch. The chip reads "1/2" in red, the button is pale, and the hint says
    "Collect what is in red".
  - level_oldsave.png: the converted version 1 save, Rook Lv.23. The chip reads "14/2" in green and LEVEL UP is live.
  - hero_page_short.png: the hero page. LEVEL UP 770 is slightly paler because a part is short.
  - forge_craft.png: the Craft grid now has 11 tiles in 4 columns, with Servo Joint and Hero Core added. It still fits.
  - expedition_start.png: the prize row of expedition 1 with 5 Suit Patches. It fits on one line.
  - bossrush_sheet.png: the prize track shows a Hero Core under each milestone.

**Not checked / left for later**
- **Luna's icons are not painted.** The stand-ins are icons/ic_pack (the metal block) for the Suit Patch, gear_on (the
  helmet) for the Servo Joint and ui_heart for the Hero Core. The shield and the crystal heart were not used because
  the Defence and Health rows on the same sheet already use them. The red heart reads a little like a life on the Boss
  Rush track. When icons/mat_suitpatch.png, mat_servojoint.png and mat_herocore.png arrive, they replace the stand-ins
  with no code change (Materials.icon).
- The LEVEL UP button on the hero page still opens the sheet when parts are short (it already did when coins were
  short). The red chip is on the sheet.
- Store Supplies (parts for crystals), the weekly event shop and the real-money packs come in step 7. The Forge Suit
  Patch recipe and the other lines' Today's Mission weekdays come in step 3.
- The amounts are first numbers. Balance is on hold until step 8.
- Not played by hand, not seen on a phone.
