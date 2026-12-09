NOT YET PLAYED BY HAND

# REVIEW c2b: fight feel (COMBAT-PLAN.md, Pass 2, part B)

Built 9 Dec 2026 on top of main + review-c2a (the pick flow). Branch `worktree-wf_5c81e636-f2c-3`, not pushed.
Everything here was checked by tests, by a simulator and by pictures from the PC. Nobody has played it, heard it
or felt it on a phone.

## In short (for Rudy)

Nothing in this part changes what an enemy, a boss, your drone or a building DOES. It changes what you can SEE,
plus two small rules of the plan about the phone's buzz and the short "freeze" after a big moment.

1. **Deaths.** A bigger bug now dies bigger: a wider burst that stays a little longer, more sparks, a soft light
   under it and a lower note. A Scout dies exactly as before. The burst takes the colour of whoever made the kill:
   your hero's element, your drone's violet, the base's white. Where the game does not know who did it, the old gold.
2. **Boss phases.** Every boss already changed at half health (she attacks faster, fires more, hangs lower) and, on
   boss stages, her escorts already came twice as often under a quarter. You could not see either. Now, at those two
   real moments: a warm glow appears under her and STAYS, the sky dims for about one second while the music dips
   (nothing stops, nothing slows, nothing that can hurt you is covered), and she holds her own pieces differently
   from then on (claws wide, arms out, shields parted, ring spread). Her health bar shows a small bright notch
   where the change will come. No new attack, no health or damage change, no moment where she cannot be hurt, no word.
3. **Escorts.** They were already in the game (built 4 Dec): 10 to 50 small bugs trickle through a boss fight. I did
   not change them. The quarter-health mark above is tied to them, so it only shows where escorts really fly.
4. **Drone.** A thin ring in your hero's colour sits under it, and a small light sits on the bug it has picked
   (or on the dome while its Repair Pod is really mending). It does nothing new.
5. **Buildings.** A pod now throws a small fan of sparks in its building's colour when the building really does
   something. Two pods that lit up for nothing are fixed: Repair Bay and Med Bay lit after EVERY wave even with
   nothing to mend, and the Radar lit on every caught runner although catching it is your own work. Two real
   actions that showed nothing now show: Hull Plating softening a hit, and the Reactor when your ability is ready.
6. **Buzz and freeze (written blind).** The phone buzzes only for: hero hit, base hit, Core Pulse, evolution. The
   buzzes for your ability, a boss's entrance and a boss's fall are off. The short freeze ("hit-stop") stays only
   for the Core Pulse and an evolution, and for the beat of a planet boss's fall. It is gone from tough-bug kills,
   caught runners, the ability, a mini-boss kill mid-stage and a boulder landing.

