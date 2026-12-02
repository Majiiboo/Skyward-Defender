# Enemy brains (2026-12-02)

Rudy's ask: enemies should not just "come down, get shot, die". They should think a little outside the box
in how they move and shoot, without becoming very hard. The hero fires straight up, so a smart bug is one
that gets out of his firing line.

All five ideas are built. Each one shows itself through movement or light, with no text on the fight screen.
None of them happens before stage 11, and none happens in the Try window. Each starts at its own stage and
gets a little more common over the next 12 stages. Every one has a switch for the simulator.
The code is the ENEMY BRAINS block in `battle.gd`.

## What each one does, and how you can tell

| Brain | From stage | How often | The sign you see | How to beat it |
|---|---|---|---|---|
| **Sidestep** | 11 | 30% of small bugs (Scout, Drifter, Mite, Cinder Fly, Sliver, Spark Mote, Probe) | When hit, it leans hard to one side for a moment, then dashes about 50 px sideways, away from the hero | Follow it. It can only do this twice in its life, and it has to wait 3 s between dashes |
| **Flankers** | 13 | 22% of formations of free-flying bugs | The whole line enters from the upper left or upper right edge, one bug after another along one curve. Then each bug flies its own way | Meet them high up. The curve stops a third of the way down the sky, so it never comes near the base or the hero |
| **Pack leader** | 16 | 35% of formations of 3 or more | A soft gold ring around one bug at the back, with a small three-dot crest above it. While it lives, the pack keeps its shape a little longer (up to 3.2 s, and only in the upper 40% of the sky; shooter packs never get a leader, so they still fire) | Shoot past the front bugs to reach the leader. When it dies, the pack breaks apart and is dazed for 1.4 s: the bugs move at half speed and little sparks circle their heads |
| **Smart shooters** | 19 | 35% of shooters | Just before they fire, a small red-orange target sign appears where you will be if you keep going, not where you are now | Change direction (zig-zag) or stop. Standing still is safe from these shots |
| **Shield-bearer** | 23 | 25% of formations of 3 or more that have no leader | The front bug carries a curved steel plate underneath it. The plate stops bolts from below and protects the bugs behind it | Move to the side and shoot around the plate, or keep shooting it: it breaks after taking about one bug's worth of health. It shatters with a sound and falling sparks |

Shares and stages are at the top of the block: SS_*, FLANK_*, LEADER_*, AIM_*, BEARER_*.

## What the autopilot (AUTO) does about them

AUTO has one new rule (added after review): it never parks under a plate. When the bug it hunts carries a plate, it flies just beside it; when it finds itself under a plate, it moves out. Otherwise it copes with what it already has:
- **Sidesteps:** AUTO aims ahead of each bug's movement, so it follows a dashing bug.
- **Smart shots:** AUTO dodges the real shots, judging by where they are flying. It does not see the target sign.
- **Plates:** AUTO flies beside the plate and shoots past it at the bugs behind (it no longer pours its bolts into the plate).
- **Leaders:** AUTO does not look for leaders. A person who goes for the leader still plays better than AUTO, which is the intent.

The simulator's test player does not hunt leaders either.

## Numbers (simulator)

Settings: `SIM_KIT=expect`, comparing brains on with brains off (`SIM_BRAINS=0`). Each result is wins out of
the runs played.

| Stage | Hand, off | Hand, on | AUTO, off | AUTO, on |
|---|---|---|---|---|
| 12 | 10/12 | 10/12 | 6/12 | 9/12 |
| 16 | 8/12 | 8/12 | 7/12 | 7/12 |
| 25 | 9/12 | 8/12 | 4/12 | 4/12 |
| 35 | 8/20 | 13/20 | 4/12 | 8/12 |
| 45 | 6/20 | 9/20 | 2/12 | 2/12 |

- **Wins did not drop anywhere.** If anything, they went up a little at stage 35. That is probably chance:
  the same stage with brains off gave 1/6, 1/6 and then 6/8 in three separate batches.
