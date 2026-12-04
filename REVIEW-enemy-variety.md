# Enemy variety, Hive and Scrap: review (2026-12-04)

The plan is ENEMY-VARIETY-PLAN.md. Rudy said yes to all five questions. Steps 1 to 5 are built for the
first two planets: the Hive (planet 1) and the Scrap (planet 2). The other four families keep today's
moves until Rudy has played these two.

## What each family does now

**Hive (bugs): a twitchy, living swarm**
- **Stinger (the Diver).** It no longer stops and dives along a red line. It reaches the old lock
  height, then makes three short darts toward the dome, with a twitchy stop of 0.4 s before each one.
  - In each stop its wings spread and a faint green flick points the way.
  - Its wings snap shut just before each dart.
- **Spitter.** Its goo flies in a slow arc and hurts only where it lands. A shadow ring marks the spot
  from the moment it spits. You can still shoot the goo down in the air.
- **Hive Mother.** She drops an egg clutch that sinks and hatches after 2.5 s. Shoot the clutch and none
  of its brood comes. At most 2 clutches are alive at once.
- **Pickers.** Scouts that peck the shield now start at stage 6, on their home planet.
- **Formations.** Arcs and Vs that bob loosely.
- **Boss escorts.** A Stinger escort makes two darts to a spot above you. Its third dart (after a wing
  snap) goes for where you are. It is never quicker than today's dive.

**Scrap (machines): straight lines and rebuilding**
- **Mite.** Flies only straight down or straight sideways, with hard stops in between, and leans into
  its sideways legs.
- **Hulk.** Comes straight down at an even speed.
- **Rebuild.** This replaces "mend and plate up". A Junk Bolt near a Hulk is pulled in along the weld
  line. The Hulk then stops, opens its side panels and builds a new Mite in 1.5 s.
  - Shoot the bolt or the Hulk to stop it.
  - Limits: at most 2 Hulks building at once, at most 6 new Mites a wave, and a rebuilt Mite never
    leaves a bolt.
- **Rivet Gun.** Now comes from stage 12. It slides along a rail, stops, and fires 3 rivets on one line.
  The burst hurts at most once, the same as one rivet did before.
- **Dart.** Now comes from stage 14. It comes in alone from a top corner and flies a fixed curve onto
  the dome. The pod it is aiming for glows amber. Its whole trip takes no less time than before.
- **Salvage Queen.** She moves like a crane on a rail and stops at each end. She opens her hold only at
  a stop. When angry, she sends a pair of Darts at every other stop. Bolts near her are pulled into her
  hold and come back out as Mites.
- **Formations.** Rows and columns, and the machines leave them one by one.

**All six families now think in their own way**, not only the Hive and the Scrap. Each family has its
own formation shapes, its own enemy brains, and its own rule for whether its shooter dodges.

The Sentinel Lancet keeps today's red line. The "squad" version is not built yet; it comes with the
Sentinel later.

## AUTO (built in this step)

- **Lobs.** AUTO now reads a lob by its landing spot and its landing time (the shadow ring), not as a
  straight shot.
- **Divers.** Every family's diver, and every escort, now counts as a diver in the dodge.
- **Bolts.** A Junk Bolt being pulled to a machine counts 120 px lower in the hunt, so AUTO shoots it
  first.
- **The test player uses the same rules**, so AUTO is never given a better view than a person.

## Numbers (balance sim, auto kit, wins)

| | Styles ON | Styles OFF (today) |
|---|---|---|
| Person, stages 1-20 (8 runs each) | 118 / 160 | 108 / 160 |
| AUTO, stages 1-20 (8 runs each) | 92 / 160 | 97 / 160 |
| Person, stages 7-9 (16 runs each) | 36 / 48 | 24 / 48 |
| AUTO, stages 7-9 (16 runs each) | 22 / 48 | 15 / 48 |

- **AUTO stays below a person**, with the styles on and with them off.
- **The end of planet 1 got a bit easier.** A Stinger is easier to shoot in its three stops than in the
  old 0.6 s lock.
- **Planet 2 is about as hard as before for a person.** Stages 11-20 were won 105 of 160 times with the
  styles on (two batches) and 46 of 80 with them off. The runs vary a lot.
- **The enemy brains per family (step 1, "minds")** make stages 11-20 a little harder: 105 of 160 wins
  with them, 116 of 160 with every family rolling every brain as before, and 60 of 80 with the brains
  off. This is within the noise of the runs. Measured with SIM_STYLES_OFF=minds, a new switch.
- **How often the new moves happen in one run (a person on the auto kit):**
  - Stage 10: 20 Stinger stops, 39 lobs, 17 clutches.
  - Stage 16: 35 rebuilds, 38 bursts, 68 Darts.
