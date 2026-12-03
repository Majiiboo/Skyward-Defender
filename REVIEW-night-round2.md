# Night round 2 (2026-12-03): player-journey findings, checked one by one

Four read-only checkers followed four player journeys (a new player, spending, the fight flow, old saves) and
reported 16 bugs. Each one was read in the code before anything was changed. All 16 were real. 15 are fixed
with small changes (one of them, 12, only partly). 1 needs a decision from Rudy, so it was not changed.
No balance numbers were changed (prices, rewards, enemy stats, unlock stages).

Smoke check: SMOKE OK (0 failures), with a new check for each fix (`_check_night_round2` in tools/dev/smoke.gd).

## Fixed

1. **The "A NEW HERO JOINS YOU" moment could be lost for good** (hub.gd).
   Before: if Home opened straight onto a tab (for example the loss card's "Level up Rook" button after
   stage 11), Home marked the Sparks moment, What's New and the stage offer as seen, then never showed them,
   because the tab was already covering Home.
   After: when Home opens onto a tab, none of these moments is marked seen. The next normal visit to Home
   shows them.

2. **A lost fight after stage 10 said "SPARKS JOINS YOU" again** (battle.gd).
   Before: the gift hero stayed remembered, so losing the next stage showed Sparks' face and "SPARKS JOINS YOU"
   on the loss card.
   After: the end of every fight clears it first, and only the win that really gives him sets it.

3. **Stage 10 promised a "NEW SUIT: COMMANDER ARMOUR" that changes nothing** (battle.gd).
   Before: the card said "Wear it from the Heroes page", but Rook has worn that armour since stage 1 and the
   Heroes page has no suit switch.
   After: the two lines show only if the rookie suit is ever switched back on. The card is now shorter.

4. **"A free supply pod is waiting" when only the Daily Pack was free** (goals.gd, hub.gd).
   Before: the Home line opened the Pods tab, where nothing was free, and it hid "Level up Rook" until he
   found the pack.
   After: a free pod still says "A free supply pod is waiting" and opens Pods. A free pack now says "A free
   pack is waiting" and opens Store > Offers on that pack (Daily, Weekly or Monthly).

5. **"Scrap Belt is weak to Sparks: fly him" opened the page on Rook** (goals.gd, hub.gd).
   Before: the tap opened the Heroes page on the hero on duty, so a new player could spend coins on the
   wrong hero.
   After: the goal carries the hero it names, and the Heroes page opens on him.

6. **Day 7 of the daily gift showed an Epic Pod it does not give** (store.gd).
   Before: the day 7 cell showed an Epic Supply Pod picture. Day 7 actually pays 500 coins and 15 crystals.
   After: the cell shows its crystals and the number, like the other days, a little bigger and still in its
   own purple frame. The reward is unchanged.

7. **"300 Season XP" deal could waste most of what was paid** (deals.gd).
   Before: with the season track almost full (for example 1 XP of room left), the deal still took 35 crystals
   and added only the XP that fitted.
   After: the deal is locked ("Season track nearly full") when the track has less room than the deal sells.

8. **Upgrades just after midnight did not count for the daily quests** (progress.gd).
   Before: a level-up, a building or a Forge merge made before the day's quests were first saved was counted
   into the day's starting number, so "Buy 2 upgrades" stayed at 0/2.
   After: the day's quests are set up first, then the action is counted, the same way a fight is counted.

9. **300 crystals could go on one stray tap while scrolling the Store** (store.gd).
   Before: the Legendary Pod (300), "10 · 2,700", the Speed Pack (300) and stage offers spent at once.
   After: from 100 crystals up, a small sheet asks first ("Open the Legendary Pod? 300 crystals" with Open /
   Cancel), as the Lab's Rush already does. Cheaper buys are unchanged. If he cannot pay, there is no
   question: it says "Not enough crystals" as before.

10. **Pausing during the winning flight could lose the whole win** (battle.gd).
    Before: after the last enemy died, the pause menu (button, phone Back or the app going to the background)
    could still open. Home > Leave from there skipped the end of the fight: no coins, XP, stars or next stage,
    and the fuel was gone.
    After: the pause does not open during the winning flight (about 3 seconds). The end card comes as normal.

12 and 15. **A mode request left in the save could start the wrong fight** (promotion.gd, hub.gd,
    stage_map.gd, quests.gd).
    Before: an older build saved "Horde" before checking the fuel, and pressing Back while an Expedition hero
    landed left "Expedition fight". The next Campaign PLAY then started that mode instead of the chosen stage,
    after charging that stage's fuel.
    After: Home drops any such leftover request when it opens, and every Campaign PLAY (Home, the Campaign
    page, a quest's Go) clears it before the fight. Mode pages still go straight to their fight, so nothing
    else changes.

13. **Continuing after a crash gave back too little** (battle.gd).
    Before: "Take no damage" was earned even if the hero was hit before the crash. Parts picked up before the
    crash were lost. Coins from before the crash could show +0.
    After: the crash note also keeps the damage taken, the parts, the gems, the kills by enemy and the
    abilities used, and puts them back. Coins are counted again straight away. A note from an older build
    still counts the hero as hurt if his health was not full.

14. **A crashed fight could continue with another hero's cards** (battle.gd, hub.gd).
    Before: if a different hero was put on duty before CONTINUE, he got the first hero's cards.
    After: CONTINUE puts the hero who flew the fight back on duty. If that is not possible, the note is dropped
    and a fresh fight starts, so the cards never mix.

16. **Old saves got the beginner's AUTO ring** (battle.gd).
    Before: after the update, a player who has used AUTO for weeks (but had it off last time) got the
    breathing ring round the AUTO button for a whole fight.
    After: a save that has ever tapped AUTO is treated as already shown.

## Not changed

11. **A lost bounty still pays XP** (battle.gd). Real: a lost bounty gives the 5 fuel back and pays no coins,
    but it still pays pilot XP, season XP, weapon mastery and quest kills, so it can be repeated for free.
    Not changed because there are two fair fixes and the choice is Rudy's: (a) a lost bounty pays nothing at
    all, or (b) a lost bounty keeps its fuel (no refund) and pays like any lost fight.

## Partly fixed

- 12 (the Expedition Back while landing): the leftover request is now cleared on Home and by every Campaign
  PLAY (see 12 and 15 above). The Back button on the Expedition map is still not blocked during the 0.26 s
  landing. That was left alone because the safety net covers the harm and the map's timing is delicate.

## Not checked

- Nothing was played by hand or on a phone. The new "ask before spending" sheet, the day 7 cell and the
  "free pack" Home line were not seen in a picture.
- The crash-continue changes were checked by reading the code and by smoke only. tools/dev/resume_test.gd was
  not run.
- The long check (modes_check.gd) was not run.

## Fixed after review

- **"X is weak to Y: level him up" quietly put the weaker hero on duty** (goals.gd, from fix 5). Real: the
  goal carried the hero it names, and the Heroes page opens an owned hero by putting him on duty (gear.gd
  _tap_hero then _select_hero, which saves). So with Rook Lv.20 on duty, a tap on "Scrap Belt is weak to
  Sparks: level him up" and the next PLAY flew Sparks Lv.9 without the player ever choosing him.
  After: only "fly him" opens the page on the named hero (that line asks for the switch). "level him up"
  opens the Heroes page on the hero on duty, as before fix 5; the player taps the other face himself if he
  wants him. A view-only way to open an owned hero was not built: the rest of the page (weapon tile, suit,
  showcase) follows the hero on duty, so it would need a wider change.
  Smoke: "level him up" carries no hero, "fly him" names Sparks. Smoke OK. Not seen in a picture or played.
