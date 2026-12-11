# REVIEW-rv_nightui: second look at Luna's socket ring and the core's standby light (11 Dec, night)

Branch review-nightui = main + the builder's branch (worktree-wf_2315ac87-5dd-1, commit edf86a16) + the fixes below.
I looked at every picture myself, and took my own at 480x854 (and one at 480x960) in captures_review/rv_nightui/.
This was a looks-only job. Nothing of Luna's was redrawn, and battle.gd was not touched (the end-card build is editing it).

**Verdict: good to merge.**

## What I checked

- **Her art keeps its shape.** Her ring (the bright part of her 768x384 picture) is 0.200 tall for its width. The cut
  fx/ui/pad_socket_ring.png is 512x107, 0.209 including a 4 px margin, scaled the same both ways. The smoke check now
  measures it against her source: within 10%. The standby light keeps the dome's own 400x263 canvas, the same size as
  base/core.png. Its point sits over opaque dome (the picture under it is dome blue), on the upper left of the dome,
  between the seams, where a status light belongs.
- **The standby light shows only when it should.** It is tied to the same "asleep" value as the dimming. It shows in
  stage 1 of a new save and on the Base page before the first building (and in the forced choice at 960 high). Its
  breath is subtle, about 3.6 s (z_s1.png: a still, four breath frames, then Reduce motion holding steady). It is gone
  once the base wakes (z_wake.png). An older save never shows it: smoke "fm H" and my older-save Base page capture.
- **Fight traces are identical.** tools/dev/rv_fight_trace.gd with FT_SU=1, FT_STAGE=1 and FT_STAGE=2 gives the same
  lines on main and on this branch, letter for letter.

## What was weak, and fixed (base_deck.gd only)

1. **The ring lay across the pad's face, not around its foot.** With the ring's middle 0.62 pad radii below the pad's
   middle, the whole ring fell inside the pad's lower part. Its near arc ran over the dark pad itself and read as a
   halo painted on the pad. Now the middle sits at 0.92 radii (SOCK_DY). The near arc runs on the deck just under the
   pad's rim, the tips stick out at both sides, and the far half is hidden behind the pad. The pad now stands IN the
   socket. It is still her ring at her flat angle, only placed lower. The guided walk's lit square still takes in the
   whole ring (smoke).
2. **The pad that asks had become a black hole.** The old code ring lit the pad pale. The builder's version left the
   pad dark, with only a thin ring at its foot. The pad that asks for the first building now gets a soft cyan light on
   its own face. It breathes with the ring (SOCK_FACE_A 0.09 to 0.18) and stands still under Reduce motion. It is a
   code light, like the deck light under it; no ring is drawn in code. z_walk.png shows, left to right: the old code
   ring, the builder's version, mine (two breath frames), and mine under Reduce motion.
3. **The empty pads 2 and 3 showed no ring at all.** Every real empty pad later in the game is pad 2 or 3, and they
   stand beside the dome. The builder drew their whole ring behind the dome, so it disappeared (z_empty.png, left).
   Now their near arc is drawn last, but cut at the dome's own outline at that height. The outline is read once from
   base/core.png and cached. So the arc shows on the deck under the pad and stops where the dome begins (z_empty.png,
   right). That is a crop of her picture, nothing redrawn.
4. **The quiet rings were barely there.** At 55% only a grey thread showed on the dark deck. They are now at 85%,
   still quieter than the asking pad.
5. **The ring popped off when the building landed.** It now fades out over 0.45 s (SOCK_FADE_S), and goes at once
   under Reduce motion (z_wake.png, frame 2).

## Checks

- Quick check (tools/dev/smoke.gd): **SMOKE OK, 0 failures**. The builder's block passes, and my new block
  `_check_rv_nightui` is at the end: her shape kept, the ring's place under the rim, pads 2 and 3 showing outside the
  dome, the fade, and Reduce motion.
- Long check (tools/dev/modes_check.gd, run alone): **MODES OK, 78 of 78**.
- Seeded fight traces: identical (above). I ran them again after my fixes, and they are still identical to main.

## Pictures (captures_review/rv_nightui/, not in git)

- z_walk.png: the walk's pad step, as described in fix 2.
- z_empty.png: an older save at stage 12 with empty pads 2 and 3, the builder's version and mine
  (tools/dev/save_rv_nightui_old.json).
- z_wake.png: the building lands (the ring fading), the base waking, the standby light out.
- z_s1.png: stage 1 asleep, the light breathing, then Reduce motion.
- after960_forced_1_forced.png: the forced choice at 480x960. The ring, the lit pad and the standby light are all seen.
  At 854 high the choice covers the whole deck, as it did before this build.
- after_*: every step in full. The builder's before_* pictures are in his worktree's captures_review/nightui/.

## Not checked / for Rudy and Luna

- Nothing was seen on a phone, and 864 wide was not checked.
- The standby light is about 5 px across in the fight, as she painted it ("one tiny point"). It is easy to miss on a
  phone. If Rudy wants it seen, Luna paints a bigger halo. We do not scale her picture up.
- Her ring is still a flat-angle ring under a pad painted from above. Placed under the rim it reads as a socket on the
  floor, but a round, top-down ring from Luna would hug the pad better. That is her call and Rudy's, not a code fix.
- The smoke line in the builder's block still says pod 2's ring is "drawn whole behind" the dome. The check itself
  (the ring reaches under the dome) still holds; only the wording is out of date.
