# Store sweep (2026-12-02/03)

Area: the Store and what it hands out (store.gd, deals.gd, monthly.gd, season_page.gd, rewards.gd, moment.gd;
spin.gd, stage_offers.gd, season.gd and chest_reveal.gd were read, nothing needed there).
Pictures were taken with tools/dev/capture.gd and a rich test save (stage 27, 48k coins, 1,240 crystals,
keycards, gift day 4, 30-day track at day 13 with the day-7 prize waiting), in the test save folder only.
Smoke: SMOKE OK (0 failures), with the new checks below.

## 1. Bugs (four claimed, four real, four fixed)

| What | Before | After |
|---|---|---|
| **Today's deals never changed much** (deals.gd) | The coin deal was ALWAYS "8 Plasma Cells for 600 coins" ("30 Alloy" and "Void Core" for coins never showed). The two crystal deals were always next-door neighbours in the list: only 6 of the 15 pairs ever came up, in the same six-day loop. | The day number picks the three by a fixed draw: every phone still sees the same three on a day, every deal comes round, any two can show together, and the coin deal never sells the same thing as a crystal deal that day. No price changed. (Today's three changed once, at this update; a deal bought today stays bought.) |
| **"300 Season XP" sold for nothing** (deals.gd) | The deals open after stage 6, the Season Pass after stage 8. At stage 7-8 (and again once all 30 season tiers were reached) the deal took 35 crystals and gave nothing, while a "+300" still flew up. | The tile shows the locked look (dimmed, a padlock and "Stage 8", or "Track full"); a tap says why; no crystals are taken. |
| **A 30-day prize could vanish** (monthly.gd) | If a prize (say day 7) was still unclaimed when the track came round to day 7 again 30 days later, the second prize was silently dropped. Easy to hit with day 14 / day 30: you open the choice, close it to think, forget it. | Both wait. The tile says "CLAIM x2" and each claim takes one. |
| **Daily gift week looked unclaimed** (store.gd) | On the day you claimed day 7, days 1 to 6 showed as not collected (no tick, full colour) for the rest of the day. | The whole week shows ticked. (Same fix in the old Offers calendar that is no longer shown.) |

Rejected: none.

## 2. What was built

**The daily gift and the 30-day track are now two cards** (they were one card with two calendars).
- "Daily gift": the seven day cells as before, today's one gold and gently pulsing.
- "30-day track": its own title and "Day 13 of 30", a bar in four steps (one over each prize, each filling toward
  its day), and the four prizes as pictures: the Epic Keycard, the Epic chip you can still choose (in its colour),
  the Legendary pod, and a hero you can still choose as a dark shape with a "?" (a shard once you own every hero).
  A waiting prize says CLAIM, a taken one is ticked, one still ahead shows its day and tells what it is on a tap.

**Looked at in pictures, and fixed:**
- **Three gold things at once on the Store tab** (today's gift, the 30-day CLAIM and the Epic Pod's OPEN). Now one
  at a time, top down: today's gift first; once it is taken, the waiting 30-day prize; then the first pod's OPEN.
  The others wear the dark button (a waiting prize keeps a gold edge and gold "CLAIM").
- **The 30-day choice** (day 14 chip, day 30 hero) was an old centred pop-up of text buttons. Now the standard
  drawer: the chips each with their picture and what they do, the heroes as a grid of faces in their element
  colour. "Later" keeps the prize waiting.
- **Season page**: its Back button was smaller than everywhere else; now the house header, with your coins and
  crystals at the top right (the premium track costs crystals). Opened from Store > Offers > Monthly, Back now
  returns there (it went to Home).
- **The "new hero" moment** drew the hero's square portrait past its ring (corners sticking out). Now the face
  sits round inside the ring (Home's moment when Sparks joins gets the same).
- Removed: an old chest animation left unreachable in store.gd.

**Every claim on the Rewards family** (rewards.gd / moment.gd):
- 30-day day 14 chip: was a line of toast text, now the unlock moment (EPIC CHIP, the chip, what it does).
- 30-day day 30 hero: was toast text, now the new-hero moment ("A NEW HERO JOINS YOU", SHOW ME takes you to him).
- 30-day day 30 shards (all heroes owned): toast, now a reward card.
- Gift code: was a gold line inside the code sheet, now the sheet closes and a reward card shows what you got.
- Speed Pack bought, Season premium unlocked: were toasts, now the unlock moment.
- Season XP from a deal flew up as a gift box; now the season trophy. The daily gift and season claims played the
  claim sound twice at once; now once.

**Smoke checks added** (tools/dev/smoke.gd): every deal comes round in 60 days, the pairs vary, never the same
goods twice a day, the same three every time a day is asked; Season XP not sold while the season is shut or full;
a 30-day prize waits twice and pays twice; the chip / hero / shards come back named; the gift week shows ticked
after day 7; and the real Store page is built: two cards, one gold thing, and the gold moving from the gift to the
prize to the first pod's OPEN.

## 3. Found, not mine to fix (in the result for the lead)

- **The selected sub-tab's highlight is missing or misplaced** (Store > Supplies shows a small dark pill left of
  "Parts"; Offers > Weekly / Monthly / Stage show no highlight at all). `UIKit.sub_tabs` draws the highlight from
  its buttons' places, but only redraws when the row itself resizes, which happens before the buttons are laid
  out. One line in ui_kit.gd (`row.sort_children.connect(row.queue_redraw)` next to `row.resized.connect(...)`)
  fixes it on every page; I tried it on the Store's two rows and it put the pill under the right tab, then took
  my local test out again.

## 4. Not checked

- Nothing on a phone; motion seen only as still frames; no sound heard.
- The gift-code reward card and the Speed Pack moment were not seen in a picture (same calls as the ones that were).
- Deals across real days: checked by day numbers in smoke, not by waiting for days to pass.
- A real 30-day round by hand.
- Wording: pod odds still say "2 Plasma Cell" (no plural anywhere in the game's reward text); left alone.

## 5. Small taste questions for Rudy

1. The day-30 tile shows a hero as a dark shape with a "?". Or would you rather see a real face (it might read
   as "you get THIS hero")?
2. A pod you could open with a Keycard now shows a dark OPEN while today's gift is waiting (gold goes to the gift
   first). Happy with that order: gift, 30-day prize, pods?
