# Skybound Defender: handoff for Claude Code

Read this first. It is the CURRENT state. The old hand-over notes (months of build-by-build
detail, word for word) are in HISTORY.md: do not read it whole, Grep it for a name when you
need how something was built. The long-term plan is in ROADMAP.md. Findings of measured
reviews are in the REVIEW-*.md files.

## Where we are (2026-11-30, evening)
- Last PUSHED build: dev408 (2026-12-01, early; all of Luna's briefs are delivered and in, nothing open for her; bolts pull back since her v2 parts, tools/cut_pods2.gd CLEAN): dev400 plus the keycard pods, Luna 67, her fix pictures and one polish pass. A test APK was built from it (preset "Android", debug key). NOT seen on a phone when pushed. About 330 commits on top of dev369.
  been on a phone when it was pushed: Rudy's first test run is the next input. Wait for his notes
  before touching pace or difficulty again (his word: leave the pace until he has played).
- What dev400 holds (README-RUDY.md has the plain list): six planets with their own family and
  boss; twelve heroes, ONE WEAPON EACH (Arsenal.SETS, Specialty at Legendary), the six new ones fly
  as themselves (HeroFight SETS, tools/cut_frost_fight.gd, tools/dev/fight_fit.gd); Supply Pods and
  Keycards, a pod opens as a hand of cards (chest_reveal.gd, rewards.gd); crash resume (battle.gd
  "RESUME AFTER A CRASH", hub.gd _resume_ask); Expedition ladder with Champion and Enraged pack
  (runs.gd, run_map.gd, route_cards.gd); Horde, Boss Rush, Today's Mission; Forge, Star Chart,
  commander, monthly track; Quests, Research Lab, Campaign trail, Base and Drone tabs rebuilt
  (quests.gd, research_page.gd, stage_map.gd, base_tab.gd, drone_tab.gd, tab_kit.gd); surfaces with
  depth (end of ui_kit.gd: UIKit.surface / moment_bg / page_bg / dim_rect, switches UIKit.SURFACES
  and UIKit.DIM_BLUR); save_io.gd (atomic save, .bak); sources.gd; sound roles in sfx.gd.
- Balance as pushed: more bugs from stage 6 (CROWD_* dials in battle.gd), stage 10 boss losable,
  per-boss numbers (BOSS_TUNE), elements x1.2 / x0.9 (heroes.gd), income dial StageData.COIN_PAY,
  day one 60 crystals, pod counters 50 / 30, Epic pods earned only, Lab times 1 min .. 24 h.
- KNOWN OPEN, in this order:
  1. Stages 45-60 are too hard for the kit the slower income delivers (REVIEW-difficulty-final.md
     section 12, REVIEW-pods.md round 2). Stage 50 wants about hero 40 / weapon 21, the economy
     gives 35 / 16. Weapon-first wins, base-first and "toys" lose: buildings do too little late.
     Epic should be reachable by about stage 35. Economy and difficulty must be matched, THEN:
  2. Expeditions 5-12 need a full re-tune (patched only; REVIEW-expedition-balance-2.md addendum).
  3. Sparks and Nyx weak at stage 60 (single-target damage).
  4. The promised final unifying menu pass (remaining sheets onto UIKit.sheet, NEW chips, Home pods
     sheet, reward call sites, Back button 44 px, Campaign plates still flat).
  5. (settled 2026-12-01: the Medic drone healing is fine, see the rule below.)
- Read the REVIEW-*.md of an area before working in it (one per area, all dated 2026-11-30).
  DESIGN-BAR.md is the standard for every menu (seven rules; rule 7 = no plain surfaces).
- Luna: her keycard pod set (pod2_<t>_*, tools/cut_pods2.gd, home_prop.gd SLOT2, the unlock beat in chest_reveal.gd) and 64 more pictures are IN (REVIEW-luna-67.md, REVIEW-pods.md "The keycard unlock"). Pod look rule: tier colour as light on dark detailed metal, never one colour all over. NEXT brief to write when Rudy says: clean bolts, frames with whole corners, doors with the socket in place, richer orbs, the small flat pod icons; plus four hero turn pictures to redo. The lines below this one are older:
  new pod look (capsule / crate / orb); Rudy picks one, then a full pod brief (three colours +
  opening parts) and folder 5 "last old boxes" (on hold until then). Fight pieces and card emblems
  are DONE and in. Folder 7 (Blaze arm) is not needed any more. Still open: specialty weapons (9),
  lab and quest icons (17), menu pictures (24). Four fight pieces worth a repaint: see
  REVIEW-new-heroes-fight.md. Wanted from the Base/Drone rebuild: REVIEW-base-drone.md.
- Rudy's open decisions: app icon A (penguin, wired) or C (dragon); element / essence renames and
  which element ideas to build; Blaze one blaster + gauntlet (as built) or two blasters; small
  taste questions listed at the end of each REVIEW file. He builds the APK.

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
  every package. Current: dev408 (code 408). Commit every finished item locally; push ONLY when Rudy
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
- Menus: hub.gd (Home), gear.gd (Heroes: hero, weapons, base, drone tabs), store.gd,
  modes.gd, quests.gd, settings.gd, stage_map.gd (Campaign), season_page.gd, ui_kit.gd
  (every shared control and motion helper), flow.gd (page changes), nav_dock.gd + nav_icon.gd,
  home_prop.gd (the pod that opens), chest_reveal.gd, moment.gd, hints.gd, commander.gd,
  goals.gd (the next goal on Home), unlocks.gd (what opens when), whats_new.gd, welcome.gd.
- Modes: campaign.gd, bounties.gd, runs.gd + run_map.gd + route_cards.gd (Expedition),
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
- Godot: /c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe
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
