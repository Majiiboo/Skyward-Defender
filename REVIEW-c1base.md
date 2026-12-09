# REVIEW c1base: the base you can read, bosses you can dodge, a refresh you can trust

COMBAT-PLAN.md, Pass 1, the base / boss-timing / trust half (8 Dec 2026). Built on its own branch, not pushed.
Checked on the PC only: smoke (SMOKE OK), the long check of every mode (MODES OK: 78 of 78), a new check that
loses a real fight in every mode (LOSE MODES OK, below), pictures of every state (captures_review/c1base/, all
looked at). NOT checked: a phone, a thumb, and SOUND BY EAR (see the end).

## The fall in every mode's lose path (tools/dev/base_fall_modes.gd, new)

The long check (modes_check) only loses a fight in the Campaign, a Bounty, Horde and Boss Rush. So a new small
check starts a real fight in each mode the way the menus start it, plays six seconds, brings the base down through
the fight's own damage, and looks at what happens. All eleven cases pass:

| Mode | Card after the fall | The fall took |
|---|---|---|
| Campaign stage | BASE LOST | 1.27 s |
| Today's Mission | MISSION FAILED | 1.27 s |
| Boss Rush | RUSH OVER | 1.27 s |
| Horde | NEW BEST! (its first run) | 1.27 s |
| Weekly event | EVENT LOST | 1.27 s |
| Rank trial | TRIAL FAILED | 1.27 s |
| Element trial | TRIAL FAILED | 1.27 s |
| Bounty | BOUNTY FAILED | 1.27 s |
| Expedition | LIFE LOST (3 lives -> 2, taken once) | 1.27 s |
| Campaign, a tap during the fall | the card at once | skipped |
| Campaign, the HERO falls | HERO DOWN at once, no base fall | none |

In every case: the loss is decided in the frame the hull reaches 0, the card is built in that same frame and only
held back, the save file is byte-for-byte the same before and after the fall (nothing is paid, taken or written in
it), more damage thrown at the base and the hero during the fall does nothing, and the crash note is already
cleared (so closing the app in the middle of the fall leaves a finished, lost fight, not one to pick up).
The tap that skips was also checked in a real window (the headless engine hands no clicks to buttons).

## What changed, in plain words

**(a) You can read the hull now.** It was one thin orange line that never changed. It is now a thick band under the
shield's line, with a small tick on each side marking HALF (the 2-star rule is "keep the hull above half": the band's
ends pass the ticks at exactly 50%). Three states, never told by colour alone:
- whole to half: a solid pale-gold band;
- under half: orange, broken into long pieces;
- under a quarter: warning red, short pieces far apart, with a red glow.
The shield (cool outer line) and the hull (warm inner band) stay two separate things.

**(b) A hit on the base answers at the bottom of the screen.** A warm light pulses along the bottom edge and round
the dome at the moment of the hit, then fades (0.38 s). It is an event: under a steady rain of hits it pulses about
twice a second and goes dark in between, it never stays on as a frame. Hits on the hero still answer round the hero
with the red edge, as before. The phone buzzes for a base hit at most every 0.3 s (it buzzed for every single hit
before, a hum under a swarm). A slow nibble on the bare hull (a Hive picker) was silent and unseen: it now answers
at most every 1.6 s.

**(c) The base shows its wounds.**
- It breathes: the core's light swells slowly at rest (one breath in about five seconds).
- It goes dark in pieces: the four pods lose their light one by one as the hull falls (under 80%, 60%, 40%, 20%:
  the two outer pods first), each with its strut's running light and its little window on the dome's rim. A dark
  pod still lights up for the moment its building does something.
- Under half: cracks on the dome, a wisp of smoke from the first dark pod.
- Under a quarter: heavy cracks, the light behind the dome turns red and swells slowly (2.4 s a swell, a gentle
  light, not a flicker). With "Reduce motion" on it is a steady red light: picture hull_024_reduce_motion.png.

