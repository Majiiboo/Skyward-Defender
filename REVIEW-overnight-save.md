# Overnight fixes: saves and progress (2026-12-05)

Four save bugs. Each one had been checked against the code before it was fixed. No balance numbers changed.
Smoke has a new block at the end, "OVERNIGHT: SAVE" (`_check_overnight_save`), with one check for each fix.

## 1. Weapon reset on an old save gave back the wrong things (medium)
**What was wrong.** "Reset for a full refund" works out the refund from TODAY's price list. Before 4 Dec, a weapon
level cost Alloy, Plasma Cells and Void Cores, with Barrels and Lenses only from Lv.15/20. Today a level costs
Barrels from Lv.5 and Lenses from Lv.15, with no Alloy, Cells or Cores. So a player from dev462 with a Lv.25 weapon
got back about 27 Barrels and 15 Lenses (some of which he never paid). He lost the roughly 1,400 Alloy, 190 Cells
and 68 Void Cores he really spent.
**What now.** When an old save (save version below 4) first loads, the game notes each weapon's level at that
moment (save "wpn_paid"). On a reset, the levels below that note pay back the old price: Alloy, Cells and Cores plus
the old Barrels and Lenses. Levels bought after the update pay back today's price. The note is cleared after the
reset. The one-time fold from four weapons to one (very old saves) now uses the old price too. The button's
"full refund" is true again.
(arsenal.gd `paid_old` / `old_need` / `note_old_save`, materials.gd `weapon_need_old`, save_io.gd `_migrate`)
**Not checked / not fixed.** A save that has ALREADY been through the update (Rudy's phone: the dev465-472 test
builds, now save version 6) has no note. Those levels still refund at today's price, because the save does not
show which levels were bought before 4 Dec and which after. The drone's price changed the same way, but the drone
has no reset button, so nothing is lost there.
**Second look (REVIEW-overnight.md):** now fixed with a version-7 save step: a save that came over from dev462 or
older ("hp_convert") and skipped the version-4 note gets its weapon levels noted at the old price. Levels bought in
the day or so on dev465-dev470 count as old-priced too (no record tells them apart).

## 2. A fight resumed after a crash ran at the Heat picked now (low)
**What was wrong.** The crash note held the stage, cards, health and so on, but not the Heat. You could crash a
Heat 0 boss fight, raise the Heat in Campaign, then CONTINUE. Winning at the last wave cleared the new Heat step
and paid its one-time reward, although the earlier waves were never fought at that Heat. Lowering the Heat made
the rest of the fight easier the same way.
**What now.** The note keeps the Heat, and a resumed fight plays at that Heat (battle.gd `_checkpoint`, `_heat_load`).
A note from an older build has no Heat in it, so that fight uses the current pick, as before.
**Not checked.** I did not crash a real fight on a phone. The check sets up the fight's start by hand. The long check
(modes_check) plays every way into a fight.

## 3. A Lab node running when "levels inside nodes" arrived became only level 1 (low)
**What was wrong.** In dev466-469, starting a node paid for the whole node. If it was still running when dev470+
was installed, collecting it gave only level 1 of 3, so levels 2 and 3 had to be paid again (about 1.8 times the price).
**What now.** Such a run (one with no "run_s" in the save) finishes the whole node when collected. It stays marked as
whole after a rush (research.gd `read` / `collect`, save "whole").
**Not checked.** Only the dev466-469 test builds can have such a run. The Lab's tile still says "Lv.1" while that one
old run is going.

## 4. Dev mode left real progress behind (low)
**What was wrong.** Settings says dev mode leaves "your real progress as it is". But four new systems kept what
was done for free in dev mode after it was switched off: heroes unlocked by free beacon opens, Heat steps and their
FIRST rewards on planets not really cleared, free Lab levels, and free hero chips.
**What now.**
- Beacons opened for crystals in dev mode show their roll, but nothing is dealt for real: no shards, no hero
  joins, no daily or luck counter moves (beacons.gd `open`). Beacons you own still open normally.
- Heat: a win only clears a step and pays its reward when the planet is really cleared (heat.gd `won`).
- Lab: a level started in dev mode is noted. Once dev mode is off, those levels are not there, and a free run still
  going is called off. A keystone swapped free comes back. Real levels stay (research.gd `_drop_dev`).
- Hero chips: in dev mode every chip is already yours, so buying one now stores nothing (hero_chips.gd `buy`).
**Not fixed (older behaviour, outside the four new systems).** Free weapon, drone and building levels bought in dev
mode still stay, and a later reset can refund what was never paid. A free Lab rush of a real paid run also stays
done. Fixing those needs one rule for all of dev mode (for example, dev mode plays on a copy of the save). That is a
bigger change, not something to do during the freeze.
