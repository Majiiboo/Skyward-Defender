# Hero quests (2026-12-02)

Rudy: "I want each hero to have its own quests that you can unlock as well. Like destroy 100 bugs with Sparks."

## What was built
- **Every hero has a ladder of ten quests** done with him on duty. One step is live at a time. Claiming it
  opens the next one: that is the "unlock".
- **Only heroes you own can claim.** A hero you do not own shows his ladder shut, a padlock on his live step,
  and an "Unlock <name>" button that opens the Heroes page.
- **Where:** Quests > Career > **Heroes**. At the top is a row of twelve faces, six across. Your heroes come
  first; the others are dark with a padlock. A red dot on a face means he has something to claim. Under the
  faces is the picked hero's ladder:
  - a header with his face, name and element, ten small marks (green = done, gold = ready, cyan ring = live,
    dark = still to come) and "4/10";
  - the live step, big: a picture, the words ("Kill 500 bugs"), a bar, the reward, and the gold **Claim** when
    it is done (otherwise a "Go" button);
  - the next two steps, dimmed, with a padlock.
  - Under the ladder is his **contracts** card (the old Career > Heroes view). It shows from stage 6, as before.
    When the ladder has a Claim, the contract's button is an outline, so the screen has only one gold button.
- **Hero page chip:** an owned hero's tag row on the Heroes page now has a small chip, "Quests 3/10". It turns
  gold when a step is ready. Tapping it opens Quests on that hero's ladder.
- **Red dots:** a ready step lights the Career tab, the Heroes sub-tab and the hero's face. It also counts for
  the Quests button on Home (`Progress.attention` and `has_claimable`).
- **Shard sources:** the "where do I get shards" sheet now lists "Hero quests".
- **The fight screen:** nothing new on it.

## Counting
- It counts once, at the end of every fight, in the same place the contracts are counted (`battle.gd`
  `_end_run`). That covers the campaign, Elite and every mode: Horde, Boss Rush, Expeditions, trials, the daily
  and events. It does not count the Try window, which never ends, or a borrowed-kit anomaly week, which the
  contracts skip as well.
- It counts for the hero on duty only (`_hero_id`).
- The save key is `"hero_q": {hero: {kills, wins, ability, bosses, maxed, evolve, held, step}}`. These are
  lifetime counts that start on the day this lands, so an old save starts at zero.
- **No double counting:** a fight is counted only once, even if the fight-end routine runs twice
  (`_hq_counted`). A fight resumed after a crash is counted once, at its real end. The kills from before the
  crash are counted then, because they were never counted before.
- What each kind counts:
  - **kills:** bugs killed in the fight.
  - **wins:** fights won.
  - **ability:** times the ability was used.
  - **bosses:** fights won on a stage that has a boss or mini-boss (`StageData.boss_kind`).
  - **maxed:** power cards taken to their top level in the fight.
  - **evolve:** evolutions taken in the fight.
  - **held:** fights won with the base above half (the same test as the base star).

## The ladder (the same for every hero)
| Step | Quest | Coins | His shards | Crystals |
|---|---|---|---|---|
| 1 | Kill 100 bugs | 150 | 3 | |
| 2 | Win 5 stages | 200 | 4 | |
| 3 | Use ability 25 times | 250 | 5 | |
| 4 | Kill 500 bugs | 350 | 6 | |
| 5 | Max 3 cards | 450 | 8 | |
| 6 | Beat 3 bosses | 600 | 10 | 5 |
| 7 | Evolve a card | 800 | 12 | |
| 8 | Win 10, base over half | 1,000 | 15 | 5 |
| 9 | Kill 2,000 bugs | 1,300 | 18 | |
| 10 | Kill 8,000 bugs | 2,000 | 25 | 10 |
| **One ladder** | | **7,100** | **106** | **20** |
| **All twelve** | | **85,200** | **1,272** | **240** |

**Against the economy (REVIEW-economy.md):**
- **Crystals:** one ladder pays 20, which is under one day's normal income (about 34 a day). All twelve
  together pay 240, about a week, and that is spread over months, because each ladder needs a hero you own.
- **Shards:** 106 per hero takes him to about his 4th star (the first steps cost 5, 15, 40 and 100). Taking one
  hero to the top costs 1,710 shards, so the ladder is a push, not a shortcut.
- **Coins:** small next to the stage income.

**Not done:** each hero's own quest kind (Frost bugs slowed, Ember bugs burned, Sparks arcs and so on). The
fight does not count those yet, and counting them would mean edits deep inside the fight's hit code. All
twelve ladders are the same shape. They could be added later as an 11th step per hero.

## Checks
- **smoke:** SMOKE OK, with a new `_check_hero_quests`. It checks that:
  - an old save starts at zero;
  - a fight's end counts for the hero on duty only;
  - a loss counts kills but not wins, bosses or a held base;
  - the step becomes ready and lights the Career dot;
  - a claim pays coins and his shards once and opens the next step;
  - a second claim is refused;
  - a hero you do not own cannot claim;
  - the crystal cap holds;
  - every kind has a picture.
- **tools/dev/heroq_test.gd** (new, needs an override.cfg) runs a real stage, ends the fight **twice**, and
  checks that the hero on duty's tallies rose once (37 kills, 1 win, 2 abilities) and no other hero's did:
  HEROQ TEST OK.
- **modes_check:** MODES OK, 78 of 78.
- **Pictures** (captures_review/):
  - heroq_rook.png: Rook, owned, a step ready;
  - heroq_rook_claimed.png: after the claim, 4/10, the next step live;
  - heroq_hollow.png: a hero you do not own;
  - heroq_gear_orbit.png: the chip on the hero page, on the most crowded tag row (role chip too).

## Not checked
- **Not seen on a phone.** Things to look at there: the twelve faces are 60 px each, so check the touch size,
  and check the scroll.
- Not played by hand. The claim was tested through the debug hook (`_dbg_claim_one`), not a real tap.
- The gear-page chip's tap that opens Quests on the right hero was not run. It uses the root meta
  `quests_hero`, read in `quests.gd` `_build`.
- **Balance:** how many weeks a ladder takes was not measured. A guess: steps 1-4 take a day or two with your
  main hero, and 8,000 kills take a few weeks.
- **Repeated face and name:** the contracts card under the ladder repeats the hero's face and name. It is
  tidy, but it says the same thing twice. One idea: fold the contracts into the ladder card later.

## Small taste questions for Rudy
1. Should each hero get his own special quest (Frost: slow 500 bugs)? This needs counting inside the fight.
2. Keep the contracts as well, or fold them into the ladders? They overlap: both pay his shards for kills and
   wins.

## Review fixes (second pass)
- Hero page: the "Quests n/10" chip keeps its small look, but its tap area now reaches 44 px tall (12 px above and
  below the chip, 8 px either side), the touch rule. Not yet tapped on a phone.
- Quests > Heroes: "Go" on another owned hero's ladder now puts THAT hero on duty first (saved), then goes to the
  fight, so the fight counts for his ladder. Before, you flew as whoever was on duty and his ladder got nothing.
- "Where do I get this" (sources.gd) for a hero's shards now opens Quests on THAT hero's ladder.
- quests.gd reads the hero asked for with str() (a number there stopped the page building; only the capture tool
  could send one).
