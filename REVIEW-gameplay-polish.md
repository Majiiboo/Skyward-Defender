# Gameplay polish: the fight side (2026-12-03, night)

Rudy asked for the game to be debugged and polished before we add anything. The menu motion work runs in another
branch, so this round was the FIGHT. Read-only checkers found 23 possible problems in the fight code and the new art
of today (Luna's death pop, painted shots, six abilities, boss blast, Neon Runner in the fight). I read each one in
the code and decided myself. All 23 were real; 22 are fixed as described, and item 20 is fixed by item 23's bigger
change. No balance numbers were changed (damage, health, costs, rates, rewards), no new text was put on the fight
screen, and none of Luna's art was redrawn.

Checks: `tools/dev/smoke.gd` prints SMOKE OK, with a new `_check_gameplay_polish` (about 30 checks: some test the
rule itself, some make sure the fix stays in the code). The long check `tools/dev/modes_check.gd` (every mode
played to its end): see the last section. Pictures were taken before and after every change you can see (in
`captures_review/gp/`, not in git).

## What was fixed

### Today's new art

1. **Night Watch's ring of moonlight never showed when Orbit was the wingmate.** With Rook (or any of the first
   six) on duty and Orbit as wingmate, Night Watch worked (every shot pierced and crit) but Luna's ring was not
   drawn: the ability drawing skipped itself because nothing else of the second six was active. The capture hook
   had a trick that hid this. Now the ring is drawn whenever Night Watch is live, and the trick is gone.
   Before: no ring. After: the ring turns round him (captured with Rook).
2. **Blaze's Roar left from the empty sky above him.** Luna's roar picture is a ring of fire open at the bottom;
   its centre sits 59% of the way down the picture (measured on the picture). The code put the picture's BOTTOM
   on him, so the ring's centre was up to 360 px above him. Now its centre is on him (`ROAR_MID`). Before: the ring
   grew round a point in the sky. After: it bursts out round Blaze, with the open end below him.
3. **Rook's Neon colourways (Arcade, Toxic) carried Rook's normal pistol.** Their folders have the six body
   pieces but no pistol; the game fell back to his normal one. A colourway now borrows from its own skin first
   (the Neon pistol), then his normal pieces. If the Neon pistol does not suit a colourway, the fix is a Luna
   brief for a pistol per colourway (not a tint in code).
4. **Neon looks that borrow the normal jet flame drew it too small** (Rook Neon 17% small, Tundra 11%, Patch 5%),
   because the look was painted bigger. The borrowed flame is now scaled the same way the borrowed weapon already
   was (`top_scale`). Looks with their own flame are unchanged.

### How the fight plays

5. **The hero's fire rate depended on the frame rate and on game speed.** After each shot the timer was reset to
   the full wait and the time past the shot was thrown away, so a fast gun fired on whole frames only: a 0.077 s
   gun really fired every 0.100 s at 30 fps (Battery saver) or at x2 speed, every 0.083 s at 60 fps. Fast guns
   lost up to a quarter of their damage, and the paid x2 speed made fights slightly harder. Now the time past
   the shot is carried over (at most one frame, so a pause never banks shots). Smoke checks: 130 shots in 10 s
   at 30, 60 and 120 fps alike. **Note:** the balance simulator steps at 30 fps, the worst case, so fast weapons
   will now measure somewhat stronger in it than before (up to about 25% for the fastest, a few % for most).
   The balance numbers were NOT re-measured in this round.
6. **Enemy shots that left by the top or a side were never removed.** The Refractor's spiral and the Tempest's
   spokes throw half their shots upward; in a long Boss Rush or Horde run hundreds piled up off screen, each one
   moved, tested against every bolt and drawn every frame. They are now dropped once off screen on any side.
7. **A boss could start hatching her brood in the middle of her own move.** The Sentinel's beam (and the
   slash, spiral, sweep, pincer, and the Stormheart's throw) froze half way for 3 seconds, vanished from the
   screen, then carried on with no warning. The brood now waits until the move ends.
8. **A planet boss's death was not safe.** For the 1.3 s she falls, a spit or a crash could still take the last
   of the base (BASE LOST after the boss was dead) or down the hero; and the bugs killed by her burst dropped lava
   drips, wrecks and spore pods that started new fights after the burst. Now nothing hurts him or the base from
   her last hit until she is gone (unless a second boss still fights, in Boss Rush pairs), and bugs killed by her
   burst leave nothing behind. Score and coins for them are unchanged.
