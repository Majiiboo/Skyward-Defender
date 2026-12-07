# Base tab, 7 Dec (SETTLED-2026-12-07.md "BASE TAB"; Rudy's notes 4.1 to 4.4)

Built on branch worktree-wf_e2bae3de-e33-3. Not pushed. Numbers, prices and rules are unchanged; old saves work as before.

## What changed, in plain English

1. **The base is the star of the tab.** The core and the four pods are drawn 1.3 times bigger on this page
   (the fight keeps its own size). The deck is now 262 px tall instead of 196. It stands on a soft pool of light.
   The outer pods move in a little so they stay on the screen.
2. **The pod you pick stands out.** It grows a little (12%), glows in its building's colour, and a second light
   runs along its strut. The other three step back a little (darker). Each level pill under a pod now has the
   building's small stat icon in it.
3. **The card under the base is four rows instead of seven:**
   - the building's picture, its name (plus one small set chip such as "3/4" when a set is live), its level
     as a slim bar with the Lv.5 and Lv.10 marks, and two small buttons: swap (Change) and "i" (Details);
   - one big line: "Shield +32% -> +41%", the next value bigger and green;
   - a "Next" strip that names the next milestone: "Next: Lv.5" with the perk, then "Next: Lv.10 Nanoforge"
     with what the evolution does, and "1 level to go". Its outline breathes gently. At Lv.10 it turns into a gold
     frame with the evolution's name and MAX (the final form);
   - one gold LEVEL UP.
   The line of what the building does, its sets and its pulse shape are in Details (they already were).
4. **Three looks per building, ready for Luna's art.** Lv.1-4 is look I, Lv.5-9 look II (with the perk), Lv.10
   look III (the evolution). The game loads base/bld_<id>_t2.png and _t3.png when they exist and otherwise
   shows today's picture, so the buildings can arrive one at a time. Every place that shows a building uses the
   look of its level: the deck, the card, the Buildings grid, the picker, Details, the Sets cards, and the fight.
   Details shows the three looks side by side, but only once Luna has painted them.
5. **Levelling is more fun to watch.**
   - An ordinary level sends a burst of sparks off the pod, in its colour.
   - Lv.5 now gets the full-screen moment ("NEW PERK" with the perk; "UPGRADED" once a new look exists). Before,
     it was a small toast.
   - Lv.10 keeps "EVOLVED".
   - When the new look exists, the old picture shows first, flashes white, swells and fades into the new one,
     and a ring of light runs out. When the page comes back, the pod plays a bigger spark burst.
6. **Each building's card edge is in its colour**, on the Buildings grid and in the picker, so the nine are
   easier to tell apart before Luna's new pictures arrive.
7. **tools/cut_base2.gd** cuts Luna's looks. Give it either a whole repaint (art_src/base2/b_<id>_t2.webp,
   _t3.webp, and optionally _t1.webp) or only the added pieces on black on the same canvas (b_<id>_t2_over.webp,
   laid over the look below). All three looks are cut on one shared square, so the building stays in place as it
   grows. Run it with `CUT_ONLY=tiers` (and `TIER_ID=<id>` for one building), then `--import`.
8. Motion follows the house rules: the deck's idle motion and the breathing outline are Motion.ambient loops. They
   stop when the screen rests, when the page is hidden and in Battery saver. In Battery saver the deck is drawn
   still and complete (no sparks, no old-to-new fade).

## Pictures (captures_review/base/ in this worktree, 480x960)
- Before: before_loadout.png, before_buildings.png, before_details.png, before_empty_pod.png (copied from today's
  captures_review/base_now/).
- After: after_loadout_pod1.png (Lv.4, Next: Lv.5), after_loadout_pod2_lv9.png (Next: Lv.10 Nanoforge),
  after_loadout_pod3_lv10.png (final form), after_empty_pod.png, after_buildings.png, after_picker.png,
  after_details_repair.png, after_tier5.png (the new Lv.5 moment), after_evolved.png, after_level_burst.png
  (sparks on an ordinary level), after_sets.png (unchanged).
- OLD -> NEW was tested with STAND-IN pictures (the Radar and Hangar art copied in as Repair Bay looks), then
  deleted. The pictures are in the session scratchpad, not in the repo. The fade, the ring, the cut and the
  fall-back all worked. The fight was captured once to confirm the base looks exactly as before there.

## Checks
- SMOKE OK, with a new block "BASE TAB 7 DEC" (tools/dev/smoke.gd). It covers: the tiers and the fall-back,
  the fight's layout unchanged at size 1, the lifted outer pods staying on 440 / 456 / 480 px pages, pods not
  overlapping, the four-row card, the Next strip wording at Lv.4 / 9 / 10, one LEVEL UP, Details holding the
  sets and pulse, the Lv.5 moment, and no moment on an ordinary level.

## NOT checked
- Nothing seen on a phone, nothing heard (the old -> new moment plays the "upgrade" sound a second time).
- The long modes check (tools/dev/modes_check.gd) was not run. Only the fight's own drawing changed in battle.gd
  (one line: which picture to load), and smoke plus one fight capture passed.
- The light pool under the base is subtle on the lava planet. It may want to be a little stronger, or become one
  of Luna's ground plates later.
- With no new art yet, the Lv.5 moment shows the same picture; it is a perk moment until Luna's looks arrive.

## Questions for Rudy
- Is Lv.5 as a full-screen moment too much? Before, it was a small toast. SETTLED asked for a moment at every tier-up.
- The swap and i buttons are small icons. Tapping a picked pod again still opens the picker.

## Art slots for Luna (all optional, each building ships on its own)
- res://base/bld_<id>_t1.png, _t2.png, _t3.png, 192x192 each, for the nine buildings (shield_gen, repair_bay,
  armory, medbay, plating, hangar, reactor, radar, refinery). They are cut from art_src/base2/b_<id>_t<n>.webp
  (a whole repaint) or b_<id>_t<n>_over.webp (pieces only, same canvas) by tools/cut_base2.gd CUT_ONLY=tiers.
