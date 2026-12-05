# Set-pieces: the hush, then the burst (2026-12-05)

What Luna and Claude settled (SETTLED-2026-12-05.md, "Set-pieces"; RESEARCH-ROSTER-SKINS-ENEMIES.md idea 7) is now in
the game: one big moment on campaign planets 1, 3 and 6, once each, late in one stage. No new text on the fight
screen, no harder hits (every hit is one normal shot), no new art except one meteor cut from Luna's painting.
Code: the SET-PIECES block at the end of battle.gd. Smoke: `_check_set_pieces` in tools/dev/smoke.gd.

## Where and when
- **Stage 9** (Hive, the stage before the Hive Mother): wave 9 of 11.
- **Stage 29** (Magma, the stage before the Caldera Queen): wave 14 of 16.
- **Stage 59** (Sentinel, the stage before the Prime): wave 14 of 16.
- In numbers: `SP_STAGE` and `SP_WAVES_LEFT` (the wave that leaves 3 to play, counting itself). All three stages are
  odd, so no young boss turns up in them.
- **Campaign only, Standard or Elite, with or without Heat.** Never in an Expedition, Horde, Boss Rush, a rank or
  element trial, Today's Mission, a weekly event, a bounty or the Try window (`_sp_kind`). Once a fight: replaying the
  stage brings it again, but never twice in one fight.
- While a set-piece runs: the wave cannot end and the wave timer cannot push the next wave in; no spotter puts a
  target circle down; the planet's hazard waits; no runner lane is planned for that wave.

## The hush (the same every time)
- The sky dims to 60% dark (the base, the bugs and the hero stay lit: the dim is drawn over the sky only).
- A low hum, about three seconds (a new sound, `sp_hum` in sfx.gd: a 98 Hz hum with overtones so a phone speaker
  carries it, and the music dips under it). **Nobody has heard it yet.**
- Three seconds with no new bug from the wave. Bugs already in the sky carry on.

## Hive, planet 1: the swarm ring
- **During the hush:** the ring's path shows as faint green dots round him, and a soft lighter arc drifts down it
  from above to where the gap will be: straight out to his left or right, at his height.
- **The burst:** 26 Scouts (60% of a Scout's health) form a ring round him, just past the screen's sides, and close in
  at 40 px a second (about 7 seconds). They fly straight toward the middle, so the gap **holds still**. Every Scout
  shot down leaves its own hole. Below his height the ring is pressed flat so it stays over the shield and never dives
  into the base; its lowest Scouts still reach his lowest line, so he cannot slip under it.
- One that touches him bursts on him: one normal shot. The ring closes right in (to 12 px), so whoever is still
  inside is caught. Then it breaks and the Scouts left fly up and away off the top of the sky (they can still be shot
  on the way). They do NOT drop onto the base: in the first version they became ordinary Scouts just over the shield,
  20-odd crashed at once, and the test player lost the base in the next wave in 3 runs of 6. The wave's own bugs wait
  until the ring has broken.
- **Fair (smoke-checked with the real numbers):** a hero on the far side of the screen, reacting 0.4 s late, flying
  at the slowest hero's autopilot speed (336 px/s), is out through the gap 2.7 s after the ring forms with 43 px to
  spare, unhurt, on both sides. One who stays in the middle is caught: one normal shot.

## Magma, planet 3: the meteor lane
- Four waves of meteors, 3.4 s apart: one lane first, then two lanes a wave crossing from opposite sides (an X).
  The first lane of a wave is aimed through him; the second passes 170 px or more away from it at his height.
- **The warning is the target-circle language:** the lane is a row of circles (one every 76 px). Each circle sits
  faint, then closes in planet 3's circle time (1.0 s, the spotters' `SPOT_T`) exactly as the meteor reaches it.
