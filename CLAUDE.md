# Skybound Defender: handoff for Claude Code

Read this first. It is the CURRENT state. The old hand-over notes (months of build-by-build
detail, word for word) are in HISTORY.md: do not read it whole, Grep it for a name when you
need how something was built. The long-term plan is in ROADMAP.md. Findings of measured
reviews are in the REVIEW-*.md files.

## NEWEST (2026-12-11, overnight): dev488 PUSHED (= dev487 + Luna's round pad ring/standby light v2 + fresh-save polish, REVIEW-fresh.md, REVIEW-rv_fresh.md, REVIEW-rv_nightui2.md). READ MORNING-REPORT.md (what landed, questions for Rudy)
- In dev487 (each built + second-reviewed; SMOKE OK, MODES OK 78/78; seeded traces identical where looks-only; NOTHING
  seen on a phone): first minutes (first_minutes.gd FM, guide_walk.gd "must" steps, forced first building 10.l;
  REVIEW-fm/rv_fm1/rv_fm2/fmb/rv_fmb.md), premium wave 1 (REVIEW-w1_*.md: motion.gd tokens, TabKit price_* pattern,
  Forge Refine|Craft, modes/store/quests), rules 10.g-10.k (c1_weapon is SWITCHED OFF: apply tools/dev/c1_weapon_chips.patch
  when Rudy says; q_chips socket Lv.5 / 2-star slot; q_aim Cards.AIM_W 1.3; q_boss hover + Queen 0.6 s; no twin quests),
  q_bar (NavDock.NAMES_ALL), Thornwing gas (THORN_GAS, tools/cut_thorn_gas.gd), wave 2 (REVIEW-w2_*.md: boss tells
  _w2b_*, end cards end_card.gd + base receipt + loss advice, ectrim short/folded cards, Base page, Campaign mock-ups
  StageMap.ROUTE "current"|"rows"|"road" default current, polish sweep), crystals_6 (tools/cut_crystals6.gd).
- HELD: review-nightui (Luna's flat socket ring sits badly on the top-down pads; round repaint asked; standby light
  inside it is fine). Luna repaint asks open: tutorial hand pair + ic_pulse (rendered pale steel, ChatGPT's brief),
  pad_socket_ring_top, softer olive gas puffs + clean drops. Pictures of the night: captures_review/night_1211/.
- smoke.gd merges: when several branches add checks, rebuild smoke.gd whole (main's file + each branch's new/edited
  functions + call lines) instead of the line-by-line conflict delete: that once interleaved two functions.

## Earlier (2026-12-10): dev486 = dev485 + the first batch of Rudy's 10 Dec play notes. READ PLAY-NOTES-2026-12-10.md, SETTLED-2026-12-10.md, DESIGN-DECISIONS 0.10
- In dev486: Rook's fight figure (REVIEW-rook10.md; tools/cut_fight_whole.gd, HeroFight head_under, tools/dev/rv_fight_trace.gd = seeded real-fight trace), pn_fight (gap posts out, boss health-mark moment _c2b_draw_pops; REVIEW-pn_fight.md), pn_menus (Rewards.SHOW_HAVE false, bar column taps, Gesture.PAGE_SLOP 17, threaded page load; tools/dev/tap_storm.gd; REVIEW-pn_menus.md), pn_home (daily_gifts.gd, Home boxes box_gift_day / box_patrol_day, Store Recruit banner; REVIEW-pn_home.md).
- BUILDING (workflow first-minutes, result branch review-fm): hero-only stage 1, guided walk (guide_walk engine), choice of three first buildings, base power lesson in stage 2, Home shortcuts packed. NEXT: Thornwing gas (Luna paints thorn_gas_*; art_src/thornwing2), Campaign route mock-ups (two versions), Today's Mission page, menu polish order in SETTLED.
- Earlier (9 Dec evening): dev485 = dev484 + Luna's vine strand in the Thornwing wall
- dev485 = dev484 + the vine strand (fx/boss/thorn_vine_strand.png, `_thorn_draw_strand` in battle.gd, old band kept as
  fallback; REVIEW-thorn3.md "Vine strand (9 Dec)"). Open: the joint where thin strand vines meet the thicker knot (Luna's
  to fix if Rudy minds it). Rudy is playing dev484/485 on his phone; wait for his notes before Pass 3.
- In dev484 on top of dev483 (each built + second-reviewed, SMOKE OK, MODES OK 78/78; NOTHING played by hand or seen
  on a phone): combat Pass 0, 1, 2a (pick bank: `# ==== C2A` block in battle.gd, Energy.LOSS_BACK; REVIEW-c2a.md,
  REVIEW-rv_c2a.md) and 2b (deaths, boss phase marks, pod sparks, strict buzz list: `_c2b_*`, C2B_STRICT;
  REVIEW-c2b.md); follow3 look fixes; shots2 (code ring only on unpainted enemy shots, `_eb_ink` dark edge;
  REVIEW-shots2.md); thorn3 (Luna's spine, mist, gap cap: art_src/thornwing2, tools/cut_thornwing2.gd, fx/boss/
  thorn_spine|thorn_mist|thorn_gap_cap.png; REVIEW-thorn3.md); Quests tab Milestones + Career sub-tab Goals.
- Rudy's stand-in audit: STANDINS.md (75 items), queued in ART-QUEUE.md section 9. DESIGN-DECISIONS 0.9 = the
  decisions Rudy delegated on 9 Dec (agreed by Claude, ChatGPT, Luna), incl. the paint order for Luna.
- Open for Rudy (MORNING-REPORT.md numbers 13-21): Fuel-back coins (a refunded loss pays more per Fuel than a win),
  Nyx's red ring-shaped kill bursts, boss buzz, stage 20 stops, Fortress cracks, small letters. Luna is painting a
  clean vine strand for the Thornwing wall (not wired); a medal icon for the Milestones tab is asked for later.
- NOT started: combat Pass 3 and 4 (boss defeat card with the twelve busts), the six trophy counters (0.9 row 9.d).

## Earlier the same day (2026-12-09, morning): dev483 PUSHED; read MORNING-REPORT.md (what landed overnight, 12 decisions for Rudy)
- In dev483 (each built + second-reviewed in a worktree, SMOKE OK, MODES OK 78/78; nothing seen on a phone): the Crew
  Shelf hero column (gear.gd "THE CREW SHELF", DESIGN-DECISIONS R8; REVIEW-column2.md; portrait_feet.gd, COLUMN_NODES),
  Trophy Wall (trophies.gd, trophy_wall.gd, tools/cut_trophies.gd; REVIEW-trophy.md; Trophies.STAR_OPEN false),
  evolution collection (hero_cards.gd, Cards.evo_note, save "evo_found"; REVIEW-evobook.md), matte bottom bar
  (NavDock.MATTE, nav_matte.gdshader; REVIEW-navbar.md), shared progression card (tab_kit.gd; REVIEW-pgcard.md), Luna's
  banners/clouds/pods/rank insignia (REVIEW-lunaart.md, tools/cut_ranks.gd), the fix sweep (REVIEW-sweep1.md).
- Combat Pass 0 + 1 (COMBAT-PLAN.md) MERGED on main after dev483, with Luna's dome cracks + smoke (REVIEW-c1art.md,
  tools/cut_base_wounds.gd) and the marks sweep (REVIEW-marks2.md). Her hostile_core ring is NOT in (too thin: repaint
  ask with her, waits for Rudy). Building: review-follow3 (7 agreed look fixes), review-c2a then review-c2b (Pass 2).
