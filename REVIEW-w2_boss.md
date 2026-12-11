# REVIEW w2_boss: bosses speak before they strike (11 Dec 2026, overnight)

PREMIUM-PLAN B2, AUDIT-au_fight.md findings 1, 2, 4 and 7. Branch: worktree-wf_1e40cc0e-01b-1 (built on m487e).
LOOKS ONLY. No attack is longer, shorter, stronger or more frequent; no number of the fight changed.

## What changed, in plain words

1. **The boss's body tells what is coming.** Every boss already had an "open" pose (claws wide, plates out, arms
   apart, the furnace mouth ajar, the Sentinel's shields parted, the Wrecker's claw arm lowered) that she only took
   while laying her brood or at a health mark. Now that same pose follows her real warning:
   - before a fan, a burst, the Hive Mother's poison, the Caldera's lava rain, the Smelter's gout: she opens through
     the 0.6 s warning that was already there, and snaps shut (in 0.1 s) on the frame the shot leaves;
   - before her own move (slash, spiral, spokes, sweep, beam, pincer, the Stormheart's balls): she opens through the
     0.6 s warning and STAYS open through the move's own wind-up, then shuts as it fires (for a quick volley she
     stays mostly open while it pours; the Sentinel stays open while the beam burns);
   - the aimed mark: she leans in a little while the mark follows the hero, opens fully the moment it stops, and
     shuts as her shots leave;
   - the Wrecker had NO warning at all before its fan of three rivets (it throws one every 2.2 s while it sweeps the
     sky). Its claw arm now lowers in the last 0.6 s of its own clock. The clock itself is untouched;
   - she also brightens a little (10%) at the top of a wind-up: she "charges".
   The Thornwing keeps its own rear (it already did this). Nothing new is painted: Luna's pieces are only turned and
   moved as far as her own open pose already goes.
2. **A boss being shot no longer flashes white and pumps.** Before: every hit made her 16% smaller and 2.8 times as
   bright for a tenth of a second, so a boss under steady fire was a bleached, throbbing shape (see the Sentinel and
   the Stormheart in the "before" rows). Now: at most one small pulse every quarter of a second, 3% smaller and a
   fifth brighter, with a soft light in her colour that peeks out round her rim. Ordinary bugs keep their full blink.
   A health mark keeps its own big moment (from the c2b work).
3. **Warning marks are thicker and brighter.** Every boss warning stroke is drawn with a thicker pen (lines at least
   2 px, was 1 to 1.6; rings at least 2.5 px, was 1.4 to 2) and a little brighter; the two families that came out
   dark maroon (the Hive's pink, the Sentinel family's red) are lifted a third of the way toward white. Same shapes,
   same places, same times; still hollow.
4. **Rook's beam ring is off bosses.** His beam building up drew a large hollow cyan ring round the whole boss for
   the whole fight (hollow light is the shape kept for danger). On a boss it is now a small soft light on her body
   that brightens as the beam builds. On ordinary bugs the ring stays (it is small there).

Where: battle.gd, the `W2_BOSS` block (after `_draw_boss_warn`), plus three small hooks in `_draw_enemy` (the hit
reaction), one in `_draw_elem_signs`, and the three calls of the boss warning (now `_w2b_warn`, which draws
`_draw_boss_warn` and then thickens its strokes). enemy_rig.gd was not changed: its `posture` already does the pose.
Switch: `SIM_W2B=0` puts the old look back (that is how the "before" pictures were taken, from the same build).

## Checked

- **Looks only, measured:** the seeded real-fight trace (tools/dev/rv_fight_trace.gd, Rook, seed 1, 20,000 frames
  = 5.5 minutes each, which reaches and fights the boss) on stages 10, 20 and 30 printed the SAME 68 lines, letter for
  letter, before and after. (One trap avoided: a boss's hands are measured at the size she is drawn at, and her shots
  leave from her hands, so a smaller flinch would have moved where her shots start. Her hands are still measured at
  the old flinch size; only the picture changed.)
