# Design decisions (the index)

**Index:** [DESIGN-BIBLE.md](DESIGN-BIBLE.md) · [PAGE-SPECS.md](PAGE-SPECS.md) · [TEAM-HANDOFF.md](TEAM-HANDOFF.md) ·
[IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) · [ART-QUEUE.md](ART-QUEUE.md)

A living list started 8 Dec 2026, for Rudy, ChatGPT (the design reviewer), Luna and Claude. Each row is one
decision: what was decided, why, its status, its date and where the full argument is.

## How a decision gets in here
1. Anyone may propose or challenge: Rudy, ChatGPT, Claude or Luna.
2. The team argues it out and brings Rudy ONE settled answer.
3. **Rudy approves. Only then is it written here as APPROVED**, with the date and where he said it.
4. Claude builds only from APPROVED rows (and the PAGE-SPECS.md entries built on them). A mockup is an exploration,
   never an instruction to remove anything.
5. The long arguments stay in the SETTLED-*.md files, the REVIEW-*.md files and the session notes. This file holds
   only the verdict. A replaced decision moves to "Superseded"; it is not deleted.

**Status:** **APPROVED** = Rudy said yes (it may not be built yet) · **PROPOSED** = waiting for Rudy, including what the
team settled without his written yes · **BUILT** = in the game (dev481 or the build named) · **LATER** = agreed
direction, deliberately not now.

**About the BUILT rows from S7:** Claude and Luna settled them on 7 Dec from Rudy's phone notes and built them into
dev480/481. The repo holds no written "yes" from Rudy for them. They stand as built until a design session changes them.

