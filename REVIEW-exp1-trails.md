# Expedition 1: trails that follow the real ways (2026-12-05)

Rudy liked the landed map's look but said it played like a straight line ("might as well move by itself"), with too
much empty grass, lines that did not meet, fights out of order, and a rover hard to see. Luna, Rudy and Claude settled
the fix (IDEAS-EXPEDITION-BEACON.md section 1, SETTLED-2026-12-05.md topic 5): her ground without a path, her trail
strip laid by the game along each run's REAL ways, and her trees, bushes, rocks and ruins scattered by the game.
This is only how Expedition 1 is drawn and tapped. The run's rules (runs.gd) did not change. The other expeditions
keep the floating board.

## Before and after

| | Before (dev474) | Now |
|---|---|---|
| The ground | her first map, ONE path painted in | her new ground (`art_src/exp1_kit/exp1_ground.png`): same meadow, gate, streams, ruins, no path |
| Where stops stand | squeezed onto the clearings of that one path, zig-zagging | in rows across the meadow, bottom (landing) to top (the boss at the gate), a little out of line by the run's seed, kept off her streams, ponds and ruins |
| The ways | gold dots along the painted path (the same path every run) | one trail for EVERY link of the run's map, from stop middle to stop middle: forks, merges and crossings where the map really has them |
| What a way leads to | not shown | the trail's colour: **gold** = a calm fight, **green with glints** = a station (supply, healing, field works, signal), **dark with red edges** = elite / champion / enraged / the boss |
| Empty grass | wide empty meadow | 44 of her pieces a map: about 20-30 line the trails like hedges, the rest stand in the open (trees, ruins, rocks) |
| What he can do now | small breathing ring | the open stops breathe with a gold ring AND soft lights travel along the open trails towards them |
| Ways he can no longer take | faded stops only | those trails fade grey and their stops go grey too; the trails he took keep their colour with footsteps |
| The rover | no rim, on the same brightness as the stops | the brightest thing on the map: a white rim round it, a soft light behind, a shadow under it; the stops are drawn a touch dimmer |
| Taps | inside half a landmark | at least a finger (46 px) round each stop; between two stops the one he can go to wins |

## Pictures (captures_review/exp1land/, git-excluded, 480 x 960)

- `t_s7_start.png`: a fresh run (seed 7) at the landing: two open stops, an elite (dark trail) and a fight (gold).
- `t_s7_mid.png`: the same run after two stops: the taken trails with footsteps, the ways he passed by grey, one stop
  ahead breathing.
- `t_s7_travel.png`: the rover half way along a trail, the map following him.
- `t_s11_top.png`: the top of a run (seed 11) with the boss at the gate, a slipstream choice (cyan) and the
  unreachable side greyed.
- `t_seeds_side.png`: seed 11 and seed 23 side by side at the start: rows 2-3-3-3 against 2-3-3-2, other links,
  other trail colours, other scenery.

## How it is built (for the next session)