**Did it move who wins? No** (section 3). **Does it cost frames? About 9 more draw calls a frame in a crowded fight (+2%), 4 in Battery saver** (section 2; the script's own time could not be measured honestly on a busy PC).

## 1. What changed, in plain words

**a. Deaths (battle.gd, `_c2b_death`).** Each enemy kind gets a class from the health it is born with: Scouts and
other one-hit bugs (class 0, unchanged), divers and shooters (class 1), the armoured ones such as the Hulk, Crust,
Geode, Nimbus and Bulwark (class 2); a tougher variant counts one class higher. The burst is 1.22 / 1.45 / 1.75
times as wide, lasts 0.46 / 0.52 / 0.6 s (it was 0.4), throws 3 / 6 / 10 more sparks, and the kill sound drops to
0.92 / 0.85 / 0.78 of its pitch. A boss keeps her own fall. The colour: the game already records who dealt each hit
for the DAMAGE list; the last one to hit a bug now colours its death. 70% of the way from the old gold to that
colour, so Luna's pop pictures keep their warmth. All of it is filled light (hollow light is reserved for danger).

*Where this differs from the task as handed to me:* the task summary said "tinted by the enemy family". The approved
plan says "tinted by who made the kill". The plan is the authority, so that is what is built.
*Also:* the plan says "bigger deaths for bigger enemies"; the game has no "size class" for ordinary bugs (their gem
tier is 0 or 1 for all of them), so I used the health each kind is born with.

**b. Boss phases (`_c2b_boss_step`, `_c2b_boss_under`, `_c2b_draw_hush`, `_c2b_bar_notches`; enemy_rig.gd
`posture`).** The step only READS her health; a smoke check makes sure it never writes health, attacks, speed or
the clock. A phase never goes back. The posture uses a share (60%) of the pose each boss already takes when she
"opens" to release her brood, and never goes past it:

| Boss | What she holds differently |
|---|---|
| Thornwing | claws part-spread |
| Hive Mother | claws wide (her old "cracked armour" sparks under half stay as they were) |
| Wrecker | the claw arm hangs lower (the claw itself still opens only when it reaches) |
| Salvage Queen | both claw arms held out |
| Smelter | the furnace mouth held ajar |
| Caldera Queen | both rock arms held out |
| Refractor | the ring of plates held spread |
| Monolith Queen | both blade arms held out |
| Tempest | the six plates held out |
| Stormheart | both arms held wide |
| Overseer | both forearms parted (the bay stays shut) |
| The Sentinel | both shields parted |

The notch: her bar is made of layers (8 for a boss, 5 for a mini-boss), so the notch is drawn only on the layer
that holds the mark. For a boss, half health is exactly the left end of the fifth layer and a quarter the left end
of the third; for a mini-boss they fall in the middle of a layer. At the left end it is a small thing (see "For
Rudy" 3).

**c. The hush.** One second: the sky alone gets about a third darker and comes back, the music dips. It is painted
right after the sky, before the base, the bugs, every shot, every warning and the hero, so all of those keep their
full light. The fight's clock is not touched.

**d. Drone** (`_c2b_drone_ring`, `_c2b_draw_drone_eye`). The ring is steady and never shrinks (only danger shrinks
inward). The eye-light follows the very pick the drone already made.

**e. Buildings** (`_c2b_pod_spark`, `_c2b_wave_pings`, `_c2b_plating_ping`). A pod throws at most once every 0.35 s;
Hull Plating shows at most once every 1.5 s.

**f. Buzz and hit-stop** (`_c2b_buzz_extra`, `_c2b_beat_ok`; one switch, `C2B_STRICT`, puts all of them back).

**Reduce motion and Battery saver** get the cheap version: the death burst exactly as it was with only its colour
changed, the boss glow without its slow breath and without the hotter heart, the posture taken at once, no dimmed
sky, no sparks off the pods (the pod still flashes). Battery saver also drops the soft light round the drone's
eye-light. The drone's ring and the bar notch stay (they do not move).

**A crash in the middle, and old saves:** nothing new is saved. When the fight comes back, a boss already under a
mark is simply shown in that phase, without the one-second show.

**AUTO:** nothing here touches the autopilot or anything it reads.

## 2. The frame budget (stage 52, the same seeded fight, PC)

Tool: `tools/dev/perf_probe.gd`, `PROBE_STAGE=52 PROBE_SEED=1`, 3,600 measured frames (one minute of play) after
1,500 warm-up frames, up to 48 bugs on screen at once (15 on average), 705 sparks at the busiest moment.
"Off" and "on" are the SAME fight frame for frame: only this part's drawing is switched (`SIM_C2B_SHOW=0` / `1`),
its rules stay on in both. (A plain before/after by seed is not the same fight: see section 6.)

| | Drawing off | Drawing on | Difference |
|---|---|---|---|
| Draw calls a frame, normal mode: average | 466.3 | 475.3 | +9.0 (+1.9%) |
| Draw calls a frame, normal mode: busiest frame | 1,088 | 1,098 | +10 |
| Draw calls a frame, Battery saver: average | 507.6 | 511.5 | +3.9 (+0.8%) |
| Draw calls a frame, Battery saver: busiest frame | 1,018 | 1,031 | +13 |
| Sparks alive, normal mode: average / most | 106 / 611 | 118 / 705 | +12 / +94 |
| Sparks alive, Battery saver | 105.5 / 493 | 105.5 / 493 | none (the cheap version) |
| The fight's rules (`_process`), ms: middle / 95 in 100 / 99 in 100 | 1.06 / 1.98 / 2.73 | 1.04 / 1.95 / 2.55 | none |

For comparison, the commit this work started from (main + c2a), same stage and seed, normal mode: 465.9 draw calls
a frame on average, 1,108 on the busiest frame; Battery saver 424.5 and 796. (Those are a different fight from the
rows above: removing the hit-stops shifts every later moment, and with it which cards the test hero picks. The
Battery saver fight happened to become a busier one: 15.7 bugs on average instead of 13.5.)

**What I could not measure honestly today: the drawing script's own time (middle and 95 in 100).** The PC was
running six other Godot jobs. Two headless runs of the same fight gave `_process` 1.60 ms and 1.05 ms, a bigger swing
than anything this part could add, and the run WITH the new drawing came out faster than the run without
(field drawing 2.40 ms middle / 3.32 at 95 in 100 without, 1.48 / 2.48 with). So those numbers say nothing either
way. The draw calls above do not depend on how busy the PC is, and they are the number that matters on a phone.
The first build added 14 draw calls a frame; giving all extra sparks of one death the same spark picture brought
that to 9. Worth re-running `perf_probe.gd` on a quiet PC, and on the phone.

## 3. Did it move who wins? (it must not)

Rook, the game's own kit for each stage, 24 fights a cell, the seven boss stages
(`BL_JOBS=2 BL_HEROES=rook BL_STAGES="5,10,20,30,40,50,60" BL_RUNS=24 bash tools/dev/combat_baseline.sh`).
"Before" = main + c2a, the commit this work started from. "After" = this branch.

| Stage (boss) | By hand, before | By hand, after | AUTO, before | AUTO, after |
|---|---|---|---|---|
| 5 (Thornwing) | 24 of 24 | 24 of 24 | 24 of 24 | 24 of 24 |
| 10 (Hive Mother) | 4 | 2 | 2 | 1 |
| 20 (Salvage Queen) | 13 | 10 | 7 | 5 |
| 30 (Caldera Queen) | 24 | 22 | 20 | 23 |
| 40 (Monolith Queen) | 23 | 24 | 19 | 18 |
| 50 (Stormheart) | 20 | 19 | 9 | 14 |
| 60 (The Sentinel) | 13 | 16 | 5 | 8 |
| All seven | 121 of 168 | 117 of 168 | 86 of 168 | 93 of 168 |

With 24 fights a cell, two runs of the SAME game differ by up to about 5 fights in a cell (COMBAT-BASELINE.md
section 4). The largest move here is 5 (AUTO, stage 50); by hand the largest is 3. The totals move by 4 down and 7
up. That is inside the noise. AUTO stays below hand play on every stage but one cell (stage 30: 23 against 22,
one fight). Fight length by hand: 121 / 290 / 329 / 281 / 294 / 333 / 253 s before, 122 / 286 / 338 / 275 / 291 /
327 / 260 s after. Escorts sent in a boss fight by hand: 10 / 15 / 28 / 27 / 31 / 50 / 42 before, 11 / 15 / 30 /
28 / 29 / 53 / 36 after (unchanged rules; these are averages over different fights).

The only thing in this part that can touch a fight's outcome at all is the removed hit-stop (the world no longer
slows for 0.03 to 0.18 s after a tough kill, a caught runner, the ability or a mini-boss kill). The stage 10 and 20
walls of the baseline are still there, untouched: that tuning is Rudy's, after he plays.

## 4. Pictures (captures_review/c2b/, not in git)

Made by `tools/dev/c2b_shots.gd` (a real window, its own save folder; read its header).

- `normal/boss<stage>_<boss>_a_before.png`, `_b_hush.png`, `_c_phase2.png`, `_d_phase3.png`: all twelve bosses
  (stages 5, 10, 15 ... 60), before a phase (56% health, the notch on the bar), half a second into the hush, settled
  under half, settled under a quarter. 48 pictures.
- `normal/deaths_hero.png`, `deaths_drone.png`, `deaths_base.png`, `deaths_unknown.png`: one row of bugs of every
  class dying at once, smallest on the left, killed by each.
- `normal/drone.png` (the ring, the beam to its pick), `normal/pod_sparks.png` (three pods throwing).
- `still/` (Reduce motion) and `lite/` (Battery saver): the same for stages 10 and 60, and the deaths, drone and pods.
- `crowd52_after.png`: the crowded stage-52 fight of the frame-cost run at its end (normal mode).
- `before/` and `after/`: the simulator's logs and tables. `before_*.log`: the frame-cost runs on the starting commit.

In `still/` the sky does not dim in the hush picture and the claws are already wide (the posture is taken at once);
in `lite/` the deaths keep their old size and only change colour, and no sparks leave the pods.

What I saw in them: the glow reads as a warm halo behind the Hive Mother and the Thornwing; behind the largest
bodies (the Sentinel, the Salvage Queen) the body covers most of it, so I widened it; the posture change is clear
on the Sentinel (shields), the Queens (arms) and the Hive bosses (claws), and small on the Wrecker and the
Refractor. The dimmed sky is visible and nothing live dims with it. Deaths are clearly in three sizes and three
colours. The first pod sparks (2-pixel dots) could not be seen at all against the base's picture, so they are now
six larger dots and a soft light on the additive layer.

## 5. The checks

- `tools/dev/smoke.gd`: "SMOKE OK  (0 failures)" on the final code. New block `_check_c2b` (wiring; classes; colours; the fight's dice untouched
  by a big death; marks equal to the fight's real rule changes; the step never writes; phases never go back; a
  resumed boss shows at once; notch positions; posture 0 outside a boss; pods light only for something real; buzz
  and hit-stop counts; the cheap version; the off switch).
- `tools/dev/modes_check.gd`: "MODES OK: 78 of 78 cases passed" on the final code (own save folder skybound_sim_c2b_modes).
- One older smoke check had to be widened: "every boss kill runs the escort release" read the first 6,000
  characters of `_kill`, and the call already sat at character 5,996 before I touched anything. It now reads 6,600.

## 6. Found on the way

- Escorts were already built and working; the plan's finding "the boss phase is 1 to 3 bugs for two minutes" is
  no longer true (10 to 50 escorts a boss fight, nearly all shot down, none dived into the test player).
- Luna's death pop pictures are ring-shaped puffs. In gold they read as a puff; in a hero's cyan they read a
  little more like a ring. They grow outward and are soft, so they do not look like a warning, but Luna should look.
- The simulator's fights are seeded, but a change in timing (the removed hit-stop) changes the whole fight after
  it, so "the same seed" is not the same fight before and after. For the frame cost I added a switch that turns
  only the DRAWING off (`SIM_C2B_SHOW=0`) so the two runs really are the same fight frame for frame.
- `tools/dev/perf_probe.gd` now also prints "95 in 100".

## 7. For Rudy (yes / no each)

1. **Boss entrance and fall no longer buzz the phone.** The plan's list is strict (hero hit, base hit, Core Pulse,
   evolution), so I followed it. A boss arriving is a big moment and you may want its buzz back. One switch.
