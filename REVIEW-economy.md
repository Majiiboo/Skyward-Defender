# Economy review (30 November 2026, the build after dev369)

This follows `ECONOMY-audit.md` of 25 November. That audit's three fixes are in (the first rarity step asks for no essence, the last planet is weak to Energy, a lost bounty pays nothing). This review re-runs everything on today's game, adds a day-by-day test player, and looks for exploits.

Every price, reward, drop and timer below was read from the game's own tables by `tools/dev/economy_check.gd`. What a fight pays and how long it lasts was measured again today with real fights (`tools/balance_sim.gd`, 24 stages, 2 runs each).

**Read "The longer game" first.** It is the rebalance of 1 December. Everything below it describes the game as it was on 30 November, before that rebalance, and is kept as the "before".

## The longer game (1 December 2026)

Your brief: the Store was too generous, the game was over in two weeks, costs should rise so that getting stronger takes real play, a player who spends well or plays well should clearly move faster, nobody should be stuck, and I should not chase a day count or add waiting.

### What the model says now

Three players at an hour a day, and the average player at 20 minutes. "Fights" is the fair measure; days follow from play time.

| | Stage 10 | Stage 20 | Stage 30 | Stage 45 | Stage 60 | Fights to stage 60 |
|---|---|---|---|---|---|---|
| Skilled (wins with a kit 15% weaker, buys what makes him strongest) | day 1 | day 2 | day 3 | day 6 | day 8 | 102 |
| Average, an hour a day | day 1 | day 2 | day 4 | day 10 | day 15 | 186 |
| Careless (buys in no order, never saves for an Ascend) | day 1 | day 2 | day 6 | day 12 | day 22 | 270 |
| Average, 20 minutes a day | day 2 | day 4 | day 7 | day 17 | day 26 | 158 |

Before the rebalance all three hour-a-day players finished on day 7 or 8, in about 90 fights. Spending well or badly made no difference, because everything was affordable.

- **The first three days are as fast as before.** Stage 10 on day 1 or 2, stage 20 on day 2 to 4.
- **The three players now stand clearly apart**, and none is stuck. The careless one is held up by "coins for the Ascend" for 8 days in all, never for good.
- **Coins are now a real brake** from about stage 30 ("coins for hero levels" from day 6 or 7). Before, they never were.
- **A stage past 30 takes the average player 3 to 5 fights**, not 1.
- **The trap is gone.** The player who never opens Trials or the Forge reaches stage 60 on day 24. Before, he stopped at stage 44 for good.

### Before and after, day by day (average player)

| Day | 20 min: stage before | 20 min: stage after | 60 min: stage before | 60 min: stage after |
|---|---|---|---|---|
| 1 | 8 | 8 | 14 | 12 |
| 2 | 12 | 14 | 22 | 21 |
| 3 | 15 | 17 | 30 | 26 |
| 5 | 22 | 26 | 46 | 34 |
| 7 | 30 | 30 | 60 | about 40 |
| 10 | 39 | 35 | done | 45 |
| 14 | 54 | 41 | done | 59 |
| 15 | 58 | 41 | done | 60 |
| 17 | done (day 16) | 45 | done | done |
| 26 | done | 60 | done | done |

| On day 30 | 20 min before | 20 min after | 60 min before | 60 min after |
|---|---|---|---|---|
| Rook | Level 60, Mythic I | Level 44, Legendary | Level 80, Mythic III | Level 63, Mythic II |
| Weapon | 30 | 20 | 30 | 28 |
| Coins left over | 15,000 | 500 | 1,850,000 | 24,000 |
| Crystals earned, free | 4,408 | 2,865 | 4,594 | 4,049 |
| Alloy in hand | 13,100 | 14,600 | 47,200 | 42,700 |

The script prints every day for every player.

### Did it hit your bars?

