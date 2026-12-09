# Art queue (Luna's list, in order)

**Index:** [DESIGN-BIBLE.md](DESIGN-BIBLE.md) · [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) ·
[PAGE-SPECS.md](PAGE-SPECS.md) · [TEAM-HANDOFF.md](TEAM-HANDOFF.md) · [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md)

Living document, started 8 Dec 2026 (build dev481). Owner: **Luna** (art status). Claude keeps the file names and
slots right. Rudy approves. ChatGPT reads it for the sprint's Phase 5 ("Luna's art list").

**The rule for the order:** art that IMPROVES THE EXISTING GAME comes before art that EXPANDS it. (The game-wide
review: "measure Luna's workload and prioritise art that improves the existing game"; Rudy adopted that plan on 8 Dec,
[SETTLED-2026-12-07.md](SETTLED-2026-12-07.md), last section. It also says "NO repaints of the library" and
"Luna: the queue".)

This file does not decide anything. Decisions live in [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md); the page rules in
[DESIGN-BIBLE.md](DESIGN-BIBLE.md); what Claude builds in [PAGE-SPECS.md](PAGE-SPECS.md). The full background:
[OUTSTANDING-CONCEPTS.md](OUTSTANDING-CONCEPTS.md) section D, [GAME-DESIGN.md](GAME-DESIGN.md) section 10.

## How to read a row

Two status columns:

| Column | Values |
|---|---|
| **Decision** (as in DESIGN-DECISIONS.md) | **APPROVED** (Rudy said yes; where is named), **PROPOSED** (waiting for Rudy), **BUILT** (in dev481 or the build named), **LATER** (agreed, deliberately not now) |
| **Art** | **QUEUED** (waiting its turn), **IN PROGRESS** (Luna is painting it), **DELIVERED** (render in art_src/), **WAITING ON DECISION** (do not start) |

- **Slot** = the file the game already looks for. Until the file exists, a stand-in shows; nothing breaks. After a
  cut, Claude runs `--headless --import` or the new picture is not found.
- **IN PROGRESS: none recorded on 8 Dec.** Luna sets it when she starts a piece.
- **No brief is written yet** for any 7 Dec queue item (the newest briefs are the 3 Dec jobs in `luna/` and the
  Desktop "Luna to-do 3 Dec" folder). Claude writes each brief before Luna starts it.

---

## 1. Luna's delivery rules (load-bearing)

From her notes for the reviewer (`captures_review/package/6_LUNA-ART-NOTES.md`: on Claude's PC only, captures_review/
is not on GitHub) and [CLAUDE.md](CLAUDE.md) "Luna's art pipeline".

