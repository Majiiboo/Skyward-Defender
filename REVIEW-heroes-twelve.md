# The twelve heroes: are the new six equal citizens, and is the roster fair?

2026-11-30. Branch `worktree-agent-a1ce710202c2e57ef`. Test tool: `tools/dev/hero_check.gd` (new).

## The short version

- **The new six were already wired into almost everything.** I found six real gaps and fixed them (list below). Nothing falls back to Rook any more.
- **Every piece of every hero works**: passive, ability with 0 and 3 upgrades, hero card at all five levels, signature evolution, specialty weapon, wingmate. About 1,500 short test fights, no script error.
- **The biggest finding is about weapons, not heroes.** With ONE weapon a hero (your new rule), the heroes who carry a **stream / rifle** defend the base much worse than the heroes who carry a **launcher or pistol**. At stage 45, at the same step and level: Hollow, Tundra, Patch, Mirage keep 90%+ of the shield; Frost, Ember, Orbit, Inkwell keep 0 to 60% and Frost and Ember lose fights. That is the weapon builder's area; I did not touch weapons. **It needs fixing there before the roster is fair.**
- **One bug that the one-weapon rule exposed, fixed:** a hero's ability and signature ring were measured in "one shot of his weapon". A launcher shell is five times a twin-pistol ball, so Patch's and Tundra's abilities hit five times as hard as Sparks'. They are now measured the same for everyone.
- **One identity change built:** Patch's passive read like Sparks' again (coins +%). Now: gems he picks up charge his ability.

## 1. Parity audit

"12" = all twelve covered. "by rule" = the code never names a hero there; it works off the hero on duty, the roster order or the element, so a new hero is covered automatically.

| Where | Covered | Note |
|---|---|---|
| heroes.gd ROSTER, PASSIVES, ABILITIES, ABILITY_UPS, build, ORDER | 12 | |
| heroes.gd ROSTER "passive" line (hero page) | **fixed** | the new six showed only a NAME ("Far Sight", "Decoy"); now a plain effect like the first six |
| heroes.gd step perks, milestones, stars, costs | by rule | |
| cards.gd hero card, level texts, top-level text, card type | 12 | |
| cards.gd signature evolutions (sig_...) | 12 | each new hero's ring does its own thing |
| cards.gd UNLOCK / EVO_UNLOCK | by rule | hero cards and signatures are open from hero level 1 for everyone |
| battle: passives | 12 | |
| battle: abilities + 3 upgrades each | 12 | **fixed**: Mirage's ability did nothing when he was a wingmate |
| battle: hero card effects, top level, Epic "starts with his card" | 12 | |
| battle: signature rings | 12 | |
| battle: specialty weapons (arsenal.gd SPECIALS) | 12 | |
| battle: boss / Elite shard drop | **fixed** | shards went to the FIRST hero of the planet's weak element even if you only own the second (own Tundra, not Frost: every Magma boss paid the penguin). Now: hero on duty if he matches, else one you own, else the first |
| promotion.gd element trials | **fixed** | could be fought with the second hero, but the first-clear shards went to the first hero of the element. Now they go to who fought |
| contracts.gd | by rule | three contracts each, paid in his own shards |
| codex.gd | 12 | twelve hero entries; hero cards in the Cards page |
| talents, goals, welcome, bounties, spin, patrol | by rule | none names a hero |
| season pass, today's deals, event shop, stage offers | by rule | shards go to the hero on duty |
| monthly calendar day 30 | by rule | offers the heroes you do not own |
| elements chart, profile picture, loadouts, dev tools | by rule | roster order / owned list |
| events.gd fixed-loadout weeks | 2 of 12 | only Frost and Ember have a loadout week. Not a bug; a new week per new hero is content for later |
| stage_intel, runs (Expedition) | by rule | no hero logic |
| gear_data hero weapon names, shots.gd, weapon_steps.gd | 12 | weapon builder's files, read only |
| pilot_rig look tiers, hero_fight pieces | art | new six fly as the tinted stand-in, as agreed |
| balance_sim.gd | 12 | SIM_HERO takes any; its "damage first" pick list names only Rook's card (only matters for SIM_PICK=dmg) |
| tools/dev/economy_check.gd | first six | its shard tables use "first hero of the element"; printing only, no game effect |

