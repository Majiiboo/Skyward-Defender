# Family ways: each enemy family attacks its own way (2026-11-30)

Branch `worktree-agent-af33bca64df8b59b5`. Code: the FAMILY WAYS block of `battle.gd` (after `_pick_step`),
seven one-line hooks elsewhere in `battle.gd`, two lines and two dials in `tools/balance_sim.gd`.

## What each family does now (one line a player would understand)

| Family | Habit | How you see it coming | Your answer |
|---|---|---|---|
| Hive (Scouts) | Some Scouts stop darting, drop onto your shield, sit there and peck at it. | They sit on the dome, bobbing, with a spark at each peck. | Fly down and shoot them off your roof. One left alone goes away after 8 seconds. |
| Scrap machines | A broken machine pulls in loose Junk Bolts and bolts them on: it is mended and a little tougher. | A thin gold line from the bolt to the machine while it is pulled; sparks when it lands. | Shoot the Junk Bolt on its way. |
| Magma creatures | A Spitfire you kill (and a few Cinder Flies) lets one drop of lava fall straight down. | The drop itself, falling from where the creature was. | Do not sit under what you just killed, or shoot the drop. It does nothing to the base. |
| Crystal | A living Geode protects the crystals near it: they take about a third less damage. | Lines of violet light from the Geode to each one, and a diamond round it. | Break the Geode first. |
| Plasma storm | A Nimbus stops, then throws lightning straight down. | The cloud stops moving; a flickering dashed line drops from it and fills in for 0.9 s. | Step out of the line. It hurts only the hero. |
| Sentinels | Probes fly as a wedge with a Gunner tucked behind the point. | The wedge holds its shape for 3.2 s. | Break the wedge to reach the Gunner. (Unchanged, only checked.) |

No text was added to the fight screen. None of it happens before stage 11, in the Try window, or with `SIM_WAYS=0`.

## What I found in the two that already existed