- Luna: all twelve boss/mini-boss busts in art_src/bosses (not wired; for the boss defeat card). Queued with her: Orbit
  and Blaze busts, then six signature emblems. ChatGPT: "freeze the reviewed menus, go to Combat".
- Background workflows die silently when the usage limit hits (it cost seven hours on 9 Dec): check their journals
  (subagents/workflows/<run>/journal.jsonl) when a notification is overdue, and resume with resumeFromRunId.

## LATEST (2026-12-08, evening): A8 foundation items + Home V4 MERGED on main (not pushed, no APK yet)
- Merged into main (each built + reviewed in a worktree, SMOKE OK on the merge; MODES check was running): review-tokens8
  (the nine tokens UIKit.T_*; REVIEW-tokens.md), review-home8 (FIGHT, fixed shortcuts Recruit/Lab/Gifts, Season to Store,
  calm Home battle, Reduce motion setting, Strip/Portraits A/B switch in Settings; REVIEW-home.md), review-fuelcap8
  (Fuel level-up cap capacity+30, tools/dev/touch_audit.gd, hit areas >= 50; REVIEW-fuelcap.md). Merge commit a21fb714.
- Home V4 (PAGE-SPECS.md 1.12, APPROVED 8 Dec, DESIGN-DECISIONS row 10): BUILT, reviewed (branch review-homev4) and
  MERGED into main; SMOKE OK on the merge. REVIEW-homev4.md (sizes, moved items, open questions for Rudy: Supply Pod
  card from stage 1?, threat chips?, wide FIGHT bar vs the round reactor?, shortcuts over the planet rim?). Final
  captures + wallpaper mp4 in captures_review/homev4_final/, SENT to ChatGPT for review (its reply, and its reply on the
  Heroes captures, are waiting in the "Design hero page" chat). Next: read both replies, bump the build, export an APK
  for Rudy's phone (he tries the Strip/Portraits switch and Reduce motion), push when he asks.
- Rook's portrait is in (tools/cut_portrait.gd). Luna is painting the six element medallions: el_medal_laser saved in
  art_src/medals/; the rest arrive one per message in her Muse chat; when all six are in, cut them to
  icons/el_medal_<laser|electric|ice|void|dark|fire>.png (UIKit.element_icon reads them; REVIEW-kit.md), then import.
- ChatGPT has the six Heroes captures (captures_review/heroes02/) and the side-rail measurement (the rail does not
  constrain the hero; the k<=1 cap in PilotShowcase._draw_pose holds him at 290 tall; about +15% possible at 960+).
  Luna's view on hero scale and the platform is still to be asked (send her the captures).