- **Store not over-generous.** Free crystals a day with everything claimed: 81 before, 60 now (102 with the whole weekly event). The 20-minute player earns 2,865 in 30 days. About 9,000 crystals of things are for sale (heroes 3,890, stage offers 3,060, drone bodies 920, Season premium 800, Speed Pack 300), so that is about a third. The hour-a-day player earns 4,049, nearer half; most of the extra is Keycards from boss stages he replays.
- **Day-one haul.** The first Store visit no longer has the Epic Pod, the Weekly Pack or the Monthly Pack. The daily gift, the Daily Pack and the free Uncommon Pod are still there from the start. The 20-minute player ends day 1 with 120 crystals in all, down from 200.
- **Nothing piles up: only partly.** Coins no longer pile (first day with 100,000 idle: day 27, was day 17; "nothing left to buy" never happens in 30 days). **Alloy and Cells still pile.** The new Forge recipe turns them into shards, but the average test player only uses it when shards are what he is waiting for, which was rare. A player with several heroes will use far more Alloy (each weapon to level 30 now takes about 2,250).
- **No wall.** Every test player always had something affordable within the day.
- **Pilot XP is still dead after level 60.** The cap is in `turrets.gd`, which is not mine. Raising it is a one-number change there (`pilot_level`, the 60).

### What I assumed

- **Difficulty.** `REVIEW-difficulty-final.md` is not on main. I assumed stages past 10 need a kit 20% stronger than the 25 November table (in full from stage 30). If the game stays as easy as it was, the average hour-a-day player finishes on day 9, not 15. If it needs 40% more, day 18, and the 20-minute player day 36. Re-run with `ECON_HARD=1.0` or `1.4` to see.
- Today's Mission (up to 7 crystals a day) is not in the model.
- The test players keep one hero. They never lose a fight they are strong enough for.

### Every number changed, old and new

| What | Where | Old | New |
|---|---|---|---|
| Free Epic Pod | `store.gd` `FREE_EVERY` | once a day | once a week |
| Free Epic Pod, Weekly Pack, Monthly Pack | `store.gd` `FREE_FROM` | from the start | after stage 10 is cleared |
| Elite boss stage Keycard | `materials.gd` `stage_drop` (`first`) | Epic on every win | Epic on the first clear, Uncommon on replays |
| Boss stage win, any planet | `materials.gd` `stage_drop` (`duty_el`) | the planet's essence only | plus 1 essence of the hero on duty |
| Season pass, XP a tier | `season.gd` `TIER_XP` | 100 | 250 |
| Daily deal "Season XP" for 60 crystals | `deals.gd` | 150 XP | 300 XP |
| Hero level cost | `heroes.gd` `LEVEL_CUBE` | 60 + 30 x level | the same + 0.2 x level cubed |
| ... all levels to 10 / 20 / 30 / 40 / 50 | | 1,890 / 6,840 / 14,790 / 25,740 / 39,690 | about 2,300 / 14,100 / 52,600 / 147,000 / 340,000 |
| Weapon level cost | `gear_data.gd` `UPGRADE_CUBE` | 120 x level | the same + 2 x level cubed |
| ... all levels to 10 / 15 / 20 / 25 / 30 | | 5,400 / 12,600 / 22,800 / 36,000 / 52,200 | 9,450 / 34,650 / 95,000 / 216,000 / 430,650 |
| Base building level cost | `base.gd` `LEVEL_CUBE` | 150 x lv x (lv + 1) / 2 + 100 | the same + 20 x level cubed |
| ... one building to level 10 | | 25,650 | 66,150 |
| Ascend coins, Uncommon to Mythic V | `gates.gd` `NEED` hero coins | 2,000 / 6,000 / 15,000 / 40,000 / 60,000 / 90,000 / 130,000 / 170,000 / 220,000 | 2,000 / 10,000 / 30,000 / 80,000 / 120,000 / 170,000 / 230,000 / 300,000 / 400,000 |
| Salvage coins: rare / epic / legendary | `gear_data.gd` `DROP_COINS` | 1,000 / 2,500 / 6,000 | 900 / 1,800 / 3,500 |
| Parts for a weapon or drone level from 10 up (x = level - 9) | `parts.gd` `need` | Alloy 18 + 3x, Cells 4 + x/2, Cores 2 + x/4 | Alloy 18 + 9x, Cells 4 + x, Cores 2 + x/3 |
| Mastery kills, steps 1 to 5 | `mastery.gd` `KILLS` | 60 / 200 / 500 / 1,200 / 3,000 | 300 / 2,500 / 12,000 / 45,000 / 120,000 |
| Mastery coins, steps 1 to 5 | `mastery.gd` `COST` | 400 / 1,200 / 3,000 / 7,000 / 15,000 | 500 / 2,000 / 8,000 / 25,000 / 60,000 |
| Forge recipe "Hero Shards" | `materials.gd` `RECIPES` | none | 300 Alloy + 30 Cells + 6,000 coins = 5 shards for the hero on duty |
| Free stages (30 November) | `energy.gd` `FREE_STAGES` | 1 to 5 | 1 to 4 |

