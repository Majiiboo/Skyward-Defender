# Economy review (30 November 2026, the build after dev369)

This follows `ECONOMY-audit.md` of 25 November. That audit's three fixes are in (the first rarity step asks for no essence, the last planet is weak to Energy, a lost bounty pays nothing). This review re-runs everything on today's game, adds a day-by-day test player, and looks for exploits.

Every price, reward, drop and timer below was read from the game's own tables by `tools/dev/economy_check.gd`. What a fight pays and how long it lasts was measured again today with real fights (`tools/balance_sim.gd`, 24 stages, 2 runs each).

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
