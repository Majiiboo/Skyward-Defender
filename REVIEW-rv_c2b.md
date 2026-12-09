NOT YET PLAYED BY HAND

# REVIEW rv_c2b: the second look at "fight feel" (COMBAT-PLAN.md, Pass 2, part B)

9 Dec 2026. Branch `review-c2b` (main + the pick-flow review + the builder's two c2b commits + one review commit).
Not pushed. The builder's own write-up is REVIEW-c2b.md; this is the independent check of it.
Everything below comes from reading the code, the simulator, a frame-cost tool and pictures taken on the PC.
Nobody has played it, heard it, or held it on a phone.

## In short (for Rudy)

- I read every changed line. The part does what the builder says and nothing more: it changes what you SEE
  (deaths, boss phases, the drone, the pods) and two small rules about the phone's buzz and the short freeze.
  No reward, price, enemy health, damage, attack, unlock or fight text was touched.
- My own simulator runs agree with the builder's: who wins did not move beyond the usual swing.
- My own frame-cost run agrees too: about 8 more draw calls a frame in a crowded fight (+1.5%).
- One real fault found and fixed: on the x2 speed button the sky's one-second hush lasted only half a second
  (the music still dipped for a whole one). It now keeps its real second at every speed.
- Three things you should look at on the phone before this is called done (section 5).

## 1. What I checked, and how

| Claim | How I checked | Result |
|---|---|---|
| Nothing a boss DOES changes in a phase | Read `_c2b_boss_step` and everything it calls: it writes only its own two notes on the boss, the hush timer and the music dip | True |
| The two marks are real | Read `_boss_move` / `_boss_attack` (angry under half: every boss, mini-bosses too) and `_escort_tick` (escorts twice as often under a quarter, only where escorts fly) | True; the quarter mark is shown only where escorts fly |
| The hush hides no danger and slows nothing | It is one dark rectangle painted right after the sky and before the base, bugs, shots, warnings and hero; the clock is not read or written | True (pictures: only the sky and the far planet dim) |
| The posture uses her own pieces | Read all 12 rig changes in enemy_rig.gd: each is a share (at most 60%) of the pose she already takes when she opens; no new picture | True |
| The posture cannot leak onto another drawing | It is set just before a boss is drawn and put back to 0 right after, with no way out in between | True |
| Escort rule unchanged | Compared the old condition with the new named one, term by term | Same |
| Pods light only for something real | Read each of the changed pings against what the building does (Hull Plating really takes a share off every base hit; the Reactor really shortens the ability's wait; Repair Bay / Med Bay conditions match the mend that follows) | True |
| Deaths: a Scout as before, the fight's dice untouched | Read `_c2b_death`; the extra sparks use their own dice | True |
| Buzz and freeze follow the plan's list | Listed every buzz and every freeze in battle.gd | True. Kept: hero hit, base hit / base fall, Core Pulse, evolution; and the freeze of a planet boss's fall |
| Crash-resume | A resumed fight restarts at the START of a wave: bugs and bosses are not saved, so a boss always comes back whole. Nothing of this part is saved | Safe; old saves untouched |
| AUTO | Nothing the autopilot reads or does is touched | True |
| The pick flow (Expedition deck, Horde, Boss Rush, daily, trials) | This part does not touch picks; all of them ran in the long check on the final code | 78 of 78 (see section 4) |

## 2. Who wins: my own runs (before / after)

Rook, the game's own kit for each stage, 12 fights a cell, my own save folders.
"Before" = this same code with the whole part switched off (`SIM_C2B=0`). "After" = the final code.
`BL_RUNS=12 BL_STAGES="5,10,20,30,40,50,60" BL_HEROES=rook BL_JOBS=2 bash tools/dev/combat_baseline.sh`

| Stage | By hand, before | By hand, after | AUTO, before | AUTO, after |
|---|---|---|---|---|
| 5 | 12 of 12 | 12 | 12 | 12 |
| 10 | 2 | 0 | 0 | 1 |
| 20 | 6 | 8 | 5 | 1 |
| 30 | 11 | 10 | 11 | 8 |
| 40 | 12 | 12 | 12 | 9 |
| 50 | 8 | 10 | 5 | 7 |
| 60 | 3 | 3 | 3 | 2 |
| All seven | 54 of 84 | 55 of 84 | 48 of 84 | 40 of 84 |

Fight length when won, by hand (s): before 129 / 288 / 344 / 279 / 296 / 350 / 340, after 124 / - / 343 / 284 /
291 / 367 / 380 (stage 10 had no win to time).

Put together with the builder's 24 fights a cell (36 a cell in all): by hand 175 of 252 before, 172 after;
AUTO 134 of 252 before, 133 after. That is no movement. My AUTO run came out 8 fights lower and the builder's 7
higher, which is the size of swing two runs of the same game show. The one cell I would watch is AUTO on stage 20
(12 of 36 before, 6 of 36 after across both sets): it may be chance, and it is in the safe direction (AUTO is not
safer than playing by hand anywhere), but it is worth one more look when stage 20 is tuned.

I also tried to prove "the new drawing cannot change a fight" by playing the same fights with the drawing on and
off. That test proved nothing: the simulator does not replay the same fight twice even with nothing changed
(two identical runs gave different fights), so I do not count it.

## 3. Frame cost: my own run

`tools/dev/perf_probe.gd`, stage 52, seed 1, 3,600 frames in a 480 x 960 window, the same fight both times
(17.8 bugs on screen on average in both), only this part's drawing switched (`SIM_C2B_SHOW=0` / on).
The PC was quieter than during the builder's run, so the times mean something this time.

| | Drawing off | Drawing on | Difference |
|---|---|---|---|
| Draw calls a frame, average | 503.1 | 510.7 | +7.6 (+1.5%) |
| Draw calls, busiest frame | 1,181 | 1,190 | +9 |
| Sparks alive, average / most | 124 / 435 | 138 / 483 | +13 / +48 |
| The whole fight script a frame, middle (ms) | 4.25 | 4.35 | +0.11 (+2.6%) |
| Drawing the field, middle / 95 in 100 (ms) | 2.05 / 2.93 | 2.09 / 2.89 | none |
| The light layer, middle / 95 in 100 (ms) | 0.36 / 0.66 | 0.40 / 0.72 | +0.04 / +0.06 |
| The rules, middle / 95 in 100 (ms) | 1.34 / 2.21 | 1.38 / 2.34 | inside the swing |

This matches the builder's +9 draw calls. Battery saver was not re-measured by me (the builder's figure: +4).

## 4. What I fixed

1. **The hush on the speed button.** The hush counted the game's sped-up seconds, so at x2 the sky dimmed for
   half a second while the music dipped for a whole one, and at x1.5 for two thirds. It now counts your own
   seconds. Drawing only. Smoke check added ("c2b review: at x2 speed half the hush is left after half a real
   second").
2. The picture tool (`tools/dev/c2b_shots.gd`) can now take another hero (`C2B_HERO=nyx`) and can skip the
   bosses (`C2B_STAGES=","`), so the death colours of other heroes can be looked at.

Checks on the final code: `tools/dev/smoke.gd` prints "SMOKE OK  (0 failures)"; `tools/dev/modes_check.gd`:
"MODES OK: 78 of 78 cases passed" (own save folder skybound_sim_rv_c2b_modes).

## 5. For Rudy and Luna to look at (nothing here is a fault in the code)

1. **Deaths made by a hero whose colour is red look like red rings.** Luna's death puff is ring-shaped. In Rook's cyan
   and in Blaze's yellow it reads as a soft puff. In Nyx's colour it comes out salmon-red, and a red ring is
   close to how danger looks (picture `nyx/deaths_hero.png`). They grow outward and are soft, and the plan
   dropped the idea of a reserved danger colour, so I did not change it. Options: lean less toward the hero's
   colour for red heroes, or ask Luna for a filled puff. Needs eyes on a phone.
2. **Pod sparks are faint.** In my picture taken a moment after three pods act, I can see a soft light on each
   pod but the six sparks hardly show against the base (picture `normal/pod_sparks.png`). They may be enough in
   motion; they may need to be bigger.
3. **Three postures hold a piece part-way toward a pose that also announces an attack**: the Smelter's furnace
   mouth held ajar (it gapes when it pours), the Wrecker's claw arm hanging lower (it reaches down to grab), and
   the plates / shields / ring held part-open on the Tempest, the Sentinel and the Refractor (they open fully
   when the core opens). The real pose still goes further than the held one, so the tell is still there, only
   smaller. Worth watching one fight against each to see that the attack still reads.
4. The builder's six yes / no questions in REVIEW-c2b.md section 7 still stand (boss entrance buzz, the ability's
   freeze, the notch at the bar's left end, card-pick buzz, white for the base's kills, no freeze on hits).
5. With the part switched off for a test (`SIM_C2B=0`) two small things stay on: the Radar's quieter pod and the
   Reactor's new flash. They change nothing in a fight; it only means "off" is not exactly the old game to the eye.

## 6. Pictures (captures_review/rv_c2b/, not in git)

Each picture is the whole PC screen; the game is the left third.
- `normal/boss10_hive_mother_*`, `boss25_smelter_*`, `boss45_tempest_*`, `boss60_prime_*`: before the mark (the
  notch on the bar), in the hush, under half, under a quarter.
- `normal/deaths_hero.png`, `deaths_drone.png`, `deaths_base.png`, `deaths_unknown.png`, `drone.png`,
  `pod_sparks.png` (Rook).
- `blaze/` and `nyx/`: the same deaths, drone and pods with Blaze and with Nyx.
- `still/` (Reduce motion) and `lite/` (Battery saver): stage 10's boss, deaths, drone, pods.
- `bl_before/`, `bl_after/`: my simulator logs and tables.

I looked at: the Hive Mother before / hush / under a quarter in normal mode, her hush and phase in Reduce motion, her last phase in Battery saver,
Rook's, Blaze's and Nyx's deaths, the pod sparks. In Reduce motion the sky does not dim and the claws are wide at
once, as promised. I did not open every one of the other pictures.

## 7. NOT checked

- A phone: frame rate, how the glow, hush and notch look on a small bright screen.
- Sound and the motor: the lower kill notes, the music dip and the buzz rules are written blind.
- Play by hand. Every picture is a set-up scene.
- A real fight driven through a phase at x1.5 / x2 with a tool watching the clock: I checked this by reading the
  code and by the unit checks, not by a played fight.
- A crash in the middle of a pick or of the safe-return window: those belong to the pick flow (part A, its own
  review); this part saves nothing and does not touch picks, and I did not re-run those cases by hand. They are
  in the long check.
- Battery saver frame cost (the builder's number only).
- The other 15 heroes' colours, other drones, phase pictures in Expedition / Horde / Boss Rush, two bosses on
  screen at once.
- Only Rook in the simulator.
