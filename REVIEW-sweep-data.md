# Sweep: the data files (2026-12-02)

What this covers: the rule tables and save readers behind the menus and the fight (cards, base, heroes,
weapons, stages, quests, unlocks, materials, research, drone, stars, chips, mastery, star chart,
contracts) and the Forge page. A checker reported five bugs here; I read the code for each. Four were
real and are fixed, one was not a bug. Going through the same files I found one more real bug and fixed
it. **No balance number was changed.**

## Fixed

**1. The pink partner badge pointed at evolutions you could not get yet** (cards.gd)
- Before: a Lv.12 Rook holding Split Shot saw every Point Blank card with the pink badge ("this pairs with
  what you have"), and Split Shot came up about 9 times as often as a plain card. But Flak Wall opens at
  hero Lv.20, so taking both did nothing. The same for Thunder Lance, Afterburner, Hunter Swarm, Prism
  Shot, Cluster Storm and Guardian Wing below their levels. A Lv.20-25 Nyx holding Ricochet had her own
  signature's badge replaced by the locked Prism Shot's.
- After: the badge and the extra odds count only evolutions the hero can be offered at his level. A
  Lv.12 Blaze now sees his own signature on the badge instead of the locked Flak Wall.
- The odds are fixed already. The badge itself needs one line in battle.gd (below).

**2. A new drone body flew at the level of the old one** (drone_data.gd, heroes.gd)
- Before: the drone keeps ONE level for every body, but each body has its own stars, and the stars set
  the level cap. A Lv.10 drone put into a fresh 1-star Spark Bot (cap Lv.2) flew at Lv.10 in the fight,
  its level bar read "10/2", and the Stats sheet counted Lv.10's Pulse wait cut.
- After: a body flies at the level its stars allow (that Spark Bot: Lv.2). The saved level is never
  lowered: put the 5-star Scout back on duty and it is Lv.10 again. The drone page's numbers and the
  Stats sheet use the same level.
- Needs three small changes in battle.gd and one in drone_tab.gd (below).
- For you to decide (not changed): with one level for every body, a new body can take its stars without
  being levelled again (the levels were already paid for; the stars still cost coins, essences and drone
  parts). Levelling each body on its own would be a design and cost change.

**3. The Forge counted Hero Shards up from zero** (forge.gd)
- Before: crafting Hero Shards for a hero with 40 shards, the tile counted x0 to x5 while the forge
  played, then jumped to x45.
- After: it counts x40 to x45.

**4. "Next" could tease the Shield Generator you already have** (unlocks.gd)
- Before: every base starts with the Shield Generator, yet after stage 4 the Home "Next" card could read
  "Next: Shield Generator · stage 5". Which of the stage-5 things it named was down to chance.
- After: a building you own is never teased, and on a tie the table's order decides: after stage 4 the
  card reads "Next: The Base · stage 5".

**5. Two daily quests and a trophy stopped moving after stage 14** (progress.gd; found in this sweep)
- Before: since each planet sends only its own family (2026-12-02), the Hive's Divers and Spitters stop
  coming after stage 14. "Shoot down 10 Divers", "Destroy 15 Spitters" and the Sky Shield trophy counted
  only those Hive enemies, so on a later planet they did not move unless you replayed planet 1. Being two
  of the fourteen dailies, they also blocked the "all done" bonus (200 coins, 10 crystals) on most days.
- After: they count the same role in every family: Divers plus Darts, Comets, Daggers, Flashes and
  Lancets; Spitters plus Rivets, Spitfires, Lancers, Arc Casters and Gunners.
- Once only: on the day this arrives, a Divers or Spitters daily already on that day's list may finish
  at once (its start count was taken the old way).

## Not a bug
- **Repeat quests drop the progress past the goal** (progress.gd). As built, the next, bigger goal counts
  from the moment you claim. Carrying the extra over would pay more over time to players who claim late:
  an income change, your call. The code's own note ("a veteran gets a welcome-back claim or two") matches
  what it does now: one claim on each quest.

## Also done
- Smoke checks for all five fixes, plus a table check: every daily, career, trophy and repeat quest counts
  a stat the game really keeps, and every daily that waits for an unlock names a real one.
- An older smoke check gave a Lv.20 drone no stars (impossible in a real save); it now has the red 5
  stars a Lv.20 drone needs.
- I went through the data files for save keys read the wrong way, rewards shown but not paid (or paid
  twice) and tables naming something another table lacks. The rest lined up: every hero has his passive,
  ability, upgrades, weapon, Specialty, card and signature; every building its perk, evolution, Pulse
  shape and lines; every card, evolution and bond names real cards; every recipe, star price and drop
  names a real material.

## Outside my files (exact changes, not made by me)
- battle.gd line 4749: `Cards.partner_for(id, card_levels)` becomes
  `Cards.partner_for(id, card_levels, _hero_id, _hero_lv)`.
- battle.gd line 5344: `DroneData.rate_bonus(int(_drone.level))` becomes
  `DroneData.rate_bonus(DroneData.eff_level(_drone))`.
- battle.gd line 5349: both `int(_drone.level)` become `DroneData.eff_level(_drone)`.
- battle.gd line 9084: `DroneData.pulse_cut(int(DroneData.read(sv).level))` becomes
  `DroneData.pulse_cut(DroneData.eff_level(DroneData.read(sv)))`.
- drone_tab.gd line 152 (in `_drone_view`): `var lvl := int(dr.level)` becomes
  `var lvl := DroneData.eff_level(dr)`. (`_level_up` keeps reading `dr.level`.)
- Optional, tools/balance_sim.gd line 978: pass `b._hero_id, b._hero_lv` to `Cards.partner_for` too.

## Not checked
- The balance simulator was not re-run. Card odds for a hero below an evolution's level shift a little
  (no extra odds toward an evolution he cannot get), and a drone in a lower-star body is weaker than
  before. No number was changed.
- Until the battle.gd and drone_tab.gd lines above are in: the pick screen still shows the old badge,
  and the fight still flies a drone above its body's cap while the drone page already shows the capped
  numbers.
- Not looked at in a picture: the Home "Next" card and the Forge animation (only which name and which
  count they show changed; the smoke checks hold the values).
- Nothing tried on a phone.

## Fixed after review (2026-12-03)
- **Drone level (item 2) held back, so every screen agrees with the fight again.** The capped level was in the
  drone page's numbers and the Stats sheet, but the fight still flew the full saved level: a Lv.10 drone in a
  1-star Spark Bot showed Lv.2 damage and Pulse wait on the menus while it fought at Lv.10, and the page's own
  level bar read 10/2 next to Lv.2 numbers. `DroneData.numbers()` and `Heroes.cd_total` read the saved level
  again, as the fight does. `DroneData.eff_level` stays, ready, but nothing that shows or uses a number reads it
  (only the next-star check, which gives the same answer either way). Item 2 above is NOT in the game now.
- **Old saves would lose drone levels.** A drone levelled before drone stars has no stars saved, so it counts as
  1 star (cap Lv.2): with eff_level in the fight, a Lv.7-10 drone a player paid for would fly at Lv.2. This is
  why the whole change waits.
- A smoke check now fails if battle.gd reads eff_level without the drone page and the Stats sheet.

**For Rudy to decide before the drone level change goes in (all of it in ONE update):**
1. Old saves: give a body with no saved stars the stars its level needs (Lv.7 -> 4 stars, Lv.10 -> 5), so nobody
   loses levels? That is a gift: 5 stars make the drone's damage about x2.07. Or keep the full level for a body
   with no saved stars?
2. Then make together: battle.gd 5344, 5349, 9084 and drone_tab.gd 152 (lines in "Outside my files" above),
   the numbers() clamp back in drone_data.gd and `DroneData.eff_level` back in Heroes.cd_total.