| Rule | What it means |
|---|---|
| **Pure black background** | Every painting on plain black; the game keys the black away. Full-bleed (painted to the edges) ONLY where the brief says so: tiles, banners, planet grounds. |
| **Split what moves** | Anything the game animates comes in pieces: hero bodies, weapons and thruster flames apart; planets as body / clouds / extra; Expedition maps as ground + trail + filler + stops. |
| **States in code** | ONE painting per thing. Dimmed, desaturated, locked, the Elite purple wash, lit / dark insignia, element tints: all done by code over it. No repaints per state. |
| **Variants from the earlier picture** | Redos and variants are painted with the earlier picture as reference, so a family matches itself. |
| **Never colour alone** | Element art carries its SIGIL as well as its colour. Locked things are painted to work as silhouettes. |
| **Colour by function** | Card and icon art: frost icy blue, heals green, shields blue, and so on. |
| **Read small** | Subjects big, centred, bold, strong rim light (mode tiles at 200 px, card art ~50 px, heroes in the fight ~60 px). |
| **Checked before delivery** | Clean black, clean corners, no stray flames or smoke on separated pieces. |
| **Flag a change of ground early** | Black-keyed art assumes a DARK world behind it. The interface palette proposed on 8 Dec keeps a dark ground (#090F19), so nothing needs repainting for it. A light interface would. |
| **Redo over workaround** | A picture that does not match its brief goes back to Luna; Claude never patches it in code so it may look off, and never redraws her art in code. |
| **The world may move; the interface stays still** | Luna's line for the bible. PROPOSED 8 Dec (DESIGN-DECISIONS.md section 2). |
| **World light vs interface colour** | "If it is drawn on the interface, it is palette; if it glows inside the world, it is the world's light" (S7, third outside review). In-scene glows (a picked pod, the hero platform ring) may keep the art's own cyan and gold. |

**Pipeline:** brief (exact file names, black background, reference pictures, pushed to `luna/` on GitHub, which she
reads) -> Luna renders -> archived in `art_src/` -> a cutter in `tools/cut_*.gd` keys, crops, scales -> Claude places
it and checks it against the brief -> Luna reviews the build.

## 2. Pace (an ESTIMATE, not measured)

- About **25-35 finished simple pictures a week**; one full hero (about 50 pictures) in **1.5-2 weeks** (Luna: "about
  a week and a half"); a new planet with its family **2-3 weeks**. The team's 4 Dec estimate, never measured against
  delivered work ([OUTSTANDING-CONCEPTS.md](OUTSTANDING-CONCEPTS.md) D and E19; [GAME-DESIGN.md](GAME-DESIGN.md) 10.2).
- Allow about **25% extra for redos** ([LONGEVITY-MAP.md](LONGEVITY-MAP.md)).
- **Rough load of section 3 (still to paint):** 10 insignia + 1 portrait + 6 medallions + up to 27 building pictures
  + 1-2 platform pieces + 18 weapon final forms + 1-2 forge pictures = **about 64-66 pictures, plus Solstice v2**.
  At the estimate that is **roughly 2-3 weeks, about 3 with redos**. To be checked against her real pace.
- Luna is the team's bottleneck (OUTSTANDING-CONCEPTS E19): anything added above a row pushes everything under it.

---

## 3. NOW: the ordered queue (improves what is already in the game)

Order agreed by Claude + Luna on 7 Dec ([SETTLED-2026-12-07.md](SETTLED-2026-12-07.md), "Luna's art queue" and the
big outside review); repeated in [OUTSTANDING-CONCEPTS.md](OUTSTANDING-CONCEPTS.md) D. Rudy's 8 Dec adoption says
"Luna: the queue". Each item's code slot was built in dev480/481.

| # | What | Slot (file, size, background) | Why | Decision | Art |
|---|---|---|---|---|---|
| 1 | **Campaign banner** | `icons/mode_campaign_banner.png` 1152 x 384, cut from `art_src/modes/campaign_banner.png` (1536 x 512, full-bleed) by `tools/cut_modes.gd` | The top of the Modes page | BUILT dev481 | DELIVERED |
| 2 | **Ten rank insignia**, one style, rising grandeur | `icons/rank_<id>.png` for cadet, ensign, ace, comet, meteor, nova, pulsar, quasar, supernova, singularity. Square, on black. Size to fix in the brief (the stand-in `icons/ic_rank.png` is 96 x 96; the next rank shows BIG on the Ranks page). Lit / dark in code. | One gold chevron stands in for all ten (OC E14). Also on the profile and Home's profile icon. | PROPOSED (team-settled 7 Dec, S7 Modes 4 and 9; the Ranks page is BUILT dev480) | QUEUED |
| 3 | **Rook's portrait** | `heroes/rook/portrait.png` 256 x 256, cut from `art_src/heroes/rook/portrait.webp` (black) by `tools/cut_heroes.gd`. Same framing as his `portrait_t2` / `portrait_t3`. | He is the only hero without one; the default profile picture crops his head (OC A10) | PROPOSED (team-settled 7 Dec, S7 Home) | QUEUED |
| 4 | **Six element medallions**: round, dark sci-fi metal, the element as light inside, our six sigils; no fantasy runes, no gold rims | `icons/el_medal_<word>.png`: laser, electric, ice, void, dark, fire (the game also accepts the ids ion, scavenger, frost, void, nightmare, solar). Square, on black. Size to fix in the brief (today's `el_*.png` stand-ins are 96 x 96). | The shared kit's one element sign; every element icon on the kit's pages goes through `UIKit.element_icon` ([REVIEW-kit.md](REVIEW-kit.md)). Jumped the queue for that. | Slot BUILT; the rule APPROVED (GWR: elements by colour + shape); the medallion art PROPOSED (team, S7 big outside review; DESIGN-DECISIONS section 2) | QUEUED |
| 5 | **Solstice v2 fight pieces** (violet + blue-white accents + a clear sigil) | `art_src/heroes/solstice/fight/...`, cut by `tools/cut_frost_fight.gd CUT_ONLY=solstice`; exact pieces in the brief | Solstice is Electric but reads violet (OC B19) | Direction APPROVED 8 Dec per DESIGN-DECISIONS (game-wide review); OC B19 still lists it open | **WAITING ON DECISION**: Rudy's explicit OK to start |
| 6 | **Nine building identities + tier overlays.** Each building its own silhouette readable at 50 px, its colour in the BODY: Shield = emitter mast + bubble; Repair Bay = crane arm; Armory = turret-shaped forge; Med Bay = capsule with a lit window; Hull Plating = armoured bunker; Hangar = flat launch deck with a drone; Reactor = gyroscope; Radar = dish; Refinery = chimney + hopper. Tier II and III add antennas, plating, lights, tanks. | `base/bld_<id>_t1.png`, `_t2.png`, `_t3.png`, 192 x 192 each; ids shield_gen, repair_bay, armory, medbay, plating, hangar, reactor, radar, refinery. Source: `art_src/base2/b_<id>_t<n>.webp` (whole) or `b_<id>_t<n>_over.webp` (pieces only, same canvas as her `b_<id>.webp`), cut by `tools/cut_base2.gd CUT_ONLY=tiers`. | One picture shows at every level today (OC E14); the tier-up moment is built and shows the same picture twice. Each building ships on its own. | PROPOSED (team-settled 7 Dec, S7 Base tab; DESIGN-DECISIONS section 5). **To confirm in the Base design session:** the identity repaints vs the 8 Dec "no repaints of the library" rule. The overlays alone fit that rule. | QUEUED (overlays); repaints WAITING ON DECISION |
| 7 | **The hero platform** (1-2 pieces) | **No new slot yet.** Today the Heroes page draws Luna's stand pieces (`gear/stand_disc.png` 454 x 176, `stand_pool.png` 512 x 256, `stand_glow`, `stand_beam`, `stand_ring_a/_b`), about 340 wide (`gear.gd` STAND_W). The brief names the files; Claude adds the slot. Element colour in code. | The hero (~290 px) is the star of the Heroes page | PROPOSED (S7 Heroes page). The Heroes design session (sprint Phase 2) may shape it: brief after that session. | QUEUED |
| 8 | **Weapon final forms**: the same weapon fully upgraded (extra plating, core, glow seams). The 12 launch heroes first (rook, sparks, frost, hollow, nyx, ember, orbit, gizmo, tundra, inkwell, mirage, blaze), then the six new (cinder, tusk, prism, arc, solstice, berg). | `gear/wpn_side_<id>_final.png`: same size and angle as `gear/wpn_side_<id>.png` (longest side 1024, muzzle RIGHT, on black; cut like `tools/cut_wpn_side.gd`). Shows as a ghost at the track's end until Lv.30, then on the stage. | The gold end node of the weapon track shows nothing today (OC A7) | PROPOSED (team-settled 7 Dec, S7 Weapon page) | QUEUED |
| 9 | **The wide 3:1 forge**: two input sockets left, the chamber, an output tray right, no screen | `forge/forge_wide.png`, about 1200 x 400 on black (shown about 450 x 168). Optional second file: its own glow layer. Claude measures the socket and chamber positions after (ForgeBox.W_SOCKS / W_MOUTH). | Today a crop of her old forge stands in ([REVIEW-forge.md](REVIEW-forge.md)) | Page BUILT dev481; the 3:1 art PROPOSED (team-settled 7 Dec, S7 "FORGE"; DESIGN-DECISIONS section 5) | QUEUED |

## 4. FIXES to existing art (small; fit them in any gap)

| What | Slot | Why | Decision | Art |
|---|---|---|---|---|
| **Frost Sprayer side view shows a dark rectangle** behind its nozzle (right of the weapon) | `gear/wpn_side_frost.png` (1024 x 616), from `art_src/wpn_side/wpn_side_frost.*` | Visible on the Weapon page's stage (`captures_review/package/7_menus_dev481/08_weapon.jpg`, on Claude's PC only; IMPLEMENTATION-QUEUE.md 1.21). Claude first tries a recut (`tools/cut_wpn_side.gd CUT_ONLY=frost`, a different key); if the rectangle is in the painting, Luna redoes it. | APPROVED as a standing rule: redo over workaround (CLAUDE.md, Rudy 3 Dec) | QUEUED (recut first) |
| **Hollow's locked silhouette: a dark block at his feet** (looks like his pose's smoke drawn dark) | his pose picture, `heroes/hollow/pose.png` | Seen on the Heroes page ([REVIEW-heroes.md](REVIEW-heroes.md); OC E15). "Worth a look with Luna." | PROPOSED | QUEUED (Claude first checks code vs cut, IMPLEMENTATION-QUEUE.md 1.18; if it is the art, Luna) |

## 5. NEXT: optional slots the code already waits for (improve existing pages)

None of these is in the ordered queue. Each loads only if its file exists. Order to be set with Rudy.

| What | Slot (file, size, background) | Why | Decision | Art |
|---|---|---|---|---|
| **Heroes page rail icons** (7) | `icons/rail_<kind>.png` 128 x 128 on black for talents, stats, cards, loadout, looks, all_heroes; `icons/rail_quest_mark.png` 64 x 64. Drawn at 40 px. (Weapon uses her side views; Ability her element icons.) | Code shapes stand in ([REVIEW-heroes.md](REVIEW-heroes.md), [REVIEW-column.md](REVIEW-column.md)) | PROPOSED; the Heroes design session may change the rail | WAITING ON DECISION (after the Heroes session) |
| **Map chip icon** (Luna's trail icon) | `icons/map_chip.png`, a small square icon on black, drawn about 20 px (falls back to `q_stage`) | The "Map" chip beside the stage name on Home | PROPOSED; Home Session 01 puts the Map button in the mission card | WAITING ON DECISION (Home mockup) |
| **Drone hover pad** | `drone/hover_pad.png`, 2:1, the stand's pool layout ([drone_tab.gd](drone_tab.gd)) | The hero's stand pieces stand in | PROPOSED (S7 Drone tab). Could share a brief with #7, the hero platform. | QUEUED (optional) |
| **Hologram practice target** | `drone/target_holo.png`, square, on black | The drone shows its job on faint practice targets | PROPOSED (S7 Drone tab) | QUEUED (optional) |
| **Drone glow layers** for Scout, Striker, Warden | `drone/<id>_glow.png`, the size of the hull (e.g. `scout_hull.png` 188 x 200), light on black | Bat, Spark and Wisp have theirs; the fight already reads them | PROPOSED | QUEUED (optional) |
| **Painted burst ring** (white; tinted per element in code) | file name to set in the brief | The level-up burst on the Heroes page is code-drawn ([REVIEW-heroes.md](REVIEW-heroes.md)) | PROPOSED ("if she has time") | QUEUED (optional) |
| **Faint atmosphere rim per Campaign planet** | to set in the brief | Only if the planet-to-planet glide needs it (S7 Campaign as planets) | LATER, conditional | WAITING ON DECISION |
| **Magma lava-pool picture** for the enemy rework | to set in the brief | Magma's new behaviour (ENEMY-VARIETY-PLAN); waits for Rudy's play of planets 1-2 | Enemy variety APPROVED 4 Dec (DESIGN-DECISIONS section 6); Magma's behaviour waits for Rudy's play notes | WAITING ON DECISION |

## 6. HOME (Design Session 01, 8 Dec)

The approved Home uses art that already exists: Luna's planet paintings for the large partial planet (APPROVED 8 Dec,
H1), the Patrol and Supply Pod cards carried by their own art (APPROVED, H1), the battle wallpaper with the equipped
hero (APPROVED, H1). **Nothing new is required** (PROPOSED, Claude + Luna, DESIGN-DECISIONS section 3).

| What | Slot | Why | Decision | Art |
|---|---|---|---|---|
| **Patrol card painting** | to set in the brief, only if asked | Gives the Patrol card its own identity next to the Supply Pod card. OC D also lists "a painted Patrol header (no brief yet)" for the Patrol page. | PROPOSED: **ONLY IF the high-fidelity Home mockup asks for it** | WAITING ON DECISION |
| **Horizon haze band, one per planet** | to set in the brief, only if asked | Softens where the large planet meets the interface. May also answer OC E15: Scrap-world planets read nearly black at the top of Home. | PROPOSED: **ONLY IF the mockup asks for it** | WAITING ON DECISION |

Next step (PROPOSED, H1): the high-fidelity Home mockup, then the PAGE-SPECS.md entry (Claude) and this entry
confirmed or emptied (Luna).

## 7. LATER: art that expands the game (after sections 3-6)

| # | What | Decision | Art |
|---|---|---|---|
| 10 | **Charge Lines batch**: six sigil cells + Charged + Nova, the Hive egg, the Magma hot crack, a board frame (a re-skin per family later) | LATER: live events after launch (DESIGN-DECISIONS section 10) | WAITING ON DECISION |
| 11 | **Expedition 4-12 landed kits**, one planet per batch (ground + trail + filler + stops; `art_src/exp<n>_kit`, `tools/cut_exp_kit.gd EXP=<n>`) | APPROVED direction; 4-12 LATER (DESIGN-DECISIONS section 6) | QUEUED after the ordered queue |
| 12 | **Split hero poses** (body + weapon, so the weapon truly hovers), Rook and Sparks first, in the gaps | PROPOSED (S7 "Ideas for Rudy" 6, not approved) | WAITING ON DECISION |
| 13 | **Galactic looks** for the 12 launch heroes; a colourway a month; about 12 mode medals | LATER (DESIGN-DECISIONS section 10) | WAITING ON DECISION |
| 14 | **Each live event:** a banner, the pass track art, a themed skin | LATER (needs trusted server time first) | WAITING ON DECISION |
| 15 | **Campaign 61-100:** about 200 pictures (families, bosses, skies), months of work | LATER: launch with 60 stages (APPROVED 8 Dec) | WAITING ON DECISION |
| 16 | Comic panels; ranked cosmetics; guild banners | LATER / on hold (GWR) | WAITING ON DECISION |

## 8. DELIVERED (for the record)

| What | Where | Decision |
|---|---|---|
| 8 mode tiles + the six mode-page header bands (cut from the same paintings) | `icons/mode_<id>.png` 512 x 512, `icons/mode_<id>_scene.png` 960 x 420 (`tools/cut_modes.gd`) | BUILT dev481 |
| Campaign banner | row 1 above | BUILT dev481 |
| 12 Expedition planet paintings (body, clouds, extra) | `art_src/planets/exp_<n>_*`; used for the Expedition picker, the Campaign planets and the Home planet | BUILT dev481 |
| Expedition 1-3 landed kits | `art_src/exp<n>_kit`, `route/exp<n>/` | BUILT (dev479) |
| 43 trophy pictures | `art_src/trophies` (with cutting notes) | Waiting for code; the Trophy Wall is LATER (DESIGN-DECISIONS section 10) |

---

## 9. STAND-INS: code drawn where a picture is meant (audit of 9 Dec, Rudy's ask)

Full record with every item, where it is seen and the ask for Luna: [STANDINS.md](STANDINS.md) (S numbers below).
All rows are **WAITING ON DECISION**: the order is Rudy's, after ChatGPT and Luna have weighed in. Nothing here is
forgotten if it is not painted yet; a row leaves this section only when its picture is in a build.

| # | What | Items | State today |
|---|---|---|---|
| 9.1 | **Thornwing venom spine** (its fan and its aimed shots) | S1 | **PAINTED AND IN (thorn3, 9 Dec).** Luna's `thorn_spine_v2` (art_src/thornwing2) is cut by tools/cut_thornwing2.gd to `fx/boss/thorn_spine.png` and flies for the fan and the aimed shots: no code ring, a dark edge under it, 16 x 67 on screen. The code needle stays only as the fallback if the file is missing. REVIEW-thorn3.md |
| 9.2 | **Thornwing poison wall, overhaul** (mist tile, churn layer, vine strand, lit gap end-caps, bubbles, dissolve wisps; breathed out, gap marked while it moves) | S7, S2, S8 | **PAINTED AND IN (thorn3, 9 Dec).** Her mist (`thorn_mist_v3`) is the wall's body: two layers drifting opposite ways, her clean vine strand (`thorn_vine_strand`, 9 Dec; cut to `fx/boss/thorn_vine_strand.png`) on top in place of her 5 Dec band (REVIEW-thorn3.md "Vine strand"); her gap cap (`thorn_gap_cap_v2`) stands at each side of the gap, mirrored, thorns into the gap, in place of the black curl. Cut to `fx/boss/thorn_mist.png` and `thorn_gap_cap.png` (tools/cut_thornwing2.gd). Behaviour as shots2 (breathed out, posts for its whole life). Not painted, not asked: the churn layer, bubbles, dissolve wisps (only if Rudy wants more after seeing it). REVIEW-thorn3.md |
| 9.3 | **Hostile shot core** repaint (thick rim, short tail) AND the decision whether the ring may cover painted shots | S6, S19 | RING DECIDED BY THE TEAM AND BUILT (shots2): painted shots keep their painting with a dark edge, the code ring only on unpainted shots (today: the spine). Repaint of the ring itself now matters only for unpainted shots; Luna's first ring too thin (REVIEW-c1art.md); repaint ask written, held for Rudy's yes |
| 9.4 | **Enemy shot impacts**: goo splat, mortar hit, poison bubbles | S3, S4 | CODE ONLY: a ring and dots |
| 9.5 | **Rivet Gun homing missile** and its launch | S68 | Borrows the Scrap Dart enemy's body on a code disc |
| 9.6 | **Enemy marks**: Geode ward lines, Spark Mote streak, Booster / Healer marks, pack leader crest and front plate, Gunner shields, Champion / Enraged rings on the board | S13-S18 | CODE ONLY |
| 9.7 | **Six newest heroes, fight**: shots, hit effects, abilities, Specialty weapons (Cinder, Tusk, Prism, Arc, Solstice, Berg; hits also for Patch and Mirage); Blaze's flame fans; Tundra's ice shell; Mirage / Inkwell marks | S23-S27, S35, S36 | Code shapes of light, or old generic pictures |
| 9.8 | **Six signature card emblems** `pic_sig_<id>` + Specialty node pictures | S37, S48, S49 | Borrowed weapon picture / code star. Already promised by Luna after the busts (not painted) |
| 9.9 | **Boss defeat card** with Luna's twelve busts (`art_src/bosses`, painted, not wired) | S32 | No card, no cutter: Combat Pass 4 |
| 9.10 | **Fight props**: Missile pod missile, Guard Wing drones, supply crate, theme rims / evolved-building rings, Starfall dressed core, HUD buttons (Cards, pause), end-screen stars | S28-S31, S33, S34, S39, S56 | Borrowed pictures or code shapes |
| 9.11 | **Daily Spin wheel** | S47 | Whole wheel is code; only the prize icons are pictures |
| 9.12 | **Expedition**: painted ground for Expeditions 4-12, rover + landing spot for 2 and 3, landing clouds, Slipstream launcher | S45, S46, S60, S61, S75 | Floating board / code haze / hero flies the road |
| 9.13 | **Heroes page**: looks for the six newest heroes, red-star (Mythic) look, weapon in a look's colours, Veteran / Ceremonial fight pieces, full-bust portraits for twelve heroes | S52, S53, S69, S73, S74 (rail icons, final-form weapons, Galactic / Effects rungs are rows in section 5) | Fallbacks |
| 9.14 | **Small icons**: Fuel (a flat vector bolt), Today's Mission twists, quest rows, Research tree nodes, Home map chip, title logo in two pieces | S59, S62, S63, S70-S72 | Borrowed or generic icons |

Meant to stay code (not a queue item; listed in STANDINS.md so nobody mistakes them): warnings and target circles,
weak-point ring, boss bar, hull and shield gauges, campaign stars, research node frames, the FIGHT button.

---

## Updating this file

- **Luna** moves the Art column (QUEUED -> IN PROGRESS -> DELIVERED) and may challenge any row.
- **Claude** keeps the slots and sizes true to the code, writes each brief before work starts, and moves a row to
  section 8 when it is in a build (naming the build).
- **New art** enters here only after the decision behind it is APPROVED in DESIGN-DECISIONS.md, or as a WAITING ON
  DECISION row. A mockup is an exploration: it can ADD a row (like the two Home maybes), never remove existing art.
- **Rudy** approves the order; ChatGPT may propose changes to it in the design sessions.

**Section 9, team view (9 Dec; advice, the order is Rudy's):** both advisers put the Thornwing package first (9.1
spine, then 9.2 wall), then 9.3. Luna's sizes: spine 256 x 640 on black, pointing up, nothing thinner than 20 px;
wall = one seamless green mist tile 1024 x 512 (two copies scroll opposite ways), her existing vine pieces kept inside
it, two lit gap end-caps 256 x 256 (mirrored in code). 9.3 settled by both: the code ring only on shots with no
painting; painted shots keep their faces and get a dark edge. Luna paints nothing here before Rudy's yes.
