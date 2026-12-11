# Review of q_chips (decision 10.h: chips earlier), 10 Dec 2026

Branch `review-q_chips` = main + the builder's branch + this review. Not pushed, not merged into main, no APK.

## Verdict: good to merge (with one fix I made)

The two numbers are as decided, nothing else in the game's numbers changed, and the pages follow. I found one real
problem, fixed it, and it is small.

## What the build changed (I read the whole difference against main)

- `chips.gd`: the round socket for bought chips opens at weapon **Lv.5** (it was 10). One number.
- `hero_chips.gd`: the second hero chip slot opens at **2 stars** (it was 3). One number.
- `gear.gd`: the round socket has its own moment when the upgrade to Lv.5 opens it ("CHIP SLOT" / "Ion Pistol Lv.5.
  A slot for any chip you buy."), and it wears NEW until it is tapped once, per hero.
- Outside the three named files: the quick check (his block plus six older lines that held the old numbers), the
  balance tool (two measuring switches), one line of the waiting 10.g patch.
- No price, reward, enemy or other rule was touched. `guide_walk.gd`, `hub.gd`, `base_tab.gd`, `battle.gd`: untouched.
- The 10.g patch (`tools/dev/c1_weapon_chips.patch`) is still NOT applied and still fits
  (`git apply --check` passes, also after my fix).

## The problem I found, and the fix

**A player who used the new early socket lost the weapon's second shape at Lv.10.**

- Before this change no chip could be fitted below Lv.10, so every weapon reaching Lv.10 took its second shape by
  itself.
- With the socket at Lv.5: a chip fitted at Lv.5-9 makes the game write down that weapon's slots for the first time,
  with the first own slot empty. A written list wins over "wear the newest shape by itself". So at Lv.10 the moment
  said "New chip: ..." but the slot stayed empty and the weapon kept its first shape until he found FIT himself.
  The player who did nothing got the shape; the player who used the new feature did not.
- Shown in one small run: the list as the build wrote it, read at Lv.10: slot 1 empty, shape 1. An untouched weapon at
  Lv.10: second shape in, shape 2.
- **Fix (chips.gd, in `fit`, 2 lines of code):** a chip fitted while none of the weapon's own slots is open yet keeps
  the first own chip in slot 1, hidden until its level. At Lv.10 it shows by itself, exactly as on an untouched
  weapon. From Lv.10 on, what he takes out himself stays out, as before.
- This matters more once 10.g goes in (first shape at Lv.6, one level after the socket): nearly everyone who slots a
  chip at Lv.5 would have hit it.
- The builder's measurements assumed the shape was in, so with the fix his numbers describe the real game.

Not changed (it was already so before this job): past Lv.10, a player who has touched his slots fits the Lv.20 shape
and the Lv.30 capstone by hand (dot on the slot, FIT on the track).

## What I drove myself (real presses, new block `rv_q_chips` at the end of the quick check)

| Case | Result |
|---|---|
| New save, weapon Lv.4: tap on the shut socket | no drawer, nothing written |
| UPGRADE tapped 3 times within 2 frames at Lv.4 | ONE level bought (Lv.5, paid once), ONE moment |
| The moment's words | "CHIP SLOT", "Lv.5. A slot for any chip you buy.", NEW SLOT; "Got it" (44 tall) closes it |
| Socket after the upgrade | open, empty, "Any chip", NEW; 78 x 78 to the touch |
| Socket tapped twice at once | at most one drawer, his name written once, NEW gone for good |
| Second hero with a Lv.5 weapon | keeps his own NEW |
| Dev mode | no NEW, nothing written |
| Lv.9 to Lv.10 | one moment "CHIP SLOT 1", no second mention of the round socket |
| Old save (weapons Lv.12 / 7 / 9) | Lv.12 no NEW, Lv.7 NEW; coins, chips and the other NEW marks untouched |
| FIT pressed in the drawer at Lv.7, then Lv.10 | chip in the socket; second shape arrives by itself (the fix) |

Pictures (captures_review/rv_q_chips/, made by `tools/dev/rv_q_chips_cap.gd` with real presses): the Weapon page at
Lv.4, the moment, the page at Lv.5 with NEW, the chip drawer, the Loadout at 1 star and at 2 stars, an old save at
Lv.7. They read well: the padlock says "Lv.5", the moment is clear, NEW sits on the socket's upper right, the
Loadout's second shield is open at 2 stars and shows two stars under its padlock at 1 star.

## My own measurement (tools/balance_sim.gd, wins out of fights; fresh runs, not his)

"none" = no bought chip. "best" = Arc in the round socket + Heavy Hitter in hero slot 2 (5,000 coins).

| Cell | Mine: none -> best | His: none -> best |
|---|---|---|
| Rook, stage 20, regular kit, by hand | 12 -> 14 of 24 | 17 -> 18 of 24 |
| Rook, stage 20, regular kit, AUTO | 4 -> 4 of 24 | 4 -> 3 of 24 |
| Rook, stage 14, by hand / AUTO (12 fights) | 11 -> 12 / 12 -> 11 | 12 -> 12 / 11 -> 12 |
| Rook, stage 16, by hand / AUTO | 12 -> 12 / 11 -> 12 | 12 -> 11 / 11 -> 12 |
| Rook, stage 18, by hand / AUTO | 10 -> 12 / 10 -> 12 | 12 -> 12 / 11 -> 12 |
| Rook, under-levelled (hero 14, weapon 6), stage 20, AUTO | 0 -> 1 of 24 | 2 -> 4 of 24 |
| Hollow, under-levelled, stage 20, AUTO | 5 -> 4 of 24 | 5 -> 11 of 48 |
| Hollow, under-levelled, stage 20, by hand | 5 -> 6 of 12 | 4 -> 6 of 12 |

- I agree with him: **stages 12-20 do not change in a way anyone can measure.** Differences go both ways.
- **The under-levelled AUTO rule holds.** Rook: 2 of 48 without, 5 of 48 with the best chips (his and mine together).
  Hollow: 10 of 72 (14%) without, 15 of 72 (21%) with. My run did not repeat his jump for Hollow (5 -> 4).
- AUTO was never better than by hand in any cell.
- Nothing was retuned.

## Checks

- Quick check: SMOKE OK (0 failures), with `rv_q_chips` as the last block.
- Long check (every way into a fight, run alone, after my fix): MODES OK: 78 of 78 cases passed.
- `git apply --check tools/dev/c1_weapon_chips.patch`: passes.

## NOT checked

- Nothing on a phone, nothing played by hand from start to end.
- 10.g and 10.h together were not measured (the patch must stay unapplied). Hollow under-levelled on AUTO is the cell
  to measure again when 10.g goes in.
- Only Rook and Hollow, two chip sets; no Expedition, Horde or Boss Rush with early chips.
- Whether a regular player really has 800 to 5,000 spare coins at stages 12-14.
- Rudy's real save (old saves were made inside the check).
- The toast on a shut socket ("This chip slot opens at weapon Lv.5") was read in the code, not seen in a picture.

## Open questions for Rudy

1. After 10.g: a moment at Lv.5 (round socket) and another at Lv.6 (first own slot + new shape). Keep both, or move
   the round socket to Lv.6 so it is one? (The builder's pick and mine: leave it at 5 as decided, look at it on the
   phone.)
2. Rare heroes arrive at 2 stars, so they have two hero chip slots from the day they join. Epic and Legendary heroes
   used to be the only ones who "arrive with the second slot"; that edge is gone. Something else for them in the
   balance pass?
3. Nothing tells the player that the second hero chip slot opened when he reaches 2 stars, except the "1/2" on the
   Loadout square. Enough, or a line in the Ascend moment later?
4. Past Lv.10, a player who has touched his slots still fits the Lv.20 shape and the Lv.30 capstone by hand (old
   behaviour). Should new own chips always go in by themselves when their slot is empty? Not changed here.
5. Small: comments in `battle.gd` (line 47) and `weapon_steps.gd` still say the round socket opens at Lv.10. Words
   for coders only; left alone because other builds are in those files.
