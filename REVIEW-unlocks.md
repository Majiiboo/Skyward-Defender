# Review: hide what is locked, one Next card, unlock pacing, NEW chips (2026-12-02)

Rudy: "Whatever unlocks later, don't show it: under Modes a new player sees just the Campaign;
when something unlocks, its card shows up. Spread out the unlocks so it is never everything at
once and never 20 hours of nothing."

## What changed, in plain English

**Locked things are hidden, not greyed.**
- Modes: a new player sees only the Campaign card. Every other mode appears when it opens
  (before: all eight showed as dark cards with a padlock and a stage).
- Home: the Standard / Elite switch only appears once Elite is open (after stage 25). Before, it
  showed from the start and said "Elite unlocks at level 10" when tapped, while Modes said stage 25.
  Now there is one rule for both.
- Heroes: the Base, Drone and Forge tabs were already hidden. On the Base tab, buildings you
  cannot build yet are gone (before: dark cards with "Stage 14"); the Core sub-tab appears with the
  Core Pulse (stage 7); the "Research Lab: Stage 12" padlock line is gone; closed pods no longer
  carry a padlock and "Stage 10" under them, and tapping one shows "Next: Pod 3 · stage 10".
- Drone tab: bodies and guns a pilot level opens later are gone (before: dark cards "Pilot Lv.14").
- Store: the Event tab appears with the weekly event (stage 18). Offers shows Weekly and Monthly once
  their free pack is free (stage 10) and Stage once a stage offer exists. The Daily Spin square
  appears at stage 4, the Season Pass square at stage 8, the deals at stage 6 (before: padlocks).
- Quests > Career: the two padlock lines (Repeat quests, Hero contracts) are gone.

**One "Next" card.** A small quiet pill: the picture, NEXT in cyan, then "Expedition · stage 15".
Nothing to tap. It shows the very next unlock on Home (under the goal line; hidden when the goal
line already names that stage), and on Modes, Base, Drone and Quests the next one that appears
there. It counts systems, modes, buildings, pods, planets, the second hero, each Expedition on the
ladder and the chip rarities, so late in the game it still has something a few stages away.

**NEW chips.** One gold NEW chip (UIKit.pin_new), always at the top-right corner of the thing,
a little over its edge. It stays until the thing is tapped once. It is on: a mode card, a Home
button (Patrol, Season, Research), a Heroes tab (Base, Drone, Forge), a hero who has just joined
(his face in the roster), a look he has just got (the Looks square and the look's tile), Store
sections (Spin, deals, Weekly/Monthly, Stage offers, Season Pass, Parts, Looks, the Event tab).
Buildings and drone parts keep the NEW chips they already had (TabKit, their own seen lists).
The first time a thing appears it also grows in once with a soft flash (UIKit.pop_new; off on
battery saver).

**Safety.**
- Anything a save already had open stays open, even when its stage moves later (save
  "unlocks_kept", written on every Home visit; an old save not yet settled is judged by the old
  stages). A mode already played (Elite, Horde, Boss Rush, an Expedition under way or done) always
  stays on Modes.
- An old save gets no flood of NEW chips: the first time a list is looked at, what is there counts
  as seen. A new save takes its stage-1 things as seen on its first Home.
- Horde and Boss Rush were missing from the unlock table (they opened with no word). They now get
  the usual one-line unlock moment; a save that already has them is not told again.
- Dev mode shows everything and no Next cards.

## The unlock table (stage = the stage you clear)

| Stage | Opens now | Before |
|---|---|---|
| 3 | AUTO, Repeat quests | same |
| 4 | Daily Spin, **Patrol** | Daily Spin only |
| 5 (boss) | The Base: pod 2, Shield Generator, Repair Bay; first stage offer | same |
| 6 | Elements, Bounties, Hero contracts, Deals | the same + Patrol (five at once) |
| 7 | Core Pulse, Today's Mission | same |
| 8 | Season Pass, Armory, Uncommon chips | the same + Forge |
| 9 | Trials and Promotion | same |
| 10 (boss) | Second hero, planet 2, pod 3, Med Bay, twists, speed x1.5, Weekly/Monthly packs | same |
| 11 | **Forge** | nothing |
| 12 | Horde, Research Lab, Hull Plating | the same + Loadouts |
| 13 | **Loadouts** | nothing |
| 14 | Hangar | same |
| 15 (boss) | Expedition | same |
| 16 | Reactor | same |
| 18 | Weekly event, pod 4 | same |
| 19 | Expedition 2 | same |
| 20 (boss) | Planet 3, Radar, Epic chips | same |
| 21 | Boss Rush | same |
| 23 | Expedition 3 | same |
| 25 (boss) | Elite (Modes and **the Home switch**), Refinery | Home switch at pilot Lv.10 |
| 26, 30, 34, 37, 41, 45, 49, 53, 57 | Expeditions 4 to 12 | same |
| 30, 40, 50 (bosses) | Planets 4, 5, 6 (50: Mythic chips) | same |
| 35 | Legendary chips | same |
| pilot Lv.8 | Drone (about stage 7-12) | same |

Moved by me: Patrol 6 -> 4, Forge 8 -> 11, Loadouts 12 -> 13 (only these are decided in
unlocks.gd). The rest are the systems' own numbers in files other builders own (runs.gd,
events.gd, bossrush.gd, research.gd, season.gd, base.gd, deals.gd, spin.gd); unlocks.gd now reads
those numbers instead of keeping its own copies, so the two can never disagree.

