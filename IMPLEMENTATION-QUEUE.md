# Implementation queue (Claude's build list)

**Index:** [DESIGN-BIBLE.md](DESIGN-BIBLE.md) · [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) ·
[PAGE-SPECS.md](PAGE-SPECS.md) · [TEAM-HANDOFF.md](TEAM-HANDOFF.md) · [ART-QUEUE.md](ART-QUEUE.md)

A living list: what Claude builds next, in the order Rudy adopted on 8 Dec. Written 8 Dec 2026 against build **dev481**.
It does not repeat the designs; each line links to where the detail lives. Update a line when its status changes.

**For each reader**
- **Rudy:** the "Decision" column shows what you have approved and what still waits for you. Section 7 lists what must NOT start yet.
- **ChatGPT (reviewer):** WAITING lines name the design session or sprint phase they wait for.
- **Luna:** BLOCKED (art) lines are where your pictures plug in. The order of your work stays in [ART-QUEUE.md](ART-QUEUE.md) ("queue no. N" below = its section 3 numbers).
- **Claude:** start only READY lines. Check that each one is recorded in DESIGN-DECISIONS.md first.

---

## 0. Rules for this list

| Rule | Source |
|---|---|
| **Team roles** (APPROVED, Rudy 8 Dec): see TEAM-HANDOFF.md section 1. Anyone may challenge a decision; Rudy approves. | Team setup, 8 Dec |
| **A decision counts only once Rudy has approved it AND it is written in DESIGN-DECISIONS.md.** Claude builds only from approved specs. A mockup is an exploration. It is never an instruction to remove anything. | Team setup, 8 Dec |
| GitHub is the shared source of truth; only Claude commits, and he pushes after each change (TEAM-HANDOFF.md section 2, including the note that CLAUDE.md still says "push only when Rudy asks"). Build numbers and README-RUDY.md blocks still follow CLAUDE.md. | Team setup, 8 Dec; CLAUDE.md "Rules that matter" |
| **The milestone is POLISH, not scope.** No new features or content systems until step 6 is done. | SETTLED-2026-12-07.md, "THE GAME-WIDE REVIEW" (Rudy ADOPTED 8 Dec) |
| **Every item must pass these checks:** SMOKE OK; the device pass at 480x800, 960 and 1100 (text readable, touch targets at least 44, nothing under the bottom bar); MODES OK (78/78) whenever a fight path changed. A screen is signed off only after a real phone touch test. | SETTLED-2026-12-07.md, "GRAMMAR ADDENDUM" + "BIG OUTSIDE REVIEW"; CLAUDE.md "Testing" |
| **Target:** a consolidated design direction and implementation plan by **midnight Wednesday 9 Dec (Toronto)**. This list is Claude's part of it. | ChatGPT's design sprint (PROPOSED timetable, DESIGN-DECISIONS.md section 1) |