- `tools/cut_exp1_kit.gd` cuts her kit into `route/exp1/`: `ground.png` (as painted, VRAM compressed like the old
  map), `trail.png` (640 x 74: her strip's light becomes its alpha, full width so its ends still match),
  `fill_<name>.png` (13 pieces found on her sheet by themselves: a coarse grid, shapes grown a little so sparkles
  stay with their piece, each named by where it sits on her sheet, `FILL_AT`; the glowing flowers keep their glow
  as soft light). If `art_src/exp1_kit/exp1_pod.png` appears (her landing pod), it is cut to `lm_pod.png` and the
  game uses it instead of the rover; no code change needed. Her old `map.png` is gone from `route/exp1/` (the
  painting stays archived in `art_src/exp1/`).
- `exp_land.gd` (ExpLand) lays out a run from its map and seed: `pos` (stops), `ways` (a curve per link: it
  leaves going up, arrives from below, bent a little to one side), `filler` (hedges first, then the open ground;
  never within a trail's width plus the piece's size of a trail, never on a stop, never in `KEEP_OUT`, her water and
  ruins measured on the picture). `way_kind()` is the colour language, the same for every planet.
- `run_map.gd` `_ld_*`: `_ld_cached()` turns each trail into a strip of quads with her picture repeated along it
  (the UVs restart at each repeat, so no texture wrap is needed; the ends fade into the stop's clearing) plus a
  wider strip under it for the coloured edge, made once per layout and page width; `_ld_draw()` draws ground,
  trails (faded ones first, the open ones on top), clearings, footsteps, then the stops and the filler together by
  depth, the mist (lighter now, 0.3), the rover. `_ld_route()` follows the link's trail, so the rover drives the
  same trail that is drawn.
- Smoke: `_check_exp1_trails` (60 runs: rows on the band, a trail per link from stop to stop, 20+ pieces off
  trails and stops, the same run laid out the same twice, runs look different; on the page: a strip on every
  trail, from stop middle to stop middle, the picture never wrapped).

## Not checked

- Not on a phone: frame rate (about 15-17 trails as two meshes each, 44 sprites, drawn only while something
  moves, as before), how the trail strip looks at phone resolution (it was cut at about its phone size; on the
  480 px captures it is drawn smaller and looks a little soft).
- The "cracked" look of a dark trail is done with tint (darker) and a red edge only; real cracks would need a
  variant of her strip (a small brief for Luna if Rudy wants more).
- No small sign at the fork (IDEAS says "a small sign at the fork"): that needs a picture from Luna; the colour
  and the travelling lights carry the meaning for now.
- Trails can cross where the map's links cross (rare); they read as a crossroads.
- The landing dive and the GO sheet were not changed and were only seen in passing.
- modes_check was run after the change: MODES OK, 78 of 78 (the landed map on a stone still offers a stop).

## Review (2026-12-05, branch review-exp1)

Checked: the diff; the builder's seven captures; 400 real runs and 30 odd maps (rows of 1 stop only, rows of 4
with every stop linked to every stop, 1-4-1-4 and 2-3-4-3 shapes) laid out headless: every link gets its trail
from stop middle to stop middle, no filler piece on a trail, a layout takes about 2-6 ms on this PC (20 ms for
the most linked map possible); taps (the nearest stop wins, an open one wins a tap between two); old saves (no
layout is stored, a run from before simply lays out anew); run rules (runs.gd untouched).

Fixed:
- A trail could run under ANOTHER stop's landmark (5 of 400 runs within 50 px; seed 75: the way from the left
  stop of row 3 to the middle of row 4 brushed the left stop of row 4), so it read as leading there. Each trail
  now tries the seed's bend, then the other side and straighter ones, and takes the first that keeps 70 px
  from every stop it does not join (`ExpLand._clear_way`). After: none under 50 px in 400 runs. New smoke check.
- Luna's landing pod (art_src/exp1_kit/exp1_pod.png, added on main after the build) is now cut
  (route/exp1/lm_pod.png) and is what he travels in. New smoke check.

Captures (captures_review/rev1/, git-excluded): `s75_before*` / `s75_after*` (the trail under a stop, fixed),
`s3_before*` (a 4-stop row: its right stop stands in front of the ruin pillar, see below), `s7_pod*` and
`pod_zoom.png` (the pod at the landing).

Seen, not fixed (for Rudy / the next pass):
- In about 1 run in 17 (24 of 400; always a row 3 of four stops) the right stop stands in front of the ruin pillar on the
  right: the row is pushed apart after being nudged off the ruins. It does not hide anything.
- At 62 px the pod, with its white rim and the light behind it, reads as a bright white badge; its inside
  detail is lost. If Rudy wants it bigger or without the light behind, that is a dial (run_map.gd, `rw`).
- The slipstream's cyan dotted way (two rows on) is a plain curve: it can cross a stop of the row between, and
  filler can stand on it (it is not a trail). Rare.
