# Review of "w1_prep": the preparation pages, second pair of eyes (10 Dec 2026)

Branch `review-w1_prep` = main + the builder's branch `worktree-wf_3d9e0535-423-1` + two small fixes and three test
tools of mine. Not merged, not pushed, no APK.

**Verdict: good to merge.** Every page the builder touched is clearly better than it was, nothing a player pays or
gets has moved, and fast double taps on the new controls do nothing wrong. Two decisions in it are Rudy's to confirm
(below); neither blocks the merge.

Pictures: `captures_review/rv_w1_prep/` (git-excluded), 176 of them, all my own. `before_*` = main's code,
`after_*` = this branch. Saves: `early` (stage 10, 900 coins), `rich` (tools/dev/save_rich.json), `vet` (stage 27,
parts and 42k coins), `poor` (50 coins). `_w864x` = the same page at a phone's sharpness (864 x 1728 pixels), `_rm` =
Reduce motion on, `taps_*` = the page after a fast double tap.

## What I checked, and what I found

### Nothing paid or granted has changed
- I read the whole diff against main. The only table that changed is the Forge's four group names ("Weapon parts"
  became "Weapon levels" and so on); the recipes in each group are the same. No price, reward, unlock, odds or fight
  number is touched. The locked files (battle.gd, hub.gd, base.gd, base_tab.gd, unlocks.gd) have no change at all.
- New tool `tools/dev/rv_w1_prep_pay.gd`: it presses the real buttons on a test save and prints every value of the
  save that changed. I ran it on main's code and on this branch: weapon UPGRADE (twice, without coins, at the cap),
  mastery UNLOCK, a chip BUY (with and without coins), Star Chart CHART (twice, and without coins), research START
  (with and without coins), drone LEVEL UP, drone ASCEND, a chassis UNLOCK, a Forge refine and two recipes.
  **The two print-outs are the same, value for value.** Examples: a chip costs 800 and is owned once; two stars cost
  4,320 + 5,130; the research step takes 375 coins, 38 Alloy and 4 Cells; the drone's ASCEND takes 1,500 coins and
  2 Rotors. (Opening the Heroes page on these old test saves also pays back 550 coins for retired gear, the same on
  both sides.) Two cases did not test what their name says: "mastery without coins" could pay after that 550 came
  back, and the chassis UNLOCK was pressed but the save lacked its parts, so nothing was bought on either side.
  The only difference is the wording when a button is off ("BUY is off" where there used to be no BUY button at all,
  because the old button read "NEEDS 800 coins").
- The drone's new "damage a second" is honest: I read the drone's shot in battle.gd (not changed) and the page uses
  the same numbers, two bolts for the Twin Blaster, one for the beam and the missile. A smoke check now holds the
  page's bolt count to the fight's.

### Fast taps on every new control
New tool `tools/dev/rv_w1_prep_taps.gd` (real touches through the window, two or three taps one to three frames
apart). 9 of 9 fine:
- Forge strip, twelve taps Refine / Craft in turn: strip and list end in step; six slow taps, none lost.
- "Build the Hangar" twice: the Base tab, one Hangar sheet (`taps_go_hangar.png`).
- "8 more stars" twice: every star once (`taps_more_stars.png`).
- ASCEND ROOK at the weapon's cap twice: one ASCEND sheet (`taps_weapon_cap.png`).
- A chip's BUY twice: paid 800 once, owned once.
- CHART three times: one star, 330 paid. START twice: one project, paid once.
- LEVEL UP and UPGRADE three times: what is paid is exactly the levels gained.
tools/dev/tap_storm.gd itself does not apply: it taps the bottom bar and the pages' main tab rows, which this work
did not change.

### Smoke and the long check
- Smoke: SMOKE OK, 0 failures, with the builder's 33 checks and 4 of mine (`rv_w1_prep:` at the end of smoke.gd).
- tools/dev/modes_check.gd, alone in save folder rv_w1_prep: see the last lines of this file.

### The look, page by page (against Home and Heroes)
Finding numbers are the audit's (AUDIT-au_base.md).

**1. One price pattern.** Weapon, chip sheet, mastery, Star Chart, Research, Drone and the Forge's needs card now say
it the same way: the gain on the line above, parts as pills, the gold button = word + coin + number.
`before_weapon_early.png` -> `after_weapon_early.png`; `before_star_rich.png` -> `after_star_rich.png`;
`before_research_rich.png` -> `after_research_rich.png`; `before_drone_early.png` -> `after_drone_early.png`.
Short of coins, every one of them goes dark with the number in red: `after_weapon_poor.png`, `after_chips_poor.png`,
`after_star_poor.png`, `after_research_poor.png`, `after_drone_poor.png`. Clearly better. One gold button a screen
holds everywhere I looked.

**3. Forge.** `before_forge_rich_craft.png` -> `after_forge_rich_craft.png`, `after_forge_rich_refine.png`,
`after_forge_vet_craft_scroll.png`, `after_forge_early_craft.png`. The top card has a heading and reads at a glance;
Refine fits one screen; Craft shows what is ready first, each row with what the part is for. Clearly better.

**4. Chip sheet.** `before_chips_rich.png` -> `after_chips_rich.png`, `after_chips_rich_slot.png`,
`after_chips_early.png`. Three groups, names, a chip already picked, so the words box is never empty. Clearly better.

