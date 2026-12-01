# No plain surfaces: what was built, where it applies, what is left

Branch: `worktree-agent-a7bb0b122b73a331c`. Design bar rule 7 (Rudy, 2026-11-30: "I don't like plain
backgrounds... give it some bounce... simple stuff, but enough to not make it look plain").
Before / after pictures, side by side: `captures_review/surfaces/` (eight sheets, before on the left of each pair).

## 0. FOR OTHER BUILDERS (rewards, pods, expedition): the helper names

Everything is in `ui_kit.gd`, at the very end (section "NO PLAIN SURFACES").

**You usually call nothing.** A hook (`UIKit.surface_hook`, installed by `flow.gd` at start) looks at every
control as it is added and gives it its recipe:
- every `PanelContainer` / `Panel` whose box is a flat box (`UIKit.box`, `glass`, `pill`, `panel()`, `popup_panel()`,
  or your own `StyleBoxFlat`) -> the **card** recipe; a rounded-top box with square bottom corners, or a pop-up
  panel -> the **sheet** recipe;
- every dark, card-sized `Button` (48 px or taller), `UIKit.tile`, `teal_button`, `sub_tabs` -> the **card** recipe;
- every dark see-through full-screen `ColorRect` or text-less `Button` (the dim behind a pop-up) -> the **dim** recipe.

**The colour of what the card holds:** give the box a coloured border, as pages already do
(`UIKit.box(fill, Color(rarity_col, 0.4), 18)`): the card then glows faintly in that colour. No coloured border = a
cool neutral light. Colour still only means something (gold = act now, cyan = selected, rarity, element).

By hand, when the hook cannot know:

| Call | What it does |
|---|---|
| `UIKit.surface(node, accent, kind)` | give `node` a recipe now. `kind`: `"card"` (default), `"sheet"`, `"dim"`, `"moment"`, `"page"`. `accent`: a colour, its alpha = how much of it (0.6-0.8 is right; `UIKit.SURF_NONE` = neutral) |
| `UIKit.accented(stylebox, accent)` | tag a `StyleBoxFlat` with an accent that is not its border colour; returns the box |
| `UIKit.dim_rect(strength)` | the dim behind a pop-up, ready made (a full-screen `ColorRect`) |
| `UIKit.moment_bg(accent, at)` | the full-screen back of a reward / unlock moment, lit in `accent` at `at` (0..1 of the screen, default the picture spot `Vector2(0.5, 0.34)`); the light breathes slowly |
| `UIKit.page_bg(accent)` | the body of a page that shows no wallpaper |
| `UIKit.sheet(host, {..., "accent": colour})` | the standard sheet takes its light from `accent`, else from `pic_col` |
| `UIKit.sheet_frame(host, on_close, accent)` | the bare sheet, same |
| `UIKit.flat(node_or_stylebox)` | leave this one alone |
| `UIKit.SURFACES` / `UIKit.DIM_BLUR` | the two master switches (constants) |

A reward screen: `layer.add_child(UIKit.moment_bg(rarity_col))`, then your cards with a `Color(rarity_col, 0.4)`
border. That is all.

One thing to know: the recipe is a material on the control. A control that draws its OWN flat shapes in `_draw`
(not text, not pictures) gets the recipe on those shapes too. If that looks wrong, `UIKit.flat(node)`.

## 1. The recipes (one per kind of surface)

All are a few lines of shader laid over the flat box the control already is. The box keeps its crisp rounded
edge, its border and its shadow; text and pictures drawn by the same control are not touched.

| Surface | Recipe |
|---|---|
| Card / tile | a little lighter toward the top, deeper toward the foot; a soft pool of light under the top edge; a hairline of light on the top edge; the light takes the accent colour |
| Chip / pill / dark button (under about 40 px tall) | the gradient and the lit top edge only (no pool: too small to carry one) |
| Sheet / pop-up | the card recipe, plus very faint fine diagonal lines (about 2% strength) that fade out down the sheet |
| Dim behind a pop-up | the page stays VISIBLE but pushed back: softened (a ten-tap blur), a fifth of its colour drained, tinted navy with a blue-lit middle and a darker rim. Not a flat black sheet |
| Moment / reward (full screen) | navy at the top to near-black at the foot, one pool of light in the accent colour behind the picture, the faint lines in the top half; the pool breathes very slowly |
| Page body with no wallpaper | the same as a moment, the light at the top edge, nothing moves |
| Screen-change veil (`flow.gd`) | the page recipe instead of a flat navy |

Bright fills (gold button, white tab pill, mint FREE) keep their colour: the recipe steps aside on anything
bright, so the main button stays the flattest, brightest thing on the screen.

## 2. Where it applies

Through the shared helpers and the hook, with no change to the page's own code:
Heroes (hero, base, drone tabs and their sheets), Store, Quests, Modes, Campaign (its sheets and bars),
Research Lab, Forge (tabs, part tiles), Star Chart, Season, Settings, every `UIKit.sheet` / `confirm` / `toast`,
the Commander's hint card and speech box, What's New, Welcome back, the Elements chart, legal sheets, the Daily
spin sheet, the "where to get it" sheets, the hero-cards sheet, and in the fight: pause, leave-the-stage,
card pick (the dim and the info box; the cards themselves already had their own gradient), supply pick,
the win and loss cards and their loot tiles.

Edited by hand (one line each):
- `moment.gd`: the unlock moment's back is `UIKit.moment_bg(colour)`.
- `gear.gd`: the Ascend moment is lit in the new rank's colour; the weapon page body is lit in the hero's
  element; the hero card glows in his rarity (Common = neutral).
- `flow.gd`: installs the hook; the veil.
- `ui_kit.gd`: the tab strip, sub-tabs, dark buttons, tiles (accent = the tile's colour), the sheet.

`battle.gd` was NOT edited: its menu surfaces are picked up by the hook. Nothing in the fight's HUD changed.

## 3. What I left, and why

- **Home**: it is almost all wallpaper and Luna's art; the few pills picked up the chip recipe. Nothing else to do.
- **Gold, mint and white fills**: left flat on purpose (Rudy's 2026-11-09 call: flat gold, no dark lip).
- **Outline buttons** (Back, Close, Later): an outline has no surface.
- **Campaign trail** (`stage_map.gd`): the stage plates and the trail card are drawn by hand inside the map's
  own `_draw`, together with everything else on the map. The lead is rebuilding that page; I did not touch it.
  Its sheets and its dim do get the recipes.
- **Forge machine, Star Chart sky, nav dock**: Luna's painted art is the surface. Left alone.
- **`chest_reveal.gd`, `rewards.gd`, the pod cards in `store.gd`, `run_map.gd`, `runs.gd`**: not edited (other
  builders). They still get the card / dim recipes from the hook like every page; see section 0 to pass a colour.
- **Progress bar tracks, the red dot, the E badge**: too small to carry anything.

## 4. Performance (PC, GL Compatibility, 480 x 960 window, vsync off, 240 frames, `tools/dev/surface_capture.gd SURF_PROBE=1`)

| Screen | Draw calls before | after | Frame before | after |
|---|---|---|---|---|
| Home | 404-408 | 407 | 3.6-4.1 ms | 4.1-4.2 ms |
| Quests (a list page) | 158 | 158-159 | 1.05-1.28 ms | 1.10-1.41 ms |
| Store | 134 | 135 | 1.04-1.18 ms | 1.28-1.29 ms |
| Heroes | 255 | 255 | 3.6-3.9 ms | 3.9-4.1 ms |
| Home + a sheet open | 440 | 441 | 4.14 ms | 4.10 ms |
| Store + a confirm open | 146 | 145 | 1.75 ms | 1.30 ms |

Draw calls did not change (the recipe rides on the draw the box already made; no extra texture, no extra
layer). Frame time moved by 0.1-0.2 ms on this PC, which is inside the noise of the run (about ten other
Godot processes were running on the machine at the time). No script runs per frame: materials are made once
and shared (one per recipe and accent colour).

The one part with a real cost is the dim's blur: while a pop-up is open the screen is copied once a frame and
read ten times per pixel. On this PC it does not show. On a phone it is the thing to watch (see section 6).
Battery saver switches the blur and the breathing light off (the dim is then a tinted gradient).
(`REVIEW-performance.md` has no menu numbers to compare with: its baseline is the fight. `perf_probe.gd` only
measures the fight, so the menu numbers above come from the small probe in `surface_capture.gd`.)

## 5. How it was checked

- Before and after pictures of 27 screens, two rounds of look-and-fix (round 1: mint FREE buttons went dark at
  the foot, fixed by leaving bright fills alone; round 2: the diagonal lines could be read on the moment and the
  sheet, cut by a third; side squares on the Heroes page were still flat, the hook now takes buttons from 48 px).
- A plain frame of a running fight, to see that the HUD did not change: it did not.
- One confirm under battery saver: the page behind is tinted, sharp, no blur.
- `tools/dev/smoke.gd`: SMOKE OK before every commit.
- The tools stay in the repo: `tools/dev/surface_capture.gd` (a sheet / confirm / toast / What's New over any
  page, and the small draw-call probe).

## 6. NOT checked

- **Nothing was seen on a phone.** Two things can only be judged there: (a) how strong the depth reads on his
  screen (a phone's black is deeper than a PC window's, so it may read stronger or weaker than in the pictures);
  (b) what the pop-up blur costs on his phone. If a sheet opens with a stutter, set `UIKit.DIM_BLUR` to false:
  one word, and the dim becomes a tinted gradient with no screen copy.
- Motion was not seen moving (the breathing light on a moment, a dim fading in), only still frames.
- Battery saver was checked for one screen only (a confirm).
- The long test `tools/dev/modes_check.gd` was not run (it is headless; the hook and the materials are off
  without a window, so it would test nothing of this work).
- Pages I had no way to open in a capture: Expedition map, Boss Rush / Horde sheets, the Daily spin, the pod
  opening, Welcome back, the ad stand-in. They are built from the same boxes, so they should match; not seen.

## 7. For Rudy to decide

1. **How much bounce.** I kept it on the quiet side: a stranger should feel the pages are richer without being
   able to say what changed. If on the phone it reads too timid, the strength lives in four numbers in the card
   shader (top of the "NO PLAIN SURFACES" section): say "stronger" and it is a two-minute change everywhere.
2. **The blurred page behind pop-ups** (pictures `5_popups.png`, `7_fight.png`): keep it, or tinted only?
3. **Gold cards on Quests** (ready to claim) now glow gold from the top (`2_store_quests.png`): this follows
   "ready things glow". Five ready at once is a lot of gold; keep, or glow only the first?

## 8. Pictures wanted from Luna

None. Everything here is gradients, light and a faint line pattern; no surface needed a painted texture.
