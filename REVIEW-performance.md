# Performance review: the fight on a phone (2026-11-30)

Branch `worktree-agent-aa3f2e7c3db2a24a8`. Nothing here was run on a phone. Everything was measured on
this PC with a new tool and reasoned from there. The PC was busy with other builders while I measured,
so I quote the MIDDLE frame of each run, not the average, and the same seeded fight every time.

## The short version

- The fight asked the phone for about **745 separate drawing jobs a frame** (up to 1,262). It now asks for
  about **353**. That number, not the amount of art, is what a phone's graphics driver pays for.
- The fight's own script work for one frame went from **8.6 ms to 3.6 ms** on this PC (a whole frame from
  14.8 ms to 6.6 ms). A mid-range phone is roughly 3 to 4 times slower than this PC at this kind of work,
  so before the change a crowded late fight could not fit in the 16.7 ms a frame has at 60 a second;
  now it should, with room.
- AUTO had a hidden stall: whenever a shot or a bug came near, one decision of the autopilot took
  **about 15 ms on this PC** (several frames on a phone), up to four times a second. Same decisions now,
  about twenty times cheaper.
- The picture and the rules are the same. The seeded test fight ends on the same score (38,530) with the
  same number of bugs, shots and effects on screen before and after, and the before / after pictures
  match.

## The measuring tools (new, in tools/dev/)

- `perf_probe.gd`: plays the real fight at stage 55 on AUTO with every evolution taken, a weak kit so the
  sky stays full (about 21 bugs on average, 50 at most), the same seeded fight every run. Prints the
  cost of a frame split by function, what is on screen, and with a window the draw calls and memory.
  How to run it is at the top of the file.
- `draw_census.gd` + `draw_census.sh`: counts WHO draws WHAT (which function makes how many circles,
  pictures, lines) and estimates the draw calls each function starts. It rewrites the fight's scripts in
  the working copy; undo with git afterwards (the command is in the file). Never commit the rewrite.

## Before and after (stage 55, window 480 x 1040, 1,800 measured frames, milliseconds)

| | before | after |
|---|---|---|
| The rules (`_process`), middle frame | 1.50 | 1.06 |
| Drawing the field (`_draw`), middle frame | 5.95 | 1.70 |
| Light layer (`_draw_fx`) | 0.23 | 0.24 |
| Top bar (`_draw_hud`) | 0.92 | 0.60 |
| **The fight's script, all told** | **8.60** | **3.61** |
| **One whole frame on this PC** | **14.76** | **6.62** |
| Frames a second this PC can do | 68 | 151 |
| Draw calls a frame, average / most | 745 / 1,262 | 353 / 553 |
| Triangles a frame, average / most | 28,997 / 46,250 | 7,692 / 11,793 |
| Texture memory in the fight | 85.4 MB | 78.7 MB |
| The autopilot's worst single decision | 15 to 17 ms | under 1 ms |

A control run on the final build with only the circle change switched back off (`PROBE_OLD_SHAPES=1`)
gave 8.16 ms script, 13.9 ms a frame, 665 draw calls: so the circles are most of the gain, and the gain
is real and not the PC being quieter.

On screen during the measurement (identical before and after): bugs 20.5 average / 50 most, hero shots
12.6 / 27, effects 41 / 145, sparks 80 / 288, floating numbers 25 / 74, death shards 16.5 / 59.

## The simulator, before and after (human player, auto kit, 3 runs each, unseeded so it varies)

| stage | | won | time | shield lowest (avg) | hero health lowest (avg) |
|---|---|---|---|---|---|
| 20 | before | 2 / 3 | 254 s | 29% | 58% |
| 20 | after | 3 / 3 | 258 s | 15% | 78% |
| 45 | before | 3 / 3 | 187 s | 77% | 89% |
| 45 | after | 3 / 3 | 181 s | 79% | 87% |

Same range. The stronger proof is the seeded probe fight, which plays out identically, and a check of the
new autopilot sum against the old one: 36,000 comparisons over a 100-second fight, none differ.

## What was changed, one line each