To undo a cost curve, set its `..._CUBE` number to 0.

**Mastery.** The weapon builder proposed 150 / 500 / 1,500 / 4,000 / 10,000. The model says the average player has 12,900 kills by stage 20, so all five would be open before the second planet ends. With 120,000, step 5 lands at about stage 44 for the average hour-a-day player and stage 48 for the 20-minute one. A skilled player, who fights less, gets it shortly after stage 60.

**Left alone, on purpose:** research, the star chart, power, the daily gift, the Daily Pack, the free Uncommon Pod, stage coin values (I cut salvage instead), shard income.

**Power.** A 20-minute sitting is about 6 fights, 30 power of the 240 a day. Power never stops that player. It stops the hour-a-day player after about 16 fights, around 45 minutes. It is no longer the only brake: coins now are too.

### Loose ends

- The Store shows "Free in stage 10" on the three held items. The wording comes from one helper so no layout was touched; the Store's owner may want "Free after stage 10".
- A weapon levelled at the old prices and then reset is refunded at the new prices. That only touches test saves.
- The mastery screen and any text that names the old kill numbers should be read once.

### What to watch in a real playtest

1. **Around stages 30 to 45**: does replaying a stage 3 to 5 times to afford the next level feel like "getting stronger" or like grinding? The two dials are `LEVEL_CUBE` (hero) and `UPGRADE_CUBE` (weapon).
2. **The first Ascend to Rare** (stage 15 or so): the hero's own essence now comes from boss stages. Does the player notice?
3. **The first Store visit**: does it still feel like a welcome with the big three held back?
4. **Stage 40**: the spike I measured on 30 November is still there as far as I know.
5. **Does anyone open the Forge's shard recipe** without being told?
6. **Elite**: is it still worth 8 power without an Epic Keycard on every boss?

## The short answer

- **A free player is never stuck on a price.** Coins, parts, shards and pilot level never stopped the test players on the way to stage 60. The only brakes were play time and power.
- **One trap remains**: a player who never opens Trials and never opens the Forge is stuck at stage 44 for good, waiting for 5 Energy Sparks. The new "Where to find it" sheet (part B) is the answer to that: the red chip on the Ascend sheet now tells him where to go.
- **One exploit closed**: stage 5 was a boss stage that cost no power. It could be replayed all day for Keycards and hero shards. It now costs 5 power.
- **One exploit closed**: setting the phone clock back a day handed out the daily gift, the spin, the daily quests, the Daily Challenge, the deals and the Patrol collects again.
- **Coins, Alloy and Cells pile up.** A one-hour-a-day player has nothing left to buy with coins on day 17 and holds 47,000 Alloy on day 30.
- **Crystals are generous.** A free player earns about 4,400 to 4,600 in 30 days. All eleven other heroes together cost 3,890.
- **Found on the way, not mine to fix: stage 40 is a spike.** The test kit that wins stages 38, 39 and 41 three times out of three won stage 40 once in five tries.

