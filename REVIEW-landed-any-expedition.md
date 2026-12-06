# Any expedition can land (2026-12-05)

Until today the "landed" Expedition map (Luna's painted ground, trails laid along each run's real ways, her filler
and stop pieces) worked for Expedition 1 only; the code said `exp == 1`. SETTLED-2026-12-05.md ("Expedition looks per
planet", "Expedition 2 Ember Crossing") asks for the same code with each planet's own scenery. Now the map is
data-driven: a **kit** per expedition. An expedition with a kit lands; one without keeps the floating board, as today.

Expedition 2's art (`art_src/exp2_kit/`) was not in main when this was finished, so **Expedition 2 still uses the
board**. Switching it on is one command and one table entry (below). **Update, same day: her kit arrived and
Expedition 2 now lands** (last section, "Expedition 2 switched on").

## What a kit is

| Part | Where | Notes |
|---|---|---|
| Her pictures | `route/exp<n>/`: `ground.png`, `trail.png`, `fill_*.png`, `stop_*.png`, optional `mist.png`, `lm_pod.png` | cut by `tools/cut_exp_kit.gd EXP=<n>` from `art_src/exp<n>_kit/`. No `lm_pod.png`: Expedition 1's pod is used (shared). |
| Its table entry | `exp_land.gd` `KITS[n]` | where nothing may stand on THAT ground (`keep_out`), the elite accent (`dark`, `dark_edge`), the filler table (`fill`), dials (`fill_max`, `hedge_max`, `stop_k`, `clearing`), and the ground's geometry if it differs (`pic`, `band`, `stop_band`, `row_y0`, `gate`). Anything left out takes `KIT_BASE` (Expedition 1's values). |

An expedition lands when **both** exist (`ExpLand.has_kit(n)`: an entry in `KITS` and its `ground.png` + `trail.png`).

The trail language stays shared (run_map.gd `WAY_TINT` / `WAY_EDGE`): **gold** = a calm fight, **green with glints** =
a station. Only the **dark** trail (elite, champion, enraged, boss) takes the kit's accent:

| Kit | Dark trail | Its edge |
|---|---|---|
| Expedition 1 (meadow) | `Color(0.5, 0.41, 0.4)` (as before) | red `Color(0.86, 0.12, 0.06, 0.6)` (as before) |
| Expedition 2 (Ember Crossing) | dark ash `Color(0.34, 0.29, 0.28)` | ember-orange seams `Color(1.0, 0.45, 0.08, 0.72)` |
| Expedition 3 (Hollow Meridian) | dusk-dark `Color(0.26, 0.24, 0.34)` | violet-white seams `Color(0.8, 0.8, 1.0, 0.95)` |

A kit without a filler table uses every `fill_*.png` it finds, each drawn about one area (`FILL_AUTO_AREA`, about an
Expedition 1 bush), lining trails and standing in the open alike. So a freshly cut kit already looks complete; the
table only refines sizes and which pieces line the trails.

## Expedition 1 is unchanged (checked)

- **Layout:** a fingerprint of 60 runs' stops, trails and filler (`ExpLand.print_of`, seeds `sd * 4271 + 9`) was taken
  on the code BEFORE the change (`tools/dev/land_print.gd`): `2423898194`. After: the same.
- **The page:** the fingerprint of every trail line, its kind, and every filler rectangle on the page (seed 777, 800 px
  wide): `334185749` before and after.
- **The pictures:** re-running `tools/cut_exp1_kit.gd` (now `cut_exp_kit.gd` with EXP=1) leaves every file in
  `route/exp1/` byte for byte (git shows no change).
- **Captures** (480 x 960, same seeds, `captures_review/anyland/`, git-excluded): `b_*` before, `a_*` after:
  `s7_start` (seed 7 at the landing), `s11_top` (seed 11, the gate end), `s7_mid` (seed 7 after two stops). The
  pixel difference before/after (mean 0.00-0.09 of 255, a few pixels of the travelling lights) is SMALLER than
  between two captures of the same code (0.08-0.14): only the animation's timing differs.

## Captures (`captures_review/anyland/`, git-excluded)