**Keys**
- **Decision:** APPROVED (Rudy approved; the source says where) · PROPOSED (waiting for Rudy, including what Claude + Luna settled without his written yes: OUTSTANDING-CONCEPTS.md section A is the TEAM's "decided", not Rudy's) · BUILT (in the game, dev481 or the build named; for a fault, "BUILT rule" = the built design it breaks) · LATER (planned, not now).
- **Queue:** READY (approved and specced: Claude may start) · WAITING (on a decision, a spec or a design session) · BLOCKED (on Luna's art, a phone, or something only Rudy can do).
- **Size (rough):** S = under half a day · M = 1-2 days · L = several days.
- **Quick wins:** READY + S lines can fill gaps while bigger lines wait. They may run ahead of their step.

**Sources, short names used below:**
- OC = OUTSTANDING-CONCEPTS.md
- S7 = SETTLED-2026-12-07.md
- S5 = SETTLED-2026-12-05.md
- FH = FIRST-HOUR-2026-12-07.md
- RFH = REVIEW-firsthour.md
- RK = REVIEW-kit.md
- Pack = the dev481 review pack, captures_review/pack_page/index.html (local only: captures_review/ is not on GitHub)
- H01 = Home design session 01, 8 Dec

---

## Now (8-9 Dec): what Claude can do without waiting

1. Run the READY quick wins of step 1B (the dev481 faults) and step 5.
2. When Rudy sends the fresh-eyes notes (1.01), turn them into a list for the reviewer (with Luna).
3. Home V4 (2.06): the written spec is APPROVED (Rudy, 8 Dec; PAGE-SPECS.md 1.12, DESIGN-DECISIONS row 10). Build it after the foundation branches below are merged (they touch hub.gd too).
4. IN PROGRESS 8 Dec (builder + reviewer each): the token switch (2.01, APPROVED A8 row 1), Home FIGHT / three fixed shortcuts / calm Home battle / Reduce motion / enemy A/B switch (A8 rows 3, 5, 6, 9), the Fuel level-up cap at capacity +30 and the touch-target audit (A8 row 4).

---

## 1. Foundation testing (roadmap step 1)

### 1A. Testing with real players and a real phone

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 1.01 | Fresh-eyes test: Rudy's wife plays dev481 from a fresh start for 15-20 minutes, watched in silence. Claude and Luna turn the notes into a list. | Automated checks are not player testing. | APPROVED (Rudy, 8 Dec) | BLOCKED (Rudy runs it) | S | FRESH-EYES-TEST.md; S7 last lines |
| 1.02 | Real Android phone pass on dev481: touch sizes, scrolling feel, swipes, the Back gesture, frame rate on every new page and with 36-50 bugs on screen, memory, cold start, heat in long sessions. | The dev480-481 redesign was checked on a PC only. | APPROVED (roadmap step 1) | BLOCKED (phone) | M | OC E1-E2; S7 game-wide review |
| 1.03 | Our Android plugin (addons/starhold_native: haptics, refresh rate) runs for the first time on a phone. | It has never run on one. | APPROVED (roadmap step 1) | BLOCKED (phone) | S | CLAUDE.md; OC E2 |
| 1.04 | Rudy plays a completely fresh save by hand on the phone, with no dev shortcuts, and notes whether it is FUN. | This was the reviewer's personal ask. Nobody has played start to finish. | APPROVED (8 Dec) | BLOCKED (Rudy) | - | S7 game-wide review; OC E4 |
| 1.05 | Sound and music, checked by ear. Claude adjusts the levels and roles in sfx.gd / music.gd from what Rudy hears. | Nobody has listened yet. Audio is a priority. | APPROVED (roadmap step 1) | BLOCKED (a listener) | M | OC E3; REVIEW-sound.md |

### 1B. Known faults in dev481 (bugs against approved designs: Claude's "testing and gameplay fixes")

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 1.10 | Modes: the bottom row of tiles sits partly behind the bottom bar until you scroll. | Breaks "nothing under the bottom bar". | BUILT rule (device pass, S7 addendum) | READY | S | Pack, Modes |
| 1.11 | Ranks opens scrolled down to the current rank, so its picture and title start off screen. Open it so the title and the current rank both show. | The page should say what it is first. | BUILT rule (page grammar rule 3) | READY | S | Pack, Ranks |
| 1.12 | What's New: GOT IT cuts the second earlier-build row. | A cut row. | BUILT rule (device pass, S7 addendum) | READY | S | Pack, What's New |
| 1.13 | Today's Mission: FIGHT says stage 24 while stage 25 is selected. Check whether "best cleared stage" is intended. If not, fix it. | The label may be wrong. | - (check) | READY | S | Pack, Modes |
| 1.14 | A locked hero's card line shows his description, not the requirement ("Stage 25" / "Recruit"). | The settled Heroes page says it should show the requirement. | BUILT rule (S7 Heroes page) | READY | S | RK, Open |
| 1.15 | Six "Lambda capture ... was freed" errors in the Home block of the smoke check. Trace them. | Untraced errors hide real ones. | - (bug) | READY | S | RK; RFH; OC E18 |
| 1.16 | Enemy shots sometimes fire from off screen. | Rudy saw it. | - (bug) | READY | M | OC E16 |
| 1.17 | Expedition picker: the larger planet extras (moons, a satellite) clip at the screen edge. | Visual fault. | - (bug) | READY | S | OC E15 |
| 1.18 | Hollow's locked silhouette has a dark block at his feet. Find out whether the cause is code or the art cut. If it is the art, it goes back to Luna. | Visual fault. | - (bug) | READY (check) | S | OC E15 |
| 1.19 | A drone with no gun shows two tiles with no word under them. | The other drone tiles have words. | BUILT rule (kit) | READY | S | RK, Open |
| 1.20 | Code comments that disagree with the code (unlocks.gd, goals.gd, hints.gd) and the dead Tips calls. No player-visible change. | They are a trap for whoever builds next. | - (cleanup) | READY | S | FH 17 |
| 1.21 | Weapon page: a hard dark rectangle behind the Frost Sprayer's nozzle (`gear/wpn_side_frost.png`). | First a recut with a different key (`tools/cut_wpn_side.gd CUT_ONLY=frost`); if the rectangle is in the painting, it goes back to Luna (no code workaround; ART-QUEUE.md section 4). | APPROVED (art-redo rule, Rudy 3 Dec) | READY (recut check); then BLOCKED (art) if it is the painting | S | Pack, Weapon |
| 1.22 | The Modes Campaign banner has a small speck at its lower right corner. Find out whether it is in the art or the code. | Visual fault. | - (check) | READY (check) | S | RK, Open |
| 1.23 | The bottom bar's Store button (the new vault pod) has never been seen in the game itself. Capture it. | Never verified. | - (check) | READY | S | OC C35 |
| 1.24 | Old saves: a save not opened since 2 Dec loses the Spin, Deals, Season and Lab until their new stages. On an old save, the career quests pay out at once (up to 60 Fuel and 350 coins). | Left alone on purpose. Rudy decides whether it matters. | PROPOSED (leave as is) | WAITING (Rudy) | S | OC E17; RFH |

---

## 2. Visual standard (roadmap step 2; ChatGPT sprint phase 1 + Home session 01)

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 2.01 | **One interface colour set (tokens) in one place** (ui_kit.gd / ui_states.gd). The hot cyan #4FE0FF retires from controls. Glows inside the world may keep the art's own light. | Calmness scored lowest (6.5). | PROPOSED: the direction was team-settled 7 Dec (S7 third review; OC A1), no written yes from Rudy; the values = the H01 "Session set" (DESIGN-BIBLE.md section 3; state colours pending), replacing the third-review palette. | WAITING (Rudy approves the direction and the set). The plumbing (one token table, no visible change) is READY. | M | OC A1; S7 third review; H01 |
| 2.02 | **Decoration budget per screen:** one glow (the star's); flat panels with one 1 px border and no outer glow; rarity shown only as a thin frame; coloured text only for gold prices, green gains and red shortfalls. | Too many decorative treatments at once. | PROPOSED (team 7 Dec, OC A2; DESIGN-DECISIONS.md section 2) | WAITING (do it with 2.01, so pages are touched once) | M | OC A2; S7 third review |
| 2.03 | **Calm pass, part 1 (signals):** a dot never survives its own visit; counts read "4 left today", not "4/4"; at most one NEW chip per screen. Before/after pictures. | Signals compete with "what next". | PROPOSED (team 7 Dec, OC A3; DESIGN-DECISIONS.md section 2). Already APPROVED and built: NEW chips expire after one visit, dots for arrivals (FH fix (a)). | WAITING (Rudy's OK; sprint phase 1) | M | OC A3; S7 third review |
| 2.04 | **Calm pass, part 2 (look):** every rebuilt page under 2.01 + 2.02, with before/after pictures. | Same. | PROPOSED (team 7 Dec, OC A3) | WAITING (2.01) | L | same |
| 2.05 | The Research tree and the Ranks climb move onto the shared state language (ui_states.gd). | They are the last two progress tracks not on it. | PROPOSED (team, OC A4; PAGE-SPECS.md sections 6 and 13) | WAITING (Rudy's OK; Base session for Research). Note: Research is in sprint phase 2 ("Base and Research"). Move only the state marks, not the layout. | M | OC A4; RK "Not done" |
| 2.06 | **Home rebuild, design session 01.** The approved layout (zones 01-06), its four states, the proposals and the enemy-strip experiment: PAGE-SPECS.md section 1 (verdicts: DESIGN-DECISIONS.md section 3). | "Arriving at your own command station overlooking an alien world", not a dashboard of chores. | APPROVED: layout (H01), the Home V4 written spec (PAGE-SPECS.md 1.12, DESIGN-DECISIONS row 10, 8 Dec), shortcuts, tokens and the enemy-strip A/B (A8 rows 1, 5, 9). | BUILT on a branch (Home V4, 8 Dec; not pushed; REVIEW-homev4.md; waits for Rudy's phone look and Luna's review) | L | H01; S7 "HOME LAW" |
| 2.07 | Folded into 2.06 (do not build separately): the right rail capped at three (today it grows to five after stage 17); Home's "Next" line skips explainers; the bare ‹ › arrows; Scrap-world planets nearly black at the top of Home; Home's pods sheet with five buttons. | These are all Home problems. | APPROVED (rail max 3: S7 game-wide answers + H01). The rest PROPOSED. | WAITING (2.06) | - | OC B22, E13, E15, C34; FH 16 |
| 2.08 | Typography, spacing, components, navigation and interaction standards, written into ui_kit.gd. | One standard before more page work. | PROPOSED (sprint phase 1 output) | WAITING (sprint phase 1) | L | ChatGPT sprint; DESIGN-BAR.md; MOTION-STANDARD.md |
| 2.09 | **Combat readability audit** against the approved priority order: (1) enemy danger and attack warnings; (2) the hero; (3) base health and threats; (4) enemies and friendly shots; (5) rewards and damage numbers; (6) decoration. Friendly effects never hide a warning. Captures first; changes after the Combat session. | Combat must read at a glance. | APPROVED (S7 game-wide review) | READY (audit). Changes WAITING (Combat session). | M | S7 game-wide review |
| 2.10 | **Hero +12% visual size test** (same hit area). Judge Arc first; per-hero scale for Berg and Tusk if they crowd. Captures for Rudy. | The hero should read better in a fight. | APPROVED (S7 game-wide review) | READY | S | S7 game-wide review |
| 2.11 | **Comfort settings:** Reduce motion and Dim flashes, beside Screen shake (Off/Less/Full, which exists). H01's wallpaper rule already counts on "reduced motion". | Accessibility. | PROPOSED (OC B21; ranked idea 5) | WAITING (Rudy; sprint phase 4 accessibility) | M | OC B21; S7 ideas 5; H01 |
| 2.12 | Combat pack for the reviewer (fight pictures per family, bosses, a card pick, the end card, a one-page outline). | The reviewer asked for it. | BUILT (team request from the S7 third review; OC A5) | BUILT (captures_review/package/3_combat, local only). Confirm the reviewer has it. | - | OC A5 |

---

## 3. Combat quality (roadmap step 3; waits for the Combat design session)

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 3.01 | Enemy variety for the four waiting families (Magma, Crystal, Plasma, Sentinel), each with its own way of moving ("verb first"). Hive and Scrap are done. | Neighbouring planets must not play alike. | APPROVED (4 Dec) | WAITING (Rudy's play notes on planets 1-2, and the Combat session) | L | ENEMY-VARIETY-PLAN.md; OC A12 |
| 3.02 | Hazard readability. | Warnings come first in the priority order. | APPROVED (roadmap step 3) | WAITING (2.09 audit, Combat session) | M | S7 game-wide review |
| 3.03 | Abilities and effects; impact and sound. Includes the sound tiers: silent idle, one soft tick family, one rising chime for every milestone. | Combat feel. | Impact APPROVED (roadmap). The sound tiers PROPOSED (OC C15). | WAITING (1.05 by ear, Combat session) | L | S7; OC C15 |
| 3.04 | The Expedition 2 meteors pass behind or beside the planet, not across its face (today they read as cracks). | Readability. | APPROVED (S7 game-wide answers) | READY | S | OC B33; S7 |
| 3.05 | The first fight stops before the player has moved; fight controls are taught on Home pop-ups (AUTO, Core Pulse). | First-hour friction. Note: no new text on the fight screen. | PROPOSED (FH 12, 15) | WAITING (Combat session) | M | FH 12, 15; RFH "Not done" |

---

## 4. Balance and economy (roadmap step 4; one pass, small measured steps)

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 4.01 | **Fuel:** cap the level-up refill at capacity + 30 (energy.gd LEVEL_FUEL is uncapped today). Measure before choosing the final number. | The replay read 215 of a 60 cap at stage 15. | APPROVED (S7 game-wide review) | READY (quick win; it changes what testers see, so ship it after 1.01) | S | OC B1, E5; RFH |
| 4.02 | **The big balance pass:** all 18 heroes, stages 1-60, costs and income, recruitment, Fuel, mode rewards, for light, regular and heavy players. Every new number today is a first guess. | Balance was deferred until the content was in. | APPROVED (roadmap step 4) | WAITING (steps 1-3) | L | BALANCE-PASS-PLAN.md; OC C26 |
| 4.03 | First boss (Hive Mother, stage 10): most players win within two attempts (today it is a coin flip). | It is the first major achievement. | APPROVED (S7 game-wide review) | WAITING (4.02) | M | OC B4 |
| 4.04 | The stage 45-60 wall: equipment flow + wave composition + a prototype of the Lv.15 crowd-control weapon milestone. | The kit the income buys wins stage 50 two times in nine. | APPROVED (S7 game-wide review) | WAITING (4.02) | L | OC B5, B6, C31 |
| 4.05 | Heroes balanced on three qualities (single target, crowd control, survivability). Rarity never decides endgame viability. Single-target guns, Sparks and Nyx lag at 60. | Your favourite hero stays viable. | APPROVED (S7) | WAITING (4.02) | L | OC C33 |
| 4.06 | Late Expeditions are a real challenge (the endless one is a walk: 80 of 80 won); Expeditions 5-12 get a full re-tune. | Late game. | APPROVED (S7 game-wide review) | WAITING (4.02) | L | OC B7, C32 |
| 4.07 | A clear route to the hero you want: a light player meets Ember well before 180 days. Proposed: the weekly event's top tier at 300-340 points. | Ember in 180 days is too slow. | Goal APPROVED (S7). The numbers PROPOSED (OC B9). | WAITING (4.02) | M | OC B9 |
| 4.08 | Elite and Champion enemies fire MORE shots, never bigger ones; medals inside Heat. | Difficulty through numbers on screen. | PROPOSED (Luna + Claude, S5 "After the research" 5; DESIGN-DECISIONS.md section 9) | WAITING (4.02) | M | OC A14 |
| 4.09 | Orbit moves Rare -> Uncommon, with a fair conversion for owners. | Rarity follows looks. | PROPOSED (Luna + Claude, S5 "Rarity follows looks"; DESIGN-DECISIONS.md section 4) | WAITING (4.02) | S | OC A13 |
| 4.10 | Today's Mission and Horde pay (a light crowd; Horde purse about half); Fuel top-up price (crystals only); Stellar Beacon odds and price; Marks prices. | All first guesses. | PROPOSED (OC B2, B8, B11, B12) | WAITING (Rudy) | M | OC B |
| 4.11 | Re-run the economy check on the new unlock schedule: Ranks at 25 (tuned for 15), Boss Rush first met after 35, Element Trials shards come later. | Not re-measured. | APPROVED (part of 4.02) | WAITING (4.02) | M | OC E6 |
| 4.12 | Alloy and Cells pile up with nothing to spend them on; the pilot level cap past 60 is dead. | Dead ends. | PROPOSED (fix inside 4.02) | WAITING (4.02) | M | OC C35 |
| 4.13 | **One fair-play definition and ONE odds page for every random reward** (beacons, Supply Pods, spins). Today only beacons have an Odds sheet (fair.gd). Prefer earned beacons and fixed-price hero routes. | Fair play, one place. | APPROVED (S7 game-wide review) | WAITING (spec: sprint phase 4, Store and Recruit) | M | S7 "Fair play"; fair.gd |
| 4.14 | Launch roster: 18 heroes only if each is tested and balanced (16 + 2 in the first season beats 18 with 2 broken). | Quality over count. | APPROVED as a rule (S7). The final count is decided after 4.05. | WAITING (4.05) | - | S7; OC B18 |

---

## 5. Game-wide polish (roadmap step 5)

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 5.01 | **Hints: at most three unsolicited showings** (today a hint card never tapped returns on every visit for 9 s). | Nagging. | APPROVED (S7 game-wide answers) | READY (quick win) | S | OC B24; RFH |
| 5.02 | **Collect All:** Patrol loot, the daily gift and finished missions under one gold COLLECT ALL. Big reveals are kept. A Home line, not a pop-up. | Reward returning players without obligation. | APPROVED (S7 game-wide review "Daily") | WAITING (its place in the Home spec, 2.06) | M | OC B20; S7 ideas 3 |
| 5.03 | Base Lv.5 gets a small animation; the full-screen moment only at Lv.10. | Keep big moments rare. | APPROVED (S7 game-wide answers) | READY | S | OC B28 |
| 5.04 | Elite planet cleared: a shorter moment. | Today there is none. | APPROVED (S7 game-wide answers) | READY | S | OC B27 |
| 5.05 | Forge: "Load" prepares, "Make" spends. | Clear button words. | APPROVED (S7 game-wide answers) | READY | S | OC B30 |
| 5.06 | Bounty medals lose their constant glow. | Decoration budget. | APPROVED (S7 game-wide answers) | READY | S | OC B34 |
| 5.07 | Remaining pop-ups move onto the shared sheet (UIKit.sheet). | One standard. | APPROVED (Rudy 30 Nov, one standard for pop-ups: memory "menus fun and consistent"; CLAUDE.md KNOWN OPEN 4) | READY (Home's pods sheet waits for 2.06) | M | OC C34 |
| 5.08 | x1.5 game speed opens at stage 10 with no word. Give it a NEW chip? | A silent unlock. | PROPOSED (OC B25) | WAITING (Rudy) | S | FH 17 |
| 5.09 | The Loadout button before stage 13: keep it or hide it? | First-hour clutter. | PROPOSED (OC B23) | WAITING (Rudy / Heroes session) | S | FH 11; RFH |
| 5.10 | The Heroes card: "ATTACK +6%" with no source, and a bare "5/1" part chip. | Fails "how strong is it". | PROPOSED (FH 11) | WAITING (Heroes session) | S | FH 11 |
| 5.11 | Tall phones: empty space under the card on Heroes (130 px) and Base (230 px), and above Campaign's star bar (80 px). Suggestion: let the star grow into it. | Wasted room. | PROPOSED (Pack) | WAITING (Heroes, Base and Campaign sessions) | M | Pack, device pass |
| 5.12 | Modes before stage 7: one locked silhouette tile for the next mode; each tile's line says what the mode is for (the day's twist moves to the mode page). | The page is empty for six stages. | PROPOSED (FH 14) | WAITING (sprint phase 3, Modes) | S | FH 14; OC E13 |
| 5.13 | Drone role names ("Artillery", "Guardian"), and where the drone's button sits. | Taste question. | PROPOSED (OC B29) | WAITING (Rudy) | S | OC B29 |
| 5.14 | The remaining small taste questions (chest number, the dimmed free pack, a FREE tag on a prize keycard, the drone level cap on old saves, a lost bounty paying XP, Ink Stain Lv.3). | Small. | PROPOSED (OC B31, B32, B35) | WAITING (Rudy) | S each | OC B31-B35 |
| 5.15 | Accessibility pass (sprint phase 4): colour never alone, touch sizes, comfort settings (2.11). | Quality bar. | PROPOSED | WAITING (sprint phase 4) | M | ChatGPT sprint; S7 "never by colour alone" |

### 5B. Art plugs in when it lands (the game already has the slot; a stand-in shows until then)

| ID | What | Decision | Queue | Size | Source |
|---|---|---|---|---|---|
| 5.20 | Six element medallions: icons/el_medal_<element>.png, then `--headless --import`. | Rule APPROVED (GWR: elements by colour + shape); the medallion art PROPOSED (team, S7 big outside review; OC A8) | BLOCKED (art, queue no. 4) | S | RK "Slot for Luna" |
| 5.21 | Ten rank insignia (today one gold chevron stands in). | PROPOSED (team, S7 "Modes" 4 and 9; OC A9) | BLOCKED (art, queue no. 2) | S | OC A9 |
| 5.22 | Rook's portrait (today the default profile picture crops his head). | APPROVED (A8 row 8) | BUILT 8 Dec (heroes/rook/portrait.png, tools/cut_portrait.gd) | S | OC A10 |
| 5.23 | Three visual tiers per building (Base.pic(id, lv) falls back to today's picture; each building ships on its own). | PROPOSED (team, S7 Base tab; OC A6) | BLOCKED (art, queue no. 6) | S each | S7 Base tab |
| 5.24 | The hero platform (1-2 pieces). | PROPOSED (team, S7 Heroes page) | BLOCKED (art, queue no. 7) | S | OC D7 |
| 5.25 | Weapon final forms (the gold end node); weapon looks travel with hero looks. | PROPOSED (team, S7 Weapon page; OC A7, A11) | BLOCKED (art, queue no. 8) | M | S7 Weapon page |
| 5.26 | The wide 3:1 forge machine. | PROPOSED (team, S7 Forge) | BLOCKED (art, queue no. 9) | M | S7 Forge |
| 5.27 | Solstice v2 fight pieces (violet + blue-white accents + a clear sigil). | Direction APPROVED (one of the GWR answers Rudy adopted 8 Dec). Luna starts on Rudy's explicit OK (ART-QUEUE.md #5). | BLOCKED (art; confirm Rudy's OK) | S | OC B19, D5 |
| 5.28 | Home art: nothing new is required. A Patrol card painting and a horizon haze band per planet ONLY if the mockup asks for them. | PROPOSED (H01) | WAITING (2.06) | - | H01 |

---

## 6. Closed testing and launch prep (roadmap step 6)

| ID | What | Why | Decision | Queue | Size | Source |
|---|---|---|---|---|---|---|
| 6.01 | Before closed testing, watch ONE truly new player play the first 15 minutes in silence (1.01 is the first). | Real first impressions. | APPROVED (S7) | BLOCKED (Rudy) | - | S7 "Process" |
| 6.02 | Closed test with 10-30 friends on Google Play's testing track, plus a short weekly form ("what are you working toward?"). | Measure before launch. | APPROVED (LONGEVITY-MAP decision 1) | BLOCKED (Rudy: the Play Console, the 12-tester 14-day test) | M | OC A15 |
| 6.03 | Only Rudy can do these: his signing key and its password, the Play Console account, the privacy policy online, the content rating and data safety forms, the app icon. | Not ours to do. | - | BLOCKED (Rudy) | - | OC E10; CLAUDE.md |
| 6.04 | Wire Google Play billing (crystal packs, stage bundles, first-buy bonus), a rewarded ad network and platform achievements. Each plugin is named to Rudy with its source and size before download. | Real money and ads are switched off today. | PROPOSED (needs Rudy's plugin OK) | WAITING (Rudy) | L | OC E9; memory plugin-approval |
| 6.05 | Regional check for paid random rewards (the Belgium rule for pods? may bought crystals open beacons?). | Fair play and law. | Rule APPROVED (S7). The answers PROPOSED (OC B14, B15). | WAITING (Rudy) | S | OC B14-B16 |
| 6.06 | Store listing: it says twelve heroes and sixty stages; the achievement names need fixing. | Out of date. | APPROVED (launch with 60 stages, S7) | WAITING (roster count, 4.14) | S | OC E11 |
| 6.07 | The store build starts What's New fresh (test builds keep the history from dev442). | A clean launch. | PROPOSED (team, S7 Home; OC A16) | WAITING (Rudy; at the store build) | S | OC A16 |
| 6.08 | Download size: apply the known filter (about 20 MB) on the first store export, then break the size down by item. | The test APK is about 265 MB. | - | READY (at the store export) | S | OC E12 |

---

## 7. Must NOT start yet

The milestone is polish. None of these starts until Rudy says so after step 6 (S7 game-wide review, Rudy ADOPTED 8 Dec):

| Item | Status | Source |
|---|---|---|
| Charge Lines (the event mini-game) | LATER (designed, deliberately not built) | OC C4-C6; S7 |
| The live-event framework (needs trusted server time, a launch blocker for events) | LATER | OC C1-C3, E8 |
| More planets / Campaign stages 61-100 (launch with 60 excellent stages) | LATER (approved 4 Dec, after launch) | OC C22; S7 "Content" |
| Guilds, ranked tournaments, accounts and other online systems | LATER / on hold | OC C7-C12 |
| A seventh element, a healer hero, more progression layers, new monetisation | On hold | S7 "Content" |
| The Trophy Wall (Luna's 43 pictures are delivered) | LATER (approved 4 Dec, built after the freeze) | OC C14 |
| The custom card deck; Mythic star doors for 61-100 | Deferred | S7 game-wide answers; OC B10, B36 |
| Comic story, wave-2 heroes, Galactic looks, Expedition 4-12 kits, more set-pieces, Nemesis bosses | LATER | OC C13, C17, C19, C23-C25 |
| Anything a mockup leaves out | A mockup never removes a feature; only an approved spec does | Team setup, 8 Dec |
