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

---

## Step 3: Parts start early, the Forge's tier-1 recipes (4 Dec)

**What changed for the player**
- **Weapon levels use only the weapon line now.** Alloy, Cells and Cores have left weapon prices. Scrap Barrels are
  needed from Lv.5. A Focus Lens joins at Lv.15, and from Lv.20 a level takes Lenses only. A Prime Coil and an essence
  are needed from Lv.25. A weapon to Lv.18 needs 23 Barrels and 3 Lenses. To Lv.30 it needs 27 Barrels, 25 Lenses and
  5 Coils (plan section 5).
- **Drone levels use only the drone line:** Rotors from Lv.5, a Gyro from Lv.10, Gyros and a Flight Core from Lv.15.
  All levels together: 17 Rotors, 15 Gyros and 5 Flight Cores. Drone stars are unchanged.
- **Buildings:** coins only up to Lv.4, then 10 / 20 / 40 / 70 / 110 / 160 Alloy, Cells from Lv.6 and Cores from Lv.8.
  One building to Lv.10 costs 410 Alloy, 26 Cells and 3 Cores (it used to cost 63 Alloy, 10 Cells and 3 Cores). The
  Research Lab is unchanged.
- **Forge, Craft tab:** Scrap Barrel, Rotor and the new Suit Patch recipe are each made from 10 Alloy and 200 coins.
  You can make 10 Barrels a day, 10 Rotors a day and 5 Suit Patches a day. The machine's screen shows "3 of 10 left
  today", or "Back tomorrow" in red. When nothing is left, the gold button reads BACK TOMORROW. The tier-2 and tier-3
  recipes have no limit.
- **The Hero Shards recipe is gone.** Shards you already made stay. Shards will come from Recruit Beacons (step 5).
- **The Forge's Merge tab now works for the base.** Before, it followed the next weapon level. Now its strip, its
  reserve ("Keeps all your Alloy and Cells for the Shield Generator's next levels") and its gold button follow the
  building to level next. That is the lowest building on the base. The Craft strip also shows the hero's next level
  when he is short of parts for it, so the Suit Patch recipe gets its NEED tag.
- **Today's Mission, middle step:** each part line now has a weekday. Monday pays Barrels (and a Lens from stage 25),
  Tuesday Rotors (and a Gyro), Wednesday a large amount of Alloy and some Cells, and Thursday the hero line. The other
  days pay Alloy as before. The "where to find it" lists name the day.
- **A price pill now shows a material's picture.** Before, the Weapons page showed a bare red "2" for a Scrap Barrel.
  This bug was older than this step, but until now it only showed from Lv.15.
- Nothing new on the fight screen.

**Old saves (plan section 12)**
- The save version goes from 3 to 4. A save that step 1 converted (`hp_convert`) gets one welcome stock, given once
  (`hp_stock2`). It holds the Scrap Barrels for the next 5 levels of its highest weapon, the Rotors for the next 5
  drone levels, and the Alloy for the next 5 levels of its highest building. Levels are never touched, so power stays
  the same.
- A weapon reset now pays back at today's prices, in line parts. A weapon that was levelled with Alloy pays back Barrels.

**In code**
- materials.gd: `weapon_need` and `drone_need` are the whole parts price (no `Parts.need` on top). New: `welcome_lines`,
  `daily_left` and `_count_daily`. Save: `forge_daily` {day, id: made}. `craft` refuses with "Back tomorrow".
  `can_craft`, `craft_max` and `craft_many` respect the limit. The `suitpatch` recipe and the `"daily"` key were added,
  and the `shards` recipe was removed.
- base.gd: `LEVEL_PARTS` table, and `level_parts` returns a copy.
- gear.gd: `_upgrade_text` and `_pay_upgrade` now take the parts dictionary itself, not a level. The weapon cost row and
  drone_tab.gd were changed to match. arsenal.gd `refund` changed too. The old-weapon fold (`settle`) keeps the old
  prices on purpose.
- forge.gd: `_base_target_read`, `_base_need`, `_base_label` and `_bname`. Merge's `_reserve`, `_plan`, `_short_text`
  and `_keep_text` read the base. The daily line is shown under the machine. hints.gd: the two guide lines were reworded.
