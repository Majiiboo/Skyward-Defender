# Night round 5: does everything do what its text says?

Rudy, this round read 25 claims from the checkers. Each was checked in the code. 24 were real
and are fixed. One was real but fixed in a different place than suggested. No balance number was
changed. Where a card did nothing at a level, the card now does what its text says, using the numbers
it already had. Smoke prints SMOKE OK, with about 25 new checks for this round
(`_check_night_round5` in tools/dev/smoke.gd).

## Fixes in the fight

1. **Side shots copied the wrong bullet.** Split Shot, the launcher's small Burst Fire shells, Eight Arms
   and Mirror Image all copied "the last bullet fired". Often that was a small shell, a stray Loose Screws
   bolt, a Fox Wisp or a Twin Trigger twin.
   Before: Hollow's Split Shot side shots hit for about 27% of a shell, and Patch's small shells were copies
   of a half-strength stray bolt. After: they copy the volley's own main shot, as the cards say.
2. **Arsenal Volley ("every 4th shot fires twice") fired every 3rd shot.** The second firing also counted
   as a volley. After: it fires every 4th, and the Split Shot and Flak Wall rhythms stay on the beat.
3. **Ink Stain Lv.3 ("slowed 15%") did nothing.** Every Inkwell hit is a stream hit, and that path never
   read it. After: coated enemies are slowed 15% on top of his stream's own slow. New wording: "Coated
   enemies slowed 15% more".
4. **Deep Freeze Lv.1-2 did little or nothing.** Frost's rifle already slows 15-25%, and the card took the
   larger of the two numbers. After: the card's 12% a level comes on top of the rifle's chill, still capped
   at 60%. The freeze-solid chance still starts at Lv.5 only. New wording: "Hits slow enemies 12% more" and so on.
5. **Slows mixed wrongly.** A Frost Rounds hit could cut a Flak Wall's 50% slow down to 15%. A slow also never
   wore off, so a later small slow (Coolant Vent 25%) brought back the biggest slow the enemy ever had.
   After: a frost hit keeps the stronger slow, and the slow clears when its timer ends.
6. **Ink Cloud / Blinding.** A blinded or frozen spitter under a booster's aura still spat. After: it holds
   its fire, and a blinded Nimbus holds its lightning. Bosses and mini-bosses were never stopped by the
   blinding, so the words now say so: "4 s: enemies cannot shoot (not bosses)", "A coated enemy cannot
   shoot (not a boss)", and Deep Ink "(not bosses)".

## Fixes on the base and drone

7. **The support drone (Guard / Collector / Medic) flew without a Hangar.** It read the saved base, not this
   fight's base, so it flew in "Base offline" trials and in the Short Deck bounty with the Hangar on the dark
   slot 4. After: it flies only when this fight has a Hangar on the base.
8. **The Hull Plating pulse "Ram" did not move enemies on the shield.** Pickers on the shield snapped straight
   back. After: they are knocked off, the same way Bastion Burst already did it.
9. **The Warden drone never blocked a shot with the Repair or Magnet Pod.** After: it blocks with any pod.
10. **Repair Bay Lv.5 ("double repairs under half hull").** The shield repair checked the hull after the hull
    was already mended, so it was often not doubled. After: both repairs use one reading taken as the wave ends.

## Fixes in menus and words

11. **Hero Stats sheet numbers were wrong for 11 of 12 heroes.** It read the plain class weapon. Before: Orbit
    showed 0.56 a hit at 10 shots a second, but he fires one big round a second. After: it builds his weapon
    the way the fight does (his own weapon, his shape chip, the level's pace, the weapon's level steps,
    mastery). Crit rate and crit damage include the steps and mastery too. Picture checked (Rook: 2.09 a hit,
    5.2 a second, crit 11%).
12. **A locked hero's passive was understated.** The shop showed the step-1 number, but grade 2-4 heroes arrive
    on a higher step. Before: Ember read "Max HP +20%" and arrives with +30%. After: the text shows the step
    he arrives on (also on the stars line of an owned hero).
