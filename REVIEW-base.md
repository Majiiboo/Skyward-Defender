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

## Review (7 Dec, a second pair of eyes; branch review-base3)
Checked against SETTLED-2026-12-07.md (the page grammar, its addendum and the base section), the code, and fresh
pictures (captures_review/rv_base/ in the review worktree, 480x800 / 960 / 1100, a save with all four pods open at
Lv.4 / 9 / 10 / 3, also an empty pod and Battery saver).

What holds: every settled point of the base section is in (the bigger deck on a pool of light, the picked pod lifted
with the others dimmed, three looks per building with the fall-back to today's picture, the four-row card with one big
line, the Next strip naming the evolution, one gold LEVEL UP, sets and pulse in Details). The fight draws the base
exactly as before (size 1; only the building's picture now follows its level). Old saves see no change until Luna's
pictures arrive. Battery saver shows a still, complete deck with no sparks. Nothing of Luna's is redrawn: the new
pieces are light only (pool, rings, sparks). The page scrolls on a short phone; the swap and i buttons are 44 px.

Fixed in the review:
1. **A Lv.5 reached from inside Details was a dead screen.** Its new full-screen moment opened UNDER the Details
   sheet (the sheet stands at z 30), so it could not be seen, while its invisible layer took every tap. The moment
   now stands over the sheet (base_tab.gd _over_sheet). Seen before and after; smoke checks it.
2. **The old-to-new swap played the "upgrade" sound a second time.** It now plays "evolve" when the new look lands
   (only heard once Luna's looks exist).
3. **The picked pod's frame is now cool light** (the grammar addendum: SELECTED = a lit frame in cool light; warm
   reads as "in use"). Its own colour stays in the pool under it, as the base section asked. Before, the Reactor's
   picked frame was gold, like an equipped or final-form thing.
4. tools/dev/capture.gd header: CAP_PAGE is 0 Hero, 1 Base, 2 Drone, 3 Forge. New capture hook
   `_dbg_base|sheetlevel|<id>` (Details open, then its LEVEL UP).

Left as they are (taste, for Rudy):
- The Next strip's outline breathes. The state language says "next = pulsing outline"; the addendum says idle motion
  lives on the star only. It is an ambient loop (it stops 8 s after the last touch and in Battery saver), so it is
  quiet, but it is the one idle thing off the star.
- The LEVEL UP button shows the price only; the have -> get sits on the big line right above it.
- The Loadout still carries the Core Pulse row and the Research Lab row under the card (from the 5 Dec decisions).
- Details still shows the level as dots; the card shows a bar.
- Later looks are cut on one shared square and share the building's old BLD_FIT number. Once Luna's first set is
  cut, look at that building at Lv.4 / 5 / 10 on the deck to see that it does not jump in size.

Checks: SMOKE OK. Not run: the long modes check. Not seen on a phone, not heard.
