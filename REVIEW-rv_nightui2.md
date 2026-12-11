# Second review: Luna's round socket ring and standby light v2 (review-nightui, 11 Dec)

Reviewed commit 82389a76 (and the merge 25a28d49) against main, by reading the diff, looking at the
captures, and running both checks in the worktree.

## Verdict
Good to merge.

## What I checked
- The diff: the two-halves ring is fully gone (no SOCK_DY, no half cut at the dome's outline, no
  `th * 0.5`). Luna's ring is one picture, scaled, placed, faded and lit with a soft glow under it;
  nothing of hers is redrawn in code. The cutter only keys black, trims, squares and scales. The
  standby light keeps the dome's own 400x263 canvas, drawn over the dome rect for rect, faded by
  the sleep and a slow breath, still under Reduce motion.
- Captures in captures_review/night_1211/ (looked at with my own eyes):
  - ring_top_zoom_empty3.png / ring_top_empty3_1_base.png: every empty pad (2, 3, 4) sits dead
    centre in its round ring; the dome covers only the inner back part of the rings of pads 2 and
    3 and most of each ring shows. Pads 3 and 4's rings overlap a little; the nearer one on top
    reads cleanly. The ring's dark metal and cyan lights match the pads' own rims: same family.
  - ring_top_zoom_walk.png / ring_top_walk_1_pad.png: in the guided walk the lit pad 1 with its
    ring reads clearly as "tap here"; the light window holds the whole ring.
  - ring_top_zoom_core.png: the standby light is a small bright dot with a soft halo on the dark
    dome, subtle but seen. Fine for "asleep, not off".

## What I fixed
- base_deck.gd carried about 55 lines left over from the two-halves ring (`_core_rect`,
  `_dome_span`, `_dome_span_scan`, a pixel cache and a static copy of the dome picture) that the
  game no longer calls: only smoke.gd used them. Moved into smoke.gd as `_nrv_dome_span(deck, y0, y1)`;
  base_deck.gd keeps only what draws.

## Checks
- SMOKE OK (0 failures), before and after the fix; nightui 0, rv_nightui 0.
- MODES OK: 78 of 78 (run on 82389a76, before the fix; the fix only moves test-only code).
- Own save folder skybound_sim_nrv; override.cfg deleted afterwards.

## Not checked
- Nothing on a phone. No capture of my own (the builder's captures cover the cases).
- The "Parse Error" lines the builder saw once in windowed runs: not seen in my headless runs.

## Small notes for Rudy (taste, not blocking)
- If the rings look a bit big where pads 3 and 4 meet, SOCK_W 1.2 (from 1.26) brings them in; the
  inner edge then almost touches the pad's rim.