- `b_s7_start.png` / `a_s7_start.png`, `b_s11_top.png` / `a_s11_top.png`, `b_s7_mid.png` / `a_s7_mid.png`:
  Expedition 1 before / after.
- `x2_standin_s11_top.png`: Expedition 2 landing on a stand-in kit (Expedition 1's pictures, no filler table, the
  ember accent): the dark trails are dark ash with orange edges. On her bright meadow the orange edge reads faintly;
  it is meant for the dark basalt.
- `k9_s11_top.png`: a throwaway kit cut with the new cutter from copies of Expedition 1's sheets under another
  number (no names: the filler pieces came out as `a1 ... f4`), landed with no filler table. Removed afterwards.
- `x3_board_s11.png`: Expedition 3 (no kit) on the floating board, as before.
- `keep_exp1.png`: Expedition 1's ground with the 50 px grid, the stop band, the rows and its keep-out zones
  (`tools/dev/keep_out_sheet.gd`).

## Switching Expedition 2 on (when Luna's kit lands in main)

Her files, same layout as Expedition 1's sheets: `art_src/exp2_kit/exp2_ground.png` (1024 x 1536; another size of
2 : 3 is scaled), `exp2_trail.png`, `exp2_filler.png`, `exp2_stops.png` (two rows of four, Expedition 1's order:
fight, elite, champion, cache / healing, works, signal, gate); optional `exp2_pod.png`, `exp2_mist.png`.

**1. One command** (from the project folder; `cp tools/sim_override.cfg override.cfg` first as always, delete after):

```
EXP=2 "$G" --headless --path . --script res://tools/cut_exp_kit.gd
"$G" --headless --import --path .
```

It prints each cut piece, and for a filler sheet without names (a new kit) a ready line per piece for the table
(`"a1": [73, "ho"],`: width on the ground, "h" lines trails, "o" stands in the open). Rename them if wanted (the
files are `route/exp2/fill_a1.png` ...: rename both the file and the line, or keep the letters).

**2. One table entry** in `exp_land.gd` `KITS` (the draft is already there as a comment):

```gdscript
	2: {   # "Ember Crossing": dark basalt, two lava rivers up the sides joining under the obsidian gate (art_src/exp2_kit)
		"keep_out": [
			# her lava rivers, the gate's obsidian rocks and the ember ring, any vent or outcrop in the middle,
			# measured on route/exp2/ground.png: Vector4(middle x, middle y, half width, half height)
		],
		"dark": Color(0.34, 0.29, 0.28), "dark_edge": Color(1.0, 0.45, 0.08, 0.72),   # dark ash, ember-orange seams
		"clearing": Color(1.0, 0.86, 0.7),   # (warm ash under each stop; Expedition 1's sunlit cream if it reads better)
		# "fill": { ...the lines the cutter printed... },   (optional: without it every piece is used, one size)
		# "gate": Vector2(512, <y of the gate's floor>),   (only if her gate's floor is not at about y 318)
	},
```

