# Overnight fixes: Research Lab (2026-12-05)

Seven bugs that reviewers found and checked against the code. All seven are fixed. No balance numbers changed and nothing new was added.
Smoke prints SMOKE OK, with one new block at its end ("ov research").

## What was wrong, and what happens now

1. **Your phone's running research was going to be charged twice (the important one).** The test builds before the levels (dev465-469) charged the WHOLE price of a node when you started it. After the levels update, a node that was still running finished as level 1 only. Levels 2 and 3 then cost their share again (+60 to +80% of the node's price, plus another wait).
   **Now:** a node that was running before the levels finishes as the whole node when you collect it. The save keeps a small "whole" mark until then, so a crystal rush in between does not lose it. While it runs, the bench shows no "Level 1 of 2" and lights every level. Nodes started after the update work as before, one level at a time.
2. **Welcome back said "The research lab is free" forever** after you had researched everything, or when you could not afford any next level. **Now** it only says so when something can actually be started, the same rule the Home goal line and the red dot use.
3. **The bench button said "Lab busy" while the lab was really waiting for you to collect.** That happened when you picked another node. **Now** it says "Collect first". A tap still glides to the ready node.
4. **A tap on an empty part of the top bar** (the gap between the branch chips and Next, or a near miss) went through to the map and picked a node hidden under the dark shade. **Now** taps under the solid shade belong to the bar and do nothing on the map.
5. **A touch the phone cancelled counted as a tap.** That happens with the back-swipe from the edge, pulling down the notification shade, or a 3-finger screenshot. It selected the node under your finger. **Now** a cancelled touch only ends the gesture: no tap, no fling.
6. **The tree asked the phone for its notch size about 60 times a second** while the map moved (a slow call into Android). **Now** it asks once, and again only when the window changes size (same as the bottom inset already did).
7. **The Lab badge on Home re-read the whole save from disk every 10 seconds,** even in the middle of a scroll or a drawer sliding. **Now** it skips its look while something is moving. It reads the save again only when the game wrote it, using the same rule as Home's fuel counter. The clock still moves the ring.

## Pictures (checked by eye)
- `research_collect_first.png`: a level is ready and another node is selected. The button says "Collect first", and the top chip says READY.
- `research_old_whole_node.png`: an old-save node running. "5h 32m left" with no "Level 1 of 2", and both levels are lit.
(These are in the overnight scratch folder ov_caps/fixed/.)

## Not checked
- Not tried on the phone: the back-swipe cancel (5), the notch speed-up (6) and the badge (7) were tested with fed-in events and code checks only.
- One rare case cannot be repaired: an old running node that a levels build (dev470 or later) ALREADY rushed. That rush saved the old wait as if it were a level's wait, so the save no longer shows it was paid whole. That needs your phone to have been on dev470+ and to have rushed that exact node. If it happened, the node shows as level 1 and you can tell me.
- modes_check was not run: nothing in the fight or the modes was touched.
