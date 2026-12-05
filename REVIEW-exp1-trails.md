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

## Her stop set (2026-12-05)

Luna painted one piece for every kind of stop (`art_src/exp1_kit/exp1_stops.png`, 1600 x 1600 on black, two rows
of four). Her rule: a stop reads by SHAPE first, glyph second, colour third. The landed map now draws them:

| Kind of stop | Before | Now (`route/exp1/stop_<name>.png`) |
|---|---|---|
| Fight | her bug nest | `stop_fight`: a low round mossy mound with holes |
| Enraged pack | the elite's nest + red glow | `stop_fight`, the same mound flushed red, with its red glow and dark trail (it IS a fight; the violet spire stays the elite's own shape) |
| Elite | her elite nest | `stop_elite`: a nest split by a tall cracked spire, violet glow |
| Champion | the elite's nest + red glow | `stop_champ`: a round spiked stone fort with a banner around a nest (+ red glow) |
| Supply cache | salvage pile | `stop_cache`: a half-buried stone vault with crates and coins |
| Healing station | camp | `stop_heal`: a flat stone circle round a teal pool |
| Field works | trader | `stop_works`: a flat rock with a big gear and a hammer |
| Signal beacon | mystery | `stop_signal`: a tall thin wooden pylon with a glowing lamp |
| Boss | her boss lair | `stop_gate`: two pillars with a glowing arch, drawn the largest |
| Landing | the drop site | unchanged (no piece for it) |

Pictures (`captures_review/exp1stops/`, git-excluded, 480 x 960): `s6_top.png` and `s13_top.png` (two seeds, the
upper half: every kind but the landing between them; seed 13 with an enraged pack marked by `EXP_RAGE=4:1`, since
Expedition 1 rolls none), `s6_start.png` and `s13_start.png` (the landing end), `s6_before_after.png` (seed 6, old
landmarks left, her set right), `s6_s13_tops.png` (both seeds side by side), `s13_zoom.png` (2x), `cut_sheet.png`
(the eight cut pieces on a meadow green and on white, to see the rims).

How it is built:
- `tools/cut_exp1_kit.gd`: the filler cutter became `_cut_sheet` (her filler and her stops). Her stop pieces stand
  almost touching (grass, sparks and glow bridge the gaps), so on that sheet the darkest column of cells between two
  neighbours of a row is made a wall first (`_walls`); each piece is then found by itself and named by where it
  sits (`STOP_AT`). The landmark key made her glows (the elite's violet haze, the pool's teal mist, the lamp, the
  gate's light, the mound's fireflies) into solid dark smudges, so the stops have their own key (`_key_stop`):
  what lies away from her painted body and is reached from the clear outside is light on black (its light becomes
  its alpha); ink outlines and dark pockets inside a piece keep the landmark key. At most 360 px (the gate 440).
  Re-running it leaves the ground, trail, filler and pod pictures byte for byte as they were.
- `exp_land.gd`: `LM_OF` picks `stop_*` first, the old `lm_*` after (a kind without its piece keeps its old picture);
  `landmark_k()` sizes each piece by its shape: drawn so its box holds about an old landmark's area
  (`LM_ASPECT`), times a dial (`STOP_K`: the pylon smaller, the elite and the champion a little bigger, the gate
  1.1 on top of the boss's 1.5). `boss_stand_in()` knows the gate.
- `run_map.gd` `_ld_draw_stop`: the width times `landmark_k`; an enraged pack's mound is tinted red. Trails, clearings,
  taps (still `lw * 0.55` or a finger), the GO sheet (it shows the new piece) and the rover are unchanged.
- `tools/dev/_exp1_save.gd`: `EXP_RAGE=r:i` marks a fight enraged (for captures).
- Smoke: `_check_exp1_stops` (every kind gets its own piece, an enraged pack the fight's, each about an old
  landmark's area, the boss gate the largest and the tallest, no boss stand-in).

Looked at: each kind tells apart at a glance by shape (mound, spire, fort, vault, pool, rock with gear, pylon,
gate); nothing covers a trail more than the old landmarks did (the trails arrive into each piece's clearing).

Not checked / for Rudy:
- On a phone (the pieces were looked at only on 480 px captures).
- The champion's banner is light beige on her light meadow: it reads faintly at 480 px.
- The signal pylon is thin: at 0.78 it stands about as tall as a mound; its clearing looks wide around it.
- Her glows are keyed from the painting; a few sparkles near the gate's arch keep a thin dark edge on white (not
  seen on the meadow).

### Review of her stop set (2026-12-05)
Checked: the diff (only `_ld_draw_stop`'s width and the red flush changed in `run_map.gd`; trails, clearings, taps,
the rover, run rules untouched), every kind's piece (`LM_OF`: fight, enraged pack = the fight's mound, elite,
champion, cache, healing, field works, signal, boss gate; the landing keeps its drop site), the sizes (`landmark_k`),
each cut piece on meadow green and on white, and two seeds in the game.

Fixed: the stop key still left three glows as solid smudges, because the 8 px rim kept round every bright patch
held the glow's own dim halo solid: the gate had a dark ragged roof over its arch, the pool's teal mist was a hard
teal "hill" behind the stones, and the mound's fireflies had dark rings. Now, inside that rim, the clear outside
also goes on through pixels that are coloured light (`_halo`: lit above `STOP_HALO`, saturated at least
`STOP_HALO_SAT`), so those halos fade out as light. Grey stone and her near-black ink fail that test, so every
piece's shaded foot and its outline stay solid (a first try without the colour test let the clear outside eat into
the works rock's and the pool ring's shaded undersides). The sizes of the cut pieces are unchanged. Also: `_walls`
skips a wall when two pieces have no cell column between them (it would have written to cell -1).
Measured (share of dark, solid pixels in a piece's top third): pool 0.095 -> 0.011, pylon 0.105 -> 0.009, gate
0.137 -> 0.096 (its pillar tops are inked), fireflies' mound 0.105 -> 0.089. Smoke `_check_exp1_stops` now also
holds the pool and the pylon under 0.04.

Pictures (`captures_review/stops_rev/`, git-excluded): `cut_sheet_before.png` / `cut_sheet_after.png` (the eight
pieces on green and white), `s6_top.png`, `s13_top.png` (480 x 960; seed 13 with `EXP_RAGE=4:1`).
Still for Rudy: the elite's violet haze inside the nest's cup stays a dark violet (it is painted shadow, enclosed);
the gate keeps a soft grey smoke over the arch (it is in her painting).
- An enraged pack never appears on Expedition 1 today (`Runs.RAGE_FROM` is 5); it was only seen through `EXP_RAGE`.