The fight's drawing:
1. **Soft lights are one picture, not fourteen circles.** `Backdrop.soft_glow` drew fourteen circles for
   every hunter, wingman and guard light, every frame (183 circles a frame in the test). Each circle is
   its own draw call and its own little buffer made and thrown away. It is now the same stack painted
   once into a small picture and drawn as one quad.
2. **Small circles are batched dots.** New `Backdrop.dot`. Used for sparks (80 a frame), the sky's stars
   (47), card pips, enemy shots, auras, the pulse and ability buttons and more: 47 lines in `battle.gd`,
   all of `enemy_rig.gd`, `backdrop.gd`, the Home wallpaper and the menu sky.
3. **Effects on the light layer are drawn grouped by picture** (light adds up the same in any order):
   about 45 draw calls became about 10.
4. **The card row on the top bar is drawn in three sweeps** (boxes and edges, pips, pictures): about 50
   draw calls became about 15. The 1 px edge is four thin boxes now; same pixels.
5. **Gem glitter is drawn after all the gems**, not between them: about 20 fewer draw calls.
6. **The top bar's shade** is a batched shape.
7. The sky's eight floaters are looked up once, not by building their file names eight times a frame.

The fight's rules (same answers, less work):
8. **AUTO's threat check** (`_ai_threat`): lists the shots and bugs once a decision and skips the ones too
   far to matter. This was the 15 ms stall.
9. **Shots against bugs**: "is it anywhere near?" is asked first, before the dearer questions.
10. A bug's lean was worked out twice a frame; once now.
11. AUTO's aim made a throwaway record for every bug every frame; only for a nearer one now.
12. "Is this a boss?" (asked many times a bug a frame) remembers its answer (`stage_data.gd`).
13. A machine piece's picture is found by name directly (`enemy_rig.gd`).

Memory and loading:
14. The fight no longer loads pictures it never draws: ten old flat bug pictures, three turret socket
    lids, six turret-era effects, four old hive pictures (about 7 MB of texture memory, and a shorter
    load).

Menus and idle:
15. **Home read the whole save file twice every 2 seconds** for as long as it was on screen. It now only
    looks at the file's size and time and reads when something wrote it (`hub.gd`, `_on_power_tick`).
    The power counter and the red dots still move with the clock.
16. The menu sky is drawn again every second frame in Balanced (it moves a fraction of a pixel a frame);
    Full throttle keeps every frame, Battery saver keeps its one in six.
17. A card pick left open now rests at 30 frames a second after 4 seconds without a touch, like the pause
    menu already did (`perf_idle.gd`).

## Performance modes: do they really do less?

Yes, checked in the code:
- **Battery saver**: 30 frames a second everywhere, the engine sleeps between frames, half the death
  shards, half the live effects (90, not 180), the flat bottom bar with no blur copy, the menu sky drawn
  one frame in six, no button sheen or page animations.
- **Balanced** (the default): 60 a second, and 30 after 4 seconds without a touch outside a running fight.
- **Full throttle**: no cap. On a 120 Hz phone this doubles the work of Balanced for the whole fight.
  If the phone runs hot, check first that this is not switched on.
- One gap, not changed: the mode is applied when Home opens. That covers every normal start.

## What a phone test should confirm

1. Settings > frame counter on, Balanced, a late stage on AUTO with a full sky: it should hold 60 and
   no longer hitch when shots come near the hero.
2. The same fight for ten minutes: is the phone cooler than before? If it is still hot at a steady 60,
   the cost left is the screen's pixels (see recommendation 1), not the script.
3. Look closely at: sparks, the gold light under hunters and wingmen, card pips, the gems' glitter, the
   top bar's shade, the stars. They should look as before; edges of dots are a touch smoother.
4. Home left alone for a minute: the power counter still counts, red dots still appear.
5. Battery saver: does 30 a second feel acceptable in a fight? It is the surest way to halve the heat.

## Recommendations not applied (in order of what I expect them to save)