**Sources:** S5 = [SETTLED-2026-12-05.md](SETTLED-2026-12-05.md) · S7 = [SETTLED-2026-12-07.md](SETTLED-2026-12-07.md) ·
**GWR** = S7 "THE GAME-WIDE REVIEW" (the reviewer's review, ADOPTED by Rudy 8 Dec) · **H1** = Home Design Session 01,
8 Dec (ChatGPT + Rudy; Claude + Luna reviewed it; no other repo file holds it yet) · **T8** = the team set-up, 8 Dec
(ChatGPT's proposal, accepted by Rudy) · GD = [GAME-DESIGN.md](GAME-DESIGN.md) · OC =
[OUTSTANDING-CONCEPTS.md](OUTSTANDING-CONCEPTS.md) · FH = [FIRST-HOUR-2026-12-07.md](FIRST-HOUR-2026-12-07.md) ·
CL = [CLAUDE.md](CLAUDE.md) "Rules that matter" · DB = [DESIGN-BAR.md](DESIGN-BAR.md) · MS =
[MOTION-STANDARD.md](MOTION-STANDARD.md) · RK = [REVIEW-kit.md](REVIEW-kit.md) (what ui_states.gd / ui_kit.gd really
do) · LM = [LONGEVITY-MAP.md](LONGEVITY-MAP.md) "Decisions". **A8** = ChatGPT's nine-point Home and foundation
approval list (its reply to Claude in the design chat, 8 Dec), **approved by Rudy in full on 8 Dec** ("Approve all nine").

---

## 0. Approved 8 Dec (A8): these rows win over any PROPOSED row below on the same subject

| # | Decision | Why | Status |
|---|---|---|---|
| 1 | The ONE token set (nine colours, values in [DESIGN-BIBLE.md](DESIGN-BIBLE.md) section 3: #090F19, #152333, #304253, #E7EDF4, #9BAEC0, #E4BD65, #79BBD9, #70C99B, #D67575); dark text on gold buttons; the structural border is never the only sign of selection or focus. Fonts stay Inter + Oxanium. | One palette everywhere; the old near-identical palette is retired. | APPROVED 8 Dec (A8) |
| 2 | The page grammar is a PRINCIPLE per page family (equipment and upgrades; Home; collection and Store; campaign and progression; combat; settings), sharing one visual language and one component kit, not one rigid layout. One currency per page applies to dedicated spending pages; Home, Store and multi-resource recipes are exceptions. | The template fits equipment pages, not every screen. | APPROVED 8 Dec (A8) |
| 3 | "The world may move; the interface stays still." The decoration budget: one dominant decorative glow per screen (world light inside the art is free); interaction feedback is fine; persistent pulsing only on one meaningful progression target, never on FIGHT just to attract attention. | Calm interface, living world. | APPROVED 8 Dec (A8) |
| 4 | Accessibility in every design session, not Phase 4: contrast, readable sizes, touch targets (verified in real Android dp, not only game units), states that do not rely on colour, reduced motion. | Retrofitting later would force redesigns. | APPROVED 8 Dec (A8) |
| 5 | Home shortcuts = Recruit Beacon, Research Lab, Gifts, each in a fixed position once unlocked, hidden until its unlock stage (Gifts 2, Recruit 11, Lab 16). Season moves to Store > Supplies > This month. | A Home shortcut is a loop that changes while you are away and is not already in the bottom bar. | APPROVED 8 Dec (A8) |
| 6 | FIGHT replaces PLAY on Home; Standard / Elite and the stage arrows stay (inside the mission card). | More specific to what the player is about to do; no existing function lost. | APPROVED 8 Dec (A8) |
| 7 | Home reuses existing artwork; a new piece is commissioned only if the implemented layout shows the need. | Luna's library first. | APPROVED 8 Dec (A8) |
| 8 | Luna's queue order: Rook's portrait, then the six element medallions, then the ten rank insignia (then Solstice after Rudy's OK, building identities and tiers, the rest). | Rook is every new player's first face; the medallions touch many screens. | APPROVED 8 Dec (A8) |
| 9 | A/B test the compact enemy strip against today's enemy portraits on Rudy's phone; no final choice before the test. | The enemies already fly in the Home battle behind. | APPROVED 8 Dec (A8) |
| 10 | Home V4: ChatGPT's written Home specification (PAGE-SPECS.md 1.12: margins 16, spacing 12, top bar about 76, the world takes the spare height, mission card answering four questions, Patrol and Supply Pod as equal side-by-side cards with their art, FIGHT 64 high, the existing 120 bottom bar; tall/short/new-player/boss/event behaviour) is the Home layout Claude builds from Luna's existing art. No existing function is removed. | A written spec instead of another mockup: rules win over drawing coordinates. | APPROVED 8 Dec (Rudy, "Approve Home V4") |


### 0.1 APPROVED 8 Dec (evening, Rudy: "Approve all"): ChatGPT's reviews of the built Home V4 and of the Heroes page; Claude and Luna agreed

Home (dev482 has Home V4; ChatGPT: "retain this layout", refinements only):

| # | Proposal | Status |
|---|---|---|
| H1 | The Supply Pod card appears on Home after the first win (the free pod is kept, only shown later), so a fresh Home is not lopsided. Luna votes the same. | APPROVED 8 Dec |
| H2 | Keep the threat chips (Boss, Armoured): small, neutral, still, two or three at most. Luna adds: say "Mini-boss" for a mini-boss stage. | APPROVED 8 Dec |
| H3 | Keep the wide gold FIGHT bar; try it without the corner ornaments and with a flatter matte gold. It becomes the family for Level Up, Ascend, Craft, Research. | APPROVED 8 Dec |
| H4 | Keep the three shortcuts in their row over the planet; try them without the dark plaques behind their labels. | APPROVED 8 Dec |
| H5 | Enemy preview: ChatGPT now prefers B (today's Portraits). Final choice after Rudy's phone test (the Settings switch). | APPROVED 8 Dec: Portraits the default; final choice after Rudy's phone test |
| H6 | Optional test: the hero in the Home wallpaper 15-20% bigger. | APPROVED 8 Dec |
| H7 | Small refinements: "Strong here" in words beside the element sigil; the Patrol card says what is happening ("Gathering", "374 coins waiting", "Storage full") instead of "Stage 25"; Standard / Elite on selection blue instead of the white pill; the bottom bar refined once for the whole game, not for Home alone. Luna's nits: coin counts of 12M+ overflow their slot by about 3 units. | APPROVED 8 Dec |
| H8 | No new Home paintings (Patrol painting, horizon haze, new pod or background): not needed. | APPROVED 8 Dec |

Heroes (design session 02; "a refinement pass, not a redesign"; the left column, the stage and the right rail stay):

| # | Proposal | Status |
|---|---|---|
| R1 | VIEWED and EQUIPPED are two things: tapping an owned hero shows him without equipping; a separate Equip button (free, no dialog) makes him the fighter; Weapon, Stats, Ability, Loadout, Cards and Looks follow the viewed hero; Home and fights use the equipped one. Unlocking a hero celebrates and offers Equip (no auto-equip); picking a Look does not equip; applying a saved kit may equip; the wingmate stays tied to the equipped hero. Claude: medium work, half already there (the locked-hero preview works this way). | APPROVED 8 Dec |
| R2 | The hero about 15% bigger at 960 and taller (to about 335 tall), unchanged at 800, with a width limit per pose; the hero does not drop when Ascend shows (the card keeps its height). | APPROVED 8 Dec |
| R3 | A quieter platform (darker metal, softer element light pooled under the feet, fewer particles, softer ring) and a darker, less saturated background. Luna: the highest-value change on the page; all tint and code, no new art. | APPROVED 8 Dec |
| R4 | Thin rarity borders on the faces instead of the heavy metal frames (column and All heroes drawer), a cool outline for selected, the gold tick for equipped; a smaller Spotlight mark in a palette colour; every locked face in the drawer in one dark treatment (Luna). Luna's portraits are not changed. | APPROVED 8 Dec |
| R5 | The progression card: the benefit of this level apart from the next milestone; the material chip with its icon and a tap that says where to get more; lighter card borders, the same card on Heroes, Base, Drone. | APPROVED 8 Dec |
| R6 | Ascend as an achievement: preview of needs, costs and gains before spending, then a short skippable moment; the button does not shimmer while waiting. | APPROVED 8 Dec |
| R7 | A locked hero's card leads with how to get him (shards, beacon or stage), the flavour line second; Recruit does not imply a guaranteed hero. | APPROVED 8 Dec |
| R8 | THE HERO COLUMN = "Crew Shelf, B1 refined" (replaces R4's thin-border faces in the LEFT COLUMN; the All heroes drawer inherits the same state language). No squares or frames: each owned hero is a free cut-out bust (about 58 units, the viewed one about +10%) sitting 2-3 units into a slim landing strip whose light channel is the hero's RARITY colour and never changes with any state; level as plain pale text under the strip; EQUIPPED = one small solid gold tick; VIEWED = a contained blue underlight, a slight lift and a blue chevron pointing to the stage; ASCEND-READY = a gold up-arrow about 15 units on a dark disc with a gold outline; LOCKED = one dark silhouette, unlit strip, a lock where the level goes; a faint niche light behind every bust; slots never move or resize; no idle animation. The tie: ONE 1-unit hairline spine in the structural border colour down the column's left edge (fixed while the list scrolls, fading at both ends, not lit up), each strip joined to it by an 8 x 2 connector with a tiny mounting node (about 3 x 4 units; ChatGPT's numbers, Rudy's choice). The viewed hero's neutral landing surface widens to about 66-68 units (rarity bar, touch area and slot unchanged); a slight portrait overhang is better than shrinking the art. If the nodes make it busier, fall back to the plain hairline. Renders: captures_review/column/. Art: Luna repaints Mirage as a true bust (required); Orbit and Blaze pass with a soft fade for now, repaint when she can. | APPROVED 8 Dec (Rudy: "go with ChatGPT's recommendations and build it") |
| C1 | COMBAT: the whole of COMBAT-PLAN.md (design session 03): five passes (0 baseline, 1 read and respond, 2 feel good, 3 discover and master, 4 continue), a hand play test after each; the four decisions: 2 of 5 Fuel back on a lost uncleared Standard Campaign stage, AUTO auto-picks a card after 3 s (never crystals), warnings keep real time on the speed button, a first evolution by about stage 3-4 (earned). | APPROVED 8 Dec (Rudy: "Approve as recommended") |
| N1 | NIGHT OF 8-9 DEC, from the morning list (Rudy: "go with your recommendations"): BUILD the Trophy Wall as a real screen (earned trophies only, Luna's painted art, TROPHY-WALL-PLAN.md); the Evolution collection in the card book (discovered vs silhouettes, no new rewards); Bosses with identities, LIGHT version (existing attacks grouped into readable phases with clearer tells; no new attacks, no health changes; with combat Pass 2); Luna paints boss busts (6-8) for the defeat card and boss stages; Rudy gives the title/logo verdict from the two pictures. CONDITIONAL on tonight's pictures (Luna's own condition): purple-night Elite planets, painted evolution bursts, a painted base-fall burst. HELD until after launch: combat build identities, base presets, deeper drone identity, specialisation choices, hero challenges, training simulator, campaign mastery, planet personalities, an evolving base, Expedition redesign, the Charge Lines art package, Galactic looks. | APPROVED 9 Dec (Rudy) |

Still PROPOSED from the same reply (team agrees, not in Rudy's list): tracking decision / build / verification as
three separate columns; the notification rule (NEW clears when viewed, an arrival dot when acknowledged, a READY mark
only when collected or expired); the rest of ChatGPT's Home open-point answers (planet brightness per planet, twists
as chips, goal line inside the mission card, menu top-right, a boss state, Collect All off Home at first, Map as a
small labelled button inside the mission card) until the Home spec is approved.

---

## 0.9 Approved 9 Dec (delegated): Rudy, 9 Dec: "yes, have Luna paint the spine and the wall pieces. For the other decisions I would go by your recommendations, if everyone else is on board." Each row below was agreed by Claude, ChatGPT and Luna the same day. Rudy can overturn any of them.

| # | Decision | Why | Status |
|---|---|---|---|
| 9.a | Luna paints the Thornwing venom spine, the wall's mist and the lit gap end-cap (art_src/thornwing2). | Rudy's direct yes | APPROVED, BUILT (thorn3; a clean vine strand from Luna to follow) |
| 9.b | Enemy shots keep Luna's paintings with a dark edge; the code ring only on a shot with no painting. The hostile-ring repaint is dropped. | The ring covered her art (STANDINS S6/S19) | APPROVED, BUILT (shots2) |
| 9.c | Home: the lone Supply Pod card takes the whole row (stages 2-6). Replaces 0.1's two fixed halves for that case. | Reads better alone | APPROVED, BUILT |
| 9.d | The six trophies that cannot be earned yet get small hidden counters in the fight (no on-screen text). | So every shown trophy is real | APPROVED, to build after the combat passes |
| 9.e | The old Quests tab called Trophies is renamed "Milestones"; the Career sub-tab that had that name becomes "Goals". Its crystals stay exactly as they are; no merge with the Trophy Wall. A medal icon for the tab from Luna later (the cup stays the Trophy Wall's). | Two places had one name; no economy change | APPROVED, BUILT |
| 9.f | The Starmetal trophy tier stays closed until a simulation shows it reachable. | No unreachable goals | APPROVED |
| 9.g | Bottom bar: floating as now, size frozen. The BATTLE label is NOT gold when selected (neutral, like every other tab). | Gold is the one main action a screen (FIGHT); ChatGPT and Luna, Claude conceded | APPROVED, BUILT |
| 9.h | Hero column: "Lv.12" house style; Spotlight stays two small gold sparkles; three whole heroes on a short phone is fine. | Consistency | APPROVED, BUILT |
| 9.i | Luna repaints the six soft-square portraits (Patch, Tundra, Cinder, Tusk, Solstice, Berg) as cut-out busts, after Orbit and Blaze. | They read as squares in the column | APPROVED, queued with Luna |
| 9.j | Luna's Elite painting waits for Elite content. The Store pods stay the size they are (Store frozen). | No home yet | LATER |
| 9.k | Caldera's bust with the furnace heart in the chest: accepted. The title picture and logo of 2 Dec stay. | Fit the game | APPROVED |
| 9.l | Trophy extras (titles, portrait rings, end-screen trophy row, Share): after launch. | Polish milestone | LATER |
| 9.m | Dark's platform light stays crimson (Dark is red game-wide). Critical hull pieces stay pale on a dark keyline. No narrower Solstice pose; the 300 cap holds. | Consistency | APPROVED, BUILT |
| 9.n | Stand-in queue order (ART-QUEUE section 9): Thornwing, then enemy shot impacts (9.4), then the six newest heroes' fight effects (9.7) and emblems (9.8), boss defeat card in combat Pass 4, then the rest. Luna paints in that order without a new yes per item; each picture is checked against its brief, and what does not match goes back to her. | Rudy's ask: nothing temporary forgotten | APPROVED |
| 9.o | Every bigger pitch of the 8-9 Dec night (build identities, loadout presets, drone identity, simulator, Elite planets, evolution bursts, Charge Lines, Galactic looks...): after the polish milestone. | No new features now | LATER |

Still Rudy's, on his phone: Fortress cracks over the armour plates (ChatGPT wants a Fortress pair, Luna and Claude say wait); the 8-unit letters on the NEW chip and Spotlight pill; whether the Spitter goo (stage 8) and the stage-58 lasers are loud enough without the ring.

## 0.10 Approved 10 Dec (Rudy, after playing dev485 on a new save; details in SETTLED-2026-12-10.md, his words in PLAY-NOTES-2026-12-10.md)

| # | Decision | Rudy's word |
|---|---|---|
| 10.a | THE FIRST MINUTES. Stage 1 = the hero only (core asleep, pads empty, no base power). The stage 1 win leads Home ("Your base awaits"), a one-time walk to Base, the player places the first building, then on to stage 2. The base power is taught in stage 2 the first time enemies are in its reach (pre-charged once). The first Home visit is kept quiet until the walk is done. | His idea (notes 9, 26); "Yes, build it" |
| 10.b | THE FIRST BUILDING IS A CHOICE OF THREE: Shield Generator, Armory, Repair Bay. The two not chosen lock again and open after stages 5 and 8 for 800 and 1,500 coins. Base page opens after stage 1. | "Sure, I don't mind the choice"; "Yes, build it" |
| 10.c | GUIDED "DO IT ONCE" TUTORIALS for the main unlocks (at most five in the first ten stages; can be skipped; never repeat). The first one built is 10.a's walk; the others follow one at a time. | His idea (note 10) |
| 10.d | THORNWING'S POISON IS GAS: born at his mouth, widening as it falls, closing his side, one open lane at the far side. What you see is what hurts. | His idea (note 25) |
| 10.e | Scrolling is allowed where it works best (the Campaign route may scroll). Supersedes "no long scrolls" as a ban. | "I'm kind of open to scrolling... nothing is set in stone" |
| 10.f | Asked for by name and built without further asking: Thornwing gap lines out; "now you have" lines out of reward boxes; a box on opening for the day's gift and a full Patrol; Recruit Beacon gets a big Store banner and its own page; Rook's fight figure fixed; Home shortcuts close the gap of a locked one. | Notes 4a, 12, 18-20, 23, 24 |
| 10.g | THE WEAPON CHANGES HOW IT FIRES AT LV.6 AND LV.14 (was 10 and 20); the capstone stays at 30; the small perks take the freed levels. Baseline re-measured after. (PREMIUM-PLAN C1) | "Yes, all five" |
| 10.h | CHIPS EARLIER: the first weapon chip socket at weapon Lv.5, the second hero chip slot at 2 stars (both about stage 12), with a useful chip obtainable then. Stages 12-20 re-checked. (C2) | "Yes, all five" |
| 10.i | "AIM FOR THIS": one evolution a hero can be marked in the Card Book; its cards come up MORE OFTEN in picks, never guaranteed, no level or requirement skipped. Stages 10, 20, 50 measured before and after; and why a fight without any evolution cannot be won at 10 and 50 is looked into. (C3, ChatGPT's preference version) | "Yes, all five" |
| 10.j | Daily quests never deal two of the same kind on one day. (C6) | "Yes, all five" |
| 10.k | Big bosses hover lower, out from under their health bar; the Salvage Queen's sweep warns 0.6 s like the others. (C7) | "Yes, all five" |
| 10.l | Every new player ends up with a first building: SKIP on the first walk skips the words and pointers, but the pad step stays (the choice of three must be made before the next fight). Home is dimmed from its first frame on that visit, so FIGHT cannot be tapped before the walk. Card order as settled: Shield Generator, Armory, Repair Bay. | "Yes, always build" (10 Dec) |

Not decided yet (SETTLED-2026-12-10.md): the Campaign route (two mock-ups first), card pick pacing, the Today's Mission system, comics, sound, the ad double-upgrade.

## 1. Team and process
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| Roles. Rudy: final decisions, creative vision, player experience. ChatGPT: game design, UX, visual concepts, critical review. Claude: architecture, building, balancing, technical testing. Luna: artwork, visual identity, keeping the art consistent. Anyone may challenge; Rudy approves. | One owner per area, one decider | APPROVED | 8 Dec | T8 |
| GitHub (Majiiboo/Skyward-Defender) is the source of truth. ChatGPT and Luna only read it; only Claude commits, and he pushes after each change. A decision counts only once it is approved and written here. | Everyone reads one place; no drift | APPROVED | 8 Dec | T8 |
| Claude + Luna bring Rudy ONE answer; Luna reviews every build. | Rudy does not referee | APPROVED | 5 Dec | CL "NEWEST OF ALL" |
| POLISH milestone, no new features or content systems. Roadmap: testing, then visual standard, combat quality, balance and economy, game-wide polish, closed test. | Quality must catch up | APPROVED | 8 Dec | GWR |
| Five design sessions: Home, Heroes, Combat, Base, Campaign; rules settled before Claude builds. | Design before code | APPROVED | 8 Dec | GWR |
| ChatGPT's 5-phase sprint (foundation, core pages, game experience, supporting systems, handoff). Each page: review, problems, proposal, concepts, discussion, approved spec. Nothing redesigned for its own sake. Target: midnight Wed 9 Dec (Toronto). | One ordered pass | PROPOSED (no written OK for the timetable) | 8 Dec | T8 |
| Checks are not player tests: watch one truly new player for 15 min in silence (first: Rudy's wife on dev481). Audio is a priority. | Real frustrations | APPROVED | 8 Dec | GWR; [FRESH-EYES-TEST.md](FRESH-EYES-TEST.md) |
| Device pass on every build (480x800/960/1100, touch targets of at least 44); a real phone signs off a screen. | Screens were checked on a PC only | BUILT (check routine since dev481) | 7 Dec | S7 "GRAMMAR ADDENDUM" |
| Freeze on new systems; one big balance pass after the content; no fixed pace target. | No half-done tracks | APPROVED | 3-4 Dec | LM; CL |

## 2. Visual identity
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| "Quiet cinematic sci-fi": dark cinematic surroundings, a matte precise interface, richly coloured subjects, gold achievements. Effects are feedback, not decoration. | The art carries the identity | APPROVED | 8 Dec | GWR |
| Keep the dark universe; NO repaints of the library; art that improves what exists comes first. | Luna is the bottleneck | APPROVED | 8 Dec | GWR |
| Elements by colour AND shape; no state shown by colour alone. | Colour-blind, sunlight | APPROVED; BUILT (states) | 7-8 Dec | GWR; RK |
| One state language (done, in use, next, locked, final, selected). | Learn it once | BUILT dev481 | 7 Dec | S7 page grammar; RK |
| Only the ONE main next thing on a page pulses; every other "next" is a still outline with "N to go". | One focus | PROPOSED (Claude's call on a kit question; the build still pulses more than one thing on some pages, e.g. the Base card) | 7 Dec | S7 end of "FIRST-HOUR FIXES"; RK |
| Page grammar: one star, one info card, three questions (what, how strong, next + cost), one currency per page (the currency test); locked = silhouette + one requirement; upgrades show "have -> get". | Fewer competing priorities | BUILT dev481 | 7 Dec | S7 "THE PAGE GRAMMAR" |
| Motion tiers: idle only on the star (3-6 s), taps under 0.25 s, achievements 1-2 s and skippable; idle parks in Battery saver. | Calm but alive | BUILT dev481 | 7 Dec | S7 addendum; MS |
| Round element medallions (dark metal, light inside, our sigils). | One element sign | BUILT slot; the medallion form PROPOSED (team, S7 big outside review); art QUEUED ([ART-QUEUE.md](ART-QUEUE.md) #4) | 7 Dec | RK; S7 |
| ONE palette, the Session set: background #090F19, panel #152333, border #304253, text #E7EDF4 / #9BAEC0, gold #E4BD65. It replaces the reviewer's earlier set; state colours blue #79BBD9, green #70C99B, red #D67575 pending until the session confirms them. Full table: [DESIGN-BIBLE.md](DESIGN-BIBLE.md) section 3. | One colour set | PROPOSED (not in code) | 8 Dec | H1 review; S7 "THIRD OUTSIDE REVIEW" |
| Decoration budget (one glow per screen, 1 px borders, rarity as a thin frame) + a calm pass (dots never outlive a visit, "4 left today", one NEW chip). | Calmness scored lowest | PROPOSED (team 7 Dec) | 7 Dec | OC A1-A3 |
| Luna's line for the bible: "The world may move; the interface stays still." | The look in one sentence | PROPOSED | 8 Dec | H1 review |
| Design bar, 7 rules (incl. no plain surfaces); motion as smooth as a Samsung phone; Inter + Oxanium (sprint Phase 1 may revisit the fonts); one gold button per screen. | Rudy's standard | APPROVED | 30 Nov-3 Dec | DB; MS; CL |

## 3. Home
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| A HYBRID: campaign first, operations second; "arriving at your own command station overlooking an alien world", not a dashboard of chores. Cinematic art, matte interface; notifications only when they matter. | The interface frames the art | APPROVED | 8 Dec | H1 |
| A LARGE, PARTLY VISIBLE PLANET at the top (Luna's planet art, changing with progress, no heavy frames). | The planet is the star | APPROVED | 8 Dec | H1 |
| Layout: 01 world; 02 profile, pilot level, coins, crystals, Fuel (fixed places, no boxes); 03 ONE mission card (stage, enemies, threat, element advantage, next big unlock, Map); 04 Patrol + Supply Pod; 05 one gold FIGHT with its Fuel cost, always in place; 06 bottom bar as agreed. | World to action | APPROVED | 8 Dec | H1 |
| Patrol and Supply Pod: two side-by-side cards of one design; the art gives identity; neither competes with Fight. | Reachable, not dominant | APPROVED | 8 Dec | H1 |
| At most THREE prominent shortcuts. | Home shows what to do NEXT | APPROVED | 8 Dec | H1; GWR |
| The three = Recruit Beacon, Research Lab, Gifts. Season moves to Store > Supplies > This month. | Loops that change while away | PROPOSED (Claude + Luna) | 8 Dec | H1 review |
| Keep the battle wallpaper (equipped hero vs this stage's enemies), roomier and calmer: no damage numbers, shake, flashes, big particles; off in Battery saver / reduced motion. | Life without noise | APPROVED | 8 Dec | H1 |
| States: normal; boss (feels big); event (slim banner only); new player (unlocked systems hidden, not shown locked). | Home grows with you | APPROVED | 8 Dec | H1 |
| Test a compact enemy strip (tap for details) instead of four big faces. | Room for the planet | PROPOSED (experiment) | 8 Dec | H1 |
| No new Home art; a Patrol painting and a horizon haze band only if the mockup asks. Next: a high-fidelity mockup, then PAGE-SPECS and ART-QUEUE entries. | Spare Luna | PROPOSED | 8 Dec | H1 review |
| Bottom bar: only the open tab's name, no circle, no glow. | Calm | BUILT dev480 (commit cc129a6); APPROVED in H1 | 7-8 Dec | S7 Home; H1 |
| One signal per thing; no dots before stage 2; dots for arrivals; one unlock moment per visit. | Noisy first hour | APPROVED; BUILT dev481 | 7 Dec | S7 first-hour (a)(b) |
| "Weak" element dropped; one "Strong here" chip; a Field Guide; What's New as a timeline. | Less to read | BUILT dev480 | 7 Dec | S7 Home |

## 4. Heroes
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| Six new heroes (Cinder, Tusk, Prism, Arc, Solstice, Berg), 18 in all; no new element. | A chase hero per element | APPROVED; BUILT dev479 | 5 Dec | S5 "Rudy's answers" |
| Stars, not stage gates; the hero progression plan (rarities, shards, beacons, chips). | Earned growth | APPROVED; BUILT | Nov-3 Dec | CL; [HERO-PROGRESSION-PLAN.md](HERO-PROGRESSION-PLAN.md) |
| The beacon reveal is all cards, bigger by rarity. | Rudy's call | APPROVED; BUILT | 5 Dec | S5 |
| Looks are cosmetic forever, bought with Look Shards, never a random draw; evolutions keep the theme. | Fair, customisable | BUILT dev479 | 6 Nov-5 Dec | S5; CL |
| Solstice: violet + blue-white accents + a clear sigil (Luna's v2). | Reads as Electric | APPROVED as a direction (one of the 36 answers); Luna starts on Rudy's explicit OK ([ART-QUEUE.md](ART-QUEUE.md) #5) | 8 Dec | GWR |
| Orbit to Uncommon with a fair conversion (Prism to Epic is built). | Rarity follows looks | PROPOSED (balance pass) | 5 Dec | S5; OC A13 |
| Heroes page: a left column of owned heroes, a compact right rail, one info card, instant LEVEL UP, an "All heroes" drawer. Never shrink the hero. | Narrow portrait screens | BUILT dev481 | 7 Dec | S7 Heroes page + CHANGE |

## 5. Weapon, Base, Drone, Forge
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| One weapon per hero, Specialty at Legendary; no cooldown card. | Focus on how each hero shoots | APPROVED; BUILT | 30 Nov-2 Dec | CL |
| Weapon page: stage, sockets, track; Specialty as the gold end node; Preview. | One subject per band | BUILT dev481 | 7 Dec | S7 "WEAPON PAGE" |
| Weapon looks travel with hero looks. | Clarity | PROPOSED (team) | 7 Dec | OC A11 |
| Rename one "Tesla Coil" Specialty: Arc's is now "Storm Pylon". | No two Specialties share a name | BUILT dev481 | 7 Dec | S7 "WEAPON PAGE"; REVIEW-weapon.md |
| A Lv.15 crowd-control step for single-target weapons (prototype). | The 45-60 wall | APPROVED | 4 / 8 Dec | LM 4; GWR |
| The base is a loadout set before the fight; cards are for the hero; base themes. | Clear roles | APPROVED; BUILT | 18 Nov-2 Dec | CL |
| The BASE is an identity pillar: give it more weight. | It is why you fight | APPROVED | 8 Dec | GWR |
| Base tab: the deck is the star, three tiers per building, Next names the evolution, the other buildings dim but never vanish. | Readable growth | BUILT dev481 (tier art PROPOSED, QUEUED: [ART-QUEUE.md](ART-QUEUE.md) #6) | 7 Dec | S7 "BASE TAB" |
| Tier-up: Lv.5 small, Lv.10 full screen. | Big moments stay rare | APPROVED | 8 Dec | GWR |
| Healing only from a building, drone or card; no passive regeneration. | Healing is chosen | APPROVED | 1 Dec | CL |
| Research as one tree, levels inside nodes, one bench, no auto-continue. | Patience pays | APPROVED; BUILT | 4 Dec | [RESEARCH-TREE-PLAN.md](RESEARCH-TREE-PLAN.md) |
| Drone: one screen, practice targets, CHASSIS / WEAPON / WINGMAN sockets, a combined preview. | No gaps | BUILT dev481 | 7 Dec | S7 "DRONE TAB" |
| Forge: READY NOW, REFINE, CRAFT on one page; a 3:1 stage. "Load" prepares, "Make" spends. | What can I make now | BUILT dev481; Load/Make APPROVED | 7-8 Dec | S7 "FORGE"; GWR |

## 6. Campaign, Modes and Expedition
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| The Campaign is fixed; it never scales to the player. | Upgrades must count | APPROVED | 5 Dec | S5 |
| Campaign as planets: opens on the current planet, ten stages on an arc, "planet cleared". | Rudy's idea | BUILT dev481 | 7 Dec | S7 "CAMPAIGN AS PLANETS" |
| One family per planet, each with its own BEHAVIOUR (Hive and Scrap done; four wait for Rudy's play). | Planets must not play alike | APPROVED; partly BUILT | 4 / 8 Dec | [ENEMY-VARIETY-PLAN.md](ENEMY-VARIETY-PLAN.md) |
| Set-pieces at stages 9, 29, 59 (planets 2, 4, 5 later); a shorter Elite planet-clear moment. | Memorable beats | BUILT dev479; Elite APPROVED | 5 / 8 Dec | S5; GWR |
| Modes: still tiles in a fixed order, a page per mode, one new mode every ~5 stages, one picture per prize. Ranks print their +6%. | Easy to scan; no hidden stats | BUILT dev480 | 7 Dec | S7 "Modes" |
| Expeditions do not scale; from Expedition 2, a recommended level; looks per planet, painted maps (1-3 built). The planet picker came later (team, BUILT dev480, S7 "Modes" 8). | Rudy's call | APPROVED; BUILT (4-12 LATER) | 3-5 Dec | S5 |
| Late Expeditions a real challenge; meteors behind or beside the planet. | Endgame, readability | APPROVED | 8 Dec | GWR |
| Leaving an Expedition fight costs a life. | Kept as built | BUILT; GD 12 lists it open: confirm | 3 Dec | [README-RUDY.md](README-RUDY.md) |
| Live events + Charge Lines (after launch; never on the device clock). | Not at the forefront | LATER | 7 Dec | S7 "LIVE EVENTS" |

## 7. Patrol, Store, first hour
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| Patrol page: rate strip, a three-segment 12 h bar, ten slots, free COLLECT, Claim again for 5 then 10 Fuel, twice a day. | Shows the slowdown without words | BUILT dev480 | 7 Dec | S7 "Patrol page" |
| Store: five tabs, Supplies with countdowns, one tile, honest prices. | Habits without pressure | BUILT dev480 | 7 Dec | S7 "Store" |
| Rewarded ads only; stage offers for real money only. | Never block | APPROVED | 27 Nov / 3 Dec | CL |
| Unlock ladder: one Home thing per stage (2-18); modes at 7/12/15/20/25/30/35/40, each with a one-line hello. | Never two at once | APPROVED; BUILT dev481 | 7 Dec | S7 first-hour (c); GD 7.1 |
| No Fuel refund on a loss; Fuel earned back (+30 per level up, early quests, +10 in the Daily pack); refill capped at capacity +30 for now. | Learning must not starve | APPROVED; BUILT except the cap (refill uncapped today: [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) 4.01) | 7-8 Dec | S7 (e1-e3); GWR |
| Hints: at most 3 unsolicited showings. All ten power paths stay, each with a one-sentence reason, opened and used before the next. | Gradual depth | APPROVED (the hint cap not built yet: IMPLEMENTATION-QUEUE.md 5.01) | 8 Dec | GWR |
| AUTO stays at stage 3; revisit if new players switch it on before 10 and never off. | Watch real behaviour | APPROVED | 8 Dec | GWR |

## 8. Economy and fair play
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| Free for a lifetime; money buys speed, never the ceiling. | Long life | APPROVED | Nov-3 Dec | GD 9.5 |
| ONE fair-play definition and ONE odds page for every random reward. | Trust | APPROVED | 8 Dec | GWR |
| Fair-play pack: odds, last 100 pulls, real-money price, the Belgium rule, Marks, Star Dust 3:1. "Star Dust" stays. | Laws and goodwill | BUILT dev479; name APPROVED 8 Dec | 5-8 Dec | S5; GD 9.3 |
| Prefer earned beacons and fixed-price hero routes; a regional check before launch; sell cosmetics, the pass, convenience; never sell the cure to a frustration we built. A clear route to the hero you want. | Fair money | APPROVED | 8 Dec | GWR |
| Daily: mostly playing; Collect All for ordinary rewards; no obligation to come back. | Less chore | APPROVED (not built) | 8 Dec | GWR |
| Stellar odds/price, Marks prices, Belgium on pods, crystals for beacons, a free beacon budget, Look Shards, Fuel in pods, Fuel price. | Open | PROPOSED | 5-7 Dec | OC B2-B3, B11-B17 |

## 9. Combat and balance
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| More enemies, not bigger hits; AUTO never safer than playing by hand; no new text on the fight screen. | Standing rules | APPROVED | Nov | CL |
| Visual priority: warnings, hero, base, enemies and shots, rewards, decoration; friendly effects never hide a warning. | Readability | APPROVED | 8 Dec | GWR |
| Test the hero 12% bigger (same hit area; Arc first). | Presence | APPROVED (as a test) | 8 Dec | GWR |
| Target circles + homing missiles (missiles do not blow up bugs; circles may overlap); evolution main + partner; red glow on tough bugs; boss escorts; one core tap. | Earlier calls | APPROVED; BUILT | 2-5 Dec | S5; CL; LM |
| Elite and Champion fire MORE shots; medals inside Heat. | Rule-safe challenge | PROPOSED (balance pass) | 5 Dec | OC A14 |
| One balance pass: 18 heroes, stages 1-60, economy, light / regular / heavy players. Heroes balanced on single target, crowd control, survival; rarity never decides the endgame. | Every number is a guess | APPROVED | 8 Dec | GWR; [BALANCE-PASS-PLAN.md](BALANCE-PASS-PLAN.md) |
| First boss: most players win within two tries. The 45-60 wall: equipment flow + wave make-up + the Lv.15 step. | The first win must land | APPROVED | 8 Dec | GWR |
| After-60 Expedition, Mission / Horde pay, Ember's event tier. | Open | PROPOSED | 5 Dec | OC B7-B9 |

## 10. Content scope
| Decision | Why | Status | Date | Source |
|---|---|---|---|---|
| Launch with 60 EXCELLENT stages and enough modes; the next planet comes after launch. | Quality over volume | APPROVED | 8 Dec | GWR |
| 18 heroes only if each is tested (16 + 2 in season one beats 18 with 2 broken). | Quality over count | APPROVED | 8 Dec | GWR |
| On hold: guilds, more progression layers, a 7th element, new monetisation. Later: stages 61-100, Charge Lines, hero seasons and Galactic looks, live events, the trophy wall, the comic, Mythic gates, the card deck. | Polish first | LATER | 4-8 Dec | GWR; [CAMPAIGN-100-PLAN.md](CAMPAIGN-100-PLAN.md); OC C |

---

## Open conflicts (build neither side yet)
- **Matte panels or "no plain surfaces"?** DB rule 7 (Rudy, 30 Nov) wants quiet depth on every surface; GWR and H1 want
  a matte interface with few gradients. Sprint Phase 1 should restate rule 7.
- **The panel edge:** the built kit has ONE thin cyan edge (RK). The third review retires the hot cyan from controls,
  and the Session set's border is #304253.
- **The Home planet:** S7 said a quarter disc at half brightness; H1 says a large, partly visible planet. H1 is newer;
  the brightness is still to set in the mockup.
- **Leaving an Expedition costs a life:** built and kept, yet GD 12 lists it as open.

## Superseded
| Old | Now | Date |
|---|---|---|
| Launch with 12 heroes (LM 9) | 18 if tested, else 16 + 2 (GWR) | 8 Dec |
| Launch with 80 stages (CAMPAIGN-100 lean) | 60 excellent stages (GWR) | 8 Dec |
| Five buttons in Home's right rail | At most three shortcuts (H1) | 8 Dec |
| The reviewer's palette (S7 third review) | The Session set, if approved (H1 review) | 8 Dec, PROPOSED |
| Weak element x0.9 | Bonus only (S7 Home) | 7 Dec |
| Fuel refund on a lost first try | Fuel earned back (S7 e1-e3) | 7 Dec |
