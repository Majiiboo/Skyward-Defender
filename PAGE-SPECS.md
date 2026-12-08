# PAGE SPECS: one section per page of Starhold: Chibi Heroes

**Index:** [DESIGN-BIBLE.md](DESIGN-BIBLE.md) · [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) ·
[TEAM-HANDOFF.md](TEAM-HANDOFF.md) · [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) · [ART-QUEUE.md](ART-QUEUE.md)

A living document (started 8 Dec 2026). One section per page, in the order of ChatGPT's design sprint. Each section
says what the page is for, what it shows from top to bottom, and how we check it. It does not repeat the long notes:
it summarises them and links to them.

**Four readers.** Rudy (decides), ChatGPT (design reviewer), Luna (artist), Claude (builds). Plain English. Code names
are in `backticks` for Claude only.

**Where the rest lives**

| File | Holds |
|---|---|
| [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) | The verdicts. A decision counts only once Rudy approved it AND it is written there. |
| [DESIGN-BIBLE.md](DESIGN-BIBLE.md) | The rules for every page: page grammar, the six states, colour, type, motion, art, device rules. |
| [ART-QUEUE.md](ART-QUEUE.md) | Luna's pictures, in order ("queue #N" below = its section 3 numbers). |
| [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) | Claude's build list, in order, with READY / WAITING / BLOCKED. |
| [SETTLED-2026-12-07.md](SETTLED-2026-12-07.md), [SETTLED-2026-12-05.md](SETTLED-2026-12-05.md) | The long arguments behind most page specs. |
| [GAME-DESIGN.md](GAME-DESIGN.md), [OUTSTANDING-CONCEPTS.md](OUTSTANDING-CONCEPTS.md) | The whole game as built in dev481; everything still open. |
| REVIEW-*.md | What each rebuild actually built, with pictures and what was NOT checked. Read before touching a page. |
| [PHONE-NOTES-2026-12-07.md](PHONE-NOTES-2026-12-07.md) | Rudy's own page-by-page notes on dev479 (the "problems" step for most pages). |

**Status words** (the same as in DESIGN-DECISIONS.md)

| Word | Means |
|---|---|
| APPROVED | Rudy said yes (where is named). May not be built yet. |
| PROPOSED | Waiting for Rudy. Includes ideas the team settled without his written yes. Do not build. |
| BUILT | In the game (dev481 or the build named). Built is not the same as approved. |
| LATER | Agreed direction, deliberately parked. |

**Spec status of a page** (the line under each heading)

| Spec status | Means |
|---|---|
| IN SESSION | A design session is running on it. Approved parts may be built; open parts wait. |
| BUILT TO THE GRAMMAR | Rebuilt in dev480/481 from SETTLED-2026-12-07.md, on the page grammar and the shared kit. Claude and Luna settled it from Rudy's notes; no written yes from Rudy is on record (DESIGN-DECISIONS.md, note on BUILT rows). Rudy confirms or changes it in the sessions. |
| NOT YET SPECCED | The page exists in the game, but no spec has been written for the sprint yet. |

**How a page goes through the sprint** (ChatGPT's method, team set-up of 8 Dec): review the existing design, name the
problems, propose, explore concepts, discuss, record the approved spec here. Nothing is redesigned for its own sake.
A mockup is an exploration, never an instruction to remove anything: anything a mockup leaves out keeps its place
until a DESIGN-DECISIONS.md row moves it. Claude builds only from APPROVED parts.

**The five design sessions** (APPROVED, Rudy 8 Dec, game-wide review): Home (running), Heroes, Combat, Base, Campaign.
The sprint's five phases (PROPOSED, ChatGPT's sprint plan; TEAM-HANDOFF.md section 6): 1 visual foundation
(DESIGN-BIBLE.md), 2 core pages, 3 game experience, 4 supporting systems, 5 final hand-off. Target: a consolidated
direction and build plan by midnight Wednesday 9 Dec (Toronto).

---

## Every page (read once; each section adds only what is its own)

The full rules are in DESIGN-BIBLE.md sections 2-9. In short, every page:
- has ONE star on a stage in the top half; everything else is secondary, never hidden (BUILT dev481);
- answers three questions in order: what am I looking at, how strong is it, what is next and what does it cost;
- has ONE info card of the same shape, ONE gold main action with its price and "have -> get", ONE currency in its
  wallet (the one it spends) (BUILT dev481, `ui_states.gd`);
- speaks the six states (done, in use, next, locked, final form, selected), never by colour alone (BUILT dev481);
- moves in three tiers: idle only on the star, taps under 0.25 s, skippable achievements (BUILT dev481);
- will take the interface palette and the decoration budget, then a calm pass with before/after pictures (PROPOSED,
  DESIGN-BIBLE.md section 3).

**Acceptance checks for every page** (BUILT as a routine; SETTLED-2026-12-07.md "GRAMMAR ADDENDUM")
1. The two-second test: a stranger can say what the page is for and what to tap (DESIGN-BAR.md rule 1).
2. Captures at 480x800, 480x960 and 480x1100: no text cut, nothing under the bottom bar, the gold action on screen.
3. Touch targets at least 44 units.
4. Battery saver and Android "Remove animations": every idle loop stops; the still picture is complete.
5. Back (button and phone gesture) leaves the way the page came in; drawers close first.
6. SMOKE OK (`tools/dev/smoke.gd`); MODES OK for anything that touches a fight.
7. Before/after pictures in the page's REVIEW file, and what was NOT checked, listed.
8. A real touch test on a real phone beside the captures before the page is signed off (not yet done for most pages).

**Overview**