13. **The weapon's Lv.5 / 15 / 25 steps were shown nowhere** (for example "Sharp sights", "Kill shot",
    "Overcharge"). The fight always gave them. They are now in the weapon's info sheet (tap the "how it fires"
    card) under "Level steps", marked IN USE once reached.
    I first added them to the ladder on the page itself. The picture showed three more rows squeezing the
    big weapon picture at the top, so I moved them to the sheet. Both pictures were checked.
14. Word fixes:
    - Aegis: "+30 HP" (there is no shield, only the glow). Card line: "More health, wrapped in light".
    - Burst Fire Lv.3 on the pistol and sniper: "Bursts come faster". The bolts in a burst are not closer
      together; the bursts come more often.
    - Blaze "Long claws": "reach a little further" (the real gain is 8%, not 20%).
    - Inkwell "Thick ink": "puddles a little more often" (every 9th bolt instead of every 10th, not 50% more).
    - Ember "Hotter flame": "(not bosses)" (bosses burn at the same rate on purpose).
    - Patch "Loose Change": "About one enemy in three the scrap hits drops a coin".
15. **The NEW ENEMY card in the fight showed the inside name** ("Spike" for the Dagger, "Prime" for the Sentinel).
    It now shows the real name. No new text on the HUD, the same card.
16. **Planet 1 story note** called the stage 5 Thornwing "a young one" of the Hive Mother. Now: "That was one of
    her guards."
17. **Enemy intro cards.** The Nimbus line was cut off on its card, and it never said that the Nimbus throws
    lightning. New intros: Nimbus, Bulwark (cut off), Wrecker (drains your shield, throws rivets), Geode
    (shields crystals near it: break it first), Spitfire (drops lava where it dies). A smoke check now measures
    every intro against its card's two lines with the real font. All of them fit.
18. **Home "This stage" sheet** showed only an enemy's looks ("Gunner: A floating gun"). 16 enemies now have a
    short line of what they do ("Fires at your hero", "Dives at your base", "Fast swarm", "Tough; bursts into
    small ones"...).

## Rejected

None. All 25 were real. For the "cannot shoot" claim, the boss half was fixed in the wording (bosses keep their
attacks, which is the safer choice) and the spitter half in code.

## What was NOT checked

- Nothing was played by hand or on a phone. The fight changes (slows, side shots, drone, pulse) were checked by
  reading the code and by smoke, not by watching a fight. The long check (modes_check) was not run.
- Fixes 2-5 make some picks a little stronger or weaker than before, because they now do what the card says.
  The balance simulator was not run. (Deep Freeze and Ink Stain Lv.3 were made stronger here; undone, see "Fixed after review".) Arsenal Volley
  fires a quarter less often than before (as it says).
- No picture of the fight's intro card or of the Home "This stage" sheet. The intro text fit was measured,
  not looked at.
- Your call: whether the bosses should also be blinded by Ink Cloud (now the words say they are not).

## Fixed after review

A second look found that fixes 3 and 4 above were balance changes, not text fixes. Both are undone; only the
words changed. So the earlier lines "Deep Freeze and Ink Stain Lv.3 are slightly stronger" and "the freeze-solid
chance still starts at Lv.5 only" no longer hold. No balance number is changed now.

1. **Deep Freeze is back as it was.** A hit slows by the higher of the card (12% a level, up to 60%) and the
   shot's own frost slow, as before round 5. A hit can freeze an enemy solid whenever its slow reaches 60%, as
   before (a Frost with strong Frost Rounds can do that before Deep Freeze Lv.5). New wording: "Hits slow enemies
   at least 12%" (24, 36, 48), Lv.5 "Hits slow enemies 60%". The separate frost-hit fix (a frost hit no longer
   lowers a stronger slow) stays.
2. **Ink Stain Lv.3 is back as it was.** Inkwell's stream coat already slows 25-40%, so the card adds nothing
   to it; the 15-point extra slow (bosses too) is gone. New wording: "Coated enemies slowed at least 15%".
   Your call: whether Lv.3 should give Inkwell something real (that needs a balance test first).

Smoke prints SMOKE OK (its round-5 checks now test the old balance and the new words). Not checked: not played,
no balance run (nothing to measure: the numbers are as before round 5).
