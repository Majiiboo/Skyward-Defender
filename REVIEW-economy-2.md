# Economy and Store, round 2 (2026-12-02)

Plain English for Rudy. What was wrong, what I changed, what the numbers say now, and what
I did NOT check. The balance sheet (BALANCE.md sections 3.8, 3.9, 3.10, Known problems 8-13
and the Change log) has every dial.

## The short version

- **Epic pods are now earned only.** Nothing in the game sells an Epic Keycard or opens an
  Epic Pod for crystals any more. Smoke checks every shop for it.
- **Every coin a fight pays goes through the one income dial** (StageData.COIN_PAY). The
  Salvage power card, the salvage coin piles and Boss Rush rounds all slipped past it.
- **One price table.** A crystal is worth 20 coins everywhere. Every deal and stage offer
  is priced from what its contents are worth, by one rule, and smoke checks the rule.
- **The 7-week pace is kept:** the 20-minute-a-day player clears stage 60 on day 49 (was
  day 51); the hour-a-day player on day 31 (same as before).

## 1. Epic Keycards were for sale

Before: an Epic Keycard was in Today's Deals (80 crystals), in the Store (120), in every
stage offer from stage 10 (up to 6 of them in the stage-60 offer), in the premium season
track (7 a season), the Epic Pod itself opened for 120 crystals, and the extra spins
(30 crystals each) had a 3% Epic Keycard wedge.

Now:
| Where | Before | Now (same worth) |
|---|---|---|
| Epic Pod | Keycard, or 120 crystals | Keycard only. The card shows "Keycard needed" (outline button) and the Keycards you hold |
| Store Keycards | 1 Uncommon, 1 Epic, 5 Uncommon | 1, 3 and 5 Uncommon |
| Today's Deals | Epic Keycard 80 cr | 8 Plasma Cells 30 cr |
| Stage offers | Epic Keycards k / 2 | Plasma Cells 2k |
| Season premium | Epic Keycard at tiers 5-25, two at 30 | 3 Uncommon Keycards each, 6 at 30 |
| Spin | Epic Keycard wedge (3%) | 3 Uncommon Keycards (same wedge, same odds) |
| Weekly Pack paid part (hidden) | "Cores + an Epic Keycard" | "Cores + 5 Uncommon Keycards" |

Still earned: boss first clears (every 10th stage), Elite boss stages, the event track, the
free season track's last tier, star chests, the 30-day gift, Expedition prizes, Boss Rush
laps, the Uncommon counter. Epic pods a week (49 days): light 1.8 -> 1.7, regular 2.3 ->
2.0, heavy 3.1 -> 3.0, skilled 1.9 -> 1.9. The small drop is the spin's Epic wedge.

**One door left open:** the Forge turns 5 Uncommon Keycards + 1,500 coins into an Epic one,
and Uncommon Keycards can be bought (40 crystals). So 200 crystals + coins still makes an
Epic key. The Forge is the merging builder's file (materials.gd); close it there if you want
it airtight.

## 2. Coins that went around the income dial

| Leak | Before | Now |
|---|---|---|
| Salvage power card | ADDED +0.15 a level to the coin multiplier. At stage 60 (dial 0.17) that was +150% coins, at stage 1 +85% | +15% a level (+25% the top one) of whatever the fight pays: +85% at most, the same at every stage. Its card text ("+15% coins") is now true |
| Salvage coin piles | Flat 150 / 400 / 900 / 1,800 / 3,500 whatever the dial | Through the dial: a stage-60 Legendary pile 3,500 -> 735, stage 10 unchanged. The end screen shows the real amount |
| Boss Rush | 200 coins a round, flat: 5,400 for a 27-round run | A round pays 0.6 x the stage's ordinary-bug coins x the dial: 143 (stage 21), 127 (30), 120 (40), 128 (50), 93 (60). About a campaign minute's coins a round at stages 21-50; less at 55-60. The Boss Rush sheet's "Coins a round" shows it |
| Horde | An Uncommon Keycard every 10 waves, every run, won or lost | No Keycard from a run; the milestones still pay one (first time) |

