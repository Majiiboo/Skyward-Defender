# Overnight fixes: heroes area (2026-12-05)

Three bugs that reviewers found and checked against the code. All three are fixed. No balance numbers changed.

## 1. Anomaly weeks used your own hero chips
- **What was wrong:** In an Anomaly week ("same kit for everyone", Frost or Ember), the fight set aside your hero,
  weapon, base, research and so on, but not your **hero chips**. A player who had bought Boss Breaker, Heavy Hitter
  and Thick Plating fought with up to +12% boss damage, +25% crit damage and +8% HP. A player who had taken Keen
  Eye out fought with less than everyone else.
- **What now:** The Anomaly kit sets hero chips aside too (events.gd, `Events.kit_save`). Every player's hero wears
  the default: Keen Eye only. Your own chips are not touched and come back in every other fight.

## 2. The red "he can join" dot stayed on a hero after you unlocked him
- **What was wrong:** On the Heroes page the roster faces are built once. The red dot was only set then, so after
  you unlocked a hero on the page his face kept the dot until you left the page. The other way round, shards that
  completed a hero while the page was open did not light his dot.
- **What now:** Each time the roster is redrawn, the red dot and the "Spotlight" tag are checked again
  (gear.gd, `_paint_roster`).

## 3. Buying a hero chip left the hero panel out of date
- **What was wrong:** After buying a chip in the chip drawer, the panel under the hero was not redrawn: the chip
  pill missed its red "you can fill a slot" dot, and LEVEL UP could still look affordable with the coins just spent
  (the Level Up sheet re-checks, so nothing was ever paid wrongly).
- **What now:** A buy redraws the hero panel, as fitting and taking out already did (gear.gd, `_hero_chip_go`).

## Checked
- Smoke: SMOKE OK, with a new block "OVERNIGHT HEROES" at the end (anomaly kit wears default chips and gives Keen
  Eye back; dot gone after an unlock on the page; dot lit by new shards; chip pill dot right after a buy).
- Pictures of the Heroes page after each fix (480 x 960): Nyx's face has no dot after he joins; the chip pill shows
  its dot after Gem Magnet is bought.

## Not checked
- Not played on a phone. The long modes check was not run (the fight code was not changed; only the save copy the
  Anomaly fight reads).