- promotion.gd: `line_day`, `LINE_DAYS` and `LINE_DAY_NAMES`. sources.gd: the recipe line gives "10 a day", and the
  mission line gives the weekday.
- parts.gd `icon`: materials use `Materials.icon`.
- save_io.gd: VERSION 4.
- Tools: economy_check (prices, the "needed by" table, and `forge_daily` in its day roll), balance_sim (weapon price),
  and modes_check. modes_check's test saves now carry the current save version. Without it, every case ran the
  old-save conversion and got a welcome stock, and the bounty reward check counted those extra Barrels.
- smoke.gd: the new `_check_parts_early` covers:
  - the bands and totals of all three lines;
  - that no weapon or drone price holds Alloy, Cells or Cores, and that the page code holds no `Parts.need`;
  - the recipes and their limits (6 at once refused, 5 made, the 6th refused, a new day resets the limit);
  - that the shard recipe is gone;
  - the weekday lines;
  - the welcome stock (given once, and not to saves without the step-1 mark).

  The Forge guide test now uses a base. The weapon reset test now expects Barrels.

**Checked**
- Smoke: SMOKE OK (0 failures). The motion lint ratchet did not go up (no new tweens).
- tools/dev/modes_check.gd: MODES OK, 78 of 78. The first run failed 5 bounty cases. That was the save-version problem
  in the tool described above, not a game bug.
- economy_check, light player only (no tuning): stage 60 on day 43 (it was day 42 after step 2), hero Lv.37. No wall.
  At the end he holds 81 Scrap Barrels, 1 Focus Lens, 92 Rotors, 4,942 Alloy and 1,203 Cells.
- Captures at 480x1040 in captures_review/hp3/, each looked at:
  - forge_merge.png: the strip reads "Shield Generator Lv.7 200/40, 10/2". The line under the machine says it keeps the
    Alloy and Cells for the Shield Generator's next levels.
  - forge_craft_barrel.png: "x2 Scrap Barrel / 3 of 10 left today". The weapon Lv.13 row reads Barrel 1/2 in red, and
    the tile has a NEED tag.
  - forge_craft_patch.png: "5 of 5 left today". There are 11 tiles. The third row sits just above the bottom button and
    is not covered by it.
  - weapon_page.png: the price row reads 4,900 coins and a red Scrap Barrel pill "2", now with its picture.
  - base_pod.png: Armory Lv.8, LEVEL UP 15.7k coins, 110 Alloy, 8 Cells, 1 Core.
  - drone_page.png: LEVEL UP 1,120 coins and 2 Rotors.

**Not checked / left for later**
- Balance: nothing was tuned. With these first numbers the light player ends with many spare Rotors and Barrels and
  very few Lenses. Buildings now take about 5 times the Alloy, but Alloy still piles up. This goes to step 8.
- The coin prices were not trimmed where parts were added (plan: step 8).
- The daily limit counts by UTC day (`Progress.today()`), the same clock as the other daily counters.
- Not played by hand, not seen on a phone. Luna's part icons are still stand-ins.

---

## Step 4: Heroes unlock with shards (4 Dec)

**What changed for the player**
- **Heroes are no longer bought.** Coins, parts and crystals no longer unlock a hero (Ember's "crystals only" is gone
  too). A hero joins with **his own shards**: Common 40, Uncommon 50, Rare 75, Epic 100, Legendary 160 (plan section 7).
  Shards of a hero you do not own wait for him. When he joins, any spare shards stay his and go toward his stars.
- **The shard bar.** On the Heroes page, a locked hero shows a gold bar in place of the level bar: the shard picture,
  the bar and "64 / 100". The gold UNLOCK button wakes up when the bar is full. A tap unlocks him without a confirm,
  because his shards have no other use while he is locked. He goes on duty and the "A new hero joins you" moment shows
  (the same moment the Store uses). In the roster, each locked face carries his shards as a gold arc on its ring. The ring
  fills clockwise from the top, and the rarity ring under it is dimmed. A face whose shards are complete gets the red dot.