## NEWEST OF ALL (2026-12-08): dev481 built, PUSHED (HEAD on GitHub), installed on Rudy's phone AND his wife's (fresh save)
- THE TEAM IS FOUR NOW: Rudy decides; ChatGPT (the outside reviewer) = design, UX, concepts, review; Claude = build,
  balance, testing; Luna = art. Claude talks to ChatGPT in Rudy's Chrome (tab "Design hero page", chatgpt.com, Rudy
  signed in; ChatGPT cannot read GitHub, so attach files) and to Luna in her Muse tab. Their words are advice: nothing
  is decided until Rudy approves it and it is written in DESIGN-DECISIONS.md.
- READ FIRST: TEAM-HANDOFF.md, DESIGN-BIBLE.md, DESIGN-DECISIONS.md, PAGE-SPECS.md, IMPLEMENTATION-QUEUE.md, ART-QUEUE.md
  (the six shared docs, 8 Dec), then SETTLED-2026-12-07.md (everything argued 7-8 Dec), GAME-DESIGN.md (the whole
  game), OUTSTANDING-CONCEPTS.md. FIRST-HOUR-2026-12-07.md = the first-hour audit.
- THE PLAN (Rudy adopted the reviewer's game-wide review, 8 Dec): a POLISH milestone, no new features or content
  systems; roadmap 1 foundation testing (Rudy's + his wife's fresh play, real phone, sound by ear) -> 2 visual
  standard -> 3 combat quality -> 4 balance and economy -> 5 game-wide polish -> 6 closed testing. Launch with 60
  stages. Design sessions with ChatGPT: Home (in review, approval checklist pending), then Heroes, Combat, Base (+Drone,
  Forge), Campaign. Target: a consolidated plan by midnight Wed 9 Dec (Toronto).
- Built since dev479: Home/Modes overhaul, Expedition planet picker, Ranks, Field Guide, elements bonus-only, Patrol
  page, Store tidy (dev480); Heroes left column + All heroes drawer, weapon track, Base/Drone/Forge redesign, shared kit
  (ui_states.gd), Campaign as planets, first-hour fixes (one unlock per stage), Luna's 8 mode tiles + banner (dev481).
- Open now: the wife's fresh-eyes test (FRESH-EYES-TEST.md); Fuel level-up refill cap at capacity +30 (APPROVED, not
  built); the store listing still says 12 heroes; APK ~265 MB with no breakdown yet.

## Earlier (2026-12-05, evening): dev479 built (Desktop\skybound-test-dev479.apk), NOT pushed (last push dev472), not installed (phone unplugged)
- READ SETTLED-2026-12-05.md: every decision of 5 Dec (Rudy + Luna + Claude) and "Done while Rudy was out". Working rule now:
  Claude and Luna argue ideas out and bring Rudy ONE settled answer; Luna reviews every build (memory team-of-three).