To measure the zones: `EXP=2 "$G" --headless --path . --script res://tools/dev/keep_out_sheet.gd` draws her ground
with a 50 px grid, the stop band (cyan), the rows and the zones (red) into `captures_review/keep_exp2.png`; try
zones before writing them with `KO="x,y,hw,hh;x,y,hw,hh"`. The brief says the middle 70% stays plain, so expect a
long zone up each side for the rivers, one for the gate and ring (Expedition 1's is `Vector4(512, 150, 330, 150)`),
and a few for anything in the middle.

**3. Check:** smoke (`_check_landed_kits` then checks Expedition 2's REAL kit: it lands, a trail per link, an
ember-orange accent, 20+ filler pieces, the page is landed). A look:
`EL_EXP=2 EL_SEED=11 EL_LZ=1 EL_SCROLL=0 EL_CALL_AT=30 EL_SHOTS="80:e2_top" "$G" --path . --script res://tools/dev/exp1land_capture.gd`
(with a `[display]` 480 x 960, mode 0, in override.cfg).

## How it is built (for the next session)

- `exp_land.gd`: `KIT_BASE` (Expedition 1's values as defaults), `KITS` (1 = `KEEP_OUT` + `FILL`, as before),
  `kit(n)`, `has_kit(n)`, `for_run()` (any expedition with a kit), `use_kit(n)` (her pictures and the table into the
  instance: `pic`, `band`, `stop_band`, `row_y0`, `gate`, `keep_out`, `fill`, `fill_max`, `hedge_max`, `stop_k`,
  `dark_tint`, `dark_edge`, `clearing`). The layout code reads those instead of the constants (`depth()` and
  `_in_keep()` became instance functions). `print_of()` = a layout as text, for checks. `test_kits` (static) = extra
  kits for checks and captures only.
- `run_map.gd`: `_ld.pic` for the ground's size, `_ld.depth()`, the dark trail's tint and edge from the kit, the
  clearing's colour from the kit. Nothing else changed.
- `tools/cut_exp_kit.gd` (was `cut_exp1_kit.gd`): `EXP=<n>`, reads `art_src/exp<n>_kit/exp<n>_*.png`, writes
  `route/exp<n>/`. Per kit `CUT[n]`: `fill_at` (names on her filler sheet; none = `a1, a2 ...` by rows), `soft`, and
  `fill_key` ("lm" for Expedition 1's trees and bushes; "stop" by default, which keeps glows as light: Expedition 2's
  ember vents). The stop sheet uses Expedition 1's layout (`STOP_AT`). `tools/cut_exp1_kit.gd` is now this with EXP=1.
- `tools/dev/land_print.gd` (fingerprints), `tools/dev/keep_out_sheet.gd` (measuring zones),
  `tools/dev/exp1land_capture.gd` gained `EL_EXP` and `EL_TESTKIT`.
- Smoke `_check_landed_kits`: the table (every key, keep-outs are Vector4, every dark accent dark, every listed filler
  cut, Expedition 1's entry = its old constants), Expedition 1's layout and page fingerprints, every expedition 2-12
  without a kit keeps the board (and Expedition 3's page shows the board), Expedition 2 lands with its kit (its own
  once cut and entered; until then a stand-in kit that also proves the "no filler table" path). Checked to fail when
  Expedition 1's entry is changed or a kit is given to Expedition 3.

## Seen, not changed (Expedition 1 must stay exactly as it was)

- On `keep_exp1.png`, the three bottom zones (`232,1440`, `795,1440`, `945,1352`) sit about 80-100 px BELOW her
  painted stream and pond (around y 1230-1350); the pond on the left (x 200-450) has no zone. Filler can stand on
  that water. Moving the zones would change Expedition 1's layouts; a small fix for Rudy to say yes to.

## Not checked

- Expedition 2 with its real art (not painted yet): its zones, its gate's position, how the ember seams read on
  basalt, whether the clearing colour suits it.
- On a phone (nothing new is drawn; the same meshes and sprites).
- `modes_check` was not run (no rule or flow changed; the landed page for Expedition 1 lays out the same).

## Review (2026-12-05, second pass)

Checked again: Expedition 1's layout and page fingerprints were recomputed on the code BEFORE the change (0eaefaa)
and after it, with a second seed family of 200 runs that also covers which pictures load (landmarks, filler, pod,
mist): identical. Expeditions 2 and 3 keep the board, with the same layouts as before. A re-cut of Expedition 1 left
`route/exp1/` unchanged, byte for byte. Smoke passed on the builder's commit.

Fixed:
- **The cutter mis-cut a stop sheet that was not 1600 x 1600.** `STOP_AT` (and `FILL_AT`) were measured on her
  1600 px sheets. Her image tool also delivers 1024 x 1024 (her Expedition 1 pod came that size). Tried with
  Expedition 1's stop sheet scaled to 1024: three pieces got wrong names, five were "not found", and `_walls` stopped
  on an out-of-bounds error. The named middles now scale to the sheet's real size, so all eight pieces cut with the
  right names. A 1600 sheet is unchanged.
- **Smoke skipped Expedition 1's page fingerprint without saying so** when the page was not 800 px wide. It now fails.

Seen, not changed:
- **Expedition 2's start stop will be a stand-in.** The start uses `lm_drop`, which only Expedition 1 has (the stop
  sheet has no drop pad). On her real kit it will be the code-drawn disc and emblem. The smoke stand-in kit used
  `route/exp1/`, so it hid this. Luna needs a drop pad for each kit; there is no slot in the cutter for it yet.
- A filler sheet without names, cut at 1024 px, joined neighbouring pieces into one (Expedition 1's filler scaled
  down: one "piece" 916 x 489). On her 1600 sheet it cuts cleanly. Check the printed sizes after cutting her real sheet.

## Expedition 2 switched on (2026-12-05, Luna's kit)

Her kit (`art_src/exp2_kit/`): the ground (1024 x 1536: dark basalt, two lava rivers up the sides joining under an
obsidian gate, a broken ember ring above), the trail band (`exp2_trail.png`; `exp2_trail_v1_flat.png` is not used),
the filler sheet (2 basalt spires, 2 lit vents, 2 ember ferns, 2 obsidian shard clusters, 2 broken meteor rocks), the
stop sheet (Expedition 1's order) and a separate repaint of the works stop. The pod is Expedition 1's (shared).
Expedition 2 now lands; Expeditions 3-12 keep the board.

**What was done**
- **Cut** with `tools/cut_exp_kit.gd EXP=2`. Its `CUT[2]` entry names her ten filler pieces (`spire_a/b`, `vent_a/b`,
  `fern_a/b`, `shard_a/b`, `rock_a/b`, by where they sit on her sheet) instead of `a1 ... e2`.
- **The cutter's key failed on her dark pieces, and was fixed (no art touched).** Expedition 1's stop key counts as
  "body" only what is brighter than 90; almost all of her basalt and obsidian is darker, so the spires, shards, vents,
  the fortress, the gate's pillars and the pylon came out as pale see-through ghosts (the trail and clearing showed
  through the fight mounds in the first captures, the signal pylon was invisible). Then her landmark key split her
  stone into separate blocks along the black ink between them, each block keyed as a soft "small bit". Three dials,
  used by Expedition 2 only (`CUT[2]`: `body_dark`, `lit_t`, `close_r`): grey stone above 30 is body too; lit = above 10
  (her black is 0-5); and the clear outside cannot run down a line of ink thinner than 8 px, while what it cannot reach
  is inside the piece (`cut_exp1.gd _lm_outside_closed`). Her coloured haze (vent smoke, the gate's fire, the lantern's
  light) still becomes light on the ground. Her bright ferns keep Expedition 1's key (`plain`), so the gaps between
  the leaves stay clear. Every dial defaults to the old key: re-cutting Expedition 1 leaves `route/exp1/` byte for byte
  (git shows no change).
- **Works stop: her separate repaint is used** (`exp2_stop_works.png`: a stone block with a lamp, hammer, gear and
  anvil; cut by the new `"alone"` slot of `CUT[2]`). The sheet's works rock (a dark dome with a gear arch) is a dark
  heap at map size, easily taken for a fight mound; the repaint reads at once by its lamp, hammer and gear.
- **Keep-out zones** measured on `route/exp2/ground.png` (`captures_review/keep_exp2.png`): one zone over the wall,
  the gate and the ember ring (everything above y about 310), three over the lava's junction under the gate and its
  two arms, ten along the left river, eight along the right, one for the bright cracks on the right bank (x 870,
  y 850). The middle field is open, as she painted it.
- **The gate**: `Vector2(512, 400)`, not Expedition 1's `y 318`: on her picture y 318 is the lava pouring out of the
  gate. At 400 the boss stands on the basalt just below the junction; her fire-arch piece rises in front of her
  painted gate with the lava running out from behind it. The destination is unmistakable in every capture.
- **Filler table**: spires 92 / 86 wide (tall, open ground only), vents 76 / 70 and rocks 80 / 76 (medium), ferns 50
  / 46 and shards 52 / 48 (small, lining the trails). The vents stand in the open only: lining a trail, a lit vent read
  as a little fight mound (fewer of them now, the map is less dotted with orange).
- **Accent** as drafted: dark ash `Color(0.34, 0.29, 0.28)` with ember-orange seams `Color(1.0, 0.45, 0.08, 0.72)`. On
  her basalt the seams read clearly along every elite and boss trail (checked zoomed in); no change.
- **Clearing**: `Color(0.56, 0.53, 0.5)`, a soft ash patch. Expedition 1's cream, and a first paler ash
  `(0.8, 0.76, 0.72)`, both read as fog banks on the dark ground.
- **Stop sizes**: the signal pylon is thin, so it is drawn at 0.95 (the meadow's 0.78); the rest as Expedition 1.
- **Smoke**: `_check_landed_kits` now checks Expedition 2's REAL kit (it lands, a trail per link, ember seams, 20+
  filler pieces, the page is landed), plus: all eight stop pieces cut, and no stop on her lava over 60 runs.
  Expedition 1's layout and page fingerprints unchanged.

**Captures** (480 x 960, `captures_review/exp1land/`, git-excluded): `e2_s11_start`, `e2_s11_top`, `e2_s7_start`,
`e2_s7_top` (seeds 11 and 7, at the landing and at the gate), `e2_s11_stage2` (stage 3 of 3: the works, the healing
pool and the cache). Looked at: the gold and green trails read pale on the dark ground, the dark trails as ash bands
with orange seams; every stop reads by its shape (mound, nest spire, fortress, vault, pool, works block, pylon with a
flame, fire gate); nothing stands on the lava; the pod is the brightest thing at the landing.

**Seen, not changed**
- **The start stop is still the code-drawn disc** under the pod (no drop pad in her kit, as the review above said).
  It reads as a landing disc; Luna could paint a basalt drop pad.
- Her fight mound and her elite nest are both dark and lava-cracked; they part by shape (a dome / a spire in a nest)
  and by trail colour, but at a glance they are close. A note for Luna, not a code fix.
- Her stops sheet's own works rock is not used (her repaint is). If she prefers the sheet's, drop `"alone"` from
  `CUT[2]` and re-cut.

**Not checked**: a phone; `modes_check`; how an Expedition 2 run plays (the rules did not change).

**Review of the switch (2026-12-05)**: re-cutting both kits leaves route/exp1/ and route/exp2/ byte for byte; every cut
piece looked at on grey (solid stone, no ghosts; her ferns keep a faint ash patch at their foot, as painted). One
fault fixed: the keep-out zones left five gaps on her lava, found by sampling her orange on route/exp2/ground.png
(lava outside every zone, x 150-880): the left river's bend under its top arm (y 450-490), its right bank at y 790,
and the lower edges of the two arms beside the gate. Spires and vents stood with their feet on the lava there in 13
of 200 runs, and one stop came within 30 px. Five small zones close them (0 of 200 runs after). Smoke now also
checks her orange itself: no filler piece's foot on a lava pixel over 60 runs (with the gaps reopened it reports 5).
New captures `w_s3_*`, `w_s42_*`, `w_s99_*`, `fx_s11_*`, `fx_s99_top` (480 x 960): elite trails show their ember
seams, the fire gate is the clear destination, the pod is the brightest thing at the landing.

## Expedition 3 switched on (2026-12-05, Luna's kit)

Her kit (`art_src/exp3_kit/`): the DUSK ground (1024 x 1536: a violet crater floored with ash, its stone rim all round,
the glowing violet meridian seam just inside the rim, her gate in the rim at the top, ash dunes and small crystals at
the sides; `exp3_ground_v1_pale.png` is not used), the silver moon-sand trail band, the v2 filler sheet (2 dead crystal
trees, an ash dune, 3 moonstone fragments, a moonstone slab pile, a crystal cluster, a buried machine hand, a pair of
boulders, a scatter of crystal shards; `exp3_filler_v1.png` is not used) and the stop sheet (Expedition 1's order:
fight mound, elite crystal spire in a nest, champion fortress, cache vault / black-water pool, works rock with a violet
hammer, signal crystal pylon, broken gate). The pod is Expedition 1's (shared). Expedition 3 now lands; Expeditions
4-12 keep the board (smoke now checks Expedition 4's page for the board).

**What was done**
- **Cut** with `tools/cut_exp_kit.gd EXP=3`. `CUT[3]` names her eleven filler pieces (`tree_a/b`, `dune`, `slabs`,
  `moon_a/b/c`, `crystal`, `hand`, `boulders`, `shards`). Her stop sheet is 1600 x 1600 and fits `STOP_AT`: all eight
  pieces cut with the right names.
- **Two pieces of her filler sheet were one shape** (the small tree's twigs come within 40 px of the slab pile's dust,
  so the cutter's grown cells joined them: `tree_b` "not found", `slabs` 734 x 482 with the tree in it). New per-kit
  `fill_walls` (Rect2i on her sheet, scaled with it): two thin walls in the black between them. Now `tree_b` 299 x 354
  and `slabs` 527 x 199, each alone.
- **The key: Expedition 2's dark-stone rules, with one new dial for her violet smoke.** Expedition 1's key (body =
  brighter than 90) left her machine hand, the signal pylon's wooden tower, the gate's broken arch and the elite's
  nest as see-through ghosts (her metal, wood and shaded stone sit at 35-110). Expedition 2's dark rules (`body_dark`,
  `lit_t`, `close_r`) keep them solid, but count every grey pixel above 30 as stone, and her violet smoke is only about
  0.3 saturated (measured: the spire's haze and the pool's mist 0.26-0.37, 15-70 bright; her stone and nest twigs about
  0.1): the elite spire and the pool came out with a solid black smudge round them. New per-piece dial `grey_sat`
  (`{"stop_elite": 0.22, "stop_heal": 0.22}`): for those two, only a pixel under 0.22 saturated is grey stone, so the
  smoke stays light. Tried for every piece first: the gate's violet-cracked arch and the hand's blue-grey metal went
  see-through again, so it is per piece. Her dead trees keep Expedition 1's key (`plain`: the black between the twigs
  stays clear). Every dial defaults to the old key: re-cutting Expeditions 1 and 2 leaves `route/exp1/` and
  `route/exp2/` byte for byte (git shows no change). Every piece looked at on grey (`captures_review/exp3/`).
- **Keep-out zones** measured on `route/exp3/ground.png` (`captures_review/keep_exp3.png`) and on her seam's violet
  itself (its innermost pixel traced row by row): one zone over the rim and her gate across the top; ten small zones
  down each side of the seam's arc from the gate to y 560 (each reaching about 40 px inside the seam); a tall zone
  over the rim and seam down each edge and one in each bottom corner; her floor crystals and rocks at the sides (13).
  Then her violet sampled outside every zone (x 130-894, below y 270): four chips of crystal were missed (one had a
  boulder's foot on it in 1 of 60 runs); four tiny zones close them (0 violet pixels outside a zone; 0 of 400 runs).
  The middle of the crater is open, as she painted it.
- **The gate**: Expedition 1's `y 318` (not set in the entry). Her gate's mouth is at y 170 and the floor in front of it
  is open ash; at 318 the broken arch piece stands on the floor just below her painted gate, the boss's red glow
  between them, the seam's two arms meeting above it. The destination is unmistakable in every capture.
- **Filler table**: trees 104 / 92 (tall, open ground only), dune 112, slabs 104, hand 118 (open), boulders 92 (lines
  trails and open), moonstones 74 / 56 / 58 (open only), crystal cluster 62 and the shard scatter 92 (flat, lining the
  trails like gravel). First try had two moonstones lining trails: her white moonstones are the brightest pieces on the
  dusk floor and, beside a trail, read as little stops; now open ground only.
- **Accent**: a dusk-dark band `Color(0.26, 0.24, 0.34)` (darker than her floor, about (0.28, 0.27, 0.39)) with
  violet-white seams `Color(0.8, 0.8, 1.0, 0.95)`: brighter and colder (red = green, blue full) than her purple rim
  seam (about (0.53, 0.41, 0.72), brightest (0.83, 0.68, 1.0)). A first try at alpha 0.8 and a warmer lavender read as
  grey dust; this reads as cold silver edges (checked zoomed in).
- **Clearing**: `Color(0.58, 0.56, 0.66)`, a soft pale-ash patch.
- **Stop sizes**: as Expedition 1 (her pylon at 0.78 already stands tall).
- **Smoke** (`_check_land_exp3`): it lands, a trail per link, the violet-white accent (cold: blue full, red = green), a
  dark band darker than her floor, 20+ filler pieces of 11 pictures, all eight stops, the page landed; over 60 runs no
  stop in a zone; and, read off her ground itself, **no stop or filler foot outside the crater's floor** (per row, the
  innermost seam pixel on each side bounds the floor; rows above the seam's top are all rim) **and none with violet
  under it** (bright saturated violet: her seam and her floor crystals; her floor is at most 0.47 bright). Checked to
  fail: without the arc and crystal zones it reports 3 feet on violet; with the gate moved up to y 170 it reports 47
  on the rim and 22 on violet. Expedition 1's and 2's layout and page fingerprints are unchanged (200 seeds each,
  before / after: `2282441176` / page `1083695433`, `2342742585` / page `3601625473`).

**Captures** (480 x 960, `captures_review/exp1land/`, git-excluded): `e3_s11_start`, `e3_s11_top`, `e3_s7_start`,
`e3_s7_top` (seeds 11 and 7, at the landing and at the gate), `e3_s11_stage2` (stage 3 of 3: the pool, the works, the
cache), `e3_s3_stage1_mid`. Looked at: the gold and green trails read clearly as pale moon-sand on the dusk floor; the
dark trails are dark bands with cold silver-white edges, never like her purple seam; every stop reads by its shape
(dome, spire in a nest, fortress, vault, stone ring of black water, works rock with the hammer, pylon, broken arch);
nothing stands on her rim or seam; the pod is the brightest thing at the landing. Also: `captures_review/keep_exp3.png`
(the zones), `captures_review/exp3/fill_sheet.png`, `stop_sheet2.png` (her pieces on grey), `z_dark.png`,
`z_elite.png` (dark trails zoomed).

**Seen, not changed**
- **The elite spire and the signal pylon are both tall violet crystals.** They part by their base (a twig nest / a
  wooden tower) and by trail colour (dark / green), but at a glance they are close. A note for Luna (a different
  signal shape, or a non-crystal beacon), not a code fix.
- **The start stop is still the code-drawn disc** under the pod (no drop pad in her kit, as for Expedition 2).
- Her fight mound's grey reads well; her cache vault has a green-yellow crack (as painted), the only non-violet light.

**Not checked**: a phone; `modes_check`; how an Expedition 3 run plays (the rules did not change).

**Review of the switch (2026-12-05)**: re-cutting all three kits leaves route/exp1/, route/exp2/ and route/exp3/ byte
for byte (git shows no change); every Expedition 3 piece looked at on grey and as its alpha: all solid (the hand, the
pylon's tower, the nest, the arch; her trees keep clear gaps between the twigs; only the spire's and the pool's smoke
is soft, as meant). Her violet sampled on route/exp3/ground.png outside every zone (x 130-894, below y 270): none
above 140 bright, but one chip at 125-140 was open: her small pebble pile on the left (x 100-185, y 975-1015, two
lilac pebbles). Moonstones and a tree stood on it in 5 of 400 runs. One small zone closes it
(`Vector4(145, 995, 46, 24)`): 0 of 1000 runs after (no stop body near violet, no filler base over it). Smoke now
reads her violet down to 125 under every foot, and checks her ground itself, whatever the seeds: no violet pixel above
125 within reach (x 130-894, below y 270) outside a zone (with the new zone removed it reports 1; the 60-run foot test
alone did not catch it). New captures `rv_s23_*`, `rv_s58_*`, `rv_s91_*` (start and top, 480 x 960) and
`rv_s58_step2`: the moon-sand trails read clearly, the elite and boss trails are dark bands with pale lavender edges,
unlike her magenta seam; nothing on her rim or seam; the broken arch under her gate is the clear destination. Seen,
not changed: at map size her works rock (a grey stone platform with a violet hammer) sits close to her fight mounds
(grey domes), as the spire and the pylon do; a note for Luna.