- **Sparks stays the gift of the first boss** (stage 10), as before. He cannot be unlocked by shards before that.
- **Day 30 of the 30-day track** now gives **50 shards of a hero you choose**, never a Legendary (decision 6). The sheet
  lists the heroes you lack first, then your own. Each tile says what the pick does: "Joins your roster" (in gold) when
  50 completes him, "59 / 75 shards" otherwise, or "50 of his shards" for a hero you own. When the 50 complete a hero, he
  joins at once and the new-hero moment shows. He is not put on duty.
- Home's goal line now reads "A new hero can join: Tundra" when a hero's shards are complete.
- Shards of a hero you do not own come only from day 30 in this step. Recruit Beacons (step 5) are the main source.
- Nothing new on the fight screen.

**Old saves (plan section 12)**
- The save version goes from 4 to 5. Heroes you own stay owned. Shards saved for a hero you do not own are set to 0.
  Before this step only owned heroes could get shards, so this only clears strays.
- **A 30-day track already started keeps "a hero you choose"** (Monthly.convert_keep). The save remembers how many
  day-30 prizes it still owes as a whole hero (`month.keep`): any day-30 prizes already waiting, plus this round's
  if day 30 is still ahead. Those prizes give a whole hero, any hero you lack (Ember too, as before). After that, day
  30 gives 50 shards. A save with no track, or a track that has not started, is left alone.

**In code**
- heroes.gd: `UNLOCK_SHARDS`, `unlock_shards`, `unlock_fill`, `can_afford` / `can_afford_h` (shards, and not the gift
  hero before stage 10). `unlock(save, h, id, duty = true)` pays shards. `gain_shards(save, h, id, n)` adds shards and
  lets the hero join when they complete him (for day 30 now, and the beacons of step 5). `convert_unlocks` handles the
  old-save step. `premium`, `crystal_price` and `parts_needed` are removed. The ROSTER `cost` / `crystals` keys stay,
  unused.
- monthly.gd: `HERO_SHARDS` 50 (was 40), `HERO_TOP_RARITY`, `keeps_hero`, `convert_keep`, and `month.keep` in the
  state. The `options` / `claim` of day 30 changed, and the NAMES / TEXT of day 30 now say "Hero shards".
- gear.gd: the roster arcs and dot, `_shard_bar`, and the locked hero's line and button. `_on_unlock` now unlocks with
  shards and shows the moment. The crystal button is always hidden.
- store.gd `_month_pick`: the line under each hero tile, and "joins" now follows `Monthly.keeps_hero`.
- goals.gd (wording), save_io.gd (VERSION 5), economy_check (prints the shard prices; the hero crystal prices are gone).
- smoke.gd: the hero buy checks and Ember's crystal check now test shard unlocks. `_check_monthly` covers day 30 shards
  (no Legendary, no Sparks before the boss, heroes you lack first; an Uncommon joins, a Rare waits and then joins with 25
  spare) and the old-track keep (once, then shards). The new `_check_shard_unlocks` covers the prices, `gain_shards`
  (wait, join, spare shards, Rook stays on duty), Sparks never joining early, and the version 5 step (owned heroes and
  their star and shards kept, stray shards cleared, track keep, runs once, a bare save untouched).

**Checked**
- Smoke: SMOKE OK (0 failures). The motion lint ratchet did not go up (no new tweens).
- tools/dev/modes_check.gd: MODES OK, 78 of 78.
- economy_check was not run: no coin, part or crystal price moved. The hero prices left coins and crystals, and the
  tool's hero lines were updated to print shards.
- Captures at 480x1040 in captures_review/hp4/ (made from captures_review/hp4/save.json), each looked at:
  - hero_locked_nyx.png: Nyx (Epic) locked. The chips read "★★" and "Epic hero". The bar reads 64 / 100, and the
    Unlock button is dark. The roster arcs: Tundra full (gold, with the dot), Nyx at two thirds, Orbit and Hollow partly
    full, Mirage a sliver, and heroes without shards with only the dim rarity ring.
  - hero_ready_tundra.png: Tundra 50 / 50, the number in gold, and the gold Unlock button live.
  - day30_pick.png: the day-30 sheet. "50 shards for the one you choose". Eleven tiles, no Ember. Hollow 70 / 100 and
    Mirage 59 / 75; Nyx, Orbit, Patch, Tundra and Inkwell "Joins your roster" in gold; Rook, Sparks and Cpt. Frost
    "50 of his shards".