| # | Page | Sprint phase | Spec status | Design session | Last built |
|---|---|---|---|---|---|
| 1 | Home | 2 | IN SESSION | Home (01, 8 Dec) | dev480-481 |
| 2 | Heroes and collection | 2 | BUILT TO THE GRAMMAR | Heroes | dev481 |
| 3 | Weapon | 2 | BUILT TO THE GRAMMAR | Heroes | dev481 |
| 4 | Loadout, Ability, Talents, Stats, Cards | 2 | NOT YET SPECCED | Heroes | earlier |
| 5 | Base | 2 | BUILT TO THE GRAMMAR | Base | dev481 |
| 6 | Research Lab | 2 | NOT YET SPECCED | Base | dev472 |
| 7 | Drone | 2 | BUILT TO THE GRAMMAR | Base (assumed) | dev481 |
| 8 | Forge | 2 | BUILT TO THE GRAMMAR | Base (assumed) | dev481 |
| 9 | Combat HUD and effects | 3 | NOT YET SPECCED | Combat | earlier |
| 10 | Power cards and evolution | 3 | NOT YET SPECCED | Combat | earlier |
| 11 | Victory, defeat, pause | 3 | NOT YET SPECCED | Combat | dev481 (win card) |
| 12 | Campaign and planets | 3 | BUILT TO THE GRAMMAR | Campaign | dev481 |
| 13 | Modes (and Ranks) | 3 | BUILT TO THE GRAMMAR | none named | dev480 |
| 14 | Expedition | 3 | BUILT TO THE GRAMMAR | none named | dev480 |
| 15 | Patrol | 4 | BUILT TO THE GRAMMAR | (Home card: Home) | dev480 |
| 16 | Store | 4 | BUILT TO THE GRAMMAR | none named | dev480 |
| 17 | Recruit (Beacon Platform) | 4 | NOT YET SPECCED | none named | dev479 |
| 18 | Quests | 4 | NOT YET SPECCED | none named | 30 Nov |
| 19 | Profile | 4 | NOT YET SPECCED | none named | earlier |
| 20 | Settings | 4 | NOT YET SPECCED | none named | earlier |
| 21 | New player experience | 4 | NOT YET SPECCED (rules APPROVED and BUILT) | none named | dev481 |

"Base (assumed)": the five sessions name Home, Heroes, Combat, Base, Campaign; Drone and Forge sit in the Heroes page's
Base / Drone / Forge tabs, so they most likely ride with the Base session. PROPOSED, for ChatGPT to confirm.

**What the reviewer flagged on dev481** (his verdict: keep the architecture; dev481 is the STRUCTURAL baseline, not the
visual one; SETTLED-2026-12-07.md "THIRD OUTSIDE REVIEW"). Page by page, as relayed for this sprint on 8 Dec (not yet
written in a repo file of its own): Home signals; Weapon sockets and progression clarity; Base identity; Drone socket
meaning; Forge too functional; Store hierarchy; Ranks wait for their insignia. Each appears in its page's open points.

---

# PHASE 2: CORE PAGES

## 1. Home

**Spec status: IN SESSION.** Home Design Session 01 (ChatGPT + Rudy, 8 Dec; Claude and Luna reviewed it). The verdicts
are in DESIGN-DECISIONS.md section 3. **Next step:** a high-fidelity Home mockup, then this entry is finalised for
Claude and an ART-QUEUE.md entry is written for Luna.

**Purpose.** Arriving at your own command station overlooking an alien world: the next battle first, operations second.
Not a dashboard of chores. (APPROVED, Session 01)

**The star.** The planet (the world), with the next battle as the primary action.

### 1.1 Approved in Session 01 (Rudy, 8 Dec)