1. **The phone draws at its full native resolution** (about 2.6 million pixels at 1080 x 2400), with four
   to five see-through full-screen layers in the sky alone. I cannot measure this on a PC. If the phone
   is still hot after this pass, the next step is drawing the fight at a lower resolution in Battery
   saver (the game's 2D "viewport" stretch, or a scale of about 0.75). It makes the picture a little
   softer, so it is Rudy's call, and it needs a phone to judge.
2. **About 350 draw calls remain**, nearly all because every piece of a bug, of the hero and of the base
   is its own picture file, and pictures from different files cannot share a draw call. Packing each
   enemy family's pieces (and the hero's) into one sheet at import time would remove roughly 100 to 150
   more. Godot can do this in the import settings without touching the artist's files, but it changes
   several hundred import settings and the code that recolours pictures reads them, so it needs its own
   careful pass and a phone test.
3. **No picture has mipmaps** (small pre-shrunk copies), and all are stored uncompressed in memory. The
   project's default filter expects mipmaps. Turning them on for pictures drawn much smaller than they
   are painted (hero turn frames 700 x 640, shown at about a third; bug bodies) makes them cheaper to
   draw and less shimmery for a third more memory. Lossy texture compression would cut memory by four
   or more but can smear painted art: not without Luna and Rudy looking at it.
4. **The top bar is rebuilt every frame**, though most of it changes a few times a minute. Splitting it
   into a still layer and a moving one would save about 0.4 ms and about 25 draw calls. It touches a lot
   of shared code, so I left it.
5. The rest of the circles in `battle.gd` (about 40 lines: boss attacks, Specialty weapons, the second
   six heroes' effects) still use the slow circle. `Backdrop.dot(layer, centre, radius, colour)` is a
   drop-in swap; I left them to keep my edits to the shared file small. Same for the rings of a burst
   (`draw_arc`, 6 to 8 a frame) and the status crystals on a frozen bug.
6. Hunters: the gold light and the hunter picture alternate, a draw call each. Drawing all the lights,
   then all the hunters, would save about 10 when Hunter Swarm is taken.
7. `tools/balance_sim.gd`: its first run of a sweep may be stepped twice a frame (the fight's own
   `_process` is still on until its `_ready` has run). The probe waits for `_ready`; the simulator
   could do the same. I did not touch it.
8. While a fight is paused or a pick is open, the field is still redrawn every frame though nothing
   moves. It now rests at 30; drawing it once and holding would be better still.

## The biggest pictures in the game (by area; all uncompressed, none with mipmaps)

| picture | size | where |
|---|---|---|
| boot_splash.png | 1024 x 1024 | start-up only |
| backdrops/hive_a.webp | 720 x 1680 | the old flat sky (the layered skies are drawn instead where they exist) |
| backdrops/sentinel, plasma, magma, hive_b, crystal | 720 x 1280 each | same |
| backdrops/scrap.webp | 720 x 1196 | same |
| skies/*_stars.webp (6) | 640 x 1280 each | the fight's and menus' sky |
| talents/sky_watcher, sky_rifle, sky_hive, sky_dome | 768 x 768 each | Star map only |
| forge/machine.png, machine_light.png | 960 x 612 each | Forge only |
| gear/platform*.png (5) | 720 x 696 each | excluded from the store build already |
| talents/nebula_0..3 | 640 x 720 each | Star map only |
| heroes/*/turn_*.png, t3/turn_*.png | about 700 x 640 each, 5 to 8 a hero | Hero page (one hero's set at a time) |

All together the exported pictures are about 148 million pixels (about 590 MB if every one were in
memory at once; they are not: the fight held 79 MB). Sensible for a phone as long as pages keep loading
only what they show. Worth a look later: the seven flat `backdrops/` are only used where a planet has no
layered sky; every planet now has one, so they may be dead weight in the download (about 6.5 MP).

## What I did not check

- Anything on a phone: heat, frame rate, how the smoother dot edges look at phone sharpness.
- Boss fights, Horde, Boss Rush, Expedition and the Try window under the probe (stage 55 only; a second
  kit at hero Lv.30 was looked at early on).
- The six newer heroes' effects and the Specialty weapons (not in the test fight).
- Battery saver under the probe (read in the code only).
- Sound.