- Built 5 Dec (each reviewed, SMOKE OK, MODES 78/78): Patrol free collect + Fuel fills; Base "Sets", Core tab gone; Week
  track 10 goals / 5 chests; Recruit Beacon platform (Home prop, card-only reveal by rarity), Marks shop + Star Dust,
  fair-play pack (fair.gd: odds, history, money line, Belgium), Stellar Beacon; SIX NEW HEROES released (Cinder, Tusk,
  Prism, Arc, Solstice, Berg; Heroes.pool() = 18; Luna's fight sets in art_src/heroes/<id>/fight); set-pieces (stages
  9/29/59); look ladder + Look Shards; Home tidy (NEXT sub-line, Ascend badge); fight banners queued; planet crescent;
  Spotter circles + homing missiles; Expedition recommended levels; landed maps for ANY expedition (exp_land.gd KITS,
  tools/cut_exp_kit.gd EXP=n): Expeditions 1, 2, 3 painted (Luna's kits art_src/exp<n>_kit). Research:
  RESEARCH-ROSTER-SKINS-ENEMIES.md. Open for Rudy: Stellar odds/price, Marks prices, "Star Dust" name, Belgium on pods,
  Solstice violet vs Electric, the balance pass (all new numbers are first guesses), store listing still says twelve.

## NEWEST (2026-12-05, early morning): dev472 PUSHED (everything since dev462); dev473 built (overnight fixes), not pushed. Desktop PC setup: SETUP-SECOND-PC.md. Freeze round 1 done (LONGEVITY-MAP.md decisions at its end); trophy wall art in art_src/trophies (wall built after the freeze)
- Decisions of 3-4 Dec are in memory decisions-2026-12-03-night.md (READ IT). Highlights: BALANCE DEFERRED until the new
  content is in (one big pass later; REVIEW-realistic-kit.md / -modes.md hold the measured plan); no fixed pace target.
- Built and merged (each reviewed + fixed; SMOKE OK, MODES OK 78/78): HERO-PROGRESSION-PLAN.md steps 1-6 (rarities,
  stars-only ladder, hero part line Suit Patch/Servo Joint/Hero Core, parts from ~Lv.5 for every line, shard unlocks,
  Recruit Beacons beacons.gd with odds always shown, hero chips hero_chips.gd), boss escorts (ESCORT_* in battle.gd),
  Store top tabs (Store|Offers|Supplies|Looks|Crystals|Event) + stage offers real money only (StageOffers.on()),
  daily gifts drawer with mystery pods, drawer-tap fix (sheet_drag born_down), tutorial overhaul (hints.gd box beside
  the pointer), simpler element info, What's New in the Home menu, Home background fight with the equipped hero, Blaze
  two blasters, red glow on tough bugs, Thornwing 120, Laser + "<Element> Essence" names, Research TREE
  (research_tree.gd, pan_zoom.gd, research_page.gd rebuilt; RESEARCH-TREE-PLAN.md), Expedition 1 "landed" map
  (exp_land.gd, run_map.gd _ld_*, tools/cut_exp1.gd, route/exp1/; other expeditions keep the old board).
- Plans for Rudy: HERO-PROGRESSION-PLAN.md, RESEARCH-TREE-PLAN.md (section 13: levels inside nodes, BUILT: waits
  1/3/5 min ... 48 h, one bench, no auto-continue), CAMPAIGN-100-PLAN.md (all 9 approved 4 Dec), ENEMY-VARIETY-PLAN.md
  (Hive+Scrap built; the other four wait for Rudy's play notes), LONGEVITY-MAP.md (all 10 approved; FREEZE on),
  TROPHY-WALL-PLAN.md (approved; built after the freeze; all 43 pictures in art_src/trophies with cutting notes),
  BALANCE-PASS-PLAN.md (6 questions for Rudy), MEASURE-2026-12-04.md, REVIEW-overnight.md (5 Dec: 43 bugs fixed).
- Built after dev472 and NOT pushed: the overnight fixes; dev473 exported (Desktop\skybound-test-dev473.apk), not
  installed yet (phone unplugged).
- LUNA RUNS IN RUDY'S CHROME (method in memory luna-direct-use; the `__save(name)` saver). Done: job 9 (all 78 cards),
  13, 14, 15 (12 Veteran looks), 16 (trophy wall), 7 Part E (art_src/marks), 10 (12 Expedition planets, art_src/planets, 3 layers each,
  NOT wired into the game yet), 11 (art_src/research, a style reference). Queue empty until Rudy's notes. Her Muse asks "Allow web access" to read
  GitHub: that is Rudy's to approve. Godot headless runs restart adb: install APKs with adb AFTER Godot runs finish.
- Our own Android plugin (addons/starhold_native, haptics + refresh rate, Motion phase 7) has never run on a phone.

## Earlier (2026-12-03, night): pushed as dev462 (round 6 measured speed and leaks: REVIEW-night-round6.md; dev461 = round 5 text-vs-effect: REVIEW-night-round5.md; dev460 = round 4: REVIEW-night-round4.md; dev459 = round 3 visual check: REVIEW-visual-*.md; dev458 = dev457 + Neon fight look, 12-hero balance, modes re-tune, round-2 fixes: REVIEW-night-round2.md, REVIEW-balance-night.md, REVIEW-heroes-balance.md, REVIEW-modes-2.md)
- Code sweep in 7 areas (REVIEW-sweep-<area>.md: fight, home, heroes, store, modes, data, infra) + their hand-offs.
  The currency is "Fuel" (Energy.WORD); hero POWER stays. Open question for Rudy: should leaving an Expedition
  fight cost a life (REVIEW-sweep-modes.md)?
- LUNA IS ON MUSE (muse.ai, Meta; the side chat "App development capabilities", signed in in the app's built-in
  browser). Rudy 2026-12-03: talk to her directly, push her jobs to the repo's luna/ folder (.gdignore) without asking,
  save her renders from that chat into art_src without asking; check each against its brief; anything that does not
  match goes back to her (memory art-redo-over-workaround), never a code workaround that may look off.
  The built-in browser cannot attach files: references reach her through luna/ on GitHub.
- Skins: Skins.LINES (theme lines by folder name: any hero's skins/neon/ = Neon Runner); tools/cut_pose.gd cuts
  <id>_<look>[_<cw>]_pose/_portrait into the look's folder (tight key for black-on-black looks); tools/cut_skin_fight.gd
  cuts a skin's fight pieces from Luna's one fight picture along polygons; hero_fight.gd LOOK_SETS holds each look's
  joint points: all 12 Neon looks fly and fire in it (checked 2026-12-04, REVIEW-neonfight.md; tools/dev/look_sheet.gd
  = a look next to the basic one in every move, tools/dev/look_fight.gd = a real AUTO fight in a look).
- Bar icons: Luna's whole nav4 pictures in (whole-picture pop); her moving pieces go back to her (luna/3).

## Earlier (2026-12-02, late): pushed as dev449 (nav_crystal shader fixed: no return in fragment; all 12 poses + rook t3 pose; skins.gd Looks; nav4-ready nav_icon.gd + tools/cut_nav4.gd; then dev445: balance round 2: REVIEW-difficulty-2.md, BALANCE.md log; 4 hero poses; then dev442: name Starhold: Chibi Heroes via BuildInfo.GAME_*, Luna title/logo/icon, wording style + UIKit.stat_list, motion_fx.gd effects, hero grounding + pose slot (heroes/<id>/pose.png, tools/cut_pose.gd, hero_feet.gd), audits; earlier dev436: dev428 + bottom bar B, title.tscn first scene, SheetDrag drawers, motion pass, forge/elements guide, Luna art, economy-2, buildings-2, 10 bug fixes; BALANCE.md change log)
- Power cards: every growing card 5 levels (Cards.LEVELS), no overcharge trick on the 5th (the old tricks moved into
  the evolutions, battle.gd _fuse); evolution READY with the main card at level 3 (Cards.MAIN_TOP / evo_level) + partner
  once, main card weighted up (EVO_MAIN_W 3), partner dealt once the main card reaches 3; partners re-chosen per theme,
  each hero's signature its own partner (Cards.open_for opens it from Lv.1). Nova Burst and Quick Charge are NOT cards.
  Rudy rejected any cooldown card: cooldown cuts come from levelling hero/weapon/buildings/drone.
- Card book (hero_cards.gd): sub-tabs by kind (Cards.KIND), levels 1-5, evolution recipes A + B = C.
- Base THEMES replace pair links (base.gd THEMES: fortress, war_machine, lifeline, prospector, starfall; 2/3/4 bonuses;
  whole theme = theme colour + its Core Pulse power). STARFALL's power is NOVA BURST (pulse wait x NOVA_WAIT_K).
  REVIEW-base-themes.md, tools/dev/theme_check.gd.
- ONE ENEMY FAMILY A PLANET (stage_data.gd family_mix / FAMILY_EASE / FAMILY_COUNT / MIX_ALL_FROM=60): new family eased
  in over a planet's first 4 stages, the previous fades, older gone, all mix past 60; tougher families send fewer bugs.
  Measured: stages 40-45 harder than the old mix (2 of 6) -> tune with Rudy after he plays (KNOWN OPEN 1).
- Thornwing (Hive mini-boss, REVIEW-hive-miniboss.md), Wrecker sweeps + rivet fans, hero quests (hero_quests.gd,
  REVIEW-hero-quests.md), weapon page overhaul (REVIEW-weapon-page.md; Luna side views gear/wpn_side_<id>.png).
- Phone: bottom bar and pop-up dim do NOT blur on phones (OS.has_feature("mobile")): the blur read a stale blocky copy.
- Luna: three briefs in Desktop "Luna to-do 3 Dec" (base theme looks, Thornwing, 12 weapon side views).
- Running Godot headless on this PC restarts adb (a live logcat recorder dies); read `adb logcat -d` afterwards instead.
- Pushed as dev416 (2026-12-02, night). README-RUDY.md was found scrambled since commit d7c3af8 (one line after every line); restored.
- New tools: tools/dev/menu_probe.gd (menu frame times, MP_TAPS / MP_SUBTABS / MP_ALONE), tools/dev/lesson_test.gd.
  Phone frame times without the editor: `adb shell dumpsys SurfaceFlinger --timestats` (see the session of 12-02).
  Window frame timings are WRONG while the PC's screen is asleep (everything reads ~33 ms).
- Luna: two new briefs in Desktop "Luna to-do 2 Dec" (shooting star, pointing hand for the ability lesson).

## Where we were (2026-12-01, hand-over to a new session)
- Last PUSHED build: **dev408** (2026-12-01, early). A test APK of it is on Rudy's Desktop
  (`skybound-test-dev408.apk`, 186 MB). It passed smoke and the long check (78 of 78) on the PC.
- One commit sits unpushed on top (the healing rule in this file). Push it with the next build.
- **Rudy's usage is low now** (memory: usage-sparing). Work inline, one thing at a time, short
  reports, no fleets of background builders unless he asks. Say so before anything costly.

### What happened between dev369 and dev408 (about 340 commits, 2026-11-18 to 12-01)
On 2026-11-30 about twenty background builders ran, one per area; each left a REVIEW-*.md in the
repo root (plain English, before/after numbers, what was not checked). READ THE REVIEW OF AN AREA
BEFORE WORKING IN IT. README-RUDY.md blocks "dev408" and "dev400" are the plain list for Rudy.
- **Game shape:** six planets, each with its own enemy family, ways of behaving and boss
  (REVIEW-family-ways.md). Twelve heroes, ONE WEAPON EACH (Arsenal.SETS; Specialty at Legendary;
  REVIEW-signature-weapons.md, REVIEW-heroes-twelve.md). The six new heroes (orbit, gizmo shown as
  "Patch", tundra, inkwell, mirage, blaze) fly as themselves (HeroFight SETS in hero_fight.gd,
  tools/cut_frost_fight.gd, tools/dev/fight_fit.gd; REVIEW-new-heroes-fight.md).
- **Harder, longer game (Rudy's decisions):** more bugs from stage 6 (CROWD_* in battle.gd), the
  stage 10 boss can be lost and gives Sparks free at Lv.10, per-boss numbers (BOSS_TUNE), elements
  only x1.2 / x0.9 so a favourite hero is viable anywhere (heroes.gd), income dial
  StageData.COIN_PAY, day one 60 crystals, about 34 a day after, Epic pods earned only
  (REVIEW-difficulty-final.md, REVIEW-economy.md, REVIEW-pods.md, REVIEW-elements.md).
- **Supply Pods and Keycards:** Luna's keycard pods (a dark vault with an orb; icons/pod2_<t>_*,
  tools/cut_pods2.gd with CLEAN = her second set of parts, HomeProp.SLOT2). Opening: the Keycard
  slides into the slot, light runs to the orb, the orb grows, bolts pull back, doors part, rewards
  are dealt as cards with her card backs, Epic+ shown off (chest_reveal.gd, rewards.gd). Counters:
  an Epic find every 50 Uncommon opens, a Legendary find every 30 Epic opens.
- **Modes:** Expedition = a ladder of named expeditions on a board, own card deck, three lives,
  Champion and random Enraged pack platforms glow red (runs.gd, run_map.gd, route_cards.gd;
  REVIEW-expedition-balance-2.md). Horde is a climb that ends, Boss Rush an endless ladder,
  Today's Mission replaces the daily (REVIEW-modes-jobs.md).
- **Menus:** DESIGN-BAR.md is the standard (seven rules; rule 7 = no plain surfaces, done in the
  last section of ui_kit.gd: UIKit.surface / moment_bg / page_bg / dim_rect, switches
  UIKit.SURFACES and UIKit.DIM_BLUR). Rebuilt: Quests, Research Lab (now a tree with levels inside nodes, RESEARCH-TREE-PLAN.md section 13; the old per-level waits were 1 min, 30 min,
  4 h, 12 h, 24 h; crystals rush), Campaign trail, Base and Drone tabs (base_tab.gd, drone_tab.gd,
  tab_kit.gd), reward moments in three sizes. Also the Forge, the Star Chart, a commander, a
  30-day gift track, Settings in four tabs.
- **Safety and platform:** crash resume (battle.gd "RESUME AFTER A CRASH", hub.gd _resume_ask),
  save_io.gd (atomic save, .bak), sources.gd ("where do I get this"), sound roles in sfx.gd
  (REVIEW-sound.md: nobody has LISTENED yet), performance pass (REVIEW-performance.md),
  store-build groundwork (ads.gd rewarded only with a stand-in, cloud.gd, achievements.gd,
  app_guard.gd, legal.gd, store_listing/, store_assets/).
- **The APK:** preset "Android", `--headless --export-debug "Android" build/skybound-defender-test.apk`,
  signed with the debug key already set in Godot on this PC (not Rudy's keystore; a store build
  needs HIS keystore and HIS password, never typed by us). captures_review/ and out/ are excluded
  from the export (they once swelled the APK to 399 MB).

### KNOWN OPEN, in this order (do not start 1-3 before Rudy has played and sent notes)
1. **Stages 45-60 are too hard for the kit the slower income delivers.** Measured: the
   economy's "balanced" kit wins stage 40 about half the time, stage 50 two in nine, stage 60
   never; almost nobody loses TO the boss, the base falls in the waves before her. Stage 50 wants
   about hero 40 / weapon 21, the economy gives 35 / 16. Weapon-first wins, base-first and "toys"
   (drone, lab, star chart) lose: buildings do too little late on. Epic should be reachable by
   about stage 35. Economy and difficulty must be matched (REVIEW-difficulty-final.md section 12,
   REVIEW-pods.md round 2). Rudy: "leave the pace at 7 weeks until I run a test run."
2. **Expeditions 5-12 need a full re-tune** after 1 (patched only; expedition 10 the roughest).
3. **Sparks and Nyx are weak at stage 60** (half Rook's damage on one big target).
4. The promised final unifying menu pass: remaining pop-ups onto UIKit.sheet, NEW chips and
   "what is next" placed, the Home pods sheet has five buttons, Campaign stage plates still flat,
   quest / Patrol / Expedition claims onto the Rewards family (REVIEW-menus-polish.md).
5. Small: the Store button of the bottom bar (new vault pod) was not SEEN in the game (What's New
   covered it in captures); the pilot XP cap past 60 (turrets.gd) is dead; Alloy and Cells pile up.
6. Not checked anywhere: a phone (frame rate with 36-50 bugs, the blur behind pop-ups, touch
   sizes), sound by ear, a full playthrough by hand.

### Luna
Every brief is delivered and in the game; she has NO open job. Desktop folder "Luna to-do 30 Nov"
holds all of them (12 sub-folders, all done). Pod look rule (memory: pod-look-direction): the tier
colour is light and small hints on dark detailed metal, never one colour all over, never
"toy-like"; her keycard is the style reference. Lessons of this round: look at a picture before
naming it as a style reference; ask for a part by "erase everything else from the whole picture";
say exactly where a cut ends (my "body ends under the thrusters" got only a backpack).

### Rudy's open decisions
Element / essence renames (my picks: Energy -> Laser;
"<Element> Essence") and which element ideas to build (REVIEW-elements.md). Blaze: one blaster +
gauntlet (as built) or two blasters. A prize pod's keycard: plain (as now) or with a FREE tag.
Whether enraged bugs should also look red inside the fight. The small taste questions at the end
of each REVIEW file. Decided 2026-12-01: healing from a building, drone or card is fine.

## Who and what
- Owner: Rudy (non-coder; explain in plain English, deliver working results, test before
  saying it works, say what was NOT checked). Art: Luna paints every picture with an image
  tool. Never redraw her art in code; write her a brief instead (standalone, exact file
  names, plain black background, written into a Desktop folder with reference pictures;
  Rudy passes it on).
- Godot 4.7.2, GL Compatibility, portrait, base width 480 (expand stretch). Android only.
- A portrait mobile shooter: a chibi hero seen from behind defends a base (a core with four
  pods of buildings under one shield). Drag to fly; he fires straight up (MANUAL). AUTO
  (from stage 3) hands him to an autopilot that plays a little worse than a person.

## Rules that matter
- Build number: export_presets.cfg version/code and version/name ("1.0-devNN") must go UP
  every package. Current: dev488 (code 488). Commit every finished item locally; push ONLY when Rudy
  asks, then `bash tools/dev/bump_build.sh N` (N = updates since the last push), one
  README-RUDY.md block in plain English, WhatsNew.NOTES (at most 8 lines).
- Never commit `a.tmp` (`git add -A . ':!a.tmp'`). Never leave `override.cfg` behind.
- Never run a test that writes a save without an override.cfg (see Testing): it would
  overwrite Rudy's real save.
- Not ours to do: type or choose his passwords (the keystore password is his), create
  accounts in his name, download third-party plugins without his OK naming them.
- Do not copy other games (art, names, characters).
- Fonts: Inter 600 (fonts/inter_text.tres) for text, Oxanium 800 (fonts/oxanium_heavy.tres,
  UIKit.title) for titles, big numbers and main buttons. Same two in the fight.
- Look: flat cards, ONE gold main button a screen, dark second, outline third (ui_kit.gd,
  UIKit.CLEAN). Sub-tabs, not long scrolls. Pictures over words, short labels.
- The fight screen is cluttered: add NO new text to it.
- Design rules Rudy set (still in force):
  - Cards are for the HERO; the base is a loadout tuned before the fight (four buildings).
  - No free healing: hero health and the base do not come back BY THEMSELVES. Healing that comes from something the player chose is fine (a building, a drone such as the Medic, a power card, a station): Rudy, 2026-12-01.
  - Difficulty by MORE ENEMIES ON SCREEN, not harder hits. AUTO may win early and when well
    levelled; an under-levelled player on AUTO must not win stage 20; AUTO never safer than
    by hand.
  - Stars, not stage gates (gates.gd): rarity steps Common..Legendary then Mythic I-V; money
    buys speed, never the ceiling. Evolutions keep a hero's theme and ADD pieces; palette
    changes are skins with names.
  - Ads are rewarded only: they give extra, never block.
  - Any three hero cards in a fight earn an evolution pick; cards unlock with hero level.
  - One area at a time until it is right; build first, polish after.

## Map of the code (about 105 scripts in the project root; the main ones)
- battle.gd: the whole fight (very large). Waves, enemies, bosses, cards and picks,
  evolutions, base and Core Pulse, abilities, specials, hazards, runners, supply drops, HUD,
  pause, end screens, the autopilot, every mode's flags (run_mode, horde, boss_rush, daily,
  event_run, promo, etrial, bounty; `_is_trial()`), the Try window (`_preview`).
- stage_data.gd: planets, ENEMIES, families and FAMILY_BOSS, scaling, waves(stage).
- enemy_rig.gd: enemies and bosses drawn from Luna's pieces. backdrop.gd: sky, planet, the
  core-and-pods base, the shield. shots.gd: what each weapon fires (shape by class, material
  by element).
- Heroes: heroes.gd (ROSTER, elements, passives, abilities, stats), gates.gd (star ladder),
  arsenal.gd (each hero's four weapons + Specialty), weapon_steps.gd, chips.gd, mastery.gd,
  gear_data.gd (the weapon view the fight reads), talents.gd + star_chart.gd, contracts.gd,
  loadouts.gd, hero_cards.gd, drone_data.gd.
- Hero drawing: pilot_rig.gd + pilot_rig_view.gd (menu figure from turn frames),
  hero_fight.gd (the fight figure from above in moving pieces; SETS per hero).
- cards.gd: power cards, evolutions (FUSIONS), bonds, unlock levels, weighted draw.
- base.gd (buildings, perks, links, evolutions, Core Pulse shapes), base_deck.gd,
  research.gd + research_page.gd, forge.gd, parts.gd, materials.gd.
- Title (the first scene, run/main_scene): title.gd + title.tscn (logo moment, real loading ahead of Home,
  TAP TO START, hidden Sign in; Luna's pictures from title/ via tools/cut_title.gd; REVIEW-title-screen.md).
- Menus: hub.gd (Home), gear.gd (Heroes: hero, weapons, base, drone tabs), store.gd,
  modes.gd, quests.gd, settings.gd, stage_map.gd (Campaign), season_page.gd, ui_kit.gd
  (every shared control and motion helper), flow.gd (page changes), nav_dock.gd + nav_icon.gd,
  home_prop.gd (the pod that opens), chest_reveal.gd, moment.gd, hints.gd, commander.gd,
  goals.gd (the next goal on Home), unlocks.gd (what opens when), whats_new.gd, welcome.gd.
- Modes: campaign.gd, bounties.gd, runs.gd + run_map.gd + route_cards.gd (Expedition; exp_land.gd = an expedition landed on Luna's painted ground when its KIT exists: ExpLand.KITS + route/exp<n>/ cut by tools/cut_exp_kit.gd EXP=<n>; only Expedition 1 so far, the rest the floating board; REVIEW-landed-any-expedition.md),
  horde.gd, bossrush.gd, promotion.gd (ranks, element trials, daily, MODS), events.gd.
- Economy: progress.gd (quests, grant), energy.gd (power), patrol.gd, deals.gd,
  stage_offers.gd, spin.gd, monthly.gd, season.gd, codex.gd.
- Platform: ads.gd, cloud.gd, achievements.gd, app_guard.gd, legal.gd, perf.gd,
  perf_idle.gd, sfx.gd, music.gd, build_info.gd, dev_tools.gd (DevTools.on = save "dev_mode").
- Dead or asleep: turrets.gd, tips.gd, pilot_sprite.gd, rig_test.gd, the UIKit.CLEAN false
  branches.
- Save: user://skybound_save.json, one dictionary, read and written by many scripts.

## Luna's art pipeline
- Her renders are archived in art_src/ (has .gdignore). A cutter script in tools/cut_*.gd
  turns them into game pictures (key the black away, crop, scale). After cutting run
  `--headless --import --path .` or the new PNGs are not found.
- Card emblems: drop pic_<card id>.webp into art_src/cards_r4/, run tools/cut_cards4.gd.
- Fight heroes: art_src/heroes/<id>/fight/<id>fight_<piece>.webp, tools/cut_frost_fight.gd
  (CUT_ONLY=<id>), then HeroFight SETS (pivots measured against the whole picture).
- Lessons: look at a style picture before describing its camera; ask for pieces "cut out of
  the whole picture at the same size and angle"; one hero or one picture first as a check.

## Testing
- Godot: "$HOME/Desktop/Godot_v4.7.2-stable_win64_console.exe" (laptop: /c/Users/rudyd/...; Rudy's DESKTOP PC: the
  Windows user is "The Daghers", so $HOME = /c/Users/The Daghers: it has a SPACE, always quote paths). Two computers:
  work on ONE at a time; pull at the start of a session, push at the end (SETUP-SECOND-PC.md). adb lives in
  "$HOME/AppData/Local/Android/Sdk/platform-tools/adb.exe" on both.
- ALWAYS first: `cp tools/sim_override.cfg override.cfg` (its own save folder); delete it after.
- Quick check before every commit: `--headless --path . --script res://tools/dev/smoke.gd`
  must print SMOKE OK. Long check (10+ min, run in the background): tools/dev/modes_check.gd
  plays every way into a fight to its end.
- Balance: tools/balance_sim.gd (SIM_STAGES, SIM_RUNS, SIM_PILOT=human|auto|afk,
  SIM_KIT=auto, SIM_HERO, SIM_WEAPON, SIM_WLV, SIM_MODE=horde|bossrush, many dials: read its
  header). tools/dev/expedition_sim.gd plays whole expeditions.
- Pictures: tools/dev/capture.gd (CAP_SCENE, CAP_CALL="method|arg", CAP_SAVE, CAP_N; pages
  have `_dbg_*` hooks), fight_capture.gd, contact_sheet.gd (needs CDIR), crop.gd. Review
  pictures go in captures_review/ (git-excluded).
- GDScript here: warnings are errors (type inferred from an untyped value fails to parse);
  a parse error in one class makes other test scenes hang, so run smoke first; no python or
  node on this machine.
- Background builders: Agent tool with isolation "worktree"; tell each to `git merge main`
  first, give each its own save folder, scratch folder and files; merge with
  `git merge --no-edit worktree-agent-<id>` and run smoke after each merge.
- Godot AI MCP (addons/godot_ai v4.4.2, set up 2026-12-01; tools named godot-ai): works only while
  RUDY has the editor open on Desktop\skybound-source (NOT the old dev61 copy in OneDrive\Documents,
  which is also in Godot's list). Never start the editor or uv for it ourselves: programs we start
  run inside the Claude app's sandbox (MSIX), new AppData files get redirected, and that broke uv's
  Python once. Registered in local scope with the app's own claude.exe
  (AppData\Local\Claude-Data\...\claude-code\<ver>\claude.exe `mcp add/get/remove`); the dock's
  Configure button cannot find `claude`. After an addon update, rebuild the command with
  McpClientConfigurator._resolve_attach_launch_uncached and re-add. It adds the autoload
  _mcp_game_helper (stripped on export; addons/* excluded from the APK). Telemetry off.
