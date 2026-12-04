# The Research Tree, built (2026-12-04)

Plain English for Rudy first, then the detail. Plan: RESEARCH-TREE-PLAN.md (you approved all eight picks on 4 Dec).
Branch: worktree `wf_5eacbdfb-4b8-1`, label rtree. Committed locally, NOT pushed, no build number bumped.

## In short

- The Research Lab is now **one tree**: a root at the bottom, three branches going up (Weapons & Hero, Base &
  Defence, Support & Economy), nine keystones at the top. 50 step nodes and 9 keystones (3 picks of one of two, plus 3
  between branches), exactly the plan's section 3 table.
- **Today's 40 Lab levels are 40 nodes** with the same numbers, prices and times. The smoke test checks every node
  against the old Lab's numbers, so a typo cannot ship.
- **Old saves convert exactly**: Lab level k of a project becomes that stat's nodes 1..k, a project that was running
  finishes free. Checked on every level of every project and 20,103 random old labs: not one stat moved.
- **The new kinds and the keystones work in the fight** (pierce, buildings +10%, Core Pulse charge, drone fire rate,
  Patrol loot; Crit Arc, Hot Barrel, Spiked Dome, Last Stand, Overclock, Spotter Drone, Overwatch, Stasis Pulse,
  Wingman Link). **None of it is balanced yet**: they use the plan's numbers as written, as you said ("build all,
  measure later").
- **The page is a map**: drag, pinch (0.35x shows the whole tree, up to 1.6x), a flick glides on and slows, the edges
  stretch a little and spring back. Jump chips (Weapons / Base / Support), Next, a timer chip while a node runs, and
  All bonuses (Lab + Star Chart = total). The bench is a drawer at the bottom with the ONE gold START / COLLECT.
- **Luna's tree art is not painted yet.** The nodes use the Lab's own pictures in round frames (step nodes) and
  hexagons (keystones), with drawn lines. The page already loads her planned files (`tree/key_<id>.png`,
  `tree/step_<kind>.png`, `tree/root.png`) the moment they exist.
- The Star Chart is unchanged.

## Checked

| What | Result |
|---|---|
| Smoke (`tools/dev/smoke.gd`) | **SMOKE OK (0 failures)**, with new checks: node totals vs `Research.amount`, every need exists, no loops, every node reachable, the old 40 nodes cost exactly 280,000 coins / 38,800 Alloy / 5,200 Cells, 3,000 random old labs convert exactly, keystone needs a Void Core, pick darkens the other, swap costs 20,000, the gold START follows the path, and the map's touch handling (drag 1:1 after 10 units, tap, pinch limit + spring back, edge stretch + spring back, overview fits 480 x 960) |
| Conversion test (`tools/dev/tree_convert_test.gd`) | **TREE CONVERT OK**: 20,103 cases, 0 differ (every level of every project idle and running, random mixes, junk saves) |
| Long check (`tools/dev/modes_check.gd`) | **MODES OK: 78 of 78** (run on the first commit; later changes touch only menus and words) |
| Keystones in a real fight (`tools/dev/ks_probe.gd`, new) | Stage 20 with A-a / B-a / C-a / K1-K3: Overclock, Spiked Dome jolts, Wingman target, Crit Arc jumps and Stasis Pulse all fired. Stage 40 with A-b / B-b / C-b / K1-K3: Hot Barrel, Last Stand, Spotter mark and Stasis fired. No script errors |
| Pictures (`captures_review/rtree/`, looked at) | start (fresh tree, root suggested) at 960 and 1040; mid-progress with a node running (timer chip, ring, Rush) at 960 and 1040; the overview zoom (0.35x) at 960 and 1040; zoomed in 1.4x on a locked node with the drawer up (red price, needs); keystone pick: Hot Barrel dark with Swap (1040) and Spiked Dome open with its Void Core price (960); a collect (frames 9 / 14 / 20 / settled: the node fills, two new nodes open); All bonuses |

## NOT checked (say so before calling it done)

- **No phone.** Pinch, fling, the edge spring and the drawer were checked by feeding touch events in the smoke test
  and by pictures on the PC, never by a finger. The plan says step 5 is not done until pinch and fling are checked on a
  phone. Also the 120 Hz feel, the breathing / running light parking (they use `Motion.ambient`), and touch sizes.
- **No balance.** No economy_check or balance_sim was run (deferred). Open questions from the plan's section 8 stand:
  Void Core income vs 6 keystone cores, Patrol loot +20% is new income, Spiked Dome on AFK, Crit Arc next to Chain
  Spark / Thunder Lance, AUTO never safer than by hand.
- Sound by ear.

## Choices made while building (taste questions for you)

1. **Spiked Dome on a crash.** A bug that flies into the shield dies there, so a jolt on IT would do nothing. The
   jolt goes to the nearest other bug within 80 units of the crash; a Hive picker pecking the shield is jolted
   itself. Still at most 4 jolts a second. Keep, or only pickers?
2. **Stasis Pulse timing.** The pulse already freezes small bugs for 2 s; the 20% slow runs for 2 s AFTER that freeze
   (otherwise it would do nothing). A boss keeps the pulse's own longer slow (2.5 s), never both, as the plan says.
