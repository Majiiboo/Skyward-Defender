# Expedition balance, part 2 (2026-11-30)

Whole expeditions played headless by the test player (`tools/dev/expedition_sim.gd`), about 900 attempts
in this round. It follows `REVIEW-expedition-balance.md`. Changed: `runs.gd` (numbers and a few small
rules), three lines in `battle.gd` (`_boss_hp`), two texts in `run_map.gd`, the test player, and seven
Expedition checks in `tools/dev/smoke.gd` that had the old numbers written into them. Smoke prints SMOKE OK.
**Nothing here has been played on a phone.**

## The short version

One thing was behind four of the five open problems: **the Expedition cards grow the hero much faster than
the boards grew the bugs** (the damage and fire-rate cards alone multiply to about 48 times), and they grow
him EARLY, then reach their caps. An even "x1.8 a board" was therefore a wall on board 1 (one to seven
cards) and a walk after it. I measured it directly: with bug health at x3 a board, expedition 6 was still
untouched on board 4 (27 times the health), and every lost attempt was on board 1.

So the shape was turned round:

- **Board 1 is now the gentlest.** Fewer and weaker bugs on its final platform and its elites.
- **The later boards climb by a table**, steeply at first and flattening, one row an expedition.
- **Bosses have their own health** (the one line in `battle.gd`), with the bugs round them eased.
- **A lost life patches you up to half and wears the enemy down by a fifth.**
- **From expedition 4 on, hits on the hero grow a little each board**, or nothing could hurt him after board 1.

## 1 to 8: before and after (fair kit, "human" test player)

Before = the 24 attempts a cell of the first review (its "after" column: the game as I found it).
After = 16 attempts a cell on two seed sets (5000, 9000) that were never used for tuning.

| Expedition | Won before | Won after | Winners end, before (hero / shield) | Winners end, after | Lost attempts that ended on board 1, after |
|---|---|---|---|---|---|
| 1 | 20 of 24 | 13 of 16 | 74% / 79% | 58% / 74% | 0 of 3 |
| 2 | 19 of 24 | 14 of 16 | 74% / 82% | 75% / 79% | 0 of 2 |
| 3 | 20 of 24 | 13 of 16 | 70% / 83% | 54% / 80% | 0 of 3 |
| 4 | 17 of 24 | 10 of 16 | 79% / 81% | 62% / 83% | 0 of 6 |
| 5 | 18 of 24 | 11 of 16 | 86% / 98% | 55% / 77% | 0 of 5 |
| 6 | 20 of 24 | 14 of 16 | 98% / 98% | 84% / 81% | 0 of 2 |
| 7 | 20 of 24 | 12 of 16 | 88% / 93% | 76% / 81% | 0 of 4 |
| 8 | 19 of 24 | 12 of 16 | 90% / 98% | 67% / 82% | 0 of 4 |
| all | 153 of 192 (80%) | 99 of 128 (77%) | | | 0 of 29 |

- The win rate is where it was (80% to 77%, inside the noise).
- **Winners of 5 to 8 end at about 70% hero / 80% shield** (were 91% / 97%). The hero is in the asked
  50 to 70% band on two of the four (5 and 8) and near it on the others; the shield is not: see "Not solved".
- Expedition 4 at 10 of 16 looks low; with the tuning seed it is 16 of 24. I left it.
- With the seed set I tuned on added (hits on the hero a touch harder then): 5 to 8 won 72 of 96 (75%).

## 9 to 12 (never played before)

Before, 4 attempts each: expedition 9 won 1 of 4 (all three losses on board 1's final platform, the base
gone), 10, 11 and 12 won 12 of 12 and ended at 82 to 99% hero, 98 to 100% shield. So the steeper
`STAGE_MULT` had NOT made them a wall: 10 to 12 were a free win, and 9 was a coin toss on its first board
only because the fair hero is at his weakest there (level 30, three stars, just before he ascends).

After, with the final numbers (seed sets 1000 and 9000, 8 attempts each):

