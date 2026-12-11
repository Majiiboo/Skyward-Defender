# REVIEW-nightui: Luna's socket ring and the sleeping core's standby light (11 Dec, night)

Two of Luna's night pieces are now in the game. Looks only: nothing in the fight's rules, numbers or timing changed.
Nothing of hers was redrawn. Her pictures were keyed (black made see-through), trimmed, scaled, placed, faded and, for
the ring, cut in two along its long middle.

## What you will see

1. **The empty pad on the Base page sits in Luna's socket ring.** Before, the pad that asks for your first building
   wore a ring drawn in code: a bright pale disc with two rings, one swelling out. Now it stands inside her thin
   dark-metal ring with the little cyan lights, laid flat on the deck. The far half of her ring goes behind the pad and
   the near half runs across the pad's foot, so the pad stands IN the ring. A faint cyan light lies on the deck inside
   it, and ring and light breathe together, gently (one breath in about 3 seconds; the ring grows 4% at most).
   The guided walk's lit square ("Tap the empty pad") now takes in the whole ring as well as the pad.
   Every other empty pad on the Base page (an open slot with nothing built, later in the game) wears the same ring,
   still and quieter, under its plus. A pad that stands behind the dome (pad 2) has its whole ring behind the dome.
   The ring goes the moment a building lands on the pad.
2. **The sleeping core has one standby light.** In stage 1 of a new save (and on the Base page before the first
   building), the base is dimmed to 37% as before, and now one tiny cold-cyan point with a soft halo sits on the dome,
   exactly where Luna painted it (her picture is on the dome's own canvas). It breathes very slowly (about 3.6 s,
   between 55% and full light), so the base reads "asleep, not off". It fades out as the base wakes, the moment the
   first building stands (the Base page's wake). From then on, and on every older save, it never shows: it is tied to
   the same "asleep" value the dimming uses.
3. **Reduce motion / Battery saver:** both stand still (the ring at 70% of its breath, the light at 85%).

## Pictures (captures_review/nightui/, not in git; 480x854)

- `before_walk_*` / `after_walk_1..4_pad`: the walk's pad step, four frames of the breath. `z_walk.png` = zoom.
- `before_wake_*` / `after_wake_*`: the choice, the landing, the wake, awake. `z_wake_before.png`, `z_wake_after.png`.
- `before_s1_*` / `after_s1_0_still`, `after_s1_1..4_br`: stage 1 asleep, a still and a four-frame breathe strip (a
  frame every 0.9 s). `z_s1.png` = zoom on the dome (before, two frames after).
- `after_s1rm_*`, `after_walkrm_*`: Reduce motion.
- `after_empty_1_empty_pads.png` (+ `z_empty.png`): an older save with two empty open slots.
- `sheet_after.png`, `sheet_before.png`: contact sheets.
- Stage 2 waking: by stage 2 the first building already stands, so the base is awake and the light is already out
  (it went out on the Base page's wake, frames `after_wake_2..3`). The stage 2 fight looks as before.

## Checks run

- Quick check (tools/dev/smoke.gd): **SMOKE OK**, 0 failures, with a new block at its end ("nightui": both pictures
  cut and imported, the ring keeps her flat angle, the light is on the dome's canvas, the breath's speed and range,
  the light only while asleep, a ring under an empty pad and none under a built or closed one, pod 2's ring behind the
  dome, the walk lights pad and ring, the code ring is gone).
- Long check (tools/dev/modes_check.gd, run alone): **MODES OK, 78 of 78**.
- Seeded fight traces (tools/dev/rv_fight_trace.gd, FT_SU=1, FT_STAGE=1 and FT_STAGE=2): identical before and after.

## Not checked

- A phone. The standby light is about 5 px across in the fight (as painted: "one tiny point"); on a phone screen it
  may be too small to notice. Her eye is wanted on that.
- 864 wide and the rest of the walk steps by hand.
- The forced choice (the game reopened before the first building) hides the whole deck behind the choice's dark at
  480x854, before and after alike, so the ring is not seen there until the choice is closed. Not changed.

## For Luna / for Rudy

- **Her ring is at a flat angle; our pads are painted seen from above (round).** I placed it as a socket on the deck's
  ground (the same flat angle as the pool of light the base stands on), with the pad standing in it. It reads as "the
  pad stands in a socket", but it is a perspective cheat. If Rudy or Luna wants the ring to hug the pad itself, it
  would need a round, seen-from-above ring from her (same style, about 300 px, plain black). Not a code workaround.
- At this size her cyan lights are small and the ring is quieter than the old glowing disc: the pad "asks" less
  loudly. The faint cyan light under it is code (a soft light, like the other lights on the deck). Say if it should be
  louder (a brighter fade) or quieter.
- The ring pops off when the building lands (hidden by the landing's shaft of light); a fade would be one line.

## Files

- tools/cut_night_ui.gd (the cutter) -> fx/ui/pad_socket_ring.png (512x107), fx/ui/core_standby_light.png (400x263).
- base_deck.gd: `_draw_sockets` (SOCK_* numbers), `socket_ring_rect`, `_core_rect`; the code ring removed.
- backdrop.gd: `_draw_standby`, `standby_k`, STANDBY_* numbers, drawn only `if az > 0.0` (fm_sleep).
- tools/dev/nightui_run.sh, tools/dev/nightui_all.sh (the captures), tools/dev/smoke.gd (`_check_nightui`).