2. **The hero's ability no longer freezes the world for a tenth of a second**, and no longer buzzes. Same rule.
   Keep it gone?
3. **The bar notch for a full boss sits at the very left end of a layer** (half of 8 layers is a layer edge). It
   is truthful but small. Alternative for a later pass: a thin whole-health line under the layered bar with the
   two marks on it. That is a new piece of HUD, so I did not build it.
4. **Card pick and victory still buzz** (they come with their sounds, as menu confirmations). The plan's list
   reads as "in the fight"; say if these should go too.
5. **The base's kills burst white**, the drone's violet, the hero's in his element. Laser heroes are cyan, which
   was also the shield's colour, hence white for the base.
6. **A hero hit and a base hit have no hit-stop today** and I added none: the plan allows it there, but a base
   under a crowd is hit many times a second and the world would crawl.

## 8. Not checked

- A phone: frame rate, how the glow and the hush look on a small bright screen, whether the notch can be seen.
- Sound: the lower kill notes and the music dip are written blind. The buzz rules are written blind.
- Play by hand. Every picture is a set-up scene (the boss's health held by the tool), not a played fight.
- The other 17 heroes (colours come from each hero's element; only Rook was looked at) and the other drones.
- Expedition, Horde and Boss Rush were only run by the long check (they pass); no pictures of phases there. In
  Horde and Boss Rush only the half mark shows (no escorts fly there).
- Two bosses on screen at once (Boss Rush pairs): each has her own phase; the one-second hush would simply
  restart for the second.
- Whether the frame numbers hold on a phone's GPU: the PC numbers are draw calls and script time only.

## Review (9 Dec, the independent second look; full write-up in REVIEW-rv_c2b.md)

Branch `review-c2b`. Every changed line was read; the key numbers were measured again with separate runs.

- **The report holds.** Nothing a boss, an enemy, the drone or a building DOES was changed; no reward, price,
  health, damage, attack, unlock or fight text crept in. The escort rule is the same rule under a name.
- **Who wins (my runs, 12 fights a cell, the part switched off against the final code):** by hand 54 of 84
  before, 55 after; AUTO 48 before, 40 after. With the builder's 24 a cell on top: by hand 175 of 252 before,
  172 after; AUTO 134 before, 133 after. No movement. AUTO on stage 20 is the one cell to watch (12 of 36
  before, 6 of 36 after over both sets; maybe chance, and in the safe direction).
- **Frame cost (my run, a quieter PC, same fight):** 503.1 -> 510.7 draw calls a frame (+1.5%), busiest frame
  1,181 -> 1,190; the whole fight script 4.25 -> 4.35 ms a frame in the middle. The builder's "+9" stands, and
  the script time he could not measure is now measured: about a tenth of a millisecond.
- **Fixed:** on the x2 speed button the one-second hush lasted half a second (the music dipped for a whole
  one). It now keeps its real second. Smoke check added.
- **Tool:** `c2b_shots.gd` takes `C2B_HERO` and can skip the bosses.
- **For Rudy and Luna (not code faults):** deaths made by Nyx come out as salmon-red rings, close to how danger
  looks; the pod sparks are faint in a still picture; three boss postures (Smelter mouth, Wrecker arm, the
  part-open plates / shields / ring) hold a piece part-way toward a pose that also announces an attack.
- **Not checked:** a phone, sound, the motor, play by hand, a played fight through a phase at x2 with a tool on
  the clock, Battery saver frame cost, the other heroes in the simulator.
- **Checks on the final code:** smoke "SMOKE OK  (0 failures)"; the long check "MODES OK: 78 of 78 cases passed" (own save folder skybound_sim_rv_c2b_modes).
