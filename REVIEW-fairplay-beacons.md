# The beacon bundle and the fair-play pack (5 Dec 2026)

Built from SETTLED-2026-12-05.md, "After the research", items 1 and 2. Rudy said "Yes, go" on 5 Dec.
Every other beacon rule is exactly as before: the odds, the daily buy limits, the stage-20 guarantee, the gift hero.

## A. The beacon bundle: a sure route to the hero you want

### Marks
- Every beacon you open gives 1 Mark. An open-10 gives 10. Tagged beacons count. Beacons bought with crystals count.
- The bonus result, the luck result and the guarantee are not opens, so they give no Mark.
- Marks never expire and never reset (they live in the save's "beacon" block next to the luck counter).
- On the Beacon Platform, a small "64 Marks" chip sits beside "None held". A tap opens the **Marks shop**.

### The Marks shop
- Every hero has a row, Legendary first, except Sparks while the first boss still holds him.
- "+5" buys 5 of his shards. A hero you do not own also gets an "Unlock" button when you can pay for all he still needs.
- Two tabs at the top: Marks and Star Dust. Both buy at the same price.
- Shards only: a hero joins when his shards are complete (the normal unlock). The new-hero moment plays.
- A hero at the top star (red 5) with every ability upgrade bought shows "Max". A red-5 hero with upgrades still to buy
  can only be bought for up to what those upgrades need.

**The prices (balance-pass dials, beacons.gd MARK_PRICE), per 5 shards:**

| Rarity | Price for 5 shards | To unlock from 0 shards |
|---|---|---|
| Common (40 shards) | 2 | 16 |
| Uncommon (50) | 3 | 30 |
| Rare (75) | 4 | 60 |
| Epic (100) | 5 | 100 |
| Legendary (160) | 6 | **192** (about 200 opens) |

Why: the plan said "about 200 opens earn a Legendary from zero; a Common costs a small part of that". 192 is the closest
round number with whole prices. A random open pays about 6.8 shards of SOME hero; a Mark buys 0.8 to 2.5 shards of the
hero YOU choose. So the sure route is slower than luck, never faster: it is the safety net, not the main road.

### Star Dust (spare shards)
- Today's top star is red 5 (Gates.MAX_STAR = 10). Shards past it were only useful for his three ability upgrades
  (10, 25, 45). Until now the rest could be turned in by hand, 10 to 1 Recruit Beacon, on the Heroes page.
- Now: shards a red-5 hero holds beyond what his unbought ability upgrades need turn into **Star Dust, 3 to 1, by
  themselves**. A remainder of 1 or 2 stays with him. The old turn-in button is gone; his shard line says
  "Max stars · extra shards become Star Dust".
- How "by themselves": every save goes through SaveIO.write, and it runs the conversion. Shards reach heroes from many
  places (fights, beacons, the Forge, quests, the 30-day track), so this is the one door that catches all of them.
- Old saves: save version 8 runs the conversion once for heroes already past red 5. It takes the shards it pays for,
  so it can never pay twice.
- The name is one constant (Beacons.DUST_NAME) so Rudy can rename it.

### The luck counter pays your wanted hero
- When the luck counter fires (every 100 opens) and your wanted hero is Legendary, all 25 shards go to him.
  Otherwise it is picked as before.
- The luck line says it: "Legendary in 7: Ember". With a Rare or Epic wanted hero it stays "Legendary in 7".
- Today Ember is the only Legendary, so in practice nothing changes yet. It matters when a second Legendary arrives.

## B. The fair-play pack

1. **Odds sheet** (the Odds button): odds per rarity and per hero as before, then "How it works": three short lines
   (the luck counter, the wanted hero, Marks), then a **History** button.
2. **Pull history**: the last 100 results are kept in the save (when, which beacon and how it was paid, rarity, hero,
   shards, and whether it was a bonus, luck or guaranteed result). Newest first.
3. **Real-money price**: next to a crystal price, a small "≈ $4.50", worked out from the best-value crystal pack
   (10,000 for $99.99 = 100 crystals a dollar), so it never overstates the cost. One function: Fair.money_text().
   - Shown on: beacon OPEN buttons and their question, Store pods (tile, card, sheet, open-10), Store price pills and
     price buttons, the Store's big-spend question, the Fuel refill, the Lab rush, a look's BUY button, the Season
     premium button, the drone's crystal price, the paid spin.
   - **It is switched off today** (it follows BuildInfo.REAL_PURCHASES, which is false): no real-money price while
     nothing can be bought for real money. It turns on by itself the day crystals are sold.
   - When Google Play Billing arrives, its real local prices replace the stand-in "$" prices in Fair.rate().
4. **Store labels**: legal.gd STORE_LABELS holds "Contains in-app purchases, including random items" (Google Play)
   and the Apple odds line. store_listing/CONTENT-RATING.md has a new paragraph saying what to answer the day crystals
   are sold. Odds are one tap from every random buy: beacons (Odds beside OPEN), pods (the pod's sheet), the spin
   (under the wheel).
5. **Belgium rule** (Fair.paid_random_blocked): when the phone's locale ends in _BE (nl_BE, fr_BE, de_BE), or the save
   has "region": "BE":
   - crystals cannot open a beacon: the crystal OPEN buttons are not shown, one line says "Not available in your
     region"; earned beacons still open;
   - **also** crystals cannot open a Supply Pod or buy an extra spin (they are random results too: blocking only
     beacons would not meet the rule). Keycards, the free pod open and the free spin still work.

### Collect-a-random-set prizes: what I found (nothing changed)
- **Codex** (codex.gd): small crystal rewards for filling a quarter of a category (enemies, bosses, heroes, base,
  cards). The "heroes" category depends partly on beacons, but heroes can now be completed without luck (Marks, the
  stage-20 guarantee, the first-boss gift), and no step needs money. Not a paid "collect the random set" prize.
- **Trophies** (progress.gd TROPHIES): kills, bosses, stars, hours... play counts, nothing random to collect.
- **Achievements** (achievements.gd "Own all twelve heroes"): a store achievement, no in-game prize.
- Nothing clearly fits "collect a random set to win a prize", so nothing was changed.

## Checked
- SMOKE OK, with new checks: Marks earned (1, 10, tagged, bought), never reset; prices rise with rarity, Legendary
  180-220, Common at most a fifth; buying shards, unlocking by buying, not enough Marks, Star Dust buying, gift hero
  kept out; red-5 room; spare shards 80 -> 26 Star Dust + 2 on save, no second pay; the version-8 step (31 -> 10 + 1,
  run twice = once); the luck payout to a wanted Ember and the luck line; history every result, newest first, kept to
  100; the ≈ $ text (off while nothing is sold; 450 = ≈ $4.50); Belgium blocks beacons, pods and paid spins, earned
  beacons still open; the store label line. On the page: luck line with the name, Marks chip, the shop buying, three
  rule lines, History, the money row, the Belgium foot.
- Captures (480x960) in captures_review/fairplay/: fp_marks.png, fp_odds.png (scrolled to the rules), fp_oddstop.png,
  fp_history.png, fp_money.png.

## Not checked
- On a phone. Whether Android reports a Belgian locale the way we read it (OS.get_locale() is the LANGUAGE setting,
  e.g. nl_BE; a Belgian with an English phone reads en_US). A store-account country check needs Billing; the save's
  "region" key is ready for it, nothing sets it yet.
- The long modes check (tools/dev/modes_check.gd) was not run.
- The ≈ $ lines inside Store tiles were not captured with the switch on (only the beacon buttons); a tile could be
  tight with "≈ $3.00" beside the number.
- Marks and Star Dust use stand-in icons (the orange star coin "mat_token" and the gold star "q_star"). Luna should
  paint two small icons: icons/beacon_mark.png and icons/star_dust.png (the code picks them up by those names).
- The Marks shop sheet, like the Odds sheet, is taller than the screen, so its title scrolls out of view; the
  currency tabs say what it is.

## Questions for Rudy
- Are the Marks prices right (a Legendary about 200 opens, a Common 16)? They are dials for the balance pass.
- "Star Dust" as the name?
- Belgium: also block pods and paid spins (built), or only beacons (what was written)?

## Review: rules and economy (2026-12-05)
- FIXED: Star Dust could be paid twice. The Heroes page keeps its own copy of the heroes. After Evolve to red 5 the
  save turned his spare shards into Star Dust, but the page's copy kept them, so the next tap that saved the hero
  (a level, the wingmate, an ability) put them back to be turned again. Measured: 500 shards at red 4, Evolve, one
  more tap: 46 Star Dust instead of 23. The page now takes the shards as saved after every write.
- FIXED: the Marks shop had no limit below red 5. A red-4 hero already holding every shard to the top could still be
  bought for, and the extra came back as Star Dust at 3 to 1 (6 Marks for 5 shards, back as under 2 Star Dust). The
  limit is now every shard he can still use (his unlock, the stars left, the ability upgrades); the button then reads
  "Max" (the line says "Enough shards" while he is below red 5). The last lot may go over by up to 4 shards.
- Checked and fine: one Mark per beacon opened (single, open-10, tagged, crystals, the stage-20 guaranteed open-10
  gives 10, a refused open 0, dev mode's free crystal opens none, as they deal into a copy); Marks and Star Dust never
  go below 0; the gift hero is kept out of the shop; spare shards turn exactly 3 to 1 with the remainder kept, never
  the shards his ability upgrades want; the save-version-8 step cannot pay twice; the luck result goes whole to a
  wanted Legendary; odds, daily limits and the guarantee are unchanged.
## Second look: screens and store rules (review, 5 Dec)
Looked at every capture again, took nine more with the ≈ $ lines switched on and with a Belgian phone
(captures_review/rv_screens/). Fixed:
- The Legendary Pod card in the Store: "10 · 2700 ≈ $27.00" ran past the card's edge. The ≈ $ prices now sit in a small
  line under the two buttons (pods_money_before.png / pods_money.png).
- Crystal prices that had no ≈ $ line: "OPEN ANOTHER · 50" after a beacon opened with crystals (now a small line under
  it), a pod's "OPEN ANOTHER · 300", the daily deals sold for crystals (both lists), the premium track's second button,
  the drone and the missing-parts questions, and the Home pods sheet.
- Belgium: the Home pods sheet and "where to find it" no longer point at crystal opens (pods read "Keycard only"; the
  "Recruit: 50 crystals" line is hidden).
- Found fine: the Marks shop, odds sheet and history list read well at 480x960; history keeps 100, newest first; one
  function (Fair.money_text) makes every ≈ $ line; the Belgium block covers the Platform buttons, OPEN ANOTHER, the
  pods (card, sheet, summary) and the paid spin; the odds are one tap away before every random buy; the store label
  lines are in legal.gd and CONTENT-RATING.md. Store tiles fit "750 ≈ $7.50" at three a row.
- Left as is: the fight's card Refresh costs crystals but gets no ≈ $ line (no new text on the fight screen); the drone
  list tile shows its crystal price without one (its sheet has it).
- For Rudy, the day real money is on: the Monthly Pack's paid part ("Crystals x300 + a Legendary pod") is a random item
  bought with money. In Belgium it must lose the pod.
