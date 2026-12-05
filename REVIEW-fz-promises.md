# Keep the broken promises (freeze item 3)

Written 4 Dec 2026 by Claude. This is item 3 of LONGEVITY-MAP.md: rewards players can see and chase but that were empty. Five fixes. Plain English first; file names at the end.

## 1. Weapon chips now always have a place

**Before:** a weapon had three chip slots, opening at Lv.10, 20 and 30. They filled up with the weapon's own chips: its new shape, its capstone and the hero's Specialty. A chip you bought for coins had nowhere to go unless you pulled out your own shape.

**Now:** every weapon gets a **fourth slot** at Lv.10. It takes bought chips only (Frag, Cryo, Sure Shot and the rest). It sits apart from the three, after a thin line. It is **round**, where the others are hexagons, and says "Any chip" when it is empty. When you reach Lv.10 the "chip slot" moment adds "Plus a slot for any chip."

- The three old slots work exactly as before. Saves keep what they had.
- In the weapon menu the numbers now read "Chip slots 2 / 4" at Lv.10 (was "1 / 3").
- When old saves fold their extra weapons into one, a leftover chip lands in the new slot instead of being left out.
- The fight reads the new slot like the others: it has no new code of its own.

## 2. The "pilot untouched" step

This is the third star of every campaign stage, step 3 of Today's Mission (on Sundays it pays the Recruit Beacon) and the weekly event's +5.

**Measured first** with the simulator's "human" pilot (0.25 s reactions; misses about one dodge in three), with the kit a player normally has at that stage:

| Stages | Wins | Wins with no health lost | Wins losing under 10% | Under 25% |
|---|---|---|---|---|
| 4 and 8 | 7 | **7** | 7 | 7 |
| 10 to 50, normal kit | 16 | **0** | 0 | at most 1 (the first run did not print the share) |
| 10 to 40, kit of a player 10 stages ahead (replaying for stars) | 11 | **0** | 0 | 3 (all stage 10) |

From stage 10 on, the hero always gets hit. In those wins he lost between 17% and 107% of his full health (healing included). So "untouched" was out of reach for anyone past the first planet. Today's Mission runs on your best stage, so step 3 and the Sunday beacon were out of reach too.

**Now:** the rule is "lose under a tenth of your health", as the map suggested. It is one number (UNTOUCHED_SHARE = 0.10) and covers all three places. Rewards are unchanged. The words changed to match: "Lose under 10% health" in place of "Take no damage" and "Pilot untouched". The daily quest "Win a stage with no damage" now reads "Win a stage with 3 stars", which is what it always counted.

**Honest caveat:** even a tenth was not reached in these 27 test wins. The bot plays a little worse than a careful person, so a careful player may manage it, but probably not often. See question 1.

## 3. The Lv.95 hero milestone does something now

**Before:** the milestones repeat every 60 levels, so Lv.95 gave "every 6th shot fires a twin" again. He already had that from Lv.35 and it is an on/off switch, so Lv.95 gave nothing.

**Now:** Lv.95 is his **Veteran edge**: one weapon chip in his own style, built into him rather than into a slot. It fires half again as seldom as the same chip fitted in a slot (a small extra at the top of a long climb). It uses that chip's own effect and flash, so nothing new is drawn and no text is added to the fight screen. His page names it, for example "Veteran edge: a Sure Shot chip, built in".

| Hero | Chip | Hero | Chip |
|---|---|---|---|
| Rook | Sure Shot | Orbit | Drill |
| Sparks | Arc | Patch | Bounty |
| Cpt. Frost | Cryo | Tundra | Frag |
| Hollow | Shock | Inkwell | Cryo |
| Nyx | Tracer | Mirage | Splitter |
| Ember | Incendiary | Blaze | Overload |

All other milestones (Lv.35 twin, 50 pierce, 60 bursts, Lv.100 crit) are unchanged.

## 4. Spare shards at red 5 turn into Recruit Beacons

**Before:** once a hero reached red 5, his shards had no use (only his ability upgrades, three at most).

**Now:** on the Heroes page, once a hero at red 5 has 10 spare shards, a dark square appears left of the gold LEVEL UP button. It shows the beacon picture, "+6" (how many beacons his spare shards make) and a red dot. A tap turns every full 10 into one Recruit Beacon and says so ("60 shards: +6 Recruit Beacon"). Shards still needed for his unbought ability upgrades (up to 80) are kept back first, so nothing he still needs is taken. The plan said "at the Forge". It sits on the hero's own page instead, because that is where you look at a hero at the top. (The page's old shard line is hidden in today's layout, so the square sits beside the gold button.)

## 5. The Veteran look: honest until Luna paints it

You decided to keep the promise: Luna paints the Veteran look as a colourway of each hero's pose. The game was already set up for her pictures. Her file `art_src/poses/<hero>_basic_veteran_pose.png` (cut by the pose cutter) makes the look appear and become the hero's, also for players who finished the quests earlier.

