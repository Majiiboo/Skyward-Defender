# REVIEW-gifts: Store pods centred, daily gifts overhaul (2026-12-03)

From Rudy's notes on dev464 (S25 Ultra). Pictures: captures_review/gifts/ (480x1040).

## 1. Store pods not centred
- Problem: the three pod pictures share one 256 box, with the Uncommon pod small in it. The tile centred the box,
  not the pod, then grew the picture upward from its foot, so the Uncommon pod rode high and touched the outline
  (before_store.png).
- Fix: the pod picture is cut to the painted pod (HomeProp.POD_USED / pic_crop, measured on the pictures), then
  the pod and its platform are centred in the tile with the same room on every side (store.gd pod_pic). The
  Uncommon / Epic / Legendary take 88 / 94 / 100 % of the room, so they still read small to big.
- Where: the Store's wide pod cards, the square pod tiles, the pod sheet, and the pod rows on Home's pods sheet.
- After: after_store_pods.png.

## 2. Daily gifts overhaul
- The Store page now shows ONE "Daily gifts" card: today's gift and the next three days (after_store.png,
  after_store_day7.png). Today's cell claims it. A tap anywhere else on the card opens the drawer.
- The drawer (house sheet, drag down or Close) shows all 30 days in weeks of seven, each week ending on its
  pod, then day 29 and a wide day 30 (after_drawer.png). One gold button: CLAIM TODAY (only when it is ready).
- Days 7, 14, 21, 28 and 30 show a MYSTERY POD (Luna's closed pod, a little dimmed, with a "?"; Legendary pod
  for day 30, Epic for the others). Nothing names what is inside, so the hero on day 30 is a surprise.
- Claiming a mystery day opens a pod (the normal pod opening) with everything the day pays:
  day 7 = the week's day-7 gift + Keycards and coins (claim_day7*.png); day 21 = the Legendary pod's items +
  the day's gift; day 28 = the week's day-7 gift. Days 14 and 30: the pod shows the day's gift, then
  "Day 30 surprise / Choose a hero" (or the Epic chip) slides up (claim_day30*.png, pick_day30.png).
  Day 21 shows an Epic pod and opens as a Legendary one.
- A prize put off with "Later" waits as a gold-edged CLAIM pod at the front of the card (store_owed30.png).
- Rewards and timing are NOT changed: each day still pays the 7-day gift (Progress.ATTEND) and the 30-day
  prizes (Monthly) exactly as before. Smoke checks that day 7 pays the same coins as before.

## Checks
- Smoke: SMOKE OK (store checks rewritten for the one card; new checks: the drawer hides the five pod days and
  names the rest; claiming day 7 pays as before). Motion lint went down (3 fewer old-style tweens in store.gd).
- modes_check: MODES OK, 78 of 78.

## Not checked
- On the phone: the feel of the card tap vs today's cell tap, the drawer's height on the S25 Ultra's tall
  screen (cells grow to fill, up to 124 px).
- The day 14 / 30 flow past the pod's COLLECT button was checked in parts (pod, then the pick sheet on its own),
  not as one tap-through.
- An old save whose 7-day week is out of step with the 30-day count: its week's big gift (day 7 of the week)
  can land on a plain-looking day; mystery days follow the 30-day count.

## For Rudy
- Should day 21 also show the Legendary pod (it opens Legendary)? Now it looks like the others on purpose.
