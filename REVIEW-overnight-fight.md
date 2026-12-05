# Overnight fixes: the fight (2026-12-05)

Three bugs found by the overnight review and checked against the code. All three fixed in battle.gd, each with a
check at the end of the quick test (tools/dev/smoke.gd, "OVERNIGHT FIGHT FIXES"). No balance numbers changed.

## 1. Evasive never saved him from a boss escort's dive
- **What was wrong:** the Evasive hero chip ("some enemy hits miss him") is a dice roll. Every other enemy hit is
  rolled once. A boss escort's dive checked "is it touching him?" every frame, and a dodge left nothing behind, so
  the dice were rolled again on the next frame, and the next: 12 to 16 rolls for one dive. The dodge almost never
  held, so against escorts the chip did nothing.
- **What now:** when Evasive makes a dive miss, that dive is marked as missed and flies on through him. The escort's
  next dive rolls afresh. Decoy, the Guard drone and Tundra's shell already worked once a hit; they are unchanged.

## 2. Heat 10 could put about twice the late-game crowd on screen
- **What was wrong:** a Heat fight reads the crowd of a harder "like stage" (up to about 70) and then multiplies the
  bug count, the arrival pace AND the "sky is full, wait" limit by up to 1.6 again. At Heat 10 the limit came to
  about 130 bugs at once, against about 68 on stage 60; the limit was also only a slow-down, never a stop. Nobody
  had measured that on a phone.
- **What now:** a Heat sky holds no more bugs at once than stage 60's own limit (68). The extra Heat bugs still come
  (Heat still means more enemies); they wait until there is room, and a group is cut to the room left. Plain
  campaign fights and every other mode are untouched.

## 3. The core-tap lesson could freeze an AUTO fight
- **What was wrong:** saves from before the core tap (Rudy's phone among them) are shown the core once more in their
  next campaign fight: the world slows to 6% until he taps the core. With AUTO on, nobody taps: the fight crawled
  for about 17 seconds before AUTO fired, or stayed nearly frozen when fewer than 6 bugs were up.
- **What now:** the lesson waits while AUTO plays and comes in the first moment he plays by hand. If AUTO is
  switched on while the world is waiting, the world runs at full speed again (the hand still points at the core).

## Checked
- The quick test prints SMOKE OK with the new checks; the long check (every mode into a fight to its end) was run.

## Not checked
- None of this on a phone, and nobody played it by hand. Fix 2 was not measured for frame rate: 68 bugs is the
  plain stage-60 sky, which was itself never timed on a phone. The design brief says 40-50 bugs; bringing the whole
  late game down to that is a balance change for the big balance pass (BALANCE DEFERRED), not done tonight.
- Fix 2 makes Heat 10 fights a little longer (the extra bugs queue instead of piling on). Heat win rates were not
  re-measured (REVIEW-fz-heat.md has the old numbers).
