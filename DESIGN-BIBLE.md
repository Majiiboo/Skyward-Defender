# DESIGN BIBLE: the master visual and UX standard for Starhold: Chibi Heroes

**Index:** [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) · [PAGE-SPECS.md](PAGE-SPECS.md) ·
[TEAM-HANDOFF.md](TEAM-HANDOFF.md) · [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) · [ART-QUEUE.md](ART-QUEUE.md)

A living document (started 8 Dec 2026). It holds the rules every page, picture and build must follow. It does not
repeat the long notes: each line says the rule in short, gives its STATUS and links to where it was decided or built.
Page-by-page layouts live in PAGE-SPECS.md, Luna's pictures in ART-QUEUE.md, and every decision with its status in
DESIGN-DECISIONS.md.

**Four readers.** Rudy (decides), ChatGPT (design reviewer), Luna (artist), Claude (builds). Plain English, no code
needed to read it; code names are in `backticks` for Claude only.

**Status words**

| Status | Means |
|---|---|
| APPROVED | Rudy approved it (the place is named). |
| BUILT | It is in the game (dev481, or the build named). Built is not the same as approved. |
| PROPOSED | Waiting for Rudy (and the reviewer's session). Do not build it yet. |
| LATER | Agreed as a direction, parked until after launch or a later phase. |

**How a rule becomes a rule** (APPROVED, the team agreement of 8 Dec; roles and the full flow: TEAM-HANDOFF.md
sections 1 and 3). A decision counts only once Rudy approved it AND it is in DESIGN-DECISIONS.md. Claude builds only
APPROVED specs. A mockup is an exploration, never an instruction to remove anything. This bible is Phase 1 (visual
foundation) of ChatGPT's five-phase sprint (the sprint and its 9 Dec target: PROPOSED, DESIGN-DECISIONS.md section 1).

---

## 1. Identity

| Rule | Status and source |
|---|---|
| **What Starhold is:** a hero-collection action RPG built around space-shooter combat and base defence. | APPROVED, Rudy 8 Dec (SETTLED-2026-12-07.md, "THE GAME-WIDE REVIEW") |
| **Four pillars:** the heroes, the BASE (the reason for the fighting; give it weight), the galaxy, combat evolution. | APPROVED, same place |
| **The look: "quiet cinematic sci-fi".** World dark and cinematic; interface matte and precise; subjects (heroes, weapons, planets, buildings) richly coloured; achievements gold and spectacular. | APPROVED, same place |
| **The art carries the colour; the interface is the supporting actor.** | BUILT as a rule (SETTLED-2026-12-07.md, "THE BIG OUTSIDE REVIEW"; GAME-DESIGN.md 10.1) |
| **Five art rules:** quiet backgrounds; little panel gradient, border or glow; full-colour art; gold for primary buttons; effects are feedback, not decoration. Elements read by colour AND shape. | APPROVED, Rudy 8 Dec (game-wide review) |
| **Take the format, refuse the costume** (from reference games): take round element medallions, dark glass, a planet overview; refuse skewed shouting panels, heavy metal card frames, HUD rings as an icon style. Never copy another game's art, names or characters. | BUILT as a rule (big outside review); "never copy" is Rudy's standing rule (CLAUDE.md) |
| **Home feels like arriving at your own command station overlooking an alien world**, not a dashboard of chores. | APPROVED, Home Design Session 01 (8 Dec) |

---

## 2. The page grammar (every page)

Rudy's own principles for every page (PHONE-NOTES-2026-12-07.md, section 5): fewer competing elements, a clearer
hierarchy, more exciting unlocks, standard cards and spacing, satisfying motion on upgrades and unlocks. The older
bar for every menu (DESIGN-BAR.md: the two-second test, at most 5-7 things competing, air, show what is next, one
family, calm motion, no plain surfaces) still applies underneath.

| Rule | In short | Status and source |
|---|---|---|
| **One star per page** | The top half belongs to the hero / weapon / drone / building, on a stage, with air. Everything else is visually SECONDARY, NEVER HIDDEN: fewer competing priorities, not fewer features. | BUILT dev481 (Heroes, Weapon, Base, Drone, Forge). SETTLED-2026-12-07.md "THE PAGE GRAMMAR" + "GRAMMAR ADDENDUM". Rudy's explicit OK on the wording is not recorded: confirm in DESIGN-DECISIONS.md |
| **One info card** | Always the same shape at the bottom: name + one chip, level + bar with milestone ticks, at most three stat tiles, one "Next:" line, one gold action with its price. | BUILT dev481 (`UIStates.card`, `level_row`, `stat_tile`, `next_line`; REVIEW-kit.md) |
| **Three questions, in order** | What am I looking at? How strong is it? What is the next step and what does it cost? Anything else is one tap deeper (depth is kept, e.g. the Stats sheet). | BUILT dev481 (page grammar) |
| **Have -> get** | Every upgrade shows its value before spending: the button shows have -> get and the price. | BUILT dev481 (`UIStates.action_gets`; Base card excepted, see REVIEW-kit.md) |
| **One currency per page** | The wallet shows only the currency that page spends. | BUILT dev481 (Heroes, Base, Drone, Forge show coins only) |
| **The CURRENCY TEST** | Quoted as a price AND shown in the wallet = a currency (coins, crystals, Fuel, Star Dust, Beacon Marks, event tokens). Used by one recipe or hero = a material (parts, hero shards, Look Shards); materials appear only on pages that use them. | BUILT dev481 (`UIStates.is_currency`; SETTLED-2026-12-07.md big outside review) |
| **Never a state by colour alone** | Every state has a sign as well as a colour (table below). | BUILT dev481 (`ui_states.gd`) |
| **Only the ONE main next thing pulses** | The primary track's next node (the next stage, the next level tick of the star's bar). Every other "next" mark is a still bright outline with its "N to go". | PROPOSED (Claude's call on a kit question, SETTLED-2026-12-07.md end of "FIRST-HOUR FIXES"); check the build in the calm pass |
| **Locked content creates curiosity** | Silhouette + name + one requirement line + a peek on tap; never a bare padlock. | BUILT dev481 (`UIStates.lock_line`) |
| **Home law** | Home shows what the player can do NEXT, not everything he could do. | APPROVED in spirit by Home Design Session 01 ("campaign first, operations second", 8 Dec); rule text from the big outside review |
| **New-player growth** | On Home, systems not yet unlocked are HIDDEN, not shown locked; Home grows richer as you play. One new Home thing per stage. Inside pages, locked things stay visible as silhouettes. | APPROVED: Home Session 01 (8 Dec) and FIRST-HOUR fix (c), Rudy 7 Dec |
| **Dots are for arrivals, not availability** | One signal per thing, in one place; no dots before stage 2; a dot never survives its own visit (e.g. the Lab dots when a research finishes, not while the bench is free). | APPROVED, FIRST-HOUR fix (a), Rudy 7 Dec ("a dot never survives its visit" is in the calm pass: PROPOSED) |
| **One NEW chip a screen** | NEW chips expire after one visit (APPROVED, fix (a)). At most ONE per screen: the newer thing keeps it, the other waits. | One-per-screen PROPOSED (SETTLED-2026-12-07.md "THIRD OUTSIDE REVIEW") |
| **One unlock moment per Home visit** | Never chained; each with its one-sentence hello. | APPROVED, FIRST-HOUR fix (b), Rudy 7 Dec |
| **Hints** | Hint cards sit above the info card, close with Back or a page change; at most 3 unsolicited showings. | Fix (g) APPROVED Rudy 7 Dec; "max 3" APPROVED with the game-wide review, Rudy 8 Dec (not built yet: IMPLEMENTATION-QUEUE.md 5.01) |

**The six states** (BUILT dev481, `ui_states.gd`; REVIEW-kit.md; GAME-DESIGN.md 10.1)

| State | Looks like | Sign that is not colour |
|---|---|---|
| DONE | lit and filled | a tick |
| IN USE (equipped, on duty) | filled and WARM | the gold equipped mark (gold disc with a tick) or a gold pod-number pill |
| NEXT | an outline | "N to go" text (only the main one pulses, see above) |
| LOCKED | dark | silhouette or padlock + one requirement line |
| FINAL FORM | a gold frame | the frame itself |
| SELECTED (the thing you are viewing) | COOL light | a lit frame + a slight lift (3 px). Never looks like IN USE. When one thing is both, both signs show. |

---

## 3. Colour

**Chrome vs world light** (Luna's rule): "If it is drawn on the interface, it is palette; if it glows inside the
world, it is the world's light." In-scene lights (the next node on the Campaign arc, a picked pod's glow, the hero
platform ring) may keep the art's brighter cyan and gold. Selected still travels by frame + lift.
Status: PROPOSED (SETTLED-2026-12-07.md "THIRD OUTSIDE REVIEW"; Claude + Luna agree).

**The ONE token set: the Session set** (PROPOSED by Claude + Luna after Home Design Session 01; waits for Rudy and
ChatGPT). It replaces the reviewer's earlier palette (SETTLED-2026-12-07.md "THIRD OUTSIDE REVIEW"), which was
itself only PROPOSED and never built. Every other file quotes these values from here.

| Token | Value | Used for |
|---|---|---|
| Background | #090F19 | the ground behind everything |
| Panel | #152333 | cards, panels, sheets |
| Border | #304253 | the ONE 1 px structural border |
| Primary text | #E7EDF4 | names, numbers, labels |
| Secondary text | #9BAEC0 | quiet text, icons that are not a state |
| Primary action gold | #E4BD65 | the one main button, milestones, prices |

**State colours** (kept until the session confirms their final values; PROPOSED): Selection blue #79BBD9 (selected,
focus); Upgrade green #70C99B (gains); Warning red #D67575 (errors, unmet). Rarity colours stay, as a thin frame only.

