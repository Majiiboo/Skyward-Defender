# REVIEW: the check of the new bottom bar (night of 8-9 Dec 2026, key "rv_navbar")

This is the second look at the "navbar" work before it is merged. The full story of the change is in
REVIEW-navbar.md; its last section ("Review") holds this check in detail. The short version:

**Verdict: keep it.** The bottom bar is now the same calm matte panel as the cards on every page. It is a look-only
change: no cost, number, unlock, reward or rule changed, every tab does what it did, old saves load as before.

## Before / after

| | Before | After |
|---|---|---|
| Surface | blue glass, gradient, cyan rim and glow | one flat panel colour with one thin border |
| Open tab | a raised bump with a pool of light | a soft seat behind the tab and a short blue mark on the top edge |
| Open name | cyan with a glow (BATTLE gold) | plain white, no glow; FIGHT is the only gold on Home |
| Sides | 10 units in | 16 units in, lined up with FIGHT and the cards |
| Height, order, icons, dots, touch areas | | unchanged |

Pictures: `captures_review/navbar_final/` (old look left, new look right): each of Home, Heroes, Store, Modes, Quests
at 480 x 960, Home at 800 and 1100, the bar alone at twice the size, the glide, and Campaign (which has no bottom
bar; its picture is covered by the commander's story sheet).

## What I changed

One small thing: the bar asked a system setting several times every frame whether the matte look is on; it now asks
once. Nothing visible.

## Checks

SMOKE OK (0 failures). Touch audit at 960 and 800: 0 controls under 50 x 50 on 48 screens. MODES OK: 78 of 78.

## NOT checked

A real phone (the gesture strip, rounded screen corners, the glide under a finger). Reduce motion and Battery saver
in pictures (the tests cover them). Not pushed, no build number change.

## To switch back

`nav_dock.gd`: `const MATTE := true` to `false`. The old glass bar comes back exactly as it was.

## For you to decide (not built; from the builder, I agree with all four being yours)

1. A floating rounded panel (as built) or a bar docked edge to edge.
2. A calmer repaint of the five icons by Luna (they still carry cyan rings painted for the glass bar).
3. A little more air: icons about 8% smaller, or the bar about 6 units taller (both change sizes you know).
4. BATTLE's name in gold again on Home (it would compete with the gold FIGHT button).