| Expedition | Kit (campaign stage) | Won before | Won after | Winners end, after (hero / shield) | Young boss lives (median) | Last boss lives | Lost attempts that ended on board 1 |
|---|---|---|---|---|---|---|---|
| 9 | 41 | 1 of 4 | 11 of 16 (69%) | 72% / 91% | 38 s | 74 s | 0 of 5 |
| 10 | 46 | 4 of 4 | 9 of 16 (56%) | 80% / 100% | 20 s | 37 s | 0 of 7 |
| 11 | 51 | 4 of 4 | 9 of 16 (56%) | 79% / 90% | 23 s | 44 s | 0 of 7 |
| 12 | 55 | 4 of 4 | 5 of 16 (31%) | 71% / 100% | 33 s | 76 s | 0 of 11 |

The target was about 70% sliding to about 40%: 69, 56, 56, 31. Honest warning: at 16 attempts a cell
each figure can be 3 wins either way, and these seed sets are the ones I tuned 9 to 12 on (9 and 12 took
five tries; one row gave expedition 12 13 of 16, the next 9 of 16, the last 5 of 16). Expedition 12 may
be a little too hard now. The lost attempts are spread over boards 2 to 5, never board 1. **These four should be the first thing looked at after a real
player reaches them.** Past expedition 12 the table's last row is used and `LATE_HP` adds 4% an
expedition, as before; not played.

## The bosses (problem 2)

`battle.gd` `_boss_hp()` now starts with `if run_mode: return BOSS_HP * Runs.boss_life(_run, _run_kind())`.
Applied alone it had broken expedition 4 (first review). It went in together with:

- the young boss's platform (every board but the last): its bugs at 85% health, its last wave no longer
  30% bigger, and on board 1 the platform is fought two stages lower (fewer bugs);
- the last platform: its last wave 15% bigger (was 30%);
- final platforms and elites no longer grow much with the cards carried (`CARD_HP` 0.15 to 0.05): that
  growth is what made them spikes, and it multiplied the boss too.

| How long it lives (median) | Before | After (expeditions 1-8, validation runs) |
|---|---|---|
| Young boss, final platform of an earlier board | 6 to 14 s | 18 to 26 s (half of them between about 15 and 40 s) |
| Last boss | 28 to 57 s | 36 to 48 s |
| Champion's mini-boss | about 22 s | 11 to 35 s by expedition (few met: 1 to 9 each) |

The asked 20 to 35 s for the young boss is met in the middle; about a quarter still die under 15 s (a
hero whose cards ran away) and a quarter live past 40.

## Three lives (problem 4)

`LIFE_MEND` 0.5: a lost life (not the last) lifts hero, shield and hull to at least half.
`LIFE_EASE` 0.8: the fight he takes right after has 80% of its bug health, for each life lost since he
last cleared a stop. The map says so: "Life lost. 2 left. Patched up. The enemy is worn down too."

Same expeditions (5 to 8), same seeds, same other numbers, 32 attempts each way:

| | Second chances OFF | ON |
|---|---|---|
| The fight right after a lost life is won | 12 of 31 (39%) | 19 of 26 (73%) |
| Attempts that lost a life and still won | 3 of 16 | 5 of 14 |
| Expeditions won | 19 of 32 | 23 of 32 |

Over the validation runs of 1 to 8: the fight after a lost life was won 71 of 98 times, and 26 of the 55
attempts that lost a life still won. Before, the first review counted that as "about one life".
A lost life is still the best sign that the attempt will fail (about half do): the same weak build meets
a harder board next.

## Under-levelled players (problem 5)

A kit SIX campaign stages under, expeditions 4, 6 and 8, 8 attempts each on a fresh seed set:

| | Before (first review, 16 each) | After |
|---|---|---|
| Won (4 / 6 / 8) | 1 / 4 / 6 of 16 | 0 / 0 / 3 of 8 |
| Lost attempts that ended on board 1 | "usually" | 0 of 21 |
| ... on board 2 / 3 / 4 | | 12 / 6 / 3 |
| ... at a plain fight / an elite / a boss | | 14 / 4 / 3 |