**(d) The base falls before BASE LOST.** When the hull reaches 0 the fight is decided in that same frame, exactly
as before: nothing more can be lost, the rewards, the save, the Expedition life and the crash note are all written
before anything is shown. Then, for 1.25 seconds, you SEE it: the dome shatters (the shield's own shards, in warm
light), a ring of light goes out from it, the pods pop and go dark one after the other, the red light dies, the
world drifts on in slow motion, the screen shakes. Then the card fades in. A tap anywhere skips straight to the
card. With "Reduce motion": no shake, no shards, no slow motion, only the lights going out. If the HERO falls
(HERO DOWN) or a run is ended from the pause menu, there is no base fall: the card comes at once, as before.

**(e) Boss warnings last their real time.** See the tables below.

**(f) The Core Pulse has three clear states, at the core only.**
- Charging: the dim gold arc fills, with a small bright bead at its head.
- READY: the ring's inside lit gold, a wide gold band and four gold pips round it. It needs no motion, so it shows
  the same on battery saver and with Reduce motion. It now has a sound of its own (two soft rising notes) and one
  tick of the phone, also on battery saver (the pop and the twinkle are still skipped there).
- Fired: the core flashes white as the wave leaves.
Everything is filled light that stands still or moves outward, so it cannot be taken for a closing danger ring.

**(g) The paid refresh asks first.** A free refresh is still one tap. A refresh that costs crystals turns the button
into a gold "confirm" state with the crystal picture and the price ("5 · tap to confirm"); only a tap on that spends.
It turns back by itself after 3 seconds. The ad refresh beside it is unchanged. Measured in the capture run: 500
crystals, tap Refresh -> still 500; wait -> still 500; tap, then confirm -> 495.

## Boss warnings: before and after (real seconds)

The mouth-glow warning was meant to last 0.6 s. It was counted on the boss's own sped-up attack clock, and on the
speed button on top. Now the wait between attacks still runs on the fast clock, but the warning itself is counted
in real seconds and the attack starts on the frame the warning ends. Measured by smoke on each planet boss:

| Stage | x1 before | x1 after | x1.5 before | x1.5 after | x2 before | x2 after |
|---|---|---|---|---|---|---|
| 10 | 0.30 | 0.60 | 0.20 | 0.60 | 0.15 | 0.60 |
| 20 | 0.23 | 0.60 | 0.15 | 0.60 | 0.12 | 0.60 |
| 30 | 0.23 | 0.60 | 0.15 | 0.60 | 0.12 | 0.60 |
| 40 | 0.23 | 0.60 | 0.15 | 0.60 | 0.12 | 0.60 |
| 50 | 0.20 | 0.60 | 0.13 | 0.60 | 0.10 | 0.60 |
| 60 | 0.26 | 0.60 | 0.17 | 0.60 | 0.13 | 0.60 |