**5. Drone numbers.** `before_drone_rich.png` -> `after_drone_rich.png`. "3.1 DAMAGE / S", "RELOAD", "Pulse wait -3%",
the gain once. Note for Rudy: because the number is now damage a second, a slower chassis can show a LOWER number in
the compare row where the old factor showed a higher one (`before_drone_early_preview.png` "0.4 -> 0.5" in green,
`after_drone_early_preview.png` "1.1/s -> 1.0/s" in red). The new one is the true one: the Wisp hits harder but fires
slower.

**6. Hangar.** `before_drone_rich_wingman.png` -> `after_drone_rich_wingman.png`, `after_drone_rich_wingman_pick.png`,
`after_drone_rich_gohangar.png`. The three wingmen by name, and a button that really lands on the Hangar's own sheet
with its BUILD button.

**8. Rail button.** `before_heroes_rich.png` -> `after_heroes_rich.png`: "Star Chart" fits its square.

**9. Red dots.** The Star Chart's four tab dots are gone; one dot shows only before the very first star
(`after_star_rich.png`), none after (`after_star_vet.png`). The drone's ASCEND carries none.

**10. Weapon upgrade and cap.** `before_weapon_rich_fx_f16.png` -> `after_weapon_rich_fx_f16.png` (ATK counts up, the
gain rises, the picture glows once); `before_weapon_rich.png` -> `after_weapon_rich.png` (the dead grey bar is a real
ASCEND ROOK button).

**13. Research labels.** `before_research_rich_node.png` -> `after_research_rich_node.png`, and `after_research_vet.png`
for a map with nodes done: a dark plate behind the words, and "Hull +3%" on the node you can research.

**15. Sweep.** Mastery sheet `before_weapon_rich_info.png` -> `after_weapon_rich_info.png`; drone ladder
`before_drone_rich_ladder.png` -> `after_drone_rich_ladder.png`.

At 864 pixels (`*_w864x.png`), in the pictures I opened (see the last section), nothing is cut off, crowded or
misaligned; the 1 px light edges and the small labels hold.

## What I fixed (two small things, display only)

1. **Mastery sheet:** the line "You get its coins and parts back. Mastery stays." stood ABOVE the "Reset weapon to
   Lv.1" button, right under the five steps, so it read as a line about the steps. It now stands under its button
   (as the builder's own comment said it should). gear.gd `_weapon_info`. Picture: `after_weapon_rich_info.png`.
2. **Reduce motion on the weapon upgrade:** the old line of light still ran across the picture with Reduce motion
   on (it did before this work too). With Reduce motion on, the upgrade now answers with the number and the soft
   glow only, no moving line. gear.gd `_weapons_screen`.

## What I did NOT change, and why

- **The chassis UNLOCK button stays gold when you are short** (`after_drone_early_preview.png`), while every other
  price button goes dark. That is how it was before: a press then offers the crystal price. Making it dark would
  change what a tap does, so I left it. The parts pills above it do show red.
- **The Star Chart's "Next star" line** where the price row used to be: a little thin, but it keeps the card the
  same height as a star that asks for parts. Left.
- **The Research bench's "Takes 3m" sits alone on its row** now that the price is on the button. Fine, just airy.
- Everything the builder listed as not done (the Base card's price, the Forge tab's dot in the top row, the Ability
  and ASCEND dots on the Hero tab, the HEROES title, the Forge guide's wording in hints.gd) is still not done: those
  live in files this work may not touch.
- The Forge tab's red dot in the top row is now the loudest dot left on these pages (it is on whenever anything can
  be refined). It lives in progress.gd / the Hero part of gear.gd: for the next batch.

## Not checked

- A phone: touch by a real thumb, frame rate, the blur behind sheets.
- Sound.
- Motion by eye in real time: I looked at stills and single frames of the upgrade moments, not at them playing.
- Battery saver (the glow is skipped there by code; I did not capture it).
- The Star Chart's capstone moment and a building's evolve moment were not touched and not re-checked.

## Questions for Rudy (the builder's six stand; these two matter most)

1. **Forge as two sub-tabs (Refine | Craft)** reverses your "one list" of 7 Dec. Having seen both, I would keep the
   tabs: Refine fits one screen, and Craft opens on what is ready. Your call.
2. **The Star Chart's dot only before the first star.** After that nothing on Home says "you can chart a star". I
   think that is right (the gold CHART button says it on the page), but a player who never opens the chart again
   gets no nudge. A calm alternative later: the dot returns once when a star brings a new power card.
3. The drone's compare row can now show red where it showed green (see finding 5 above). Honest, but worth knowing
   before you play it.

## Asks for Luna

Only the builder's one: `icons/ic_pulse.png`, 64 x 64, plain black background, a small Core Pulse icon (a ring of
light bursting from the base's core, shield cyan, readable at 15 px). It drops in before "Pulse wait -3%" on the
Drone card with no code change.

## The long check

tools/dev/modes_check.gd ran alone in save folder `skybound_sim_rv_w1_prep`, on the final code (both fixes in):
**MODES OK: 78 of 78 cases passed.** Smoke on the same code: SMOKE OK, 0 failures. The fast-tap test was run again
on the final code: 9 of 9.

Not every picture was opened one by one: of the 176 I looked closely at about 60 (every page in its rich and early
state at 480, the short-of-coins set, the Reduce motion frames, the tap results, and a sample of the 864 set: Forge
Craft, Drone, the Wingman drawer, Weapon, chip sheet, Research, Star Chart, Heroes). The veteran set and the rest of
the 864 set were taken but only sampled.