## The test player, day by day

He claims his dailies, opens his free pods, collects Patrol, plays the best stage he can win, and buys in a sensible order: an Ascend as soon as he can (he saves up for it), a new building when a slot is free, otherwise the cheapest next step. He keeps Rook and levels one weapon. He never spends a crystal. He never loses a fight he is strong enough for, so read the days as "at best".

| | 20 minutes a day | 60 minutes a day |
|---|---|---|
| Stage 10 | day 2 | day 1 |
| Stage 20 | day 5 | day 2 |
| Stage 30 | day 7 | day 3 |
| Stage 45 | day 12 | day 5 |
| Stage 60 | day 16 | day 7 |
| Fights in 30 days | 167 | 366 |
| Rook on day 30 | Level 60, Mythic I | Level 80, Mythic III |
| Weapon | 30 (day 13) | 30 (day 7) |
| Base, four buildings | all 10 (day 15) | all 10 (day 8) |
| Coins in hand, day 30 | 15,000 | 1,850,000 |
| Crystals in hand, day 30 | 4,408 | 4,594 |
| Alloy / Cells in hand, day 30 | 13,100 / 1,750 | 47,200 / 7,800 |

A two-hours-a-day player clears stage 60 on day 3 and has Rook at Mythic V, level 100, by day 30, with 8.7 million coins left over.

The 60-minute player, first week:

| Day | Stage | Rook | Weapon | Base | Coins | Crystals | Waiting on |
|---|---|---|---|---|---|---|---|
| 1 | 14 | Lv.20 Uncommon | 6 | 3/3/3 | 4,300 | 272 | power |
| 2 | 22 | Lv.30 Rare | 8 | 3/3/3/3 | 14,800 | 530 | power |
| 3 | 30 | Lv.40 Epic | 11 | 4/4/4/4 | 14,500 | 802 | power |
| 4 | 39 | Lv.40 Epic | 11 | 4/4/4/4 | 38,300 | 902 | power (saving 40,000 for Legendary) |
| 5 | 46 | Lv.50 Legendary | 20 | 6/6/5/5 | 300 | 1,053 | power |
| 6 | 55 | Lv.50 Legendary | 26 | 7/7/6/6 | 1,900 | 1,393 | power |
| 7 | 60 | Lv.50 Legendary | 30 | 10/10/9/9 | 2,700 | 1,679 | nothing: campaign done |

The script prints every day for every player, with a second line of what he holds (each material, shards, drone, chips).

## The first day each system becomes the brake

| System | 20 minutes a day | 60 minutes a day |
|---|---|---|
| Power | never (he ends each day with about 30 left) | day 1, in the first sitting, after about 16 fights |
| Coins for levels | never | never |
| Base levels | never | never |
| Pilot-level doors | never (he is level 14 at stage 12; the door is 12) | never |
| Hero shards | never in the campaign | never in the campaign; after it, from about day 10 |
| Essence | never, if he uses Trials or the Forge | the same |
| Research lab time | from the first project (one runs at a time; all 40 levels are 9 days of lab time) | the same |
| Nothing left to buy with coins | not in 30 days | day 17 (day 7 at two hours a day) |

So until stage 60 the game is paced by power alone. After stage 60 it is paced by shards.

**The one real trap.** I ran the 60-minute player with every free thing claimed but no Trials and no Forge. He reaches stage 30 on day 3 and then waits on "5 Energy Sparks" from day 4 to day 240. He ends at stage 44 with 8.6 million coins and 14,700 crystals that cannot help: Energy Sparks drop only on the last planet, and crystals cannot stand in for an Ascend. This is the same trap as in the 25 November audit, one step later (Rare in place of Uncommon). I did not change a number for it. The sheet in part B now sits on that exact red chip.

## Things that pile up, and things that are scarce

