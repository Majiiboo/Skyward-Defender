# Review: wording in Rudy's style (2026-12-02)

What Rudy asked: short, plain flavour lines; under them a small, quiet list of what you actually get,
with the real numbers; "enemies", never "bugs", in the menus; plain reward words; short tips.
About 380 pieces of player text changed in 41 game files. Nothing about how the game plays changed.

## The new layout: flavour line + small stat list
- One shared piece, `UIKit.stat_list(lines)`: small (12 px), dim blue-grey lines, one per item.
- **Power cards** (cards.gd): every card's `desc` is now a flavour line with no numbers; what the pick
  gives comes from `Cards.LEVELS` (the real per-level numbers). Evolutions and bonds got a `stats` list;
  the nine base cards too. `Cards.flavour(id)` and `Cards.stats(id, lvl, shape)` feed:
  the card pick in the fight (menu, not the fight screen), the hold-a-card panel, the card book.
- **Hero special moves** (heroes.gd ABILITIES): `text` = flavour, new `stats` list; the ability
  sheet shows flavour, the list, and "Cooldown N s" (the head no longer repeats the cooldown).
- **Core Pulse / theme powers / Nova Burst** (base.gd): `Base.power_flavour` / `Base.power_stats`;
  the Core tab shows the power's name, the flavour line, the list and "Cooldown N s" (with the
  player's own cooldown cuts, and Nova's longer wait).
- **Promotion** (modes.gd, promotion.gd): the rank card shows its number and name, then
  "Permanent:" and "+6% attack / +6% base shield and hull" (`Promotion.rank_gives`).

## Before -> after (examples)
| Where | Before | After |
|---|---|---|
| Railshot (evolution) | Every 5 seconds he holds a beam that burns every bug in the column above him; pierced bugs take +25% for each one passed | **A burning beam straight up the sky** / small: A beam every 5 s, held 1.3 s · Pierced enemies take +25% each |
| Heavy Bolts (card, pick 3) | Damage +15% | **Bigger, hotter shots** / small: Damage +15% |
| Reflective Barrier | Each hit the shield takes fires a bolt back | **The shield strikes back** / small: Each hit on the shield fires a bolt back |
| Crossfire (Rook's signature) | Damage +25%, and a ring of energy round him hurts every bug inside it | **A ring of energy around you** / small: +25% damage, -15% damage taken · The ring hurts every enemy inside |
| Volley (Rook's move) | 4 seconds at two and a half times the fire rate | **A burst of rapid fire** / small: 4 s at 2.5x fire rate · Cooldown 40 s |
| Nova Burst | Every bug on screen is gone; a boss takes a big hit. A long wait | **Clears the screen of all enemies** / small: A boss loses 15% of her health instead · Cooldown 154 s |
| Promotion unlock | Trials: a tough fight for your hero. The first win pays 10 of his shards, and 5 shards let him ASCEND past Lv.10 ... | Trials: collect shards to ascend your hero. Promotion: beat one hard fight to grow stronger for good. |
| Pilot ranks | Win once, stronger for good: +6% attack, +6% shield and hull. | Beat a trial once to rank up for good. / card: 1 · Cadet, Permanent: +6% attack, +6% base shield and hull |
| Today's Mission, Open Sky | The shield starts down. Every coin counts three times. | Nothing to hide behind, for better rewards. |
| Store, Keycards | Keycards drop on boss stages, in Elite and on Horde and Boss Rush milestones. Essence and gear ... | Earn Keycards from bosses, Elite and Horde. |
| Where shards come from | Boss stages (every 5th) on the Scrap Belt with this hero on duty: 2 or 3 a win | Scrap Belt bosses, with this hero |
| Coins pop-up | Every bug you put down drops some. They pay for levels, buildings and research. | Dropped by enemies. Spend them on upgrades. |
| Lose screen tip | Hit her while the gold ring is on her: every shot then counts for more than double. | Hit her weak point while it glows. |

## Short tips (lose screen, battle.gd `_loss_tip`)
One short line, picked at random for the situation:
- can afford a level: "Level up Rook, then try again."
- lost to the boss: "Hit her weak point while it glows." / "Save your ability for the boss."
- the hero fell: "Keep moving: dodge their shots." / "Save your ability for a crowd." / "Stay out of their line of fire."
- the base fell: "Catch the low enemies first." / "Stop runners before they reach the base." /
  "Tap the core when the base is in trouble." (once the Core Pulse is open) / "Buildings make the base tougher." (once buildings are open)
- Boss intros shortened to the same kind: "Her hold opens to drop Mites. Hit her while it is open!"

## Enemies, not bugs
Every menu string that said bug/bugs now says enemy/enemies (cards, heroes, abilities, weapons,
chips, base, quests, sources, modes, twists, Store, tips). Kept on purpose: the campaign story
(the Hive's swarm, campaign.gd), the loading-screen joke ("Counting bugs..."), and the Hive's own
enemy intros in stage_data.gd (they ARE bugs).

## Numbers checked against the code
Every number shown was read from the effect code (battle.gd _fuse, _ability_effect, _hk_ability,
_use_pulse, the theme powers, the base cards). smoke.gd now checks the key ones against battle.gd's
own constants (PULSE_CD, NOVA_WAIT_K, SIG_DMG, BEAM_CD/BEAM_T, FAN_N/FAN_CD, WALL_CD/WALL_T,
WM_DRONE) and that every card, evolution and ability has a flavour line and a stat list. If someone
re-tunes those numbers, smoke fails and names the line to update.

## Pictures (captures_review/)
words_cardpick.png (pick with Railshot, Heavy Bolts, Reflective Barrier), words_cardbook.png
(Railshot in the card book), words_ability.png (Volley sheet), words_core.png (Core tab),
words_promotion.png (rank card), words_lose.png (lose tip). The stat lists are small and dim,
nothing is clipped.

## Not checked / left for later
- On a phone: the 12 px stat lines may be small on the S25; they read fine at 480 wide on the PC.
- The hold-a-card panel and the fight's card list (pause) were not captured.
- Buildings and drones kept their existing short line + icon-and-number chips (already that shape);
  no new stat list added there. Drone/base long texts the audit suggested deleting were left alone.
- Ability stat lists now follow the upgrades bought (Heroes.ability_stats) and the cooldown is the real wait (levels, Star Chart, base, Lab, the 50% floor), as the Core tab.
- Some audit items were left as they were where the numbers are the point (building stat lines,
  research lines, twist modifiers), or the text was already replaced since the audit (What's New).
- Evolution stat lines that have no single number in the code (Hunter Swarm's drill, the rings'
  effects) say what happens in words.

## Review round (fixes)
Fixed against the code: the ability sheet cooldown (was the rarity base wait) and its stat list (now with the
upgrades bought); Heroes.cd_total gets battle.gd's ABILITY_FLOOR; Hunter Swarm every 10th shot on a rifle;
Corona capped at +25%; Charge "wait -25% this stage"; Flak Wall's shots flying back; Storm Volley +10% fire rate
on twin pistols and a half-strength shell on the launcher (Cards.stats picks "stats_shape" by weapon); Railshot
"Shots +25% for each enemy passed"; Core Pulse second line (15% health, shield +5%); card-pick stat lines never
below 11 px; Scrap Belt / Magma briefs, the quest kind "Enemies", the trials sheet "Collect shards to ascend him",
the rank card "Stage 15: tougher, more enemies". Re-captured: ability sheet (plain and with two upgrades), the
rank card, the trials sheet. The card pick was not re-captured after the 11 px floor.