3. **Overwatch "close to the shield"** = within 140 units above the dome's top.
4. **Crit Arc** reaches the nearest bug within 160 units; one jump a shot; never starts Chain Spark.
5. **Hot Barrel** counts "without a break" as no gap longer than 0.6 s between volleys.
6. **Wingman Link** crits with the Lab's crit rate only and uses the hero's crit damage.
7. The Workshops nodes also make the Reactor's pulse cut 10% bigger (it is "every building's effect"); the hero
   page's pulse wait shows the same as the fight.
8. A done node's bench button is a dark "Next" (to the next suggestion) instead of a dead "Finished".

## Where it is

- `research_tree.gd` (new): the nodes, needs, tiers, branch colours, map places, the order.
- `research.gd`: the rules on the tree. Save `"research_tree": {"done", "active", "done_at", "hw", "last"}`. An old
  `"research"` entry is read (converted) until the tree's own entry is written; it is left in the save one version, as
  the plan says. Old callers keep working: `Research.start(save, "optics")` starts that stat's next node, `level()`
  and `bonus()` read the same eight keys (plus `pierce`, `bld`, `pulse`, `drone_rate`, `patrol`), `keys()` lists the
  keystones in force.
- `pan_zoom.gd` (new): the map control (drag, pinch, fling, edge spring, glide, overview zoom).
- `research_page.gd`: rebuilt as the map, the bench drawer, the chips, All bonuses.
- `battle.gd`: next to `_apply_research`, block "THE RESEARCH TREE IN THE FIGHT" (constants KS_* hold every number).
- Callers: `events.gd` (a fair event kit drops `research_tree` too), `patrol.gd` + `hub.gd` (Patrol loot), `heroes.gd`
  (shown pulse wait), `research_badge.gd`, `hints.gd`, `goals.gd`, `tools/dev/economy_check.gd` (buys open nodes,
  shifts the tree's clock), `tools/dev/modes_check.gd` (the tree is part of the player's own kit).

## Left for later (the plan's steps)

- Step 7, measure: economy_check before/after for light, regular and heavy players; balance_sim with each keystone and
  new kind on and off at stages 20, 35, 50 with human / auto / afk pilots; BALANCE.md rows.
- Step 9, Luna: one test picture first (background + one frame), then the list in the plan's section 9.
- The old `"research"` save entry is to be removed one version after this ships.
- `tools/balance_sim.gd` still models the old eight projects (it never buys the new nodes or keystones).

## Fixed after review (2026-12-04)

Five findings from the review of the tree, all real, all fixed:

1. **Hot Barrel never switched on for slow guns.** A pause longer than a fixed 0.6 s counted as a break, so Orbit's
   sniper (one round a second) and a heavy gun on AUTO (0.8 s, 0.69 s from stage 45) restarted the 3 s count on every
   shot. Now a break is measured against his own pace: `_aim_and_fire` keeps the wait it worked out (`_ks_pace`, after
   cards, AUTO, bursts and the ability) and a break is a gap longer than `max(0.6 s, pace x 1.5 + 0.1 s)`. (This
   replaces taste question 5 above.) `ks_probe.gd` takes `KS_HERO` and `KS_KEYS` now and prints the longest unbroken
   firing: **Orbit on AUTO at stage 20: 44.6 s unbroken (pace 1.33 s), Hot Barrel on. Gizmo's heavy gun on AUTO at
   stage 46: 18.7 s unbroken (pace 0.92 s), Hot Barrel on.** Before, both paces were over 0.6 s, so neither could.
2. **The Stats sheet's ability wait left out the Workshops.** The fight multiplies the Reactor's ability cut by
   Tuned / Master Workshops; `Heroes.cd_total` now does the same. New smoke check: with G1 + G2 done and a Reactor
   Lv.10, the Stats sheet's wait equals the fight's own `_bld_apply` result.
3. **The bench sat under the phone's gesture bar.** The drawer's bottom padding now adds `NavDock.gesture_inset`
   (read once, again only when the window changes size, as hub.gd does). Captured with `SAFE_TEST_BOT=24` at 480 x 960:
   START sits 24 px higher, clear of the pretend bar (`captures_review/rtree/start_960_gesture24.png`,
   `keystone_960_gesture24.png`).
4. **Keystones too close.** Hot Barrel moved out to x 2.8 (was 3.1) and Overclock to x 9.2 (was 8.9); Overwatch and
   Stasis Pulse stay where they were (moving them right / down ran their names into Bulkhead Suit and the step nodes
   below). Hot Barrel's name and "swap" now end about 26 px short of Overwatch's hexagon at 1.0x; Overclock's name is
   clear of Stasis Pulse at 0.75x (`keystone_960.png`, `keystone_1040.png`, both looked at).
5. **Swap offered while the other keystone was only running.** The pulled-up drawer now says "<other> is being
   researched. This one goes dark while it runs." with no swap button, and the map shows no "swap" under it
   (`keystone_other_running_960.png`). When there is something to swap, the button is disabled whenever the swap is
   not possible (red price when short of coins, else the reason as its text) instead of toasting "Nothing to swap".

Checked: SMOKE OK (0 failures), MODES OK: 78 of 78, the two Hot Barrel probes, the pictures above. NOT checked: a phone (the real
gesture-bar inset, which with immersive mode may be 0), and Hot Barrel by hand with the sniper's half-second hold
(the gap allows 1.5 x pace + 0.1 s, which covers 1.0 s + 0.45 s). Seen while capturing, not fixed: after the debug
hook `_dbg_at` with the drawer left down, the collapsed bench was drawn about 270 px tall with an empty lower half (the
same with and without the gesture change; the normal opening of the page shows the usual strip). Worth a look on a
phone.