- Seen in the captures: the "His element" guide covers the lower roster area. That is the first-visit guide from before
  this step.

**Not checked / left for later**
- The unlock moment itself was not captured. It is the existing Moment ("A NEW HERO JOINS YOU"), the same as the Store's.
- Between this step and step 5, the only way to new heroes is day 30, plus Sparks at stage 10. That follows the build
  order. The beacons come next.
- Luna's rarity frames are still not painted. The shard arc sits on the code-drawn ring. Her frames should leave
  room for it, or carry their own shard bar.
- Not played by hand, not seen on a phone.

---

## Step 5: Recruit Beacons (4 Dec)

**What changed for the player**
- **Recruit Beacons**, a new item that only ever gives hero shards (plan section 8). There are three kinds: the
  plain beacon (one random result), and beacons with an "Epic" or "Legendary" tag (15 shards of a hero of that
  rarity). They are the way to new heroes.
- **One open:** Common 40% (8 shards), Uncommon 30% (6), Rare 20% (6), Epic 8% (5), Legendary 2% (5).
  **Open 10** gives ten results plus a **bonus result that is always Rare or better** (Rare 60% / 12, Epic 34% / 10,
  Legendary 6% / 8). Ten held beacons opened at once also get the bonus.
- **The rules:** Common and Uncommon results go to the heroes of that rarity you do not own (shared evenly; when you
  own them all, they go to their stars). Rare and up: half goes to your **wanted hero**, the other half is shared by
  every hero of that rarity. You pick the wanted hero (Rare or above) in the odds drawer and can change him any time.
  While the weekly event runs, its **featured hero** (the loadout hero, else a Rare+ hero by the week) has his even
  share doubled. Sparks gets no shards while the first boss still holds him.
- **The luck counter:** every 50 opens pays 25 shards of a Legendary hero on top. It never resets. The card shows
  "Legendary in 23".
- **The Beacon bay** is on the Store tab, above the Supply pods: the beacon on a glow, how many you hold, the luck
  bar, the wanted hero's face, then OPEN and OPEN 10. With no beacons the buttons show the crystal price
  (50 for one, 450 for ten; at most 10 singles and 2 open-10s a day, then "Tomorrow"). A tagged beacon you hold gets
  its own small OPEN in its tag colour. OPEN is the page's gold button only when nothing else waits (today's gift
  and a free pod come first).
- **Odds are shown** in a drawer (tap the card): each rarity's chance and shards, then every hero's own chance with
  all the rules applied (they add up to 100), the open-10 bonus, the featured hero line and the luck counter.
- **The stage-20 guarantee:** the first clear of stage 20 marks the next open-10. It completes the Uncommon hero you
  lack with the most shards. The card says "Open 10: an Uncommon hero, guaranteed", and the drawer shows
  "Guaranteed: an Uncommon hero (Tundra)" in place of the bonus odds.
- **The opening:** the pod opening (ChestReveal), titled RECRUIT BEACON, with the beacon's picture over the lock in
  place of the keycard. Every result is a hero card in its rarity colour; Epic and up and bonus results are shown off.
  A hero card shows his bar to unlock ("6 / 50"), or "Joined" when these shards completed him. After COLLECT the
  "A new hero joins you" moment plays. While a hero waits for that moment the summary offers no "Open another".
- **Where beacons come from** (plan section 8, first numbers):
  - Campaign first clears: 10 for a planet (stages 10 ... 60), 2 for a mini-boss (5, 15 ...), and a Legendary-tagged
    beacon for stage 60. They are paid with the boss trophy, so mini-boss stages now show a trophy line with their
    beacons on the end screen.
  - Elite first clears: 1 for a mini-boss stage, an Epic-tagged beacon for a planet.
  - Expeditions: 3 a clear, plus an Epic-tagged beacon at expeditions 4, 8 and 12.
  - Boss Rush: 1 at every first-time milestone (shown on its prize track).
  - Pods: a roll of their own on top of the main roll. Uncommon Pod 3% for 1, Epic Pod 25% for 2. The pods' odds
    line shows it.
  - Day 7 of the 30-day track: 3. Today's Mission: 1 on Sundays.
  - Weekly event track: 1 at three tiers (70, 140, 230 points). The top tier adds an Epic-tagged beacon, every 4th
    week a Legendary-tagged one instead.
  - "Where to find it" lists all of these. Every hero's shard list starts with "Recruit Beacons (Store)".