| What | Status |
|---|---|
| Home is a HYBRID: campaign first, operations second. | APPROVED |
| A LARGE, PARTLY VISIBLE PLANET at the top: Luna's existing planet art, changing with progress, no heavy frames. | APPROVED |
| Patrol and Supply Pod as two SIDE-BY-SIDE cards of the same design. Their art gives each its identity; neither competes with Fight. | APPROVED |
| AT MOST THREE prominent shortcuts. | APPROVED (also in the game-wide review: "right rail max 3") |
| Atmosphere: cinematic artwork + a matte interface. | APPROVED |
| KEEP the animated battle wallpaper (the equipped hero flying and shooting at the current stage's enemies), with more room for it, calmer than real combat: no damage numbers, no screen shake, no flashes, no big particles. Off under Battery saver / reduced motion. | APPROVED |
| The bottom bar as agreed: only the open tab's name, no big circle, no glow. | APPROVED; BUILT dev480 (commit cc129a6) |

**ChatGPT's principles for Home** (APPROVED with the session; DESIGN-DECISIONS.md section 3)
- The planet is the visual star.
- The next battle is the primary action.
- Meaningful progression is visible.
- Patrol, quests and rewards are reachable but not dominant.
- Notifications only when meaningful.
- The interface frames the art.

### 1.2 Layout, top to bottom (APPROVED, Session 01)

| Zone | What it holds | Today in dev481 (BUILT) |
|---|---|---|
| 01 WORLD | The large, partly visible planet. | A quarter disc, top centre, about half brightness, rim haze, cut from Luna's Expedition planet paintings (`skies/crown_home_<planet>.webp`; REVIEW-homelook.md). |
| 02 TOP BAR | Profile, pilot level, coins, crystals, Fuel. Same positions every visit; NO box round each currency. | Profile avatar with XP ring, level badge and rank badge; coins, crystals, Fuel; the menu (What's New, Field Guide, Settings). Coins open Store > Supplies coin packs; crystals open the Crystals tab; Fuel opens the Fuel sheet (REVIEW-homeinfo.md). |
| 03 MISSION CARD | ONE card: the stage, enemy portraits, threat, element advantage, the next significant unlock, the Map button. | Loose rows top left: stage line, stage name, "Next" line ("New building: Radar · beat this stage"), Map chip (gold dot when a chest, note or bounty waits), "Strong here" chip, Enemies (sheet on tap), Standard / Elite, stage arrows, the day's twist chips, the goal line. |
| 04 OPERATIONS | Patrol + Supply Pod, two side-by-side cards of one design. | Patrol drone and the pod as props on the right rail (Pods, Patrol, Gifts; Season and Lab join later: up to five buttons). |
| 05 FIGHT | ONE gold FIGHT showing its Fuel cost, always in the same place. | The PLAY "Reactor" (`play_reactor.gd`: turning ring, disc, Fuel cost badge). |
| 06 BOTTOM BAR | Store, Heroes, Battle (Home), Modes, Quests. Only the open tab's name. | BUILT dev480. |

### 1.3 Dynamic states (APPROVED, Session 01)

| State | What changes |
|---|---|
| Normal | The layout above. |
| Boss | The stage is a boss stage: Home must feel significant. How (light, the mission card, the planet) is for the mockup. |
| Event | ONLY the slim banner under the top bar (name, time left as a duration, token count); the big art lives on the event's Modes card and page (SETTLED-2026-12-07.md "LIVE EVENTS"). The live-events framework itself is LATER. |
| New player | Systems not yet unlocked are HIDDEN, not shown locked; Home grows richer as you play (one new Home thing per stage: APPROVED 7 Dec, BUILT dev481). |

### 1.4 Experiment to test (PROPOSED, Session 01)
- A compact ENEMY STRIP (tap for details) instead of four big enemy portraits. Judge it in the mockup: does it give the
  planet and the wallpaper their room while the threat still reads?

### 1.5 Proposed by Claude + Luna (waiting for Rudy and ChatGPT)

| Proposal | Status |
|---|---|
| The three shortcuts = **Recruit Beacon, Research Lab, Gifts**: each is a loop that changes while you are away. Quests is already in the bottom bar; **Season** moves one tap deeper, into Store > Supplies > This month (where the Season Pass banner already sits, BUILT dev480). | PROPOSED |
| ONE token set, the Session set (background #090F19 ... gold #E4BD65; state colours pending). It supersedes the reviewer's earlier palette. Values and uses: DESIGN-BIBLE.md section 3. | PROPOSED |
| Luna's line for the bible, verbatim: "The world may move; the interface stays still." | PROPOSED |
| Home art: nothing new required. A Patrol card painting and a horizon haze band per planet ONLY if the mockup asks for them. | PROPOSED |

### 1.6 Components
- Top bar: avatar (XP ring, level, rank badge), three currency readouts without boxes, the menu.
- Mission card (one card, kit info-card family): stage, enemies (portraits or the strip), threat tags, element
  advantage ("Strong here" chip only: weak was removed, BUILT dev480), next significant unlock with its picture, Map.
- Two operations cards of one design (Patrol, Supply Pod): their art is the identity, dark second-rank, never gold.
- Up to three shortcuts.
- One gold FIGHT with the Fuel cost.
- The battle wallpaper behind (`afk_wallpaper.gd`), the planet above it.

### 1.7 Rules for this page
- Home law: Home shows what the player can do NEXT, not everything he could do (DESIGN-BIBLE.md section 2).
- One gold thing on Home: FIGHT. Patrol, Pod and shortcuts never wear gold.
- One signal per thing, in one place; no dots before stage 2; dots for arrivals, not availability; ONE unlock moment
  per visit, never chained (APPROVED and BUILT, first-hour fixes (a) and (b)).
- Enemies are always brighter than the planet (SETTLED-2026-12-07.md, Home); the planet is always the current stage's.
- The wallpaper is calmer than a fight: no damage numbers, shake, flashes or big particles.
- FIGHT never moves between states (normal, boss, event, new player).

### 1.8 Where every dev481 Home item goes (nothing is dropped without a DESIGN-DECISIONS.md row)

| dev481 item | Session answer |
|---|---|
| Patrol, Pod | Zone 04 cards (APPROVED). |
| Gifts, Recruit Beacon, Research Lab | The three shortcuts (PROPOSED). Today the beacon is a prop bottom left beside PLAY and glows while beacons wait (BUILT dev480). |
| Season | Store > Supplies > This month (PROPOSED). |
| Map chip, Enemies, "Strong here", Next unlock | Inside the mission card (APPROVED). |
| Standard / Elite switch, stage arrows, the day's twist chips, the goal line | Not placed by the session yet: OPEN. |
| Menu (What's New, Field Guide, Settings) | Not placed by the session yet: OPEN (probably stays in zone 02). |
| The gold Ascend arrow on the Heroes tab (REVIEW-home-tidy.md) | Bottom bar, unchanged. |
| The Home pod sheet with five buttons (KNOWN OPEN, CLAUDE.md) | Follows the Supply Pod card: OPEN. |
| The one-per-visit unlock moment, the hint cards | Unchanged (APPROVED and BUILT). |

### 1.9 Open points (for the mockup and Rudy)
1. **Planet brightness.** 7 Dec said a quarter disc at half brightness; Session 01 says a LARGE planet that is the
   visual star. Session 01 wins as the newer approval; the brightness is settled in the mockup (DESIGN-DECISIONS.md,
   open conflicts). Scrap's painting is nearly black at the top today (OUTSTANDING-CONCEPTS.md E15): a haze band may be
   needed there.
2. **Room for the wallpaper** with a mission card, two operations cards, three shortcuts and FIGHT all on one screen,
   including a 480x800 phone.
3. **Which three shortcuts** (the Claude + Luna proposal above) and where they sit.
4. **The word on the gold button:** the session says FIGHT, the game says PLAY.
5. **Boss state:** what makes it feel significant without a new gold thing or new text.
6. **Enemy strip vs portraits** (the experiment).
7. **Panels:** matte and flat (Session 01, 8 Dec art rules) vs "no plain surfaces" (DESIGN-BAR.md rule 7). Phase 1 of
   the sprint restates rule 7 (DESIGN-BIBLE.md section 11).
8. The reviewer's flag on **Home signals**: re-check after the calm pass ("a dot never survives its own visit", one NEW
   chip per screen, both PROPOSED).
9. A daily "Collect All" line on Home (Collect All APPROVED as a direction in the game-wide review, not built; whether
   it lives on Home is OPEN; Rudy removed the Welcome back pop-up on 5 Dec, so not a pop-up).

### 1.10 Art it needs
- None new (PROPOSED). Uses Luna's Expedition planet bodies (Hive = Exp 7, Scrap = 5, Magma = 2, Crystal = 4,
  Plasma = 10, Sentinel = 12), her pod, her Patrol drone, her beacon.
- Only if the mockup asks: a Patrol card painting; a horizon haze band per planet.
- Waiting in Luna's queue anyway: Rook's real portrait (the default avatar crops his head; OUTSTANDING-CONCEPTS.md A10).

### 1.11 Acceptance checks (Home)
1. Two-second test: a stranger points at FIGHT first.
2. FIGHT is in the same place in all four states and at 800 / 960 / 1100.
3. At most three shortcuts at any stage of the game; Patrol and Pod cards share one design and carry no gold.
4. Currencies in fixed positions, no box round each.
5. The planet is the largest art on screen; the wallpaper's enemies are brighter than it.
6. The wallpaper shows no damage numbers, shake, flashes or big particles; it is still under Battery saver or
   Reduce motion (two independent settings: comfort and performance).
7. A fresh save at stage 1 shows only the first-fight goal and FIGHT (BUILT: "Win your first fight" + PLAY).
8. No dot before stage 2; one unlock moment per visit.
9. Every dev481 Home item in 1.8 is reachable or has a DESIGN-DECISIONS.md row that moved it.
10. The fresh-eyes test (FRESH-EYES-TEST.md): the new player starts a fight without help.

### 1.12 Home V4 written specification (ChatGPT, 8 Dec) — APPROVED by Rudy 8 Dec (DESIGN-DECISIONS row 10)
ChatGPT wrote this in place of another high-fidelity mockup; Claude builds it from Luna's existing art (Rudy
approved it 8 Dec). The written rules win over the exact drawing coordinates.

| Region | Specification |
|---|---|
| Outer margins | 16 units |
| Standard spacing | 12 units |
| Structural border | 1 unit |
| Card corner radius | 10-12 units |
| Resource bar (top) | about 76 units |
| Animated world | flexible height (takes the spare space) |
| Shortcut targets | at least 50 units |
| Mission card | content-driven height |
| Operations cards (Patrol, Supply Pod) | equal width and height, side by side |
| FIGHT | 64 units preferred |
| Bottom bar | the existing 120 units |

The dimensions are starting targets; content, device scaling and accessibility come first.

How it behaves:
- Tall screens: extra space goes to the animated world, not bigger panels or gaps.
- Short screens: cut decorative space first, then compact the mission information; never shrink text or touch
  targets below the rules. If it still does not fit, the middle scrolls while FIGHT and the bottom bar stay.
- New players: unavailable controls are hidden and the world takes the freed space.
- Boss stages: the existing boss art and encounter information, not a different Home layout.
- Live events: the slim event strip stays; the layout accounts for its height.
- The wallpaper must never be squeezed so small it loses its purpose.
- The Patrol and Supply Pod cards are small windows onto their activities, using the drone and pod art
  prominently, not generic rectangular buttons.
- The mission card answers four things: where am I going, what am I facing, what matters for this fight, and what
  am I working toward.
- Keep all existing functionality: a control missing from the drawing is not permission to remove it.

Review captures ChatGPT wants once it is built: 480x800, 480x960, 480x1100; a fresh save at stage 1; a boss
stage; a fully unlocked Home; Reduce motion on; compact enemy strip (A) and today's portraits (B); a short recording
of the wallpaper. The Patrol card painting and the horizon haze wait until this build has been seen.

---

## 2. Heroes and collection

**Spec status: BUILT TO THE GRAMMAR** (dev481; SETTLED-2026-12-07.md "HEROES PAGE" and "HEROES PAGE, CHANGE";
REVIEW-heroes.md, REVIEW-column.md, REVIEW-kit.md). Rudy's notes behind it: PHONE-NOTES-2026-12-07.md section 3.
Design session: Heroes (second of five).

**Purpose.** See your hero, how strong he is, and level him up; switch heroes with one thumb.
**The star.** The hero, about 290 px tall on Luna's platform, with idle life in code (breath, element effect).

**Layout, top to bottom (BUILT)**
1. Top bar: Back, HEROES, coins only. Tabs Hero | Base | Drone | Forge.
2. Stage (~45%): name, element chip and stars above the hero; Looks hanger in the stage's top corner.
   Left: a column (~76 wide) of OWNED heroes (Lv on each, gold quest mark when a step is ready), ending with
   "All heroes". Right: one compact rail (~60 wide): Weapon, Loadout, Ability, a gap, Talents, Stats, Cards.
3. Info card: rarity as the card's border; "Lv.N" + bar with gold milestone ticks every 5 levels; ATTACK, HEALTH,
   DEFENCE tiles; one "Next:" line; one gold LEVEL UP that levels at once (hold to keep going), with an energy burst.

**States (BUILT).** SELECTED (cool lit frame + lift) vs IN USE (warm gold fill + gold tick) on faces. A hero you do
not own: silhouette, no rail, one line, shard bar, Recruit / Unlock. At the cap: ASCEND (old sheet). Short of coins or
parts: the button opens the LEVEL UP sheet showing what is missing.

**All heroes drawer (BUILT).** "7 of 18 heroes", filters (Element, Rarity, Owned, Locked), four a row, locked heroes as
silhouettes with one requirement line; a tap is a peek on the stage.

**Rules.** Never shrink the hero to keep the rails; make the rails more compact (big outside review, PROPOSED team
rule; BUILT). Hero Chips live in Loadout.

**Open points**
1. A tap in the column puts the hero on duty (not just "look at"): kept as built; splitting them is bigger work
   (REVIEW-column.md, decision 2). For the session.
2. The floating weapon needs split poses from Luna (body + weapon): PROPOSED (SETTLED-2026-12-07.md, ideas 6).
3. The hero is ~240 px on a 480x800 phone (REVIEW-column.md, decision 1).
4. Calm pass and palette (PROPOSED).

**Art.** Hero platform (1-2 pieces, Luna queue #7); `icons/rail_all_heroes.png` slot; split poses (PROPOSED, Rook
and Sparks first; ART-QUEUE.md #12); Rook's portrait (queue #3).

**Acceptance checks.** The every-page list, plus: the hero is at least ~290 px from 480x960 up; LEVEL UP never under
the bottom bar at 800; SELECTED and IN USE never look alike; a peeked hero never shows another hero's weapon or stats.

---

## 3. Weapon

**Spec status: BUILT TO THE GRAMMAR** (dev481; SETTLED-2026-12-07.md "WEAPON PAGE"; REVIEW-weapon.md, REVIEW-kit.md).
Design session: Heroes.

**Purpose.** Show the hero's one weapon, what it becomes, and upgrade it.
**The star.** The weapon, hovering on a fixed stage with its shot's name as the caption.

**Layout (BUILT).** Three bands, one subject each:
1. STAGE (~40%, fixed): the weapon (3 px float, a light band every 5-6 s), caption "Laser bolts ›" (opens how it
   fires), Preview top left, Mastery icon "0/5" top right.
2. SOCKETS: three hex chip slots + the round "Any chip" slot, one quiet row.
3. TRACK: Lv.5, 10, 15, 20, 25, 30 and the Specialty as the gold end node; chip steps (10, 20, 30) as bigger hexes.
   One panel under the track for the tapped dot (FIT, Preview). Then ATK, "Strong here", price, one gold UPGRADE.

**States (BUILT).** Track dots in the kit's language; "3 Lv. to go" / "Ascend first"; the Specialty dark until earned,
then full colour with a one-time SPECIALTY UNLOCKED moment. Preview of any locked step, including the final form.

**Rules.** One weapon per hero; Specialty at Legendary (APPROVED). Weapon looks travel with hero looks, never sold apart
(PROPOSED). Arc's Specialty renamed "Storm Pylon" (BUILT).

**Open points**
1. The reviewer's flag: **socket and progression clarity** (what the sockets are for, how they relate to the track).
2. Lv.15 crowd-control step for single-target guns (APPROVED as a prototype for the 45-60 wall; not built).

**Art.** Weapon final forms `gear/wpn_side_<hero>_final.png` (queue #8: 12 launch heroes, then 6); Specialty icons
for Ember, Cinder, Tusk, Prism, Arc, Solstice, Berg (`fx/special/icon_<hero>.png`; code star stands in).

**Acceptance checks.** The every-page list, plus: the stage never scrolls away; on 480x800 the track scrolls and
UPGRADE stays put; no two Specialties share a name.

---

## 4. Loadout, Ability, Talents, Stats, Cards (the rail pages)

**Spec status: NOT YET SPECCED.** They exist and are reached from the Heroes rail. Design session: Heroes.

| Page | What exists (BUILT) | Known open points |
|---|---|---|
| Loadout | The Hero Chips drawer, titled "Loadout"; the three kits on top from stage 13; "1/2" on the button while a slot is empty (REVIEW-heroes.md). | Keep the button before stage 13 or hide it? (OUTSTANDING-CONCEPTS.md B23) |
| Ability | The Ability sheet; a red dot when an upgrade can be paid. | Not reviewed under the grammar. |
| Talents | The Star Chart (`star_chart.gd`); rail opens at stage 12; its dot only when a star can be charted (first-hour fix (h)). | Not reviewed under the grammar. |
| Stats | The Stats sheet (the depth kept one tap away; tiles on the info card open it). | Must show the same totals as the fight, Ranks' +6% included (big outside review). |
| Cards | The card book (`hero_cards.gd`): sub-tabs by kind, levels 1-5, evolution recipes A + B = C. | See page 10. |

**Purpose (all five).** One tap deeper than the info card: the depth behind "how strong is he".
**Art.** Rail icons exist as slots (`rail_*`); nothing new requested.
**Acceptance checks.** The every-page list; each answers the three questions; each has one sentence a newcomer could
repeat (APPROVED: ten power paths, one sentence each, game-wide review).

---

## 5. Base

**Spec status: BUILT TO THE GRAMMAR** (dev481; SETTLED-2026-12-07.md "BASE TAB"; REVIEW-base.md, REVIEW-kit.md).
Rudy's notes: PHONE-NOTES-2026-12-07.md section 4. Design session: Base (fourth of five).

**Purpose.** Tune the four buildings of the base before the fight and watch them grow.
**The star.** The deck (core + four pods), drawn 1.3x on this page (~262 px tall) over a light pool; the picked pod
lifts and glows in its own colour, the other three dim but never disappear.

**Layout (BUILT).** The deck; then a four-row card: picture at its tier + name + Lv bar (Lv.5 and Lv.10 marks) with
swap and "i" squares; ONE big line ("Shield +32% -> +41%"); a Next strip naming the evolution ("Next: Lv.10 Nanoforge",
"1 level to go"; gold frame + MAX at Lv.10); one gold LEVEL UP. Sets and pulse shapes live in Details.

**States (BUILT).** Three visual tiers per building (I Lv.1-4, II Lv.5-9, III Lv.10), loaded when Luna's files exist.
Tier-up plays OLD -> NEW. Picked building in a picker = SELECTED (cool); a building on a pod wears a gold pod-number pill.

**Rules.** The base is a loadout, cards are for the hero (APPROVED). The BASE is an identity pillar: give it weight
(APPROVED, game-wide review). Lv.5 tier-up = a small animation; full screen only at Lv.10 (APPROVED 8 Dec; the build
plays Lv.5 full screen today, so this is a change to make).

**Open points**
1. The reviewer's flag: **Base identity** (the nine buildings still share one look per building at every level).
2. The light pool is subtle on the lava planet (REVIEW-base.md).

**Art.** Nine building identities + tier overlays (queue #6; `base/bld_<id>_t2.png`, `_t3.png`; cutter
`tools/cut_base2.gd`).

**Acceptance checks.** The every-page list, plus: pods stay on 440 / 456 / 480 px pages and never overlap; the fight's
base is unchanged at size 1.0; each building readable at 50 px once its art is in.

---

## 6. Research Lab

**Spec status: NOT YET SPECCED.** BUILT as a tree in dev472 (RESEARCH-TREE-PLAN.md, APPROVED 4 Dec; REVIEW-rtree.md):
three branches, levels inside nodes, waits 1 / 3 / 5 min up to 48 h, one bench, no auto-continue, crystals rush.
Design session: Base.

**Purpose.** "Research improves the base's tools" (the game-wide review's one sentence).
**The star.** The tree (pan and zoom, `pan_zoom.gd`) and the bench.
**Open points**
1. Not yet on the shared state language (PROPOSED: REVIEW-kit.md "Not done"; OUTSTANDING-CONCEPTS.md A4).
2. Dots only when a research finishes, never because the bench is free (APPROVED and BUILT, first-hour fix (a)).
3. Proposed as one of Home's three shortcuts (PROPOSED, Session 01 review).
**Art.** `art_src/research` is a style reference only.
**Acceptance checks.** The every-page list, plus the state language on every node.

---

## 7. Drone

**Spec status: BUILT TO THE GRAMMAR** (dev481; SETTLED-2026-12-07.md "DRONE TAB"; REVIEW-drone.md, REVIEW-kit.md).

**Purpose.** Build your combat companion from three parts and level it.
**The star.** The drone (~230 px) on a hover pad, showing its real job on faint practice rings (never enemy sprites);
the wingman circles beside it.

**Layout (BUILT).** One screen, no scroll. Stage; a socket row CHASSIS / WEAPON / WINGMAN ("Support" renamed);
a tap raises a drawer of that slot's parts with a live preview and green/red numbers, gold USE. Card: stars, "Lv.N",
the Pulse wait cut once the Core Pulse is open, a level track to Lv.20, ATTACK / FIRE RATE / RANGE tiles, one gold
button where the hero's LEVEL UP sits. A role name from body + weapon ("ARTILLERY", "GUARDIAN"), display only.

**Rules.** The preview shows the COMBINATION (chassis + weapon + wingman), not three separate stats (big outside
review; PROPOSED team rule, check the build).

**Open points**
1. The reviewer's flag: **socket meaning** (what each socket does is not obvious).
2. Role names, and whether the button sits at the very bottom or under the drone (OUTSTANDING-CONCEPTS.md B29).

**Art.** Optional slots: a drone hover pad, a hologram practice target, glow layers (OUTSTANDING-CONCEPTS.md D).

**Acceptance checks.** The every-page list, plus: the drawer never covers the drone; its parts scroll so USE stays on
a 480x800 screen (BUILT fix, REVIEW-kit.md).

---

## 8. Forge

**Spec status: BUILT TO THE GRAMMAR** (dev481; SETTLED-2026-12-07.md "FORGE"; REVIEW-forge.md, REVIEW-kit.md).

**Purpose.** "Three parts make one better part": show what you can make NOW and make it.
**The star.** The machine as a short wide stage that answers the selection (ingredients hop into the sockets, the
product ghosts in the chamber).

**Layout (BUILT).** "What you need" (two rows at most, red when short); the stage (at most 200 px); READY NOW with a
count badge (picture recipes, "Make up to 4", own button); REFINE (teal ladder Alloy -> Cells -> Cores, reserve rule
kept); CRAFT (amber, four groups, what is missing in red); one gold CRAFT at the bottom.

**Rules.** "Load" prepares, "Make" spends (APPROVED, game-wide review). Ready Now is an ACTION list, sorted available,
nearly available, locked (big outside review; PROPOSED team rule).

**Open points**
1. The reviewer's flag: **too functional** (it reads as a tool, not a moment).
2. Alloy and Cells pile up with nothing to spend them on (CLAUDE.md KNOWN OPEN 5).

**Art.** The wide 3:1 forge `forge/forge_wide.png` (~1200 x 400; queue #9). Until then a crop of her current machine.

**Acceptance checks.** The every-page list, plus: a craft never spends on a single tap of "Load".

---

# PHASE 3: GAME EXPERIENCE

## 9. Combat HUD and effects

**Spec status: NOT YET SPECCED.** Design session: Combat (third of five). Roadmap step 3, combat quality.

**Purpose.** Let the player read danger first and his hero second, at a glance, on a busy screen.
**The star.** The hero and the threats around him.

**Rules already set**

| Rule | Status |
|---|---|
| Visual priority, top first: enemy danger and warnings; the hero; base health and incoming threats; enemies and friendly attacks; rewards and damage numbers; decoration. Friendly effects never hide a warning. | APPROVED, Rudy 8 Dec (game-wide review) |
| No new text on the fight screen; warnings are shapes, lines, glows and sounds. | APPROVED (standing rule, CLAUDE.md) |
| Difficulty by more enemies on screen, not bigger hits. | APPROVED (standing rule) |
| Test the hero +12% bigger on screen, same hit area (Arc first; per-hero scale for Berg / Tusk). | APPROVED as a test |
| Announcements take turns through one queue (`_announce`). | BUILT (REVIEW-fight-top.md) |

**Open points.** Text that predates the rule still shows (NEW ENEMY card, a hazard's first warning, WEAK POINT, the
day's twist lines; GAME-DESIGN.md 3.1). Enemy shots sometimes fire from off screen (OUTSTANDING-CONCEPTS.md E16).
Frame rate with 36-50 bugs never measured on a phone. A combat pack of captures for the reviewer is BUILT
(`captures_review/package/3_combat`, local only, not on GitHub; IMPLEMENTATION-QUEUE.md 2.12).
**Art.** Enemy-variety families for Magma, Crystal, Plasma, Sentinel (APPROVED 4 Dec, waits for Rudy's play notes).
**Acceptance checks.** To be written in the Combat session; at least: every warning visible under the heaviest
friendly effects; captures per planet family, a boss, a card pick, the end card.

---

## 10. Power cards and evolution

**Spec status: NOT YET SPECCED.** Design session: Combat.

**Purpose.** Grow the hero inside a fight: pick one of three cards at each fight level; evolve a main card + partner.
**What exists (BUILT).** A pick of three in Luna's painted frames; one free re-roll, more for crystals or an ad; about
55 cards in kinds; five levels per growing card; evolution ready at main card Lv.3 + partner once (APPROVED 2 Dec);
nine shared evolutions and one signature evolution per hero; no evolution banner on screen (APPROVED, Rudy removed it).
**Open points.** The custom card deck is deferred (LATER, game-wide review). The card book's look (page 4).
**Acceptance checks.** To be written in the Combat session.

---

## 11. Victory, defeat, pause

**Spec status: NOT YET SPECCED.** Design session: Combat.

| Screen | What exists | Status |
|---|---|---|
| Win card | Stars pop in; coins and pilot XP; all parts folded into ONE pod picture with a count (tap for the list); one headline (new hero, boss trophy, planet cleared); gold "Next stage". Fits a short phone (REVIEW-fight-screens.md). | APPROVED and BUILT (first-hour fix (f)) |
| Loss card | Names the one thing that helps most ("Build on the base", "Level up Rook"). | APPROVED and BUILT (fix (d)) |
| Pause | Leave; Horde / Boss Rush ask "END THE RUN? You keep what you earned."; leaving an Expedition fight costs a life. | BUILT; the Expedition life rule waits for Rudy (DESIGN-DECISIONS.md open conflicts) |
| Reward moments | Three sizes: small, medium, big (REVIEW-reward-moments.md). | BUILT |
| Planet cleared | A moment on the Campaign map; Elite gets a shorter one. | BUILT; Elite moment APPROVED 8 Dec, not built |

**Acceptance checks.** Buttons always on screen at 800; a tap skips every achievement moment.

---

## 12. Campaign and planet progression

**Spec status: BUILT TO THE GRAMMAR** (dev481; SETTLED-2026-12-07.md "CAMPAIGN AS PLANETS", Rudy's idea; REVIEW-planets.md).
Design session: Campaign (fifth of five).

**Purpose.** See where you are in the galaxy, pick a stage, and feel a planet being cleared.
**The star.** The current planet, big in the upper half (Luna's Expedition body, clouds turning).

**Layout (BUILT).** Previous planet small top left, next top right (tap or swipe glides); ten stage stops on an arc
round the rim (1-5 up the left, 6-10 up the right; mini-boss and boss on the two high stops, never across the planet's
face); commander faces at stages 1, 5, 10; under the planet: PLANET n, name, tag (Heat chip once finished); at the
foot the planet's stars as a bar with three star chests. Standard | Elite tabs on top.

**States (BUILT).** Stops: done (tick, stars), next (the ONE pulse, gold PLAY), locked (padlock), set for Home
(cool selected ring), bounty medal. Planets by tint: future = dim and desaturated; current = full colour; cleared =
warm glow ring; Elite = purple-night wash. A locked planet sells itself ("Clear the Caldera Queen to land here").

**Rules.** The Campaign never scales to the player (APPROVED 5 Dec). It opens on the current planet: no extra tap
(Home law). Launch with 60 excellent stages (APPROVED 8 Dec).

**Open points**
1. Star chests sit on a bar at the foot, not on the route (OUTSTANDING-CONCEPTS.md B26).
2. Bounty medals lose their constant glow (game-wide review recommendation, APPROVED; not built yet:
   IMPLEMENTATION-QUEUE.md 5.06).
3. A faint painted atmosphere rim per planet, only if the glide needs it (LATER).

**Art.** None required (tints over existing bodies). Optional atmosphere rims.
**Acceptance checks.** The every-page list, plus: only one thing pulses on the page; the planet-cleared moment plays
once per planet and never on an old save's old planet.

---

## 13. Modes (and Ranks)

**Spec status: BUILT TO THE GRAMMAR** (dev480; SETTLED-2026-12-07.md "Modes" 1-6; REVIEW-modes.md). No design
session is named for it yet.

**Purpose.** Pick a way to play other than the next stage.
**The star.** The Campaign banner on top (Luna's painting, "Stage 45 · Eye of Ion", "Star chest ready").

**Layout (BUILT).** The banner (the ONLY card with a progress line); a 2-column grid of Luna's still tiles in FIXED
unlock order (Today's Mission 7, Element Trials 12, Expedition 15, Horde 20, Ranks 25, Weekly Event 30, Boss Rush 35,
Elite 40), gold NEW after the name, at most one short line. Every mode opens its OWN page (`mode_page.gd`): painted
header, name, one line, the prize as ONE picture, one gold PLAY pinned at the bottom. Back returns to Modes.

**Ranks (BUILT dev480).** Its own page: ten insignia as a vertical climb (won lit, next big), one CHALLENGE; the +6%
attack / +6% base per rank printed under every insignia, the same totals on every screen (a team rule, S7 "Modes" 4
and the big outside review, not a written yes from Rudy; Ranks gated by stage).

**Rules.** Every new mode introduces itself in ONE sentence with its purpose and reward (APPROVED, game-wide review).
Rewards everywhere as ONE picture with a count, tap for the list (BUILT).

**Open points**
1. The reviewer's flag: **Ranks wait for their insignia** (one gold chevron stands in for all ten).
2. Ranks climb not yet on the state language (PROPOSED).
3. The Modes page is empty before stage 7, and tiles name the day's twist rather than what the mode is for
   (OUTSTANDING-CONCEPTS.md E13).

**Art.** Ten rank insignia `icons/rank_<id>.png` (queue #2). Campaign banner and mode tiles DELIVERED.
**Acceptance checks.** The every-page list, plus: no tile moves; one NEW at most per screen once the calm pass lands.

---

## 14. Expedition

**Spec status: BUILT TO THE GRAMMAR** (dev480; SETTLED-2026-12-07.md "Modes" 8; REVIEW-exped.md; landed maps
REVIEW-landed-any-expedition.md).

**Purpose.** "Fights in a row for a big prize; your cards and lives carry over."
**The star.** One big Expedition planet (Luna's 12 paintings: body still, clouds turning, the extra moving).

**Layout (BUILT).** Arrows / swipe between planets; "EXPEDITION 3", name, chips "3 stages · 3 lives · 24 h",
Recommended Lv, the prize as ONE picture, gold START. Beaten = full colour + tick; locked = dimmed + padlock + one line.
Opens on the next playable one. Running attempts: the landed map (Expeditions 1-3) or the floating board (4-12).

**Rules.** No scaling; a fixed difficulty + recommended level from Expedition 2 (APPROVED 5 Dec). Late Expeditions
are a real challenge (APPROVED 8 Dec).

**Open points.** Meteors pass behind or beside the planet, not across its face (APPROVED 8 Dec; not built yet:
IMPLEMENTATION-QUEUE.md 3.04);
planet extras clip at the screen edge (OUTSTANDING-CONCEPTS.md E15); leaving costs a life (Rudy to confirm);
re-tune of 5-12 (balance pass).
**Art.** Expedition 4-12 kits, one planet per batch (LATER).
**Acceptance checks.** The every-page list; Back always returns to Modes.

---

# PHASE 4: SUPPORTING SYSTEMS

## 15. Patrol

**Spec status: BUILT TO THE GRAMMAR** (dev480; SETTLED-2026-12-07.md "Patrol page"; REVIEW-patrol.md). Its Home
CARD is part of the Home session (page 1, zone 04).

**Purpose.** "Loot piles up while you are away: come back and collect it."
**The star.** The Patrol drone bobbing over the planet of your best stage.

**Layout (BUILT).** Header; WHY line ("Stage 20 · rises with every stage you clear", "Clear Stage 21 to raise your
rates"); rate strip (coins an hour + one headline item); the 12 h store bar in three segments (3 h full, 3 h half,
6 h quarter), gold "Store full"; TEN fixed loot slots; gold COLLECT (free, any time) and dark "Claim again · 5 Fuel"
(then 10) with "2 left today".

**Open points.** Say exactly what Claim again gives ("+6 h of loot now", on top; nothing restarts) and make
"Store full" unmistakable (big outside review; PROPOSED). How the Home card mirrors the page (Home mockup).
**Art.** A painted Patrol header or Home card painting: only if asked (PROPOSED).
**Acceptance checks.** The every-page list; a fill never leaves a crumb COLLECT.

---

## 16. Store

**Spec status: BUILT TO THE GRAMMAR** (dev480; SETTLED-2026-12-07.md "Store"; REVIEW-store.md).

**Purpose.** Spend and collect: free gifts first, honest prices, no pressure.
**Layout (BUILT).** Five tabs: Pods | Supplies | Looks | Crystals | Event (Event only while live). Supplies is one
page of time-boxed sections with countdown DURATIONS (Today, This week, This month with the Season Pass banner, then
Coins, Fuel, Parts), the free pack first in each. ONE tile everywhere (3 across, one height, name, picture, count,
limit, one price pill, "?" peek). Wide cards only for pods, Season Pass, Starter Pack.

**Rules.** Honest prices ("was N" only for a real price; no "-90%"); no random boxes selling power; first-buy bonus
printed (BUILT). ONE fair-play definition and ONE odds page for every random reward (APPROVED 8 Dec, game-wide review).
Rewarded ads only (APPROVED).

**Open points**
1. The reviewer's flag: **Store hierarchy** (what leads the eye on each tab).
2. Counts read "4 left today", not "4/4" (PROPOSED, calm pass).
3. A claimed free pack stays dimmed until its clock runs out: keep or hide (OUTSTANDING-CONCEPTS.md B32).
4. Season moving off Home into This month (PROPOSED, Home Session 01 review).
5. Real money and the ad network are switched off (launch work, Rudy's).
**Acceptance checks.** The every-page list; every "?" lists everything (bundles), shows the real look (cosmetics),
the exact amount (resource packs).

---

## 17. Recruit (the Beacon Platform)

**Spec status: NOT YET SPECCED.** BUILT dev472-479 (REVIEW-beacon-platform.md, REVIEW-stellar-beacon.md,
REVIEW-fairplay-beacons.md).

**Purpose.** "Open beacons to call new heroes."
**What exists (BUILT).** A living beacon on Home (glows while beacons wait) opens Luna's platform; card reveals that
grow with rarity; a Stellar Beacon; Beacon Marks to buy the hero you want; Star Dust from spare shards; odds and the
last pulls always shown.
**Open points.** Stellar odds and price, Marks prices, bought crystals for beacons, a free beacon budget, Belgium on
pods (all PROPOSED, OUTSTANDING-CONCEPTS.md B11-B16). Prefer earned beacons and fixed-price hero routes (APPROVED 8
Dec). Recruit as one of Home's three shortcuts (PROPOSED).
**Acceptance checks.** The every-page list; the odds page is the same one used by pods and spins.

---

## 18. Quests

**Spec status: NOT YET SPECCED.** BUILT 30 Nov (REVIEW-quests-page.md: every tab opens on one summary card), plus a
Week tab (10 goals, 5 chests) and Career with hero quests.
**Purpose.** Show what to do today, this week and over a career, and pay for it.
**Open points.** Collect All for ordinary rewards (APPROVED direction, not built); quest claims onto the Rewards
family (CLAUDE.md KNOWN OPEN 4); "4 left today" wording (PROPOSED).
**Acceptance checks.** The every-page list.

---

## 19. Profile

**Spec status: NOT YET SPECCED.**
**What exists (BUILT).** The Home avatar with XP ring, pilot level and rank badge; the profile shows 60/60 at the end.
**Open points.** Rook's real portrait (the default avatar crops his head; queue #3). The Trophy Wall, reached from the
profile (APPROVED 4 Dec, built after the freeze: LATER; 43 pictures delivered). A show-off profile needs online (LATER).

---

## 20. Settings

**Spec status: NOT YET SPECCED.**
**What exists (BUILT).** Four tabs; performance modes (Battery saver, Balanced, Full throttle); screen shake Off /
Less / Full; haptics on supported phones; What's New also reachable here.
**Open points.** Reduce motion and Dim flashes as comfort settings (PROPOSED, OUTSTANDING-CONCEPTS.md B21).
Accessibility (contrast, text size, colour-blind safety) is Phase 4 work (DESIGN-BIBLE.md section 9).

---

## 21. New player experience

**Spec status: NOT YET SPECCED as a page; its rules are APPROVED and BUILT** (dev481; SETTLED-2026-12-07.md
"FIRST-HOUR FIXES"; FIRST-HOUR-2026-12-07.md; REVIEW-firsthour.md).

**Purpose.** The first hour teaches one thing at a time and the player always knows what to do next.

| Rule | Status |
|---|---|
| Unlock ladder, one new Home thing per stage: 2 daily gift, 3 AUTO, 4 Fuel, 5 Base, 6 Patrol, 7 Today's Mission, 8 Elements, 9 Drone, 10 second hero + planet 2, 11 Recruit, 12 Element Trials, 13 Daily twists, 14 Forge, 15 Expedition, 16 Research Lab, 17 Season Pass + free packs, 18 Spin and Deals. | APPROVED and BUILT |
| One unlock moment per Home visit, each with its one-sentence hello. | APPROVED and BUILT |
| No dots before stage 2; the first Home is "Win your first fight" and PLAY. | APPROVED and BUILT |
| Fuel earned back: +30 on pilot level up, early career quests, +10 in the free Daily pack. No refund on a loss. | APPROVED and BUILT |
| The level-up refill capped at capacity +30 for now. | APPROVED 8 Dec (not built: the refill is uncapped today, IMPLEMENTATION-QUEUE.md 4.01) |
| Hints: above the info card, close with Back or a page change; at most 3 unsolicited showings. | APPROVED (the cap of 3 not built yet: IMPLEMENTATION-QUEUE.md 5.01) |
| Each system opened AND used before the next arrives; the first boss won by most players within two attempts. | APPROVED 8 Dec (balance pass) |
| AUTO stays at stage 3; revisit if new players turn it on before stage 10 and never off. | APPROVED 8 Dec |

**Open points.** x1.5 speed opens at stage 10 with no word (OUTSTANDING-CONCEPTS.md B25). The Modes page is empty
before stage 7 (E13).
**Acceptance checks.** The fresh-eyes test (FRESH-EYES-TEST.md: Rudy's wife on dev481, 15-20 minutes, watched in
silence); `tools/dev/firsthour_run.gd` shows exactly one moment per visit from stage 2 to 15.

---

## How this file changes
- A session ends: Claude updates that page's section (approved vs proposed vs experiment), adds the verdict rows to
  DESIGN-DECISIONS.md, and the art lines to ART-QUEUE.md.
- A build lands: the page's "BUILT" lines name the build and its REVIEW file.
- Nothing new here is built until its line says APPROVED.
