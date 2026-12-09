# REVIEW: the bottom bar, refined once for every page (night of 8-9 Dec 2026, key "navbar")

DESIGN-DECISIONS.md H7 (approved 8 Dec): "the bottom bar refined once for the whole game, not for Home alone".
The outside reviewer called the bar the largest remaining visual inconsistency: cyan light, heavy gradients and a
raised centre icon left over from the older interface. This pass moves it onto the same matte kit as the cards.

It is a look-only change. No number, price, reward, unlock or rule changed. Every tab does what it did, in the same
order. Nothing is saved differently, so old saves work as before.

## What changed

| | Before (the floating crystal) | Now (the matte bar) |
|---|---|---|
| Surface | deep blue glass, a top-to-bottom gradient, diagonal facets | one flat panel colour, the same as the cards (T_PANEL) |
| Edge | a lit cyan rim and a cyan glow round the whole bar | the kit's one thin border (T_BORDER), no glow |
| Open tab | a raised round bump breaking the top edge, a pool of cyan light, a streak of light when it moved | a soft "selected" seat behind the tab (the same fill as a selected pill, e.g. Standard / Elite) and a short selection-blue mark on the top edge |
| Open tab's name | cyan with a glow; BATTLE in gold with a glow | plain white kit text, no glow. No gold: gold stays the page's one main button (FIGHT) |
| Open icon | rode 10 units up into the bump | sits 2 units higher only, inside the panel |
| Sides | 10 units from the screen edge | 16 units: it lines up with the cards and the FIGHT button |
| Moving between tabs | a springy slide with an overshoot and a stretch | the seat and the mark glide across with no bounce (0.3 s, the game's standard curve) |
| Battle open | a ring of light breathing out of the bump every few seconds | nothing: the bar is still |

What did NOT change:
- Luna's five icons: same pictures, same order, same sizes, same little moves when tapped and while open.
- Only the open tab shows its name (as you approved on 7-8 Dec).
- The red dots: same places, same meaning.
- The bar's height (90 units of layout, the pages end exactly where they did) and the phone's gesture-bar handling.
- Touch areas: each tab is 56 x 56 or more (the touch audit found 0 controls under 50 on 48 screens).
- The bar never reads the screen behind it (the phone no-blur rule). The new bar also never animates by itself, so
  a still screen can rest (a little kinder to the battery than the old one).
- The open icon's slow float: kept, and still off under Reduce motion and Battery saver.
- Reduce motion: the mark now simply appears on the tapped tab (no glide). Before, the bar's slide ignored it.

One small thing moved to make room: the names sit 4 units lower than before. Without the bump the open icon no
longer rises out of the way, and the letters ran over the bottom of the bigger icons (your note of 2 Dec). The gap
between icon and name grew by 4 and the bottom padding shrank by 4, so the bar's total height is the same.

The Battle icon's tap ripple (a ring that spreads from the target) is now the kit's selection blue instead of hot cyan.

## Switching back

`nav_dock.gd`, one line: `const MATTE := true`. Set it to `false` and the floating crystal is back exactly as it
was (its shader file `nav_crystal.gdshader` was not touched). For a quick look without editing: run with the
environment value `NAV_MATTE=0`.

## Pictures

In `captures_review/navbar/` (also copied to the main folder's `captures_review/navbar/`):
- `before_960/` and `after_960/`: Home, Store, Heroes, Modes, Quests (`navfinal_<page>.png`), six frames of the glide
  from Store to Quests (`navfinal_slide_1..6.png`), and the bar alone at twice the size in `navfinal_bars/`.
- `before_800/`, `after_800/`, `before_1100/`, `after_1100/`: the same set at the short and the tall screen.
- `campaign_after_960.png`: Campaign is a full page of its own and has NO bottom bar (before and after), so there is
  nothing to compare there.

I looked at every after picture: nothing overlaps, no text is cut, nothing sits under the bar, at 800, 960 and 1100.

## Checks

- SMOKE OK, with a new "navbar" block (the bar's height, the 16 margins, the kit colours, five tabs 50 x 50 or more
  in order, names inside the panel and under their icons, only the open name showing, the glide ending on the tapped
  tab, Reduce motion, and that the old look is still there behind the constant).
- Touch audit: 0 small controls on 48 screens.
- MODES check: see the hand-over line (it runs last).

## NOT checked

- A real phone. Everything was seen on the PC at 480 x 800 / 960 / 1100. Not seen: the bar above a real gesture strip,
  how the glide feels under a finger, the bar on a screen with strongly rounded corners (it now ends 6 units above
  the screen bottom instead of 10).
- Battery saver and Reduce motion were checked by the test, not looked at in pictures.
- The old look behind `MATTE := false` was not re-captured after the change (the test checks its rectangle and that
  its shader is still in place).
- Full-page screens without the bar (Campaign, Settings, Lab, and so on) are untouched.

## For Rudy to decide (not built)

1. **Floating panel or docked bar.** I kept the bar as a floating rounded panel (now matching the cards). The other
   common choice is a bar docked edge to edge with only a line on top. That would change the bar's silhouette on every
   page, so it is yours to choose. Say the word and it is a small change.
2. **Icons painted for the glass.** Luna's icons carry their own cyan rings and glints (the Battle target, the Modes
   orbit) because they were painted for the glowing bar. They read fine on the matte panel, but a calmer repaint of
   the five (same designs, matte finish) would finish the job. That is a Luna brief, not code.
3. **A little more air.** The open icons are large for the panel (the Battle icon fills it almost top to bottom). Either
   the icons shrink by about 8% or the bar grows by about 6 units. Both change sizes you know and the bar's height
   touches every page's layout, so I left them alone.
4. **The open name's colour.** It is plain white now. If you miss the gold BATTLE under the target on Home, it can
   come back for that one tab, but it then competes with the gold FIGHT button right above it.