**Pile up (dead after the first weeks):**
- **Alloy.** Everything one hero, his weapon and four buildings will ever need is about 5,000. All 60 first clears alone pay 4,200. The 60-minute player holds 47,000 on day 30.
- **Plasma Cells.** 7,800 in hand on day 30. The only large sink is crafting essence (10 Cells and 2 Cores each).
- **Rotors.** 130 to 600 in hand. The drone uses a handful.
- **Coins**, from day 17 at an hour a day.
- **Pilot XP.** The pilot stops at level 60 and the highest door is 55. The 20-minute player is level 60 on day 16.
- **Other heroes' essences** (3 or 4 of each) for a player who keeps one hero. Harmless.

**Scarce, on purpose:**
- **Hero shards.** 1,710 to take one hero to the top. A boss stage on the right planet pays 2 or 3 a win. This is the long game.

**Made only in the Forge (no drop at all):** Gyro and Flight Core. Prime Coil drops only from late bounties and Expedition 9 and later. None is a wall, because Alloy overflows: a Coil is 90 Alloy, 1 Core and 3,800 coins of crafting.

**No material is without a source.** A smoke check now fails if one ever is.

## Crystals

Coming in every day with everything claimed: about 81, or 122 with the whole weekly event. The largest daily items: the free Epic Pod (24), daily quests (15), the Daily Challenge (11).

One-time: about 3,000 (trophies 950, bounties 630, the Collection book 500, star chests 420).

In 30 days the test players earned 4,408 (20 minutes), 4,594 (60 minutes) and 5,829 (two hours). A player who only fights and claims quests earned 2,328.

What that buys: Ember (650), the Season premium row (800), the Speed Pack (300), and still most of the other heroes. All eleven other heroes cost 3,890 together. So yes, free crystals buy meaningful things. If anything they buy too much: nothing in the game needs crystals, and the test players never spent one.

## Exploits and loops checked

| Checked | Result |
|---|---|
| Stage 5 free and a boss stage | **Was open, now closed.** About 25 wins an hour for no power: 25 Keycards, 50 shards, 25 essences and 31,000 coins an hour. |
| Phone clock set back a day | **Was open, now closed** for the daily gift, spin, daily quests, Daily Challenge, deals and Patrol collects. |
| Phone clock set forward | **Open, cannot be closed offline.** Power, free pods, research, Patrol, every daily and the welcome-back gift all trust the device clock. Worth a second look once cloud saves exist. |
| A lost bounty | Closed since the last audit. It gives the power back and keeps no coins or parts. |
| Weapon reset refund | Pays back exactly what the levels cost. No profit. See the warning below about old saves. |
| Turret refund (old saves) | Pays once, guarded by a flag. |
| Pod pity | No profit. An Uncommon Pod bought for 40 crystals pays back 1.4; an Epic for 120 pays back 23; a Legendary for 300 pays back 40. |
| Crafting and merging | One-way only. Nothing can be sold or broken down, so no loop. |
| A daily claimed twice across midnight | No. An unclaimed quest is lost at the reset, not paid twice. |
| Redeem codes | Once each per save. |
| Repeat quests | Grow slower than their goals. About 22 coins a win at the limit. |

Two things to know:

- **The day changes at midnight UTC**, not at the player's midnight. For you that is 7 pm. Dailies, the spin, deals and the calendar all flip then.
- **Warning for the one-weapon change.** An old save's weapon levels were copied to every hero when weapons became per-hero. Those copies were never paid for. If the other builder refunds "lost" weapons by what their levels cost, an old save is paid many times over for levels bought once. Refund only what was paid, or only one copy.

## Sources that dwarf the rest (power is their only limit)

These are not zero-cost loops, so I left them alone. They are the biggest taps in the game by far.

- **Elite boss stages pay an Epic Keycard on every win.** A day's power is 30 wins: 30 Epic Pods, about 690 crystals and 80,000 coins a day, plus 60 essences and 120 shards. That is over five times everything else a day together.
- **Standard boss stages pay an Uncommon Keycard on every win.** A day's power is 48 wins. Crafted three at a time into Epic Keycards, that is about 380 crystals a day.