9. **A card pick opened over the boss's burst** (her rain of gems levelled him up), at the very end of the stage:
   a card worth nothing, where the player could pay crystals or watch an ad for a refresh. The XP is kept, but no
   pick opens while she goes down.
10. **Sparks, gem drift and boss pieces slowed by a fixed amount each FRAME.** So Luna's new death pop and the
    boss blast threw their sparks twice as far at 30 fps and half as far at 120 fps (your S25 on Full) as in the
    60 fps pictures they were tuned on, and the sparks stood still during the boss-kill slow motion. They now slow
    per second: the 60 fps look on every setting.
11. **The phone's Back gesture on a planet briefing** ("INCOMING TRANSMISSION", stages 1, 11, 21 ...) let the
    first wave start behind the card, and a second Back opened the pause menu under it. Back now does nothing
    until Launch is tapped.
12. **A supply crate broken with the last bug opened "SUPPLY DROP - Take one" over the STAGE CLEAR flight**, where
    every offer but the Bounty does nothing. It now pays its Bounty purse quietly (the one offer that still
    means something), and a crate still due does not drop over the victory flight.
13. **Two-gun heroes (Blaze, Sparks) showed the flash on the wrong gun.** The shot left the right gun, but the
    flash, Blaze's flame cones, the Rapid Pulse hot muzzle and a burst's next bolt appeared on the OTHER gun, and
    the Railshot beam hopped between his hands every shot. Now they sit on the gun that fired; the beam keeps to
    the right gun. Before (capture): claws from the right gauntlet, cones from the left. After: both from the same.
14. **Twin Trigger and the Lv.35 "every 6th shot fires a twin" copied the wrong shot** when Loose Screws, a Fox
    Wisp or a split chip had added a small shot on the same trigger pull (the twin was a copy of that small
    shot). It now copies the main shot, as round 5 did for the other copies.
15. **A dead boss's shots hurt the base.** A boss's shots aimed at the hero should die on the shield without
    hurting the base; that only held while she was alive. Kill a Refractor with her spiral in the air and every
    shard cost 8 base. Now a shot aimed at the hero never costs the base, alive or dead.
16. **A hero sitting low on the dome was safe from every boss.** Boss shots aimed at him faded out on the dome
    before reaching him, and the Thornwing's poison walls faded there too, so sitting on the dome made boss
    fights free. Now they fade only once they have passed him. **This is a gameplay change you will feel:**
    hiding on the dome no longer works against bosses (ordinary bugs' shots still hit the shield as before, and
    the autopilot only goes down there to clear Hive pickers). Not re-measured in the simulator.
17. **A frozen Hive picker kept pecking the shield.** Frozen now means frozen: it sits still, does not peck, and
    its time on the shield does not run.
18. **A Wrecker never went for a pod whose holder had died** (in Boss Rush / Horde, when a second Wrecker came).
    It now does.

### Can you see it

19. **Ember's fire patches and lava pools were drawn over enemy shots**, runner lanes, hazard circles, gems and
    the Thornwing's walls: a glob crossing Firestorm's band vanished for about 150 px. The burning ground is now
    drawn under all of those (still under the bugs).
20. **Enemy shots were drawn under the bugs**, so a glob from a back-row Spitter was hidden by the pack in front.
    Fixed by 23.
21. **The spit warning ring was half hidden and in the wrong place.** It was drawn before the bug's body (which
    covered it) and aimed at a point about 35% too far out (the size was applied twice). It is now drawn over the
    body and closes on the exact point the shot leaves from. Before/after captured.
22. **The biggest screen shakes played as a slow sway.** The shake's wobble ran on the fight's clock, which slows
    to a fifth during the boss-kill slow motion, so the boss death and burst shook at about 3 times a second (a
    drifting camera) instead of a shudder. The shake has its own clock now; how long it lasts is unchanged.
23. **The hero's body hid the shot about to hit him.** Enemy shots now have their own layer, above the bugs, the
    burning ground, the ability pictures and the hero, and below the light layer and the top bar. Luna's painted
    family shots (lasers, arcs, shards, crescents, orbs) were already on the light layer and are unchanged.
    Before (capture `_dbg_shot_order`): shots behind the bugs and the fire band nearly invisible, the glob next to
    the hero half behind him. After: every one visible. Checked with the Thornwing's spines as well.

## Not done / not checked

- Item 5's balance effect was not measured: the simulator should be re-run before the next balance pass (fast
  weapons will read stronger at its 30 fps step). Guns that fire faster than once a frame (none today) still fire
  at most once a frame.