Other fixes that came out of the tests:

- **Tundra's passive was eaten by a cap.** "Damage taken -15%" was added to his DEF, and the fight caps DEF at 60%. From about level 50 the cap ate it; at level 64 a "-45%" hide was worth 10 points. Now it takes its share off what is left after DEF, as the text says. (Measured, Epic Lv.30: a hit that costs the others 21.1 costs him 16.4, which is the -22% his card says at Epic.)
- **Abilities and signature rings no longer depend on the weapon carried** (see above). New measure: one pistol shot of his damage, for everyone. Sparks, Frost, Nyx, Ember abilities go UP (twins and rifles have small shots), Patch and Tundra come DOWN.

## 2. How you get them

Nobody is blocked. Every hero has a crystal price; all but Ember also have a coin + parts price. The "stage" keys in the roster are not used (your 2026-11-06 rule), so no hero waits for a stage.

Free "regular" player = one power bar a day, numbers from ECONOMY-audit.md (he holds about 400 crystals after day 1, 950 after day 3, 1,800 after day 7, 3,000 after day 15).

| Hero | Starts | Coins + parts | Crystals | Free player, if he wants THIS one first |
|---|---|---|---|---|
| Rook | Common | free | | day 0 |
| Sparks | Common | 2,500 + 12 Alloy | 60 | day 1 |
| Orbit | Common | 3,000 + 14 Alloy | 70 | day 1 |
| Patch | Common | 4,500 + 18 Alloy | 90 | day 1 |
| Cpt. Frost | Uncommon | 8,000 + 20 Alloy + 6 Cells | 160 | day 1 |
| Tundra | Uncommon | 10,000 + 24 Alloy + 8 Cells | 190 | day 1 |
| Hollow | Rare | 18,000 + 12 Cells + 2 Cores + 3 Void | 320 | day 1 to 2 |
| Inkwell | Rare | 20,000 + 14 Cells + 2 Cores + 3 Void | 340 | day 1 to 2 |
| Nyx | Epic | 40,000 + 20 Cells + 6 Cores + 6 Dark | 650 | day 2 to 3 |
| Mirage | Epic | 42,000 + 20 Cells + 6 Cores + 6 Dark | 680 | day 2 to 3 |
| Ember | Epic | crystals only | 650 | day 2 to 3 |
| Blaze | Epic | 42,000 + 40 Alloy + 20 Cells + 6 Cores + 6 Fire | 680 | day 2 to 3 |

**All twelve:** 3,890 crystals. Crystals alone: about day 22 (regular), day 28 (20 minutes a day). Mixing in coins after the campaign (45,000+ coins a day from day 7): about day 10 to 12. These are estimates from the audit's tables, not a fresh run of the economy script.

**Shards (for the steps after you own him)** come from: his three contracts (193 shards in all, only while he is on duty), boss and Elite wins on the planet weak to his element, his element's trial ladder (115, once), the Season premium track, today's deal, the event shop, stage offers, monthly day 30. All of those follow the hero on duty or the one you own, so the new six earn at the same rate as the first six. Two heroes now share each planet and each trial ladder: the one you put on duty gets them.

**The hero page for a locked hero** shows his passive, the price and both buttons (greyed if you cannot pay). It does not say WHERE a missing essence comes from. Suggest one line ("Dark Ember: bosses of planet 5, or craft in the Workshop"). Menu file, not mine: not built.

For you to decide (I changed no price):

1. **Ember is crystals-only, Blaze (same grade, same element) has a coin price.** One of the two is probably unintended.
2. **A Rare hero on day 1.** A new player has ~400 crystals after day 1 and can buy Hollow or Inkwell, who start at Rare (level cap 30, a free card refresh). That is a big jump over Rook at Common. Fine if "crystals buy speed" is the point; say if not.
3. The new six cost a little more than their twin (Orbit 3,000 vs Sparks 2,500). Fine as is.

## 3. Each one works