Pace check: something new every 1-2 stages from 3 to 16; then 18, 19, 20, 21, 23, 25, 26, 30...
The longest gap after stage 25 is four stages (about three days for a light player at the
7-weeks pace). Stages 1-2 open nothing on purpose (the first fights teach flying).

## Pictures

captures_review/unlocks_s<stage>_<page>.png for a new save (s1), stage 6 cleared (s6), stage 16
(s16) and stage 40 (s40): home, modes, heroes, store; plus s6_base and s16_offers. The saves are
made up (no real kit), with the hint cards off so nothing covers the page. The stage-16 save
marks the Expedition as not yet seen, to show the NEW chip; the stage-6 save does the same for
the Base tab.

## Not checked

- On a phone. The pop-in animation and the chip overhanging the tab strip are seen only in
  still pictures.
- Weapon steps and power cards got no NEW chip: their pages (weapon_steps / hero_cards) are
  not mine to edit in this round; the card list on the hero page already shows locked cards with
  their hero level, which is a level inside an open system and was left.
- The NEW chip of buildings (tab_kit.gd) sits beside the name, not at the top-right corner: not
  my file.
- A whole playthrough by hand: the order of the unlock moments was checked only through smoke
  and the stage saves.

## Small questions for Rudy

- Should the Next card be tappable (a one-line "what it is")? It is quiet and not tappable now.
- Patrol at stage 4 gives a little more early income (about two stages earlier). Fine, or back to 6?
- Stage 6 still opens four things (Elements, Bounties, Hero contracts, Deals), and stage 10 about
  seven. Spreading them means moving other systems' own gates (Deals.DEALS_FROM in deals.gd, the
  Bounties and contract gates), which other work owns right now, and Elements at 6 matches the
  first essence the game pays. Suggestion: Deals to stage 7 or 8, Bounties or Hero contracts to an
  empty stage (14, 16 or 17). Say yes and it is a small change.

## Fixed after review (2026-12-02)

- A save that had picked Elite under the old pilot-level gate is put back on Normal on Home AND
  in the save, so PLAY no longer starts an Elite fight while Home shows Normal.
- The NEW chip owns the top-right corner while it shows: the red dot and the Modes card's state
  tag (NEW TODAY, TRIAL OPEN...) wait under it and come back once the thing is opened.
- The Expedition teaser names only the next Expedition you will actually play (no
  "Expedition 8 · stage 41" when 1-7 are open and unplayed).
