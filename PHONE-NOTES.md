# Rudy's notes from playing on his phone (2026-12-02, dev408 + the first fixes)

The working list. Tick an item when it is built AND checked. Decisions he made are marked DECIDED.

## Batch A (in progress)
- [x] Evolutions: main card at its top level + partner once (DECIDED). Ready evolution sits in the middle of every pick.
- [x] Partner badge on a pick card (main card's picture, pink, gold dot per level still needed).
- [x] "Lambda capture was freed" error on the phone (pick card hold timer).
- [x] Bottom bar: needed 2-3 taps. Icon now answers at once; a tap during a change is kept, not dropped.
- [x] Load a fight's enemies before it starts (stage 7 start stutter). He asks: preload everything game-wide (menus done).
- [x] Stage-cleared reward icons: tap for a small bubble with the NAME only ("Crystals", "Coins", "Fire Essence"), no "what to buy".

## Menus and looks
- [x] Heroes page: the top tabs (Hero / Base / Drone) are big white bars: overhaul. (dark lit pill, cyan rim; one tab = no strip)
- [x] Rook looks different in the Heroes menu (grey, plain) and in the fight (charcoal with purple lines): one look.
- [~] Rook's face in the Heroes list is zoomed in too close. (a little wider; a Luna portrait for small circles would fix it for good)
- [x] Pop-ups (Base "Change", Drone info, ...): the blur behind them shows HOME (pixelated, cut lines) instead of the page
      you are on; closing one freezes a frame. Pop-ups must blur the page they sit on.
- [x] Menu button (top right of Home): a small drop-down from the button, not a sheet from the bottom; no Close button.
- [x] Shooting stars on the Home wallpaper are lines drawn in code: Luna brief for a real one. (Desktop "Luna to-do 2 Dec": shooting star + pointing hand)
- [x] Daily spin: overhaul. (bigger wheel, chasing bulbs, glowing rare wedges, pointer that ticks, hub with spins left, odds behind "i", no Close)
- [x] Quests > Career: rename "Repeat". (now "Endless")
- [x] Modes: five unlocked one after another while browsing. Space the unlocks out over the stages.

## Game rules and balance
- [ ] Base links -> THEMES (his idea): each building has a theme; 2 / 3 / 4 buildings of one theme on the base give
      growing bonuses (1 = info only). 8-10 themes. Balance after.
- [x] Daily quests: 8-10 a day, achievable (some a bit grindy is fine).
- [x] Hero contracts: keep, but shards slower (no maxing early; let players learn first).
- [x] Auto next stage: a tick box on the stage-complete screen (and the pause menu); with AUTO on, a 3-5 s countdown
      then the next stage starts, again after each win.
- [x] Batch B: wave countdown (next wave when cleared OR when a timer runs out; none on stages 1-2; a thin bar).
- [~] Batch C: ability lesson at the end of stage 1 (DONE, tested end to end) (a rush, slow motion, glowing button, pointing hand); supply crates
      (he wants to play it first before deciding shoot vs collect).
- [ ] Batch D: enemy "brains" per family; small bugs get a lit edge (hero size stays: DECIDED); a new Hive mini-boss.
      (done: a soft light behind the smallest enemies. Found: the dark specks in the stage 7 sky are scenery in the
      backdrop picture, not bugs. Not done: brains, Hive mini-boss.)

## DECISION NEEDED: the new evolution rule made stage 10+ much harder (measured 2026-12-02 night)
The stages were tuned for the OLD rule: an evolution every three hero cards, 4-6 per fight (the test player's first
one at pick 3, about 21 s in). With main card at its top + partner once, the test player gets 0.3-1 a fight.
Test player, expected kit, 4 fights each (wins):

| stage | old rule | new rule | new rule + wave timer | new + timer + 1/3 fewer bugs (CROWD 1.4) |
|---|---|---|---|---|
| 5 / 7 / 9 | 4 / 4 / 4 | 4 / 4 / 3 | 4 / 4 / 2 | - |
| 12 | - | 1 | 2 | 4 |
| 20 | 4 | 1-2 | 0 | 3 |
| 30 | 4 | 1-2 | 1 | 1 |
| 40 | 4 | 0-1 | 0 | 0 |

Half the health on every bug (CROWD_HP 0.4-0.5) did not fix it either. Late stages run on evolution power.
Options (all keep "main card full + partner once"):
1. Main cards top out sooner: every card that is the MAIN of an evolution stops at 3 levels (some go to 5 now),
   so an evolution is 4 targeted picks away.
2. More evolutions to aim for, and the first one sooner: e.g. the hero's own signature needs only his card at
   its top (no partner), so every fight starts its build early.
3. Plain cards get stronger per level, so less of the power sits in evolutions.
4. Lower the crowd from stage 10 (fewer bugs): fixes 10-20 only (see the table).
My pick: 1 + 2 together, then re-measure. Nothing of this is done; the build plays stages 1-9 fine.

### More measured the same night (expected kit, wave timer on, 4 fights a stage, wins at 12 / 20 / 30 / 40)
- Signature needs no partner: 2 / 0 / 0 / 0.  No partner needed at all: 2 / 0 / 0 / 0.
- Main card counts as full at level 3: 0 / 0 / 0 / 0.  At level 2: 3 / 0 / 1 / 0.
- Why: at stage 20 the fights are lost in the first 30-70 s (waves 3-6) after 4-7 picks. The old rule's free
  evolution at pick 3 (about 20 s in) carried those opening waves; the stages from 10 on are built around it.
  Loosening the evolution rule does not reach that early. What would: a gentler start to each stage from 10 on
  (fewer bugs in the first waves, the full crowd later), or an early power boost of another kind.
- Simulator switches for this: SIM_EVO_SOLO, SIM_SIG_SOLO, SIM_MAIN_TOP, SIM_CROWD, SIM_WAVE_T (balance_sim.gd).
- A gentler start (first wave 15% of the crowd instead of 40%, +6% a wave instead of +10%): 2 / 1 / 4 / 0, with
  much longer fights (stage 40 lasts 404 s, was 70-80 s). Part of the answer, not all of it.

## BUILT 2026-12-02 (Rudy: "your pick, then test"): gentler starts from stage 10 + quicker first picks
- From stage 10 the crowd builds slower (15% of it in wave 1, +6% a wave; was 40% / +10%) and the first 6 card
  picks of a fight cost 40% of their gem XP (battle.gd GENTLE_* and EARLY_*; simulator SIM_GENTLE_FROM=999 = off,
  SIM_EARLY_XP, SIM_EARLY_PICKS). Rudy's evolution rule is unchanged.
- Test player (SIM_PILOT=human, expected kit, wave timer on), wins of 4 at stages 10 / 20 / 30 / 40 / 50:
  before 0 / 0 / 1 / 0 / 2 (3 of 20); first picks at 60% XP 0 / 2 / 1 / 3 / 3 (9); at 40% XP 3 / 3 / 2 / 2 / 2 (12).
  The old rule (last week) was 2 / 3 / 4 / 4 at 10-40. Fights last longer (5-6 min), closer to the end.
- Also found: on Android the game ran on Godot's Vulkan "Mobile" renderer, not GL Compatibility (only the desktop
  renderer was set). Now set for mobile too (project.godot rendering_method.mobile), so the phone draws what the
  PC tests and does not compile Vulkan pipelines in the middle of play.
