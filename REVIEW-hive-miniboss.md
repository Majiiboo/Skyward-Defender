# The Hive's own mini-boss: the Thornwing (2026-12-02)

Rudy's decision: the Hive (planet 1) used the Hive Mother as BOTH its mini-boss (stage 5) and its boss (stage 10).
Every other planet has a mini-boss of its own. Now the Hive does too.

## What it is
- **The Thornwing**, a Hive warrior. No egg sac, no eggs, no bugs released, no Divers launched.
- It fights with venom, as Rudy asked ("more spread shots, maybe like a wall of poison").
- Where it appears: stage 5 (the planet's zone-A mini-boss), and everywhere the game asks for "the Hive's young boss"
  (`StageData.FAMILY_BOSS[0][0]`): the first round of **Boss Rush**, the Hive's young boss in **Horde**, an
  **Expedition** whose family is the Hive (young boss platform, champion's mini-boss). The Hive Mother stays the
  boss of stage 10, and still turns up mid-stage as a "young Hive Mother" from stage 22 on (unchanged).

## What it does (one line a player would understand)
It takes four attacks in turn, with a pause between each (like every boss):
1. **Spines.** It rears back (its claws spread, green venom light gathers at the tip of its head, three faint green
   lines show the fan) for 0.65 s, then throws a FAN of slow venom spines at you: 3 spines, 4 when it is below half
   health. One always flies straight at you; the others are about a hero-width-and-a-half apart further down.
   *Answer: slide a little sideways, between two spines.*
2. **Wall of poison.** It rears back for 0.95 s while a dotted green line shows where the wall will be and two bright
   posts mark its ONE gap. Then a wall of green mist drifts down the whole sky (72 px a second, 86 when angry, about
   4 to 6 seconds to reach you). Touching it outside the gap: a light hit and the Hive Mother's poison (4 s).
   The gap is 124 px wide (the hero is about 28); its middle is never closer than 100 px to either edge of the screen
   (so its side stays at least 38 px from the edge), and it is always
   70 to 190 px to one side of where you were, so you always have to move but can always make it.
   *Answer: slide into the gap before the wall reaches you.*
3. **Spines** again.
4. **Aimed shot.** The target mark every boss has (follows you, stops, one fast spine comes there).

After each Spines and Wall it hangs open for 0.8 s. **While it rears and hangs open its weak point is open**
(the usual gold reticle, x2.5 damage). *Answer: shoot it while it rears.*

Its spines and the wall hurt the HERO only: a spine that misses fizzles on the force field (as every boss shot aimed
at the hero does), and the wall thins away just above the dome. The base is pressed only by the wave around it.
No new text on the fight screen (the poison uses the Hive Mother's existing poison look).

## Its look (a stand-in until Luna's art)
Built from Luna's existing Hive pieces (nothing drawn in code): the Diver's lance-shaped body, legs, feelers and
wings, drawn about two and a half times a Diver's size with slower wings, and the Hive Mother's two claws at its
shoulders. The claws spread and the body lifts as it rears. Menus (Collection, Campaign trail plate, stage intel)
show the Diver picture as a stand-in until `enemies/thornwing.png` exists; then they switch by themselves.

Luna's brief: Desktop `Luna to-do 3 Dec/2 hive mini-boss/brief.md`, with references (Hive Mother, Diver, Spitter,
the diver wing piece, the Overseer's whole + pieces as a parts example, and a capture of today's stand-in).
When her pieces come, a cutter and a small change to `EnemyRig.draw_thornwing` are still needed.

Pictures: `captures_review/hivemini_rear.png` (rearing, the fan's lines), `hivemini_spread.png` (the fan in flight),
`hivemini_wall_warn.png` (the wall's line and gap posts), `hivemini_wall.png` (the wall drifting down).
What I changed after looking: the spines were too thin to read on the dark sky (made longer and thicker); the
mist read as a row of beads (each puff now a little up or down, with a soft wide edge).

## Numbers
Simulator, `SIM_KIT=expect` (the kit stage 5 expects), 16 runs each (double the 8 asked, the cost was small).
"In the boss fight" = from the moment it can be hurt until it dies.

| Stage 5 | Wins | Boss fight | Hero lost in it (avg) | Hero lowest in it (worst) | Hero lowest whole stage (avg / worst) |
|---|---|---|---|---|---|
| Thornwing, by hand | 16/16 | 34 s avg (26-54) | 5% | 77% | 95% / 77% |
| Thornwing, AUTO | 16/16 | 35 s avg (23-58) | 8% | 62% | 89% / 62% |
| old young Hive Mother, by hand | 16/16 | 29 s | 3% | (avg 97%) | 94% / 77% |
| old young Hive Mother, AUTO | 16/16 | 30 s | 3% | (avg 97%) | 94% / 77% |

A new player (fresh save: Lv.1 hero, no kit), by hand, 8 runs: Thornwing 8/8 (boss fight 60 s, lowest hero health
in the stage 43% at worst), old Hive Mother 8/8 (55 s).

Walls a fight: 1 to 3 (every fight saw at least one). The test players were caught by a wall once in 32 fights;
they find the gap with the same rule the autopilot uses (`_thorn_threat`).

Later places it appears (stage 31 kit, 4 runs each, by hand and AUTO):
- Boss Rush: it is round 1; passed in 8 of 8 runs, the runs then reached wave 20 to 24. No wall hits.
- Horde: downed in 3 to 20 s, the hero lowest 75% during it.

Honest reading: stage 5 stays an easy win, as before. The Thornwing is a little harder on the HERO than the young
Hive Mother (she mostly pressed the base through her Scouts), and a little longer (I raised its health 60 -> 70
after the first sweep showed 23 s against her 29 s). AUTO plays a bit worse than by hand, as it should.

Tuning after the first sweep: the wall came LAST in the round and most fights ended before it (0 or 1 walls a
fight); it now comes second, so every fight sees it.

Dials (simulator): `SIM_THORN_WALL_SPEED`, `SIM_THORN_SPINE_DMG`, `SIM_THORN_WALL_DMG`, and `SIM_HIVE_MINI=old`
puts the young Hive Mother back at stage 5 for a comparison.

## Code
- `stage_data.gd`: the `thornwing` entry (name, codex line, `tex_stand_in`), `boss_id` (mini of the Hive),
  `FAMILY_BOSS[0] = ["thornwing", "hive_mother"]`, the `HIVE_MINI_OLD` dial.
- `battle.gd`: the THORNWING block (after the signature moves); one-line hooks in `_boss_attack` (its round),
  `_boss_sig`, `_boss_mouth`, `_boss_weak`, `_boss_move` (no brood, no Divers), `_draw_enemy`, the new-enemy card
  icon, the boss bar name (no "YOUNG"), the boss-comes-last list, the frame tick, the bullet drawing, the autopilot's
  threat, the stage reset, `_boss_pieces`, `BOSS_SHOT`. Capture hook `_dbg_thorn|spines|fan|wall|walldrift`.
- `enemy_rig.gd`: `draw_thornwing`, `thornwing_tip`, `draw_any`, `warm` (its stand-in pieces are loaded up front).
- `codex.gd` (enemy picture only) and `stage_intel.gd`: the stand-in picture. `afk_wallpaper.gd`: draws it.
- `tools/balance_sim.gd`: the test player sees the wall; a "thornwing:" line per run; the three dials.
- `tools/dev/smoke.gd`: stage 5 spawns it; no brood; its round; the gap is always fair; in the gap nothing
  happens, beside it a hit and poison; the old "Hive Mother at 5" expectations updated (Boss Rush line too).

## Not checked
- On a phone, and by a person's hand: whether 0.95 s of warning and a 124 px gap FEEL fair, whether the mist reads
  on the small screen, the frame rate with a wall on screen (about 70 soft dots a frame).
- Sound: it reuses the "spit" sound at lower pitches; nobody has listened.
- The Expedition with a Hive family was not simulated on its own (the long check `modes_check` passed 78 of 78, which plays every mode once, but not necessarily a Hive expedition).
- Elite stage 5 and Today's Mission on stage 5 were not simulated.
- The death pieces it throws are the Diver's wing and the Hive Mother's claws (stand-in); there are no
  `thornwing_chunk_*` death shards until Luna's strip is cut.

## Small taste questions for Rudy
- The name "Thornwing": keep it, or another?
- Should the wall also come in Elite faster, or with a narrower gap?

## Review fixes (second pass)
- A wall stops hurting the moment it starts thinning over the dome (before, a low-flying hero could be hit by
  a wall drawn at 10-40% strength, and the autopilot already treated a thinning wall as gone).
- When the Thornwing dies, its walls thin away at once and hurt no one; they are also wiped with the other boss
  shots at a boss's arrival, entrance and defeat (Boss Rush: no wall falls into the next boss's entrance).
  Smoke checks it.