- I also turned the brains off one at a time at stages 35 and 45 (8 runs each): leader off, flank off, and the other three off.
  The results were 5/8, 6/8 and 5/8 at stage 35. None of the brains stands out as making the game easier or harder.
- So I left the shares where they are. Losses still come from the base falling in the waves, as before.
- How often each brain happened in one fight at stage 35 to 45, by hand:
  - 11 to 34 sidesteps
  - 16 to 26 flanking lines
  - 24 to 33 pack leaders, and 40 to 58 bugs dazed after a leader died
  - 8 to 21 bearers, 16 to 38 bolts stopped by a plate, 7 to 18 plates broken
  - 6 to 16 led shots

  At stage 12, only sidesteps happen, 6 to 12 a fight.
- **One honest caveat:** 6 to 8 runs per stage is a small sample, and these numbers jump around a lot.

## Pictures (`captures_review/`, not committed)

| Picture | What it shows |
|---|---|
| `brains_sidestep_lean.png` | Three Scouts leaning |
| `brains_sidestep_dash.png` | The dash, with the bug stretched sideways |
| `brains_flank.png` | A line of Drifters curving in from the upper left |
| `brains_leader.png` | A V-shaped pack with its leader at the back point, gold ring and crest |
| `brains_scatter.png` | A pack after its leader died: spread apart, sparks over each head |
| `brains_aim_reticle.png` | The hero sliding right, with two Gunners' target signs far ahead of him on the right |
| `brains_bearer.png` | A Probe with its plate leading three others |

All the pictures are staged, not taken from a normal fight: I placed the bugs with
`CAP_CALL="_dbg_brains|sidestep"` (and the other names) through `tools/dev/capture.gd`, and the real game
code then ran on them. I looked at each picture. The stage card covers part of the sky in all of them.

## What I could not check

- Nothing was played on a phone, and nothing was played by hand.
- **The lean:** on the phone, it may be too quick to notice. It is a 0.22 s tilt.
- **The daze sparks:** they are small dots and may be hard to see on a busy screen.
- **The target sign:** it can sit far from the hero when the shooter is far away and he is moving fast. It is
  placed correctly, but it may look disconnected from him.
- **The plate:** I drew it in code as an effect, like the existing shield bubble. It is not Luna's art. If you
  want a proper plate picture, that is a brief for her.
- **Other modes:** Expedition, Horde, Boss Rush and trials also get the brains from stage 11 (judged by their
  stage number). I did not measure them. The very first row of an Expedition board keeps its plain lines.
- **Sound:** I did not listen to anything. A breaking plate reuses the shield-break sound.
- **The long check:** `modes_check` was not run. Only smoke was run, and it passed.

## Fixes after review (2026-12-02)

- **The pack leader held its pack too long.** It kept the pack marching straight down for up to 6 s, so shooter
  packs stopped firing and walked down to mid-screen. Now the hold is 3.2 s (a normal formation holds 1.8 s), it
  lets go once the pack is 40% down the sky, and shooter packs never get a leader.
- **AUTO stood under a plate.** It used to park under the bearer (the lowest bug) and pour its bolts into the
  plate. Now it flies just beside a bug with a plate, and moves out when it finds itself under one. It still does
  not look for leaders, so a person who goes for them plays better, as intended.
- **Cost on the phone:** for each bolt, the plate test now checks only the few bearers of that frame, not every bug.
- **Checked:** smoke OK, with three new checks. One quick AUTO sample at stage 25 (4 runs, brains on) gave 1 win
  of 4, in line with the 4 of 12 above. The full table was NOT measured again.

## For Rudy to decide

1. Are the start stages right (sidestep 11, flank 13, leader 16, smart aim 19, bearer 23)?
2. Should the pack leader be a bit tougher, so that killing it feels like a real choice?
3. Should Luna paint a plate for the shield-bearer, or is the drawn steel arc enough?
