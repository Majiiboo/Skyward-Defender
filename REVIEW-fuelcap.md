# REVIEW: the Fuel cap and touch areas (8 Dec, key "fuelcap")

Two approved items, built on branch worktree-wf_4aa50677-3e9-4 (not pushed):
1. **Fuel:** a pilot level up now fills Fuel to **capacity + 30** at most. That is 90 while the bar holds 60.
   (IMPLEMENTATION-QUEUE 4.01; SETTLED-2026-12-07.md, the game-wide review's "Fuel" line.)
2. **Touch targets** (DESIGN-DECISIONS.md section 0, row 4). Every button a finger presses should be at least
   48 dp. A new tool finds the small ones, and I fixed them on every page except Home.

## 1. Fuel: the level-up refill is capped

**What changed**
- A level up still pays +30 Fuel a level, but only up to 90. Some examples:
  - 55 Fuel + one level = 85 (the full +30).
  - 80 Fuel + one level = 90 (+10).
  - 20 Fuel + three levels = 90 (+70).
- If Fuel is already above 90, a level up adds nothing and takes nothing away.
- The end card shows what was really paid, for example "PILOT LEVEL 10! +5 FUEL". At the cap it shows only
  "PILOT LEVEL 12!".
- **Nothing else changed.** Quest Fuel, the Daily pack's +10, the crystal refill and the refill over time all work
  as before. Only the level-up path is capped.
- The code: `Energy.level_gain` and `Energy.level_cap()` in energy.gd (`LEVEL_OVER := 30` is the one number to
  change). battle.gd `_end_run` calls it. progress.gd needed no change.
- Old saves work. A save with more than 90 Fuel keeps it all.

**Measured with the first-hour audit's own method:** `tools/dev/firsthour_run.gd`, a brand-new save played by the
autopilot from Home's PLAY. A loss is replayed and counted as a win, and no retry is charged. It now takes FH_LAST=20
and prints Fuel after every stage. Both runs were the same replay at 480x960.

| Fuel on Home after stage | 5 | 10 | 15 | 20 |
|---|---|---|---|---|
| Before (uncapped) | 85 | 180 | 215 | 250 |
| After (cap 90) | 85 | 90 | 90 | 80 |

The "before" run read 215 at stage 15, as the audit did. After the cap, Fuel stays between 80 and 90 from stage 6 to
stage 20. Pilot levels were the same in both runs (Lv.13 at stage 20). Logs are `captures_review/fuelcap/before.log`
and `after.log` (the FUELAT lines).

What this means for a player: the first hour still has plenty of Fuel. The bar sits a little over full instead of
piling up to four times full. The real test is a player who loses and pays for retries (see "Not checked").

## 2. Touch targets of at least 48 dp

**The tool:** `tools/dev/touch_audit.gd` (how to run it is at its top). It opens:
- Home;
- the Heroes, Store, Quests and Modes pages, with every tab and sub-tab;
- the six mode pages;
- Campaign, Settings, Research Lab, Season, Star Chart, Forge, Patrol, Recruit Beacon and the Expedition board.

That is 48 screens. On each one it lists every control a finger can press whose touch area is under 50 x 50 game
units. The touch area is measured with the game's own hit test, walking out from the middle of the control. A
neighbour that keeps its edge makes the area shorter, just as on the phone.

**Units and dp:**
- On Rudy's S25 Ultra, 1 game unit is about 0.96 dp, so 50 units is about 48 dp.
- On another phone, 1 unit is about (screen width in dp) / 480. So 50 units is at least 48 dp on any phone at least
  460 dp wide. Most current phones are 360-480 dp wide.
- On a 360 dp phone, 50 units is about 37.5 dp. The game's whole layout scales the same way there, so reaching 48 dp
  on narrow phones would need a different base width. That is not part of this item.

**How it was fixed: the touch area, not the look.**
- `touch_pad.gd` (TouchPad) grows a control's touch area evenly to 50 x 50, by at most 12 units a side. Nothing
  moves and nothing is drawn differently.
- It never steals a tap:
  - A point on another button belongs to that button.
  - In a gap between two grown areas, the nearer button wins.
  - A big pressable surface (a map, a whole card, over 120 units both ways) does not count as a neighbour.
- `TapButton` (every button UIKit makes) uses the same rule. Its old rule was 44 units, by at most 7 a side. This one
  change fixed most of the list, Home's kit buttons included. It changes only the touch area, never the look.
- Plain buttons got `TouchPad.pad(...)`:
  - the Base card's change and "i" squares;
  - the hero's element pill and Looks hanger;
  - the Looks drawer's colour swatches, "+n" and Look Shards;
  - the Forge's "i" on recipes, the element pickers, the rungs and the need chips;
  - the Store's "?" peeks, FREE and Look Shards;
  - the twist icons on mode pages and every reward token (rewards.gd);
  - Settings' switches, "i" and choice pills;
  - Research's branch chips and timer chip;
  - the Star Chart's card line, "All bonuses" and its stars;
  - the Expedition planet arrows.
- **Three controls had to grow, because their neighbours sit flush against them:**
  - Forge's Refine and "All spare" buttons are now 50 tall (they were 44).
  - Forge's need chips are now 50 tall (they were 44).
  - The need box is 12 units taller. In the 480x800 capture the Ready Now list still shows two and a half cards.

**Before: 136 small controls on 48 screens.** The size is the touch area in units; "x5" means five alike:
- Home: profile 44x44, Fuel 89x44, coins 95x44, crystals 74x44, menu 44x44, elements 44x44, stage name 255x45,
  Map 74x44, Enemies 271x44, Standard 86x44, Elite 56x44, stage arrows 44x44 (x2)
- Heroes: Hero tab 230x44, Base tab 231x44, element pill "Laser" 86x44, Looks hanger 44x44
- Heroes > Base: Loadout 304x44, Change 44x44, "i" 44x44
- Heroes > Forge and the Forge page (each line twice):
  - "?" 44x44, Back 76x44 (Forge page);
  - need chips 49x44 (x2), Load 70x44 (x5), the three rungs 48 tall;
  - Refine 84x44 (x2), All spare 96x44, recipe "i" 44x44 (x11)
- Store: Pods 184x44, FREE 42 tall, "Keycard needed" 44 tall, Beacons 48 tall, "Have a code?" 150x44, Supplies "?"
  44x44 (x3), Looks Look Shards 84x44
- Quests: Daily / Career 230x44, Today 460x44, Go 64x44, Career > Heroes 304x44, Claim 72x44, Later 44 tall,
  Collection Enemies / Bosses 181x46, Go 84x44
- Mode pages: Back 76x44 (x6), twist icons 44x44 (x4), reward tokens 42x42 to 46x46 (x4), Event store 44 tall
- Campaign: Back 76x44, Standard 460x44
- Settings: Back 76x44, General 226x44, switch 58x44, Quiet 64x44, Medium 72x44, the "i" 38x52, Reset 76x44,
  Balanced 79x44
- Research: Back 76x44, Weapons 82x44, Base 54x44, Support 74x44, Next 62x44
- Season: Back 76x44
- Star Chart: Back 76x44, "Next card" line 32 tall, Rifle 226x48, a star 46x61, All bonuses 44 tall
- Patrol: Back 76x44, Claim again 48 tall
- Recruit Beacon: Back 76x44, Pick wanted 118x44, Odds 64x44, Marks 92x44
- Expedition: Back 76x44, planet arrows 46x46 (x2)

Some rows read wider than the screen (908, 928). Those rows sit in the sliding page holder. Only the short side
matters for this check.

**After: 14 small, 13 of them on Home.**
- Home (hub.gd, not mine to change; for the home builder). These are plain Buttons in hub.gd, mostly from its own
  `_icon_button`:
  - profile 44x44, menu 44x44, elements 44x44;
  - Fuel 89x44, coins 95x44, crystals 74x44;
  - stage name 255x45, Map 74x44, Enemies 271x44;
  - Standard 86x44, Elite 56x44;
  - stage arrows 44x44 (x2).
  - Each needs `TouchPad.pad(b)` where it is made, or a 50 size.
- Heroes: the Looks hanger answers 49x50. It is 1 unit short on one side, where a neighbour sits about 2 units away
  (about 47 dp). Left as it is.
- ui_kit.gd: nothing left. Its buttons are TapButtons and now answer over 50.
- ui_states.gd `icon_button` (the tokens builder's file) still makes a plain 44 Button. Its one caller outside Home,
  base_tab.gd, now pads it. Making it a TapButton in ui_states.gd would cover future callers.

Logs: `captures_review/fuelcap/touch_before.log` and `touch_after.log`.

**Device pass:** `tools/dev/fuelcap_shots.sh` took 14 pages at 480x800, 960 and 1100 (42 pictures in
`captures_review/fuelcap/`). I looked at Forge, Forge scrolled, Forge in the Heroes tab, Settings, Today's Mission
and the Base tab:
- nothing overlaps;
- no text is cut;
- nothing new sits under the bottom bar.
Only Forge changed visibly: its need box is 12 units taller. The Forge pictures show the first-time Forge guide open,
because it comes from the test save, not from this change.

## Checks
- **SMOKE OK.** The new FUELCAP block (at the end of smoke.gd) checks:
  - the cap is capacity + 30;
  - the four examples above, and that Fuel above the cap is kept;
  - quests and the Daily pack are still uncapped;
  - battle.gd uses the cap;
  - a padded 30-unit button answers 10 units around it, stops at a neighbour's edge, and the nearer of two wins in a
    gap.
  - The FIRSTHOUR check for the battle.gd line was updated to the new call.
- **MODES OK: 78 of 78** (tools/dev/modes_check.gd, every way into a fight played to its end).

## Not checked
- **No real phone.** Touch areas were measured in the engine, not with a finger. A real tap test on the S25 Ultra
  should sign this off, and the stage arrows and top bar on Home most of all.
- **Sheets and drawers were not walked by the audit.** These were padded by reading the code, not measured:
  - the Looks drawer, pop-up sheets, the Forge element picker and the reward sheets.
  - The fight screen was not audited either.
- **The Fuel replay never pays for a retry.** A real player who loses pays 5 Fuel a try, so his bar will sit lower
  than 80-90. Whether 90 is the right final number belongs to the balance pass.
- Nothing was heard.

## Review (8 Dec, a second pair of eyes, branch review-fuelcap8)
Checked against the task, DESIGN-DECISIONS.md section 0 (row 4), DESIGN-BIBLE.md and REVIEW-kit.md.

**Fuel cap: done as asked.**
- Only the level-up path is capped (battle.gd `_end_run` through `Energy.level_gain`). Quests, the Daily pack, the
  crystal refill and the timed refill still use the old paths, uncapped. No other place pays level-up Fuel (hub.gd's
  `Energy.gain` is a capture hook only).
- Capacity is the fixed `Energy.MAX` (60), so the cap is 90 everywhere. Fuel above 90 is never taken away (smoke
  checks 120 stays 120). Old saves: nothing to migrate.
- The measurements were read again from the builder's logs (`before.log`, `after.log` FUELAT lines): 85/180/215/250
  before, 85/90/90/80 after, as reported. One small correction: the pilot LEVELS were not the same all the way, only
  at the end (Lv.13 at stage 20 in both). Mid-run the capped replay was a level ahead (stage 10: Lv.10 vs Lv.9;
  stage 15: Lv.12 vs Lv.11), because the autopilot's fights differ a little from run to run. That does not change the
  picture: before, the bar climbs past 200; after, it holds 80-90.

**Touch areas: done as asked, one more fixed.**
- The audit was run again here (480x960): the same 14 as the builder found. 13 are on Home (hub.gd, for the home
  builder, listed above). The 14th, the Heroes Looks hanger (49x50), is now fixed: the hanger sits 3 units from the
  rail instead of 2 (gear.gd `_place_rail`), so its touch area is a full 50 x 50. The look is unchanged (one unit to
  the left). Audit of the Heroes page after: 0 small. **After the review: 13 small, all on Home.**
- TouchPad / TapButton: read through. A padded area never takes a point that lies on another pressable control,
  the nearer control wins in a gap, and a ScrollContainer still clips the area at its edge (Godot's hit test). Large
  surfaces (over 120 both ways: a map, a whole card) are not neighbours, so a small button inside a card answers a
  few units of the card around it. That was already so with TapButton's old 7 units; now it is at most 12.
- Nothing drawn was changed: no colours, no borders, no new text, Luna's art untouched. One gold action a screen is
  unchanged on every page looked at. Back buttons all still work (MODES OK plays every way into a fight and back).

**Device pass (my own save folder, 42 pictures in `captures_review/rv_fuelcap/`).** I looked at Heroes (800, 1100),
Base, Forge (top and scrolled), Forge in the Heroes tab (1100), Settings, Star Chart, Today's Mission, Store
Supplies, Research and Expedition (960): nothing overlaps, no text is cut, nothing new sits under the bottom bar.
The first-time guide boxes in the Forge, Base, Heroes and Research pictures come from the test save, not from this
change.

**Checks:** SMOKE OK (after the hanger fix). MODES OK: 78 of 78 (started just before the hanger fix; that fix only
moves a menu button one unit).

**Still open (not mine to change here):**
- DESIGN-BIBLE.md section 9 ("Device rules") and DESIGN-DECISIONS section 1 still say "touch targets of at least 44". The built
  standard is now 50 units (~48 dp on the S25 Ultra). A doc update for whoever keeps those files.
- Home's 13 (hub.gd) and `UIStates.icon_button` (ui_states.gd) as listed above.
- No real-phone finger test; sheets, drawers and the fight screen were not audited.
