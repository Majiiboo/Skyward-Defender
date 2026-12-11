# REVIEW q_chips: chips earlier (decision 10.h)

Decision 10.h (DESIGN-DECISIONS.md 0.10, Rudy 10 Dec). Built on its own branch, not merged, not pushed, no APK.
Nothing was played by hand or seen on a phone.

## What changed

| | Before | Now |
|---|---|---|
| The weapon's ROUND socket (takes any chip you bought) | opens at weapon Lv.10 | opens at weapon **Lv.5** |
| The second HERO chip slot (Loadout) | opens at 3 stars | opens at **2 stars** |

Nothing else moved: the weapon's own three sockets (Lv.10 / 20 / 30), hero chip slots 3, 4, 5 (5 stars, red 1,
red 3), every price, every chip's effect, every stage a chip is sold from.

On the pages:

- **Weapon page.** The padlock under the round socket reads "Lv.5", the toast on a shut socket says "This chip slot
  opens at weapon Lv.5", and the weapon line counts it ("Chip slots 1 / 4" at Lv.5). These were computed already and
  followed by themselves.
- **A moment of its own.** Before, the round socket had no moment: it was one extra line ("Plus a slot for any
  chip.") inside the Lv.10 moment. Now, when the upgrade to Lv.5 opens it, a moment shows: title "CHIP SLOT", text
  "<weapon name> Lv.5. A slot for any chip you buy.", chip "NEW SLOT", button "GOT IT".
- **NEW on the socket.** The round socket wears the gold NEW chip until you tap it once (per hero). This is how an
  old save finds it.
- **Loadout (hero chips).** The padlock on slot 2 reads the 2-star step, the toast says "This slot opens at ..." with
  that step's name, the Loadout button counts "1/2" while the new slot is empty. All computed, all followed.

## Old saves

- **A weapon already at Lv.5-9:** the round socket is open the next time the page is drawn, empty, with NEW on it.
  Nothing is taken or refunded. A hand-written row of three chips from an older save reads with the fourth empty.
- **A weapon already at Lv.10 or more:** it had the socket; it gets NO NEW chip (no flood of chips on a veteran's
  save). The first time the Weapon page asks, every hero whose weapon is Lv.10+ is written down as "seen".
- **A hero already at 2 stars** (or a Rare / Epic / Legendary hero, who arrives at 2 or 3 stars): his second slot is
  open at once. Epic and Legendary heroes already arrived with it; now Rare heroes (Frost, Orbit ...) have it from
  the day they join too. If an old row held a chip in slot 2 it is back.
- One side effect on very old saves (from before "one weapon per hero"): when a hero's spare weapons are folded into
  the one he keeps, a bought chip from a lost weapon now finds room in the round socket if the kept weapon is Lv.5-9
  (before it stayed owned but unfitted). Better for the player; one old check in the quick test was updated for it.

## What a player can realistically slot then

Regular player of today's economy (tools/kits_today.json): **2 stars at stage 12**, **weapon Lv.5 between stage 13 and
14** (Lv.4 at 13, Lv.7 at 14, Lv.8 from 15 to 21). A light player: 2 stars at stage 14, weapon Lv.7 at stage 16.
A won stage-20 fight pays about 1,100 coins.

| | Common, 800 coins, sold from the start | Uncommon, 2,500 coins, after clearing stage 8 |
|---|---|---|
| Weapon chip (round socket) | Frag, Drill, Cryo, Incendiary | Sure Shot, Arc, Guard, Bounty |
| Hero chip (slot 2; slot 1 has Keen Eye, free) | Gem Magnet, Thick Plating, Steady Aim | Heavy Hitter, Fast Learner, Head Start, Evasive |

So "a useful chip obtainable then" holds: a Common chip costs less than one fight's coins at that point, an Uncommon
about two or three fights. Epic chips (7,000, after stage 20) are out of reach in stages 12-20.

## Measured (tools/balance_sim.gd, today's regular kit, wins out of fights)

Three kits, the same in everything but the chips:
- **none** = no bought chip (what the test player had before: the sockets were shut or empty)
- **cheap** = Frag in the round socket + Thick Plating in hero slot 2 (1,600 coins)
- **best** = Arc in the round socket + Heavy Hitter in hero slot 2 (5,000 coins: the strongest he can buy before 20)

### Rook, stage 20 (hero Lv.17, 2 stars, weapon Lv.8), 24 fights a cell

| | none | cheap | best |
|---|---|---|---|
| By hand | 17 of 24 (71%) | 13 of 24 (54%) | 18 of 24 (75%) |
| AUTO | 4 of 24 (17%) | 5 of 24 (21%) | 3 of 24 (13%) |

### Rook, stages 12-18, 12 fights a cell (none -> best)

| Stage | Hero / weapon | By hand | AUTO |
|---|---|---|---|
| 12 | Lv.10, 2 stars / Lv.4 (socket still shut: only the hero chip counts) | 7 -> 6 | 7 -> 6 |
| 14 | Lv.17 / Lv.7 | 12 -> 12 | 11 -> 12 |
| 16 | Lv.17 / Lv.8 | 12 -> 11 | 11 -> 12 |
| 18 | Lv.17 / Lv.8 | 12 -> 12 | 11 -> 12 |

### Hollow, stage 20, the regular kit, 16 fights (none -> best)

By hand 10 -> 8. AUTO 6 -> 8.

### The AUTO rule: under-levelled at stage 20 (hero Lv.14 instead of 17, weapon Lv.6 instead of 8)

| | AUTO, none | AUTO, best | By hand, none | By hand, best |
|---|---|---|---|---|
| Rook | 2 of 24 (8%) | 4 of 24 (17%) | 5 of 12 | 3 of 12 |
| Hollow | 5 of 48 (10%) | 11 of 48 (23%) | 4 of 12 | 6 of 12 |

Hollow on AUTO was run twice because the first run looked like a jump (2 -> 9 of 24); the second said the opposite
(3 -> 2 of 24). Taken apart, 24 fights each: Arc alone 0 of 24, Heavy Hitter alone 3 of 24. So neither chip by itself
moves it.

### In plain words

- **Stages 12-20 do not change in any way I can measure.** Every difference above is inside the luck of 12 to 24
  fights, and they go both ways (the "cheap" kit even scored lower than no chips by hand, which can only be luck).
  The chips a player can buy this early are small: Frag / Arc act on every 8th / 10th shot, Thick Plating is +8%
  health, Heavy Hitter +25% crit damage on a hero with about 4-7% crit chance.
- **The AUTO rule holds for Rook** (under-levelled on AUTO: 8% without, 17% with the best chips; by hand is still
  better than AUTO in every cell).
- **Hollow under-levelled on AUTO: 10% without, 23% with the best chips over 48 fights each, but the two halves
  disagree and neither chip alone does anything.** I read it as luck, not as an effect; I cannot rule out a small
  one. Note REVIEW-rv_c1_weapon.md already flags Hollow for this rule once decision 10.g goes in (31%); this change
  does not add a clear push on top, but the two were NOT measured together (see below).
- AUTO is never better than by hand in any cell.

Nothing was retuned.

## The 10.g patch (weapon shapes at Lv.6 / Lv.14)

`tools/dev/c1_weapon_chips.patch` is still NOT applied. My change sits on one line the patch uses to find its place,
so I regenerated that one line of the patch. `git apply --check tools/dev/c1_weapon_chips.patch` passes on this
branch. The quick check prints both notes:
`rv_c1_weapon: ... WAITING for chips.gd ...; the patch's lines are still in chips.gd as it expects` and
`q_chips: ... c1_weapon_chips.patch NOT applied, its lines still fit`.

When the patch goes in, the order on a weapon becomes: Lv.5 round socket (its own moment), Lv.6 first own socket with
the second shape (its moment "CHIP SLOT 1"). Two moments one level apart (question 1).

## Checks

- Quick check: **SMOKE OK (0 failures)**. One new block at the end (`_check_q_chips`): the two numbers, old saves
  (weapon Lv.7 with an old row; hero at 2 stars; back at 1 star), the fight reading the chip at Lv.7 and not at Lv.4,
  the real Weapon page (NEW on a Lv.7 weapon, none on a Lv.12 one, gone after a tap and written in the save, shut and
  "Lv.5" under Lv.5), the patch still fitting.
- Five older checks said the old numbers and were updated to the new ones (hero chip slots by star x3 lines, the
  round socket's level x2 lines) plus the old-save fold named above.
- Long check (alone, its own save folder): **MODES OK: 78 of 78 cases passed**.

## Files

- `chips.gd`: one number (CHIP_SLOT_LEVEL 10 -> 5).
- `hero_chips.gd`: one number (SLOT_STARS 1, 3, 5, 6, 8 -> 1, 2, 5, 6, 8).
- `gear.gd`: the round socket's own moment, the NEW chip on it (`_sock_new`, save "new_seen" category "wsock"),
  two comments.
- Outside the three named files, kept small: `tools/dev/smoke.gd` (the new block and the updated old lines),
  `tools/dev/c1_weapon_chips.patch` (one context line), `tools/balance_sim.gd` (two new switches for measuring only:
  `SIM_SOCKET=<chip>` puts a bought chip in the round socket, `SIM_HCHIPS=a,b` puts hero chips in his slots).
- Not touched: guide_walk.gd, hub.gd, base_tab.gd, battle.gd.

## NOT checked

- Nothing played by hand, nothing seen on a phone. No picture of the Weapon page or the Loadout was taken; the new
  moment and the NEW chip were only read by the quick check (the NEW chip on the real page, the moment by its text in
  the file: the moment itself was never shown on screen).
- Whether the regular player actually HAS 800 or 2,500 spare coins at stage 12-14 (the kit file does not record his
  wallet). Prices against one fight's pay are above.
- 10.g and 10.h together (shapes at Lv.6 / 14 AND the chips): not measured, the patch must stay unapplied here.
- Only Rook and Hollow were measured. Other heroes, other chips (Sure Shot, Drill, Cryo, Guard, Evasive ...),
  Expedition, Horde, Boss Rush with the earlier chips: not measured.
- Rudy's real save was not used; old saves were built in the quick check.

## Questions for Rudy

1. After 10.g goes in, the weapon gives a moment at Lv.5 (round socket) and another at Lv.6 (first own socket + new
   shape). Fine as two small moments, or put the round socket at Lv.6 too so it is one? (My pick: leave it, the
   decision says Lv.5.)
2. The round socket wears NEW until it is tapped once. On an old save that means one NEW per hero whose weapon is
   Lv.5-9. OK, or NEW only for the hero on duty?
3. The moment's words: "CHIP SLOT" / "<weapon> Lv.5. A slot for any chip you buy." Good, or shorter?
4. Rare heroes (who arrive at 2 stars) now have two hero chip slots from the day they join, like Epic and Legendary.
   That follows from "2 stars"; say if Rare should wait. It also means "an Epic or Legendary hero arrives with his
   second slot" is no longer a perk of being Epic or Legendary: every hero has it at 2 stars. Should they get
   something else for it (for the balance pass)?