- Nothing new on the fight screen. (The end screen's existing BOSS TROPHY line carries the beacons.)

**Old saves (plan section 12)**
- The save version goes from 5 to 6. A save brought over by step 1 (`hp_convert`) gets one free open-10: 10 beacons,
  once (`hp_beacons`). If it is already past stage 20 it also gets the stage-20 guarantee, which it could no longer earn.
  Planets and mini-bosses cleared before this build do not pay beacons afterwards (a mini-boss pays only on its true
  first clear, so replaying one in an old save pays nothing).

**In code**
- New beacons.gd (`Beacons`): the tables, `pool` (rules 1 to 4), `odds` / `chance` (rule 6), `open` (pays, rolls,
  luck counter, bonus, guarantee, then `Heroes.gain_shards`), `why_not`, `price`, the daily limits, the wanted and
  featured hero, `campaign_first`, `elite_first`, `convert_save`. Save block `beacon` {opens, wanted, guar, day, b1, b10}.
- materials.gd: `beacon`, `beacon_e`, `beacon_l` as materials (so grants, reward tiles and sources know them);
  `Materials.icon` reads `icons/beacon_recruit.png` first.
- battle.gd: `boss_trophy_reward` adds the beacons (mini-boss stages now pay a trophy too); stage 20 marks the
  guarantee; Elite first clears pay `Beacons.elite_first`.
- store.gd: the bay (`_beacon_card`, `_beacon_price_button`, `_open_beacons`, `_beacon_sheet`, `_beacon_odds`), the
  pods' `beacon_roll` and its odds line. chest_reveal.gd: paid "beacon" and badge "beacon". rewards.gd: beacon
  rarities, the shard tile's unlock bar and "Joined".
- events.gd: `track_reward` (the Legendary tag every 4th week) and `featured`; modes.gd reads `track_reward` and shows
  the beacon on the Boss Rush prize track. runs.gd, bossrush.gd, monthly.gd, promotion.gd (`beacon_day`), sources.gd,
  save_io.gd (VERSION 6).
- smoke.gd: the boss trophy check now expects mini-boss trophies. New `_check_beacons` (tables, odds add to 100, rules
  1 to 4, the gift hero, open 1 / open 10 and the bonus, every shard dealt once and shown once, the luck counter,
  crystals and daily limits, tags, the stage-20 guarantee making Tundra join, every source, the pods' roll, the old
  save) and `_check_beacon_bay` (the bay on the Store page, the one gold button, the odds drawer).

**Checked**
- Smoke: SMOKE OK (0 failures). The motion lint ratchet did not go up (no new tweens).
- tools/dev/modes_check.gd: MODES OK, 78 of 78.
- economy_check was not run. No existing price moved; the only new prices are the beacon prices themselves.
- Captures at 480x1040 in captures_review/hp5/ (made from captures_review/hp5/save.json), each looked at:
  - store_bay.png: the bay above the pods. 12 beacons, "Legendary in 23", Frost's face with "Wanted", the gold guarantee
    line, gold OPEN, OPEN 10 and "OPEN Epic x1". The pods are unchanged under it.
  - beacon_sheet.png: the wanted picker (Frost ringed in gold), the odds per hero (Frost 12%, Mirage 4% as this week's
    featured hero, the others 2%), "Guaranteed: an Uncommon hero (Tundra)", the featured line and the luck line. It fits
    without scrolling.
  - open10_summary.png: RECRUIT BEACON x10. Eleven results folded into nine hero cards; Tundra "Joined" (the guarantee),
    the others with their unlock bars. A first capture showed every shard twice (the reward carried a "shards" block
    as well as the items). That is fixed, and smoke now checks it.
  - open1_beat.png: the unlock beat held at 40%. The beacon picture stands over the pod's orb, and no keycard flies in.
  - event_track.png: the 70, 140 and 230 tiles show a beacon; the 400 tile shows crystals, Keycard and the Epic-tagged
    beacon. It fits.
  - bossrush.png: a beacon under every milestone.

**Not checked / left for later**
- **Luna's art is not painted.** The beacon stand-in is icons/ic_token (an orange star in a dark ring). The opening is
  the pod opening with that picture over the lock (brief 3 asks for her own beacon opening). icons/beacon_recruit.png
  replaces the picture everywhere with no code change. Tagged beacons share the picture: the bay draws the tag as
  coloured words, but generic reward chips (an expedition's prize row) show a tagged beacon only by its name.
- The "A new hero joins you" moment after a beacon opening, and the mini-boss trophy line on the end screen, were not
  captured.
- Not built in this step: the Heroes roster's "Recruit" button (section 10), 10 spare red-5 shards = 1 beacon at the
  Forge (decision 7), one extra beacon a day for an ad (section 8), and the Epic-tagged beacon and beacons in Supplies
  (step 7). The weekly event's featured hero is only named in the odds drawer, not on the event page.
- Balance: nothing measured or tuned. The beacon supply and the week targets of section 8 are for step 8.
- Not played by hand, not seen on a phone.

---

## Step 6: Hero chips (4 Dec)

**What changed for the player**
- **Hero chips**, built like weapon chips (plan section 6): 13 perks, each with one fixed rarity, bought once with
  coins behind a stage, and each fits any hero. A hero can hold one of each. Taking a chip out is free.
  The rarities, prices and stages are the weapon chips' own: Common 800 (from the start), Uncommon 2,500 (stage 8),
  Epic 7,000 (stage 20), Legendary 18,000 (stage 35), Mythic 45,000 (stage 50). All 13 cost 96,400 coins.
- **Keen Eye is free.** Every player owns it, and any hero whose slots were never touched wears it in slot 1.
- **Slots open with stars:** 1 at star 1, 2 at star 3, 3 at star 5, 4 at red 1, 5 at red 3. Epic and Legendary
  heroes (Hollow, Nyx, Ember) get their second slot when they join.
- **The perks:** Keen Eye +4% crit chance; Gem Magnet +30% gem pickup range; Thick Plating +8% max health; Steady Aim
  +8% damage while he holds still; Heavy Hitter +25% crit damage; Fast Learner +12% gem XP; Head Start (first card
  pick 20% sooner); Evasive (4% of enemy hits miss); Long Burst (ability lasts 20% longer); Planet Hunter (+10% damage
  on planets weak to his element); Last Line (+12% damage to bugs in the lower third of the sky); Boss Breaker (+12%
  damage to bosses and mini-bosses); Double Tap (an extra shot every 7th volley). No cooldown cuts, no coins, no healing.
- **On the hero page:** a small pill of five shields sits beside ATK and HP. A filled slot is drawn in its chip's
  colour, an open slot is outlined, and a closed one is faint. A red dot shows when an open slot could take a chip
  you already own. Tapping the pill opens the **chip drawer**: his five sockets (a closed one shows the star it opens at
  and says so when tapped), the 13 chips (EQUIPPED / IN USE, a price, or "St.35" behind a padlock), one panel that
  says what the tapped chip does, and one gold button: FIT, TAKE OUT, MOVE HERE, BUY, or the reason it can't be pressed
  ("Clear stage 35"). The drawer stays open after a change so you can fill several slots in a row. A chip that goes
  in sends a ring out from its socket.
- **In the fight:** the perks work, but nothing new is shown on the fight screen.

**In code**
- New hero_chips.gd (`HeroChips`): `PERKS` / `ORDER`, `slots_for` / `slots` / `slot_star`, `read`, `owned`,
  `fitted` (defaults to Keen Eye), `why_not_buy` / `buy`, `why_not_fit` / `fit`, `can_fill`, `live` (the numbers the
  fight reads), `icon` (loads `icons/hchip_<id>.png` first), `shield` (the outline). Save block
  `hero_chips` {owned, fit: {"<hero>": [5]}}. Old saves need no change: with no block they own Keen Eye and every hero
  wears it, so nobody loses power. They gain +4% crit.
- battle.gd: `_hero_chips_setup` (called after the weapon chips): crit, crit damage, health, magnet, gem XP, and
  Planet Hunter only when `_elem_mult > 1`. `_hc_hit` (Steady Aim, Last Line, Boss Breaker) applies to the hero's own
  shots, not to drone shots. `_hc_motion` is Steady Aim's 0.25 s stillness clock. `_hc_double_tap` adds a copy of the
  volley's main shot without counting it and without its weapon-chip trick. Evasive is checked in `_hurt_pilot`. Long
  Burst slows the ability's countdown. Head Start lowers the first level's gem XP need.
- gear.gd: `_hero_chip_pill`, `_hero_chip_sheet`, `_hero_chip_go`, the capture hook `_dbg_hero_chips|slot|chip`,
  and a "shield" shape on ChipTile. No new tweens, so the motion lint ratchet did not go up.
- smoke.gd: `_check_hero_chips` covers the table, rarities and prices, the 96,400 total, slots by star and the early
  slot, an old save, buying behind stages, fitting, one per hero, taking out, `live`, and each perk in a battle
  instance (Steady Aim on and off, Last Line, Boss Breaker, Planet Hunter on and off the strong planet, Head Start,
  Long Burst, Double Tap 2 in 14 volleys with no chip trick). It also checks that the hero-chip code adds no fight text.
  `_check_hero_chip_drawer` covers the pill's 44 px height and its dot, five sockets, one gold button, opening on the
  first empty slot, BUY then FIT.

**Checked**
- Smoke: SMOKE OK (0 failures). tools/dev/modes_check.gd: MODES OK, 78 of 78.
- economy_check was not run: no existing price moved. The only new prices are the chips', which are the weapon chips'.
- Captures at 480x1040 in captures_review/hp6/ (made from captures_review/hp6/save2.json: Rook star 5, Keen Eye and
  Heavy Hitter fitted, Gem Magnet and Steady Aim owned, stage 27), each looked at:
  - hero_page.png: the five-shield pill beside ATK +225% and HP 323. The first two shields are filled (grey, green),
    one is open, two are faint, and the red dot is there (owned chips could go in). LEVEL UP is still the one gold
    button. The panel did not grow.
  - chip_drawer.png: it opens on the open slot 3. Sockets 4 and 5 show a padlock with "★" in red (red 1) and "★★★"
    (red 3). The grid shows Keen Eye and Heavy Hitter as IN USE, the owned chips lit, prices in gold, Boss Breaker and
    Double Tap at "St.35" / "St.50". "Tap a chip" appears with FIT dark.
  - chip_drawer_buy.png: Boss Breaker tapped. The panel shows "Boss Breaker" with "Legendary" and its line, and the
    button reads "Clear stage 35", dark.

**Not checked / left for later**
- **Luna's art is not painted.** The stand-ins are existing icons (st_crit, st_magnet, st_hp, st_aim, ic_weak, st_xp,
  gem_xp, st_def, ic_energy, modes_planet, ic_base, ic_elite, st_rate). Her `icons/hchip_<id>.png` replace them
  with no code change, tinted in the rarity colour like her weapon chip symbols. The shield outline is drawn in code
  as a frame only; her hero chip frame (brief 5) is not wired yet.
- The Stats sheet does not show the hero chips' numbers (crit, health and the rest). The LEVEL UP sheet's ATK and HP
  do not include Thick Plating either.
- The Try window and the anomaly-week kit fly with whatever the save holds (Keen Eye by default). That is fine but was
  not looked at.
- Balance: nothing measured. Everyone now flies with +4% crit from Keen Eye. Whether hero and weapon chip crit need a
  shared cap is for step 8.
- The drawer's look with all five slots open (red 3), on an Epic hero, and after a fit (the ring) was not captured.
  Smoke covers it.
- Not played by hand, not seen on a phone.

## Fixed after review (herofix merge)
- Merged main, the hero-chips branch (c03-7) and the boss-escorts branch (c03-1); battle.gd merged with no conflicts.
- One finding, fixed: the escort clock allocated a fresh Dictionary each frame on boss stages; it now tracks the
  boss by index (see REVIEW-escorts.md). No balance numbers touched (balance is deferred).

## Second review (hero2fix, 4 Dec)
Merged main and the herofix branch (c03-10) first. Seven findings came in; six were real and are fixed, one was
already covered by another (the featured line and the wanted line are one fix). No balance numbers were retuned,
apart from the new early part drops, which fix a soft-lock.

**Fixed**
- **A new player's weapon got stuck at Lv.5 (soft-lock).** Since step 3, weapon Lv.5 asks for a Scrap Barrel and drone
  Lv.5 asks for a Rotor. But Barrels only dropped from stage 11 and Rotors from stage 16, and the Forge opens at
  stage 11. So LEVEL UP read "0/1 Scrap Barrel" for about eight stages. Now (materials.gd stage_drop) Barrels drop from
  stage 3 and Rotors from stage 6, at the Suit Patch rate (45% a win), with a sure one on a boss stage (two in Elite).
  This runs until the old roll takes over at stage 11 or 16. Rook's first two Suit Patches now come with the first
  clears of stages 1 and 2 (his Lv.5 comes on their coins). These rolls are drawn after the others, so the old drops
  still come out in the same order. Clearing stages 1-10 once pays about 4.7 Barrels on average, and weapon Lv.5-9
  asks for 7. Pods and replays make up the rest, and the Forge opens at 11. Patrol is unchanged.
- **The odds drawer hid the open-10 bonus while the stage-20 guarantee waited.** The bonus is still rolled, so its
  table now always shows. The guarantee is an extra gold line above it: "Also guaranteed: an Uncommon hero (X)".
- **The odds of the tagged beacons were shown nowhere.** While an Epic- or Legendary-tagged beacon is held, the drawer
  has its own section ("<name>: 15 shards"). It lists that rarity's heroes with their chance, with the wanted and
  featured rules applied (Beacons.pool).
- **False lines in the drawer.** "This week: X's chance is doubled" now shows only when doubling changes a share
  (Beacons.featured_doubles). Ember is the only Legendary, so his loadout week no longer claims it. The wanted line is
  worded from the pool itself: "62.5% of his rarity's results go to him", or "All of..." for Ember. Ember stays
  wantable, so a second Legendary later needs no change.
- **Picking a wanted hero slid the drawer out and back in on every tap, and rebuilt the Store each time.** The drawer
  now refills in place (store.gd _beacon_fill). The bay behind it is rebuilt once, when the drawer has gone.
- **Long Burst did nothing for 8 of the 12 heroes.** Their abilities strike at once (Sparks, Frost, Nyx, Ember, Patch,
  Tundra, Inkwell, Blaze). For these heroes Long Burst now makes the ability hit 20% harder (battle.gd _ab_long, on
  `base`). What the ability leaves behind also lasts 20% longer: Frost's freeze, Nyx's mark, Ember's and Blaze's burn,
  Sparks' and Blaze's stun, Inkwell's cloud and Patch's junk storm. It applies to his own cast only, not a wingmate's
  assist. The drawer says so for those heroes: "His ability hits 20% harder, its effects last 20% longer"
  (HeroChips.text_for). The list of timed moves now lives in one place (Heroes.INSTANT_ABILITY / timed_ability).
- **A mini-boss's escorts stayed after she died.** They hung above the hero for good, and the stage did not end on
  AUTO. Now every boss kill runs battle.gd _escorts_go_with. When no other boss is left alive, her escorts (and any
  still flying in) burst with her and drop their gems, as in the planet boss's own burst. The wave's ordinary bugs
  stay.

**Skipped**
- None of the seven findings were wrong. The wanted-line half of the featured finding was fixed by wording, not by
  taking Ember out of the wanted list (see above).

**Checks**: smoke `_check_hero2_review` and the beacon bay check cover each fix. Both are in SMOKE OK.
modes_check: MODES OK, 78 of 78 (own save folder skybound_sim_hero2fix).

**Not checked / left for later**
- No fresh-save economy_check or balance_sim was run on the new early drops. The 4.7 Barrels for stages 1-10 are
  measured by smoke on the drop code alone. Step 8 (balance) should confirm that weapon Lv.10 comes by about
  stage 10.
- How much Long Burst is worth on an instant ability (1.2x hits plus 1.2x effects, so Patch's storm is about 1.44x)
  is a first guess for step 8.
- Sources ("where do I get this") now also lists stages 1-2 for Suit Patches. These are first clears only, which is
  the same as how it shows Keycards.
- Not played by hand, not seen on a phone.