- A meteor has a Crust Back's health. Shot down, its two Cinder Flies (drawn riding on the rock) tumble off as
  ordinary bugs. Not shot down, it breaks on the shield (one crash's damage) and the riders hop up off it.
- On him: one normal shot, once a meteor.
- While the meteors fall the wave's bugs come half as often.
- **The picture:** cut from Luna's Ember Crossing painting (art_src/planets/exp_2_extra.png, the middle meteor) by
  the new tools/cut_meteor.gd into fx/meteor.png. Her third meteor reached into its box: only a band round this
  meteor's own line is kept. **At fight size it reads well** (a dark rock with its fire trailing; captures
  magma_lane.png, magma_cross.png): no new painting needed. The riders are drawn at 62% size on the rock and read as
  two small dark bugs: fine, but Luna might prefer a look.

## Sentinel, planet 6: the firing line
- The lights cut harder (78% dark, easing to about 60% while the line fires).
- Four Gunners (the Sentinel's own pictures, 5 times a Gunner's health) slide in under the top bar. Each is
  **shielded until it has fired its first beam** (a thin ring of light round it; bolts pass through, as through a
  boss still arriving), so the line always happens: without it a stage-59 kit shot all four down before most had
  fired once (1 beam of 12 a run, measured).
- Each shows a **thin lock-on line** for 1.1 s (it glows, and flickers just before it turns solid), then a solid beam
  (Luna's Sentinel beam, tinted red and thinner) sweeps slowly 0.2 radians either side of straight down (about 110 px
  either side at his height) over 2.6 s. Turrets 1 and 3 fire together, then 2 and 4 half a turn later; each sweep
  goes the other way from the one before. Three beams each, then they lift away. Shooting a Gunner down (after its
  first beam) ends its part; a strong stage-59 kit now sees 4 to 6 beams of the 12.
- A beam's pass hits him once: one normal shot. **No beam ever turns solid without its whole thin line first**
  (counted in the fight: `sp_beams_told` always equals `sp_beams`).
- While the line fires the wave's bugs come 2.5 times further apart.
- Smoke: at every frame of the whole firing line there is room for him at his height.

## The autopilot and the test player
They read all of it the way they read the target circles (`_sp_threat`, used by the autopilot and by balance_sim's
human player): the ring's Scouts where they will be, a lane's circle at the step it closes, a beam where it will be.
For the ring they also head for the gap's side from the last 1.5 s of the hush, as a player who has read the drifting
arc (`_sp_goal_x`), and come up to the ring's middle height if he flies very low (`_sp_goal_y`).

## Simulator (tools/balance_sim.gd, SIM_RUNS 6, SIM_KIT auto; "before" = SIM_SP=0)
Wins out of 6. "auto" = the in-game autopilot, "human" = the test player in MANUAL. The kit is the auto kit of that
stage; "+4" = a player 4 stages further on; stage 59 needed a much stronger kit (+12 and 3 times the wealth) even to
reach wave 14: with the plain kit or +8 every run lost the base by wave 6, set-piece or not (KNOWN OPEN 1).

| Stage | Kit | Pilot | Before | After |
|---|---|---|---|---|
| 9 (ring) | auto | auto | 1/6 | 1/6 |
| 9 (ring) | auto | human | 5/6 | 5/6 |
| 9 (ring) | +4 | auto | 1/6 | 4/6 |
| 9 (ring) | +4 | human | 5/6 | 5/6 |
| 29 (meteors) | auto | auto | 2/6 | 3/6 |
| 29 (meteors) | auto | human | 2/6 | 4/6 |
| 29 (meteors) | +4 | auto | 4/6 | 3/6 |
| 29 (meteors) | +4 | human | 5/6 | 5/6 |
| 59 (firing line) | auto | both | 0/6 | 0/6 |
| 59 (firing line) | +12, wealth 3 | auto | 6/6 | 5/6 |
| 59 (firing line) | +12, wealth 3 | human | 5/6 | 5/6 |

What the numbers say:
- **Not one run was lost in, or because of, a set-piece wave** (final code). Every loss above came in waves 4 to 8,
  before the set-piece (the stage itself is too hard for that kit: KNOWN OPEN 1), or at the last wave of stage 9
  (one human run, base). The differences between Before and After are the noise of 6 runs where most losses happen
  before the set-piece is reached.