Because the salvage piles were a big part of a late win, I raised the dial's rows so a won
fight pays what it did: 20: 0.5 -> 0.54, 30: 0.3 -> 0.335, 40: 0.25 -> 0.305, 41-45: 0.42 ->
0.48, 46-55: 0.25 -> 0.29-0.31, 60: 0.17 -> 0.21 (one more row at 56). Each planet's five
stages together pay within 4% of before. Boss stages pay a little less (their salvage pile
shrank), the stages between a little more. Patrol, which reads the same dial, pays a bit
more late (it is small).

## 3. One price table

Before, the shops disagreed: "3 Power Cores" cost 70 in Deals but 45 in the Store; the
6,000-coin deal gave 133 coins a crystal while the Coin Pouch gives 20; the late stage offers
cost about a fifth of what was in them; the $0.99 crystal pack was the best rate and the
"best value" $49.99 pack was not.

Now (Deals.COIN_CR, Deals.worth): a crystal = 20 coins; a part or material its Store price;
a hero shard 6; a Season XP point 0.2.
- **Store**: Coin Pouch 20 coins a crystal, Coin Crate 22 (a bulk bonus). Unchanged.
- **Today's Deals**: worth minus about a third, rounded down (37-44% off, as the hint says
  "a third or more"): 3 Uncommon Keycards 75 cr (worth 120), 8 Plasma Cells 30 (48),
  12 Hero Shards 45 (72), 3 Void Cores 25 (45; also renamed, they were called "Power
  Cores"), 3,000 coins 95 (150), 300 Season XP 35 (60); coin deals 30 Alloy 750c,
  8 Plasma Cells 600c, an Uncommon Keycard 500c.
- **Stage offers** (once each): half their worth. Stage 5: 85 crystals (600 coins, 2
  Uncommon Keycards, 10 shards). Stage 60: 495 (7,200 coins, 6 Keycards, 32 shards, 24
  cells, 4 cores; worth 996). All twelve: 3,445 crystals (was 3,060, but they held Epic
  Keycards and much more coin).
- **Real-money packs** (still hidden, REAL_MONEY false): 60 / 330 / 720 / 1,600 / 4,500
  crystals for $0.99 / 4.99 / 9.99 / 19.99 / 49.99 = 61, 66, 72, 80, 90 a dollar. The best
  value is the best value. The one-time Starter Pack is about 88 a dollar.
- A paid spin (30 crystals) is worth about 29.5.

## 4. Star Chart price and hero shards

- **Star Chart:** there was no jump. talents.gd has always divided by 10.0 (star 9 costs
  5,130 coins, star 10 6,000; the "2,700" in the old note was a misreading). Smoke now checks
  the curve is smooth.
- **Shards:** measured, the hero you play is never held back by shards: boss and Elite wins
  on the planets weak to his element pay him again and again (the hour-a-day player had 686
  spare Rook shards on day 49). The wall is for a SECOND hero: about 415 shards from things
  that pay once (contracts 193, hero quests 106, his trial ladder 115) plus 30 a week from
  the event store. I eased the last three red stars (300 / 400 / 500 -> 250 / 300 / 350):
  star 10 asks 1,410 shards instead of 1,710. His red stars are still months of play.

## 5. Daily crystals and the new hero quests

- Daily: 33.3 crystals a day without the weekly event (the model's 34), 52.8 with it. Daily
  quests are 14.6 of it (8 a day; 3 of 14 pay crystals, plus 10 for all done).
- Day one: 73 crystals for the 20-minute player (unchanged by this round).
- Hero quests: 20 crystals per hero over ten steps, 240 for all twelve. Small, earned once,
  spread over weeks: fits the model. No change.

## 6. The measure: 49 days, tools/dev/economy_check.gd

| Player | Stage 60 before | Stage 60 now | Stage 40 now | Epic pods a week now |
|---|---|---|---|---|
| Light (20 min a day) | day 51 | day 49 (7.0 weeks) | day 23 | 1.7 |
| Regular (an hour) | 31 | 31 | 14 | 2.0 |
| Heavy (two hours) | 13 | 13 | 6 | 3.0 |
| Skilled | 14 | 13 | 6 | 1.9 |
| Careless | 57 | 56 | 13 | 1.8 |
| Fights only | 36 | 35 | 16 | 1.3 |
| Never finds trials | 30 | 31 | - | 1.7 |

A won fight (light player, on arrival): stage 40 994 coins (was 1,138), stage 50 1,392
(1,544), stage 60 2,312 (2,437); those are boss stages, which lost a little; the stages
between gained a little. Kit on arrival at stage 60 (light): Rook Lv.39 Epic, weapon 18,
base 8s, the same as before.

economy_check.gd now also prints THE PRICE TABLE (every shop item's worth against its price,
where an Epic Keycard can be bought: "NOWHERE", crystals a dollar per pack), counts the hero
quests, opens the Epic Pod with its Keycard, and puts salvage inside the dial.

## Pictures

captures_review/econ2/ (not in git): store00000039.png (the pods: the Epic Pod shows
"Keycard needed" as an outline button and the Keycards held), offers00000039.png (Today's
Deals: 3 Void Cores 25, 3,000 coins 95, 8 Plasma Cells 600 coins), epic00000069.png (an Epic
Pod opening with its Keycard).

## Not checked

- No fight was re-run: the coin numbers come from the measured fights in economy_check.gd
  with the new dial. Boss Rush and Horde coins were never measured in a real run (the test
  players skip both); the Boss Rush figure is the rule's output.
- The Salvage card change was not seen in a fight.
- Patrol pays a little more late (same dial), not measured.
- sources.gd (not my file) still says Horde pays "for every 10 waves survived" for Keycards;
  true now only for barrels and rotors. The Forge door (section 1) is still open.
- Not on a phone; the Stage offers tab was not captured.

## Taste questions for Rudy

1. Close the Forge door too (no Epic Keycard from Uncommon ones bought with crystals)?
2. Boss Rush pays about a campaign minute a round at stages 21-50 and less at 55-60. Fine,
   or should the top stages pay more?
3. Deals at "a third or more off" and stage offers at half price: right size?

## Round 3 (a check of this work found four holes; all four fixed)

1. **An Epic Pod could still be bought, through the Forge.** Five Uncommon Keycards make an
   Epic one at the Forge, and the Store sold Uncommon Keycards (40 crystals each), so an Epic
   Pod cost about 200 crystals. Now **no Keycard of either kind is sold**: the Store's
   Keycards sub-tab is gone (its big square sells the planet's essence instead), the two key
   deals are "2 Cores + 4 Cells" (35 crystals) and "Void Core" (150 coins), stage offers give
   800 coins for each key they held, the season premium track gives coins for its keys, a
   spin bought with crystals never lands on a key wedge (the free spin of the day still can:
   taking those away too made the light player 2 days slower), and an Uncommon Pod opened
   with crystals gives a Void Core where its counter's Epic find had an Epic Keycard.
   The Forge recipe itself is untouched (another builder's file); it now only ever eats
   earned keys. Smoke checks every shop and both pod paths.
2. **Patrol's salvage piles went past the income dial** (a stage 60 Legendary pile paid
   3,500 where a fight pays 735). They go through it now. Patrol an hour at full speed:
   stage 20 180 -> 160 coins, stage 40 221 -> 127, stage 60 389 -> 134. Patrol is small next
   to fights: the regular player reaches stage 60 on day 32 (was 31), the rest unchanged.
3. **Boss Rush paid less a round the further you got** (143 at stage 21, 93 at 60). A round
   now pays the best of the rule over every stage from 21 up to yours: 143 (21-29), 155
   (30-44), 161 (45-60). A full 27-round rush at stage 60 pays 4,347, about two campaign wins.
4. **"Where do I get this" was wrong twice**: it still promised a Keycard for every 10 Horde
   waves, and offered the Epic Pod for crystals. Now each pod gets its own line saying how
   IT opens (Epic: "an Epic Keycard"), and the Horde line only names what a run really pays.

Measured again (economy_check, 49 days, same tool): stage 60 on day light 51, regular 32,
heavy 13, skilled 13, careless 55, fights only 35, never finds trials 30. Epic pods a week
1.6 / 2.1 / 2.7 / 1.7 / 1.9 / 1.3 / 1.9. Crystals a day unchanged (33.3, 52.8 with the
event). Note: the "light, day 49" in section 6 does not reproduce on this branch merged with
main: the same tool gives day 51 before round 3 too, so round 3 did not move it.
Not checked: the Store page without its Keycards tab and the spin sheet's new odds line were
not looked at in a picture.
