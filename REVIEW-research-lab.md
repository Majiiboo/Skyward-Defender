# Research Lab rebuilt (2026-11-30, branch worktree-agent-a36305f020913992d)

No rule or number of the lab changed: same eight projects, five levels, prices, times, rush price.
Only how it is shown and how you get to it.

## What changed for the player

**The page (research_page.gd, rewritten)**
- **The bench on top, and it stays put.** A ring with the project's picture in it.
  - Running: the ring fills, a big clock counts down once a second, "Base shield +3% → +6%" in one chip,
    a Rush button under it.
  - Done: the ring turns gold and glows slowly, a gold COLLECT button breathes.
  - Free: an empty broken ring. When the lab has a suggestion (the project you ran last, or the cheapest),
    the bench offers it itself: "Next up: Power Grid" and one gold **START POWER GRID** button. On a brand
    new lab (all eight cost the same) it only says "Pick a project below": the game does not pick for you.
- **What your lab gives now**: one strip with the eight bonuses as picture + number. Dim until you own a
  level, white once you do, gold when all five are in.
- **Three sub-tabs** instead of eight boxes at once: Defence (Shield Cells, Hull Alloy, Field Medicine),
  Attack (Ammunition, Optics, Drone Brains), Support (Power Grid, Salvage Crews). The page opens on the
  group of the running project, else of the suggested one. A red dot marks the tab that holds the
  suggested or the finished project when you are not on it.
- **Wide project cards**: big picture, name, five pips that fill (gold when maxed), the bonus as
  "+6% → +9%", the price (red when you cannot pay) and the time with a small clock, and one button:
  START, or a word that says why not (RUNNING, READY, Lab busy, MAX). Cards of other projects step back
  while the lab is busy.
- **Tap a card (not its button)**: a bottom sheet lists all five levels with what each gives, costs and
  takes; the ones you own are marked "Yours", the next one is framed. One line of flavour per project.
- **Motion**: cards arrive one after another when you open the page; the ring glides; starting a project
  sends its picture flying up into the ring; collecting pops the picture, counts the bonus up on the
  bench ("+4%" to "+6%"), pops the new pip on the card and counts the number up in the strip; coins and
  crystals count down. Nothing is rebuilt as a whole and the list never jumps. No per-frame work: a
  one-second timer only while a project runs. Battery saver drops the breathing, the glow and the flight.
- **Rush asks first**: the first tap turns the button into "Tap again: spend 21 crystals" for three
  seconds; the second tap spends. Before, one stray tap spent crystals. (My addition: say if you want it out.)
- Side margins 16 px, title "RESEARCH LAB", wallet as two pills.

**Easier to find**
- **Home button** (hub.gd, 4 lines at that button + 1 word in the dot rule): a ring round the button fills
  while a project runs (gold when done) and a tiny tag at its foot says LAB / "1h 00m" / DONE. The red dot
  now shows when a project is done OR the lab is free and you can afford something (before: whenever the
  lab was free, even with no coins or everything maxed).
- **Heroes > Base** (gear.gd, the old text button swapped for a tile): lab picture in the same small ring,
  "Research Lab", one line of state ("Shield Cells · 1h 00m left" / "Ammunition is done: collect it" /
  "The bench is free"), red dot, a chevron. Back from the lab returns to Heroes > Base when you came from there.
- **The goal line on Home** (goals.gd, one condition): "Research is done: collect it" and "The lab is
  free: start a project" both go straight to the page (checked in the code: hub `_on_goal` follows
  "scene"). FIXED: the "lab is free" goal showed even when you could not afford any project or all were
  finished; it now shows only when something can start.
- New small file research_badge.gd (ResearchBadge) holds the ring/tag/tile so hub.gd and gear.gd only
  call it.

**Kept**: the hint card ("research", seen in a capture), smoke `_check_research` (SMOKE OK), capture
hooks: `_dbg_tab|n`, `_dbg_info|id`, `_dbg_start|id`, `_dbg_collect`, `_dbg_rush`.
research.gd got display helpers only (GROUPS, LABEL, FLAVOUR, pct, gain_text, share, can_start_any,
wants, lab_pic).

## Held against the design bar
- Two-second test: the bench is the biggest thing and carries the page's one gold button in every state
  that has an action (START x / COLLECT). Card START buttons are dark.
- Less on screen: three cards at most, no helper paragraph (the first draft had the commander talking on
  the empty bench: taken out, the hint card already has her), zero bonuses show no number.
- Colour means something: gold = act now / maxed, cyan = running / owned, red = cannot pay.

## Seen in captures (captures_review/, 480x800 and 480x1040)
Before: sheet_before_800.png. After: sheet_a2.png (free, running, done, mixed levels with one maxed,
no coins, info sheet, collect moment, after a rush), sheet_a3.png (start with the picture in flight,
1040 tall, the Base tile), sheet_hub.png (Home button with ring and tag), sheet_a4.png (a project
finishing live while the page is open).

## Not checked
- Nothing on a phone. Sounds not heard (start "upgrade", collect "claim", rush "buy", refused "locked",
  a project finishing while you watch "level").
- The 9 px tag on the Home button may be too small on a real screen.
- Battery saver mode not captured (code paths only).
- The Home button with the DONE state and the red dot together was not captured (the save I used showed a
  stage offer first); the running state was.
- Back from the lab to Heroes > Base: by code, not driven.
- unlocks.gd still says "Heroes > Base > Research" and uses the Optics crosshair as the unlock picture, and
  its SHOW ME goes to the Base tab. Not my file: suggest text "On Home, the coil button", pic = the lab
  picture, and "scene" straight to research_page.tscn.

## Taste questions for Rudy
1. Group names: Defence / Attack / Support. Field Medicine sits in Defence, Drone Brains in Attack. OK?
2. The bench's gold START for the suggested project: handy, or do you want the bench to stay empty and
   only the cards to start things?
3. Rush "tap twice": keep?
4. The lab's picture is a borrowed copper coil (a crafting material). Fine until Luna paints one?
5. The project pictures are the small stat icons blown up (shield, bolt, heart...). They read, but
   Salvage Crews and Power Grid are both gold hexagons and look alike.

## Pictures Luna could paint (the game picks them up by name, no code change for the first)
- `icons/ic_lab.png`, 96x96 (paint at 256), plain black background: THE LAB's own symbol for the Home
  button and the Base tile. A round flask or a small science instrument with a cyan glow, sculpted like
  the other icons, readable at 34 px.
- Eight project pictures, 256x256 each, plain black background, same style as the building pictures
  (one object, lit from the top): `icons/lab_shield_cells.png` (a stack of glowing blue cells),
  `lab_hull_alloy.png` (a layered metal plate), `lab_ammunition.png` (three bright rounds),
  `lab_field_medic.png` (a med kit with a red cross), `lab_optics.png` (a sight lens),
  `lab_drone_ai.png` (a small chip with a drone eye), `lab_power_grid.png` (a battery with a bolt),
  `lab_salvage.png` (a crate of scrap with a coin). Needs one line of code each (the "icon" key in research.gd).
- Optional, `ui/lab_bench.png`, 912x440 (shown 456x220), dark: a workbench backdrop for the bench card
  with an EMPTY round socket 264 px wide centred at x 160, y 152 (the ring sits there) and the right 60%
  kept plain and dark for the words. Not wired yet.