- **AUTO did not drop.** The autopilot came through every set-piece it reached.
- What they cost, over every simulated run that reached one: the ring touched the hero once in 34 runs; no meteor
  hit anybody in 15 runs (105 meteors: 98 shot down, 7 broke on the shield); beams hit 0 or 1 time a run (12 runs).
- So for a bot that reads every warning perfectly they are easy. That is about right for planet 1 (a lesson), maybe
  light for 3 and 6. **For Rudy, after playing:** to make them bite, the dials are RING_V (faster close), MET_HP and
  MET_WAVES (more meteors land), LINE_ARC / LINE_SWEEP (wider, faster beams), all at the top of the block. More on
  screen, never harder hits.
- Side effect: the hush and the ring pause the wave's spawns for about 10 s on stage 9; the ring's Scouts give XP.
  That is why "+4 auto" won more with it (4/6 vs 1/6): the base gets a breather.

## Captures (480 x 960, captures_review/set_pieces/, made by tools/dev/styles_capture.gd SC_WHICH=sp_hive / sp_magma / sp_sentinel)
hive_hush, hive_ring, hive_ring_late, hive_closed, magma_hush, magma_lane, magma_cross, sentinel_hush,
sentinel_shielded, sentinel_lock, sentinel_beams. Looked at and fixed: the Gunners first sat under the top bar (moved down to 140 px); the lock-on line
was too faint on the dark sky (now a glow round it and a flicker before it fires); the ring's path and gap arc were
too faint (brighter); the ring's lowest Scouts first sat over the base's pods (now they stop at his lowest line).

## Not checked
- On a phone: the dim, the beams' red against the Sentinel sky, touch timing of the ring.
- The hum by ear (synthesised, never heard).
- A full playthrough by hand to these stages.
- The long modes check (tools/dev/modes_check.gd) was not run.
- Frozen or slowed bugs: a ring Scout, a meteor and a Gunner keep to their set path (they ignore freeze and slow).
- Planets 2, 4 and 5 have no set-piece yet (the plan: they follow in the first seasons).

## Review (2026-12-05, a second pass over the build)
Checked and sound: each set-piece comes once, on its stage and wave only, never in an Expedition, Horde, Boss Rush,
a trial, the daily, an event, a bounty or the Try window (the Home's background fight is a Try window too); the hush
always ends after 3 s and holds the wave's spawns; every beam shows its whole lock-on line first; every hit is a
normal shot's size; no new text on the fight screen; the smoke was only added to. Three things fixed:
- **A meteor could break "on the shield" off the screen and still hurt the base.** The aimed lane carries on past
  him to the shield, and from a hero near a side and high up it ran off the edge (to x 600 from a hero at 440, 400),
  unseen, then hurt the base out there. A lane that would leave the field is now drawn steeper, so every lane ends on
  the shield inside the screen and still goes through him. New smoke check over a grid of his positions.
- **Evasive (a hero chip) did almost nothing against a ring Scout or a meteor.** They touch him for several frames
  and each frame rolled the chip again, so a miss was soon a hit. Now one roll a Scout / a meteor, as an escort's
  dive already did (a beam's pass was already one roll). New smoke check.
- **Speed: the autopilot's reading of the ring.** It walked every bug on the field for every spot it weighs (22
  spots x 15 steps x every bug): 6.7 ms of a 9.2 ms decision on the PC, every quarter second while he is in danger,
  likely 25 ms or more on a phone. The ring's Scouts and the Gunners are now kept in their own short lists: 2.8 ms of
  5.6 ms. New smoke check that the reading still matches each Scout's real place.

Noted, not changed: a hero flying at the very bottom of his reach (40 px over the base) is below the ring's lowest
line as it forms and is never caught (an easy way out, not an unfair one); a meteor carries no speed for the
auto-aim's lead (98 of 105 were shot down in the sims anyway).