Tool: `tools/dev/hero_check.gd`. A real fight at stage 30 with bug health x3 (always something to shoot), AUTO flying, every hero at the same level (30), the same step (Epic), **his one weapon** at level 10, no base, no element advantage, hero and base kept alive and the damage they would have taken counted. 45 seconds a test, 5 runs each. "dps" = hero damage a second. Spread between runs is about +-1.5 (8%), so differences under 10% mean nothing.

Final numbers (after the fixes; Orbit, Inkwell, Ember, Patch re-run after their card changes):

| Hero (weapon) | whole kit | ability every 12 s, 0 ups | 3 ups | card Lv.5 vs Lv.1 | + signature | + specialty | as wingmate, fired |
|---|---|---|---|---|---|---|---|
| Rook (pistol) | 16.9 | 18.1 | 37.7 | +31% | 21.2 | 22.3 | 3x |
| Sparks (twins) | 19.2 | 27.1 | 35.0 | +62% | 27.2 | 22.4 | 3x |
| Frost (stream) | 17.3 | 21.1 | 28.9 | +36% | 19.6 | 21.6 | 3x |
| Hollow (launcher) | 20.8 | 25.6 | 31.2 | +48% | 28.1 | 24.8 | 3x |
| Nyx (rifle) | 21.7 | 31.9 | 32.4 | +53% | 26.8 | 31.2 | 3x |
| Ember (flame) | 20.0 | 26.1 | 30.7 | +12% (was +9%) | 22.3 | 25.9 | 3x |
| Orbit (sniper ray) | 18.5 | 23.2 | 30.7 | +31% (was +13%) | 24.8 | 24.8 | 3x |
| Patch (launcher) | 26.6 | 33.7 | 47.2 | 0% | 33.0 | 30.0 | 3x |
| Tundra (cannon) | 19.8 | 28.7 | 40.1 | +7% | 24.7 | 21.5 | 3x |
| Inkwell (sprayer) | 18.1 | 17.8 | 21.0 | +6% | 22.2 | 20.8 | 3x |
| Mirage (pistol) | 16.8 | 19.4 | 26.7 | +17% | 21.6 | 23.7 | 3x |
| Blaze (twin blasters) | 16.3 | 19.0 | 31.3 | +24% | 19.6 | 23.6 | 3x |

What each piece was seen to do (first use, read off the fight):

- **Passives.** Rook gem XP x1.23; Sparks coins x1.30; Frost chill on, up to 20 bugs slowed at once; Hollow every 4th shot pierces; Nyx crit 27% against 11%; Ember health 369 against Rook's 225; Orbit a hit high in the sky does 140 where a low one does 100; Patch gems pulled from 215 px against 148, and his ability fired 5 to 7 times where the others fired 4; Tundra a 10-point hit costs him less (above); Inkwell 80 to 90 side shots a test; Mirage 375 of 2,000 hits missed (18%, the text says 18% at Epic); Blaze hits harder with the streak (up to +22% at Epic).
- **Abilities.** Volley, Phase Storm, Night Watch, Mirror Image run their seconds (longer with upgrade 1; 2 phantoms, 3 with upgrade 3); Overload and Junk Storm clear the nearest group; Whiteout froze 9 of 9; Execute marked 9 of 9; Firestorm lit them; Avalanche took 30 to 70% of their health; Ink Cloud slowed 9 of 9; Roar stunned and lit 5 of 5 and threw them 96 px back.
- **Signatures.** All twelve rings switch on, damage +25% and DEF +15 points arrive.
- **Specialty weapons.** All twelve fire (save "special_test"); 8% to 30% more damage, Tundra's Ice Wall instead saves the base (base damage 735 -> 573 a minute).
- **Wingmate** (switched off in the game; tested with it forced on): half the passive arrives for all twelve, each fired his ability by himself 3 times.

Weak spots that remain, with my view:

- **Patch's Loose Screws card adds nothing measurable** (the stray bolt flies off at a random angle and mostly misses), **Tundra's Heavy Paw +7%, Inkwell's Ink Stain +6%.** I raised Ink Stain (5/10/15% -> 8/16/24%) because Inkwell is weak. I did NOT raise Patch's or Tundra's cards: both heroes are already at the top because of their launchers. Do it once the weapons are level.
- **Ember's Afterburn**: levels 2 to 4 only made the fire last longer, which does nothing (a bug in the line of fire is lit again anyway). Now each level also burns hotter (5% -> 10% of health a second; bosses stay at 5%). Measured +12%: still the weakest old card. A bigger change would be a redesign: your call.
- **Afterburn on a boss burns 5% of its health a second**, with no boss rule. Old behaviour, not changed. Worth a look by whoever owns bosses.
- **Rook's Piercing Volley (3rd upgrade) doubles his damage** (18 -> 38). The strongest single upgrade in the game. Left alone: he is the starter and sits at the low end otherwise.

Not checked: that bugs really hold their fire in an Ink Cloud or when blinded (the rule is in the code, but no bug happened to be shooting in the test fights); anything on a phone; the looks.

## 4. Fairness

The sweep you asked for: human test player, auto kit, **each hero's one weapon**, 5 runs a cell (you asked for 3; more runs because the noise is large). After the fixes.

Shield left at the lowest point (average of 5), wins, clear time:

| Hero (weapon) | stage 12 | stage 20 | stage 30 | stage 45 |
|---|---|---|---|---|
| Rook (pistol) | 53%, 5/5, 139 s | 21%, 4/5, 213 s | 24%, 5/5, 238 s | 74%, 5/5, 175 s |
| Orbit (sniper ray) | 50%, 5/5, 133 s | 20%, 5/5, 259 s | 15%, 5/5, 293 s | 45%, 5/5, 199 s |
| Sparks (twins) | 85%, 5/5, 123 s | 62%, 5/5, 287 s | 40%, 4/5, 290 s | 78%, 5/5, 212 s |
| Patch (launcher) | 86%, 5/5, 112 s | 74%, 5/5, 217 s | 58%, 5/5, 250 s | 94%, 5/5, 188 s |
| Frost (stream) | 53%, 5/5, 143 s | 17%, 4/5, 221 s | 66%, 5/5, 235 s | **0%, 1/5** |
| Tundra (cannon) | 86%, 5/5, 121 s | 71%, 5/5, 232 s | 72%, 5/5, 226 s | 92%, 5/5, 188 s |
| Hollow (launcher) | 85%, 5/5, 118 s | 58%, 5/5, 233 s | 79%, 5/5, 227 s | 94%, 5/5, 169 s |
| Inkwell (sprayer) | 69%, 5/5, 143 s | 10%, 3/5, 198 s | 63%, 5/5, 253 s | 59%, 5/5, 198 s |
| Nyx (rifle) | 82%, 5/5, 127 s | 56%, 5/5, 214 s | 81%, 5/5, 215 s | 85%, 5/5, 173 s |
| Mirage (pistol) | 96%, 5/5, 99 s | 76%, 5/5, 223 s | 86%, 5/5, 211 s | 93%, 5/5, 163 s |
| Ember (flame) | 53%, 5/5, 131 s | 50%, 5/5, 204 s | 69%, 5/5, 209 s | **15%, 4/5** |
| Blaze (twin blasters) | 40%, 5/5, 155 s | 10%, 5/5, 274 s | 63%, 5/5, 262 s | 59%, 5/5, 222 s |

How to read it:

