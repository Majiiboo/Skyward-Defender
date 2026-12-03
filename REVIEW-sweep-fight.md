# Fight sweep (2026-12-02 night): twelve fight bugs fixed, four small builds

One area of the "go over the whole game" sweep: the fight (battle.gd). A reader went through the fight's code
and listed twelve suspected bugs. I checked each one in the code myself before touching it: all twelve were
real, all twelve are fixed. Then the four open items of the fight were built or checked.
No balance number was changed (prices, rewards, enemy stats, wave sizes, drop rates, unlock stages).

## Bugs fixed (before -> after)

1. **The victory flight was not safe.** When the last enemy died, shots already in the air kept flying while the
   hero did his closing flight (he cannot dodge then). Before: a glob landing a second after "STAGE CLEAR" could
   empty the base and the screen said BASE LOST: no pay, no unlock, the power spent. A hit on the hero cost the
   "Take no damage" star or even the fight. In a rare case the end of the fight ran twice (coins paid twice, the
   loss card over the win card). After: the moment the stage is won, the shots left in the air pop, the hazard
   circles and poison walls go, nothing can hurt the hero or the base any more, and the end of a fight runs once.

2. **Second Wind gave up to five extra lives.** The card says "once a run". Before: after it saved him, the next
   level of the same card switched it back on, so a fight could hold five saves; a fight restored after a crash
   also switched it back on. After: once it has saved him, it is spent for that fight. Its card is no longer dealt
   again in that fight (it would do nothing), and a crash restore remembers that it was spent.

3. **Music: Off in the pause menu did nothing.** Before: the button changed its word but the music played on
   until the next screen. After: Off stops it at once, On starts the fight music again.

4. **Damage numbers on shielded enemies were wrong.** Before: a hit on a bubble-shielded enemy floated its full
   number ("10") and added it to the damage list even when the bubble took all of it and the enemy lost nothing;
   a Geode-warded crystal showed 10 and lost 7.5. Worse, the bubble on the ONE enemy hit also stopped the blast and
   the arcs on the enemies around it. After: the number and the damage list show what got through (as the
   abilities already did); the blast and the arcs hit the neighbours at full strength again.

5. **Gold Rush paid even when not cleared.** The banner says "clear it for a pile of coins". Before: when the wave
   timer pushed the next wave in over a Gold Rush wave that was still alive, the pile was paid anyway. After: the
   pile comes only when the wave is cleared (the same rule as the shield mend between waves).

6. **A lost bounty never said the power came back.** Before: the power was refunded, but the end card only said
   BOUNTY FAILED. After: the card says "Not this time. Your N power is back."

7. **The Hive pecker's last peck on the shield.** Before: with any base damage cut (armour, buildings), the peck
   that should break the shield was cut twice and left a sliver; the next two or three pecks then each shook the
   screen, buzzed the phone, fired Reflective Barrier and could use up Bastion Plate's free block meant for a real
   crash. After: that peck breaks the shield cleanly with the shield's own moments (sound, shards, emergency
   shield, Aegis, Bastion), and pecks still never shake the screen or fire the base perks.

8. **The hero's own card gained a level after a crash.** An Epic hero starts every fight with his card at Lv.1.
   Before: when a crashed fight was put back, that free level was counted again (a card at 3 came back at 4; at 5
   it showed "6 / 5"), and an old Expedition attempt gave it one more level every fight. After: the card comes back
   at the level it had.

9. **Execute did not always execute.** Nyx's Execute (and Ember's Firestorm on spores) is meant to kill outright.
   Before: on a planet that resists the hero the hit was x0.9, so a big enemy lived on with a tenth of its health.
   After: it always kills.

10. **The red flash when the hero is hit never showed.** The screen edge was meant to flash red the moment he
    loses health. Before: since the switch to HP (November) the flash read a timer that never got high enough, so
    it never appeared. After: it shows for a third of a second on every hit (no text; it is the old flash, back).

11. **Poison through a block.** Before: when the Guard drone or Mirage's dodge stopped a Hive Mother poison glob or
    a Thornwing poison wall, the hit was blocked but the poison still ate 10% of his health. After: no hit, no
    poison.

12. **A wingmate's assist cut the hero's own move short.** Before: when the wingmate fired during the hero's own
    timed move (Hollow's Phase Storm, Rook's Volley, Orbit's Night Watch, Mirage's Mirror Image), it replaced it;
    Hollow's "nothing can hurt him" could end in the middle. After: the wingmate waits for the hero's move to end,
    then fires (his charge is not wasted either).

Also fixed while there: **the loss card stood about 500 px taller than its contents** (a long empty panel under
the buttons on every lost stage; its advice line measured one letter a line before it knew its width). It now
fits what is on it.

