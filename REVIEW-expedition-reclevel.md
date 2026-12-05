# Expedition: recommended level (2026-12-05)

Rudy, 5 Dec: no scaling to the player anywhere. The Campaign stays fixed, Expedition 1 is the intro, and from
Expedition 2 on each expedition keeps its fixed difficulty and SHOWS a recommended player level, so a player knows
what to aim for. He may still try it, and win it, below that level.

## What changed

- **Nothing about difficulty.** `Runs.DIFF`, `diff_stage` and the boards are untouched. Nothing is blocked and there
  are no warning pop-ups.
- **The Expedition page (the ladder):** the open expedition's card has a small pill under "4 stages · 3 lives · 24
  hours" that reads **Recommended Lv 35**. "Lv 35" uses the number font. It is gold when your level meets it and soft
  red when you are below. START is there either way.
- **The locked expeditions ahead** show their level on the right ("Lv 50"), so you can see what is coming. Below
  your level they stay soft grey, not red. I tried red first: three red numbers on a calm page read like warnings.
- **The Modes card** for the Expedition: when it can be started, the second line is "Recommended Lv 35" (gold or
  soft red) instead of the rule line "Reach the last platform. Cards and health carry". While you wait, are locked
  out or have an attempt running, the card says what it said before.
- **Expedition 1 shows nothing.** It is the intro.

## What "player level" means here

It is the **pilot level**: the number Home's avatar shows as your LEVEL (`Turrets.pilot_level` of `pilot_xp`, the
same number as "Rank · Level 31" on the profile pop-up). Hero level would be a poor fit: it belongs to one hero, and
you can switch heroes. The pilot level grows with everything you play (first clears, replays, quests).

## Where the numbers come from

Each expedition is tuned against the kit of the campaign stage where it opens (`Runs.OPEN_AT`: 16, 20, 24 ... 58;
REVIEW-expedition-retune.md). I ran `tools/dev/economy_check.gd` (200 days, all test players) and read the pilot
level each player has when he reaches that stage (between two days, read straight). I used the **regular** player
(one sitting a day) and rounded to 5.

| Exp | Opens at stage | Light | **Regular** | Heavy | Skilled | Won at that kit (retune) | **Shown** |
|---|---|---|---|---|---|---|---|
| 1 | 16 | 18 | 19 | 20 | 18 | 94% | intro, none |
| 2 | 20 | 24 | **24** | 25 | 22 | 94% | **25** |
| 3 | 24 | 27 | **30** | 30 | 26 | 94% | **30** |
| 4 | 27 | 31 | **37** | 39 | 29 | 81% | **35** |
| 5 | 31 | 43 | **52** | 51 | 33 | 75% | **50** |
| 6 | 35 | 48 | **56** | 59 | 37 | 75% | **55** |
| 7 | 38 | 53 | **61** | 66 | 40 | 69% | **60** |
| 8 | 42 | 63 | **72** | 78 | 45 | 62% | **70** |
| 9 | 46 | 69 | 79 (at 49: **84**) | 85 | 52 | 56% | **85** |
| 10 | 50 | 77 | **86** | 92 | 62 | 69% | **90** |
| 11 | 54 | 87 | 98 (at 57: **106**) | 101 | 66 | 56% | **105** |
| 12 | 58 | 95 | 108 (at 60: **114**) | 114 | 72 | 31% | **115** |

- Expeditions 9, 11 and 12 were won only about half the time or less with the kit of their stage, so they read the
  level of a few stages later (49, 57, 60). Expedition 10 is put one step above 9 so the ladder never repeats a number.
- Past expedition 12: +5 an expedition (`Runs.REC_LV_STEP`), since those only add a little health each time.
- The table is a const in runs.gd (`Runs.REC_LV`), with how it was made written above it.

Honest limits:
- The pilot level tracks how much you have played, not how strong you are. A skilled player who rushes ahead will
  see red on a level he can beat (the skilled test player is about 40 levels lower by expedition 12). That is fine:
  it is a hint, never a block.
- The big jump from 35 (Exp 4) to 50 (Exp 5) is real in the model: around stages 27-31 players replay a lot, and
  every replay adds pilot XP.
- The test players do not play Expeditions or other modes, so real players will be a little higher than the model.
  That makes the gold come a little earlier.
- These numbers move with the economy. **Re-derive them after the balance pass** (same run, same columns).

## Checks

- `smoke.gd`: SMOKE OK. New `_check_rec_level`: Expedition 1 has none; every later one is a round number above the
  one before; past the table it climbs 5 an expedition; the player level is the pilot level; met exactly at the
  level, not one below; the tag reads "Recommended Lv 25"; gold when met, soft red below; a locked row shows the
  level alone and stays soft below it; the open card on the ladder has the pill and still has START below the
  level; Expedition 1's card has no pill; a locked row ahead shows it and a beaten one does not; the Modes card
  builds it.

## Pictures looked at (captures_review/reclv/, 480 x 960)

- `run_map_low.png`: Expedition 4 open at pilot Lv 12: red "Lv 35" pill, START there, rows ahead in soft grey.
- `run_map_at.png`: the same at pilot Lv 35: gold.
- `run_map_e1.png`: Expedition 1 open: no pill; the three locked rows ahead show Lv 25 / 30 / 35.
- `modes_low.png`, `modes_at.png`: the Modes page's Expedition card, red and gold.
- Fixed after the first look: the word "Recommended" on the Modes card was smaller than the card's other lines (now
  the same size), and the locked rows ahead were red (now soft grey below your level).

## Not checked

- Not seen on a phone.
- Not played: whether the recommended levels feel right in real play. The win rates are from the earlier retune
  sims, not re-run for this.
- Home's next-goal line ("Expedition 4 is open", goals.gd) was left as it is; only the Modes card and the
  Expedition page show the level.
