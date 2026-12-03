# Night round 6: measured, then made lighter

Rudy, this round measured the game on the PC (fights, menus, the save file and leftover memory) and
then fixed what the numbers showed. Nothing looks or plays differently: the same seeded fight at
stage 60 has exactly the same crowd before and after (24.7 bugs and 18.9 hero shots on average, 61 and
52 at most). No balance number was changed. All numbers below are PC numbers (this PC is much faster
than a phone, so on the phone each saving is bigger in milliseconds). Smoke prints SMOKE OK.

## The fight: about 0.6 ms less work every frame (about 18%)

Measured with tools/dev/perf_probe.gd (stage 60, hero and weapon Lv.1, every evolution, 1500 warm-up
frames then 3600 measured) and the new tools/dev/rig_probe.gd (the hero figure, which the fight probe
cannot see).

| Part | Before | After |
|---|---|---|
| The fight's own script, all told | 2.83 ms a frame | 2.50 ms |
| Drawing the field (`_draw`) | 1.39 ms | 1.20 ms |
| Drawing the bugs (`_draw_enemy`, 24.7 bugs) | 0.70 ms | 0.59 ms |
| Moving the rules (`_process`) | 0.94 ms | 0.83 ms |
| The hero figure (outside the fight script) | 0.64 ms | 0.35 ms |
| ... his light layer behind him | 0.217 ms | 0.008 ms |
| ... the muzzle point, asked 3 times | 0.074 ms | 0.037 ms |

What changed:
1. **The hero's light layer asked the disk every frame** whether his turn-around pictures exist (two
   disk look-ups a frame, about 60 µs each). The fight now asks "is this a fight?" first, and the answer
   about his pictures is remembered (files do not appear while the game runs). The menus' figure gains too.
2. **Machine bugs** made a little helper function on every draw of every bug. It is now a plain function.
3. **The side rig of the hero** (used only by the old menu figure) was worked out every frame in the fight,
   where it is never drawn. Now once a fight.
4. **The muzzle point** (where shots leave the gun) was worked out 2-3 times a frame. Now once until the hero
   moves, fires, is hit or casts.
5. **"Is this bug a boss?"** was asked up to 14 times per bug per frame. Now once in each place.
6. **Shots against bugs:** the shot's place and size were read again for every bug. Now once per shot (and
   read again after a near hit, because a hit can move or resize the shot).
7. **The weapon row** built a text key 28 times a frame just to see that nothing had changed. Now two plain
   comparisons. **Shot colours** are remembered per element instead of being worked out for every shot.
8. Small ones: the shield ellipse points are remembered (only the moving arcs are worked out again); the
   bug's tilt default is no longer worked out when it is already known; gems find their picture by tier
   without building a text key; far stars over a painted sky are skipped before their maths, not after.

## The end of a fight: one save write instead of five to eight