## Proposed number changes (not applied: your call)

The "after" figures here are worked out from the model's numbers, not re-run, because these are fixed tables I did not want to change without your word.

| Change | Before | After |
|---|---|---|
| Elite boss stage: the Epic Keycard on the first clear only, an Uncommon one on replays | up to 690 crystals a day from Elite replays | about 230, the same as a Standard boss stage |
| Free Epic Pod once a week, not once a day | 81 crystals a day; 4,594 in 30 days | 61 a day; about 3,900 |
| Season pass: 250 XP a tier, not 100 | all 30 tiers in about 7 days at an hour a day | about 16 days |
| A Forge recipe that eats the piles: 200 Alloy + 20 Cells + 5,000 coins for 5 shards of the hero on duty | 47,000 Alloy idle on day 30; shards are the wall | the pile becomes about 1,000 shards over a month |
| Rare step: 3 Energy Sparks, not 5 (the first three Energy trial steps pay 6) | the "lost" player stuck from day 4 | still stuck without Trials or the Forge, so I prefer the sheet |

## What I changed

| Change | Before | After (model) |
|---|---|---|
| `energy.gd`: free stages 1 to 4, not 1 to 5 | 20-minute player: stages 10 / 20 / 30 / 45 / 60 on days 2 / 5 / 7 / 12 / 16. 60-minute player: days 1 / 2 / 3 / 5 / 7 | the same days exactly. The 25-wins-an-hour free farm is gone. A new player starts with 60 power, so his first run is not held up. |
| Clock set back (`spin.gd`, `deals.gd`, `patrol.gd`, and one comparison each in `progress.gd` and `promotion.gd`) | a day's free things again each time | nothing |

The stage 5 change touches a decision you made at dev138 (stages 1 to 5 free). Putting it back is one number in `energy.gd`.

## The fight numbers moved since 25 November

Fights are a quarter to a half longer (stage 10: 150 to 205 seconds; stage 30: 187 to 248; stage 60: 156 to 230). Coins are about the same, except the last planet: stage 60 pays about 9,800 a win, not 3,700, because its salvage is Legendary. All 60 first clears together are now 155,000 coins and 3.1 hours of fighting.

## Part B: the "Where to find it" sheet

`sources.gd` holds one table for coins, crystals, power, pilot XP, season XP, event tokens, every part and material, and every hero's shards. The lines are read from the real drop code, the recipes, the pod tables, Patrol, the bounties and the rest, so they cannot drift. `Sources.show(host, id)` opens the bottom sheet: picture, name, how many you have, the places, and a Go button on those with a page.

It opens from:
- the Ascend sheet: tap the shards chip or a material chip;
- the Base page: tap a LEVEL UP button that is dark for want of a part or coins;
- the old Workshop Craft tab: tap a material chip.

Not hooked: the Forge page. It is the live craft page now and belongs to another builder. One line there would do it.

I captured the sheet for Energy Spark, Prime Coil and Rook's shards, and drove a real tap on the Ascend sheet's shard chip. All four looked right.

## What I did not check

- **How strong a kit a stage needs** is still the table measured on 25 November. Today's fights are longer and stage 40 is a spike, so the day counts could be a little optimistic.
- The proposed changes were not run.
- The Go buttons were not tapped through to their pages, only checked to point at real pages.
- The sheet was not seen on a phone.
- Elite, Horde, Boss Rush and the Expedition are in the tables but the test player does not play them.
- The clock checks were read from the code and covered by the model, not tried on a phone.

## To run it again

```
printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_side_econ"\n' > override.cfg
godot --headless --path . --script res://tools/dev/economy_check.gd > economy.txt
godot --headless --path . --script res://tools/dev/sources_dump.gd
rm override.cfg
```