- **Noise.** The same hero, same stage, five runs: shield-left moves by 20 to 40 points between runs. Clear time is steadier (about 5%). Only gaps of 25+ shield points or 10% of time are real.
- **Steps.** At stages 12 to 30 the Epic heroes (Nyx, Mirage, Ember, Blaze) stand on a higher step than the Commons, as designed. **Stage 45 is the equal one: everybody is Epic, level 36 to 40.**
- **Elements.** Stage 12 / 20 favour Electric (Sparks, Patch) and resist Void (Hollow, Inkwell). Stage 30 favours Ice and resists Fire. Stage 45 favours Dark and resists Ice (so Frost's 1 of 5 is partly that; but Tundra is resisted too and keeps 92%).

**At equal step (stage 45) the middle is about 76% shield.** Inside 15%: Rook, Sparks, Nyx. Above: Hollow, Patch, Tundra, Mirage (all 92 to 94%: they are at the ceiling, the stage does not threaten them). Far below: Blaze 59, Inkwell 59, Orbit 45, Ember 15, Frost 0.

**The pattern is the weapon, not the hero.** All three launcher heroes are at the top. Every stream / rifle hero except Nyx is at the bottom. The same heroes with the pistol everyone used to start with (my first sweep, before your one-weapon rule, 3 runs): all twelve won stage 45 three times out of three, Frost with 60% shield left, Ember 64%, Orbit 73%, Inkwell 91%. And on the bench above, where only damage counts, the twelve are close (16 to 22, Patch 27). So the streams do the damage but do not hold the line: short reach, they stop on the first bug.

I did not adjust passives to cover for a weapon. What I changed through the heroes' own numbers, each measured before and after on the bench:

| Change | Before | After |
|---|---|---|
| Abilities + rings measured the same for every weapon | Patch ability 78.7 dps, Tundra 73.8, Sparks 25.2 | Patch 35.6, Tundra 28.7, Sparks 27.1 |
| Junk Storm (Patch) a piece of scrap 1.1 -> 0.9 | 3 ups: 55.7 | 47.2 |
| Long Shot (Orbit card): full bonus from 320 px, not 400; top level crits from 360 px | card +13% | +31% |
| Ink Stain (Inkwell card) 5/10/15% -> 8/16/24% | -3% | +6% |
| Afterburn (Ember card) burns hotter per level | +9% | +12% |
| Thick Hide (Tundra) no longer eaten by the DEF cap | see part 1 | |
| Patch: coins +15% -> +10%, gems charge his ability | 4 ability uses a test | 5 to 7 |

Stage 45 after the card changes (5 runs): Orbit 31% -> 45%, Inkwell 46% -> 59%, Ember 21% -> 15% (no change, inside the noise), Patch 90% -> 94%.

**Still unfair, and waiting on the weapon builder:** Frost's stream, Ember's flame stream, Orbit's ray, Inkwell's sprayer (too weak at holding the line), and Patch's launcher (bench damage 40% above the middle even after the ability trim). Blaze's twin blasters are a little low. After the weapons land, re-run: `HC_RUNS=5` on hero_check and the stage 12 / 20 / 30 / 45 sweep with SIM_WEAPON set to each hero's class.

## 5. Identity

One line a player would say:

| Hero | How he plays |
|---|---|
| Rook | "The all-rounder who levels fastest: more cards, then a wall of bolts." |
| Orbit | "The sniper: stay low, hit them while they are still far up." |
| Sparks | "The coin robot: lightning that jumps bug to bug." |
| Patch | "The collector: fly through the gems and the junk storm is ready again." |
| Cpt. Frost | "The one who freezes everything." |
| Tundra | "The tank: slow, shrugs off hits, shoves the whole sky back." |
| Hollow | "Shots go through everything; untouchable in his storm." |
| Inkwell | "The controller: bugs are slowed, blinded and soft, he does not need to hit hard." |
| Nyx | "Crits, marks, and the finishing blow." |
| Mirage | "The trickster: they miss him, and for a few seconds there are three of him." |
| Ember | "Big health, and everything is on fire." |
| Blaze | "The brawler: fight close, keep the streak going, roar when it gets crowded." |

Same-element pairs:

- Energy (Rook / Orbit), Ice (Frost / Tundra), Void (Hollow / Inkwell), Dark (Nyx / Mirage): clearly different. Nothing to do.
- **Electric (Sparks / Patch): the same passive in other words** (coins +20% against coins +15% and a wider pickup). **Built:** Patch now has coins +10%, gems fly in from further, **and every gem he picks up takes time off his ability** (0.15 s, more on higher steps). So Sparks is the one who earns, Patch is the one who MOVES to collect and storms more often. Fits "Collector". Measured: 5 to 7 Junk Storms where the others get 4.
- Fire (Ember / Blaze): both set bugs alight (Roar, Fury's top level). Different enough in play (far and tanky against close and streaky). **Proposal, not built:** take the fire out of Roar and make it a pure shove + stun, so "everything burns" stays Ember's alone. Your call.
- Ember's passive is "Max HP", Tundra is the Tank. Not a clash in play (she does not take less, she has more), but if you want Ember more "dragon", her passive could become fire-based. Not built.

## What you must decide

1. **Weapons first.** The stream / rifle heroes cannot be made fair through hero numbers. Tell the weapon builder: Frost, Ember, Orbit, Inkwell up (reach or pass-through), Patch's launcher down.
2. Ember crystals-only while Blaze has a coin price: intended?
3. A Rare hero affordable on day 1 with free crystals: fine?
4. Patch's new passive (gems charge his ability, coins 15% -> 10%): keep?
5. Roar without fire (proposal above)?
6. Rook's Piercing Volley doubling his damage: leave as the starter's treat, or trim?
7. Afterburn burning a boss 5% of its health a second: leave?

## What the artist would need

Nothing new from this work. (No text was added to the fight screen. Patch's gem charge has no picture: the ability ring simply fills faster.)

---

# FOLLOW-UP (same day): levelled with the REAL one-weapon build

Everything above the line was measured with my own stand-in for "one weapon a hero". The real build is now in
(REVIEW-signature-weapons.md), I was handed the weapon numbers, and this part replaces part 4 and decision 1 above.

## Where the real weapons stood (before I touched anything)

Human test player, auto kit, each hero's own weapon. Stage 45 is the equal one (everyone Epic, level 36 to 40).
Stage 45 has 11 runs a hero here (5 + 6), stages 20 and 30 have 5.

| Hero | stage 20 | stage 30 | stage 45 shield left | stage 45 time |
|---|---|---|---|---|
| Rook | 44% | 20% | 73% | 190 s |
| Orbit | 21% | 41% (4 of 5 won) | 64% | 186 s |
| Sparks | 62% | 59% | 92% | 200 s |
| Patch | 74% | 64% | 93% | 188 s |
| Frost | 32% | 60% | 58% | 220 s |
| Tundra | 71% | 78% | 96% | 175 s |
| Hollow | 54% | 78% | 95% | 167 s |
| Inkwell | 4% | 63% | 62% | 204 s |
| Nyx | 63% | 69% | 78% | 185 s |
| Mirage | 74% | 76% | 87% | 173 s |
| Ember | 39% | 52% | **37% (10 of 11 won)** | 195 s |
| Blaze | 57% | 75% | 63% | 221 s |

The real weapons were already much better than my stand-in (Frost no longer loses stage 45). Left to fix: Ember far
too low and losing a fight, Frost / Inkwell / Blaze / Orbit low, the three launchers at the ceiling.

## What I changed (small steps, each measured)

| Weapon | Change | Why this and not damage |
|---|---|---|
| Frost Sprayer, Sun Thrower (the two streams) | the stream **washes through the first bug** and reaches 460 px (was 420) | they did the damage but stopped on the front bug and the line walked past |
| Ink Sprayer | reaches 460 px (was 400), passes through one bug, a puddle every 10th bolt (was 14th) that lasts 2.2 s (was 1.6) | a controller holds the line by slowing more of it |
| Sunfire Gauntlets (Blaze) | claws reach 380 px (was 340), a claw 0.48 (was 0.44) | his fights were the slowest of the twelve |
| Ion Pistol (Rook) | a bolt 0.9 (was 0.76), a slightly wider bolt | the one plain single-target weapon; he was low at 20 and 30 |
| Longshot Rifle (Orbit) | the shock beside the round reaches 78 px (was 68) | the round only helps the base if its shock catches the neighbours |
| Pulse Cannon (Hollow) | a shell 2.4 (was 2.6) | top of the table |
| Junk Hopper (Patch) | the gear 1.8 (was 1.95) | top of the table |
| Berg Cannon (Tundra) | the shell 2.0 (was 2.2), blast 62 px (was 68) | top of the table |
| Heavy Paw (Tundra's card) | every 5th / 4th / 3rd shot (was 6th / 5th / 4th) | the raise I had held back |
| Loose Screws (Patch's card) | the stray bolt now leans toward a bug | it flew off at random and mostly missed |

Tried and taken back: a second, deeper trim of Hollow and Tundra (shell another 7% down, smaller blast). It did not
move their stage-45 number at all and only made their stage-40 fights longer, so it is out.

## After

All twelve, stages 20 / 30 / 45, 5 runs a cell with the final numbers (Inkwell and Blaze: 10 runs at 30 and 45, their
last step came after). **All 200 fights won.** Stage 45 shield-left is pooled over every run made with the final
numbers for that hero (5 to 19 runs).

| Hero | stage 20 | stage 30 | stage 45 shield left | stage 45 time | stage 45 before |
|---|---|---|---|---|---|
| Rook | 40% | 52% | 76% | 185 s | 73% |
| Orbit | 17% | 62% | 70% | 185 s | 64% |
| Sparks | 54% | 61% | 84% | 200 s | 92% |
| Patch | 55% | 62% | 90% | 190 s | 93% |
| Frost | 50% | 73% | 76% | 200 s | 58% |
| Tundra | 65% | 79% | 95% | 178 s | 96% |
| Hollow | 61% | 79% | 94% | 172 s | 95% |
| Inkwell | 44% | 67% | 83% | 190 s | 62% |
| Nyx | 65% | 70% | 79% | 180 s | 78% |
| Mirage | 69% | 81% | 91% | 170 s | 87% |
| Ember | 72% | 77% | 69% | 192 s | 37% |
| Blaze | 60% | 71% | 68% | 213 s | 63% |

- **Middle at stage 45: about 80% shield, 188 s.** The 15% band is 68 to 92% and 160 to 216 s.
- **Clear time: all twelve inside the band.**
- **Shield left: ten inside. Tundra (95) and Hollow (94) sit 2 to 3 points above it.** They are at the ceiling: the
  stage hardly touches a launcher that slows or pulls what it hits, and taking damage off the shell does not change
  that. Bringing them down for real means a smaller blast or a slower gun, which changes how they feel. I stopped
  here on purpose; say if you want it.
- **Nobody fails**: Ember 37% and a lost fight -> 69%, none lost. Frost 58% -> 76% on a planet that resists him.
- Noise: the same hero's five-run average moves by 10 to 15 points between two sweeps (Rook read 62, 79 and 87 on
  the same numbers). Read gaps under 15 points as nothing.
- Mirage and Nyx have the element on their side at stage 45, Frost and Tundra have it against them. Not changed
  (not mine to change).
- Sparks drifted 92 -> 84 without my touching him: noise, or the ability fix; inside the band either way.

Cards on the bench after the two raises (5 runs, spread +-1.5): Heavy Paw level 5 against level 1 20.0 against 19.7,
Loose Screws 28.2 against 25.9 (+9%). Heavy Paw still reads as nothing on the bench even at every 3rd shot: with a
cannon that fires this slowly the card is about the shove and the freeze, not damage. Left there.

## Stage 40, for the difficulty builder (not changed by me)

I also ran stage 40 because it is element-neutral for more heroes. It is NOT an equal-step stage: the test kit has the
Common heroes still on step 3 there (Rook Lv.30, saving for his Epic step), and Rook lost 2 of 8 with the base down in
wave 3 or 4, before any card. Sparks (resisted there) lost 3 of 6. That is the stage and the kit, not the hero: for
whoever is sweeping difficulty.

## Decision 1, updated

The weapons are level enough to ship: every hero wins, every clear time is inside 15%, ten of twelve are inside 15% on
shield-left and the other two are 2 to 3 points over at the ceiling. **Your call: leave Tundra and Hollow as "the safe
picks", or let me cut their blast.**

Not checked: nothing on a phone; the Weapon page texts were not changed (they describe the weapons in words, no
numbers I moved appear there); Lv.10 / 20 / 30 evolutions of the weapons were only exercised as far as the test kit
carries them (weapon Lv.9 at stage 20, Lv.14 at 30, Lv.20 at 45).