At x1 a boss still attacks exactly as often as before (smoke measures the stage-30 boss: one attack every 1.04 s,
unchanged): the warning starts earlier, the attack is not later. (Changed in the review, see "Review" at the end: on
the speed button the warning now starts earlier too, so a boss attacks as often as before at x1.5; only at x2, where
some bosses' whole wait is shorter than the warning, an attack is held back.)

The other warnings named in the plan. At x1 they were already long enough; the speed button cut them; now they
keep their full length at any speed (decision 3: "warnings keep their full real time on the speed button"):

| Warning | x1 before | x1 after | x1.5 before | x1.5 after |
|---|---|---|---|---|
| Boss target mark (follows, then stands 0.3 s), planet 1 to 6 | 1.45 to 1.10 | same | 0.97 to 0.73 | 1.45 to 1.10 |
| Boss signature wind-up (crescent, spokes, pincer) | 0.70 | same | 0.47 | 0.70 |
| Sentinel beam wind-up | 0.90 | same | 0.60 | 0.90 |
| Queen's sweep wind-up | 0.45 | same | 0.30 | 0.45 |
| Stormheart's plasma balls growing | 0.90 | same | 0.60 | 0.90 |
| Spotter circle, planet 1 to 6 | 1.20 to 0.90 | same | 0.80 to 0.60 | 1.20 to 0.90 |
| Lob in the air over its shadow | 0.90 to 2.60 | same | 0.60 to 1.73 | 0.90 to 2.60 |
| Launcher's wind-up before a homing missile | 0.35 | 0.45 | 0.23 | 0.45 |

Nothing in these tables is under 0.45 s any more, at any stage or speed (smoke checks x2, the fastest).
The lead times depend on the stage only through the planet (stage 10 = planet 1 ... stage 60 = planet 6).

## Does this make the bosses easier? (reported, NOT retuned)

tools/balance_sim.gd, 6 runs a stage, the "human" test player, SIM_KIT=auto, Rook. "Before" = the same build with
the old clock switched back on (the new simulator dial SIM_WARN_REAL=0).

| Stage | Won before | Won after |
|---|---|---|
| 10 | 1 of 6 | 1 of 6 |
| 20 | 13 of 18 (3 of 6, then 10 of 12) | 11 of 18 (2 of 6, then 9 of 12) |
| 30 | 13 of 18 (6 of 6, then 7 of 12) | 9 of 18 (3 of 6, then 6 of 12) |

(Stages 20 and 30 were run a second time with 12 runs each, because the first 6 disagreed with themselves.)

What this says, honestly:
- The simulator shows NO easing. If anything the "after" column is a little lower, but the gap is inside the
  spread between two batches of the very same setting (stage 20 "before" gave 3 of 6 and then 10 of 12), so it is
  noise, not an effect. No boss was killed in any of these runs either way: the stage is won or lost on the base,
  as COMBAT-PLAN F5 says.
- The simulator CANNOT show the real effect. Its test player does not look at the mouth glow at all (it dodges
  shots and marks, not warnings), and at x1 the boss attacks exactly as often as before. A person, who does see
  the glow, now gets 0.6 s instead of 0.2-0.3 s. So real players should find the planet bosses' shots easier to
  dodge than these numbers say; only a play test by hand can measure it.
- The simulator plays at x1 only. The speed button was measured in the review with real fights (see "Review").
- The stage-10 result (1 of 6) is as hard as it was before this pass; it is not my change, and it is Pass 2's to
  look at (COMBAT-PLAN F8).

## What is waiting for Luna (three small pictures, slots built, code stand-ins in place)

- base/dome_crack_1.png: the DAMAGED dome (under 50% hull). Only the cracks, on the plain core's canvas: the same
  crop and size as base/core.png, see-through everywhere else.
- base/dome_crack_2.png: the CRITICAL dome (under 25%). The whole critical picture: it holds _1's cracks too (the
  game cross-fades from _1 to _2).
- base/smoke_wisp.png: one wisp of smoke, upright, its foot at the bottom middle of the picture, see-through
  around it (it is placed on top of the first dark pod and swayed a little).
Drop them into base/, run the import, and they replace the thin code cracks and the grey puffs. Nothing else to do.

## Decisions I took that Rudy may want to change

1. The hull's colour while whole is pale gold (it was orange): orange now means "under half".
2. Which pod goes dark at which hull share (80 / 60 / 40 / 20%, outer pods first). It is the same for every base.
3. The red critical GLOW is a stronger red than the flat warning-red token (a glow of the token itself read as pink);
   the hull band itself is exactly the token (UIKit.T_WARN).
4. While the base is critical and the hero's move is ready, the core's eye still shows the hero ring's glow in his
   colour (that is the CORE TAP's own sign); the red sits behind and round the dome.
5. Sounds: the base has its own sound group now ("base": shield hit, hull hit, shield break, low hull), apart from
   the hero's. The hull hit was re-voiced lower and heavier; new: a low-hull cue (two low falling notes, at most
   every 4 s and only on a hit), the base fall, the pulse-ready chime. All written blind: nobody has heard them.
6. The confirm button says "5 · tap to confirm" with the crystal picture.
7. The launcher's wind-up before a homing missile is 0.45 s at x1 too (it was 0.35 s): one floor for every speed.