- Kept: 40% XP for the first 6 picks. Ordinary stages 15 / 25 / 35 / 45: 4 / 4 / 4 / 3 of 4 (8 picks: 4 / 4 / 3 / 2).
  The planet-boss stages (10, 20 .. 50) stay the hard ones, about half. Still owed: Rudy's own test run of the pace.

## Rudy's notes, 2 Dec afternoon (all built unless marked)
- [x] Stage 10 skipped to 11: Next stage ran twice (countdown + tap / double tap). One step only now; a fight never starts past stage_unlocked.
- [x] Daily quests broken by Today's Mission (both saved under "daily"): Mission now "mission", old record moved.
- [x] x1.5 speed tip ran off the screen: floating sentences clamp inside the field and stay 2.2 s.
- [x] Waves flow on: no gem pull and no WAVE banner between waves (WAVE 1 only); the next wave comes in 0.12 s after a clear; gems fly in once the stage is won, before the lift-off; no pick during the outro.
- [x] Two cards for every hero: Point Blank (close bugs +15% a level, hero Lv.4), Far Reach (far bugs +12% a level, Lv.7). Luna brief in "Luna to-do 2 Dec/3 two card pictures".
- [ ] Every power card 5 levels: none goes past 5 now (1, 2, 3 or 5). Advised against raising the 3s (evolutions need the main card full). Rudy to decide.
- [x] Stage-clear backdrop: a plain tint, no blur. Bar: the open icon sits above its name. Store pods: still, on a lit platform, a slow glow.
- [x] Bottom bar gone after the Forge: Back from the Forge / Lab / Campaign map and the Quests links now land on Home's tab (UIKit.to_tab, root meta hub_tab).
- [x] Unlock guides late: all new ones told in a row (not one per visit), after a stage offer too, and on opening the tab they belong to.
- [x] Sparks starts fresh at Lv.1 (Heroes.GIFT_LEVEL). A save that already has him keeps his level.
- [ ] Armour milestones in the Heroes menu: 5-star art shows there; the 2-star armour exists only as a portrait (no body frames painted). Needs a Luna brief if wanted.
