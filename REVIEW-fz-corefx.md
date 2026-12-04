# Core tap: fixes after the review (freeze cycle, LONGEVITY-MAP.md)

2026-12-04. Six fixes to the core-tap merge (REVIEW-fz-core.md). Not on a phone yet.

## What changed
1. **A cancelled touch is not a tap.** The core sits just above the phone's gesture bar. When the phone takes a touch away (a home/back swipe, the notification shade, a palm), the game used to fire both layers and spend both timers. Now it ignores that touch.
2. **The lesson comes back once for old saves.** Your phone's save already took the old lesson, which pointed at the bottom-left button. That button is gone, and nothing pointed at the core.
   - The lesson is now remembered under a new name ("core_taught").
   - A save that took the old lesson sees it once more in its next Standard campaign fight, on any stage. There is no rush of scouts. It waits until the hero's move is ready and 4 bugs are in the sky. Then the world slows and Luna's hand points at the core.
   - New players get the stage-1 lesson exactly as before.
3. **Starfall's small version is smaller.** It fires on the normal 70 s wait, while the full Nova Burst waits about 154 s. Its numbers are now divided by that difference (2.2):

   | Starfall buildings | Boss health lost a minute, before | After | Other bugs lose each tap, before | After |
   |---|---|---|---|---|
   | 2 | 3.2% | 1.5% | 10% | 4.5% |
   | 3 | 6.4% | 2.9% | 20% | 9.1% |
   | 4 (full Nova Burst) | 5.8% | 5.8% (unchanged) | all cleared | all cleared |

   So the fourth building is a step up again. The 3-building version is also well under Gold Rush's full power (25%).
4. **Two rings you can tell apart.**
   - The outer (base) ring is always gold: dim gold while it fills, bright gold when ready. It no longer takes the colour of the Pod 1 building. Before, Rook's cyan ring and a cyan base ring looked the same.
   - A Solar hero (Ember, Blaze) has a gold element colour, so his inner ring turns flame orange.
5. **Gold always means the base.** Before stage 7, a ready hero move made the core breathe gold. Now it glows steadily in the hero's colour, the same as from stage 7 on. The bright breathing gold glow only comes when both layers are open and both are ready.
6. **Core tab words.** With Pod 1 empty and 2-3 buildings of a theme, the card said "Plain pulse: no extra" and then "+ Bastion Burst, strong". Now it shows only the bonus line.

## Checked
- The quick check passes (SMOKE OK), with new checks in their own block (one per hero for the ring colour):
  - A cancelled touch, and a cancelled touch followed by its mouse copy.
  - Starfall: 2 < 3 < full, against a boss, and under Gold Rush against a bug.
  - Every hero's ring colour is apart from the base's gold.
  - The glow rule and the new lesson key.
- The long check passes: MODES OK, 78 of 78.
- The lesson test passes on stage 1 (new save), and again in a new mode: an old save on stage 4 is taught once on the core and remembered.
- Pictures in the scratchpad folder fz_caps/corefx:
  - rings_rook_none_hero_base_both.png: the four states for Rook with Pod 1 empty (the case the review showed as two cyan arcs)
  - rings_ember_solar_hero_base_both.png: a Solar hero (flame inner ring, gold outer)
  - rings_early_stage3_none_hero.png: stage 3, the hero ring alone; ready = a cyan glow, not gold
  - tap_sequence.png: one tap, the hero bursts and the pulse rolls from the core
  - coretab00000059.png: the Core tab, Pod 1 empty + 3 Fortress (no "no extra" line)

## NOT checked
- Not on a phone: the gesture-bar cancel was tested with made-up touch events, not a real swipe.
- The lesson picture itself did not change, so it was not captured again. The re-teach on a later stage was checked by the test only, not seen.
- Starfall's smaller numbers were not run through balance_sim (the big balance pass will).
- No picture is missing for Luna.

## Question for you
- The base ring is now always gold (dim while filling). Is that clear enough on your phone, or would you like Luna to paint a small base sign in the middle instead?