**What the code draws today** (BUILT, `ui_kit.gd` / `ui_states.gd`; these are NOT tokens, they are what the token
switch replaces): gold `UIKit.GOLD` #FFC845; hot cyan `UIKit.CYAN`
#4FE0FF; small text `UIKit.SOFT` #8FA2BD; glass #090F1C at 93% with one thin cyan edge (30%). The hot cyan retiring
from controls is PROPOSED with the palette. BUILT 8 Dec: the nine tokens are UIKit.T_* in ui_kit.gd (REVIEW-tokens.md); Home moves onto them with Home V4.

**Decoration budget per screen** (PROPOSED, third outside review): one glow (the star's); panels flat with ONE 1 px
structural border, no outer glow; rarity colour only as a thin frame on faces and cards; coloured text only for gold
prices and actions, green gains, red missing; all other text primary or secondary; icons in secondary-text colour
unless they ARE the state; environment art only behind the star, never behind lists.

**Gold** = act now. ONE gold main button a screen; dark second rank; outline third (BUILT, `UIKit.gold_button` /
`teal_button` / `ghost_button`; CLAUDE.md). Small gold corners only on a page's main action; a disabled main action
loses its gold and its corners (BUILT, `UIStates.gold_corners`).

---

## 4. Typography

| Rule | Status and source |
|---|---|
| Oxanium 800 (`fonts/oxanium_heavy.tres`, `UIKit.title`) for titles, big numbers and main buttons; Inter 600 (`fonts/inter_text.tres`) for text. The same two in the fight. | APPROVED and BUILT (CLAUDE.md "Rules that matter"; GAME-DESIGN.md 10.1) |
| Phase 1 (visual foundation) may revisit the fonts; until Rudy approves a change, the two above stand. | OPEN |
| Three text sizes on a screen, not seven. | APPROVED (Rudy's design bar, 30 Nov; DESIGN-BAR.md rule 3) |
| Kit sizes today: main action 20 px on a 56 px button; "Next:" line 14 px. | BUILT (`UIStates.ACTION_PX`, `NEXT_PX`) |

---

## 5. Spacing and components

| Rule | Status and source |
|---|---|
| Same margins on every page: 16 px sides; equal spacing; align to a grid; cards breathe. | APPROVED (Rudy's design bar, 30 Nov; DESIGN-BAR.md rule 3) |
| ONE FAMILY: the same header, tab strip, card, chip, price, button ranks, sheet, locked state, empty state, dot and motion on every page. If two pages do one job differently, one is wrong. | APPROVED (design bar, DESIGN-BAR.md rule 5); pages moved onto the kit in dev481 (BUILT) |
| Sub-tabs, not long scrolls; pictures over words; short labels. | APPROVED, Rudy (memory "menu layout rules"; CLAUDE.md) |

**What the shared kit already provides** (BUILT; read REVIEW-kit.md before touching it; a change in `ui_states.gd`
reaches every page)

| Need | Kit piece |
|---|---|
| States | `UIStates.node`, `tick`, `equip_mark` / `equip_badge`, `lock` / `lock_line`, `draw_selected`, `draw_in_use`, `draw_final`, `frame_style` |
| Info card | `UIStates.card` (radius 22), `level_row`, `stat_tile` / `tile_row` (60 px, 52 on short phones), `next_line`, `action_gets` (56 px) |
| Rail and sockets | `UIStates.rail_skin`, `icon_button` (touch area 50), `socket_style` |
| Glass and gold | `UIStates.glass` / `glass_panel`, `gold_corners` |
| Motion tiers | `UIStates.idle`, `tap`, `achievement`, `idle_allowed` |
| Currencies | `UIStates.is_currency` |
| Page frame | `UIKit.page_header`, `wallet`, `tabs` / `sub_tabs` / `tab_pager`, `screen_title` |
| Buttons, chips | `UIKit.gold_button` / `teal_button` / `ghost_button`, `chip`, `num_chip`, `price`, `new_chip`, `locked_chip`, `element_icon` (Luna's medallion slot) |
| Sheets, pop-ups | `UIKit.sheet` / `sheet_frame` / `sheet_grip` (drawers), `dialog`, `confirm`, `toast`, `empty_state`, `next_card` |
| Surfaces | `UIKit.surface`, `page_bg`, `moment_bg`, `dim_rect` |
| Rewards | `UIKit.fly_reward`, `count_up`; the house reward moment (`moment.gd`) |

Not yet on the kit: the Research tree, the Ranks climb (REVIEW-kit.md, "Not done"). Remaining pop-ups onto
`UIKit.sheet` are open (CLAUDE.md, KNOWN OPEN 4).

---

## 6. Motion

**"The world may move; the interface stays still."** (Luna, for this bible.) Status: PROPOSED (Home Design Session 01
review by Claude + Luna).

| Tier | Rule | Status and source |
|---|---|---|
| IDLE | Only on the page's star (and the one main next thing). Slow 3-6 s cycles, low contrast; parks when the screen is left alone; stops in Battery saver and reduced motion. Buttons, cards and rails are still until touched. | BUILT dev481 (`UIStates.idle`, `IDLE_MIN_S` 3, `IDLE_MAX_S` 6) |
| INTERACTION | Quick feedback under 0.25 s. Things ease in; nothing snaps; nothing bounces forever. | BUILT (`UIStates.TAP_S`; DESIGN-BAR.md rule 6) |
| ACHIEVEMENT | 1-2 s, skippable, only for real milestones; the level-up burst is short ("achievement-lite"). Base Lv.10 gets the full gold moment, Lv.5 a small one. | BUILT (`UIStates.achievement`); Base rule APPROVED with the game-wide review |

- The feel and the numbers: MOTION-STANDARD.md (springs, tokens, the house list, sheets, kept pages). The goal is "as
  smooth as a Samsung phone" (Rudy, 3 Dec, memory "motion standard"). BUILT in phases (phase 7, the Android plugin,
  has never run on a phone).
- Reduced motion = Android "Remove animations": springs jump to their target, ambient loops stop (BUILT, `motion.gd`).
- **Home battle wallpaper:** KEEP the equipped hero flying and shooting at the current stage's enemies, with more room,
  calmer than real combat (no damage numbers, screen shake, flashes or big particles), off under Battery saver /
  reduced motion. APPROVED (Home Session 01). Today's wallpaper (`afk_wallpaper.gd`) already stops under Battery saver
  and reduced motion (BUILT); the calmer version is not built yet.
- Sound tiers matching motion tiers (silent idle, one soft tick family, one rising chime for achievements): PROPOSED
  (GAME-DESIGN.md 10.4). Nobody has listened to the game by ear yet.

---

## 7. Combat visual priority

Top wins. Friendly effects never hide a warning. APPROVED, Rudy 8 Dec (game-wide review).

| Rank | Layer |
|---|---|
| 1 | Enemy danger and attack warnings |
| 2 | The hero and his surroundings |
| 3 | Base health and incoming threats |
| 4 | Enemies and friendly attacks |
| 5 | Rewards and damage numbers |
| 6 | Environment decoration |

- No new text on the fight screen; warnings are shapes and lines (APPROVED, Rudy's standing rule; CLAUDE.md).
- To test: the hero +12% bigger on screen, same hit area (Arc first; per-hero scale for Berg / Tusk). APPROVED as a test.
- Phase 3 of the sprint designs the combat HUD and effects against this order.

---

## 8. Art rules (Luna's pipeline and the team's rules)

| Rule | Status and source |
|---|---|
| Luna paints every picture. Never redraw her art in code; code adds motion, light, particles and tints on top of her stills, never new drawings. | APPROVED, Rudy's standing rule (CLAUDE.md; GAME-DESIGN.md 10.3) |
| Art that does not match its brief goes back to Luna; never a code workaround that may look off. | APPROVED, Rudy 3 Dec (memory "art redo over workarounds") |
| Plain BLACK background; a cutter script (`tools/cut_*.gd`) keys the black, crops and scales. Briefs name exact file names and include reference pictures. | BUILT (pipeline; CLAUDE.md "Luna's art pipeline") |
| SPLIT PIECES for anything that moves: fight heroes, enemies and bosses are cut from one whole picture "at the same size and angle". Splitting hero menu poses into body + weapon (so the weapon truly hovers) is an idea. | Pieces BUILT; split poses PROPOSED (SETTLED-2026-12-07.md "IDEAS FOR RUDY" 6) |
| STATES IN CODE OVER ONE PAINTING: one painting, many states by tint (a future planet = dimmed and desaturated; cleared = full colour + warm ring; Elite = a purple-night wash). Luna paints variants only if the tint looks cheap in review. | BUILT dev481 (Campaign as planets) |
| ELEMENTS BY COLOUR + SHAPE: six round medallions, dark sci-fi metal, the element as light inside, our own sigils (no fantasy runes or gold rims). | Rule APPROVED (game-wide review); medallions in Luna's queue; code slot BUILT (`UIKit.element_icon`, `icons/el_medal_<element>.png`) |
| SILHOUETTES FOR LOCKED: a locked hero, weapon form or building is a dark silhouette made in code from the real picture. | BUILT (SETTLED-2026-12-05.md; dev481) |
| Keep the dark universe; NO repaints of the library; art that improves what exists comes first. | APPROVED, Rudy 8 Dec (game-wide review) |
| Pods: tier colour as light and small hints on dark detailed metal; never one colour all over; never toy-like. | APPROVED, Rudy 30 Nov (memory "pod look direction") |
| Evolutions keep the hero's theme and ADD pieces; palette changes are named skins (themes, never colours). | APPROVED, Rudy 6 Nov (memory) |
| Home art: nothing new required; a Patrol card painting and a horizon haze band per planet ONLY if the mockup asks. | PROPOSED (Claude + Luna, after Home Session 01) |

---

## 9. Device rules

| Rule | Status and source |
|---|---|
| Portrait, base width 480 (expand stretch), Android only, GL Compatibility. | BUILT (CLAUDE.md) |
| THE DEVICE PASS on every build: captures at 480x800 (short phone), 480x960 and 480x1100 (tall); text readable; nothing cut; drawers and scrolling work. | BUILT as a check (GRAMMAR ADDENDUM; done in REVIEW-kit.md) |
| Touch targets at least 50 units (about 48 dp; APPROVED A8 row 4). | BUILT 8 Dec (dev482): tools/dev/touch_audit.gd finds 0 under 50 on Home and 1 elsewhere (the Looks hanger, 49x50); not yet measured in dp on a phone |
| Nothing sits under the bottom bar. | BUILT as a check |
| Bottom bar: only the open tab's name shows; no big circle under it; no glow. | BUILT (commit cc129a6) and APPROVED (Home Session 01) |
| Battery saver (30 fps, lighter effects; `perf.gd`) and reduced motion stop every idle loop and the Home wallpaper; a still picture must be complete on its own. | BUILT (`motion.gd`, `UIStates.idle_allowed`) |
| No blur behind the bottom bar or pop-ups on phones (the blur read a stale copy). | BUILT (CLAUDE.md) |
| A real touch test on a real phone, beside the captures, is part of signing off a screen. | BUILT as a rule (big outside review); not yet done for most screens |
| Accessibility (contrast, text size, colour-blind safety) is Phase 4 work; "never a state by colour alone" already helps. | PROPOSED / Phase 4 |

---

## 10. Writing style

| Rule | Status and source |
|---|---|
| Short and plain. Say what a thing is for, not every rule; a short first-time hint, then let players discover. | APPROVED, Rudy 2 Dec (memory "short wording") |
| Pictures over words; no sentence where a label will do; no label where an icon is unmistakable; one short helper line at most. | APPROVED (design bar, DESIGN-BAR.md rule 2) |
| ONE SENTENCE PER SYSTEM: every mode and power path introduces itself with its purpose and reward ("Element Trials: earn shards to ascend your heroes"; "Research improves the base's tools"). | APPROVED (game-wide review, Rudy 8 Dec) |
| Counts read "4 left today", not "4/4". | PROPOSED (calm pass, third outside review) |
| One word per idea, everywhere: "Ascend" (not "Ranking up"), "Fuel" for the currency, "<Element> Essence", "Laser". | Ascend APPROVED (fix (i), Rudy 7 Dec); the rest APPROVED 3 Dec (memory "decisions 3 Dec night") |
| Player-facing English for Rudy's reports too: plain, no code words. | APPROVED (CLAUDE.md) |

---

## 11. Open for Phase 1 (to settle before Claude builds the visual standard)

1. The Session token set (section 3) and the final values of selection blue, upgrade green and warning red.
2. Retiring the hot cyan #4FE0FF on controls; whether the kit's glass edge becomes the structural border #304253.
3. "No plain surfaces" (DESIGN-BAR.md rule 7, Rudy 30 Nov) versus the matte, flat panels of the decoration budget.
   A possible reading (PROPOSED): the depth comes from the art behind the star and one quiet edge, not from panel
   gradients. Rudy decides.
4. Whether the fonts change (Inter + Oxanium stand until then).
5. "Only the one main next thing pulses" and "one NEW chip a screen": confirm, then run the calm pass with before /
   after pictures.
6. Luna's line "The world may move; the interface stays still." as the motion motto.

Sources: SETTLED-2026-12-05.md, SETTLED-2026-12-07.md, PHONE-NOTES-2026-12-07.md, FIRST-HOUR-2026-12-07.md,
GAME-DESIGN.md (10.1-10.4), OUTSTANDING-CONCEPTS.md, DESIGN-BAR.md, MOTION-STANDARD.md, REVIEW-kit.md, CLAUDE.md,
`ui_kit.gd`, `ui_states.gd`, `motion.gd`, `perf.gd`, `afk_wallpaper.gd`.