Half done. Nobody under-levelled falls on the first board any more, and he wins less than before, which
is right. **But he falls at ordinary fights early on board 2, not at a champion or a boss**: the step from
board 1 to board 2 is the big one (x2.5 to x5 bug health), and that is where a weak kit is found out.
Making the champion and the bosses the gate would need the step spread over board 2's rows; I did not
have the hours to re-measure everything after such a change. One for the owner.

## What I changed

`runs.gd`:

| Dial | Was | Now | What it does |
|---|---|---|---|
| `STAGE_UPS` (new) | x1.8 a board | a row an expedition, e.g. 1 / 2.5 / 5.5 (2, 3), 1 / 3.2 / 8.5 / 20 (5-7), 1 / 4.3 / 12.2 / 27.5 / 51 (11) | Bug health of each board against the first |
| `DIFF` | ..., 33, 36, 41, 46, ... | ..., 32, 36, 41, 49, ... | Expedition 7 a stage easier, 10 three stages harder (the fair hero is weak at 7, strong at 10) |
| `FIRST_HP`, `FIRST_FINAL_HP`, `FIRST_UP` (new) | 1 / 1 / (2 for the final, 1 for elites) | 0.85 / 0.65 / 0 | Board 1: its bugs' health, its final platform's, and how many stages up its final platform and elites are fought |
| `MINI_BOSS_LIFE`, `CHAMP_BOSS_LIFE`, `FINAL_BOSS_LIFE` | 1 / 1 / 1 (and not read) | 4.5 / 1.3 / 1.6 | The boss's own health |
| `BOSS_STEP` (new) | | 1.8 | A boss's health climbs x1.8 a board whatever the table says (at x27 and x81 the last boss lived 130 to 330 s) |
| `MINI_PLATFORM_HP`, `BIG_WAVE_MINI` (new), `BIG_WAVE` | 1 / 1.3 / 1.3 | 0.85 / 1.0 / 1.15 | The bugs beside a boss |
| `CARD_HP`, `CARD_HP_CAP` | 0.15 / 2.5 | 0.05 / 1.5 | Final platforms and elites grow less with the cards |
| `LIFE_MEND`, `LIFE_EASE` (new) | 0 (off) | 0.5 / 0.8 | The second chance |
| `HIT_STEPS` (new) | | 0 for 1-3, +15% a board on 4, +45% a board from 5 | Hits on the hero grow with the board |

Also there but switched off: `CARD_HP_PLAIN` (ordinary fights growing with the cards).

`battle.gd`: only `_boss_hp()` (three lines). `run_map.gd`: the "Life lost" line and the lives tip.
`tools/dev/smoke.gd`: seven Expedition checks follow the new numbers (first-board ease, a lost life
mends); no check was removed.

## How I got there (so nobody repeats it)

| Tried | What happened |
|---|---|
| x3.0 a board, nothing else (4 attempts each) | 3, 4: 0 of 8, the hero dies on boards 2-4. 6: boards 2-4 untouched, all losses on board 1. 8, 10: fine until the last platform, whose boss then lived 130 to 330 s |
| First-board ease + boss life + lives + a table 1/4/12/30 on 5-8 | 12 of 24: too steep, but pressure on every board for the first time |
| Table 1/3.2/8.5/20, `CARD_HP` still 0.15 | 18 of 32; most lost attempts ended on a final platform or an elite: spikes |
| ... `CARD_HP` 0.05, young platform 85% | 23 of 32, but winners still at 93% hero |
| ... hits on the hero +30% a board | 25 of 32, winners 80% hero / 81% shield |
| ... +60% a board, young boss x4.5 | 22 of 32, winners 75% / 86%, the hero starts dying at the last boss |
| +30% a board on expeditions 1-3 | Too much: every lost attempt was the hero, winners at 38 to 54% health. Off for 1-3 |

## Not solved, and what I did not check

1. **The shield of winners is still about 80%**, not 50 to 70. The base is what ends attempts, so every
   push on it costs wins. Hero health came down instead (about 70% on 5-8).