## Not done in this pass (on purpose, or not mine)

- The other timed warnings still run on the game clock, so the speed button still shortens them: runner lanes
  (1.1 s), planet strikes (1.7 s), lightning bolts (0.9 s), the smart shooter's reticle (0.45 s -> 0.30 s at x1.5)
  and the ordinary spitter's ring (0.35 s -> 0.23 s at x1.5). The task named bosses, circles, missiles and lobs;
  these five want the same treatment (one line each, the helper is there: _c1b_wdt).
- The windows on the dome's rim: the four window GLOWS go out with the pods (cropped from Luna's light picture),
  but the small painted dots under them stay, they are part of her core picture.
- No building got a new "it acts" spark (that is Pass 2); the existing pod flash is what lights a pod.
- No retune of any boss.

## NOT checked by anyone

- A PHONE: the hull band's thickness and the notch under a thumb, the edge pulse in daylight, the buzz (strength,
  the 0.3 s limit, the system tick through our own Android plugin, which has still never run on a phone), frame
  rate in the fall.
- SOUND BY EAR: every new or re-voiced sound (hull hit, low-hull cue, base fall, pulse ready) and whether the base's
  voice is really told from the hero's.
- The other 17 heroes (every picture and number used Rook) and bases with a whole theme fielded (the dressed
  cores wear the same cracks; not looked at).
- The fall in every mode BY EYE: modes_check plays a lost fight in every mode to its card, but nobody watched the
  fall itself outside a Campaign stage.

## For whoever merges

- battle.gd: one marked line ("c1base") in each of _process (two), _hurt_base (three), _end_run, _update_pulse,
  _draw_pulse, _draw_core_rings, _draw_core_base, _boss_attack (the clock), _boss_sig, _spots_step, _spot_threat,
  _lob_step, the lob lead-time for the autopilot, the shooter's fire clock in _update_enemies, the refresh button in
  _open_cards; everything else is the block "==== C1BASE ====" at the end of the file.
- backdrop.gd: "THE HULL ARC" and "THE BASE'S WOUNDS"; the fight hands the wounds in the static Backdrop.wound and
  empties it after drawing, so the fight's draw_core_base call text is unchanged.
- sfx.gd: role "base"; sounds hull (re-voiced), base_low, base_fall, pulse_ready.
- tools/dev/smoke.gd: the block "==== C1BASE ====" and its call; one older spotter check got one line
  (boss.atk_w = true) because the attack clock changed.
- New file tools/dev/base_fall_modes.gd (the lose-path check above; headless, --fixed-fps 30, its own save folder).
- New simulator dial: SIM_WARN_REAL=0 (boss warnings on the old clock). New capture hooks: _dbg_hull|share, _dbg_fall.
- Captures: captures_review/c1base/ (hull/, fall/, pulse/, refresh/; driver c1_drive.gd, run.sh).

## Review (9 Dec, a second pair of eyes before merging)