What was missing: nothing in the game said the quests lead to a look. Now each hero's quest card has a quiet last row, **"Veteran look · Top quest reward"**:
- **No picture yet** (today, every hero): his face as a dark shape and a "Coming soon" tag. No stand-in art.
- **Picture in:** her portrait in a gold frame. Once his quests are done it reads "Yours", with a dark **Looks** button that opens his page.

**For Luna (12 pictures, plus 12 small ones if she likes):** `art_src/poses/<id>_basic_veteran_pose.png` for rook, sparks, frost, hollow, nyx, ember, orbit, gizmo, tundra, inkwell, mirage, blaze. Optional: `<id>_basic_veteran_portrait.png` for the roster picture. A colourway of his basic pose, the way Rook's Arcade and Toxic are of Neon Runner. The name says "Veteran": worn, decorated, battle-tested; never one colour all over.

## What was NOT checked

- The new stage-3 rule **by hand**: the numbers come from the bot only.
- The Veteran edge **in a played fight at Lv.95**: a short headless check confirmed the chip is added. Nobody has watched how often it triggers.
- On a phone: the four sockets side by side (about 330 px wide on a 480 screen; each is 74 px, so taps should be fine). Seen only in PC captures.
- The new "Lose under 10% health" line on the stage start and pause screens was not captured. It replaces the old line; nothing was added to the fight screen.
- The Veteran look **with real art**: no hero has the picture yet, so the "Yours" and Looks-button state was built but never seen on screen with her art.
- Balance: the new chip slot makes every weapon a little stronger from Lv.10 (one more bought chip). That is deliberate and small, and it is left for the big balance pass.

## Questions for Rudy

1. **Stage 3 (the third star):** in the bot's 27 wins, even "under a tenth of health" was never reached. Play a few stages yourself. If you never get it either, should it be "under a quarter"? That is a one-number change.
2. **The spare-shard button:** beside his LEVEL UP button (as built), or at the Forge as the plan first said?

## Where it lives (for Claude)

- chips.gd: CHIP_SLOT, CHIP_SLOT_LEVEL, SLOT_COUNT, slot_level / slot_open / open_slots. Rows of four; old rows of three read with the fourth empty. gear.gd _chip_sockets (round socket), _chip_sheet (general chips only for the chip slot), the Lv.10 moment line; arsenal.gd settle (a leftover chip goes into the chip slot last).
- promotion.gd UNTOUCHED_SHARE / untouched(); daily_steps, daily_finish and events.gd points_for take the share. battle.gd _hp_share() is in the "KEEP THE PROMISES" block at the end; the star, objectives, mission and event calls were changed in place. progress.gd d_perfect1 wording.
- heroes.gd MILESTONE_TOP, VETERAN_CHIP, VETERAN_EVERY_K, milestone_n, milestone_at(lv, hid); stats carry "veteran". battle.gd _veteran_edge (end block), called after `_chips = chip_live.chips`.
- beacons.gd SPARE_PER_BEACON, spare_shards, spare_beacons, turn_in. gear.gd _spare_btn, _on_spare_turn_in.
- hero_quests.gd VETERAN, veteran_ready, veteran_tex. quests.gd _hq_veteran.
- tools/balance_sim.gd prints "untouched: the hero lost N% of his health" per run. smoke: _check_fz_promises (at the end). gear.gd _dbg_chips takes a slot ("_dbg_chips|3" = the chip slot).

## Pictures checked (PC captures, 480 x 960)

- weapon_sockets.png: the Lv.12 pistol: three hexes, and the round chip slot holding Frag.
- weapon_chip_slot_empty.png: the round slot empty ("Any chip"), with a red dot because a bought chip could go in.
- chip_slot_drawer.png: the chip slot's drawer lists bought chips only.
- hero_page_spare.png: Rook at red 5 with spare shards: the beacon "+6" square beside LEVEL UP.
- level_sheet_lv95.png: the Level Up sheet at Lv.94: "Lv.95 perk: Veteran edge: a Sure Shot chip, built in".
- quests_rook_done.png / quests_sparks_open.png: the "Veteran look · Top quest reward · Coming soon" row, on a finished ladder and an open one.

Checks: SMOKE OK; long check MODES OK, 78 of 78. A headless fight check: Rook Lv.95 fights with a Sure Shot every 15th shot added to his chips; at Lv.94, nothing added.

## Fixed after review (4 Dec 2026)

Five small findings, all fixed (details in REVIEW-fz-promisesfx.md):
- **Veteran row:** "Yours" and the Looks button now need the look to be in his Looks drawer (HeroQuests.veteran_ready). A portrait cut on its own no longer counts; veteran_tex returns null until the look is in.
- **Veteran edge:** each chip works once a shot (battle.gd _chip_shot). With Overload both fitted and built in (Blaze), a shot where both lined up hit x6.25; now x2.5. The built-in copy still fires on its own shots.
- **"Untouchable" achievement:** now reads "Win 10 stages with 3 stars." (was "without taking damage").
- **Step 3 words:** built from UNTOUCHED_SHARE everywhere (Promotion.untouched_text / daily_step): the Mission page, its fight objectives, "Still open today", and the campaign stage sheet, which still said "Take no damage" (found while fixing).