2. **Under-levelled kits fall at ordinary fights of board 2**, not at a champion or boss (above).
3. **9 to 12 are 16 attempts a cell.** The slide is roughly there, not proven.
4. The fair kit is still an assumption, and the table leans on where that kit ascends (7 weak, 10 strong).
5. One hero (Rook, pistol), the "mixed" path, the "human" player. **AUTO not measured.** Other heroes not measured.
6. The new "Life lost" line was not seen in a capture.
7. Fights are still much the same length everywhere (about a minute).

## For the owner to decide

- **Hits on the hero grow by the board** (+45% a board from expedition 5). It is not written anywhere a
  player sees. Without it he ends long expeditions untouched. Keep it hidden, show it, or drop it?
- **A lost life patches you up to half.** Generous on purpose (three lives were worth one). 35% is the
  other sensible value.
- **Where an under-levelled player should fail.** Today: early on board 2. If it must be the champion or
  the boss, the board-2 step has to be spread over its rows (a day of re-measuring).

## Running the tool

As in the first review, plus:

- `EXP_UP=1,3,7,14,24` one board table for every expedition of the sweep; `EXP_UP=off` the old even rule
- two sweeps at once need two save folders: give each process its own `APPDATA` (see the tool's header)
- `EXP_BOSS_HOOK` is gone (the game reads the boss dials itself now)
- the summary now also prints, per expedition: young boss / last boss times apart, how many attempts lost a
  life and still won, and how the fight right after a lost life went

The numbers before this round come back (nearly: board-1 elites are then a stage too high) with:

    EXP_UP=off
    RAGE_FROM=99 (inside EXP_SET: the Enraged pack off)
    EXP_DIFF=5,8,11,15,23,26,33,36,41,46,51,55
    EXP_SET=FIRST_HP=1,FIRST_FINAL_HP=1,FIRST_UP=2,CARD_HP=0.15,CARD_HP_CAP=2.5,MINI_PLATFORM_HP=1,BIG_WAVE_MINI=1.3,BIG_WAVE=1.3,CHAMP_BOSS_LIFE=1,MINI_BOSS_LIFE=1,FINAL_BOSS_LIFE=1,LIFE_MEND=0,LIFE_EASE=1,HIT_STEP=0

---

# Addendum, 2026-11-30 evening: the red look, the Enraged pack, and what main's changes did

## 1. The Champion gets the look

On the board, the figure hovering on a Champion platform now sits in a soft red glow that pulses (two
glows behind it, a thin red wash over it). Light only: Luna's figure is drawn as it was. The turning red
ring stays. Pictures: `captures_review/expedition/board_champion_red.png` (and `_b`). It reads at a glance.

## 2. The Enraged pack (new)

Rudy: "by chance, there could be a platform that has enemies on it, and the enemies could have an
advantage or be tougher ... glowing red ... in later, more difficult expeditions ... very random."

- From expedition 5 on, each board has a chance (35%, +3 points an expedition, 60% at most) that ONE
  ordinary fight platform after row 1 is an **Enraged pack**. Any way, forced row or not.
- On the board: its figures glow red like the Champion's and its deck's rim is red. No ring (the ring is
  the Champion's mark). Tap it: "Enraged pack. More of them, and angry. Win: a better card".
  Picture: `captures_review/expedition/board_enraged_pack.png`.
- In the fight: MORE BUGS first. Every wave has 35% more of them and it is fought one stage further up.
  No extra health (the dial `RAGE_HP` is there, at 1.0).
- It pays one pick from an elite-grade offer: uncommon cards where a plain fight offers commons. The prize
  sheet is titled "Enraged pack prize".
- It is a flag on the platform (`"rage": true`), not a new kind: everything that asks "is this a fight"
  answers as before, and a run saved before today has no flag and plays unchanged (smoke checks both).
- **Inside the fight nothing looks different.** A red tint on those bugs would have to go through the
  shared enemy drawing, which already tints for frost, fire and the other statuses; I left the fight alone.
- Dials in `runs.gd`: `RAGE_FROM` 5, `RAGE_CHANCE` 0.35, `RAGE_CHANCE_STEP` 0.03, `RAGE_CHANCE_MAX` 0.6,
  `RAGE_UP` 1, `RAGE_CROWD` 1.35, `RAGE_HP` 1.0.

Measured: expeditions 5, 8 and 10, the same two seed sets off and on, 16 attempts a cell (after the
correction of section 3).

| Expedition | Won, pack OFF | Won, pack ON | Enraged packs fought / lost | Attempts that ENDED on one | Lowest inside that fight (hero / shield) |
|---|---|---|---|---|---|
| 5 | 8 of 16 | 11 of 16 | 7 / 0 | 0 | about 70% / 70% |
| 8 | 10 of 16 | 11 of 16 | 10 / 3 | 1 | about 60% / 45% |
| 10 | 6 of 16 | 5 of 16 | 21 / 7 | 1 | about 65% / 30% |
| all | 24 of 48 (50%) | 27 of 48 (56%) | 38 / 10 | 2 of 48 | |

So: a scare that costs health, lost about one time in four, ending an attempt now and then (2 of 48).
The whole-expedition win rate did not go down (up 6 points: noise, plus the better card).
The test player takes one only when healthy, as he does an elite, unless the row is forced.

## 3. Main's changes: the Expedition from 5 up broke, and a first correction

Re-running my earlier cells after merging main:

| Expedition | Before main's changes | After them |
|---|---|---|
| 2 | 14 of 16 | 14 of 16 |
| 6 | 14 of 16 | 7 of 16 (5 of 8 with the pack off, 2 of 8 with it on) |
| 10 | 9 of 16 | 0 of 8 with the pack off, 1 of 16 with it on; most losses on BOARD 1 |
| 5, 8 | about 11 and 12 of 16 | 3 of 8 each (pack off) |

**The cause is not the fight changes, it is the economy change.** The "fair kit" (what a sensible player
owns on reaching a campaign stage, at the game's prices) is now far weaker late: at stage 46 it was a
level 38 four-star hero with a level 21 weapon, it is now level 27, three stars, weapon 14. At stage 9
it is unchanged, which is why expedition 2 did not move. Everything I tuned from expedition 5 up was
tuned against the old, richer hero.

What reaches an Expedition fight from main, for the record:
- the element rule (x1.2 / x0.9): yes;
- the campaign crowd dials (more bugs from stage 6): **no**. The crowd is switched off in every
  trial-type fight and an Expedition fight is one; its bug counts come from the wave tables, unchanged;
- the family habits (from toughness stage 11) and the planet-boss attack dials: yes, they are in the fights.

**First correction (in):** the toughness table `DIFF` for expeditions 5 to 12 is re-based on what the new
kit is worth: 21, 23, 25, 28, 30, 31, 33, 35 (was 23, 26, 32, 36, 41, 49, 51, 55). Measured after it,
pack off and on together, 32 attempts each: expedition 5 won 19 of 32 (59%), 8 won 21 of 32 (66%),
10 won 11 of 32 (34%); expedition 6 (pack off) 11 of 16. No attempt ended on board 1.

**This is not a re-tune.** Before the economy change those were about 70%, 75% and 56%; they are 10 to 20
points under now, expedition 10 the most. Expeditions 7, 9, 11 and 12 were not played after the re-base
at all. The board tables, boss lives and hit steps were left as they were. **Once the economy numbers are
settled, expeditions 5 to 12 need the full sweep again** (about half a day of machine time); doing it
before they settle would be wasted. A smoke check said "expedition 12 starts at stage 50 or more": it now
says the table climbs and ends at 30 or more.

## For the owner

- The word and its line ("Enraged pack", "More of them, and angry. Win: a better card") are mine: change freely.
- Should Enraged bugs also look red INSIDE the fight? Possible, but it touches the shared enemy drawing.
- The economy and the Expedition have to be tuned in that order.