- **Hive pickers never happened.** A Scout that settled on the shield was dropped from the fight in the same
  frame (a missing line in `_update_enemies`), so it just vanished: 3 to 8 "settled" a stage, 0 pecks ever.
  Fixed. Then, because they now really sit:
  - they drop for the roof from 30% of the way down the sky (at cruising pace almost none arrived);
  - peck damage 1.6 -> 1.2, at most 3 sitting (was 4), and one that nobody answers lets go after 8 s
    (so the worst it costs is about one crash, 12, never the whole shield);
  - the autopilot and the test player come DOWN under the shield line while one sits, and go back up after
    (`_ways_dip`). Without that AUTO could never reach them: it only fires upward.
  - **They start at stage 11 now, not stage 3** (the task's rule: nothing new on the first planet). One
    constant, `PICK_FROM`, puts it back.
- **Sentinel escort** happens 17 to 24 times in a stage-58 fight and reads on screen. Left as it was.

## Numbers

Simulator, fair kit (`SIM_KIT=auto`), final settings, 8 runs a cell: wins, then lowest shield (average).

| Stage (planet) | By hand, off | By hand, on | AUTO, off | AUTO, on |
|---|---|---|---|---|
| 13 (Scrap) | 7/8, 23% | 7/8, 25% | 7/8, 6% | 8/8, 18% |
| 18 (Scrap) | 8/8, 39% | 8/8, 51% | 8/8, 43% | 8/8, 31% |
| 28 (Magma) | 8/8, 50% | 8/8, 51% | 6/8, 23% | 6/8, 23% |
| 38 (Crystal) | 7/8, 35% | 7/8, 41% | 4/8, 7% | 1/8, 0% |
| 48 (Plasma) | 8/8, 74% | 8/8, 70% | 6/8, 38% | 7/8, 36% |
| 58 (Sentinel) | 7/8, 62% | 8/8, 75% | 8/8, 46% | 5/8, 28% |
| all | 45/48 | 46/48 | 39/48 | 35/48 |

Hero health lowest (average) moves by 0 to 12 points either way; nothing systematic.

The two AUTO cells that look bad were re-run larger:
- stage 38 AUTO, 16 runs each: off 9/16 (shield 6%), on 9/16 (shield 4%). The 1/8 above was luck: stage 38
  on AUTO is a coin toss with or without this work.
- stage 28 AUTO, 14 runs each, all habits on: 13/14 and 13/14 (off: 12/14).
- stage 58 AUTO was NOT re-run larger. Earlier sweeps there (earlier settings): off 4/6 and 7/8, on 4/6 and 6/8.

Honest reading: the noise between two identical sweeps is as big as any difference here. By hand the habits
cost nothing measurable in wins. On AUTO they may cost a little at the late stages; I cannot tell it from luck
with these run counts.

Tuning that the numbers forced (first values -> final):
- Scrap: small machines left a Junk Bolt 35% of the time, mend 60%, plated to 150% -> 10%, 35%, 125%.
  At the first values stage 13 by hand fell from 39/42 to 19/24. After: 39/40.
- Magma: half of all Cinder Flies dripped -> 15% (every Spitfire still does). At 50% and 30% AUTO lost stage 28
  more often (4/8 and 9/14 against 18/22): it kept dodging drops and stopped covering the base. About 100 drops
  a stage now, was 165.
- Crystal: reach 150 px and half damage -> 120 px and 65% of the damage, after one sweep showed 4/6 against 6/6
  by hand at stage 38.

How often each habit happens in one fight (by hand, final settings, typical run):
stage 13: 6 pickers / 18 pecks, 18 salvages; stage 18: 43 salvages; stage 28: about 100 lava drops;
stage 38: 57 wards, 72 softened hits; stage 48: 2 to 15 strikes; stage 58: 24 escorts, 6 to 11 strikes.
The test players dodge nearly every strike (1 hit in about 30).

## Captures (in `captures_review/`, not committed)

`ways_hive_pickers.png`, `ways_scrap_salvage.png`, `ways_magma_drips.png`, `ways_crystal_wards.png`,
`ways_plasma_warning.png`, `ways_plasma_strike.png`, `ways_sentinel_escort.png`.
All are STAGED (`_dbg_ways`, through `tools/dev/capture.gd` with `CAP_CALL="_dbg_ways|scrap"`): the creatures
are put in the middle of the sky and the real code runs on them. I looked at each one.

## What I could not make visible, or did not check

- No capture from an ordinary, unstaged fight: only the staged ones and the simulator's counters.
- A machine that has been plated looks the same as before once the sparks are gone. There is no picture for
  "plated" and I did not draw one over Luna's art.
- The lava drops are Luna's Spitfire shot at its normal size: small. Readable, not striking.
- In the Sentinel capture the Gunner sits behind the wedge and partly behind the stage card.
- Whether the Sentinel escort changes the result at all: not measured on its own.
- Nothing was played on a phone. No sound was heard (a Nimbus charging reuses the spit sound).
- Horde, Boss Rush, Expedition, trials: the habits run there too (the two old ones did), not measured.
- The Hive pickers on AUTO: the autopilot now flies low while one sits. Not judged by eye for how it looks.

## For Rudy to decide

1. Hive pickers now start at stage 11 (they were written for stage 3 but never worked). Keep 11, or let them
   in earlier?
2. Lava drops can be shot down like any small shot. If they should force a sidestep every time, they would
   have to be un-shootable, like a boss's shots.

## Art that would help (not needed)

- `enemies/scrap/plate_patch.png`, 96 x 96, transparent: a small riveted patch of scrap metal, seen from above,
  same style as the Scrap machines, to show on a machine that has bolted a Junk Bolt on.

## Dials

`SIM_WAYS=0` all off. `SIM_WAYS_OFF=hive,scrap,magma,crystal,plasma,sentinel` turns only those off.
Every sim run prints a `ways:` line with the counts.
