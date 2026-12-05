# Base tab: "Themes" is now "Sets", the Core tab is gone (phone notes 5 Dec, task B)

## Before
- Heroes > Base had four sub-tabs: Loadout, Buildings, Themes, Core.
- Core showed the Core Pulse (a big core picture, three small chips, "+ Extra" and a "Change Pod 1" button).
  Rudy: pointless, you can do nothing there except change Pod 1, which Loadout already does.
- A building's details said "Fortress theme".

## After
- Three sub-tabs: **Loadout, Buildings, Sets**.
- The word lives in ONE place: `Base.SET_WORD = "Set"` in base.gd (the plural `SETS_WORD` is made from it).
  Change that one line and the sub-tab, "Fortress set" and the pulse row all follow.
  The code names (THEMES, theme ids, save keys) did not change, so saves are safe.
- What was worth keeping of Core is now **one small row on Loadout**, under the building card:
  "CORE PULSE", the power it has now (a whole set's power, else Pod 1's extra, else "Plain pulse"),
  one short line ("Fortress set · Throws every enemy back" / "Pod 1 · Mends 8% of the hull"),
  the small extra 2 or 3 of a set add, and the wait (e.g. "51 s"). It shows once the pulse opens (after stage 7).
  No button: Pod 1 is changed on the deck like any pod. The Research Lab tile stays at the foot.
- A building's details now say "Fortress set".
- What's New: the old "Clearer Core" line now reads "Building Sets: Base > Sets shows each set's bonus.
  Your Core Pulse is on Loadout."
- If the game was left on the old Core tab, Base opens on Loadout.

## Checked
- SMOKE OK (0 failures). New smoke check `_check_pn5b_base_sets`: three sub-tabs, the word from SET_WORD,
  "Fortress set", the pulse row for a whole set / a Pod 1 building / an empty Pod 1 with a set's taste,
  the lab tile under it, no row before the pulse opens, one card a set on Sets, no "theme" on the Sets page
  or a building's sheet, an old sub-tab 3 lands on Loadout. The old Core-tab smoke check now checks the new truth.
- swipe_probe.gd (real window, finger events): SWIPE OK, it now expects 3 sub-tabs and swipes to "Sets".
- Captures looked at (captures_review/pn5b/, not committed): Loadout with a whole Fortress set, Loadout with the
  Repair Bay on Pod 1, and Sets. No overlap, no empty panel, the pulse row reads clearly.

## Not checked
- On a phone. The capture save shows a "Turrets retired" toast and the "Your base" first-time hint on top
  (they come from the test save, not from this change).
- Some Base words the old Core tab used (`Base.CORE_LINE`, `pulse_row()`, `power_stats()`, `extra_text()`)
  are no longer shown in menus; they stay in base.gd (smoke still checks them).

## Second look (review)
- Fixed: with Pod 1 empty and 2 or 3 of a set fielded, the Core Pulse row said "Pod 1 is empty: no extra" and then
  listed the set's taste under it. The old Core tab had fixed that wording on 2026-12-04; the row now says
  "Pod 1 is empty" when a taste follows, and "Pod 1 is empty: no extra" only when nothing is added. Smoke checks both.
- Checked and fine: sub-tab indexes (only Loadout 0, Buildings 1, Sets 2 are used; an old 3 lands on Loadout; the
  sub-tab is kept only while the game runs, never in the save), no hint, goal or unlock pointed at the Core tab,
  no capture script used core_change, no other player-facing "theme" word about building sets.