- Item 16 was not measured in the simulator either; boss fights are now a little harder for a player who sat on
  the dome.
- Item 3: whether the Neon pistol suits Arcade and Toxic was not judged by eye at full size (the capture is
  small); if it clashes, Luna paints one per colourway.
- Item 4: the flame size change was checked by the numbers (x1.2 for Rook Neon); the flames are small while he
  stands still and could not be compared well in a capture.
- Nothing was checked on a phone: frame rate with the new shot layer (one more draw layer; expected to cost very
  little), the shake feel, the sparks at 120 Hz.
- No sound was changed or listened to.

## Tools added

- `battle.gd _dbg_shot_order` (capture hook): a row of bugs, a band of fire, enemy shots over both and next to the
  hero, the Spitters' warning rings closing. `CAP_SCENE=res://battle.tscn CAP_CALL=_dbg_shot_order CAP_SET=auto_on=0`.
- `tools/dev/smoke.gd _check_gameplay_polish`.

## The long check

`tools/dev/modes_check.gd` on the finished branch: **MODES OK, 78 of 78 cases passed** (every mode, every hero
and weapon class, buildings, bonds, evolutions, a lost fight, the end screens, the Try window). Smoke: SMOKE OK.

## Fixed after review

One finding: **item 5 (the fire pace) makes the hero's guns stronger, and that was not measured.** True. The fix
is kept (it is a real bug: how fast a gun fired depended on the frame rate, its level and the game speed), but it
is now treated as a balance change and measured.

- A switch, `battle.gd FIRE_CARRY` (true in the game), and a sim dial `SIM_FIRE_CARRY=0` in
  `tools/balance_sim.gd` that brings the old pace back, so the two can be compared. Smoke checks the game keeps
  the new pace.
- **Measured** (the simulator steps at 30 frames a second, where the old pace lost the most; human player,
  the economy's kit `SIM_KIT=econ`; old pace -> new pace; 3 fights a cell unless said):

| Hero (gun) | Stage 40 | Stage 50 | Stage 60 |
|---|---|---|---|
| Frost (stream, the fastest gun) | 3/3 -> 3/3, boss 245 -> 155 s | 1/3 -> 2/3 | **3/9 -> 8/9** (9 fights) |
| Sparks (twins) | 3/3 -> 3/3, boss 259 -> 184 s | 2/3 -> 1/3 | 1/3 -> 1/3 |
| Rook (pistol, the anchor) | 2/3 -> 2/3 | 0/3 -> 1/3 | 0/3 -> 1/3 |

  Rule "an under-levelled player on AUTO must not win stage 20" (AUTO, the expected kit 8 stages under):
  **0/12 -> 2/12**, bosses killed faster (median about 150 -> 105 s). REVIEW-difficulty-final.md had already
  measured 2/6 there before this change (the hero is capped at Lv.20 from stage 9 to 22, so "8 under" is nearly
  a full kit), so the rule was not holding cleanly before either.
- What it means: the twins and the pistol move within noise. **The frost rifle jumps clear at stage 60.** It is
  the gun that lost the most: at Lv.14 it fired every 0.100 s instead of 0.084 s at 30 AND at 60 frames a second
  (a fifth of its damage gone; before any fire-rate card or perk); at Lv.16 it lost a fifth at 30 frames but almost nothing at 60. So "the old pace"
  was not one pace: it changed with the phone's frame rate and the weapon level, which is the bug.
- **Not changed, for Rudy to choose** (balance is his, and he asked to hold the pace until his test run):
  1. Keep it as it is now (my pick): every gun fires as written; Frost is a little stronger late, which he was
     not before.
  2. Slow the frost rifle's rate gain a little (`rate_per_level` 0.015 -> about 0.010: Lv.16 0.087 s a shot in
     place of 0.082) to take back part of the lift, then re-measure.
  Either way, the stage 40-60 table in REVIEW-difficulty-final.md was measured at the old pace and reads a bit
  low now for fast guns; re-run it with the next balance pass. Logged in BALANCE.md (change log, 2026-12-03).
- Not measured: the other stream heroes (Nyx, Ember, Inkwell, Orbit's sniper is slow and unaffected), Blaze's
  twins, Horde and Boss Rush, Expeditions; any sample here is a hint (3-12 fights), not a measurement.

**Decided (Rudy, 2026-12-03):** keep the true fire pace as it is. Frost is tuned again only if his test run shows it is needed.