- **Boss escorts:** every Stinger escort was shot down in the runs (none dived into him).
- **Frame time (PC, no window; the script's own time a frame).**
  - The average was 20 to 30 bugs, with a most of 63 at stage 55 and 44 at stage 61. The probe could
    not hold 45 or more on average.
  - The cost per bug is the same with the styles on and off: about 0.016 ms to move one, and 0.032 ms
    to draw one.
  - The whole fight script took 2.7 ms on and 2.9 ms off at stage 55, and 2.7 on and 2.6 off at
    stage 61.

## The pictures (step 5)

They are in the scratchpad folder ev_caps. tools/dev/styles_capture.gd stages each move
(battle.gd `_dbg_styles`).

**What reads well**
- The Stinger's spread wings, the snap, and the thin green flick.
- The lob arc, with its shadow ring on his spot.
- The Mite's right angles. Its logged path changes x or y, never both, with stops in between.
- The Rivet Gun's three rivets on one line.
- The Dart's corner curve, and the amber rim on its pod.
- The Queen's weld line pulling a bolt into her hold while she waits at a stop.
- The Lancet's red lines, which are now the Sentinel's alone.
- The stage-61 mixed sky stays readable, but it is busy.

**Fixed after looking**
- The lob's dark shadow was drawn OVER the hero. It now lies under him.
- A rebuilt Mite flew straight down and hid under its Hulk. It now leaves sideways.

**What does not read well yet**
- **The Hulk's panels.** When they swing out they look like wings spreading, not a hatch opening. The
  Mite does appear from its front, so you can tell something is being built. I recommend the plan's
  "maybe" picture for Luna: a Hulk with its front hatch open.
- **The clutch is small.** At a third of her sac's size (about 23 px) it reads as a pale bubble, not
  clearly as an egg sac. Making it half her sac's size is a one-number change (in `_clutch_drop`).
- **The Queen's arms swinging in are hard to see** at phone size.
- **Stage 20 is the YOUNG Queen,** and her name banner covers the top of the picture.

## Not checked

- Nothing was played by hand or on a phone. Nothing was heard.
- No frame times on the phone.
- The Dart escort was not seen in a picture.
- The Expedition, Horde and Boss Rush were run only through the long modes check, not looked at.
- No "before step 4" AUTO run was made, so how much the new AUTO rules help on their own is not
  measured.

## Fixed after review (2026-12-04)

A second read against the code found five faults. All five are fixed in battle.gd.

1. **A dying Salvage Queen could still build a Mite.** It could come out after her final burst and then
   hold the stage open, or even hit the base after she was dead. Now a machine that is shot down, or a
   Queen going down, drops its rebuild at once.
2. **A rivet burst got past defences that stopped one rivet.** The Evasive chip and the Warden drone's
   swat stopped rivet 1, and rivets 2 and 3 got through. Now a burst is spent once any rivet reaches him,
   or is swatted, whether it hurt him or not.
   - A burst is now never more likely to land than one rivet was.
   - The Queen's bursts follow the same rule.
   - (Shooting one down now spends it too: see the second round below.)
3. **The Scrap planet kept the Hive's pickers, at more than twice the share they have at home.** Now
   Scouts peck only on the Hive's own planet (from stage 6, small share). On a later planet's stages,
   where Hive Scouts are only easing out, there are none.
   - Skies that mix families keep today's share: an Expedition, the rank and element trials, Boss Rush,
     and past stage 60.
   - Measured: stage 8 had 3 to 5 pickers a run, stages 12 and 13 had none.
4. **AUTO went for the Salvage Queen instead of the bolt she was pulling.** Her arm swing used the
   bolt's marker. She now has her own, so AUTO and the test player shoot the bolt first, as planned.
5. **A Stinger's green flick used up a warning slot even when it was not drawn.** This happened at the
   start and end of each stop. In a mixed sky, a Lancet's red line could be skipped because of it.
   Now a slot is taken only when the flick is really drawn.

Nothing changed how a move looks, so no new pictures were taken. Smoke and the long modes check passed
after the fixes.

### Second round (2026-12-04)

A third read found that fix 2 had one gap left. **Shooting a rivet down did not spend its burst.** The
hero fires straight up at a Rivet Gun above him, so his bolts often meet rivet 1. Rivets 2 and 3 were
still live, and the first of them to reach him hit at full damage. One rivet shot down used to be the
end of it. So while he was shooting, a burst landed more often than one rivet used to.
- Now any rivet the player's side takes out of the air spends the whole burst: shot down by his bolts
  (Mirror Shell included), swatted by the Warden, swept by the Core Pulse, or stopped by a wall. One
  helper does it for all four (`_burst_gone` in battle.gd).
- The other rivets still fly and can still be shot for points, but they no longer hurt him.
- With SIM_STYLES=0 there are no bursts, so nothing changes there.

Nothing changed how a move looks, so no new pictures were taken. Smoke and the long modes check passed.

## Open questions for Rudy

1. Should Luna paint the Hulk with its hatch open?
2. Should the egg clutch be bigger?