The frame that ends a fight wrote the whole save 5 to 8 times (resume note, mastery, contracts, hero
quests, season, the mode's own keys, the results, the stats). Now every step still reads exactly what it
read before (the earlier steps' changes are laid over what is on disk), and it all goes to disk in ONE
write at the end. A bonus: if the phone dies in that instant, the save now has either all of the fight's
results or none of them, never half.

Measured with the new tools/dev/round6_probe.gd (stage 12, 10 fights, lost and won in turn):

| | Before | After |
|---|---|---|
| Real save writes when a fight ends | 5 | 1 |
| Time of the ending frame (with the end screen) | 43 ms | 9-11 ms |

A card picked in a fight also no longer reads the whole save every time (only a card picked for the
first time ever still does, to put it in the Collection).

## Two leaks fixed

1. **Every lost fight left 4 nodes behind for good** (the end screen built its three-star row, then
   only showed it on a win; the row and its three animations stayed in memory). Same after every Elite,
   trial, Horde and Boss Rush ending. Now freed when it is not shown.
   Before: orphans 4, 8, 12, 16, 20 after 1-5 lost fights, objects +20 a lost fight. After: 0 orphans,
   objects flat (1959-1960 over 10 fights).
2. **Heroes > Forge > Craft** left an empty box behind on every visit by a player with no essences. Now
   freed. (This one was measured by the leak check before this round: +1 orphan a menu round before, 0
   with the fix. I did not run that check again.)

## The menus: Home, Heroes and the Campaign trail much quicker

Measured with tools/dev/menu_probe.gd in a real window (warm: the pages had been opened before).

| | Before | After |
|---|---|---|
| Coming back to Home from any page or fight (worst frame) | 111 ms | 44-50 ms |
| Home's build, headless | 84 ms | 38 ms |
| Heroes tab (worst frame) | 64 ms, then 55 ms | 42 ms, then smooth |
| Heroes page built alone (_ready + first frame) | 47 + 55 ms | 26 + 17 ms |
| Campaign trail (worst frame) | 73 ms, 2 hitches | 24-27 ms |

What changed:
1. **The save is read once a frame, not dozens of times.** The Heroes page read the whole file 49 times
   while it built, Home 18 times. Now a second read in the same frame gets a copy of the first (nothing in
   the game can change the file in between: only the save's own writer does, and it clears the copy).
   Two pages also opened the file once more for nothing; that is gone.
2. **Pictures kept instead of loaded again on every visit:** the bottom bar icons and their shaders, the
   pods on Home, the enemy and hero portraits (Collection, Career, intel strip, Campaign trail), the
   card book's pictures, the Heroes roster faces, the Campaign trail's platforms, stones and commander.
   Up to about 25 MB in all once every page and card has been opened; the big planet backdrops and the
   Forge's machine animation are NOT kept.
3. **Home loaded the five old bottom-bar icons and threw them away** on every build. Not loaded now.
4. **Home wrote the save up to five times** while it built (Welcome back, What is new, the hero gift, the
   stage offer). The last four are now one write. Home's first build after a fight: 5 writes -> 2.
5. **The Expedition board, the Forge and the Star Chart** are now loaded in the background with the other
   pages, a few seconds after Home shows. Their first open was 140-260 ms of frozen screen.
   The cost: they stay in memory like the other warm pages (a few MB, mostly the Forge's six merge
   effect pictures, which the Heroes page partly holds already).

## Not done, and why

- **Drawing the hero's outline once and copying it (rim and shield)**: the 4 outline copies are now the
  biggest part of the hero figure (0.18 ms). Rebuilding HeroFight's drawing into a replayable list is a big
  change to how the hero is drawn; too risky for a night with no phone to look at. Left for a day round.
- **Machine bugs: dropping the "reset" after each piece**: some pieces draw glow dots right after a piece
  and rely on that reset; the saving is small. Left alone.
- **Writing the crash-resume note a frame later**: "call it deferred" still runs in the same frame, and a
  real next-frame write would save the hero's health after the Aegis heal instead of before it, so the note
  would change. Left as it is (it got cheaper anyway: the extra file open is gone).
- **Trusting the file's size and time instead of reading it to compare**: most of that cost is Windows
  checking a freshly written file; a phone does not do that. And the test tools write the save themselves,
  so the comparison keeps them honest. Left as it is; the same-frame copy above covers the busy case.
- **Elements signs on bugs**: their cost is mostly the engine drawing the arcs; the weapon-row fix already
  makes the rest cheaper.
- **Save size**: checked, nothing grows without end (6.9 KB after 28 days, about 8 bytes a day after that).
  The number of writes was the problem, not the size.
- **Memory climbing a little in long menu sessions** (about 0.1 MB a round, in steps): objects and
  resources stay flat, so it is the engine's own caches. Worth one look on the phone after a long session
  (`adb shell dumpsys meminfo`).

The long check (tools/dev/modes_check.gd, every way into a fight played to its end) passes 78 of 78.

## Not checked

- **The phone.** Everything above is the PC. The frame rate, the menus' feel and memory on the S25 Ultra
  were not measured.
- The GPU and the renderer (the fight numbers are headless: script time only).
- The Craft-box leak fix was not measured again by me (the leak check had tested the same line).
- Sound, and a full playthrough by hand.

## New tools

- tools/dev/rig_probe.gd (+ rig_probe_view.gd): what the hero figure costs a frame, layer by layer.
- tools/dev/round6_probe.gd: save writes and time when a fight ends, leftover nodes after each fight,
  Home's build time and writes.
- SaveIO's same-frame copy is off while a test tool runs (tools write the save themselves); start a tool
  with SAVEIO_MEMO=1 to measure with it on, as the game has it.
