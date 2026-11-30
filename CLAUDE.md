# Skybound Defender: handoff for Claude Code

Read this first. It is the CURRENT state. The old hand-over notes (months of build-by-build
detail, word for word) are in HISTORY.md: do not read it whole, Grep it for a name when you
need how something was built. The long-term plan is in ROADMAP.md. Findings of measured
reviews are in the REVIEW-*.md files.

## Where we are (2026-11-30)
- Last PUSHED build: dev369 (2026-11-18). Rudy still plays that one on his phone.
- About 120 commits are UNPUSHED on local main (`git log origin/main..HEAD`). Nothing in
  them has been on a phone. They hold:
  - Three more enemy families with their bosses (Crystal planet 4, Plasma planet 5, Sentinel
    planet 6): all six planets now have their own family; every boss has a signature move,
    an entrance, a defeat, about a minute of life, a one-time trophy.
  - SIX NEW HEROES, one more per element: orbit (owl, Sniper), gizmo (raccoon, shown as
    "Patch", Collector), tundra (polar bear, Tank), inkwell (octopus, Controller), mirage
    (fox, Trickster), blaze (lion, Brawler). Luna's menu pictures are in. In a FIGHT they fly
    as a tinted stand-in of an old hero (Heroes.fight_art_id / fight_tint) until her pieces
    arrive (fight wholes approved and filed in art_src/heroes/<id>/fight/).
  - Supply Pods and Keycards replace chests and keys (texts, Luna art, the opening).
  - Expedition rebuilt as a ladder of named expeditions on a board (runs.gd, run_map.gd,
    route_cards.gd: its own card deck, three lives, an 8 h lock after a lost attempt).
  - Horde is a climb that ends (horde.gd) with a sheet; Boss Rush is an endless ladder.
  - The Forge (forge.gd) and the Star Chart (star_chart.gd) pages; a new commander
    (commander.gd) who speaks on hints and moments; a 30-day gift track (monthly.gd).
  - Motion (flow.gd veil between pages, UIKit slide / swap / pulse helpers), tap and scroll
    fixes (tap_button.gd, UIKit.tap_fix / smooth_scroll), Settings in four tabs.
  - Store-build groundwork: ads.gd (rewarded only, no network yet, a stand-in in dev mode),
    cloud.gd / achievements.gd scaffolding, app_guard.gd (back button, pause in background),
    legal.gd, perf_idle.gd (rests at 30 fps untouched), export exclude filter, icon and
    boot logo, store_listing/ paperwork, store_assets/.
  - Luna effects packs 1 and 2 in the fight; evolutions balanced per weapon class.
- 2026-11-30: fourteen background builders ran at once, one per area, each leaving a
  REVIEW-*.md (elements, expedition-balance-2, menus-polish, performance, family-ways,
  first-30-minutes, modes-jobs, difficulty-final, signature-weapons, sound, save-safety,
  heroes-twelve, fight-screens, economy). Read the review of an area before working in it.
- Luna's open work: Desktop folder "Luna to-do 30 Nov" = four briefs, 104 pictures
  (LUNA-BRIEF-new-heroes-fight-pieces.md 58, -card-pictures-6.md 13,
  -specialty-weapons-2.md 9, -new-heroes-menu.md 24). When the pieces land: cutter rows in
  tools/cut_frost_fight.gd (SETS) and a HeroFight SETS entry per hero, like the first six.
- Rudy's open decisions: app icon A (penguin, wired) or C (dragon). He builds the APK.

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
  every package. Current: dev369 (code 369). Commit every finished item locally; push ONLY when Rudy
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
  - No free healing: hero health and the base do not come back by themselves.
  - Difficulty by MORE ENEMIES ON SCREEN, not harder hits. AUTO may win early and when well
    levelled; an under-levelled player on AUTO must not win stage 20; AUTO never safer than
    by hand.
  - Stars, not stage gates (gates.gd): rarity steps Common..Legendary then Mythic I-V; money
    buys speed, never the ceiling. Evolutions keep a hero's theme and ADD pieces; palette
    changes are skins with names.
  - Ads are rewarded only: they give extra, never block.
  - Any three hero cards in a fight earn an evolution pick; cards unlock with hero level.
  - One area at a time until it is right; build first, polish after.

## Map of the code (97 scripts in the project root; the main ones)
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