## The four items built

1. **Loss screen.** Already there before me (built earlier today): HERO DOWN when the hero fell, BASE LOST when
   the base did, and one gold advice line. New: when the hero on duty can be levelled with the coins in hand, the
   gold line says "Level up Rook, then try again." and a gold **Level up Rook** button opens the Heroes page on
   him. When he is at his cap and ready to ascend, the same as **Ascend Rook**. Retry turns dark then (one gold
   button a screen); without anything to buy, Retry stays the gold button and the line gives a play tip as before.
   Picture: captures_review/sweep_fight/loss00000069.png.
2. **An evolution with nothing beside it.** Since the new rule (main card at Lv.3 + its partner), a ready
   evolution comes inside an ordinary pick, so the earlier fix for a lone evolution no longer applied: it showed
   "LEVEL 5 · Choose a power card" over one card at the left edge, with a Refresh that could only deal the same
   card again. Now it is titled **YOUR FIRST EVOLUTION** (just **EVOLUTION** once he has taken one before), "Tap to
   take it", the card in the middle, no Refresh, and the hint under it says only "Hold it to read more". A pick of
   one or two cards now stands in the middle too. Picture: captures_review/sweep_fight/evo_crop.png.
3. **Stage 5 boss shards.** Already done by the heroes builder: a boss pays shards of a hero you own of the
   planet's weak element, else the hero on duty, never a hero you do not have (heroes.gd hero_for_planet_owned,
   with its smoke check). I only corrected a comment in the fight that still described the old rule.
4. **AUTO, the first fight it is open.** Before: a ring breathed out from it for 5 seconds in fights up to stage
   6, easy to miss. Now: in the first fight in which AUTO is open, a soft ring breathes out from it every 1.6
   seconds for the whole fight, until it is tapped (no text). After that fight it never shows again.
   Picture: captures_review/sweep_fight/auto_ring.png (four moments of the ring).

## Rejected

None of the twelve. One fix differs from the reader's suggestion: for the wingmate (12) the reader proposed
skipping the assist; I made it wait instead, so it is not wasted.

## Checks

- smoke.gd: a new block "FIGHT SWEEP" holds each fix and build in place (the closing flight, Second Wind, the
  bubble's numbers, the clean shield break, the crash restore, Execute, the red flash, poison through the Guard
  drone, the waiting wingmate, the loss button, the first-evolution title, AUTO's ring). One older check was
  updated to the new wording of the same line. SMOKE OK.
- Pictures of the three visible changes (above), from real windowed runs (a new capture hook, `_dbg_hero_down`,
  opens the loss card as when the hero fell).
- Real fights in the simulator, no script errors. The same nine fights before and after (test pilot "human",
  the expected kit, stages 10, 13 and 20, three each): before 0/3, 0/3, 2/3 won; after 1/3, 0/3, 1/3. Two wins
  in nine both times: no sign the fixes moved the difficulty (nine fights is only a noise check).
- Seen on the way, NOT mine to tune: stage 13 was lost six times in six (before and after), the base falling in
  waves 5 to 9 at about 90 seconds while the hero stays healthy (the Wrecker grabs, "first base hit wave 2").
  Stage 10 was lost five times in six. Worth a look by whoever tunes the difficulty (KNOWN OPEN 1).

## Not checked

- Nothing was played by hand or on a phone. The music switch was not listened to.
- A real crash and restore was not done end to end (the restore itself is in the smoke check).
- An old-style Expedition attempt (from before the Expedition cards) was not played.
- The Ascend button on the loss card was not seen in a picture (same code as Level up).
- The red flash was not seen in a picture (it lasts a third of a second).
- The long check (modes_check.gd) was not run.
- Balance: a few fixes move it slightly. The blast and arcs are a little stronger next to shielded or warded
  enemies (as before the bubbles came), Execute kills on resisting planets, Second Wind saves once, Gold Rush pays
  only when cleared. Not measured beyond the short run above.

## Fixed after review
- **Item 4 changed balance; taken back.** The sweep let the blast and the arcs (Arc Weld, Chain Spark) hit the
  neighbours with the full hit, before the bubble or Geode ward of the enemy hit. Before the sweep they carried what
  got through, so blast and arc heroes would have done up to 1/WARD_KEEP more area damage against warded packs.
  Now: the number and the damage list still show what got through (the real fix), and the blast and the arcs carry
  what got through, exactly as before the sweep. No balance change. The balance note above ("the blast and arcs are
  a little stronger next to shielded or warded enemies") no longer holds.
- Open for Rudy: should a bubble on one enemy also soften the blast on the enemies around it? (It does, as always.)
- Smoke checks updated (fight sweep item 4, Sparks' build-up). Smoke OK.