Everything above was checked again from scratch: the code read line by line, every state played and pictured anew
(captures_review/rv_c1base/, every picture looked at), and the warnings timed in REAL fights (a new probe that plays
a boss fight through the game's own loop and times what is on screen), not only in the small test the builder wrote.
Most of it held. Seven things were wrong or weak; all seven are fixed on this branch (review-c1base).

### What was wrong, and what I did

1. **On x1.5 and x2 the bosses quietly attacked far less often.** The builder wrote "each attack comes about 0.2 s
   later on the speed button". Measured in a real stage-30 fight it was much more: that small delay pushed every
   second attack behind the boss's next brood, so she attacked 11 times in 40 s at x1.5 where she used to attack 16.
   The speed button had become an easy mode nobody asked for. Fixed: on the speed button the warning now starts
   EARLIER (as it already did at x1), so the attack lands when it always did. Measured after the fix, attacks in the
   same time, before this pass -> now: x1 the same at all six bosses; x1.5 the same at all six (stage 30: 16 -> 16);
   x2 the same at stages 10, 20 and 60, fewer at 40 (11 -> 10), 50 (13 -> 11) and 30 (19 -> 14 in 40 s).
   The x2 loss is the approved rule at work: at x2 those bosses' whole wait between two attacks is shorter than 0.6 s,
   so the attack must wait for its warning. x2 is the store pack's speed; x1 and x1.5 are untouched.
2. **A boss that started hatching in the middle of her warning left the glow hanging.** The warning is now 0.6 s of
   a 1 s cycle (it was 0.2 s), so she is often caught mid-warning: in one stage-20 fight two warnings in nine hung
   half-charged for three seconds and then fired a blink after she was done. Fixed: an interrupted warning is taken
   back, and it comes back whole for the last 0.6 s of her hatching, so it still ends exactly on the attack. (The
   same when she is frozen.) After the fix, every mouth attack in every probe had 0.58-0.70 s of glow before it.
3. **Her target mark was being held back for a glow nobody sees.** Before a mark ("aim" / "base") no mouth glow is
   drawn: the mark is its own warning (1.1-1.45 s, already real time). The new 0.6 s wait was applied to it anyway
   and only slowed her down. Fixed: a mark goes up on the old clock, at the old pace.
4. **A booster's aura cut the launcher's wind-up back under the floor.** A launcher beside a booster "spits sooner":
   its 0.45 s wind-up before a homing missile became 0.27 s at x1 and 0.20 s at x2. Fixed: the aura still brings the
   wind-up's START forward, but never runs inside it. Measured in a real fight with a boosted launcher: 0.47 s at x1,
   x1.5 and x2.
5. **On a themed base no pod ever looked dark.** With a whole theme fielded (Fortress and the others) every pod has
   a bright rim in the theme's colour; evolved buildings and base cards have rings too. Those kept burning at full
   light on a pod that was meant to be out, also through the whole base fall. The builder had only looked at a plain
   base. Fixed: the rims go out with the pod. Pictures: theme/hull_024_b.png, theme_fall/fx_05.png.
6. **A fast double tap on the paid Refresh spent the crystals.** The confirm button appears exactly where Refresh
   stood, so the second tap of a double tap WAS the confirm: the very accident the confirm is there to stop. Fixed:
   the confirm state takes a tap only 0.35 s after it appears. Tested: tap-tap at once = 500 crystals still 500; a
   deliberate second tap = 495.
7. **The base-hit pulse washed the whole base out.** At its peak the warm light lay over the dome, the pods and the
   hull band like a sepia filter, in the very moment the player looks down to read them. Fixed: the light hugs the
   bottom edge (thin over the installation, hot only in the last strip under it) and the dome's outline still
   lights. Picture: storm/storm_a.png.

Also made cheaper: the hull band's pieces are cut once per hull step and kept, not rebuilt every frame; the critical
band is drawn once over its glow, not twice; on battery saver the glow and the lit spine are left out (the state is
still told by colour AND the broken band).

### What I checked and found right

- **(a) Hull band**: 100 / 49 / 24 / 8% all read at a glance, with and without the shield up; the band's ends meet
  the two ticks at half; the three states differ in shape as well as colour.
- **(b) Base hit**: under a hit every single frame the edge still goes dark between pulses (2 pulses and 3-4 buzzes
  in about a second). Hero hits still answer round the hero.
- **(c) Wounds**: pods out one by one, cracks, smoke, the slow red light; with Reduce motion on, the critical base is
  a steady red light with cracks, dark pods and smoke: unmistakable standing still. Luna's three pictures are not
  there yet and the code stand-ins draw with no error; the game looks for each file once, not every frame.
- **(d) The fall**: watched as frame strips in three ways: normal, Reduce motion (no shake, shards or slow motion,
  only the lights going out), battery saver. A tap skips it. All eleven lose paths pass again after my changes
  (Campaign, Today's Mission, Boss Rush, Horde, event, rank trial, element trial, Bounty, Expedition, the skip, the
  hero falling: the save is identical before and after the fall in each).
- **(e) Warnings in real fights** (my probe, 30-40 s each, stages 10 to 60, x1 / x1.5 / x2):

  | Warning | Before this pass (x1 / x1.5 / x2) | Now (x1, x1.5 and x2 alike) |
  |---|---|---|
  | Boss mouth glow, stage 10 | 0.30 / 0.20 / 0.15 s | 0.58-0.67 s |
  | stage 20 | 0.23 / 0.15 / 0.10-0.13 | 0.60-0.70 |
  | stage 30 | 0.23 / 0.15 / 0.12-0.17 | 0.58-0.65 |
  | stage 40 | 0.23 / 0.15 / 0.10-0.12 (one hung 3.2 s) | 0.58-0.63 |
  | stage 50 | 0.20 / 0.13 / 0.10 | 0.60-0.65 |
  | stage 60 | 0.27 / 0.15-0.17 / 0.13-0.18 | 0.58-0.65 |
  | Boss mark (follows, then stands) | 1.10-1.53 at every speed | 1.10-1.52 at every speed |
  | Spotter circle (stage 45) | 0.90 at x1, less on the button | 0.90-1.30 at every speed |
  | Lob that lands (stage 45) | 0.90-2.6 at x1, less on the button | 0.90-3.0 at every speed |
  | Launcher wind-up, also boosted | 0.35 at x1 (0.23 boosted) | 0.45-0.50 at every speed |

  (0.58 is 0.60 seen one frame late by the probe. A lob shot down on the way is not counted.)
- **(f) Core Pulse**: charging, READY and fired are three different pictures; READY is the same on battery saver.
- **(g) Refresh**: free = one tap, paid = gold confirm with the crystal and the price, turns back after 3 s.
- **A crash and resume in the middle of a fight** with the hull at 20%: the fight comes back with the base already
  showing its wounds (nothing new is saved; old saves need nothing).
- **Another hero and a themed base at x1.5** (Blaze, Fortress): pictured, fine after fix 5.
- **No new text on the fight screen.** The only new words are on the pick screen's confirm button.
- **Nothing from later passes** was built.
- **Frame cost** (the script's share, on this PC, timed inside the fight's own draw): the base and its hull band
  cost about 0.3 ms a frame whole and about 1.1 ms critical with a hit pulse on, before my trims; a 50-bug fight
  frame was 20-35 ms in the same capture run. So the critical state adds a few percent, only while critical. Not
  measured on a phone.

- **Boss win rates again, on the reviewed code** (tools/balance_sim.gd, 6 runs each, "human" test player, kit of
  today, Rook, x1): stage 10: 0 of 6; stage 20: 3 of 6; stage 30: 6 of 6. The builder's numbers were 1 of 6, 11 of
  18 and 9 of 18 after (1 of 6, 13 of 18, 13 of 18 before). All of it sits inside the spread of six runs: the
  simulator still shows no easing and no hardening from this pass, and, as the builder says, its test player does
  not read the mouth glow, so it cannot show what a person gains. Nothing retuned.
- **Final checks on this branch**: SMOKE OK (0 failures); MODES OK: 78 of 78; LOSE MODES OK: 11 of 11.

### Still open (not fixed here, for Rudy or a later pass)

- At x2 the stage 30, 40 and 50 bosses attack less often than before (see 1). To get that back the warning would
  have to be shorter than 0.6 s at x2, which the approved plan says no to.
- When the base and the hero fall in the very same frame the card says HERO DOWN and the base fall still plays.
  Both are true; I left it.
- The five other timed warnings the builder listed (runner lanes, planet strikes, lightning, the smart shooter's
  reticle, the ordinary spitter's ring) are still shortened by the speed button. Not in this task.
- The base-hit buzz uses the phone's "heavy" tick up to three times a second. Whether that is pleasant can only be
  felt on a phone.
- My boss probe used Rook on AUTO with the base kept alive; it times warnings, it says nothing about difficulty.

### NOT checked (same as above, still true)

A phone in the hand; any sound by ear; the haptics; the frame rate on a phone.