- SMOKE OK (0 failures), with a new last block `_check_w2_boss` (timings unchanged, the pose only reads timers, each
  kind of attack opens her, release speed, the hit pulse cap, the hands' size, the pen).
- MODES OK: 78 of 78 (tools/dev/modes_check.gd, run alone, on the final code). The trace was run again on the final
  code too: still identical on all three stages.
- Pictures of all twelve, in a real fight (tools/dev/w2_boss_shots.gd; `sh tools/dev/w2_boss_sheets.sh` makes all of
  them): captures_review/w2_boss/sheets/s05.png ... s60.png. Top row BEFORE, bottom row AFTER; columns: at rest,
  0.35 s into the warning (tell_a), the last frames of the wind-up (tell_b), four frames after the shot (release),
  the aimed mark stopped (mark). Singles in captures_review/w2_boss/before and /after.
  Clearest: s60 (the Sentinel no longer bleached, shields part in the tell), s50 (the Stormheart's core keeps its
  detail; arms wider in the tell), s10 (the Hive Mother's claws open and close; no ring round her).

## NOT checked

- A phone. Everything is a PC window at 480 x 960. Whether the pose change reads at a glance on a phone in sunlight
  is the real test.
- The motion itself, played: the pictures are single frames. Nobody has watched the open-and-snap in a live fight.
- Reduce motion / Battery saver: the hit pulse then has no shrink and no rim light (only the small brightening). The
  wind-up pose still opens, because it is the warning itself (like the warning rings, which also still close). If
  Rudy wants the body to stay still under Reduce motion, it is one line.
- Horde, Boss Rush pairs, Expedition boss fights: same code path, not captured.
- The Thornwing's wall / gas: being rebuilt by another task; its marks were left alone.

## Fairness of each tell (measured, nothing changed)

Rule (ChatGPT): the tell must be at least 0.3 s to react + the time to reach safety at normal hero speed.
"Normal speed" = the autopilot's slide, 420 px a second (336 to 525 by the hero's build; a finger moves him as fast as
the thumb). Distances from the pictures: the hero flies at y 586; a boss fires from y 290 to 480 (BOSS_LOW).
"Tell" = from the first thing you see to the first moment it can touch you.

| Boss / attack | What you see first, and how long before it can hit | Safety needs | Passes? |
|---|---|---|---|
| Every boss: AIM mark | mark follows 0.8-1.15 s, stops, 0.3 s, shots at 470 px/s: 0.57 s (Sentinel, closest) to 0.9 s after it stops | step ~22 px off the mark: 0.35 s | Yes (thinnest margin: Sentinel and Stormheart, 0.2 s) |
| Every boss: FAN | 0.6 s glow + shots at 135 px/s (about 2 s) | ~70 px to a gap: 0.47 s | Yes |
| Every boss: BASE | aimed at the dome; the hero cannot answer it | - | Not a dodge (audit finding 6; a rule for Rudy) |
| Thornwing (5): spines | 0.6 s + 0.65 s rear + 1.6 s flight | ~35 px into a gap: 0.38 s | Yes |
| Hive Mother (10): poison | 0.6 s + glob at 112 px/s (2.4 s) | ~30 px: 0.37 s | Yes |
| Wrecker (15): rivet fan | NOTHING before the shots (before this task); shots at 190 px/s, 1.3 s flight. Now the arm lowers 0.6 s before | ~35 px: 0.38 s | Yes, on flight time alone; it had no tell |
| Salvage Queen (20): sweep | 0.6 s + 0.6 s glow + rivets at 215 px/s (0.9 s) | rake follows him; ~20 px from each rivet | Yes on time; which way it rakes is still not shown |
| Smelter (25): gout | 0.6 s + clumps at 105-195 px/s (1.5 s fastest) | ~60 px out of the clump: 0.44 s | Yes |
| Caldera (30): lava rain | 0.6 s + 120 px/s (1.9 s) | ~45 px to a gap: 0.41 s | Yes |
| Refractor (35): spiral | 0.6 s + 0.5 s + 135 px/s (2.6 s) | between shards | Yes |
| Monolith (40): slash | 0.6 s + 0.7 s ghost crescent + 175 px/s (about 1 s); later slashes 0.6 s + flight | 82 px out of the crescent: 0.5 s | Yes |
| Tempest (45): spokes | 0.6 s + 0.7 s + 150 px/s (2.3 s) | spokes are 60 degrees apart | Yes |
| Stormheart (50): balls | 0.6 s + 0.9 s growing + 165 px/s (0.76 s) | ~25 px (35 for the big one): 0.36-0.38 s | Yes |
| Overseer (55): pincer | 0.6 s + 0.7 s; second pair 0.45 s + 290 px/s (0.9 s) | first pair: stay still; second ~22 px: 0.35 s | Yes |
| Sentinel (60): beam | 0.6 s glow + 0.9 s start line; the beam is instant | worst case (hero just inside the start line): out past it, ~20 px, 0.35 s, with 0.95 s; or across, ~70-130 px, 0.47-0.6 s | Yes on time; which way it sweeps and where it stops are still not shown (audit finding 3) |

All pass on time. Two pass only on time while hiding the direction (Queen sweep, Sentinel beam): those are look fixes
for later (a direction cue on the warning), no timing change needed.

## for Rudy

- The Wrecker throws a fan of three rivets every 2.2 s with no warning of its own (only its new arm pose now). Give it
  the same 0.6 s warning as every other boss? (That is a timing rule: your yes.)
- Under Reduce motion, should the boss's body still open with the warning (as built: it IS the warning), or stay still?
- The aimed mark on the closest bosses (Sentinel, Stormheart) has the thinnest margin: 0.57 s from the stop to the
  shots against 0.35 s needed. Fair today; worth watching if bosses ever hover lower still.

## for Luna (nothing blocks this build)

- Each planet boss's own "wind-up" painting would make the tell richer than turning her existing pieces (PREMIUM-PLAN
  D: Hive Mother first). Her list of the twelve signature moves (BRAINSTORM-2026-12-10.md) is the brief; today the code
  only opens the pieces that already move (claws, arms, plates, shields, the Smelter's mouth, the Wrecker's arm). The
  ones that cannot show their signature move with existing pieces: the Hive Mother's egg clusters pulsing and wings
  spreading (her wings are one picture), the Caldera's chest seams, the Monolith's crown shards, the Sentinel's lens
  dilating, the Overseer's ring spin. Ask per boss: "<boss>_windup.png, the whole boss at the top of her wind-up, same
  size and angle as <boss>_whole, plain black background".
