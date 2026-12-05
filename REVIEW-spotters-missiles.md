# Target circles and homing missiles (5 Dec 2026)

What Luna and I settled in SETTLED-2026-12-05.md section 3, with Rudy's two changes:
missiles do not blow up other bugs, and the edges of two circles may overlap.
All of it is in battle.gd, in the block "SPOTTERS AND HOMING MISSILES".

## What is new in a fight

**Target circles ("spotters")**
- Some of each family's shooters now drop a target circle where the hero is at that moment.
  The circle does not follow him.
- How it looks: a ring appears on the ground, and a second, wider ring closes in on it.
  When the two meet, the hit lands inside. A thin line flashes back to the bug that fired, for a moment.
- The hit is a normal shot (25 before the planet's scaling), never a harder one.
- Every family uses the same circle. Only the look and the colour change:
  - Hive: a green splat-ring
  - Scrap: a red crosshair
  - Magma: orange
  - Crystal: violet
  - Plasma: yellow
  - Sentinel: pink-red
  - The last four are a ring with six small notches.
- Each family has exactly one shooter (Spitter, Rivet Gun, Spitfire, Lancer, Arc Caster, Gunner). So a spotter is a
  share of that shooter, rolled when the bug is made, the same way the brains' "aim" habit works. This way every family
  gets circles with one rule, and no new enemy type is needed. A spotter's circle replaces its aimed shot at the hero.
  Its shot at the dome stays as it was.
- How it builds up across the game (all of these are settings in the code):

  | Planet | Most circles at once | Time to land | Share of shooters |
  |---|---|---|---|
  | 1 (from stage 8, last 3 waves only) | 1 | 1.2 s | 45% |
  | 2 | 1 | 1.1 s | 30% |
  | 3 | 2 | 1.0 s | 30% |
  | 4 | 2 | 0.95 s | 35% |
  | 5 | 3 | 0.9 s | 35% |
  | 6 and the endgame | 3 | 0.9 s | 40% |

- Fairness rules:
  - **No circle in a wave's first 2 seconds.** The spotter holds its aim until then.
  - **At most 3 at once, boss marks included.** While a boss mark is up, spotters hold fire. If 3 circles are
    already down, a boss waits a quarter of a second before putting her mark down.
  - **Never more than 5% of the hero's flight area covered.** Three circles cover 4.4%.
  - **The floor, checked in the smoke test with the real numbers:** start in the middle of a circle and react
    0.4 s late. Flying straight out at the slowest hero's autopilot speed (336 px/s), you are 40 px or more past the
    edge when it lands, on every planet.
  - If a spotter is not allowed to place a circle (too many down, or an early wave on planet 1), it fires its
    ordinary shot instead.

**The lesson**
- On planet 1, circles come only in the last 3 waves of a stage, from stage 8. They come one at a time, at the
  slowest speed, and with no words.

**Homing missiles (Scrap, from stage 14)**
- About a third of Rivet Guns carry a launcher. Their shot at the hero becomes one missile. Their shot at the dome is
  still the rivet burst.
- When a missile launches: a warm flash and sparks at the gun, and a lower "spit" sound.
- How it flies:
  - It turns slowly toward the hero: 1.5 radians a second, at 185 px/s. The hero slides at 336 to 525 px/s.
  - It has 2.4 s of fuel. Then it tumbles for about half a second and pops.
  - The pop hurts nothing: not the hero, and not a bug.
- It can be shot down. It pays like a small kill: one coin and 25 points.
- Its hit is one normal shot. At most 2 are in the air at once. A gun that would make a third fires its burst instead.
- It is drawn with Luna's own Scrap Dart pictures (enemies/scrap/dart_body + dart_flame), made small (32 px), with a
  faint warm glow so it shows against the dark sky. Code only scales it, turns it and tints it. No new art was drawn.

**"Remove animations"**
- The notches stop turning and the Hive splat stops wobbling. A tumbling missile keeps its last angle.
- The closing ring stays, because it is the warning itself.

**No new text on the fight screen.**

## The autopilot (AUTO)
- It treats a circle as a mark to leave before the hit lands. This is the same rule as a Spitter's lob, in a new
  helper, `_spot_threat`. balance_sim's test player reads the same helper.
- It treats a missile as a shot to slide away from, with a little extra room. A tumbling missile is ignored.
  Because the hero slides faster than a missile can turn, sliding hard breaks the lock.
- Smoke-test numbers, using the real autopilot:
  - A circle at the fastest speed (0.9 s), with no missed decisions: hit 0 times in 30.
  - The same circle as AUTO normally plays (it misses 45% of its decisions on purpose): hit 3 times in 30.
  - A missile fired at it, with no other threat around, as AUTO normally plays: hit 3 to 5 times in 20.
  - A missile with no missed decisions: hit 2 times in 20 or fewer.

## Before and after (tools/balance_sim.gd)
SIM_STAGES=8,12,15,25,40, SIM_RUNS=6, SIM_KIT=auto. "Before" = the code before this change. "After" = this
branch.

| Stage | AUTO before | AUTO after | By hand ("human") before | By hand after |
|---|---|---|---|---|
| 8 | 2/6 | 0/6 | 4/6 | 3/6 |
| 12 | 1/6 | 3/6 | 3/6 | 3/6 |
| 15 | 5/6 | 2/6 | 4/6 | 5/6 |
| 25 | 1/6 | 5/6 | 5/6 | 5/6 |
| 40 | 0/6 | 0/6 | 2/6 | 0/6 |
| **All** | **9/30** | **10/30** | **18/30** | **16/30** |

- AUTO's win rate held: 9 of 30 before, 10 of 30 after.
  - A second "after" run of AUTO, made while another simulation was writing the same save folder (so less
    trustworthy), gave 6 of 30.
- By hand: 18 of 30 before, 16 of 30 after.
- Six runs a stage is noisy, because the simulator does not repeat its dice between runs. Stage 8 shows this: AUTO
  never reaches the late waves there (its base falls by wave 5 to 8), so it never met a circle, and it still went
  from 2 wins to 0. That change is dice, not circles.
- **One thing that did move: the hero dying.**
  - AUTO's hero fell in 5 of the 30 "after" runs (stages 12 and 15), against 1 of 30 before.
  - By hand: 1 of 30 after, against 0 before.
  - Most losses are still the base falling in the waves, as before (AUTO: 20 before, 15 after).
- I did not tune anything down. The win rates held, and the hero dying more often comes from stages 12 to 15,
  where the Scrap planet also brings the Dart and the Rivet Gun. If the balance pass wants less, the settings are
  `SPOT_SHARE`, `SPOT_MAX`, `SPOT_T`, `MSL_SHARE` and `MSL_MAX`.

How often they came up in the "after" runs (from the "ways:" line):

| | Circles placed | Circles that hit | Missiles launched | Shot down | Ran dry and popped |
|---|---|---|---|---|---|
| AUTO, 30 runs | 228 | 17 (7%) | 48 (stage 15) | 38 | 7 |
| By hand, 30 runs | 280 | 7 (2.5%) | 85 (stage 15) | 70 | 12 |

- By hand, the lesson circles came on stage 8: 12 of them in 6 runs, none of which hit.
- Circles came on every stage from 12 on.
- Missiles came mostly on stage 15. A few came on stage 40 in the earlier run, from leftover Rivet Guns in the mix.


## Pictures I looked at
They are in the scratchpad folder spot_caps (tools/dev/styles_capture.gd with SC_WHICH=spots_two / spots_lesson /
spots_missile, staged by battle.gd `_dbg_spots`).
- `spots_two_f0006/f0012`: a red Scrap crosshair and a violet notched ring beside the hero, both closing.
  They read clearly against the dark ground, and the two skins are easy to tell apart.
- `spots_lesson_f0006`: the green Hive splat-ring around the hero on stage 8, closing.
- `spots_missile_f0016`: a Rivet Gun's launch flash.
- `spots_missile_f0048`: two missiles curving down toward the hero.
  - At first they were 24 px long and hard to see. I made them 32 px and gave them a faint warm glow.

## What I did not check
- Nothing was played on a phone or by hand, and no sound was listened to.
- Whether a circle under the hero reads well while the sky is busy with 40 or more bugs. The captures are staged,
  with an almost empty sky.
- Missiles in the endgame mix (past stage 60, Expeditions, Horde). They come with the Rivet Gun wherever it flies,
  using the same rules. I did not run a simulation for them.
- The shrink times, counts and shares are first values. Per the decision of 3-4 Dec, balance is left for the one
  big pass.
- Rudy's note about enemy shots coming from off screen is left for the whole-game debug pass, as he asked.

## Possible later
- Luna could paint a proper Scrap missile and a splat decal for the Hive's ring. Today the missile is a small copy of
  her Dart, and every ring is drawn in code.
