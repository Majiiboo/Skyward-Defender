extends SceneTree
# Smoke check (headless): loads every script in the project root and the tools, so a typo
# shows up before a build is handed over, then runs a few quick logic checks on the data
# classes (no save file is touched). Run:
#   godot --headless --path . --script res://tools/dev/smoke.gd
# Exit code 1 when anything fails.

var fails := 0

func _initialize() -> void:
	print("smoke: this PC's locale is %s" % OS.get_locale())
	Fair.locale_override = "en_US"   # (the Belgium rule reads the phone's locale: the checks run as one place, whatever this PC says)
	# every script in the root (the game) must parse and be instantiable
	var dir := DirAccess.open("res://")
	for f in dir.get_files():
		if f.ends_with(".gd"):
			var s = load("res://" + f)
			if s == null or not s.can_instantiate():
				_fail("script does not load: " + f)
	_check_energy()
	for sf in load("res://tools/dev/save_check.gd").run(true):   # the save file survives being cut, emptied, lost (save_io.gd; its own folder)
		_fail("save: " + String(sf))
	_check_gear()
	_check_attend()
	_check_monthly()
	_check_promotion()
	_check_repeat()
	_check_cards()
	_check_unlocks()
	_check_heroes()
	_check_cooldowns()
	_check_second_six()
	_check_wave1()
	_check_hero_cards()
	_check_materials()
	_check_store()
	_check_turrets()
	_check_gates()
	_check_ascend()
	_check_goals()
	_check_daily()
	_check_codex()
	_check_wing()
	_check_events()
	_check_event_loadout()
	Runs.RC_NEW = false   # the Expedition checks test an attempt from before the Expedition cards; _check_route_cards tests the new ones
	_check_runs()
	_check_base()
	_check_support()
	_check_weapons()
	_check_perks()
	_check_base_evo()
	_check_ability_ups()
	_check_links()
	_check_pulse_kinds()
	_check_season()
	_check_research()
	_check_bossrush()
	_check_spin()
	_check_contracts()
	_check_hero_quests()
	_check_base_cards()
	_check_card_pics()
	_check_welcome()
	_check_deals()
	_check_campaign()
	_check_stage_intel()
	_check_bounties()
	_check_sources()
	_check_boss_trophy()
	_check_beacons()
	_check_fairplay()   # (the beacon bundle and the fair-play pack: Marks, Star Dust, the luck payout, history, money, Belgium)
	_check_stellar()   # (the Stellar Beacon: odds, its own luck counter, no Stellar-only hero, Marks, Belgium, history, sources)
	_check_hero_chips()
	_check_works()
	_check_route()
	_check_board()
	_check_lives()
	_check_route_cards()
	_check_hints()
	_check_hero_fight()
	_check_weapon_classes()
	_check_mastery()
	_check_weapon_steps()
	_check_weapon_pictures()
	_check_weapon_reset()
	_check_specials()
	_check_chips()
	_check_four_weapons()
	_check_store2()
	_check_talents()
	_check_scrap()
	_check_magma()
	_check_crystal()
	_check_plasma()
	_check_sentinel()
	_check_brains()
	_check_styles()
	_check_spotters()
	_check_set_pieces()
	_check_etrials()
	_check_mods()
	_check_menu_pass()
	_check_bugfix_dec2()
	_check_sweep_modes()
	_check_sweep_data()
	_check_rec_level()
	_check_fire_rule()
	_check_title()
	_check_skins()
	_check_look_ladder()
	_check_nav4()
	_check_fight_sweep()
	_check_sweep_heroes()
	_check_infra()
	_check_night_round2()
	_check_night_round4()
	_check_night_round5()
	_check_hero2_review()
	_check_gameplay_polish()
	_check_motion_core()
	await _check_forge_guide()   # (it waits two frames for the Forge page to build itself)
	await _check_home_sweep()    # (after it: Home is built on a test save and needs a few frames)
	await _check_home_tidy()     # (Home and the Heroes page on an ascend-ready save: waits for both to build)
	await _check_heroes_page()   # (the Heroes page itself: it waits for the page to build too)
	await _check_weapon_page()   # (the weapon page: stage, sockets, track, Preview, Specialty; waits for the page too)
	await _check_store_page()    # (it too waits for the Store page to build itself)
	await _check_beacon_platform()   # (the Beacon Platform, Home's beacon, the Store link, Recruit: waits for the pages too)
	await _check_fairplay_page()   # (the Marks shop, the odds sheet rules, History, the money line, the Belgium foot)
	await _check_stellar_page()   # (the Platform's two doors, the Stellar odds tab, a Stellar open)
	await _check_hero_chip_drawer()   # (the hero chip drawer on the Heroes page: waits for the page too)
	await _check_fx5_prep()      # (draws the four heroes' shots for real: waits two frames)
	_check_fx6_prep()
	await _check_ad_stand_in()   # (the tree runs by then; waits one stand-in ad, about 1.7 s)
	await _check_motion_preview_rest()
	await _check_sheet_opening_touch_live()
	await _check_supplies_page()   # (the one Supplies page: waits for the Store page to build)
	await _check_store_numbers()   # (pack amounts in full with a comma: waits for the Store page too)
	_check_pn_research_done()
	await _check_card_jump()   # (the card book jump: waits for the ring and the sheet, about 2 s)
	await _check_core_tab_and_subswipe()   # (phone notes 3 and 6, 2026-12-04)
	await _check_home_afk()      # (the far fight behind Home: never frozen, never shooting at nothing; one frame)
	await _check_heroes_roster_and_forge_tab()   # (phone notes 4 Dec, items 5 and 7: waits for the Heroes page to build)
	_check_research_levels()   # (levels inside nodes, RESEARCH-TREE-PLAN.md section 13, Rudy 2026-12-04)
	_check_research_levels_review()   # (review of the levels: whole gain under every node, pips at every zoom)
	await _check_fz_chores()   # FEWER DAILY CHORES + WEEKLY TRACK (LONGEVITY-MAP.md item 7; waits for the Store and Quests pages)
	await _check_fz_chores_fixes()   # REVIEW OF ITEM 7 (REVIEW-fz-choresfx.md): weekend-sized goal, one packs dot, weekly in "where to find it"
	await _check_week_track()   # THE WEEK TRACK (Rudy 2026-12-05: 10 goals, 5 chests on a straight bar; REVIEW-week-track.md)
	_check_fz_promises()   # FREEZE: keep the promises (LONGEVITY-MAP.md item 3, REVIEW-fz-promises.md)
	_check_fz_promisesfx()   # FREEZE: keep the promises, fixed after review (REVIEW-fz-promisesfx.md)
	_check_fz_modes()   # (HORDE AND BOSS RUSH GROW WITH YOU, LONGEVITY-MAP.md item 5)
	_check_fz_modes_fixes()   # (fixed after review: same-start time tie-break, waves fought, stage 12-19 scale, veteran cards)
	# ---- HEAT (freeze item, heat.gd, REVIEW-fz-heat.md) ----
	await _check_heat()
	# ---- end HEAT ----
	_check_fz_rotation()   # FREEZE item 4: a signature of his own, catch-up, the weekly spotlight (REVIEW-fz-rotation.md)
	_check_fz_rotationfx()   # FREEZE item 4, fixes after review (REVIEW-fz-rotationfx.md)
	_check_core_tap()   # CORE TAP (LONGEVITY-MAP.md, REVIEW-fz-core.md): one tap, two timers, no drag, the twin, the theme taste
	_check_core_tap_review()   # CORE TAP review fixes (REVIEW-fz-core.md "Fixed after review")
	_check_fz_integrated()   # FREEZE INTEGRATION (REVIEW-fz-integrated.md): the seven branches working together
	_check_overnight_fight()   # OVERNIGHT FIGHT FIXES (REVIEW-overnight-fight.md): Evasive vs escort dives, the Heat sky ceiling, the re-teach under AUTO
	await _check_overnight_heroes()   # OVERNIGHT HEROES (REVIEW-overnight-heroes.md): anomaly hero chips, roster dot, chip buy refresh
	await _check_ov_research()   # OVERNIGHT RESEARCH fixes (REVIEW-overnight-research.md)
	await _check_overnight_economy()   # OVERNIGHT ECONOMY FIXES (REVIEW-overnight-economy.md)
	await _check_overnight_menus()   # OVERNIGHT MENUS (REVIEW-overnight-menus.md): fixes of the menus review
	# ---- OVERNIGHT MODES (REVIEW-overnight-modes.md) ----
	await _check_overnight_modes()
	# ---- end OVERNIGHT MODES ----
	_check_overnight_save()   # OVERNIGHT: SAVE (REVIEW-overnight-save.md): weapon reset refunds, resumed Heat, old Lab runs, dev mode keeps nothing
	# ---- OVERNIGHT UI (REVIEW-overnight-ui.md) ----
	await _check_overnight_ui()
	# ---- end OVERNIGHT UI ----
	await _check_second_look()   # SECOND LOOK (REVIEW-overnight.md "Second look"): the overnight fixes' slips
	# ---- PHONE NOTES 5 DEC, ITEMS 1-2 (HOME): no Welcome back sheet, no What's New pop-up; red dots instead ----
	await _check_pn5_home()
	# ---- end PHONE NOTES 5 DEC HOME ----
	await _check_exp1_trails()   # EXPEDITION 1 TRAILS (REVIEW-exp1-trails.md): trails follow the real links, filler off them
	await _check_landed_kits()   # ANY EXPEDITION LANDS (REVIEW-landed-any-expedition.md): a kit per expedition, Expedition 1 unchanged
	await _check_drone_tab()   # DRONE TAB (SETTLED-2026-12-07.md, REVIEW-drone.md): one screen, sockets + live drawer, the strip
	# ---- PHONE NOTES 5 DEC HOME, FIXED AFTER REVIEW: the Modes dot rule, the counters never run backwards ----
	await _check_pn5_home_fx()
	# ---- end PHONE NOTES 5 DEC HOME FIXES ----
	# ---- PHONE NOTES 5 DEC #12 (Modes > Campaign card) ----
	await _check_pn5_campaign_card()
	# ---- end PHONE NOTES 5 DEC #12 ----
	# ---- PHONE NOTE 7 (PHONE-NOTES-2026-12-05.md): the Base's LEVEL UP = the hero page's ----
	await _check_pn7_base_level_btn()
	# ---- end PHONE NOTE 7 ----
	# ---- PHONE NOTE 7 FIX: only the coin is tinted on the gold LEVEL UP ----
	_check_pn7_part_colours()
	# ---- end PHONE NOTE 7 FIX ----
	# ---- PN5B PATROL: collect any time (free, not counted), two Fuel fills a day (REVIEW-pn5b-patrol.md) ----
	await _check_pn5b_patrol()
	# ---- end PN5B PATROL ----
	# ---- PATROL PAGE: Patrol is its own page (patrol_page.tscn; SETTLED-2026-12-07.md, REVIEW-patrol.md) ----
	await _check_patrol_page()
	# ---- end PATROL PAGE ----
	# ---- PHONE NOTES 5 DEC, TASK B: Base "Themes" -> "Sets", the Core tab gone (its pulse a row on Loadout) ----
	await _check_pn5b_base_sets()
	# ---- end PHONE NOTES 5 DEC, TASK B ----
	# ---- BASE TAB 7 DEC: the deck the star, three looks a building, the four-row pod card (REVIEW-base.md) ----
	await _check_base_tab_7dec()
	# ---- end BASE TAB 7 DEC ----
	# ---- FIGHT TOP: announcements take turns, the planet at the top of the Campaign sky (REVIEW-fight-top.md) ----
	_check_fight_top()
	# ---- end FIGHT TOP ----
	# ---- HOMELOOK (7 Dec Home notes 1, 2, 9, 15, 16: Home planet, no code rocks, still pod, beacon glow, What's New timeline) ----
	_check_homelook()
	# ---- end HOMELOOK ----
	_check_elements_7dec()   # ELEMENTS 7 DEC (REVIEW-elements.md "7 Dec"): no "weak here", the simple sheet, the Field Guide
	# ---- HOMEINFO: 7 Dec Home notes 6, 7, 10-14 (REVIEW-homeinfo.md) ----
	await _check_homeinfo()
	# ---- end HOMEINFO ----
	# ---- CAMPAIGN 7 DEC (REVIEW-campaign.md): the Map chip, the story once, no hero, planet boxes, bounties ----
	await _check_campaign_7dec()
	# ---- end CAMPAIGN 7 DEC ----
	# ---- EXPED 7 DEC: Expedition Back -> Modes, Leave -> the board, the planet picker (REVIEW-exped.md) ----
	await _check_exped_picker()
	# ---- end EXPED 7 DEC ----
	await _check_modes_overhaul()   # MODES OVERHAUL (SETTLED-2026-12-07.md Modes 1-6, REVIEW-modes.md)
	await _check_store_7dec()   # STORE 7 DEC (SETTLED-2026-12-07.md Store, REVIEW-store.md)
	# ---- HEROES PAGE 7 DEC (SETTLED-2026-12-07.md HEROES PAGE, REVIEW-heroes.md) ----
	await _check_heroes_page_7dec()
	# ---- end HEROES PAGE 7 DEC ----
	# ---- COLUMN: the Heroes page's left column, one right rail, the All heroes drawer (REVIEW-column.md) ----
	await _check_heroes_column()
	# ---- end COLUMN ----
	# ---- FORGE 7 DEC: one page, READY NOW / REFINE / CRAFT, the short wide stage (REVIEW-forge.md) ----
	await _check_forge_7dec()
	# ---- end FORGE 7 DEC ----
	# ---- KIT: the shared kit pass (ui_states.gd, REVIEW-kit.md) ----
	_check_kit()
	# ---- end KIT ----
	print("SMOKE %s  (%d failures)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)

# PHONE NOTES 5 DEC HOME, FIXED AFTER REVIEW. (1) The Modes dot stays until a Mission step is WON (a lost fight records
# no step), like the card's NEW TODAY; the event half clears on any fight. (2) A come-back gift held behind a moment:
# the 2-second tick repainted the full totals behind it, then the fly started from the total less the gift, so the
# counters fell by the gift and counted back up. Now the counters show the wallet without the gift until it lands.
func _check_pn5_home_fx() -> void:
	var hub_s: GDScript = load("res://hub.gd")
	var dev0: bool = DevTools.on
	DevTools.on = false
	var now := int(Time.get_unix_time_from_system())
	# 1. the Modes dot: a lost Mission fight leaves it; the first won step clears it
	var lost := {"stage_unlocked": 20, "coins": 0, "event": {"week": Events.week(), "points": 5, "claimed": 0}}
	var got: Dictionary = Promotion.daily_finish(lost, false, 0.0, 0.0)
	_expect(int(got.steps) == 0 and Promotion.daily_steps_taken(lost) == 0 and bool(hub_s.home_marks(lost).NavModes), "pn5 home fx: a lost Mission fight records no step, the Modes dot stays")
	var won := lost.duplicate(true)
	won["mission"] = {"day": Promotion.day(), "steps": 1, "last": -1, "streak": 0}
	_expect(not bool(hub_s.home_marks(won).NavModes), "pn5 home fx: the first won step (event points in) clears the Modes dot")
	# 2. the come-back gift behind a moment: the counters never show more, then less
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 20, "selected_stage": 19, "coins": 1000, "crystals": 50, "energy": Energy.MAX, "energy_t": now,
		"hints_on": false, "last_seen": now - 2 * 86400, "seen_build": BuildInfo.BUILD, "tips": ["calendar"]})
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 3:
		await process_frame
	hub._dbg_moment(String(Unlocks.UNLOCKS.keys()[0]))   # a moment takes the visit before the gift flies (0.8 s)
	await create_timer(1.0).timeout
	hub._on_power_tick()   # (the 2-second tick, behind the moment: the save already holds the gift)
	hub._on_energy_changed()
	var cb: Button = hub._find_button(hub, "CoinButton")
	var xb: Button = hub._find_button(hub, "CrystalButton")
	var sv := Progress.read()
	_expect(int(sv.coins) == 1600 and int(sv.crystals) == 54, "pn5 home fx: the gift is in the save (coins %d)" % int(sv.coins))
	_expect(cb != null and xb != null and cb.text == hub._fmt(1000) and xb.text == hub._fmt(50), "pn5 home fx: behind the moment the counters show the wallet without the gift (%s / %s)" % [cb.text if cb else "?", xb.text if xb else "?"])
	var mom: Node = hub.get_node_or_null("Moment")
	_expect(mom != null, "pn5 home fx: the test moment is open")
	if mom != null:
		mom.queue_free()
	var low := 1 << 30
	for i in 60:   # 0.5 s wait, the fly and the count: about 2.5 s
		await create_timer(0.05).timeout
		if cb != null and is_instance_valid(cb):
			low = mini(low, int(cb.text.replace(",", "").replace(".", "").replace(" ", "")))
	_expect(low >= 1000, "pn5 home fx: the coin counter never fell below the wallet before the gift (lowest %d)" % low)
	_expect(cb != null and cb.text == hub._fmt(1600) and xb.text == hub._fmt(54) and (hub.get("_gift_hold") as Dictionary).is_empty() and not bool(hub.get("_gift_flying")), "pn5 home fx: the gift landed, the counters follow the save again (%s)" % (cb.text if cb else "?"))
	hub._on_energy_changed()
	_expect(cb != null and cb.text == hub._fmt(1600), "pn5 home fx: a repaint after the landing shows the full wallet")
	hub.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0

# PHONE NOTES 5 DEC, ITEMS 1-2 (Rudy, PHONE-NOTES-2026-12-05.md): the WELCOME BACK sheet is gone (it listed too much):
# everything it listed lights its own Home entry in the house red dot (hub.gd home_marks), and the come-back gift is
# still paid, flown to the counters. WHAT'S NEW never pops up by itself: a dot on the menu button (and its row) while
# unseen, cleared by opening it.
func _check_pn5_home() -> void:
	var hub_s: GDScript = load("res://hub.gd")
	var dev0: bool = DevTools.on
	DevTools.on = false
	var now := int(Time.get_unix_time_from_system())
	var STORE = load("res://store.gd")
	# 1. every thing the sheet listed lights its Home entry, and clears once it is dealt with
	var busy := {"stage_unlocked": 20, "coins": 0}   # nothing taken: free pod, free spin, mission, event week all new
	var m: Dictionary = hub_s.home_marks(busy)
	_expect(bool(m.ChestButton), "pn5 home: a free pod lights the Pods button")
	_expect(bool(m.NavStore) and bool(m.GiftsButton) == bool(Progress.attention(busy).store), "pn5 home: the free spin / gift lights the Store (and Gifts follows the Store's gift rule)")
	_expect(bool(m.NavModes), "pn5 home: a mission with no step won today / an event week with no points lights Modes")
	_expect(bool(m.ResearchButton) == Research.wants(busy) and bool(m.SeasonButton) == Season.claimable(busy) and bool(m.NavQuests) == bool(Progress.attention(busy).quests), "pn5 home: the Lab, Season and Quests dots follow their own rules")
	var at: Dictionary = Progress.attention(busy)
	at["patrol"] = true
	at["quests"] = true
	var m2: Dictionary = hub_s.home_marks(busy, at)
	_expect(bool(m2.PatrolButton) and bool(m2.NavQuests) and bool(m2.DailyButton), "pn5 home: Patrol loot lights Patrol, quests to claim light Quests")
	var calm := {"stage_unlocked": 20, "coins": 0, "seen_build": BuildInfo.BUILD, "attend": {"day": 2, "last": Progress.today()},
		"spin": {"day": Spin.day(), "used": 1}, "mission": {"day": Promotion.day(), "steps": 1, "last": -1, "streak": 0},
		"event": {"week": Events.week(), "points": 1, "claimed": 0},
		"store_free": {"chest_u": now, "pack_daily": now, "pack_weekly": now, "pack_monthly": now}}
	var mc: Dictionary = hub_s.home_marks(calm)
	_expect(not bool(mc.ChestButton) and not bool(mc.NavModes) and not bool(mc.GiftsButton) and not bool(mc.MenuButton), "pn5 home: taken pod, spin, gift, a started mission and event, seen notes: no dots (%s)" % str(mc))
	_expect(not bool(mc.NavStore), "pn5 home: nothing free left in the Store: no Store dot (%s)" % str(STORE.tab_dot_list(calm)))
	var news := calm.duplicate(true)
	news["seen_build"] = "dev1"
	_expect(bool(hub_s.home_marks(news).MenuButton) and not bool(hub_s.home_marks({"stage_unlocked": 1, "seen_build": "dev1"}).MenuButton), "pn5 home: unseen notes light the menu button (not before stage 2)")
	# 2. the sources: no sheet left, no pop-up of What's New, no mark on opening Home
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	var wsrc := FileAccess.get_file_as_string("res://welcome.gd")
	_expect(not hsrc.contains("Welcome.show(") and not wsrc.contains("func show(") and not wsrc.contains("func items(") and not hsrc.contains("_dbg_welcome"), "pn5 home: the Welcome back sheet is gone")
	var rdy := hsrc.substr(hsrc.find("func _ready("), hsrc.find("const FROST :=") - hsrc.find("func _ready("))
	_expect(rdy.length() > 100 and not rdy.contains("WhatsNew.show(") and not rdy.contains("WhatsNew.mark("), "pn5 home: opening Home neither shows nor marks What's New")
	# 3. Home itself: two days away on an old build: no sheet, the gift paid, the dots lit; What's New clears its dot
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 20, "selected_stage": 19, "coins": 1000, "crystals": 50, "energy": Energy.MAX, "energy_t": now,
		"hints_on": false, "last_seen": now - 2 * 86400, "seen_build": "dev1", "tips": ["calendar"]})
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 4:
		await process_frame
	await create_timer(1.2).timeout
	var sheets := 0
	for n in root.find_children("*", "", true, false):
		if n.has_meta("slider") and n.has_meta("panel") and not n.has_meta("closing"):
			sheets += 1
	var sv := Progress.read()
	_expect(sheets == 0, "pn5 home: no sheet pops up on opening Home (%d)" % sheets)
	_expect(int(sv.coins) == 1600 and int(sv.crystals) == 54 and int(sv.last_seen) >= now, "pn5 home: two days away still pay the gift (coins %d, crystals %d)" % [int(sv.coins), int(sv.crystals)])
	_expect(String(sv.get("seen_build", "")) == "dev1", "pn5 home: opening Home does not mark What's New seen")
	var mb: Button = hub._find_button(hub, "MenuButton")
	var pods: Button = hub._find_button(hub, "ChestButton")
	_expect(mb != null and mb.get_node_or_null("Dot") != null, "pn5 home: the menu button wears a dot while What's New is unseen")
	_expect(pods != null and pods.get_node_or_null("Dot") != null, "pn5 home: the Pods button wears a dot for the free pod")
	_expect(hub._nav_btn("NavModes").get_node_or_null("Dot") != null, "pn5 home: the Modes tab wears a dot for today's mission")
	hub._menu_popup()
	await process_frame
	var row_dot := false
	var drop: Node = hub.get_node_or_null("MenuDrop")
	if drop != null:
		for b in drop.find_children("*", "Button", true, false):
			if (b as Button).text == WhatsNew.TITLE:
				row_dot = b.get_node_or_null("Dot") != null
	_expect(row_dot, "pn5 home: the menu's What's New row wears the dot too")
	if drop != null:
		UIKit.dialog_close(drop as Control)
	WhatsNew.show(hub)
	hub._on_energy_changed()
	await process_frame
	var md: Node = mb.get_node_or_null("Dot") if mb != null else null
	_expect(String(Progress.read().get("seen_build", "")) == BuildInfo.BUILD and (md == null or md.is_queued_for_deletion()), "pn5 home: opening What's New marks it seen and clears the menu dot")
	hub.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0

# THE STORE PAGE (sweep 2026-12-02, REVIEW-sweep-store.md): the daily gift and the 30-day track are two cards, and
# the page has ONE gold thing at a time: today's gift first, then a waiting 30-day prize, then a pod's OPEN
func _check_store_page() -> void:
	var keep := Progress.read()
	var STORE = load("res://store.gd")
	var s := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 500, "hints_on": false, "tips": ["calendar"],
		"attend": {"day": 4, "last": Progress.today() - 1}, "month": {"n": 13, "owed": [7]}, "materials": {"key_u": 3, "key_e": 2},
		"store_free": {"chest_u": int(STORE.now_s())}}
	Progress.write(s)
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	await process_frame
	await process_frame
	var page: VBoxContainer = st.get("_page")
	var gift := page.get_node_or_null("GiftCard")
	var month := page.get_node_or_null("MonthCard")
	# (2026-12-03, REVIEW-gifts.md: ONE card, today's gift and the next days; the 30 days live in a drawer)
	_expect(gift != null and month == null, "Store: one Daily gifts card, no 30-day track card on the page")
	var golds := _gold_buttons(page)
	_expect(golds.size() == 1 and gift != null and gift.is_ancestor_of(golds[0]), "Store: today's gift is the one gold thing (%d gold)" % golds.size())
	s["attend"] = {"day": 5, "last": Progress.today()}   # today's gift taken: the gold moves to the waiting prize
	Progress.write(s)
	st.set("d", Progress.read())
	st.call("_fill")
	await process_frame
	golds = _gold_buttons(page)
	_expect(golds.size() == 1 and String(golds[0].name) == "MonthPrize7", "Store: gift taken, the day-7 prize is the gold thing (%s)" % str(golds.map(func(b): return b.name)))
	s["month"] = {"n": 13, "owed": []}   # nothing waits: the first pod with a Keycard says OPEN in gold, the next one not
	Progress.write(s)
	st.set("d", Progress.read())
	st.call("_fill")
	await process_frame
	golds = _gold_buttons(page)
	_expect(golds.size() == 1 and String(golds[0].text) == "OPEN", "Store: then the first pod's OPEN, and only it (%d gold)" % golds.size())
	# ROUND 2 OF THE 30 DAYS (giftsfix): the 7-day week runs on across rounds (30 is not a multiple of 7), so the big
	# daily gift lands on other days; the mystery pods follow it. Round 2 with the week at its day 3: days 5, 12, 19,
	# 26 (big gift) and 7, 14, 21, 30 (prizes) are pods, day 28 (the day-2 gift) is named
	s["attend"] = {"day": 3, "last": Progress.today() - 1}
	s["month"] = {"n": 30, "owed": []}
	Progress.write(s)
	st.set("d", Progress.read())
	st.call("_fill")
	st.call("_gifts_drawer")
	await process_frame
	var dr2: Node = st.get_node_or_null("GiftsDrawer")
	var r2_ok := dr2 != null
	var r2_pods: Array = []
	if dr2 != null:
		for k in range(2, 31):
			var c: Node = dr2.find_child("GiftDay%d" % k, true, false)
			if c == null:
				r2_ok = false
				continue
			if String((c as Control).tooltip_text) == "":
				r2_pods.append(k)
		dr2.name = "GiftsDrawerOld"
		dr2.queue_free()
	_expect(r2_ok and r2_pods == [5, 7, 12, 14, 19, 21, 26, 30], "Store: round 2, the mystery pods follow the big daily gift (pods on %s)" % str(r2_pods))
	await process_frame
	# a mystery pod never opens a lone small gift: round 2 day 28 (the day-2 gift) is a plain claim, day 1 with the
	# week's day 7 opens a pod
	s["attend"] = {"day": 2, "last": Progress.today() - 1}
	s["month"] = {"n": 27, "owed": []}
	Progress.write(s)
	st.set("d", Progress.read())
	st.call("_claim_today")
	var pod28 := false
	for c in st.get_children():
		if c is ChestReveal.Opening:
			pod28 = true
			c.name = "OldOpening"
			c.queue_free()
	s["attend"] = {"day": 7, "last": Progress.today() - 1}
	s["month"] = {"n": 30, "owed": []}
	Progress.write(s)
	st.set("d", Progress.read())
	st.call("_claim_today")
	var pod1 := false
	for c in st.get_children():
		if c is ChestReveal.Opening and not c.is_queued_for_deletion():
			pod1 = true
			c.queue_free()
	_expect(not pod28 and pod1, "Store: round 2, day 28's small gift is not a pod, the big gift on day 1 is (28: %s, 1: %s)" % [pod28, pod1])
	await process_frame
	# THE 30-DAY DRAWER (REVIEW-gifts.md): days 7, 14, 21, 28 and 30 are mystery pods (nothing named), the rest say
	# what they pay; claiming day 7 opens a pod and pays exactly what it always did
	s["attend"] = {"day": 7, "last": Progress.today() - 1}
	s["month"] = {"n": 6, "owed": []}
	Progress.write(s)
	st.set("d", Progress.read())
	st.call("_fill")
	st.call("_gifts_drawer")
	await process_frame
	var dr: Node = st.get_node_or_null("GiftsDrawer")
	var hidden := true
	var named := true
	if dr != null:
		for k in range(8, 31):
			var c: Node = dr.find_child("GiftDay%d" % k, true, false)
			if c == null:
				named = false
				continue
			var myst: bool = k % 7 == 0 or k == 30
			if myst and String((c as Control).tooltip_text) != "":
				hidden = false
			if not myst and String((c as Control).tooltip_text) == "":
				named = false
	_expect(dr != null and hidden and named, "Store: the 30-day drawer hides days 7/14/21/28/30 behind a pod and names the rest")
	var c0 := int(Progress.read().get("coins", 0))
	st.call("_claim_today")
	var s2 := Progress.read()
	var want := int(Progress.ATTEND[6].coins) + int(Monthly.KEYS_REWARD.coins)
	_expect(int(s2.get("coins", 0)) - c0 == want and Monthly.state(s2).owed.is_empty() and int(Monthly.state(s2).n) == 7,
		"Store: day 7 opens as a pod and pays as before (+%d coins, got +%d, the prize taken)" % [want, int(s2.get("coins", 0)) - c0])
	st.queue_free()
	Progress.write(keep)
	await create_timer(0.5).timeout
	await process_frame

# the buttons of `n` that wear the gold fill (UIKit.gold_button, today's gift cell, a gold prize)
func _gold_buttons(n: Node) -> Array:
	var out: Array = []
	for c in n.find_children("*", "Button", true, false):
		var b := c as Button
		if b.has_theme_stylebox_override("normal") and b.is_visible_in_tree():
			var sb := b.get_theme_stylebox("normal") as StyleBoxFlat
			if sb != null and sb.bg_color.is_equal_approx(UIKit.GOLD):
				out.append(b)
	return out

# MODES SWEEP 2026-12-02 (REVIEW-sweep-modes.md): the Expedition, Horde, Trials and Quests fixes held in place
func _check_sweep_modes() -> void:
	var rc0 := Runs.RC_NEW
	Runs.RC_NEW = false   # (no free first pick waiting: he can hop at once)
	Runs.NOW = 3000000
	# 1. a fight left unfinished (pause > Home > Leave, or the game died in it) no longer strands him
	var lf := Runs.new_run(1, 4242)
	var k0: int = Runs.hops(lf).stones[0]
	Runs.hop(lf, k0)
	var to_i: int = Runs.hops(lf).stops[0]
	var kind := Runs.go(lf, to_i)
	_expect(Runs.is_fight(kind) and Runs.hops(lf).stops.is_empty() and not Runs.can_retreat(lf), "(the stranded state: landed on a fight, no hop, no retreat)")
	_expect(Runs.unland(lf) and not lf.has("to") and String(lf.node) == "" and Runs.on_stone(lf) == k0 and Runs.hops(lf).stops.has(to_i) and Runs.can_retreat(lf) and Runs.lives_left(lf) == Runs.LIVES, "a fight left unfinished: back on the stone he flew from, the same stop open, no life lost")
	_expect(not Runs.unland(lf), "nothing to put back when he has not landed")
	var sl: Dictionary = lf.duplicate(true)
	sl["to"] = to_i
	sl["node"] = "rest"
	_expect(not Runs.unland(sl) and sl.has("to"), "a station he landed on stays his (its sheet opens again)")
	var rm := FileAccess.get_file_as_string("res://run_map.gd")
	_expect(rm.contains("Runs.unland(run)"), "the Expedition page puts a left fight back when it opens")
	# 1b. (review) leaving a fight on purpose costs a life, as losing it; a station and a crash (unland) do not
	var lv := Runs.new_run(1, 4243)
	Runs.hop(lv, int(Runs.hops(lv).stones[0]))
	Runs.go(lv, int(Runs.hops(lv).stops[0]))
	lv["node"] = "fight"   # (landed on a fight, whatever the roll put there)
	var lv_st: Dictionary = lv.duplicate(true)
	lv_st["node"] = "rest"
	_expect(not Runs.leave_fight(lv_st) and Runs.lives_left(lv_st) == Runs.LIVES, "leaving a station costs nothing")
	_expect(Runs.leave_fight(lv) == Runs.LEAVE_COSTS, "a fight left on purpose: the life rule (LEAVE_COSTS) is applied")
	if Runs.LEAVE_COSTS:
		_expect(Runs.lives_left(lv) == Runs.LIVES - 1 and not lv.has("to") and String(lv.node) == "" and not Runs.unland(lv) and not Runs.leave_fight(lv), "a left fight costs one life, once, as a lost fight (and nothing is left to put back)")
	# 2. Horde: the ask is written only once the fight is paid for (short of power it stayed, and the next PLAY became a Horde climb)
	# (2026-12-07: every mode starts from its own page, mode_page.gd _fight: the fuel first, then the ask)
	var ms := FileAccess.get_file_as_string("res://mode_page.gd")
	var hi := ms.find("func _fight(ask: String")
	_expect(hi >= 0 and ms.find("Energy.try_play", hi) < ms.find("d[\"selected_mode\"] = ask", hi) and ms.contains("_fight(\"horde\")") and not FileAccess.get_file_as_string("res://modes.gd").contains("\"selected_mode\""), "Horde: power first, then the ask")
	# 3. Spare Wings taken with every life left is a fourth life, and a loss spends that one
	var wr := Runs.new_run(2, 77)
	wr["rc"] = {}
	_expect(RouteCards.take(wr, "e_life") and Runs.max_lives(wr) == Runs.LIVES + 1 and Runs.lives_left(wr) == Runs.LIVES + 1, "Spare Wings at full lives: a fourth life")
	Runs.lose_life(wr)
	_expect(Runs.lives_left(wr) == Runs.LIVES and bool(wr.alive), "a loss with Spare Wings costs the extra life, not one of the three")
	# 4. a station is taken once (a quick second tap while its sheet slid away took it twice)
	var tr := Runs.new_run(1, 99)
	tr["node"] = "rest"
	tr["hp"] = 0.2
	_expect(Runs.take_rest(tr, "hero") and int(tr.step) == 1 and not Runs.take_rest(tr, "hero") and int(tr.step) == 1 and int(tr.cleared) == 1 and is_equal_approx(float(tr.hp), 0.2 + Runs.REST_HP), "a Healing station mends once and moves him one row")
	var cs := {"coins": 0}
	tr["node"] = "supply"
	_expect(Runs.take_cache(cs, tr, "coins") and not Runs.take_cache(cs, tr, "coins") and int(cs.coins) > 0 and int(tr.step) == 2, "a supply cache pays once")
	_expect(not Runs.take_works(tr, "guns") and not Runs.take_card(tr, "magnet") and int(tr.step) == 2, "no station under him: nothing is taken")
	# 5. a slipstream that lands on an Enraged pack fights it as one (and a plain landing clears a stale mark)
	var found := false
	for sd in range(1, 300):
		var sr := Runs.new_run(5, sd)
		for r in Runs.STEPS:
			var sp := Runs.slip_of(sr, r)
			if sp.is_empty() or Runs.kind_at(sr, r + 2, int(sp.to)) != "fight":
				continue
			sr["step"] = r
			sr["on"] = int(sp.k)
			var row: Dictionary = Runs.rows(sr)[r + 2][int(sp.to)]
			row["rage"] = true
			var plain: Dictionary = sr.duplicate(true)
			_expect(Runs.go_slip(sr) == "fight" and Runs.raged(sr) and int(sr.to) == int(sp.to), "a slipstream onto an Enraged pack makes it one (seed %d)" % sd)
			Runs.rows(plain)[r + 2][int(sp.to)]["rage"] = false
			plain["rage"] = true
			_expect(Runs.go_slip(plain) == "fight" and not Runs.raged(plain), "a slipstream onto a plain fight is plain")
			found = true
			break
		if found:
			break
	_expect(found, "a board with a slipstream landing on a fight")
	# 6. an element trial borrows its hero: the one on duty before it comes back
	var es := {"stage_unlocked": 30}
	var hh := Heroes.read(es)
	var was := Heroes.selected(hh)
	var other := ""
	var third := ""
	for id in Heroes.ORDER:
		if Heroes.element_of(String(id)) != Heroes.element_of(was):
			if other == "":
				other = String(id)
			elif third == "" and Heroes.element_of(String(id)) != Heroes.element_of(other):
				third = String(id)
	hh.owned.append(other)
	hh.owned.append(third)
	es["hero"] = Heroes.write(hh)
	var el := Heroes.element_of(other)
	Promotion.start_etrial(es, el, 0)
	_expect(Heroes.selected(Heroes.read(es)) == other and not Promotion.etrial_restore(es), "a trial puts its element's hero on duty, and keeps him while it waits to start")
	Promotion.take_etrial(es)   # (the fight takes the ask)
	_expect(Promotion.etrial_restore(es) and Heroes.selected(Heroes.read(es)) == was and not es.has("etrial_back") and not Promotion.etrial_restore(es), "after the trial the hero from before is back on duty, once")
	Promotion.start_etrial(es, el, 0)
	Promotion.take_etrial(es)
	var h3 := Heroes.read(es)
	h3.selected = third
	es["hero"] = Heroes.write(h3)
	_expect(Promotion.etrial_restore(es) and Heroes.selected(Heroes.read(es)) == third, "a hero he picked himself after the trial stays on duty")
	Promotion.start_etrial(es, el, 0)
	Promotion.take_etrial(es)
	_expect(Promotion.etrial_keep(es) and not es.has("etrial_back") and not Promotion.etrial_restore(es) and Heroes.selected(Heroes.read(es)) == other, "a hero he chose himself (etrial_keep) is never swapped back later, even the trial's own")
	_expect(not Promotion.etrial_keep(es), "nothing to drop when no trial borrowed a hero")
	_expect(FileAccess.get_file_as_string("res://quests.gd").contains("Promotion.etrial_keep("), "Quests' hero Go keeps the hero he chose")
	for pg in ["res://modes.gd", "res://stage_map.gd", "res://run_map.gd"]:
		_expect(FileAccess.get_file_as_string(pg).contains("Promotion.etrial_restore("), "%s gives the borrowed hero back when it opens" % pg)
	# 7. the attempt-over screen says the real wait, from when it ended, and the next expedition's stage
	var ns := {"stage_unlocked": 40}
	var ov := {"exp": 2, "won": true, "ended": 3000000 - 20 * 3600}
	_expect(Runs.next_text(ns, ov) == "Expedition 3 opens in 4 h", "won 20 h ago: Expedition 3 opens in 4 h (%s)" % Runs.next_text(ns, ov))
	ns["stage_unlocked"] = Runs.open_stage(3) - 1
	_expect(Runs.next_text(ns, ov) == "Expedition 3 opens after stage %d" % (Runs.open_stage(3) - 1), "its campaign stage not reached: it says which stage (%s)" % Runs.next_text(ns, ov))
	ov["ended"] = 3000000 - 30 * 3600
	ns["stage_unlocked"] = 40
	_expect(Runs.next_text(ns, ov) == "Expedition 3 is open", "the wait is over: it says so")
	var lost := {"exp": 2, "won": false, "ended": 3000000 - Runs.LOCK_HOURS * 3600 - 60}
	_expect(Runs.next_text(ns, lost) == "Ready to try again", "an attempt that ran out long ago is not 'locked for 8 h'")
	lost["ended"] = 3000000
	_expect(Runs.next_text(ns, lost) == "Locked for %s, then a new roll" % Runs.span_text(Runs.LOCK_HOURS * 3600), "a fresh loss: the lock in full")
	Runs.NOW = -1
	Runs.RC_NEW = rc0
	# BUILT: the Expedition no longer wears Promotion's picture; claims are the Rewards family's; the Collection hint on its tab
	var mp = load("res://modes.gd").new()
	_expect(mp._mode_pic("run") != null and mp._mode_pic("run") != mp._mode_pic("promotion"), "Modes: the Expedition and Promotion have pictures of their own")
	mp.free()
	var qs := FileAccess.get_file_as_string("res://quests.gd")
	_expect(qs.contains("Rewards.small(self, at, reward") and qs.contains("var head := \"Daily bonus\"") and qs.contains("Rewards.card(self, head, bonus") and rm.contains("Rewards.card(self, \"Expedition prize\""), "quest, bonus and Expedition claims use the Rewards family")
	var qi := qs.find("func _fade_in_overlay()")
	var qe := qs.find("\n\n", qi)   # (its body: up to the blank line after it)
	var ti := qs.find("func _tab_hint()")
	_expect(qi >= 0 and qe > qi and not qs.substr(qi, qe - qi).contains("Hints.show") and ti > 0 and qs.find("if tab == 4:\n\t\tHints.show(self, [\"codex\"])", ti) > ti and qs.contains("call_deferred(\"_tab_hint\")"), "the Collection hint comes with the Collection tab (and the contracts one with Career), not on whatever tab opens first")
	var QS: GDScript = load("res://quests.gd")
	_expect(int(QS._daily_n({"daily": {"claimed": ["a", "b", "c"], "ids": ["a", "b", "c", "d"]}}, "claimed")) == 3 and int(QS._daily_n({"daily": 5}, "ids")) == 0, "the daily count the bonus card reads")

# BUG SWEEP 2026-12-02 (ten verified bugs since dev416): each fix held in place
func _check_bugfix_dec2() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	var src := FileAccess.get_file_as_string("res://battle.gd")
	# 1. Repair Bay / Med Bay / Radar do not build up from one chained stage to the next
	bn._base_repair = 0.9
	bn._base_heal = 0.5
	bn._warn_mult = 3.0
	bn._mods = ["no_turrets"]
	bn._apply_base({})
	_expect(is_zero_approx(bn._base_repair) and is_zero_approx(bn._base_heal) and is_equal_approx(bn._warn_mult, 1.0), "the base's repair, heal and warning start fresh each fight")
	bn._mods = []
	# 2. a Wrecker rivet that misses the hero fizzles on the force field: the base is not hurt, and it can still be shot down
	bn.shield = 100.0
	bn.hull = 100.0
	bn.enemy_bullets = [{"pos": Vector2(bn.FIELD_W * 0.5, bn.BASE_Y), "vel": Vector2.ZERO, "kind": "rivet", "ph": 0.0, "nobase": true}]
	bn._update_bullets(0.0)
	_expect(bn.enemy_bullets.is_empty() and is_equal_approx(bn.shield, 100.0) and is_equal_approx(bn.hull, 100.0), "a missed Wrecker rivet dies on the force field without hurting the base")
	_expect(src.contains("\"kind\": \"rivet\", \"ph\": rng.randf() * TAU, \"nobase\": true}"), "the Wrecker's rivet fans carry the no-base mark")
	# 3. the Thornwing's aimed spines hit like its fan spines
	bn.enemy_bullets = []
	var tw := {"type": "thornwing", "pos": Vector2(240.0, 220.0), "mini": true, "ph": 0.0, "r": 50.0, "hp": 100.0}
	bn._boss_glob(tw, Vector2.DOWN, "spine", 200.0)
	_expect(bn.enemy_bullets.size() == 1 and is_equal_approx(float(bn.enemy_bullets[0].get("dmg", -1.0)), bn.GOO_DMG * B.THORN_SPINE_DMG), "an aimed Thornwing spine hits like a fan spine")
	bn.enemy_bullets = []
	bn._boss_glob(tw, Vector2.DOWN, "goo", 200.0)
	_expect(bn.enemy_bullets.size() == 1 and not bn.enemy_bullets[0].has("dmg"), "other boss shots keep the full hit")
	bn.enemy_bullets = []
	# 4 + 6. Hero Quests count a real boss killed in the fight (not a mini-boss, not the stage number)
	_expect(src.contains("\"boss\": _hq_boss,") and src.contains("if _is_boss(e) and not e.get(\"mini\", false):\n\t\t_hq_boss = true") and not src.contains("\"boss\": StageData.boss_kind(stage) != \"\","), "Hero Quests: a boss is a real boss beaten in the fight")
	# 5. Mirror Shell taken after Flak Wall does not lower the reflection
	_expect(src.contains("\"mirror_shell\": _mirror = maxi(_mirror, int(card_levels[id]))"), "Mirror Shell never lowers what Flak Wall gave")
	# 10. Nyx's card in hand at the start (Ascend) gives what a level-1 pick gives
	bn._hero_id = "nyx"
	bn.card_levels = {}
	var cr0: float = bn._crit_rate
	var cd0: float = bn._crit_dmg
	bn._start_hero_card()
	_expect(is_equal_approx(bn._crit_rate - cr0, 0.08) and is_equal_approx(bn._crit_dmg - cd0, 0.15), "Nyx's card in hand: crit rate +8% and crits 15% harder")
	# 9. War Machine "Ability wait -10% / -15%": the fight and the Stats sheet cut the wait by exactly that
	for n in [3, 4]:
		var on: Array = (Base.THEMES["war_machine"].bld as Array).slice(0, n)
		var fx: Dictionary = Base.theme_bonus_for(on)
		var slots: Array = on.duplicate()
		while slots.size() < 4:
			slots.append("")
		bn._base_slots = slots
		bn._ult_cd = 40.0
		bn._bld_themes()
		_expect(is_equal_approx(bn._ult_cd, 40.0 * (1.0 - float(fx.ult))), "War Machine at %d: the ability wait is cut by the share shown" % n)
	_expect(FileAccess.get_file_as_string("res://heroes.gd").contains("* (1.0 - clampf(float(fx.ult), 0.0, 0.6))"), "the Stats sheet cuts the ability wait the same way")
	# (tree review) Tuned + Master Workshops make the Reactor's ability cut bigger in the fight; the Stats sheet agrees
	var wk := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 9}},
		"base": {"slots": ["reactor", "", "", ""], "levels": {"reactor": 10}}, "research_tree": {"done": ["G1", "G2"]}}
	var wk_lab: Dictionary = Research.bonus(wk)
	bn._bld_menu = {"reactor": 10}
	bn._ult_cd = 40.0
	bn._bld_apply("reactor", 1.0 + float(wk_lab.bld))
	var wk_cd: float = float(Heroes.stats(wk).ability_cd)
	var wk_fight: float = maxf(wk_cd * bn._ult_cd / 40.0 / (1.0 + float(wk_lab.ability)), wk_cd * Heroes.ABILITY_FLOOR)
	_expect(float(wk_lab.bld) > 0.09 and absf(float(Heroes.cd_total(wk, 70.0).ability) - wk_fight) < 0.01, "Workshops + Reactor: the Stats sheet's ability wait %.2f s = the fight's %.2f s" % [float(Heroes.cd_total(wk, 70.0).ability), wk_fight])
	# 8. Burst Fire's fifth stream line matches the code (rate n / (1 + 0.28 (n-1)), level 4 -> 5)
	var f4: float = 4.0 / (1.0 + 0.28 * 3.0)
	var f5: float = 5.0 / (1.0 + 0.28 * 4.0)
	var shown := "Fire rate +%d%% more" % roundi((f5 / f4 - 1.0) * 100.0)
	_expect(String(Cards.CLASS_STEPS["burst_fire"]["stream"][4]) == shown, "Burst Fire's fifth stream line says what it gives (%s)" % shown)
	# 7. the "Unlock <hero>" button on a locked hero's quest ladder opens that hero
	_expect(FileAccess.get_file_as_string("res://quests.gd").contains("set_meta(\"gear_hero\", hid)"), "Unlock <hero> opens the hero it names")
	bn.free()

# FIGHT SWEEP 2026-12-02 (REVIEW-sweep-fight.md): each fix and build of the fight held in place. Nothing here
# writes the save: where a step would, the Try window's switch (_preview) is on, which reads FightPreview.save
func _check_fight_sweep() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	var src := FileAccess.get_file_as_string("res://battle.gd")
	var panel := Control.new()
	bn._card_panel = panel
	bn._mx.setup()   # (the fight does this in _ready: the hit flashes' pools)
	bn.soldier_pos = Vector2(240.0, 300.0)
	# 1. the closing flight of a won stage is safe: what still lands hurts neither the base nor the hero, and the end runs once
	bn._outro_t = 0.5
	bn.shield = 0.0
	bn.hull = 5.0
	bn._hurt_base(8.0)
	bn.pilot_hp = 10.0
	bn.inv_t = 0.0
	var landed: bool = bn._hurt_pilot(50.0)
	_expect(is_equal_approx(bn.hull, 5.0) and is_equal_approx(bn.pilot_hp, 10.0) and not landed, "a won stage's closing flight: a glob still falling hurts neither the base nor the hero")
	bn._outro_t = -1.0
	_expect(src.contains("if stage_cleared or game_over:   # it already ran") and src.contains("if (pilot_hp <= 0.0 or hull <= 0.0) and _outro_t < 0.0 and not stage_cleared:"), "the end of a fight runs once, and never as a loss after the win")
	_expect(src.contains("\t\t\tenemy_bullets.clear()\n\t\t\t_thorn_walls.clear()\n\t\t\t_strikes.clear()"), "the stage won: the shots left in the air pop")
	# 2. Second Wind saves him once a fight: a later level of the card does not bring it back, and its card is not dealt again
	bn.pilot_hp_max = 100.0
	bn.pilot_hp = 5.0
	bn.inv_t = 0.0
	bn._second_wind = 1
	bn._wind_used = false
	bn.card_levels = {"second_wind": 1}
	bn._hurt_pilot(50.0)
	_expect(bn.pilot_hp > 0.0 and bn._wind_used and int(bn._second_wind) == 0, "Second Wind saves him from a killing hit")
	bn._preview = true
	bn._pick_card("second_wind")
	bn._preview = false
	_expect(int(bn._second_wind) == 0 and int(bn.card_levels.get("second_wind", 0)) == 2, "a level of Second Wind taken after it saved him does not bring it back")
	var dl: Dictionary = bn._draw_levels()
	var pool_used: Array = Cards.draw(dl, 99, null, 99, true, [], "rook", 99, 99)
	var pool_fresh: Array = Cards.draw(bn.card_levels, 99, null, 99, true, [], "rook", 99, 99)
	_expect(not pool_used.has("second_wind") and pool_fresh.has("second_wind") and int(bn.card_levels.second_wind) == 2, "a spent Second Wind is not dealt again (the fight's own levels stay as they are)")
	# 3. the pause menu's Music switch switches the music
	_expect(src.contains("elif key == \"music_on\":") and src.contains("Music.set_on(now)"), "the pause menu's Music switch turns the music off and on")
	# 4. a hit on a shielded variant: what is counted and shown is what got through its bubble
	var se: Dictionary = bn._make_enemy("scout", Vector2(240.0, 200.0))
	se["variant"] = ""
	se["shield_hp"] = 6.0
	se.hp = 50.0
	se.hp_max = 50.0
	bn.enemies = [se]
	bn._elem_mult = 1.0
	bn.stat_pilot_dmg = 0.0
	bn.bullets = [{"pos": Vector2(240.0, 200.0), "vel": Vector2.ZERO, "dmg": 1.0, "r": 6.0, "tid": -1, "col": "cyan", "big": false, "pierce": false, "hits": []}]
	bn._update_bullets(0.0)
	_expect(is_equal_approx(float(se.hp), 50.0) and is_equal_approx(float(se.shield_hp), 5.0) and is_zero_approx(bn.stat_pilot_dmg), "a hit the bubble takes is not counted as damage done (stat %.2f, bubble %.2f)" % [bn.stat_pilot_dmg, float(se.shield_hp)])
	_expect(src.contains("var sdmg: float = (dmg / ramp_x) if own_bu else dmg") and src.contains("_chain(e, int(b.weld), dmg * 0.6)") and not src.contains("var raw: float = dmg"), "the blast and the arcs carry what got through the bubble, as before the sweep (no balance change)")
	bn.enemies = []
	# 5 + 6. a Gold Rush wave pushed on by the timer pays nothing; a lost bounty says the power is back
	_expect(src.contains("if prev_kind == \"gold\" and not forced:"), "a Gold Rush wave pays its pile only when cleared")
	_expect(src.contains("elif String(_bounty.get(\"why\", \"\")) != \"\":"), "a lost bounty's card says the power is back")
	# 7. the Hive picker's peck that breaks the shield breaks it, with no jolt (the cuts came off twice and left a sliver)
	bn.shield_max = 100.0
	bn.shield = 0.16
	bn.hull = 50.0
	bn._base_dr = 0.3
	bn._shield_dr = 0.0
	bn.shake = 0.0
	bn._hurt_base(B.PICK_DMG, true)
	_expect(bn.shield <= 0.0 and is_equal_approx(bn.hull, 50.0) and bn.shake <= 0.0, "the peck that breaks the shield breaks it, with no jolt (shield %.3f)" % bn.shield)
	bn._base_dr = 0.0
	# 8. a fight put back after a crash: the hero card in hand from the start is not counted twice, a spent Second Wind stays spent
	bn._hero_id = "rook"
	bn.card_levels = {}
	bn._second_wind = 0
	bn._wind_used = false
	bn._start_hero_card()   # (Epic and up: Twin Trigger in hand at level 1)
	bn._resume = {"cards": {"rook_twin": 3, "second_wind": 1}, "wind": true, "hp": 1.0, "shield": 1.0, "hull": 1.0, "wave": 0}
	bn._preview = true
	bn._resume_begin()
	bn._preview = false
	_expect(int(bn.card_levels.get("rook_twin", 0)) == 3 and int(bn.card_levels.get("second_wind", 0)) == 1, "after a crash the hero card is at the level it had (3, got %d)" % int(bn.card_levels.get("rook_twin", 0)))
	_expect(bn._wind_used and int(bn._second_wind) == 0, "after a crash a Second Wind spent before it stays spent")
	_expect(src.contains("for i in maxi(int(cards[id]) - int(card_levels.get(id, 0)), 0):   # only the levels it lacks (the ASCEND"), "an old-style Expedition run's cards do not add a hero card level every fight")
	# 9. Execute kills on a planet that resists the hero
	var ex: Dictionary = bn._make_enemy("scout", Vector2(200.0, 200.0))
	ex.hp = 200.0
	ex.hp_max = 500.0
	bn._elem_mult = 0.9
	bn._ult_kill(ex)
	_expect(float(ex.hp) < 0.0, "Execute kills outright where the planet resists the hero (left %.1f)" % float(ex.hp))
	bn._elem_mult = 1.0
	# 10. a hit lights the red edge round the screen
	bn.inv_t = 0.0
	bn.pilot_hp = 100.0
	bn._hurt_edge_t = 0.0
	bn._hurt_pilot(5.0)
	_expect(bn._hurt_edge_t > 0.0 and not src.contains("var start: float = 1.5 * _recovery"), "a hit lights the red edge round the screen")
	# 11. the Hive Mother's poison: none when the Guard drone stops the hit
	bn.inv_t = 0.0
	bn._poison_t = 0.0
	bn._sup = "shield"
	bn._sup_guard_t = 0.0
	bn.bullets = []
	bn.enemy_bullets = [{"pos": bn.soldier_pos, "vel": Vector2.ZERO, "kind": "poison", "ph": 0.0, "boss": true, "base": false}]
	var hp_g: float = bn.pilot_hp
	bn._update_bullets(0.0)
	_expect(bn._poison_t <= 0.0 and is_equal_approx(bn.pilot_hp, hp_g), "the Guard drone stops the poison glob: no hit, no poison")
	bn._sup = ""
	bn.enemy_bullets = []
	# 12. a wingmate's assist waits for the hero's running move instead of cutting it short
	bn.stage_unlocked = 99
	bn._wing_id = "rook"
	bn._hero_id = "hollow"
	bn._ult_live = 3.0
	bn._ult_kind = "phase"
	bn._live_ups = 3
	bn._wing_t = 0.0
	for i in 5:
		bn.enemies.append(bn._make_enemy("scout", Vector2(60.0 + 70.0 * float(i), 200.0)))
	bn._update_wing(0.1)
	_expect(String(bn._ult_kind) == "phase" and int(bn._live_ups) == 3, "a wingmate's assist waits while the hero's Phase Storm runs")
	bn._ult_live = 0.0
	bn._update_wing(0.1)
	_expect(String(bn._ult_kind) == "volley", "and comes once it is over")
	_expect(B._timed_move("rook") and B._timed_move("hollow") and B._timed_move("orbit") and B._timed_move("mirage") and not B._timed_move("frost") and not B._timed_move("inkwell"), "the timed moves are Volley, Phase Storm, Night Watch and Mirror Image")
	bn.enemies = []
	bn._wing_id = ""
	# BUILT 1. a lost stage with the coins for a level: the gold line and a gold "Level up <hero>" button to the Heroes page
	var fp_was: Dictionary = FightPreview.save
	bn._preview = true
	bn._hero_id = "rook"
	FightPreview.save = {"coins": 999999}
	var fx_rich: Dictionary = bn._loss_fix()
	FightPreview.save = {"coins": 0}
	var fx_poor: Dictionary = bn._loss_fix()
	_expect(String(fx_rich.get("button", "")) == "Level up Rook" and String(fx_rich.get("hero", "")) == "rook" and String(bn._loss_tip()) != "" and fx_poor.is_empty(), "a loss with the coins for a level: Level up Rook; none without")
	_expect(src.contains("set_meta(\"gear_hero\", fix_hero)") and src.contains("if has_next or won or not loss_fix.is_empty() else UIKit.gold_button(\"Retry\", 16)"), "the loss card's gold button opens the Heroes page on him, and Retry turns dark")
	# BUILT 2. an evolution with nothing beside it: its own title, no Refresh
	bn.card_levels = {}
	FightPreview.save = {}
	var first_ever: bool = bn._first_evo()
	FightPreview.save = {"hero_q": {"v": 2, "rook": {"evolve": 2}}}
	var not_first: bool = bn._first_evo()
	bn.card_levels = {"storm_volley": 1}
	FightPreview.save = {}
	var not_first2: bool = bn._first_evo()
	_expect(first_ever and not not_first and not not_first2, "the first evolution ever is named so (not after one in the tallies or in this fight)")
	_expect(src.contains("var lone: bool = picks.size() == 1 and Cards.is_evo(String(picks[0]))") and src.contains("refresh.visible = not lone"), "a lone evolution has its own title and no Refresh")
	# BUILT 4. AUTO: a soft ring the first fight it is open, until it is tapped
	bn._auto_hint = true
	bn.auto_on = false
	bn._toggle_auto()
	_expect(not bn._auto_hint and bn.auto_on, "a tap on AUTO stops its first-fight ring")
	_expect(src.contains("_auto_hint = _auto_open() and not auto_on and not _preview and not bool(sv.get(\"auto_hinted\", false))"), "AUTO's ring: only the first fight it is open")
	bn._preview = false
	FightPreview.save = fp_was
	bn.free()
	panel.free()

# THE DATA SWEEP (2026-12-02, REVIEW-sweep-data.md): each fix held in place
func _check_sweep_data() -> void:
	# 1. the partner badge and the extra draw weight point only at evolutions open at the hero's level
	_expect(Cards.partner_for("point_blank", {"split_shot": 1}, "rook", 12) == "" and Cards.partner_for("point_blank", {"split_shot": 1}, "rook", 20) == "flak_wall", "a Lv.12 Rook gets no partner badge for Flak Wall (opens at Lv.20); a Lv.20 one does")
	_expect(Cards.partner_for("point_blank", {"split_shot": 1, "blaze_fury": 1}, "blaze", 12) == "sig_blaze", "a locked evolution is passed over: Blaze's badge names his signature (%s)" % Cards.partner_for("point_blank", {"split_shot": 1, "blaze_fury": 1}, "blaze", 12))
	_expect(Cards.partner_for("point_blank", {"split_shot": 1}) == "flak_wall" and Cards.partner_for("rapid_pulse", {"rook_twin": 1}, "sparks", 99) == "", "no hero named: as before; another hero's signature is never his")
	var held := {"split_shot": 1}
	_expect(is_equal_approx(Cards._weight(held, "split_shot", "rook", 12) * Cards.EVO_MAIN_W, Cards._weight(held, "split_shot", "rook", 20)) and is_equal_approx(Cards._weight(held, "point_blank", "rook", 12), float(Cards.WEIGHTS.common)), "no extra weight toward a locked evolution (main card or partner)")
	# 2. one saved drone level, held to the cap of the body on duty
	var dr := {"body": "spark", "pod": "blaster", "level": 10, "stars": {"scout": 5}, "owned": ["spark"]}
	_expect(DroneData.eff_level(dr) == 2 and DroneData.eff_level(dr, "scout") == 10 and int(dr.level) == 10, "a Lv.10 drone in a 1-star Spark Bot flies at Lv.2; back in the 5-star Scout at Lv.10; the saved level is kept")
	# (review fix: until battle.gd and drone_tab.gd take eff_level in the same update, the page's numbers and the
	# Stats sheet read the saved level, as the fight does, so no screen disagrees with the fight)
	_expect(float(DroneData.numbers(dr, "spark", "blaster", 10).dmg) > float(DroneData.numbers(dr, "spark", "blaster", 2).dmg), "the page's drone numbers use the level they are given, as the fight does")
	var ds := {"stage_unlocked": 30, "pilot_xp": Turrets.xp_for_level(20), "drone": dr}
	_expect(absf(float(Heroes.cd_total(ds, 70.0).pulse) - 70.0 * (1.0 - DroneData.pulse_cut(10))) < 0.01, "the Stats sheet's pulse wait counts the saved drone level, as the fight does")
	_expect(not FileAccess.get_file_as_string("res://battle.gd").contains("eff_level") or (FileAccess.get_file_as_string("res://heroes.gd").contains("eff_level") and FileAccess.get_file_as_string("res://drone_tab.gd").contains("eff_level")), "eff_level goes into the fight only together with the page and the Stats sheet")
	_expect(DroneData.eff_level(DroneData.read({"drone": {"level": 7}})) == 2 and DroneData.eff_level(DroneData.read({})) == 1, "an old save's drone: held to its body's cap; no drone: Lv.1")
	# 3. the Forge's Hero Shards tile counts up from the shards he has
	_expect(FileAccess.get_file_as_string("res://forge.gd").contains("var before := _holds()"), "Forge craft: the shelf starts from what he holds, shards included")
	# 4. Next up never names a building the base already has; a tie keeps the table's order
	var n5 := {"stage_unlocked": 5, "pilot_xp": 0}
	var ids5: Array = Unlocks.milestones(n5).map(func(m: Dictionary) -> String: return String(m.id))
	_expect(not ids5.has("bld_shield_gen") and ids5.has("bld_repair_bay"), "Next up: the Shield Generator every base starts with is not teased; the Repair Bay is")
	_expect(String(Unlocks.next_up(n5).get("name", "")) == "The Base", "stage 4 cleared: the Next card names The Base (%s)" % str(Unlocks.next_up(n5).get("name", "")))
	# 5. "Shoot down 10 Divers" / "Destroy 15 Spitters" count the role in every family (the Hive's are gone after stage 14)
	var ks := {"stats": {"kills_diver": 3.0, "kills_dart": 4.0, "kills_lancet": 2.0, "kills_spitter": 1.0, "kills_rivet": 5.0, "kills_scout": 50.0}}
	_expect(is_equal_approx(Progress.stat(ks, "kills_diver"), 9.0) and is_equal_approx(Progress.stat(ks, "kills_spitter"), 6.0), "diver and spitter kills count every family's (got %.0f, %.0f)" % [Progress.stat(ks, "kills_diver"), Progress.stat(ks, "kills_spitter")])
	for fr in StageData.FAMILY_ROLES:
		for role in Progress.ROLE_STATS.values():
			_expect(StageData.ENEMIES.has(String((fr as Dictionary).get(String(role), ""))), "every family has a %s" % role)
	# every quest, trophy and repeat goal counts a stat the game keeps (record_run, bump, or worked out)
	var kept := ["runs", "kills", "gems", "cards", "seconds", "coins_total", "stages", "perfect", "bosses", "bosses_any", "upgrades", "turret_upgrades",
		"merges", "chests", "best_stage", "pilot_level", "planets", "hours", "stars"]
	for tbl in [Progress.DAILY_POOL, Progress.CAREER, Progress.TROPHIES, Progress.REPEAT]:
		for m in tbl:
			var st := String((m as Dictionary).stat)
			_expect(kept.has(st) or Progress.ROLE_STATS.has(st) or (st.begins_with("kills_") and StageData.ENEMIES.has(st.trim_prefix("kills_"))), "quest %s counts a stat the game keeps (%s)" % [String((m as Dictionary).id), st])
	for m in Progress.DAILY_POOL:
		_expect(not (m as Dictionary).has("needs") or Unlocks.UNLOCKS.has(String((m as Dictionary).needs)), "daily %s waits on a real unlock" % String((m as Dictionary).id))

# FIRE ON A BUG (battle.gd _ignite / _fire_out, 2026-12-03, REVIEW-heroes-balance.md "Review fixes"): the hottest fire
# burns its own time; a cooler one never stretches it and carries on after; a fire that is out leaves nothing
func _check_fire_rule() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	var dt := 0.05
	# Blaze: a Roar (7 a second for 4 s) on a boss his claws (4 a second, 1.2 s) touch every 0.6 s for 12 s, then nothing
	var e := {"burn_t": 0.0, "burn_dps": 0.0}
	bn.time_alive = 50.0
	bn._ignite(e, 4.0, 7.0)
	var hot := 0
	var warm := 0
	var cold := 0
	for f in 360:   # 18 s, battle's own order: count down, out when the time is out
		if f < 240 and f % 12 == 0:
			bn._ignite(e, 1.2, 4.0)
		bn.time_alive += dt
		if float(e.burn_t) > 0.0:
			e.burn_t = float(e.burn_t) - dt
			if float(e.burn_t) <= 0.0:
				bn._fire_out(e)
		if float(e.burn_t) > 0.0 and is_equal_approx(float(e.burn_dps), 7.0):
			hot += 1
		elif float(e.burn_t) > 0.0 and is_equal_approx(float(e.burn_dps), 4.0):
			warm += 1
		elif float(e.burn_t) <= 0.0 and is_zero_approx(float(e.burn_dps)):
			cold += 1
	_expect(hot >= 78 and hot <= 81 and warm >= 165 and warm <= 175 and cold >= 100, "a 4 s Roar burns 4 s on a boss his claws keep touching, then the claws' own fire, then it goes out (%d / %d / %d frames)" % [hot, warm, cold])
	# Ember: the stream (6, 1.2 s) and Afterburn (5, 2.25 s) on one hit: 6 for 1.2 s, then 5 to the end of the 2.25 s, then out
	var g := {"burn_t": 0.0, "burn_dps": 0.0}
	bn.time_alive = 50.0
	bn._ignite(g, 1.2, 6.0)
	bn._ignite(g, 2.25, 5.0)
	var six := 0.0
	var five := 0.0
	for f in 80:
		bn.time_alive += dt
		if float(g.burn_t) > 0.0:
			six += dt if is_equal_approx(float(g.burn_dps), 6.0) else 0.0
			five += dt if is_equal_approx(float(g.burn_dps), 5.0) else 0.0
			g.burn_t = float(g.burn_t) - dt
			if float(g.burn_t) <= 0.0:
				bn._fire_out(g)
	_expect(absf(six - 1.2) < 0.06 and absf(five - 1.05) < 0.11 and is_zero_approx(float(g.burn_dps)) and not g.has("burn2_end"), "Ember's stream and Afterburn: the hotter burns first, the cooler carries on after, then the fire is out (%.2f s / %.2f s)" % [six, five])
	var src := FileAccess.get_file_as_string("res://battle.gd")
	_expect(src.contains("if float(e.burn_t) <= 0.0:\n\t\t\t\t_fire_out(e)") and not src.contains("burn_dps = maxf(") and not src.contains("[\"burn_dps\"] = maxf("), "every fire in the fight is lit through _ignite and put out when its time is out")
	bn.free()

# SPOTTERS AND HOMING MISSILES (battle.gd, SETTLED-2026-12-05.md section 3): the fairness floor with the real numbers,
# the lesson on planet 1, the budget of 3 with a boss mark, the AUTO stepping out of circles and breaking a missile's
# lock, missiles popping without hurting any bug, and a missile shot down paying like a small kill.

# SET-PIECES (battle.gd, REVIEW-set-pieces.md): once each on its stage and never elsewhere, the hush holds the wave, the
# ring's gap holds and can be reached from the far side, a meteor's riders drop, beams always telegraph, waves thin
func _check_set_pieces() -> void:
	var B = load("res://battle.gd")
	var dt := 1.0 / 30.0
	var vmin := 9.0
	for id in Heroes.ROSTER:
		vmin = minf(vmin, float(Heroes.ROSTER[id].build.speed))
	var v: float = float(B.AI_SPEED) * vmin
	# ONCE, ON ITS STAGE, IN ITS WAVE: every campaign stage, every wave, asked twice
	var where: Array = []
	for s in range(1, 61):
		var bn = B.new()
		bn.stage = s
		bn.waves = StageData.waves(s)
		for w in bn.waves.size():
			bn.wave_index = w
			bn._sp_check()
			bn._sp_check()
			if not bn._sp.is_empty():
				where.append("%d:%d:%s" % [s, w + 1, String(bn._sp.k)])
				bn._sp = {}   # (it ends; a later wave must not bring another)
		var began := 0
		for k in ["sp_hive", "sp_magma", "sp_sentinel"]:
			began += int(bn._ways_n.get(k, 0))
		_expect(began == (1 if B.SP_STAGE.has(s) else 0), "set-pieces: stage %d has %d (want %d)" % [s, began, 1 if B.SP_STAGE.has(s) else 0])
		bn.free()
	_expect(where == ["9:9:hive", "29:14:magma", "59:14:sentinel"], "set-pieces: once a planet on 1, 3 and 6, in a late wave: %s" % str(where))
	# never in another mode on the same stage
	for mode in ["run_mode", "horde", "boss_rush", "daily", "event_run", "_preview"]:
		var bm = B.new()
		bm.stage = 9
		bm.waves = StageData.waves(9)
		bm.wave_index = bm._sp_wave()
		bm.set(mode, true)
		bm._sp_check()
		_expect(bm._sp.is_empty(), "set-pieces: none in %s" % mode)
		bm.free()
	for k2 in ["promo", "bounty"]:
		var bq = B.new()
		bq.stage = 29
		bq.waves = StageData.waves(29)
		bq.wave_index = bq._sp_wave()
		if k2 == "promo":
			bq.promo = 0
		else:
			bq.bounty = "nohit"
		bq._sp_check()
		_expect(bq._sp.is_empty(), "set-pieces: none in a %s fight" % k2)
		bq.free()
	var src: String = FileAccess.get_file_as_string("res://battle.gd")
	var s0: int = src.find("func _spawn_step(")
	var s1: int = src.find("\nfunc ", s0 + 5)
	var body: String = src.substr(s0, s1 - s0)
	_expect(body.contains("if _sp_hold():") and body.find("if _sp_hold():") < body.find("wave_spawn_t -= delta") and body.contains("wave_spawn_t *= _sp_thin()"), "set-pieces: the wave's spawns wait on _sp_hold and thin by _sp_thin")
	var k0: int = src.find("func _kill(")
	_expect(src.substr(k0, 400).contains("_met_drop(e, false)"), "set-pieces: a meteor shot down drops its riders (_kill)")
	_expect(src.contains("and _sp.is_empty() and not stage_cleared") and src.contains("not picking and _sp.is_empty()"), "set-pieces: a wave never moves on (nor the wave timer) over a set-piece")
	# THE HUSH: three seconds, no new bug, the sky dims to about 60%
	var bh = B.new()
	bh.stage = 29
	bh.waves = StageData.waves(29)
	bh.wave_index = bh._sp_wave()
	for i in 12:
		bh.wave_queue.append("cinder")
	bh.wave_spawn_t = 0.0
	bh._sp_check()
	var t := 0.0
	var dim_top := 0.0
	while t < float(B.SP_HUSH) - dt * 0.5:
		bh._spawn_step(dt)
		bh._sp_tick(dt)
		dim_top = maxf(dim_top, bh._sp_dim())
		t += dt
	_expect(bh.enemies.is_empty() and bh.wave_queue.size() == 12 and String(bh._sp.ph) == "hush", "set-pieces: no new bug in the hush (%d on the field, %d waiting)" % [bh.enemies.size(), bh.wave_queue.size()])
	_expect(absf(dim_top - float(B.SP_DIM)) < 0.02, "set-pieces: the hush dims the sky to %.2f" % dim_top)
	bh._sp_tick(dt * 2.0)
	_expect(String(bh._sp.ph) == "go" and not bh._sp_hold() and is_equal_approx(bh._sp_thin(), float(B.MET_THIN)), "set-pieces: after the hush the meteors' wave comes on, thinner")
	bh.free()
	# THE SWARM RING: the gap holds; from the FAR SIDE, SPOT_REACT s late, at the slowest autopilot speed, he is out with room
	for side in [1.0, -1.0]:
		var br = B.new()
		br.stage = 9
		br.waves = StageData.waves(9)
		br.wave_index = br._sp_wave()
		br.pilot_hp = 100.0
		br.inv_t = 0.0
		br.soldier_pos = Vector2(24.0 if side > 0.0 else 456.0, 600.0)
		br._sp_check()
		br._sp.side = side
		var th := 0.0
		while String(br._sp.ph) == "hush":
			br._sp_tick(dt)
			th += dt
		var ga: float = br._ring_gap_a()
		_expect(br.enemies.size() == int(B.RING_N) and absf(th - float(B.SP_HUSH)) < 0.05, "set-pieces: the ring forms of %d Scouts after the hush" % br.enemies.size())
		var tg := 0.0
		var spare := 9999.0
		var held := true
		var out_at := -1.0
		while not br._sp.is_empty() and tg < 20.0:
			if tg >= float(B.SPOT_REACT):
				br.soldier_pos.x = clampf(br.soldier_pos.x + side * v * dt, 24.0, 456.0)
			br._sp_tick(dt)
			if br._sp.is_empty():
				break
			for e in br.enemies:
				if e.has("sp"):
					br._sp_move(e, dt)
					spare = minf(spare, Vector2(e.pos).distance_to(br.soldier_pos) - float(e.r) - float(B.RING_TOUCH))
					var q: Vector2 = Vector2(e.pos) - Vector2(br._sp.c)
					if float(br._sp.r) >= 80.0 and absf(angle_difference(q.angle(), ga)) < float(B.RING_GAP) * 0.6:
						held = false
			if out_at < 0.0 and br._ring_out(br.soldier_pos, float(br._sp.r)):
				out_at = tg
			tg += dt
		_expect(held, "set-pieces: the ring's gap HOLDS while it closes (side %d)" % int(side))
		_expect(spare >= float(B.RING_SPARE) and is_equal_approx(br.pilot_hp, 100.0) and out_at > 0.0, "set-pieces: THE FLOOR: from the far side (%d), %.1f s late at %.0f px/s, he is out of the ring at %.1f s with %.0f px to spare (need %.0f), unhurt (hp %.0f)" % [int(side), float(B.SPOT_REACT), v, out_at, spare, float(B.RING_SPARE), br.pilot_hp])
		print("set-pieces: ring floor, side %d: out of the ring at %.1f s, %.0f px to spare, hp %.0f" % [int(side), out_at, spare, br.pilot_hp])
		var fled := true
		for e in br.enemies:
			fled = fled and String(e.get("sp", "")) == "flee"
			if String(e.get("sp", "")) == "flee":
				var y0: float = float(e.pos.y)
				br._sp_move(e, 0.1)
				fled = fled and float(e.pos.y) < y0
		_expect(not br.enemies.is_empty() and fled, "set-pieces: at its end the ring breaks and its Scouts fly up and away (never onto the base)")
		br.free()
	# one who stays in the middle is hit, a normal shot's size
	var bs = B.new()
	bs.stage = 9
	bs.waves = StageData.waves(9)
	bs.wave_index = bs._sp_wave()
	bs.soldier_pos = Vector2(240.0, 600.0)
	bs._sp_check()
	for i in 400:
		bs._sp_tick(dt)
		if bs._sp.is_empty():
			break
		for e in bs.enemies:
			if e.has("sp"):
				bs._sp_move(e, dt)
	_expect(bs.pilot_hp < 100.0 and bs.pilot_hp >= 100.0 - float(B.GOO_DMG) * bs._enemy_hit() - 0.01, "set-pieces: caught in the ring costs a normal shot (hp %.1f)" % bs.pilot_hp)
	bs.free()
	# EVASIVE (a hero chip) rolls ONCE a ring Scout or a meteor, not once a frame while it touches him (review): a miss stands
	var bv = B.new()
	bv.stage = 9
	bv.waves = StageData.waves(9)
	bv.wave_index = bv._sp_wave()
	bv.soldier_pos = Vector2(240.0, 600.0)
	bv.pilot_hp = 100.0
	bv._sp_check()
	while String(bv._sp.ph) == "hush":
		bv._sp_tick(dt)
	var sc1: Dictionary = bv.enemies[0]
	var sc2: Dictionary = bv.enemies[1]
	bv.soldier_pos = Vector2(sc1.pos)
	bv._hc_evade = 1.0
	bv._sp_move(sc1, dt)
	bv._hc_evade = 0.0
	for i in 10:
		bv.soldier_pos = Vector2(sc1.pos)
		bv._sp_move(sc1, dt)
	var ev_ok: bool = is_equal_approx(bv.pilot_hp, 100.0) and sc1.has("sp_miss") and not sc1.has("sp_gone")
	bv.soldier_pos = Vector2(sc2.pos)
	bv._sp_move(sc2, dt)
	ev_ok = ev_ok and bv.pilot_hp < 100.0 and sc2.has("sp_gone")
	_expect(ev_ok, "set-pieces: Evasive's miss on a ring Scout stands (one roll a Scout), the next Scout still hits (hp %.0f)" % bv.pilot_hp)
	bv.free()
	var bw = B.new()
	bw.stage = 29
	bw.waves = StageData.waves(29)
	bw.wave_index = bw._sp_wave()
	bw.soldier_pos = Vector2(300.0, 600.0)
	bw.pilot_hp = 100.0
	bw._sp_check()
	while String(bw._sp.ph) == "hush":
		bw._sp_tick(dt)
	bw._sp_tick(dt)
	var mw: Dictionary = bw.enemies[0]
	bw._hc_evade = 1.0
	bw.soldier_pos = Vector2(mw.pos)
	bw._met_move(mw, dt)
	bw._hc_evade = 0.0
	for i in 5:
		bw.soldier_pos = Vector2(mw.pos)
		bw._met_move(mw, 0.0)
	_expect(is_equal_approx(bw.pilot_hp, 100.0) and mw.has("hit_him"), "set-pieces: Evasive's miss on a meteor stands (hp %.0f)" % bw.pilot_hp)
	bw.free()
	# the autopilot's ring reading (kept apart for speed, review) is the ring where it will be: each Scout's real place
	var bk = B.new()
	bk.stage = 9
	bk.waves = StageData.waves(9)
	bk.wave_index = bk._sp_wave()
	bk.soldier_pos = Vector2(240.0, 600.0)
	bk._sp_check()
	while String(bk._sp.ph) == "hush":
		bk._sp_tick(dt)
	for i in 20:
		bk._sp_tick(dt)
	bk.enemies[3].hp = 0.0   # (a Scout shot down leaves its hole in the reading too)
	var rd_ok: bool = bk._sp.get("ring", []).size() == int(B.RING_N)
	for kk in [0, 7, 14]:
		var rr: float = maxf(float(bk._sp.r) - float(B.RING_V) * 0.05 * float(kk), float(B.RING_END))
		for px in [40.0, 240.0, 440.0]:
			var pp := Vector2(px, 600.0)
			var want := 9999.0
			for e in bk.enemies:
				if String(e.get("sp", "")) == "ring" and float(e.hp) > 0.0:
					want = minf(want, pp.distance_to(bk._ring_at(float(e.ra), rr)) - float(e.r) - float(B.RING_TOUCH) + 18.0)
			rd_ok = rd_ok and absf(bk._sp_threat(pp, kk) - want) < 0.01
	_expect(rd_ok, "set-pieces: the autopilot's reading of the ring matches each Scout's real place")
	bk.free()
	# the autopilot's reading: late in the hush he heads for the gap's side
	var ba = B.new()
	ba.stage = 9
	ba.waves = StageData.waves(9)
	ba.wave_index = ba._sp_wave()
	ba.soldier_pos = Vector2(240.0, 600.0)
	ba._sp_check()
	ba._sp.side = -1.0
	_expect(ba._sp_goal_x() < 0.0, "set-pieces: early in the hush the autopilot does not know the gap yet")
	ba._sp.t = float(B.SP_HUSH) - 1.0
	_expect(ba._sp_goal_x() > 0.0 and ba._sp_goal_x() < 120.0, "set-pieces: late in the hush the autopilot heads for the gap's side (x %.0f)" % ba._sp_goal_x())
	ba.free()
	# THE METEOR LANE: circles at this planet's time, closing as the meteor reaches them; its riders drop when it is shot down
	var bmt = B.new()
	bmt.stage = 29
	bmt.waves = StageData.waves(29)
	bmt.wave_index = bmt._sp_wave()
	bmt.soldier_pos = Vector2(300.0, 600.0)
	bmt.pilot_hp = 100.0
	bmt._sp_check()
	while String(bmt._sp.ph) == "hush":
		bmt._sp_tick(dt)
	bmt._sp_tick(dt)
	_expect(bmt._sp.lanes.size() == 1 and bmt.enemies.size() == 1, "set-pieces: the first wave of meteors is one lane")
	var ln: Dictionary = bmt._sp.lanes[0]
	var met: Dictionary = bmt.enemies[0]
	_expect(is_equal_approx(float(ln.T), float(B.SPOT_T[2])) and ln.circ.size() >= 5, "set-pieces: a lane's %d circles close in planet 3's %.2f s" % [ln.circ.size(), float(B.SPOT_T[2])])
	_expect(float(ln.circ[0].at) >= float(B.SPOT_T[2]) - 0.001, "set-pieces: the first circle shows its whole time before the meteor")
	var worst_gap := 0.0
	var thr_on := false
	var hit_hp := 100.0
	bmt.soldier_pos = Vector2(ln.circ[4].pos)   # he stands in a circle of the lane: the meteor comes through it
	for i in 120:
		for c in ln.circ:
			if absf(float(c.at) - float(ln.lt)) < dt * 0.5:
				worst_gap = maxf(worst_gap, Vector2(met.pos).distance_to(Vector2(c.pos)))
		if absf(float(ln.circ[4].at) - float(ln.lt) - 0.3) < dt * 0.5:
			thr_on = bmt._sp_threat(bmt.soldier_pos, 6) < 24.0
		bmt._met_tick(dt)
		if not met.has("sp_gone"):
			bmt._met_move(met, dt)
	hit_hp = bmt.pilot_hp
	_expect(worst_gap < float(B.MET_V) * dt * 1.5 + 1.0, "set-pieces: each circle closes as the meteor reaches it (%.1f px off)" % worst_gap)
	_expect(thr_on, "set-pieces: the autopilot reads a lane's circle about to close as a threat")
	_expect(hit_hp < 100.0 and hit_hp >= 100.0 - float(B.GOO_DMG) * bmt._enemy_hit() - 0.01, "set-pieces: a meteor on him costs one normal shot (hp %.1f)" % hit_hp)
	_expect(met.has("sp_gone") and bmt.spawned.size() == int(B.MET_RIDERS) and String(bmt.spawned[0].type) == "cinder", "set-pieces: a meteor that reaches the shield breaks, its riders hop off (%d)" % bmt.spawned.size())
	bmt.spawned.clear()
	bmt._sp_tick(float(B.MET_EVERY))
	var m2: Dictionary = {}
	for e in bmt.enemies:
		if e.has("lane") and not e.has("sp_gone"):
			m2 = e
	_expect(not m2.is_empty() and m2.riders.size() == int(B.MET_RIDERS), "set-pieces: the next meteor carries %d riders" % int(B.MET_RIDERS))
	if not m2.is_empty():
		m2.pos = Vector2(200.0, 300.0)
		bmt._met_drop(m2, false)
		var ok_drop: bool = bmt.spawned.size() == int(B.MET_RIDERS)
		for rd in bmt.spawned:
			ok_drop = ok_drop and String(rd.state) == "hatch" and not rd.has("dscale") and not rd.has("sp") and Vector2(rd.pos).distance_to(Vector2(200.0, 300.0)) < 30.0
		_expect(ok_drop and m2.riders.is_empty() and bool(m2.lane.done), "set-pieces: shot down, its riders drop off as ordinary bugs where it was")
	bmt.free()
	# every lane ends on the shield INSIDE the screen, wherever he flies (review: from a hero near a side and high up a lane
	# ran off the screen's edge and broke "on the shield" out there, unseen, hurting the base); the aimed lane goes through him
	var bme = B.new()
	bme.stage = 29
	bme.waves = StageData.waves(29)
	bme.wave_index = bme._sp_wave()
	bme._sp_check()
	var lane_ok := true
	var lane_bad := ""
	for hxi in range(24, 457, 36):
		for hyi in range(110, int(bme.BASE_Y) - 39, 60):
			bme.soldier_pos = Vector2(float(hxi), float(hyi))
			for rep in 3:
				var l1: Dictionary = bme._met_lane(true, -1.0, 0.0)
				var l2: Dictionary = bme._met_lane(false, float(l1.hx), float(l1.sx))
				for lx in [l1, l2]:
					var bx: float = float(Vector2(lx.b).x)
					if bx < 23.5 or bx > float(B.FIELD_W) - 23.5:
						lane_ok = false
						lane_bad = "hero %d,%d: lane ends at x %.0f" % [hxi, hyi, bx]
				var hy1: float = minf(float(hyi), float(Vector2(l1.b).y) - 30.0)
				var at_h: Vector2 = Vector2(l1.a) + Vector2(l1.dir) * ((hy1 - float(Vector2(l1.a).y)) / float(Vector2(l1.dir).y))
				if absf(at_h.x - clampf(float(hxi), 40.0, float(B.FIELD_W) - 40.0)) > 0.5:
					lane_ok = false
					lane_bad = "hero %d,%d: the aimed lane passes %.0f px from him" % [hxi, hyi, absf(at_h.x - float(hxi))]
			bme.enemies.clear()
			bme._sp.lanes = []
	_expect(lane_ok, "set-pieces: every meteor lane ends on the shield inside the screen, the aimed one through him %s" % lane_bad)
	bme.free()
	# THE FIRING LINE: every beam shows its whole thin line first; a pass hits once; there is always room; waves thin
	var bl = B.new()
	bl.stage = 59
	bl.waves = StageData.waves(59)
	bl.wave_index = bl._sp_wave()
	bl.soldier_pos = Vector2(150.0, 600.0)
	bl.pilot_hp = 100.0
	bl._sp_check()
	var tl := 0.0
	var dim_line := 0.0
	var thin_ok := true
	var room := true
	var hits_ok := true
	var last_hp := 100.0
	var shield_ok := true
	var saw_shield := false
	while not bl._sp.is_empty() and tl < 60.0:
		bl._sp_tick(dt)
		if bl._sp.is_empty():
			break
		dim_line = maxf(dim_line, bl._sp_dim())
		if String(bl._sp.ph) == "go":
			thin_ok = thin_ok and is_equal_approx(bl._sp_thin(), float(B.LINE_THIN))
		var beams: Array = []
		for e in bl.enemies:
			if e.has("sp") and not e.has("sp_gone"):
				bl._sp_move(e, dt)
				if String(e.bm.ph) == "fire":
					var a: float = lerpf(-float(B.LINE_ARC), float(B.LINE_ARC), clampf(1.0 - float(e.bm.t) / float(B.LINE_SWEEP), 0.0, 1.0)) * float(e.bm.dir)
					var o: Vector2 = bl._line_eye(e)
					beams.append(o.x + tan(a) * (600.0 - o.y))
		var free_x := false
		for xi in range(24, 457, 4):
			var clear := true
			for bx in beams:
				if absf(float(xi) - float(bx)) < float(B.LINE_HALF) + 30.0:
					clear = false
			free_x = free_x or clear
		room = room and free_x
		for e in bl.enemies:
			if e.has("bm"):
				shield_ok = shield_ok and (bl._can_hurt(e) == (int(e.bm.n) >= 1))
				saw_shield = saw_shield or not bl._can_hurt(e)
		if bl.pilot_hp < last_hp:
			hits_ok = hits_ok and last_hp - bl.pilot_hp <= float(B.GOO_DMG) * bl._enemy_hit() + 0.01
			last_hp = bl.pilot_hp
			bl.inv_t = 0.0
		tl += dt
	var nb: int = int(bl._ways_n.get("sp_beams", 0))
	_expect(nb == int(B.LINE_N) * int(B.LINE_ROUNDS) and int(bl._ways_n.get("sp_beams_told", 0)) == nb, "set-pieces: every beam (%d of %d) had its whole thin lock-on line first" % [int(bl._ways_n.get("sp_beams_told", 0)), nb])
	_expect(hits_ok and bl.pilot_hp < 100.0, "set-pieces: a beam's pass costs a normal shot (hp %.0f)" % bl.pilot_hp)
	_expect(room, "set-pieces: the firing line always leaves room at his height")
	_expect(shield_ok and saw_shield, "set-pieces: a Gunner of the line cannot be shot down before its first beam, and can after it")
	_expect(thin_ok and float(B.LINE_THIN) > 1.5, "set-pieces: the wave thins (x%.1f) while the line fires" % float(B.LINE_THIN))
	_expect(absf(dim_line - float(B.SP_DIM_LINE)) < 0.02 and float(B.SP_DIM_LINE) > float(B.SP_DIM), "set-pieces: the lights cut harder for the firing line (%.2f)" % dim_line)
	_expect(bl._sp.is_empty() and tl < 30.0, "set-pieces: the firing line ends (%.1f s)" % tl)
	bl.free()
	_expect(ResourceLoader.exists("res://fx/meteor.png"), "set-pieces: the meteor picture is cut (tools/cut_meteor.gd)")
	_expect(Sfx.DEFS.has("sp_hum"), "set-pieces: the hush's hum is a sound")
func _check_spotters() -> void:
	var B = load("res://battle.gd")
	var dt := 1.0 / 30.0
	var vmin := 9.0
	for id in Heroes.ROSTER:
		vmin = minf(vmin, float(Heroes.ROSTER[id].build.speed))
	var v: float = float(B.AI_SPEED) * vmin
	_expect(B.SPOT_T.size() == 6 and B.SPOT_MAX.size() == 6 and B.SPOT_SHARE.size() == 6, "spotters: a shrink time, a count and a share for each of the six planets")
	_expect(float(B.SPOT_T[0]) >= float(B.SPOT_T[5]) and int(B.SPOT_MAX[0]) == 1 and int(B.SPOT_MAX[5]) <= int(B.SPOT_BUDGET), "spotters: slowest and alone on planet 1, never past the budget")
	# THE FLOOR: from the middle, SPOT_REACT s late, straight out at the slowest hero's autopilot speed, on every planet
	for pi in 6:
		var bn = B.new()
		bn.stage = 1 + 10 * pi
		bn.pilot_hp = 100.0
		bn.pilot_hp_max = 100.0
		bn.inv_t = 0.0
		bn.soldier_pos = Vector2(240.0, 600.0)
		bn._spot_place(0, Vector2(240.0, 240.0))
		var tt: float = float(bn._spots[0].T)
		_expect(is_equal_approx(tt, float(B.SPOT_T[pi])), "spotters: planet %d shrinks in %.2f s" % [pi + 1, float(B.SPOT_T[pi])])
		var t := 0.0
		var past := 0.0
		while not bn._spots.is_empty():
			if t >= float(B.SPOT_REACT):
				bn.soldier_pos.x += v * dt
			if t + dt >= tt:
				past = bn.soldier_pos.distance_to(Vector2(240.0, 600.0)) - float(B.SPOT_R)
			bn._spots_step(dt)
			t += dt
		_expect(past >= float(B.SPOT_SPARE) and is_equal_approx(bn.pilot_hp, 100.0), "spotters: THE FLOOR on planet %d: %.0f px past the edge when it lands (need %.0f), unhurt (hp %.0f)" % [pi + 1, past, float(B.SPOT_SPARE), bn.pilot_hp])
		# and one who stays put is hit, by a normal shot's size
		bn._spot_place(0, Vector2(240.0, 240.0))
		bn.soldier_pos = Vector2(bn._spots[0].pos)
		for i in 60:
			bn._spots_step(dt)
		_expect(bn.pilot_hp < 100.0 and bn.pilot_hp >= 100.0 - float(B.GOO_DMG) * bn._enemy_hit() - 0.01, "spotters: standing in it costs one normal shot (hp %.1f)" % bn.pilot_hp)
		bn.free()
	# the cover rule leaves room for the most circles on a standard screen
	var bc = B.new()
	_expect(3.0 * PI * float(B.SPOT_R) * float(B.SPOT_R) <= float(B.SPOT_COVER) * bc._flight_area(), "spotters: three circles fit under SPOT_COVER of the flight area")
	# who spots: none before SPOT_FROM, some of the shooters from it; launchers only on Rivet Guns from MSL_FROM
	bc.stage = int(B.SPOT_FROM) - 1
	var n7 := 0
	for i in 200:
		var e7: Dictionary = bc._make_enemy("spitter", Vector2(200.0, 100.0))
		bc._spot_spawn(e7)
		n7 += 1 if e7.has("spotter") else 0
	bc.stage = int(B.SPOT_FROM)
	var n8 := 0
	for i in 200:
		var e8: Dictionary = bc._make_enemy("spitter", Vector2(200.0, 100.0))
		bc._spot_spawn(e8)
		n8 += 1 if e8.has("spotter") else 0
	var sc: Dictionary = bc._make_enemy("scout", Vector2(200.0, 100.0))
	bc._spot_spawn(sc)
	_expect(n7 == 0 and n8 > 20 and n8 < 135 and not sc.has("spotter"), "spotters: none before stage %d, a share of the shooters from it (%d of 200), never a scout" % [int(B.SPOT_FROM), n8])
	bc.stage = int(B.MSL_FROM) - 1
	var m13 := 0
	for i in 100:
		var r13: Dictionary = bc._make_enemy("rivet", Vector2(200.0, 100.0))
		bc._spot_spawn(r13)
		m13 += 1 if r13.has("msl") else 0
	bc.stage = int(B.MSL_FROM)
	var m14 := 0
	for i in 100:
		var r14: Dictionary = bc._make_enemy("rivet", Vector2(200.0, 100.0))
		bc._spot_spawn(r14)
		m14 += 1 if r14.has("msl") else 0
	_expect(m13 == 0 and m14 > 10, "missiles: launchers on Rivet Guns from stage %d (%d of 100)" % [int(B.MSL_FROM), m14])
	# THE LESSON: planet 1, only its late waves, one at a time, never in a wave's first moments
	bc.stage = 8
	bc.waves = []
	for w in 11:
		bc.waves.append([["spitter", 1]])
	bc.time_alive = 100.0
	bc._wave_born = 90.0
	bc.wave_index = 2
	_expect(not bc._spot_ok(), "spotters: planet 1 keeps its early waves free of circles")
	bc.wave_index = 9
	_expect(bc._spot_ok(), "spotters: the lesson circle in a late wave of planet 1")
	bc._wave_born = 99.0
	_expect(not bc._spot_ok(), "spotters: none in a wave's first %.0f s" % float(B.SPOT_CALM))
	var sl: Dictionary = bc._make_enemy("spitter", Vector2(200.0, 250.0))
	sl["spotter"] = true
	_expect(bc._spot_try(sl, Vector2(200.0, 270.0)) == 2 and bc._spots.is_empty(), "spotters: a spotter holds its aim through a wave's first moments")
	bc.wave_index = 2
	_expect(bc._spot_try(sl, Vector2(200.0, 270.0)) == 0, "spotters: on planet 1's early waves it simply fires its ordinary shot")
	bc.wave_index = 9
	bc._wave_born = 90.0
	bc._spot_place(0, Vector2(200.0, 240.0))
	_expect(not bc._spot_ok(), "spotters: the lesson circle comes alone")
	bc._spots.clear()
	# THE BUDGET: 3 at once COUNTING a boss mark; a spotter holds fire while a mark is up; the boss waits when it is full
	bc.stage = 45
	bc.wave_index = 0
	bc._spot_place(1, Vector2(100.0, 240.0))
	bc._spot_place(1, Vector2(300.0, 240.0))
	var boss: Dictionary = bc._make_enemy("hive_mother", Vector2(240.0, 150.0))
	boss["lock"] = {"t": 0.5, "max": 1.0, "hold": 0.3, "base": false, "last": Vector2.ZERO, "vel": Vector2.ZERO, "at": Vector2(240.0, 600.0)}
	bc.enemies.append(boss)
	_expect(not bc._spot_ok(), "spotters: two circles and a boss mark make three: no fourth")
	var sp: Dictionary = bc._make_enemy("lancer", Vector2(200.0, 250.0))
	sp["spotter"] = true
	_expect(bc._spot_try(sp, Vector2(200.0, 270.0)) == 2 and bc._spots.size() == 2, "spotters: a spotter holds fire while a boss mark is up")
	boss.erase("lock")
	_expect(bc._spot_try(sp, Vector2(200.0, 270.0)) == 1 and bc._spots.size() == 3, "spotters: with the mark gone, the third circle goes down")
	_expect(bc._spot_try(sp, Vector2(200.0, 270.0)) == 0 and bc._spots.size() == 3, "spotters: three is the most; past it, the ordinary shot")
	boss.atk_t = 0.0001
	boss.atk_n = 0   # (her round starts with "aim")
	bc._boss_attack(boss, dt)
	_expect(not boss.has("lock") and int(boss.atk_n) == 0, "spotters: with three circles down a boss waits a breath before her mark")
	bc._spots.clear()
	_expect(bc._spot_try(sp, Vector2(200.0, 270.0)) == 2 and bc._spots.is_empty(), "spotters: while a boss waits for room for her mark, spotters hold (she is next)")
	# circles go wherever the shots are swept away: a new stage in the same scene, the win, a boss's entrance and fall
	var ssrc: String = FileAccess.get_file_as_string("res://battle.gd")
	for fn in ["func _start_stage(", "func _boss_arrives(", "func _boss_enter_step(", "func _boss_defeat_step("]:
		var a0: int = ssrc.find(fn)
		var a1: int = ssrc.find("\nfunc ", a0 + 5)
		_expect(a0 >= 0 and ssrc.substr(a0, a1 - a0).contains("_spots.clear()"), "spotters: %s clears the circles with the shots" % fn)
	var won0: int = ssrc.find("# STAGE WON: what the last enemies left in the air pops")
	_expect(won0 >= 0 and ssrc.substr(won0, 600).contains("_spots.clear()"), "spotters: the circles go when the stage is won")
	bc._boss_attack(boss, 0.3)
	_expect(boss.has("lock"), "spotters: and puts it down once there is room")
	bc.enemies.clear()
	bc.free()
	# THE AUTOPILOT steps out of circles (sharp: no missed decisions; and as it plays, a rate)
	var ai_miss: float = B.AI_MISS
	var hits := [0, 0]
	for sharp in 2:
		B.AI_MISS = 0.0 if sharp == 0 else ai_miss
		for trial in 30:
			var ba = B.new()
			ba.stage = 55
			ba.auto_on = true
			ba.pilot_hp = 100.0
			ba.pilot_hp_max = 100.0
			ba.inv_t = 0.0
			ba.soldier_pos = Vector2(120.0 + 8.0 * trial, 600.0)
			ba._ai_t = float(trial % 5) * 0.05
			ba._spot_place(1, Vector2(240.0, 240.0))
			for i in 60:
				ba._auto_pilot(dt)
				ba._spots_step(dt)
				ba.time_alive += dt
			if ba.pilot_hp < 100.0:
				hits[sharp] += 1
			ba.free()
	B.AI_MISS = ai_miss
	_expect(hits[0] == 0, "AUTO: steps out of a quickest-shrink circle every time when it misses no decision (%d of 30 hit)" % hits[0])
	_expect(hits[1] <= 8, "AUTO: as it plays (misses %.0f%% of its decisions), hit by at most 8 circles of 30 (%d)" % [ai_miss * 100.0, hits[1]])
	print("spotters: AUTO as it plays was hit by %d of 30 quickest-shrink circles" % hits[1])
	# THE AUTOPILOT breaks a missile's lock (sharp; and as it plays, a rate)
	var mh := [0, 0]
	for sharp in 2:
		B.AI_MISS = 0.0 if sharp == 0 else ai_miss
		for trial in 20:
			var bm = B.new()
			bm.stage = 15
			bm.auto_on = true
			bm.pilot_hp = 100.0
			bm.pilot_hp_max = 100.0
			bm.inv_t = 0.0
			bm.soldier_pos = Vector2(140.0 + 10.0 * trial, 620.0)
			bm._ai_t = float(trial % 5) * 0.05
			bm._msl_launch(Vector2(100.0 + 14.0 * trial, 250.0))
			var steps := 0
			while not bm.enemy_bullets.is_empty() and steps < 200:
				bm._auto_pilot(dt)
				bm._update_bullets(dt)
				bm.time_alive += dt
				steps += 1
			if bm.pilot_hp < 100.0:
				mh[sharp] += 1
			bm.free()
	B.AI_MISS = ai_miss
	_expect(mh[0] <= 2, "AUTO: breaks a missile's lock by sliding hard (%d of 20 hit with no missed decision)" % mh[0])
	print("missiles: AUTO as it plays was hit by %d of 20 missiles launched at it (no other threat)" % mh[1])
	# MISSILES pop harmlessly when the fuel ends: no bug hurt, the hero out of reach unhurt
	var bp = B.new()
	bp.stage = 15
	bp.pilot_hp = 100.0
	bp.pilot_hp_max = 100.0
	bp.inv_t = 0.0
	bp.soldier_pos = Vector2(240.0, 1000.0)   # (out of its reach: it runs dry on the way)
	var bugs: Array = []
	for i in 4:
		var bg: Dictionary = bp._make_enemy("mite", Vector2(220.0 + 15.0 * i, 200.0 + 90.0 * i))
		bg.hp = 50.0
		bg.hp_max = 50.0
		bp.enemies.append(bg)
		bugs.append(bg)
	bp._msl_launch(Vector2(240.0, 120.0))
	var fr := 0
	var tumbled := false
	while not bp.enemy_bullets.is_empty() and fr < 400:
		bp._update_bullets(dt)
		if not bp.enemy_bullets.is_empty() and float(bp.enemy_bullets[0].fuel) <= 0.0:
			tumbled = true
		fr += 1
	var all_whole := true
	for bg in bugs:
		all_whole = all_whole and is_equal_approx(float(bg.hp), 50.0)
	_expect(tumbled and bp.enemy_bullets.is_empty() and int(bp._ways_n.get("msl_popped", 0)) == 1, "missiles: out of fuel it tumbles and pops (%d frames)" % fr)
	_expect(all_whole and is_equal_approx(bp.pilot_hp, 100.0), "missiles: its pop hurts no bug and not him")
	# a tumbling one cannot hurt him
	bp._msl_launch(Vector2(240.0, 300.0))
	bp.enemy_bullets[0].fuel = -0.1
	bp.soldier_pos = Vector2(bp.enemy_bullets[0].pos)
	_expect(not bp._eb_hit(bp.enemy_bullets[0]), "missiles: a tumbling missile is harmless")
	bp.enemy_bullets.clear()
	# a live one on him: one normal shot
	bp.soldier_pos = Vector2(240.0, 600.0)
	bp._msl_launch(Vector2(240.0, 560.0))
	for i in 10:
		bp._update_bullets(dt)
	_expect(bp.pilot_hp < 100.0 and bp.pilot_hp >= 100.0 - float(B.GOO_DMG) * bp._enemy_hit() - 0.01, "missiles: a hit is one normal shot (hp %.1f)" % bp.pilot_hp)
	# SHOT DOWN: it pays like a small kill (a coin and points)
	bp.enemy_bullets.clear()
	bp.gems.clear()
	bp.soldier_pos = Vector2(240.0, 700.0)
	bp._msl_launch(Vector2(240.0, 300.0))
	var mp: Vector2 = bp.enemy_bullets[0].pos
	var s0: int = bp.score
	bp.bullets = [{"pos": mp + Vector2(0.0, 6.0), "vel": Vector2(0.0, -1.0), "dmg": 1.0, "r": 6.0, "tid": -2, "col": "cyan", "big": false, "pierce": false, "hits": []}]
	bp._update_bullets(dt)
	var coins := 0
	for g in bp.gems:
		coins += 1 if g.get("coin", false) else 0
	_expect(bp.enemy_bullets.is_empty() and bp.score - s0 == 25 and coins == 1 and int(bp._ways_n.get("msl_down", 0)) == 1, "missiles: shot down it pays a coin and 25 points (score +%d, coins %d)" % [bp.score - s0, coins])
	for bg in bugs:
		bg.clear()
	bp.enemies.clear()
	bp.free()

# ENEMY STYLES (battle.gd, ENEMY-VARIETY-PLAN.md): every diver keeps its role ("move"), the red line is the "lock"
# rush's alone; the Hive Stinger darts three times and reaches the dome; the Spitter's lob hurts only where it lands;
# the Hive Mother's clutch hatches her brood or dies to bolts; a Stinger escort is harmless until its third dart
func _check_styles() -> void:
	var B = load("res://battle.gd")
	_expect(B.STYLES, "enemy styles are on in the game (SIM_STYLES=0 only for the simulator)")
	for id in ["diver", "dart", "comet", "spike", "flash", "lancet"]:
		_expect(String(StageData.ENEMIES[id].move) == "dive" and StageData.ENEMIES[id].has("rush"), "styles: %s keeps its role and has a rush" % id)
	_expect(String(StageData.ENEMIES.lancet.rush) == "lock" and String(StageData.ENEMIES.diver.rush) == "darts", "styles: the Sentinel keeps the lock-on, the Hive darts")
	_expect(StageData.family_of("scout") == 0 and StageData.family_of("mite") == 1 and StageData.family_of("lancet") == 5, "styles: a bug's family by its own key")
	var bn = B.new()
	bn.stage = 8
	bn.soldier_pos = Vector2(240.0, 620.0)
	# the Stinger: three stops, three darts, on to the dome
	var d: Dictionary = bn._make_enemy("diver", Vector2(200.0, 230.0))
	_expect(bn._rush_of(d) == "darts", "styles: the Hive diver is a Stinger")
	d.target = Vector2(260.0, bn.BASE_Y - bn.DOME_RY * 0.85)
	bn._sting_start(d)
	var stops := 1
	var steps := 0
	var dt := 1.0 / 30.0
	while steps < 900 and float(d.pos.y) < bn.BASE_Y - bn.DOME_RY - 10.0:
		if String(d.state) == "stop":
			if bn._sting_twitch(d, dt):
				bn._sting_go(d, float(d.speed) * 2.0, false)
		elif not bn._sting_leg_done(d):
			d.pos += Vector2(d.dive_v) * dt
		else:
			stops += 1
		d.t = float(d.t) + dt
		steps += 1
	_expect(stops == 3 and int(d.sting) == 0 and float(d.pos.y) >= bn.BASE_Y - bn.DOME_RY - 10.0, "styles: a Stinger stops three times and reaches the dome (stops %d, y %.0f)" % [stops, float(d.pos.y)])
	_expect(bn._lunging(d), "styles: a Stinger in its darts counts as diving (fold, tilt)")
	# the lob: lands on its shadow, hurts him only there
	bn.pilot_hp = 100.0
	bn.pilot_hp_max = 100.0
	bn.inv_t = 0.0
	bn.shield = 0.0
	bn.enemy_bullets = []
	bn._lob(Vector2(240.0, 250.0), Vector2(240.0, 620.0), false)
	var lob: Dictionary = bn.enemy_bullets[0]
	var flying := 0
	while bn._lob_step(lob, dt) and flying < 400:
		lob.pos += Vector2(lob.vel) * dt
		flying += 1
	_expect(flying > 20 and bn.pilot_hp < 100.0, "styles: a lob flies a while, then splashes where he stands (hp %.0f)" % bn.pilot_hp)
	bn.pilot_hp = 100.0
	bn.inv_t = 0.0
	bn._lob(Vector2(240.0, 250.0), Vector2(100.0, 620.0), false)
	var lob2: Dictionary = bn.enemy_bullets[1]
	while bn._lob_step(lob2, dt):
		lob2.pos += Vector2(lob2.vel) * dt
	_expect(is_equal_approx(bn.pilot_hp, 100.0), "styles: a lob that lands away from him does nothing to him")
	# the clutch: hatches the brood after CLUTCH_T, at most CLUTCH_MAX alive
	var boss: Dictionary = bn._make_enemy("hive_mother", Vector2(240.0, 180.0))
	var live: Array = []
	_expect(bn._clutch_drop(boss, 3, live) and live.size() == 1 and String(live[0].type) == "clutch", "styles: the Hive Mother drops a clutch")
	var c: Dictionary = live[0]
	bn.enemies = [c, c.duplicate()]
	_expect(not bn._clutch_drop(boss, 3, live), "styles: at most %d clutches alive" % B.CLUTCH_MAX)
	bn.spawned = []
	var ct := 0
	while not c.has("hatched_out") and ct < 300:
		c.t = float(c.t) + dt
		bn._clutch_step(c, dt)
		ct += 1
	_expect(c.has("hatched_out") and bn.spawned.size() == 3 and bool(bn.spawned[0].get("hatchling", false)), "styles: an unshot clutch hatches three Scouts (%d)" % bn.spawned.size())
	bn.enemies = []
	bn.spawned = []
	# the Stinger escort: two harmless darts to a spot above him, a third at where he was at the wing-snap
	var h: Dictionary = bn._make_enemy("scout", Vector2(240.0, 450.0), true)
	h["esc"] = true
	h["escort"] = true
	h["esc_t"] = 0.0
	h["esc_dx"] = 0.0
	_expect(bn._rush_of(h) == "darts", "styles: a Hive escort hunts as a Stinger")
	bn._escort_step(h, dt)
	_expect(String(h.state) == "stop", "styles: the escort Stinger stops above him (no lock-on line)")
	var et := 0
	var seen_third := false
	while et < 600 and not h.has("esc_hit") and String(h.state) != "fly":
		bn._escort_step(h, dt)
		h.t = float(h.t) + dt
		if String(h.state) == "dive" and int(h.get("sting", 0)) == 0:
			seen_third = true
		if String(h.state) == "dive" and int(h.get("sting", 0)) > 0:
			_expect(Vector2(h.pos).distance_to(bn.soldier_pos) > 30.0, "styles: an escort's first darts stay above him")
		et += 1
	_expect(seen_third and (h.has("esc_hit") or String(h.state) == "fly"), "styles: the escort's third dart goes for him and hits or misses (state %s)" % String(h.state))
	bn.free()
	_check_styles_scrap()

# ENEMY STYLES, THE SCRAP (step 3): the Mite moves only straight down or sideways at its own pace down the screen; a
# Rivet Gun burst is three rivets on one line that lands at most once; the Dart flies its curve from a corner onto
# the dome no quicker than the old lock and dive; a Junk Bolt becomes a Mite in a Hulk (caps, no bolt from a rebuilt
# Mite); the Queen rides her rail and stops at its ends, her Darts in pairs; a Scrap escort hunts as a Dart
func _check_styles_scrap() -> void:
	var B = load("res://battle.gd")
	_expect(String(StageData.ENEMIES.dart.rush) == "missile" and String(StageData.ENEMIES.rivet.fire) == "burst" and String(StageData.ENEMIES.mite.way) == "drone" and String(StageData.ENEMIES.hulk.way) == "conveyor", "styles: the Scrap styles are set (missile, burst, drone, conveyor)")
	_expect(String(StageData.ENEMIES.dart.move) == "dive" and String(StageData.ENEMIES.rivet.move) == "hover" and String(StageData.ENEMIES.mite.move) == "flit" and String(StageData.ENEMIES.hulk.move) == "scurve", "styles: the Scrap keep their roles")
	var bn = B.new()
	bn.stage = 14
	bn.soldier_pos = Vector2(240.0, 620.0)
	var dt := 1.0 / 30.0
	# the Mite: straight legs only, its pace down the screen its own speed
	var m: Dictionary = bn._make_enemy("mite", Vector2(240.0, 100.0), true)
	var y0: float = float(m.pos.y)
	var diag := 0
	var stops := 0
	for k in 600:
		var p: Vector2 = m.pos
		bn._drone_step(m, dt)
		m.pos.x = clampf(float(m.pos.x), 16.0, bn.FIELD_W - 16.0)
		var mv: Vector2 = Vector2(m.pos) - p
		if absf(mv.x) > 0.01 and absf(mv.y) > 0.01:
			diag += 1
		if mv.length() < 0.001:
			stops += 1
	var pace: float = (float(m.pos.y) - y0) / (600.0 * dt)
	_expect(diag == 0 and stops > 30 and absf(pace / float(m.speed) - 1.0) < 0.15, "styles: a Mite moves only down or sideways, stops hard, and comes down at its speed (diagonal %d, pace %.0f of %.0f)" % [diag, pace, float(m.speed)])
	# the Rivet Gun: three rivets on one line, and a burst lands at most once
	var g: Dictionary = bn._make_enemy("rivet", Vector2(240.0, 260.0), true)
	bn.enemy_bullets = []
	bn._burst_start(g, Vector2(240.0, 290.0), Vector2.DOWN, 200.0, false)
	var bt := 0
	while g.has("bu_left") and bt < 60:
		bn._burst_step(g, dt)
		bt += 1
	var same := true
	for r in bn.enemy_bullets:
		same = same and int(r.bid) == int(bn.enemy_bullets[0].bid) and is_equal_approx(Vector2(r.vel).normalized().x, 0.0)
	_expect(bn.enemy_bullets.size() == 3 and same and g.has("rail_to"), "styles: a Rivet Gun burst is three rivets on one line, then it slides on (%d)" % bn.enemy_bullets.size())
	bn.pilot_hp = 100.0
	bn.pilot_hp_max = 100.0
	bn.inv_t = 0.0
	bn.bullets = []
	var one: Dictionary = bn.enemy_bullets[0]
	bn.enemy_bullets = [{"pos": bn.soldier_pos, "vel": Vector2.ZERO, "kind": "rivet", "ph": 0.0, "bid": int(one.bid), "bdmg": 8.0 / 3.0}]
	bn._update_bullets(0.0)
	var hp1: float = bn.pilot_hp
	bn.inv_t = 0.0
	bn.enemy_bullets = [{"pos": bn.soldier_pos, "vel": Vector2.ZERO, "kind": "rivet", "ph": 0.0, "bid": int(one.bid), "bdmg": 8.0 / 3.0}]
	bn._update_bullets(0.0)
	_expect(hp1 < 100.0 and is_equal_approx(bn.pilot_hp, hp1), "styles: a burst's second rivet does nothing once the first has landed (%.1f, %.1f)" % [hp1, bn.pilot_hp])
	# the Dart: from a corner onto the dome over a pod, no quicker than the old way, never stopping once off
	bn._pods = [{"mount": 0, "pos": Vector2(65.0, bn.BASE_Y - 30.0), "drop": 1.0, "held_by": -1}]
	var d: Dictionary = bn._make_enemy("dart", Vector2(28.0, 92.0), true)
	_expect(bn._rush_of(d) == "missile", "styles: the Scrap diver is a missile")
	bn._mis_wave(d, StageData.ENEMIES.dart)
	var t_old: float = bn._mis_time(d, StageData.ENEMIES.dart, 60.0, bn.BASE_Y - bn.DOME_RY * 0.85)
	var centre := Vector2(bn.FIELD_W * 0.5, bn.BASE_Y)
	var ft := 0.0
	var still := 0
	while ft < 20.0 and not Backdrop.inside_field(centre, bn.DOME_RX, bn.DOME_RY, d.pos):
		var dp: Vector2 = d.pos
		var flaring: bool = float(d.mhold) > 0.0
		bn._mis_step(d, dt)
		if not flaring and Vector2(d.pos).distance_to(dp) < 0.01:
			still += 1
		ft += dt
	_expect(d.has("mpp") and String(d.state) == "dive" and bn._lunging(d) and still == 0, "styles: a Dart dives at a pod on a curve and never stops on the way")
	_expect(ft < 20.0 and ft >= t_old * 0.9, "styles: a Dart reaches the dome no quicker than the old fly, lock and dive (%.2f s, old %.2f s)" % [ft, t_old])
	# Rebuild: a Junk Bolt near a Hulk becomes a Mite; a rebuilt Mite never leaves a bolt; the caps
	bn.stage = 14
	bn._preview = false
	var hk: Dictionary = bn._make_enemy("hulk", Vector2(240.0, 400.0), true)
	var jb: Dictionary = bn._make_enemy("bolt", Vector2(240.0, 300.0), true)
	jb.t = 0.5
	bn.enemies = [hk, jb]
	bn.spawned = []
	bn._rb_wave = 0
	var rt := 0
	var opened := false
	while bn.spawned.is_empty() and rt < 300:
		bn._ways_tick(dt)
		for o in bn.enemies:
			var pv: Vector2 = o.pos
			bn._ways_move(o, pv, dt)
		opened = opened or float(hk.get("ext", 0.0)) > 0.5
		rt += 1
	_expect(bn.spawned.size() == 1 and String(bn.spawned[0].type) == "mite" and bn.spawned[0].has("rebuilt") and opened and absf(float(rt) * dt - B.REB_T) < 1.2, "styles: a Hulk pulls in a Junk Bolt, opens its panels and builds a Mite (%.1f s)" % (float(rt) * dt))
	var rm: Dictionary = bn.spawned[0]
	bn.spawned = []
	for k in 60:
		bn._ways_kill(rm)
	_expect(bn.spawned.is_empty(), "styles: a rebuilt Mite never leaves a Junk Bolt")
	var jb2: Dictionary = bn._make_enemy("bolt", Vector2(240.0, 300.0), true)
	jb2.t = 0.5
	hk.erase("rb_t")
	bn.enemies = [hk, jb2]
	bn._rb_wave = B.REB_WAVE
	bn._ways_tick(dt)
	bn._ways_move(jb2, Vector2(jb2.pos), dt)
	_expect(Vector2(jb2.pos).is_equal_approx(Vector2(240.0, 300.0)), "styles: past %d Mites a wave a bolt is not pulled" % B.REB_WAVE)
	# the Queen: a crane on her rail, stops at its ends, her Darts in pairs at every other stop, her own round
	var q: Dictionary = bn._make_enemy("queen", Vector2(240.0, 290.0), true)
	q["arrived"] = true
	_expect(bn._boss_round(q) == B.QUEEN_ROUND and B.QUEEN_ROUND.has("burst") and B.QUEEN_ROUND.has("special"), "styles: the Salvage Queen fires bursts and keeps her special")
	var live: Array = []
	var x_lo := 9999.0
	var x_hi := -9999.0
	var stopped := 0
	var qy: float = float(q.pos.y)
	for k in 900:
		bn._crane_step(q, StageData.ENEMIES.queen, true, dt, live)
		x_lo = minf(x_lo, float(q.pos.x))
		x_hi = maxf(x_hi, float(q.pos.x))
		if bn._crane_stopped(q):
			stopped += 1
	var pairs_ok: bool = live.size() >= 2 and live.size() % 2 == 0
	for o in live:
		pairs_ok = pairs_ok and o.has("mis")
	_expect(x_lo >= bn.FIELD_W * 0.22 - 1.0 and x_hi <= bn.FIELD_W * 0.78 + 1.0 and x_hi - x_lo > 200.0 and stopped > 100 and is_equal_approx(float(q.pos.y), qy), "styles: the Queen rides her rail end to end and stops at each end (%.0f-%.0f, %d stopped)" % [x_lo, x_hi, stopped])
	_expect(pairs_ok, "styles: angry, her Darts come in pairs, on their curves (%d)" % live.size())
	# a Scrap escort hunts as a Dart: a curve fixed at launch from the side, at where he was
	var h: Dictionary = bn._make_enemy("mite", Vector2(240.0, 440.0), true)
	h["esc"] = true
	h["escort"] = true
	h["esc_t"] = 0.0
	h["esc_dx"] = 0.0
	bn.inv_t = 0.0
	bn.pilot_hp = 100.0
	_expect(bn._rush_of(h) == "missile", "styles: a Scrap escort hunts as a missile")
	bn._escort_step(h, dt)
	_expect(String(h.state) == "dive" and h.has("mis"), "styles: the escort Dart sets off on its curve (no lock-on line)")
	var t_esc: float = B.ESCORT_LOCK + (Vector2(240.0, 440.0).distance_to(bn.soldier_pos) - float(h.r) - 14.0) / (float(h.speed) * B.ESCORT_DIVE)   # (the old dive, to the moment it touched him)
	var et := 0.0
	while et < 10.0 and not h.has("esc_hit") and String(h.state) != "fly":
		bn._escort_step(h, dt)
		et += dt
	_expect(h.has("esc_hit") and et >= t_esc * 0.9, "styles: the escort Dart reaches where he stood no quicker than the old lock and dive (%.2f s, old %.2f s)" % [et, t_esc])
	bn.free()

# ENEMY BRAINS (battle.gd, REVIEW-enemy-brains.md): none before stage 11, each from its own stage; a sidestep
# leans then dashes out of his column and cannot repeat at once; a flanker's curve never comes low; a pack
# breaks when its leader dies; a smart shooter aims ahead of him; a plate stops bolts from below only over its width
func _check_brains() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	bn.stage = 10
	var none := true
	for k in ["sidestep", "flank", "leader", "aim", "bearer"]:
		if bn._brain_p(k, 11, 1.0) > 0.0:
			none = false
	_expect(none and B.SS_FROM >= 11 and B.FLANK_FROM >= 11 and B.LEADER_FROM >= 11 and B.AIM_FROM >= 11 and B.BEARER_FROM >= 11, "enemy brains: nothing before stage 11")
	bn.stage = B.SS_FROM
	_expect(bn._brain_p("sidestep", B.SS_FROM, B.SS_SHARE) > 0.0 and bn._brain_p("flank", B.FLANK_FROM, B.FLANK_SHARE) == 0.0, "enemy brains: the sidestep first, the flank later")
	bn.stage = 30
	bn.soldier_pos = Vector2(240.0, 600.0)
	var e: Dictionary = bn._make_enemy("scout", Vector2(300.0, 300.0))
	e["sidestep"] = true
	e.hp = 50.0
	bn.enemies.append(e)
	bn._brains_hit(e, 1.0)
	_expect(float(e.get("ss_lean", 0.0)) > 0.0 and float(e.get("ss_side", 0.0)) > 0.0, "a hit sidestepper leans away from the hero")
	for i in 30:
		var prev: Vector2 = e.pos
		bn._brains_move(e, prev, 1.0 / 30.0)
		bn.time_alive += 1.0 / 30.0
	_expect(float(e.pos.x) > 335.0, "and dashes out of his column (x %.0f)" % float(e.pos.x))
	var n0: int = int(e.get("ss_n", 0))
	bn._brains_hit(e, 1.0)
	_expect(int(e.get("ss_n", 0)) == n0, "a sidestep cannot repeat during its cooldown")
	var f: Dictionary = bn._make_enemy("drifter", Vector2(240.0, 60.0))
	bn._flank_start(f, -1.0, 90.0, 300.0, 0.2)
	var low := 0.0
	var steps := 0
	while f.has("flank") and steps < 600:
		bn._flank_step(f, 1.0 / 30.0)
		low = maxf(low, float(f.pos.y))
		steps += 1
	_expect(not f.has("flank") and low <= bn.FIELD_H * B.FLANK_LOW + 0.5 and absf(float(f.pos.x) - 300.0) < 1.0, "a flanker curves in high and ends at its spot (lowest %.0f)" % low)
	var pack: Array = []
	for i in 3:
		var m: Dictionary = bn._make_enemy("probe", Vector2(200.0 + 40.0 * i, 200.0))
		pack.append(m)
		bn.enemies.append(m)
	pack[1]["leader"] = true
	for m in pack:
		m["pack"] = int(pack[1].id)
		m["pack_left"] = B.LEADER_HOLD
	bn._brains_tick(1.0 / 30.0)
	_expect(float(pack[0].get("form_t", 0.0)) > 0.0 and pack[0].has("pack"), "a pack holds formation while its leader lives")
	bn.enemies.erase(pack[1])
	bn._brains_tick(1.0 / 30.0)
	_expect(not pack[0].has("pack") and float(pack[0].get("daze_t", 0.0)) > 0.0 and float(pack[2].get("daze_t", 0.0)) > 0.0, "its leader dead, the pack scatters dazed")
	var g: Dictionary = bn._make_enemy("gunner", Vector2(240.0, 250.0))
	bn._hero_v = Vector2(200.0, 0.0)
	_expect(bn._brain_aim(g, Vector2(240.0, 250.0), 200.0) == bn.soldier_pos, "a plain shooter aims where he is")
	g["aim_lead"] = true
	_expect(float(bn._brain_aim(g, Vector2(240.0, 250.0), 200.0).x) > bn.soldier_pos.x + 40.0, "a smart shooter aims where he is going")
	var w: Dictionary = bn._make_enemy("bulwark", Vector2(240.0, 300.0))
	w["plate"] = 100.0
	w["plate_max"] = 100.0
	bn.enemies.append(w)
	var yp: float = 300.0 + float(w.r) + 8.0
	bn._brains_tick(1.0 / 30.0)   # (the game gathers the frame's bearers here)
	var bolt := {"pos": Vector2(250.0, yp - 4.0), "vel": Vector2(0.0, -600.0), "dmg": 5.0, "r": 4.0}
	_expect(bn._plate_block(bolt, 1.0 / 30.0) and float(w.plate) < 100.0, "a bearer's plate stops a bolt from below")
	var side_bolt := {"pos": Vector2(240.0 + bn._plate_half(w) + 6.0, yp - 4.0), "vel": Vector2(0.0, -600.0), "dmg": 5.0, "r": 4.0}
	_expect(not bn._plate_block(side_bolt, 1.0 / 30.0), "a bolt beside the plate goes past it")
	var keep: Array = bn.enemies.duplicate()
	bn.enemies.clear()
	bn.enemies.append(w)
	bn._brains_tick(1.0 / 30.0)
	bn.soldier_pos.x = 240.0
	bn._ai_x = -1.0
	var tries := 0
	while bn._ai_x < 0.0 and tries < 40:
		bn._ai_t = 0.0
		bn._auto_pilot(0.0)
		tries += 1
	_expect(bn._ai_x >= 0.0 and absf(bn._ai_x - 240.0) > bn._plate_half(w), "AUTO flies out from under a plate (to %.0f)" % bn._ai_x)
	bn.enemies.clear()
	bn.enemies.append_array(keep)
	var deep: Dictionary = bn._make_enemy("probe", Vector2(240.0, bn.FIELD_H * B.LEADER_LOW + 30.0))
	var dl: Dictionary = bn._make_enemy("probe", Vector2(280.0, 100.0))
	dl["leader"] = true
	deep["pack"] = int(dl.id)
	deep["pack_left"] = B.LEADER_HOLD
	bn.enemies.append(deep)
	bn.enemies.append(dl)
	bn._brains_tick(1.0 / 30.0)
	_expect(float(deep.get("form_t", 0.0)) <= 0.0, "a leader never holds its pack low in the sky")
	B.BRAINS = false
	_expect(bn._brain_p("sidestep", B.SS_FROM, 1.0) == 0.0, "SIM_BRAINS=0 turns them all off")
	B.BRAINS = true
	bn.free()

# THE MOTION CORE (MOTION-STANDARD.md phase 1): springs, Motion, the curves, VelocityTracker, Gesture, the fight's
# cap, and the lint ratchet (tools/dev/motion_unit.gd, tools/dev/motion_lint.txt); the autoload is in place and
# PerfIdle is gone from the autoloads (Motion owns the frame policy)
func _check_motion_core() -> void:
	for f in load("res://tools/dev/motion_unit.gd").run():
		_fail(String(f))
	_expect(root.get_node_or_null("Motion") != null and root.get_node_or_null("PerfIdle") == null, "motion: Motion is an autoload and PerfIdle is not")
	var mo: Node = root.get_node_or_null("Motion")
	if mo != null:
		_expect(mo.process_mode == Node.PROCESS_MODE_ALWAYS or not mo.is_node_ready(), "motion: Motion runs while the game is paused")

# the Try window (FightPreview: a SubViewport) is never held to the rest cap: open, 5 s without a touch, the
# menus still have no frame cap (the old PerfIdle never rested it either; review of phase 1)
func _check_motion_preview_rest() -> void:
	var mo: Node = root.get_node_or_null("Motion")
	if mo == null:
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(8, 8)
	root.add_child(vp)
	mo.set("_touch_t", float(mo.get("_now")) - 5.0)
	mo.set("_legacy_t", 0.0)
	for i in 4:
		await process_frame
	_expect(Engine.max_fps == 0 and not bool(mo.get("resting")), "motion: a fight preview left 5 s without a touch keeps the full rate (max_fps %d)" % Engine.max_fps)
	vp.queue_free()
	await process_frame

func _fail(msg: String) -> void:
	fails += 1
	printerr("FAIL: " + msg)

func _expect(ok: bool, msg: String) -> void:
	if not ok:
		_fail(msg)

# COOLDOWNS FROM LEVELLING (Rudy 2026-12-02; Heroes.CD_*): the hero s level, the weapon s Lv.15, the Reactor s
# levels and the drone s levels cut the waits a little; only these new cuts are capped (CD_NEW_CAP)
func _check_cooldowns() -> void:
	_expect(is_equal_approx(Heroes.cd_cut_hero(9), 0.0) and is_equal_approx(Heroes.cd_cut_hero(10), 0.02) and is_equal_approx(Heroes.cd_cut_hero(45), 0.08) and is_equal_approx(Heroes.cd_cut_hero(100), 0.2), "hero: -2% ability wait every 10th level")
	_expect(is_equal_approx(Heroes.cd_cut_weapon(14), 0.0) and is_equal_approx(Heroes.cd_cut_weapon(15), 0.05), "weapon: -5% ability wait from Lv.15")
	_expect(is_equal_approx(Base.pulse_cut("reactor", 10), 0.2) and is_equal_approx(Base.pulse_cut("armory", 10), 0.0), "Reactor: -2% pulse wait a level, other buildings nothing")
	_expect(is_equal_approx(DroneData.pulse_cut(20), 0.1) and is_equal_approx(DroneData.pulse_cut(1), 0.005), "drone: -0.5% pulse wait a level")
	# LATE LEVELS COUNT MORE (REVIEW-buildings-2.md): early levels as before, late ones worth more
	_expect(is_equal_approx(Base.amount("armory", 4), 0.12) and Base.amount("armory", 10) > 0.3 + 0.1 and Base.amount("shield_gen", 8) > Base.amount("shield_gen", 7) + 0.08, "buildings: Lv.1-4 a straight line, later levels add more (got %.3f at Lv.10)" % Base.amount("armory", 10))
	_expect(is_equal_approx(Research.amount("ammunition", 2), 0.04) and is_equal_approx(Research.amount("ammunition", 5), 0.22) and is_equal_approx(Research.amount("salvage", 5), 0.15) and Research.pct("ammunition", 5) == 22, "lab: Lv.1-2 as before, Lv.5 = 11 x per; Salvage (coins) stays straight")
	var rbs := {"research": {"levels": {"ammunition": 5, "salvage": 5}}}
	_expect(is_equal_approx(float(Research.bonus(rbs).damage), 0.22) and is_equal_approx(float(Research.bonus(rbs).coins), 0.15), "lab: the fight reads the same numbers the page shows")
	_expect(is_equal_approx(DroneData.shot_base(1), 0.8) and is_equal_approx(DroneData.shot_base(5), 0.8) and DroneData.shot_base(20) > 1.3, "drone: its shot is the old 0.8 to weapon Lv.5, then keeps pace with the weapon")
	_expect(is_equal_approx(DroneData.level_mult(6), 2.25) and DroneData.level_mult(10) > 4.0 and is_equal_approx(DroneData.star_power(2), 1.08) and DroneData.star_power(5) > 2.0, "drone: Lv.1-6 and stars 1-2 as before, later ones worth more")
	_expect(is_equal_approx(DroneData.star_power(10) - DroneData.star_power(5), Gates.power_mult(10) - Gates.power_mult(5)), "drone: red stars add only what Gates gives (the extra stops at 5 gold stars)")
	_expect(is_equal_approx(Base.amount("repair_bay", 10), 0.15) and is_equal_approx(Base.amount("radar", 10), 0.8), "buildings: Repair Bay and Radar stay a straight line")
	_expect(float(preload("res://battle.gd").REPAIR_CAP) <= 0.2 and float(preload("res://battle.gd").ABILITY_FLOOR) >= 0.5, "battle: Repair Bay mends at most 20%% a wave, buildings and lab at most halve the ability wait")
	# WORDING (2026-12-02): the numbers the menus show must match the fight's
	var bw: Dictionary = (preload("res://battle.gd") as Script).get_script_constant_map()
	_expect(is_equal_approx(Base.PULSE_WAIT, float(bw.PULSE_CD)) and is_equal_approx(Base.NOVA_WAIT, float(bw.NOVA_WAIT_K)), "words: the Core Pulse cooldown shown = battle.gd PULSE_CD / NOVA_WAIT_K")
	_expect(String(Cards.FUSIONS.sig_rook.stats[0]) == "A free %d s Volley every %d s" % [roundi(float(bw.SIGP_ROOK_T)), roundi(float(bw.SIGP_ROOK_EVERY))] and String(Cards.FUSIONS.sig_frost.stats[0]) == "Slowed enemies take +%d%% damage" % roundi(float(bw.SIGP_FROST_BRITTLE) * 100.0) and String(Cards.FUSIONS.sig_orbit.stats[0]) == "Every %dth shot: %sx, pierces all" % [int(bw.SIGP_ORBIT_EVERY), str(float(bw.SIGP_ORBIT_MULT))] and String(Cards.FUSIONS.sig_blaze.stats[0]) == "Every %d kills: a free Roar" % int(bw.SIGP_BLAZE_KILLS), "words: a signature's own power shown = battle.gd SIGP_* (the flat +25%% damage is gone, LONGEVITY-MAP.md 4a)")
	_expect(String(Cards.FUSIONS.railstorm.stats[0]) == "A beam every %d s, held %.1f s" % [roundi(float(bw.BEAM_CD)), float(bw.BEAM_T)] and String(Cards.FUSIONS.storm_volley.stats[1]) == "A fan of %d bolts every %d s" % [int(bw.FAN_N), roundi(float(bw.FAN_CD))], "words: Railshot and Storm Volley numbers = battle.gd")
	_expect(String(Cards.FUSIONS.flak_wall.stats[1]) == "A wall every %d s for %.1f s" % [roundi(float(bw.WALL_CD)), float(bw.WALL_T)] and String(Cards.FUSIONS.guardian_wing.stats[1]) == "Drone damage x%.1f" % float(bw.WM_DRONE), "words: Flak Wall and Guardian Wing numbers = battle.gd")
	for wid in Cards.FUSIONS:
		_expect(Cards.flavour(String(wid)) != "" and not Cards.stats(String(wid)).is_empty(), "words: evolution %s has a flavour line and a stat list" % wid)
	for wid in Cards.CARDS:
		_expect(Cards.flavour(String(wid)) != "" and not Cards.stats(String(wid)).is_empty() and not Cards.flavour(String(wid)).contains("%"), "words: card %s has a flavour line (no numbers) and a stat line" % wid)
	for wid in Heroes.ABILITIES:
		_expect(not Array(Heroes.ABILITIES[wid].get("stats", [])).is_empty(), "words: %s's ability lists what it gives" % wid)
	_expect(Heroes.cd_line(0.04) == "Ability wait -4%" and Heroes.cd_line(0.005, "Pulse wait") == "Pulse wait -0.5%" and Heroes.cd_line(0.0) == "", "the line the pages show (got '%s')" % Heroes.cd_line(0.04))
	var lo := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 9}}}
	var hi := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 30}}}
	var a0 := float(Heroes.stats(lo).ability_cd)
	var a1 := float(Heroes.stats(hi).ability_cd)
	_expect(is_equal_approx(a1, a0 * 0.94) and is_equal_approx(float(Heroes.stats(hi).ability_base), Heroes.ability_cd(1)), "Rook Lv.30 waits 6%% less than at Lv.9: %.1f s -> %.1f s" % [a0, a1])
	var t0 := Heroes.cd_total(lo, 70.0)
	_expect(is_equal_approx(float(t0.ability), a0) and is_equal_approx(float(t0.pulse), 70.0), "a bare kit: the totals are the plain waits (got %.1f s, %.1f s)" % [float(t0.ability), float(t0.pulse)])
	# a maxed kit: Reactor Lv.10, the Lab s Power Grid full, the drone Lv.20, Rook Lv.100: no floor takes back
	# what the older sources give, and the hero s level cut still counts on top of them
	var mx := {"stage_unlocked": 99, "pilot_xp": Turrets.xp_for_level(40), "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 100}},
		"base": {"slots": ["reactor", "", "", ""], "levels": {"reactor": 10}}, "research": {"levels": {"power_grid": Research.MAX_LEVEL}}, "drone": {"level": 20, "stars": {"scout": Gates.MAX_STAR}}}   # (Lv.20 needs its body at red 5: DroneData.eff_level)
	var tm := Heroes.cd_total(mx, 70.0)
	var mx0: Dictionary = mx.duplicate(true)
	mx0.hero.levels.rook = 9
	var tm0 := Heroes.cd_total(mx0, 70.0)
	_expect(absf(float(tm.ability) - float(tm0.ability) * 0.8) < 0.01 and float(tm.ability) < float(tm.ability_base) * 0.6, "a maxed kit: Rook Lv.100 waits 20%% less than at Lv.9 on top of Reactor and Lab (%.1f s -> %.1f s of %.0f s)" % [float(tm0.ability), float(tm.ability), float(tm.ability_base)])
	_expect(absf(float(tm.pulse) - 70.0 * 0.8 * 0.9) < 0.01, "a maxed kit: pulse wait %.1f s (Reactor -20%%, drone -10%%)" % float(tm.pulse))
	_expect(Heroes.cd_cut_hero(100) + Heroes.cd_cut_weapon(15) <= Heroes.CD_NEW_CAP and Base.pulse_cut("reactor", Base.MAX_LEVEL) <= Heroes.CD_NEW_CAP, "the levelling cuts stay inside their own cap")

# THE MENU PASS (2026-12-02, REVIEW-menu-pass.md): the Home pods sheet offers ONE open (the free pod, else the
# grandest keycard held, else none: then its gold button is "All pods"); the pop-ups moved onto the house sheet
# close with the phone's Back (AppGuard.close_top_sheet finds their dim)
func _check_menu_pass() -> void:
	var hub_s: GDScript = load("res://hub.gd")
	var st: GDScript = load("res://store.gd")
	var sv := {"stage_unlocked": 40}
	if int(st.free_left_s(sv, "chest_u", int(st.DAY_S))) == 0:
		_expect(hub_s.pod_main(sv, {"key_e": 2}) == ["u", "free"], "pods sheet: the free pod is the gold button first")
	st._mark_free(sv, "chest_u")
	_expect(hub_s.pod_main(sv, {"key_u": 3, "key_e": 1}) == ["e", "key"], "pods sheet: free used, the Epic keycard is next")
	_expect(hub_s.pod_main(sv, {"key_u": 1}) == ["u", "key"], "pods sheet: only an Uncommon keycard")
	_expect(hub_s.pod_main(sv, {}).is_empty(), "pods sheet: nothing to open = the gold button is All pods")
	var guard: GDScript = load("res://app_guard.gd")
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	Energy.show_short(host, 99)
	_expect(host.get_child_count() == 1 and guard.close_top_sheet(host), "not enough power: the house sheet, Back closes it")
	var r := UIKit.sheet_frame(host)
	_expect(guard.close_top_sheet(host) and (r.layer as Control).is_queued_for_deletion(), "a sheet_frame closes with Back")
	_check_sheet_drag(host)
	_check_motion(host)
	_check_motion_fx(host)
	host.queue_free()

# DRAG A SHEET DOWN TO CLOSE IT (sheet_drag.gd, Rudy 2026-12-02: "like the Android app drawer"). No layout runs
# headless, so the sheet is given its place by hand (480 wide, 400 tall, resting at the bottom of 960).
func _sheet_for_drag(host: Control, closes: Array) -> Dictionary:
	var r := UIKit.sheet_frame(host, func(): closes[0] = int(closes[0]) + 1)
	var p: Control = r.panel
	p.set_anchors_preset(Control.PRESET_TOP_LEFT)
	p.position = Vector2(0, 560)
	p.size = Vector2(480, 400 + SheetDrag.LIP)
	var sc: KineticScroll = (r.drag as SheetDrag).sc
	sc.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sc.position = Vector2(18, 40)   # (in the sheet: 600 to 800 on the screen)
	sc.size = Vector2(444, 200)
	return r

func _press(x: float, y: float, down: bool) -> InputEventMouseButton:
	if down:   # a new touch: the last one ended (Motion ends a touch at its real lift; these events are fed by hand)
		Gesture.touch_ended()
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = Vector2(x, y)
	return e

func _move(x: float, y: float) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = Vector2(x, y)
	return e

# press at (x, y0), move down to y1 in `steps` over `secs`, let go: -> the drag node
func _drag_sheet(r: Dictionary, y0: float, y1: float, steps: int, secs: float) -> SheetDrag:
	var d: SheetDrag = r.drag
	d.feed(_press(240, y0, true), 10.0)
	for i in steps:
		d.feed(_move(240, lerpf(y0, y1, float(i + 1) / float(steps))), 10.0 + secs * float(i + 1) / float(steps))
	d.feed(_press(240, y1, false), 10.0 + secs + 0.01)
	return d

func _check_sheet_drag(host: Control) -> void:
	var closes: Array = [0]
	# a slow pull past 30 % of the height: it closes, through the same path as Back (on_close once)
	var r := _sheet_for_drag(host, closes)
	var d: SheetDrag = r.drag
	_expect(d != null and r.layer.get_node_or_null("SheetDrag") == d, "every house sheet has its drag")
	d.feed(_press(240, 570, true), 10.0)
	_expect(not d.feed(_move(240, 576), 10.05), "sheet drag: 6 px is still a tap (nothing taken)")
	_expect(d.feed(_move(240, 640), 10.4), "sheet drag: past the slop the sheet takes the drag (no jump)")
	d.feed(_move(240, 704), 10.6)
	_expect(absf(d.offset() - 128.0) < 0.5, "sheet drag: it follows 1:1 from the move that took it (phase 4, as Android: %.1f px for 64 + 64 px)" % d.offset())
	_expect((r.dim as Control).modulate.a < 1.0, "sheet drag: the dim fades with the drag")
	d.feed(_move(240, 780), 11.0)
	d.feed(_press(240, 780, false), 11.5)
	_expect(int(closes[0]) == 1 and (r.layer as Control).is_queued_for_deletion(), "sheet drag: 140 of 400 px (35 %) closes it, on_close once")
	# a short slow drag springs back and stays open
	closes[0] = 0
	r = _sheet_for_drag(host, closes)
	d = _drag_sheet(r, 570, 640, 8, 1.2)
	_expect(int(closes[0]) == 0 and not (r.layer as Control).is_queued_for_deletion() and absf(d.offset()) < 0.5, "sheet drag: a short slow pull springs back")
	# pulled up past its rest: a small rubber band, never more than RUBBER
	d.feed(_press(240, 700, true), 20.0)
	d.feed(_move(240, 715), 20.1)
	d.feed(_move(240, 400), 20.3)
	_expect(d.offset() < 0.0 and d.offset() > -SheetDrag.RUBBER - 0.1, "sheet drag: up past its rest is a small rubber band (%.1f)" % d.offset())
	d.feed(_press(240, 400, false), 21.0)
	_expect(absf(d.offset()) < 0.5 and int(closes[0]) == 0, "sheet drag: let go above its rest = back to rest")
	# a quick short flick closes it
	d = _drag_sheet(r, 570, 640, 4, 0.05)
	_expect(int(closes[0]) == 1, "sheet drag: a quick flick of 70 px closes it")
	# a list scrolled down scrolls: the pull goes to the sheet only once the list is at its top
	closes[0] = 0
	r = _sheet_for_drag(host, closes)
	d = r.drag
	d._test_scroll = 120
	d.feed(_press(240, 650, true), 30.0)
	_expect(not d.feed(_move(240, 700), 30.2) and absf(d.offset()) < 0.5, "sheet drag: a scrolled list keeps the drag")
	d._test_scroll = 0
	_expect(not d.feed(_move(240, 705), 30.3), "sheet drag: list just reached its top: the pull counts from here")
	_expect(d.feed(_move(240, 730), 30.5), "sheet drag: list at its top, still pulling down: the sheet takes it")
	d.feed(_move(240, 760), 30.7)
	_expect(absf(d.offset() - 55.0) < 0.5, "sheet drag: ... and follows from there (from the move before the one that took it: %.1f)" % d.offset())
	d.feed(_press(240, 760, false), 31.5)
	_expect(int(closes[0]) == 0 and absf(d.offset()) < 0.5, "sheet drag: a short pull from the list springs back")
	# a press outside the sheet (on the dim) is never a drag; only the TOP sheet answers a press
	d.feed(_press(240, 200, true), 40.0)
	_expect(not d.feed(_move(240, 400), 40.3), "sheet drag: a press on the dim is not a drag")
	d.feed(_press(240, 400, false), 40.5)
	var top := _sheet_for_drag(host, [0])
	var ev := _press(240, 570, true)
	(top.drag as SheetDrag).feed(ev, 50.0)
	d.feed(ev, 50.0)
	(top.drag as SheetDrag).feed(_move(240, 700), 51.0)
	_expect(not d.feed(_move(240, 700), 51.0) and absf(d.offset()) < 0.5, "sheet drag: the sheet under another one stays put")
	UIKit.close_sheet(top.layer)
	UIKit.close_sheet(r.layer)
	# taken while still rising (part way down): only what the finger adds counts, a short pull settles
	closes[0] = 0
	r = _sheet_for_drag(host, closes)
	d = r.drag
	d.slider.position.y = 250.0
	d.feed(_press(240, 820, true), 60.0)
	d.feed(_move(240, 840), 60.3)
	d.feed(_move(240, 860), 60.6)
	d.feed(_press(240, 860, false), 61.2)
	_expect(int(closes[0]) == 0 and absf(d.offset()) < 0.5, "sheet drag: a short pull taken mid-rise settles open (not closed)")
	# a sheet opened inside an older sheet's layer is the top one, though the older one is later in _input order
	var inner := _sheet_for_drag(r.layer, [0])
	var ev2 := _press(240, 570, true)
	_expect(not d.feed(ev2, 70.0), "sheet drag: the older sheet lets the newer one have the press")
	(inner.drag as SheetDrag).feed(ev2, 70.0)
	_expect((inner.drag as SheetDrag).feed(_move(240, 640), 70.3) and absf(d.offset()) < 0.5, "sheet drag: the newer sheet inside the older one takes the drag")
	(inner.drag as SheetDrag).feed(_press(240, 640, false), 71.5)
	UIKit.close_sheet(inner.layer)
	# a Moment over the sheet: a finger on it never drags the sheet underneath
	var cover := Control.new()
	cover.add_to_group("sheet_cover")
	host.add_child(cover)
	d.feed(_press(240, 570, true), 80.0)
	_expect(not d.feed(_move(240, 640), 80.3) and absf(d.offset()) < 0.5, "sheet drag: a Moment over the sheet keeps its touches")
	d.feed(_press(240, 640, false), 80.5)
	cover.free()
	UIKit.close_sheet(r.layer)
	# (phase 4) a locked drawer (the Expedition station sheet): a long quick pull only stretches it, never past the
	# rubber band, and it stays; a tap on its dim does nothing; Back is not taken by it
	closes[0] = 0
	var lk := UIKit.sheet_frame(host, func(): closes[0] = int(closes[0]) + 1, UIKit.SURF_NONE, {"lock": true})
	var lp: Control = lk.panel
	lp.set_anchors_preset(Control.PRESET_TOP_LEFT)
	lp.position = Vector2(0, 560)
	lp.size = Vector2(480, 400 + SheetDrag.LIP)
	var ld: SheetDrag = lk.drag
	ld.feed(_press(240, 570, true), 90.0)
	ld.feed(_move(240, 600), 90.02)
	ld.feed(_move(240, 800), 90.05)
	_expect(ld.offset() > 0.0 and ld.offset() < SheetDrag.RUBBER, "sheet drag: a locked drawer only stretches (%.1f u for a 230 u pull)" % ld.offset())
	ld.feed(_press(240, 800, false), 90.06)
	_expect(int(closes[0]) == 0 and not (lk.layer as Control).is_queued_for_deletion() and absf(ld.offset()) < 0.5, "sheet drag: a locked drawer stays after a flick")
	(lk.dim as Button).pressed.emit()
	_expect(int(closes[0]) == 0 and not (lk.layer as Control).has_meta("closing"), "sheet drag: a tap on a locked drawer's dim does nothing")
	UIKit.close_sheet(lk.layer)
	_expect((lk.layer as Control).is_queued_for_deletion() and int(closes[0]) == 0, "sheet drag: a locked drawer goes when its own code closes it (no on_close: not a dismissal)")
	# the release speed is a least-squares fit of the last 100 ms (VelocityTracker): 70 u in 50 ms is about 1400 u/s
	closes[0] = 0
	r = _sheet_for_drag(host, closes)
	d = _drag_sheet(r, 570, 640, 4, 0.05)
	_expect(d._vel > 600.0, "sheet drag: the flick's release speed is the finger's (%.0f u/s)" % d._vel)
	# (phase 4 review) a sheet whose dim is switched off (the Daily spin while its wheel turns) does not take a drag
	closes[0] = 0
	r = _sheet_for_drag(host, closes)
	d = r.drag
	(r.dim as Button).disabled = true
	d.feed(_press(240, 570, true), 100.0)
	_expect(not d.feed(_move(240, 700), 100.1) and absf(d.offset()) < 0.5, "sheet drag: a sheet with its dim off (the spin turning) does not take a drag")
	d.feed(_move(240, 900), 100.2)
	d.feed(_press(240, 900, false), 100.25)
	_expect(int(closes[0]) == 0 and not (r.layer as Control).is_queued_for_deletion(), "sheet drag: ... and a long flick does not close it")
	(r.dim as Button).disabled = false
	# (phase 4 review) closed from code (or Back) while a finger holds it: the finger lets go of it
	d.feed(_press(240, 570, true), 110.0)
	d.feed(_move(240, 640), 110.1)
	_expect(d._dragging, "sheet drag: (set-up) the finger holds the sheet")
	UIKit.close_sheet(r.layer)
	_expect(not d._dragging and not d._down and not Gesture.owned_by(d), "sheet drag: a sheet closed under the finger lets the finger go")
	_expect(not d.feed(_move(240, 660), 110.2), "sheet drag: ... and the finger no longer moves it")
	d.feed(_press(240, 660, false), 110.3)

func _check_energy() -> void:
	_expect(Energy.cost(false, 1) == 0, "stage 1 should be free")
	_expect(Energy.cost(false, 4) == 0, "stage 4 should be free")
	_expect(Energy.cost(false, 5) == Energy.STAGE_COST, "stage 5 is a boss stage: no free boss farm (REVIEW-economy.md)")
	for fs in range(1, StageData.MAX_STAGE + 1):   # no stage that pays a boss stage's extras every win may be free
		_expect(Energy.cost(false, fs) > 0 or (fs % 5 != 0 and StageData.boss_kind(fs) == ""), "stage %d is free but pays boss drops every win" % fs)
	_expect(Energy.cost(false, 6) == Energy.STAGE_COST, "stage 6 costs the normal price")
	_expect(Energy.cost(true, 1) == Energy.ELITE_COST, "elite always pays")
	_expect(Energy.cost(false) == Energy.STAGE_COST, "unknown stage pays the normal price")
	# a free stage never touches the tokens
	var s := {"energy": 3, "energy_t": Time.get_unix_time_from_system()}
	var e0 := Energy.update(s)
	_expect(Energy.try_spend(s, Energy.cost(false, 2)) and int(s.energy) == e0, "free stage leaves tokens as they are")


func _check_gear() -> void:
	# old saves still read: every item of an unlocked set is owned at Common
	var save := {"stage_unlocked": 12, "gear": {"equipped": {"Weapon": "scavenger_weapon"}, "levels": {"ion_weapon": 7}}}
	var g := GearData.read(save)
	_expect(g.equipped.Weapon == "ion_weapon", "an old save lands on his one weapon")
	_expect(GearData.level(g, "ion_weapon") == 7, "level kept")
	_expect(GearData.rarity(g, "ion_weapon") == "common", "old piece is Common")
	_expect(GearData.owned(g, "scavenger_helmet") and not GearData.owned(g, "void_helmet"), "set unlock = owned")
	_expect(GearData.level_cap("common") == 10 and GearData.level_cap("legendary") == GearData.MAX_LEVEL, "caps")
	# 3 copies of one rarity merge into 1 of the next, and raise the piece's rarity
	GearData.add_copy(g, "ion_weapon", "common")
	GearData.add_copy(g, "ion_weapon", "common")
	_expect(GearData.copies_of(g, "ion_weapon", "common") == 3, "3 commons held")
	_expect(GearData.can_merge(g, "ion_weapon", "common"), "can merge 3 commons")
	_expect(GearData.merge(g, "ion_weapon", "common") == "uncommon", "merge gives an Uncommon")
	_expect(GearData.copies_of(g, "ion_weapon", "common") == 0 and GearData.copies_of(g, "ion_weapon", "uncommon") == 1, "counts after merge")
	_expect(GearData.rarity(g, "ion_weapon") == "uncommon", "piece is now Uncommon")
	_expect(not GearData.can_merge(g, "ion_weapon", "uncommon"), "one uncommon cannot merge")
	# Quick Merge: Common and Uncommon stacks only
	for i in 9:
		GearData.add_copy(g, "ion_boots", "common")
	for i in 3:
		GearData.add_copy(g, "ion_chest", "rare")
	_expect(GearData.quick_merge_count(g) == 4, "quick merge count shown (%d)" % GearData.quick_merge_count(g))
	var made := GearData.quick_merge(g)
	_expect(GearData.copies_of(g, "ion_boots", "common") == 1 and GearData.copies_of(g, "ion_boots", "uncommon") == 0 and GearData.copies_of(g, "ion_boots", "rare") == 1, "quick merge chains 10 commons -> 3 uncommons -> 1 rare, 1 common left (%s)" % str(g.copies.get("ion_boots")))
	_expect(GearData.copies_of(g, "ion_chest", "rare") == 3, "quick merge leaves Rare alone")
	_expect(made == 4, "quick merge count (%d)" % made)
	# the save round-trips through JSON
	var back := GearData.read(JSON.parse_string(JSON.stringify({"gear": GearData.write(g), "stage_unlocked": 12})))
	_expect(GearData.copies_of(back, "ion_boots", "rare") == 1, "save round trip")
	# drops: the stage's own set, Common on early stages
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sets := {}
	var rars := {}
	for i in 200:
		var d := GearData.roll_drop(3, rng)
		sets[GearData.ITEMS[d.id].set] = true
		rars[d.rarity] = true
	_expect(sets.size() == 1 and sets.has("ion"), "stage 3 drops Ion only")
	_expect(rars.size() == 1 and rars.has("common"), "stage 3 drops Common only (%s)" % str(rars.keys()))
	rars = {}
	for i in 400:
		rars[GearData.roll_drop(58, rng).rarity] = true
	_expect(rars.has("legendary") or rars.has("epic"), "late stages drop high rarities (%s)" % str(rars.keys()))
	# parts for the high levels keep growing but stay sane
	var n29 := Parts.need(29)
	_expect(int(n29.alloy) == 198 and int(n29.cell) == 24 and int(n29.core) == 8, "parts at Lv.29 (%s)" % str(n29))
	_expect(Parts.need(9) == {"alloy": 18, "cell": 4, "core": 2}, "parts at Lv.9 unchanged")
	# loadouts: three slots, apply restores gear, turrets and drone
	var s2 := {"stage_unlocked": 30, "pilot_xp": 99999, "gear": GearData.write(g), "turrets": {"loadout": ["sentry", "", "", ""]}, "drone": {"body": "scout", "pod": "blaster", "level": 3}}
	Loadouts.save_slot(s2, 0, "Boss kit")
	s2.gear.equipped.Weapon = "ion_weapon"
	s2.turrets.loadout = ["lance", "", "", ""]
	s2.drone.pod = "beam"
	Loadouts.save_slot(s2, 1, "")
	_expect(Loadouts.apply(s2, 0), "apply slot 0")
	_expect(GearData.read(s2).equipped.Weapon == "ion_weapon" and Turrets.read(s2).loadout[0] == "sentry" and DroneData.read(s2).pod == "blaster", "slot 0 restored")
	_expect(DroneData.read(s2).level == 3, "drone level is not part of a loadout")
	_expect(Loadouts.apply(s2, 1) and GearData.read(s2).equipped.Weapon == "ion_weapon" and Turrets.read(s2).loadout[0] == "lance", "slot 1 restored")
	_expect(not Loadouts.apply(s2, 2), "empty slot does nothing")
	_expect(Loadouts.active(s2) == 1, "active slot")
	_expect(Loadouts.read(s2)[0].name == "Boss kit" and Loadouts.read(s2)[1].name == "Loadout 2", "names")
	var s2j = JSON.parse_string(JSON.stringify(s2))
	_expect(Loadouts.read(s2j)[0].set and Loadouts.apply(s2j, 0), "loadouts survive the save file")
	# a drop or a Patrol gear copy is granted through Progress.grant like everything else
	var s3 := {"stage_unlocked": 12}
	Progress.grant(s3, {"gear": [{"id": "ion_helmet", "rarity": "uncommon"}]})
	_expect(int(s3.get("coins", 0)) == 400, "a granted weapon copy pays coins now")
	_expect(Progress.reward_text({"gear": [{"id": "ion_helmet", "rarity": "uncommon"}]}).contains("Ion Visor"), "reward text names the piece")
	_expect(Patrol.per_wave(24).has("gear"), "Patrol farms gear copies")

func _check_attend() -> void:
	# attendance: one claim a day, day advances, day 7 wraps to 1, missing a day keeps the week
	var d := {"coins": 0}
	var a := Progress.attend(d)
	_expect(a.day == 1 and a.claimable, "fresh save: day 1 to claim")
	var got := Progress.claim_attend(d)
	_expect(int(got.get("coins", 0)) == 100 and int(d.coins) == 100, "day 1 pays 100 coins")
	a = Progress.attend(d)
	_expect(a.day == 1 and a.claimed_today and not a.claimable and a.next == 2, "after the claim: day 1 shown as done, next is 2")
	_expect(Progress.claim_attend(d).is_empty(), "no second claim today")
	d.attend.last = Progress.today() - 3   # three days away
	_expect(Progress.attend(d).next == 2 and Progress.attend(d).claimable, "a gap keeps the week")
	d.attend = {"day": 7, "last": Progress.today() - 1}
	got = Progress.claim_attend(d)
	_expect(int(got.get("crystals", 0)) == int(Progress.ATTEND[6].crystals) and int(got.get("crystals", 0)) > 0 and int(d.attend.day) == 1, "day 7 is the big one and wraps to 1")
	# old saves: today's gift_day counts as claimed
	var old := {"gift_day": Progress.today()}
	_expect(not Progress.attend(old).claimable, "old gift_day counts as today's claim")
	# attention: dots follow claimable things
	var s := {"stage_unlocked": 12, "parts": {"alloy": 3}}
	var at := Progress.attention(s)
	_expect(at.store and at.gear and at.gear_ws[0] and not at.gear_ws[1] and not at.patrol, "attention: gift + parts merge (%s)" % str(at))
	s.attend = {"day": 2, "last": Progress.today()}
	s.parts = {}
	s["spin"] = {"day": Spin.day(), "used": 1}   # today s free spin is taken (it lights the Store dot too)
	var g := GearData.read(s)
	for i in 3:
		GearData.add_copy(g, "ion_boots", "common")
	s.gear = GearData.write(g)
	at = Progress.attention(s)
	_expect(not at.store and not at.gear_ws[1], "attention: no gear merge dot any more (%s)" % str(at))
	# the Store's gift cells (sweep 2026-12-02): the day day 7 is claimed the whole week shows taken (days 1-6 read
	# as unclaimed: `next` had wrapped to 1); mid-week, the days before today are taken and today is not until claimed
	var STORE = load("res://store.gd")
	var dg := {"coins": 0, "attend": {"day": 7, "last": Progress.today() - 1}}
	Progress.claim_attend(dg)
	var at7 := Progress.attend(dg)
	var week_done := true
	for day in range(1, Progress.ATTEND.size() + 1):
		week_done = week_done and bool(STORE.gift_taken(at7, day))
	_expect(week_done, "Store: on the day day 7 is claimed every cell of the week is ticked (%s)" % str(at7))
	dg["attend"] = {"day": 3, "last": Progress.today() - 1}
	var at3 := Progress.attend(dg)
	_expect(STORE.gift_taken(at3, 2) and not STORE.gift_taken(at3, 3) and not STORE.gift_taken(at3, 7), "Store: mid-week, days 1-2 ticked, today (3) and later not")
	Progress.claim_attend(dg)
	var at3c := Progress.attend(dg)
	_expect(STORE.gift_taken(at3c, 3) and not STORE.gift_taken(at3c, 4), "Store: today's gift claimed: day 3 ticked, day 4 not")

func _check_promotion() -> void:
	var s := {"pilot_xp": 0}
	_expect(Promotion.rank(s) == 0 and Promotion.rank_name(s) == "Rookie" and Promotion.next(s) == 0, "fresh save: no rank, Cadet next")
	# (Ranks, 2026-12-07: a rank opens when its campaign stage is cleared, no pilot level; rank 2 is Ensign)
	_expect(not Promotion.unlocked({"stage_unlocked": 15}) and Promotion.unlocked({"stage_unlocked": 16}) and Promotion.open_stage(0) == 15, "Cadet: opens once stage 15 is cleared")
	_expect(String(Promotion.RANKS[1].name) == "Ensign" and Promotion.open_stage(1) == 30 and not Promotion.unlocked({"stage_unlocked": 30, "promotion": 1}) and Promotion.unlocked({"stage_unlocked": 31, "promotion": 1}), "Ensign: opens once stage 30 is cleared")
	for i in Promotion.RANKS.size():
		var w := Promotion.waves(i)
		_expect(w.size() == Promotion.WAVES, "trial %d has %d waves" % [i, Promotion.WAVES])
		var boss_last := false
		var boss_count := 0
		for k in w.size():
			for spec in w[k]:
				if StageData.is_boss(String(spec[0])):
					boss_count += 1
					if k == w.size() - 1:
						boss_last = true
		_expect(boss_last, "trial %d ends with the boss" % i)
		_expect(boss_count <= 2, "trial %d: at most the mid-stage young mother plus the boss (%d)" % [i, boss_count])
	var w0: Array = Promotion.waves(0)
	var n5: Array = StageData.waves(int(Promotion.RANKS[0].stage))
	_expect(int(w0[0][0][1]) == int(ceil(int(n5[0][0][1]) * Promotion.count_mult(0))), "counts scaled by COUNT_MULT")
	# the mode hand-off: start sets it, take reads it once and clears it
	Promotion.start(s, 0)
	_expect(Promotion.take(s) == 0 and Promotion.take(s) == -1, "take() is one-shot")
	# a win promotes once; a replay does not
	_expect(Promotion.won(s, 0) and Promotion.rank(s) == 1, "first win promotes")
	_expect(not Promotion.won(s, 0) and Promotion.rank(s) == 1, "replay does not promote again")
	_expect(not Promotion.won(s, 5), "cannot skip ranks")
	# the bonus reaches battle through GearData.stats
	var base: float = GearData.stats({"promotion": 0}).damage
	var st := GearData.stats({"promotion": 4})
	_expect(absf(float(st.damage) / float(base) - 1.24) < 0.001 and absf(float(st.fortress) - 1.24) < 0.001, "4 ranks = +24% damage and fortress (6% a rank, dev167)")

func _check_repeat() -> void:
	var d := {"stats": {"kills": 400.0, "stages": 1.0}}
	var r := Progress.repeat(d)
	_expect(r[0].goal == 150 and r[0].done and r[0].lv == 1, "a fresh repeat quest counts the lifetime stat")
	_expect(not r[1].done, "3 stages not yet")
	d.repeat = {"r_kills": {"lv": 3, "base": 300.0}}
	r = Progress.repeat(d)
	_expect(r[0].goal == 350 and not r[0].done and absf(float(r[0].progress) - 100.0) < 0.01, "level 3: goal 350, progress from its base")
	_expect(int(Progress.repeat_reward(Progress.REPEAT[0], 1).coins) == 60 and int(Progress.repeat_reward(Progress.REPEAT[0], 5).coins) == 120, "reward grows with the level")
	_expect(Progress.attention({"stats": {"kills": 400.0}}).quests_tabs.size() == 5, "five quest tabs for the dots (the fifth is the Collection)")

func _check_cards() -> void:
	# THE CARD REWORK (2026-11-17): every evolution has a five-level offensive card and a partner anyone can draw
	for f in Cards.FUSIONS:
		var off: String = Cards.FUSIONS[f].parts[0]
		var par: String = Cards.FUSIONS[f].parts[1]
		_expect(Cards.CARDS.has(off) and Cards.type_of(off) == "off" and int(Cards.CARDS[off].max) == 5, "evolution %s starts from a five-level offensive card" % f)
		_expect(Cards.CARDS.has(par) and not Cards.CARDS[par].has("building") and not Cards.CARDS[par].has("talent"), "evolution %s has a partner that is a plain card" % f)
	_expect(Cards.fusions_ready({"burst_fire": 5, "rapid_pulse": 1}).has("storm_volley"), "a maxed card with its partner offers Evolve")
	_expect(Cards.fusions_ready({"burst_fire": 2, "rapid_pulse": 3}).is_empty() and Cards.fusions_ready({"burst_fire": 5}).is_empty(), "no Evolve before level 3 of the main card and the partner")
	_expect(Cards.fusions_ready({"burst_fire": 5, "rapid_pulse": 1, "storm_volley": 1}).is_empty(), "an evolution is offered once")
	# an evolution: its main card at its top level + its partner taken once (2026-12-02; was "any three hero cards")
	_expect(Cards.evos_open("rook", 1, {}) == ["sig_rook"], "a new hero has one evolution: his own")
	_expect(Cards.evos_open("rook", 10, {}).has("storm_volley") and Cards.evos_open("rook", 10, {}).has("railstorm") and not Cards.evos_open("rook", 10, {}).has("sig_nyx"), "more evolutions open with his level, never another hero s")
	_expect(not Cards.evos_open("rook", 99, {"sig_rook": 1}).has("sig_rook") and not Cards.evos_open("rook", 99, {}, false).has("guardian_wing"), "an evolution is taken once, and the drone one needs a drone")
	_expect(Cards.evos_ready("rook", 10, {"burst_fire": 5, "rapid_pulse": 1}).has("storm_volley") and not Cards.evos_ready("rook", 10, {"burst_fire": 2, "rapid_pulse": 3}).has("storm_volley") and Cards.evos_ready("rook", 10, {"burst_fire": 3, "rapid_pulse": 1}).has("storm_volley") and not Cards.evos_ready("rook", 10, {"burst_fire": 5}).has("storm_volley"), "an evolution needs its main card at level 3 and its partner once")
	_expect(Cards.partner_for("rapid_pulse", {"burst_fire": 1}) == "storm_volley" and Cards.partner_for("rapid_pulse", {}) == "", "a partner card is marked only while its main card is held")
	_expect(Cards.is_hero_card("heavy_bolts") and not Cards.is_hero_card("reflective_barrier"), "a base card is not a hero card")
	var early: Array = []
	for i in 30:
		early.append_array(Cards.draw({}, 3, null, 99, false, [], "rook", 0, 1))
	_expect(not early.has("seeker") and not early.has("chain_spark") and early.has("heavy_bolts"), "a level-1 hero only draws his first cards")
	for id in Cards.CARDS:
		if Cards.CARDS[id].has("building"):   # base cards: a real building, a picture, an overcharge and a step text
			_expect(ResourceLoader.exists(String(Cards.CARDS[id].get("pic", ""))), "base card picture missing: " + id)
			_expect(Cards.CARDS[id].get("bcard", false) or (int(Cards.CARDS[id].max) == 5 and Cards.LEVELS.has(id) and Array(Cards.LEVELS[id]).size() == 5), "base card overcharge and step text: " + id)
			_expect(Base.BUILDINGS.has(String(Cards.CARDS[id].building)) or String(Cards.CARDS[id].building) == "*pulse" or String(Cards.CARDS[id].building) == "*drone", "base card for a real building: " + id)
	# hero cards (dev172): one per hero, only offered while he is on duty, three picks each
	for id in Heroes.ORDER:
		var found := ""
		for cid in Cards.CARDS:
			if String(Cards.CARDS[cid].get("hero", "")) == id:
				found = cid
		_expect(found != "" and int(Cards.CARDS[found].max) == 5 and Cards.LEVELS.has(found) and Cards.evolves_to(found) != "", "hero %s has a five-level card that evolves" % id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen_other := false
	for i in 150:   # (40 with seed 7 missed it by chance once two more cards joined, 2026-12-02)
		for cid in Cards.draw({}, 3, rng, 99, true, [], "rook"):
			if Cards.CARDS[cid].has("hero"):
				_expect(String(Cards.CARDS[cid].hero) == "rook", "Rook on duty: only Rook's card shows (%s)" % cid)
				seen_other = true
	_expect(seen_other, "Rook's card does come up in 150 draws")
	for i in 40:
		for cid in Cards.draw({}, 3, rng, 99, true, [], ""):
			_expect(not Cards.CARDS[cid].has("hero"), "no hero on duty: no hero card (%s)" % cid)

# progressive disclosure (Unlocks, dev168): a new player sees little, systems open in order
func _check_unlocks() -> void:
	var s := {"pilot_xp": 0, "stage_unlocked": 1}
	for id in ["turrets", "patrol", "workshop", "repeat", "promotion", "drone", "elite", "loadouts"]:
		_expect(not Unlocks.open(s, id), "fresh save: %s hidden" % id)
	_expect(Unlocks.open(s, "nothing_like_this"), "unknown ids are always open")
	_expect(Unlocks.fresh(s).is_empty(), "fresh save: nothing to announce")
	s["stage_unlocked"] = 6
	_expect(Unlocks.open(s, "turrets") and Unlocks.open(s, "patrol") and not Unlocks.open({"stage_unlocked": 4}, "patrol"), "stage 5 cleared: turrets open; patrol after stage 4 (unlock pacing 2026-12-02)")
	_expect(Unlocks.fresh(s) == ["auto", "turrets"], "stage 5 cleared: AUTO and the Base to announce (the ability is taught in stage 1) (the Expedition waits for stage 15 since 2026-12-02), table order; the quiet ones (Daily Challenge, repeat quests) get no moment (%s)" % str(Unlocks.fresh(s)))
	_expect(Unlocks.open({"stage_unlocked": 8}, "daily") and not Unlocks.open(s, "daily") and Unlocks.open(s, "repeat") and not Unlocks.open({"stage_unlocked": 2, "parts": {"alloy": 9}}, "workshop"), "quiet systems still open on their stage; three Alloy no longer open the Workshop")
	Unlocks.mark_seen(s, "turrets")
	Unlocks.mark_seen(s, "repeat")
	for nid in ["ability", "auto", "daily", "run"]:
		Unlocks.mark_seen(s, nid)
	_expect(Unlocks.fresh(s).is_empty(), "announced once")
	s["stage_unlocked"] = 7
	_expect(Unlocks.fresh(s) == ["elements"] and Unlocks.open(s, "patrol"), "stage 6 cleared: Patrol (open since 4) quiet; Elements is announced (2026-12-02, the guide to elements) (%s)" % str(Unlocks.fresh(s)))
	Unlocks.mark_seen(s, "elements")
	s["pilot_xp"] = Turrets.xp_for_level(8)
	_expect(Unlocks.open(s, "drone") and not Unlocks.open(s, "promotion") and Unlocks.open({"stage_unlocked": 10}, "promotion") and not Unlocks.open({"stage_unlocked": 25}, "elite") and Unlocks.open({"stage_unlocked": 26}, "elite"), "Lv.8: the drone; Trials after stage 9, Elite after stage 25 (2026-12-02)")
	var old := {"pilot_xp": Turrets.xp_for_level(12), "stage_unlocked": 20}
	Unlocks.settle(old)
	_expect(Unlocks.fresh(old).is_empty(), "an old save takes what it has as seen")
	_expect(UIKit.tab_shown([0, 1, 2, 3], 2, [2, 3]) == 0 and UIKit.tab_shown([0, 1, 2, 3], 1, [2]) == 1, "hidden tab falls back to the first shown")
	# HIDE WHAT IS LOCKED, NEXT UP, NEW CHIPS (2026-12-02)
	var n1 := {"pilot_xp": 0, "stage_unlocked": 1}
	Unlocks.settle(n1)
	_expect(Unlocks.open_modes(n1) == ["standard"], "a new save: Modes shows just the Campaign (%s)" % str(Unlocks.open_modes(n1)))
	var nu := Unlocks.next_up(n1)
	_expect(not nu.is_empty() and int(nu.stage) == 3, "a new save: the Next card names a stage-3 unlock (%s)" % str(nu))
	_expect(String(Unlocks.next_up(n1, "modes").get("name", "")) == "Today's Mission", "the Modes page's Next card: Today's Mission (%s)" % str(Unlocks.next_up(n1, "modes")))
	var late := {"pilot_xp": Turrets.xp_for_level(40), "stage_unlocked": 41, "exped": {"done": 7}}   # (kept up with Expeditions)
	_expect(not Unlocks.next_up(late).is_empty() and int(Unlocks.next_up(late).stage) <= 45, "stage 40: something new within five stages (%s)" % str(Unlocks.next_up(late)))
	var behind := {"pilot_xp": Turrets.xp_for_level(40), "stage_unlocked": 41}   # no Expedition played: 1-7 are open, so no "Expedition 8" teaser
	var exp_tease := false
	for m in Unlocks.milestones(behind):
		if String((m as Dictionary).id).begins_with("exp_"):
			exp_tease = true
	_expect(not exp_tease, "the Expedition teaser names only the next one to play")
	var hostc := Control.new()
	UIKit.dot(hostc, true)
	UIKit.pin_new(hostc)
	var dotn := hostc.get_node("Dot") as CanvasItem
	_expect(not dotn.visible, "the NEW chip covers the corner: the red dot waits")
	UIKit.unpin_new(hostc)
	_expect(dotn.visible and hostc.get_node_or_null("NewChip") == null, "the red dot is back once the NEW chip goes")
	hostc.free()
	_expect(Unlocks.next_up({"stage_unlocked": 61, "pilot_xp": Turrets.xp_for_level(60), "heroes": {"owned": ["rook", "sparks"]}}, "base").is_empty(), "nothing left: no Next card")
	var old2 := {"pilot_xp": 0, "stage_unlocked": 10, "seen_new": []}
	_expect(Unlocks.open(old2, "workshop"), "an old save, not settled: the Forge it had at stage 8 stays")
	Unlocks.settle(old2)
	_expect(Unlocks.open(old2, "workshop") and Array(old2.unlocks_kept).has("workshop"), "settled: the Forge is kept for good")
	_expect(not Unlocks.open({"pilot_xp": 0, "stage_unlocked": 10, "unlocks_kept": []}, "workshop"), "a new save at stage 9 cleared: the Forge waits for stage 11")
	_expect(Unlocks.open({"stage_unlocked": 2, "elite_unlocked": 3}, "elite") and Unlocks.open({"stage_unlocked": 2, "best_horde": 4}, "horde"), "a mode already played stays")
	var ns := {"stage_unlocked": 1}
	_expect(Unlocks.news(ns, "mode", ["standard"]).is_empty() and Unlocks.news(ns, "mode", ["standard", "daily"]) == ["daily"], "NEW: what was there first is seen, what opens later is new")
	Unlocks._add_seen(ns, "mode", "daily")
	_expect(not Unlocks.is_new(ns, "mode", "daily") and Unlocks.news(ns, "mode", ["standard", "daily"]).is_empty(), "NEW: gone once opened")

# the hero s card page (hero_cards.gd, 2026-11-18): his own card leads the basic tier, and a new hero has an evolution to earn
func _check_hero_cards() -> void:
	for id in Heroes.ORDER + Heroes.KIT_DONE:   # (wave 1: the heroes whose kit is built)
		var b: Array = HeroCards.basics(String(id))
		var e: Array = HeroCards.evolutions(String(id))
		_expect(not b.is_empty() and String(b[0]) == Cards.hero_card(String(id)) and Cards.hero_card(String(id)) != "", "%s: his own card comes first on his card page" % id)
		var open1 := 0
		for f in e:
			open1 += 1 if HeroCards.lock_note(String(f), 1, false) == "" else 0
		_expect(open1 >= 1 and e.has("sig_" + String(id)), "%s: at least one evolution open at level 1, his own among them" % id)
		for c in b:
			_expect(not Cards.CARDS[c].has("talent") and String(Cards.CARDS[c].get("hero", id)) == String(id), "%s: %s belongs on his page" % [id, c])
		for c in b + e:
			_expect(HeroCards.pic(String(c)) != null, "card page: %s has a picture" % c)
	_expect(HeroCards.lock_note("split_shot", 9, true) == "Lv.10" and HeroCards.lock_note("split_shot", 10, true) == "", "a card opens at its hero level")
	_expect(HeroCards._note("core_overload", {"hero": "rook", "pulse": false}) == "Pulse" and HeroCards._note("core_overload", {"hero": "rook", "pulse": true}) == "", "card page: Core Overload waits for the Core Pulse")
	_expect(HeroCards._note("field_repairs", {"hero": "rook", "built": ["shield_gen"]}) == "Not built" and HeroCards._note("reflective_barrier", {"hero": "rook", "built": ["shield_gen"]}) == "", "card page: a base card needs its building on the base")
	_expect(HeroCards.lock_note("drone_barrage", 30, false) == "Drone" and HeroCards.lock_text("drone_barrage", 30, false) == "Needs a drone", "Drone Barrage needs a drone")

# heroes (dev172): roster, grades, buying, elements, levels, tiers, the old-save conversion
func _check_heroes() -> void:
	var s := {"coins": 3000, "crystals": 100, "stage_unlocked": 1, "pilot_xp": 0, "parts": {"alloy": 12}}
	var h := Heroes.read(s)
	_expect(Heroes.selected(h) == "rook" and Heroes.level(h, "rook") == 1 and Heroes.tier(h, "rook") == 1, "fresh save: Rook, Lv.1, tier 1")
	_expect(Heroes.owned(h, "rook") and not Heroes.owned(h, "sparks"), "fresh save: only Rook")
	_expect(Heroes.rarity("rook") == 1 and Heroes.rarity("nyx") == 4 and Heroes.arrive_star("frost") == 2, "rarity: Rook Common, Nyx Epic; Frost arrives at 2 stars")
	# the second hero is the reward for the first boss (Heroes.boss_gift): not for sale before it, given once at Lv.10 after it
	_expect(Heroes.gift_locked(s, "sparks") and not Heroes.gift_locked(s, "frost") and Heroes.unlock(s.duplicate(true), Heroes.read(s), "sparks", true) == "Beat the first boss", "Sparks cannot be bought before the first boss")
	var gs := {"stage_unlocked": 10}
	_expect(not Heroes.boss_gift(gs) and not Heroes.boss_gift_moment(gs), "no gift before stage 10 is won")
	gs["stage_unlocked"] = 11
	_expect(Heroes.boss_gift(gs) and Heroes.owned(Heroes.read(gs), "sparks") and Heroes.level(Heroes.read(gs), "sparks") == Heroes.GIFT_LEVEL and Heroes.selected(Heroes.read(gs)) == "rook" and Heroes.boss_gift_moment(gs), "the first boss gives Sparks (at GIFT_LEVEL), Rook stays on duty, the moment is owed")
	_expect(not Heroes.boss_gift(gs), "the gift is given once")
	Heroes.boss_gift_seen(gs)
	_expect(not Heroes.boss_gift_moment(gs), "the moment shows once")
	var had := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"sparks": 3}}}
	_expect(not Heroes.boss_gift(had) and not Heroes.boss_gift_moment(had) and Heroes.level(Heroes.read(had), "sparks") == 3, "a save that already owns Sparks is left alone")
	_expect(Heroes.hero_for_planet_owned(Heroes.read({}), 5, "rook") == "rook", "a boss on a planet weak to a hero he does not own pays the hero on duty")
	s["stage_unlocked"] = 11
	s["boss_gift"] = 2
	# SHARD UNLOCKS (build step 4): coins and crystals buy nobody; his own shards do
	_expect(not Heroes.can_afford(s, "sparks") and Heroes.unlock(s, h, "sparks") == "40 more shards", "3000 coins + 12 alloy buy no hero now")
	Heroes.add_shards(h, "sparks", 45)
	s["hero"] = Heroes.write(h)
	_expect(Heroes.can_afford(s, "sparks") and not Heroes.can_afford(s, "frost"), "40 Sparks shards unlock Sparks, not Frost")
	_expect(Heroes.unlock(s, h, "sparks") == "" and Heroes.owned(h, "sparks") and Heroes.selected(h) == "sparks" and Heroes.shards(h, "sparks") == 5, "unlocking Sparks puts him on duty; the 5 spare shards stay his (stars)")
	_expect(int(s.coins) == 3000 and int(Parts.read(s).alloy) == 12 and int(s.crystals) == 100, "an unlock costs no coins, parts or crystals")
	_expect(Heroes.unlock(s, h, "sparks") == "Already yours", "cannot unlock twice")
	_expect(Heroes.unlock(s, h, "nyx") == "100 more shards" and not Heroes.owned(h, "nyx"), "no stage gate on Nyx (Rudy: stars are earned, never stage-locked); 100 shards needed (Epic)")
	Heroes.add_shards(h, "nyx", 100)
	_expect(Heroes.unlock(s, h, "nyx") == "" and int(s.crystals) == 100 and Heroes.owned(h, "nyx") and Heroes.shards(h, "nyx") == 0, "Nyx for 100 of her shards")
	s["coins"] = 1000
	_expect(Heroes.level_up(s, h, "rook") and Heroes.level(h, "rook") == 2 and int(s.coins) == 1000 - Heroes.level_cost(1), "level up costs 60 + 30 x level")
	Heroes.add_shards(h, "rook", 35)
	_expect(Heroes.can_evolve(h, "rook") and Heroes.evolve(h, "rook") and Heroes.tier(h, "rook") == 2 and Heroes.shards(h, "rook") == 30, "5 shards = 2 stars (no save given: shards only)")
	h.shards["rook"] = 10
	_expect(not Heroes.can_evolve(h, "rook"), "3 stars needs 15 shards")
	s["hero"] = Heroes.write(h)
	var back := Heroes.read(s)
	_expect(Heroes.level(back, "rook") == 2 and Heroes.tier(back, "rook") == 2 and Heroes.owned(back, "nyx") and Heroes.selected(back) == "nyx", "write / read round trip")
	# elements: Fire is strong on Hive World (stages 1-10); every other element plain there (no "weak here" since 2026-12-07)
	_expect(is_equal_approx(Heroes.element_mult("solar", 3), Heroes.WEAK_MULT) and is_equal_approx(Heroes.element_mult("frost", 3), 1.0) and is_equal_approx(Heroes.element_mult("ion", 3), 1.0), "Hive World: Fire strong, Ice and Energy plain")
	_expect(Heroes.hero_for_planet(15) == "sparks" and Heroes.hero_for_planet(5) == "ember", "shards drop for the planet's strong hero")
	for id in Heroes.ORDER:
		_expect(GearData.ITEMS.has(String(Heroes.ROSTER[id].weapon)) and GearData.SETS.has(String(Heroes.ROSTER[id].element)), "hero %s: weapon and element exist" % id)
	# stats: the keys battle reads are all there; Nyx (Legendary) hits harder than Rook
	var st := Heroes.stats(s)
	for k in ["damage", "fire_rate", "aim", "recovery", "hp", "def", "magnet", "auto_fire", "gem_xp", "coins", "weapon", "thruster", "crit_rate", "fortress", "element", "hero"]:
		_expect(st.has(k), "stats has %s" % k)
	_expect(String(st.hero) == "nyx" and String(st.element) == "nightmare" and float(st.crit_rate) > GearData.BASE_CRIT_RATE, "Nyx on duty: her element and passive")
	h.selected = "rook"
	s["hero"] = Heroes.write(h)
	var rst := Heroes.stats(s)
	_expect(float(st.damage) > float(rst.damage) * 1.05, "a Legendary out-hits a Common")
	s["coins"] = 500
	_expect(float(Heroes.stats(s).def) > 0.0, "DEF rises with the level (one track since dev186)")
	s["hero"] = Heroes.write(h)
	_expect(float(Heroes.stats(s).hp) >= Heroes.BASE_HP and Heroes.milestone_at(35).stat == "twin_shot" and Heroes.milestone_at(50).stat == "pierce1" and Heroes.milestone_at(60).stat == "burst2", "HP in the stats; perk milestones at 35, 50, 60")
	# old save: five armour pieces at Lv.6 each (5 x 1800 coins) and some spare copies -> Rook level + shards
	var old := {"stage_unlocked": 12, "gear": {"equipped": GearData.DEFAULT.duplicate(),
		"levels": {"ion_helmet": 6, "ion_chest": 6, "ion_gauntlets": 6, "ion_boots": 6, "ion_jetpack": 6, "ion_weapon": 4},
		"copies": {"ion_helmet": {"common": 4, "rare": 1}, "ion_weapon": {"common": 3}}}}
	var mh := Heroes.read(old)
	_expect(Heroes.level(mh, "rook") > 10, "old armour coins become Rook levels (got Lv.%d)" % Heroes.level(mh, "rook"))
	_expect(Heroes.tier(mh, "rook") == 1 and Heroes.shards(mh, "rook") == 12, "3 spare commons + 1 rare = 12 shards (got tier %d, %d shards)" % [Heroes.tier(mh, "rook"), Heroes.shards(mh, "rook")])
	var og := GearData.read(old)
	_expect(GearData.level(og, "ion_weapon") == 4, "the weapon keeps its level and copies")
	var drop := GearData.roll_drop(7, RandomNumberGenerator.new())
	_expect(String(GearData.ITEMS[drop.id].slot) == "Weapon", "drops are weapons only")

# old turret saves (only what Base.migrate still reads for the one-time refund) and drones (dev172)
func _check_turrets() -> void:
	var s := {"coins": 5000, "crystals": 300, "stage_unlocked": 1, "pilot_xp": 0, "parts": {"alloy": 15}}
	var t := Turrets.read(s)
	_expect(Turrets.owned(t, "sentry") and not Turrets.owned(t, "lance"), "fresh save: Sentry only")
	s["turrets"] = {"loadout": ["sentry", "lance", "", ""], "tracks": {}, "owned": ["sentry", "lance", "prism"]}
	_expect(Turrets.owned(Turrets.read(s), "prism") and Turrets.owned(Turrets.read(s), "lance"), "owned list round trip")
	var old := {"pilot_xp": Turrets.xp_for_level(11), "turrets": {"loadout": ["sentry", "", "", ""], "levels": {"sentry": 3}}}
	var ot := Turrets.read(old)
	_expect(Turrets.owned(ot, "lance") and Turrets.owned(ot, "storm") and not Turrets.owned(ot, "gravity") and not Turrets.owned(ot, "tesla"), "an old save keeps the turrets its pilot level had (Lv.11: Sentry, Lance, Storm), never a round 2 turret")
	_expect(DroneData.body_element("striker") == "solar" and DroneData.body_element("scout") == "ion" and Heroes.ELEMENTS.has(DroneData.body_element("warden")), "drone bodies have their own element")
	_expect(DroneData.pod_job("repair") == "repair" and DroneData.pod_job("blaster") == "attack" and DroneData.pod_art("magnet") == "magnet", "support pods: job and their own art")
	var ds := {"coins": 7000, "crystals": 0, "stage_unlocked": 11, "parts": {"alloy": 20, "cell": 4}}
	var dr := DroneData.read(ds)
	_expect(not DroneData.body_open(dr, "spark", 40) and DroneData.body_open(dr, "scout", 8), "Spark Bot is bought, not level-gated; Scout opens at Lv.8")
	_expect(DroneData.unlock(ds, dr, "spark", false) == "" and DroneData.body_open(dr, "spark", 1) and int(ds.coins) == 1000, "Spark Bot for 6000 coins + 20 alloy + 4 cells")
	ds["drone"] = {"body": "spark", "pod": "repair", "owned": dr.owned}
	_expect(DroneData.read(ds).body == "spark" and DroneData.body_open(DroneData.read(ds), "spark", 1), "owned bodies round trip")
	for b in ["spark", "wisp", "bat"]:
		for part in ["body_%s", "%s_hull", "%s_thruster_l", "%s_thruster_r", "%s_glow", "%s_portrait"]:
			_expect(ResourceLoader.exists("res://drone/" + (part % b) + ".png"), "drone %s: %s cut" % [b, part % b])
	_expect(ResourceLoader.exists("res://drone/pod_%s.png" % DroneData.pod_art("repair")), "the Repair pod has a picture to borrow")
	for hid in ["sparks", "frost", "hollow", "nyx", "ember"]:   # Luna's hero frames cut in (dev172, tools/cut_heroes.gd)
		for n in range(1, 6):
			_expect(ResourceLoader.exists("res://heroes/%s/turn_%d.png" % [hid, n]), "hero %s frame %d cut" % [hid, n])
		_expect(ResourceLoader.exists("res://heroes/%s/portrait.png" % hid), "hero %s portrait" % hid)

# element trials (dev172): ladders per element, hero of that element needed, rewards
func _check_etrials() -> void:
	var s := {"coins": 0, "stage_unlocked": 1, "pilot_xp": 0}
	_expect(Promotion.etrial_steps(s, "solar") == 0 and Promotion.etrial_why_not(s, "ion") == "", "fresh save: Energy ladder open (Rook), nothing cleared")
	_expect(Promotion.etrial_why_not(s, "solar") != "", "no Fire hero: Fire ladder locked")
	var h := Heroes.read(s)
	h.owned.append("ember")
	s["hero"] = Heroes.write(h)
	_expect(Promotion.etrial_why_not(s, "solar") == "" and Promotion.etrial_owned_hero(s, "solar") == "ember", "owning Ember opens the Fire ladder")
	Promotion.start_etrial(s, "solar", 0)
	_expect(Heroes.selected(Heroes.read(s)) == "ember", "starting the Fire ladder puts Ember on duty")
	var t := Promotion.take_etrial(s)
	_expect(t.el == "solar" and int(t.step) == 0 and Promotion.take_etrial(s).is_empty(), "take_etrial is one-shot")
	_expect(Promotion.etrial_waves(0).size() == StageData.waves(10).size() and Promotion.etrial_waves(4).size() == StageData.waves(50).size(), "steps use the boss stages 10..50")
	_expect(Promotion.etrial_won(s, "solar", 0) and Promotion.etrial_steps(s, "solar") == 1 and not Promotion.etrial_won(s, "solar", 0), "the first clear moves the ladder on, a replay does not")
	var r := Promotion.etrial_reward(0, true, "solar")
	_expect(int(r.coins) == 300 and int(r.shards.ember) == 10 and not r.has("crystals"), "step 1 first clear: 300 coins + 10 Ember shards")
	var r5 := Promotion.etrial_reward(4, true, "solar")
	_expect(int(r5.get("crystals", 0)) == Promotion.ETRIAL_CRYSTALS_LAST, "the last step pays crystals")
	_expect(int(Promotion.etrial_reward(0, false, "solar").coins) == 150 and not Promotion.etrial_reward(0, false, "solar").has("shards"), "a replay pays half the coins, no shards")
	Progress.grant(s, r)
	_expect(Heroes.shards(Heroes.read(s), "ember") == 10 and int(s.coins) == 300, "grant pays the shards and coins")

# trial advantages and disadvantages (dev172)
func _check_mods() -> void:
	_expect(Promotion.RANK_MODS.size() == Promotion.RANKS.size() and Promotion.ETRIAL_MODS.size() == Promotion.ETRIAL_STEPS, "every rank and every element step has its twists")
	for lst in Promotion.RANK_MODS + Promotion.ETRIAL_MODS:
		var good := 0
		var bad := 0
		for m in lst:
			_expect(Promotion.MODS.has(m), "unknown mod %s" % m)
			if Promotion.MODS.has(m):
				if Promotion.MODS[m].good:
					good += 1
				else:
					bad += 1
		_expect(good >= 1 and bad >= 1, "a trial has at least one advantage and one disadvantage (%s)" % str(lst))
	_expect(Promotion.mods_for(-1, {}).is_empty() and Promotion.mods_for(0, {}) == ["rapid", "no_turrets"] and Promotion.mods_for(-1, {"el": "ion", "step": 2}) == ["sharpshooter", "swift_bugs"], "mods_for picks the right list")
	_expect(Promotion.mods_short(["rapid", "no_turrets"]).begins_with("+ Rapid fire") and Promotion.mods_lines(["no_turrets"])[0].begins_with("DISADVANTAGE"), "short and long texts")

# materials and the Craft tab (materials.gd, dev189)
func _check_materials() -> void:
	var s := {"coins": 5000, "parts": {"alloy": 30, "cell": 10, "core": 2}}
	var r := Materials.recipe("barrel")
	_expect(Materials.can_craft(s, r), "10 alloy + 200 coins crafts a barrel")
	_expect(Materials.craft(s, r) == "" and int(Materials.read(s).barrel) == 1 and int(Parts.read(s).alloy) == 20 and int(s.coins) == 4800, "barrel crafted, alloy and coins paid")
	Materials.craft(s, r)
	Materials.craft(s, r)
	_expect(Materials.craft(s, Materials.recipe("lens")) == "" and int(Materials.read(s).lens) == 1 and int(Materials.read(s).barrel) == 0, "3 barrels -> 1 lens")
	_expect(Materials.craft(s, Materials.recipe("essence"), "solar") == "" and int(Materials.read(s).ess_solar) == 1, "an essence of the picked element")
	_expect(Materials.craft(s, Materials.recipe("essence"), "solar") != "" and int(Materials.read(s).ess_solar) == 1, "a second essence: cores short")
	_expect(Parts.text({"alloy": 3, "barrel": 2, "ess_void": 1}) == "3 Alloy, 1 Void Essence, 2 Scrap Barrel", "a price text lists materials: " + Parts.text({"alloy": 3, "barrel": 2, "ess_void": 1}))
	Progress.grant(s, {"materials": {"rotor": 2}, "gyro": 1})
	_expect(int(Materials.read(s).rotor) == 2 and int(Materials.read(s).gyro) == 1, "rewards grant materials, as a block or at the top level")
	_expect(int(s.parts.get("alloy", 0)) == 0 and not s.parts.has("rotor") and not s.parts.has("gyro"), "materials never land in the parts block")
	_expect(Materials.weapon_need(4, "solar").is_empty() and Materials.weapon_need(5, "solar") == {"barrel": 1} and Materials.weapon_need(25, "solar").has("ess_solar"), "weapon levels ask for the line from Lv.5 and an essence from 25")
	var h := Heroes.read(s)
	h.shards["rook"] = 30
	_expect(Heroes.why_not_evolve(h, "rook", s) == "Pilot Lv.5 first", "2 stars: the pilot-level door first (got %s)" % Heroes.why_not_evolve(h, "rook", s))
	s["pilot_xp"] = Turrets.xp_for_level(5)
	_expect(Heroes.why_not_evolve(h, "rook", s) == "Lv.10 first", "then the level cap (got %s)" % Heroes.why_not_evolve(h, "rook", s))
	h.levels["rook"] = 10
	s["coins"] = 1999
	_expect(Heroes.why_not_evolve(h, "rook", s) == "2000 coins needed" and not Heroes.can_evolve(h, "rook", s), "then the coins (got %s)" % Heroes.why_not_evolve(h, "rook", s))
	s["coins"] = 2000
	_expect(Heroes.evolve(h, "rook", s) and Heroes.tier(h, "rook") == 2 and int(s.coins) == 0 and Heroes.shards(h, "rook") == 25 and Heroes.level_cap(h, "rook") == 20, "the first step asks for no essence (no stage drops one that early): 5 shards and the coins; the cap is Lv.20 now")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	_expect(int(Materials.stage_drop(30, false, rng).get("ess_frost", 0)) == 1 and int(Materials.stage_drop(30, true, rng).get("ess_frost", 0)) == 2, "stage 30 (Magma, weak to Ice) drops an Ice Essence, two in Elite")
	_expect(Materials.horde_drop(23) == {"barrel": 2, "rotor": 2, "key_u": 2} and Materials.horde_drop(7).is_empty(), "Horde: a barrel, a rotor and a key per 10 waves")

# Store 2.0 (store.gd, dev189): key chests, free opens, pity, packs
func _check_store() -> void:
	var STORE = load("res://store.gd")
	var s := {"coins": 0, "crystals": 50, "selected_stage": 12, "stage_unlocked": 13}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_expect(STORE.free_left_s(s, "chest_u", STORE.DAY_S) == 0, "a fresh save has the free Uncommon open ready")
	var r1: Dictionary = STORE.chest_open_in(s, "u", "free", rng)
	_expect(not r1.has("why") and STORE.free_left_s(s, "chest_u", STORE.DAY_S) > 0, "the free open works once, then waits a day")
	_expect(STORE.chest_open_in(s, "u", "free", rng).has("why"), "no second free open today")
	_expect(STORE.chest_open_in(s, "u", "key", rng).has("why"), "no key, no key open")
	Materials.add(s, "key_u", 2)
	var r2: Dictionary = STORE.chest_open_in(s, "u", "key", rng)
	_expect(not r2.has("why") and int(Materials.read(s).key_u) == 1, "a key opens the chest and is spent")
	_expect(STORE.chest_open_in(s, "u", "crystals", rng).has("why") == false and int(s.crystals) == 10, "40 crystals open it too")
	_expect(STORE.chest_open_in(s, "l", "crystals", rng).has("why"), "the Legendary chest needs 300 crystals")
	_expect(STORE.chest_open_in(s, "l", "free", rng).has("why"), "the Legendary chest has no free open")
	# the counter (REVIEW-pods.md): every POD_COUNTER-th Uncommon open is the bonus find, an Epic haul with an Epic Keycard
	var every_u: int = int(STORE.POD_COUNTER["u"])
	Materials.add(s, "key_u", every_u + 10)
	var pity_seen := false
	var early_pity := false
	var opened: int = STORE.opens_of(s, "u")
	var key_e0: int = int(Materials.read(s).get("key_e", 0))
	while opened < every_u:
		var r: Dictionary = STORE.chest_open_in(s, "u", "key", rng)
		opened += 1
		if opened == every_u:
			var marked := false
			for it in Array(r.get("items", [])):
				marked = marked or (bool(it.get("bonus", false)) and String(it.rarity) == "epic")
			pity_seen = bool(r.get("pity", false)) and marked and int(r.get("coins", 0)) >= GearData.drop_coins("epic") * 2 and r.has("ess_scavenger") and int(r.get("key_e", 0)) == 1
		elif bool(r.get("pity", false)):
			early_pity = true
	_expect(pity_seen and not early_pity, "open %d of the Uncommon Pod (and no open before it) is the counter's bonus find: an Epic Keycard, a Core, an essence and Epic salvage" % every_u)
	_expect(int(Materials.read(s).get("key_e", 0)) >= key_e0 + 1, "the bonus find's Epic Keycard is in the hold")
	_expect(int(STORE.KEY_CHESTS["u"].pity) == 50 and int(STORE.KEY_CHESTS["e"].pity) == 30 and not bool(STORE.KEY_CHESTS["e"].free) and bool(STORE.KEY_CHESTS["u"].free), "the counters stand at 50 and 30; the Epic Pod has no free open, the Uncommon Pod one a day")
	_expect(float(STORE.POD_LUCKY["u"]) <= 0.05 and float(STORE.POD_LUCKY["e"]) <= 0.03, "the lucky bonus find stays a surprise")
	var se := {"coins": 0, "crystals": 0, "selected_stage": 12, "stage_unlocked": 13}
	_expect(STORE.chest_open_in(se, "e", "free", rng).has("why") and not STORE.free_waiting({"store_free": {"chest_u": STORE.now_s(), "pack_daily": STORE.now_s()}, "stage_unlocked": 5}), "no free Epic open, and it lights no red dot")
	# an old save keeps the opens it has counted and every Keycard it holds
	var old := {"coins": 0, "crystals": 0, "selected_stage": 12, "stage_unlocked": 13, "chest_opens": {"u": 7, "e": 9}, "materials": {"key_u": 4, "key_e": 2}}
	var ro: Dictionary = STORE.chest_open_in(old, "e", "key", rng)
	_expect(not ro.has("why") and STORE.opens_of(old, "e") == 10 and not bool(ro.get("pity", false)) and int(Materials.read(old).get("key_e", 0)) == 1 and int(Materials.read(old).get("key_u", 0)) == 4, "an old save: its counted opens stand (10 of 30 now, no bonus find at the old tenth) and its Keycards are its own")
	# the pay-back: no pod returns its crystal price in crystals (no profit loop)
	var rb := RandomNumberGenerator.new()
	rb.seed = 11
	for tb in STORE.CHEST_ORDER:
		var sb := {"crystals": 2000000000, "selected_stage": 12, "stage_unlocked": 13, "materials": {"key_u": 5000, "key_e": 5000}}
		# (the Epic Pod has no crystal price since 2026-12-02: its payback is measured against its Keycard's worth)
		var price: int = int(STORE.KEY_CHESTS[tb].crystals)
		var how := "crystals" if price > 0 else "key"
		if price <= 0:
			price = int(Materials.KINDS[String(STORE.KEY_CHESTS[tb].key)].crystals)
		var back := 0.0
		for i in 3000:
			back += float(Dictionary(STORE.chest_open_in(sb, String(tb), how, rb)).get("crystals", 0)) / 3000.0
		_expect(back < 0.35 * float(price), "pod %s pays back %.1f crystals of its %d" % [String(tb), back, price])
	# EPIC PODS ARE EARNED ONLY (2026-12-02, REVIEW-economy-2.md): nothing sells an Epic Keycard or an Epic Pod for crystals
	var s_ep := {"crystals": 100000, "selected_stage": 12, "stage_unlocked": 13}
	_expect(STORE.chest_open_in(s_ep, "e", "crystals", rb).has("why") and int(s_ep.crystals) == 100000, "the Epic Pod cannot be opened with crystals")
	var epic_sold: Array = []
	for dl in Array(STORE.PART_DEALS) + Array(STORE.SPECIALTY):   # (KEY_DEALS, the empty keycard list, went with the 7 Dec store rebuild)
		if String(dl.kind) == "key_e":
			epic_sold.append("Store")
	for p in Deals.POOL:
		if Dictionary(p.give).has("key_e"):
			epic_sold.append("deal " + String(p.id))
	for k in range(1, StageData.MAX_STAGE / StageOffers.EVERY + 1):
		if Dictionary(StageOffers.offer(k * StageOffers.EVERY).reward).has("key_e"):
			epic_sold.append("stage offer %d" % (k * StageOffers.EVERY))
	for t in range(1, Season.TIERS + 1):
		if Season.reward(t, true).has("key_e"):
			epic_sold.append("season premium %d" % t)
	for sg in Spin.SEGMENTS:
		if Dictionary(sg.reward).has("key_e"):
			epic_sold.append("spin (extra spins cost crystals)")
	_expect(epic_sold.is_empty(), "no Epic Keycard for crystals: %s" % str(epic_sold))
	# THE FORGE PATH (2026-12-02 round 3): five Uncommon Keycards make an Epic one (Materials recipe key_e), so no
	# Uncommon Keycard is sold either, and an Epic find from a pod opened with crystals holds no Epic Keycard
	var key_sold: Array = []
	for dl in Array(STORE.PART_DEALS) + Array(STORE.SPECIALTY):
		if String(dl.kind).begins_with("key_"):
			key_sold.append("Store %s" % String(dl.kind))
	for p in Deals.POOL:
		if Dictionary(p.give).has("key_u") or Dictionary(p.give).has("key_e"):
			key_sold.append("deal " + String(p.id))
	for k in range(1, StageData.MAX_STAGE / StageOffers.EVERY + 1):
		if Dictionary(StageOffers.offer(k * StageOffers.EVERY).reward).has("key_u"):
			key_sold.append("stage offer %d" % (k * StageOffers.EVERY))
	for t in range(1, Season.TIERS + 1):
		if Season.reward(t, true).has("key_u"):
			key_sold.append("season premium %d" % t)
	for i_sp in Spin.SEGMENTS.size():   # the free spin of the day may land on a key; a paid one never
		if Spin.has_key(i_sp) and Spin.chance(i_sp, true) > 0.0:
			key_sold.append("paid spin")
	_expect(key_sold.is_empty(), "no Keycard of any kind for crystals or coins (the Forge turns Uncommon into Epic): %s" % str(key_sold))
	var s_pu := {"crystals": 100000, "selected_stage": 12, "stage_unlocked": 13, "chest_opens": {"u": int(STORE.POD_COUNTER["u"]) - 1}}
	var pity_buy: Dictionary = STORE.chest_open_in(s_pu, "u", "crystals", rb)
	_expect(bool(pity_buy.get("pity", false)) and not pity_buy.has("key_e") and int(Materials.read(s_pu).get("key_e", 0)) == 0, "an Epic find from a crystal-bought Uncommon Pod holds no Epic Keycard")
	var s_pk := {"crystals": 0, "selected_stage": 12, "stage_unlocked": 13, "chest_opens": {"u": int(STORE.POD_COUNTER["u"]) - 1}}
	Materials.add(s_pk, "key_u", 1)
	var pity_key: Dictionary = STORE.chest_open_in(s_pk, "u", "key", rb)
	_expect(bool(pity_key.get("pity", false)) and int(Materials.read(s_pk).get("key_e", 0)) == 1, "an Epic find from a Keycard-opened Uncommon Pod still holds its Epic Keycard")
	# PATROL'S salvage goes through the income dial (2026-12-02 round 3)
	_expect(StageData.salvage_coins("legendary", 60) < GearData.drop_coins("legendary"), "salvage at stage 60 is dialled")
	# BOSS RUSH never pays less a round as you go on
	var rush_prev := 0
	var rush_ok := true
	for s_r in range(BossRush.RUSH_FROM, StageData.MAX_STAGE + 1):
		rush_ok = rush_ok and BossRush.round_coins(s_r) >= rush_prev
		rush_prev = BossRush.round_coins(s_r)
	_expect(rush_ok, "a Boss Rush round never pays less at a later stage")
	# THE ONE PRICE TABLE: every deal is its worth (Deals.worth) and Deals.OFF below it, by the rule
	for p in Deals.POOL:
		var w: float = Deals.worth(Dictionary(p.give))
		var was_ok: bool = int(p.was) == roundi(w * (float(Deals.COIN_CR) if String(p.cur) == "coins" else 1.0))
		_expect(was_ok and int(p.cost) == Deals.price_for(w, String(p.cur)), "deal %s: worth %d, price %d by the rule (was %d, cost %d)" % [String(p.id), roundi(w), Deals.price_for(w, String(p.cur)), int(p.was), int(p.cost)])
	var prev_cents := 0
	for k in range(1, StageData.MAX_STAGE / StageOffers.EVERY + 1):
		var so := StageOffers.offer(k * StageOffers.EVERY)
		# REAL MONEY ONLY (2026-12-04): a price tier, never crystals; the ladder never goes down; every offer pays at
		# least 1.5 times the best crystal pack's rate (90 a dollar) in worth
		var per_dollar: float = float(so.was) / (float(so.cents) / 100.0)
		_expect(not so.has("cost") and String(so.price).begins_with("$") and int(so.cents) >= prev_cents and per_dollar >= 135.0 and absf(Deals.worth(Dictionary(so.reward)) - float(so.was)) < 1.0, "stage offer %d: worth %d, price %s (%d crystals' worth a dollar)" % [k * StageOffers.EVERY, int(so.was), String(so.price), roundi(per_dollar)])
		prev_cents = int(so.cents)
	for o in STORE.OFFERS:
		if Dictionary(o.get("reward", {})).has("coins"):
			var rate: float = float(o.reward.coins) / float(o.price)
			_expect(rate >= float(Deals.COIN_CR) and rate <= float(Deals.COIN_CR) * 1.25, "%s: %.1f coins a crystal (the table says %d, bulk up to a quarter more)" % [String(o.name), rate, Deals.COIN_CR])
	var last_rate := 0.0
	var best_rate := 0.0
	var best_label := ""
	for pk in STORE.PACKS:
		if String(pk[0]).begins_with("Crystals x"):
			var rate2: float = float(String(pk[0]).get_slice("x", 1)) / float(String(pk[2]).trim_prefix("$"))
			_expect(rate2 > last_rate, "%s: %.1f crystals a dollar, more than the smaller pack" % [String(pk[0]), rate2])
			last_rate = rate2
			if rate2 > best_rate:
				best_rate = rate2
				best_label = String(pk[1])
	_expect(best_label.begins_with("best"), "the 'best value' pack is the best rate (%.1f a dollar)" % best_rate)
	# Spin: a paid spin pays back about its price, never much more
	var spin_w := 0.0
	for i in Spin.SEGMENTS.size():
		spin_w += Spin.chance(i, true) * Deals.worth(Dictionary(Spin.SEGMENTS[i].reward))
	_expect(spin_w <= float(Spin.EXTRA_COST) * 1.1, "a paid spin is worth %.1f crystals for %d" % [spin_w, Spin.EXTRA_COST])
	# every coin a fight pays goes through the income dial: the salvage pile too
	_expect(StageData.salvage_coins("legendary", 60) == roundi(float(GearData.drop_coins("legendary")) * StageData.coin_pay(60)) and StageData.salvage_coins("common", 1) == GearData.drop_coins("common"), "salvage coins go through the dial (stage 60 Legendary: %d)" % StageData.salvage_coins("legendary", 60))
	# the Star Chart's price climbs smoothly from star 5 on (BALANCE.md problem 11 feared an integer step at star 10:
	# star 9 5,130, star 10 6,000; the first stars double from a few hundred coins, which is fine)
	var jump := 0.0
	for n in range(5, Talents.SIZE + 1):
		jump = maxf(jump, float(Talents.cost(n).coins) / float(Talents.cost(n - 1).coins))
	_expect(jump < 1.4 and int(Talents.cost(9).coins) > 5000, "Star Chart: the biggest step from one star's coins to the next is x%.2f (star 9: %d)" % [jump, int(Talents.cost(9).coins)])
	# Keycards are earned once: a boss stage pays its Keycard on the first clear only
	_expect(int(Materials.stage_drop(10, false, rng, true).get("key_e", 0)) == 1 and int(Materials.stage_drop(5, false, rng, true).get("key_u", 0)) == 1, "first clear: the big boss an Epic Keycard, the mini-boss an Uncommon one")
	_expect(not Materials.stage_drop(10, false, rng, false).has("key_e") and not Materials.stage_drop(10, false, rng, false).has("key_u") and not Materials.stage_drop(15, true, rng, false).has("key_e"), "a replayed boss stage pays no Keycard")
	_expect(int(Dictionary(Materials.recipe("key_e").needs).get("key_u", 0)) == 5, "five Uncommon Keycards make an Epic one")
	_expect(STORE.claim_pack_in(s, STORE.PACKS_FREE[0]) == "" and STORE.claim_pack_in(s, STORE.PACKS_FREE[0]) == "Not ready", "the daily pack's free part claims once a day")
	_expect(STORE.odds_text(STORE.KEY_CHESTS["u"]).begins_with("45% 600 coins"), "odds text: " + STORE.odds_text(STORE.KEY_CHESTS["u"]))


# stars (Rudy, 2026-11-06, DESIGN-stars.md): earned by levelling and collecting, never stage-locked;
# gold 1-5 then red 1-5; pilot level only opens the door; premium = crystals only
func _check_gates() -> void:
	_expect(Gates.MAX_STAR == 10 and Gates.gold(7) == 5 and Gates.red(7) == 2 and not Gates.is_red(5) and Gates.is_red(6), "stars: 1-5 gold, 6-10 red")
	_expect(Gates.text(3) == "★★★" and Gates.text(7) == "★★" and Gates.badge(7) == "R★★" and Gates.long_text(1) == "1 star" and Gates.long_text(8) == "red 3", "star texts")
	_expect(is_equal_approx(Gates.power_mult(1), 1.0) and is_equal_approx(Gates.power_mult(5), 1.32) and is_equal_approx(Gates.power_mult(10), 1.92), "power: +8% a gold star, +12% a red one")
	_expect(Gates.level_cap("hero", 1) == 10 and Gates.level_cap("hero", 5) == 50 and Gates.level_cap("hero", 10) == 100 and Gates.level_cap("turret", 5) == 20 and Gates.level_cap("turret", 10) == 40 and Gates.level_cap("drone", 5) == 10 and Gates.level_cap("drone", 10) == 20, "level caps: 10 / 4 / 2 a star")
	_expect(Heroes.MAX_LEVEL == 100 and Turrets.MAX_TRACK == 40 and DroneData.MAX_LEVEL == 20, "the track maxima match red 5")
	_expect(Gates.door(2) == 5 and Gates.door(5) == 28 and Gates.door(6) == 35 and Gates.door(10) == 55, "pilot-level doors: money buys speed, play buys the ceiling")
	var n2 := Gates.need("hero", 2, "solar")
	_expect(int(n2.coins) == 2000 and int(n2.shards) == 5 and int(n2.mats.get("ess_solar", 0)) == 0 and not n2.mats.has("coil"), "2 stars: 5 shards + 2,000 coins, no essence")
	var n5 := Gates.need("hero", 5, "ion")
	_expect(int(n5.shards) == 100 and int(n5.mats.get("herocore", 0)) == 1 and not n5.mats.has("coil") and int(n5.coins) == 80000, "5 stars: 100 shards + 20 essences + a Hero Core + 80,000")
	var n10 := Gates.need("hero", 10, "ion")
	_expect(int(n10.shards) == 350 and int(n10.mats.get("ess_ion", 0)) == 80 and int(n10.mats.get("herocore", 0)) == 6, "red 5: 350 shards + 80 essences + 6 Hero Cores")
	_expect(Gates.need_text(n2) == "5 shards + 2000 coins", "need text: " + Gates.need_text(n2))
	_expect(Gates.need("drone", 2, "ion").mats.has("rotor") and Gates.need("drone", 3, "ion").mats.has("gyro") and Gates.need("drone", 4, "ion").mats.has("flightcore") and not Gates.need("turret", 2, "ion").mats.has("rotor"), "the drone line for drone stars, nothing of it for turrets")
	_expect(Heroes.gate("nyx") == 0 and Heroes.gate_open({"stage_unlocked": 1}, "ember") and Turrets.gate("prism") == 0 and DroneData.gate("bat") == 0, "no stage gates anywhere")
	# a hero: the level cap holds at Lv.10 until 2 stars
	var s := {"stage_unlocked": 1, "pilot_xp": 0, "coins": 100000, "materials": {"suitpatch": 20}}   # (the hero line from Lv.5)
	var h := Heroes.read(s)
	for i in 25:
		Heroes.level_up(s, h, "rook")
	_expect(Heroes.level(h, "rook") == 10, "1 star: Rook stops at Lv.10 (got %d)" % Heroes.level(h, "rook"))
	# a drone body: level at the cap, essences, rotors, coins
	var ds := {"pilot_xp": Turrets.xp_for_level(5), "coins": 5000, "materials": {"ess_ion": 2, "rotor": 2}, "drone": {"body": "scout", "pod": "blaster", "level": 1}}
	var dr := DroneData.read(ds)
	_expect(DroneData.star(dr) == 1 and DroneData.level_cap(dr) == 2 and DroneData.why_not_star(ds, dr) == "Lv.2 first", "a fresh Scout: 1 star, cap Lv.2 (got %s)" % DroneData.why_not_star(ds, dr))
	dr.level = 2
	_expect(DroneData.star_up(ds, dr) == "" and DroneData.star(dr) == 2 and DroneData.level_cap(dr) == 4 and int(Materials.read(ds).rotor) == 0 and int(ds.coins) == 3500 and is_equal_approx(DroneData.star_mult(dr), 1.08), "Scout to 2 stars: 2 sparks + 2 rotors + 1,500 coins; cap Lv.4, +8%")
	ds["drone"] = dr
	_expect(DroneData.star(DroneData.read(ds), "scout") == 2 and DroneData.star(DroneData.read(ds), "wisp") == 1, "drone stars round trip, per body")
	# Ember (Legendary): 160 of his shards, nothing else; he arrives at 3 stars
	_expect(Heroes.cost_text("ember") == "160 shards" and not Heroes.can_afford({"coins": 999999, "crystals": 99999, "parts": {"alloy": 99, "cell": 99, "core": 99}, "materials": {"ess_solar": 9}}, "ember"), "Ember: 160 shards; coins and crystals buy nothing")
	var ps := {"stage_unlocked": 1, "coins": 999999, "crystals": 700, "parts": {"alloy": 99, "cell": 99, "core": 99}, "materials": {"ess_solar": 9}}
	var ph := Heroes.read(ps)
	Heroes.add_shards(ph, "ember", 159)
	_expect(Heroes.unlock(ps, ph, "ember") == "1 more shards" and not Heroes.owned(ph, "ember"), "Ember: 159 shards are one short")
	Heroes.add_shards(ph, "ember", 1)
	_expect(Heroes.unlock(ps, ph, "ember") == "" and Heroes.owned(ph, "ember") and int(ps.crystals) == 700 and Heroes.tier(ph, "ember") == 3, "Ember: 160 shards, arrives at 3 stars (Legendary)")

# the star chart (Talents: the talent map of dev197, rebuilt 2026-11-25 as four constellations of
# ten stars; the price, the door and the power cards follow the TOTAL)
func _check_talents() -> void:
	_expect(Talents.count({}) == 0 and Talents.next_k({}) == 1 and Talents.SIZE == 40 and Talents.ORDER.size() == 4 and Talents.TRACK_SIZE == 10, "a fresh save: no stars, star 1 next, four constellations of ten")
	# the four tracks as designed: what each gives when complete, the tenth a capstone, neighbours
	# never alike, and no star that gives nothing (the old map's turret stars did)
	var full := {"rifle": {"damage": 0.09, "crit_rate": 0.015, "crit_dmg": 0.08}, "dome": {"hp_mult": 0.10, "fortress": 0.12},
		"watcher": {"fire_rate": 0.07, "ability_haste": 0.08}, "hive": {"coins": 0.17, "gem_xp": 0.12, "magnet": 10.0}}
	var none := Heroes.stats({})
	for tr in Talents.ORDER:
		var tot := Talents.totals({"talent_tracks": {tr: 10}}, tr)
		var same: bool = tot.size() == Dictionary(full[tr]).size()
		for k in full[tr]:
			same = same and is_equal_approx(float(tot.get(k, -1.0)), float(full[tr][k]))
		_expect(same and Array(Talents.TRACKS[tr].stars).size() == 9, "%s complete gives %s" % [tr, Talents.totals_text({"talent_tracks": {tr: 10}}, tr)])
		for i in range(1, 11):
			var sd := Talents.star(tr, i)
			_expect(float(sd.per) > 0.0 and UIKit.ic(String(sd.icon)) != null and bool(sd.capstone) == (i == 10), "%s star %d: a bonus, a painted icon, the tenth is the capstone" % [tr, i])
			_expect(i == 1 or i == 10 or String(sd.stat) != String(Talents.star(tr, i - 1).stat), "%s: stars %d and %d give different things" % [tr, i - 1, i])
			var a := Heroes.stats({"talent_tracks": {tr: i - 1}})
			var b := Heroes.stats({"talent_tracks": {tr: i}})
			var moved := false
			for key in ["damage", "crit_rate", "crit_dmg", "hp", "fortress", "fire_rate", "ability_cd", "coins", "gem_xp", "magnet"]:
				moved = moved or not is_equal_approx(float(a[key]), float(b[key]))
			_expect(moved, "%s star %d changes a number the fight reads" % [tr, i])
	_expect(Talents.star_text("rifle", 1) == "Bolt damage +1.5%" and Talents.star_text("rifle", 10) == "Bolt damage +3%" and Talents.star_text("watcher", 2) == "Ability recharge 2% faster" and Talents.star_text("hive", 5) == "Pickup reach +10 px" and Talents.star_text("hive", 10) == "Coins +5%", "star texts: " + Talents.star_text("watcher", 2))
	_expect(Talents.totals_text({"talent_tracks": {"rifle": 3}}, "rifle") == "Bolt damage +3%  ·  Crit rate +0.5%" and Talents.totals_text({}, "rifle") == "", "a constellation's total so far: " + Talents.totals_text({"talent_tracks": {"rifle": 3}}, "rifle"))
	# the price and the door follow the TOTAL, whichever constellation the star is in
	_expect(int(Talents.cost(1).coins) == 330 and Talents.cost(1).mats.is_empty() and int(Talents.cost(15).mats.get("core", 0)) == 2 and Talents.cost(25).mats.has("ess_ion") and Talents.cost(29).mats.has("ess_nightmare") and int(Talents.cost(35).mats.get("coil", 0)) == 2 and Talents.door(7) == 7, "costs: coins, then cores, essences, coils (star 25 asks for %s); star k opens at pilot level k" % Parts.text(Talents.cost(25).mats))
	var s := {"pilot_xp": 0, "coins": 0}
	_expect(Talents.why_not(s, "dome") == "330 coins needed" and not Talents.affordable(s), "star 1: coins first (got %s)" % Talents.why_not(s, "dome"))
	s["coins"] = 330
	_expect(Talents.affordable(s) and Talents.buy(s, "dome") == "" and Talents.count(s) == 1 and Talents.have(s, "dome") == 1 and int(s.coins) == 0 and int(s.talents) == 1, "star 1 charted in the Dome")
	_expect(Talents.why_not(s, "rifle") == "Pilot Lv.2 first" and Talents.why_not(s, "dome") == "Pilot Lv.2 first" and Talents.buy(s, "rifle") != "" and Talents.count(s) == 1, "star 2 waits for pilot level 2 in every constellation (got %s)" % Talents.why_not(s, "rifle"))
	s["pilot_xp"] = Turrets.xp_for_level(3)
	s["coins"] = 100000
	var paid := int(s.coins)
	_expect(Talents.buy(s, "hive") == "" and paid - int(s.coins) == int(Talents.cost(2).coins), "the 2nd star costs cost(2) in the Hive Mother")
	paid = int(s.coins)
	_expect(Talents.buy(s, "watcher") == "" and paid - int(s.coins) == int(Talents.cost(3).coins) and Talents.count(s) == 3 and Talents.why_not(s, "rifle") == "Pilot Lv.4 first", "the 3rd star costs cost(3) in the Watcher; the 4th waits for pilot level 4")
	_expect(Talents.tracks(s) == {"rifle": 0, "dome": 1, "watcher": 1, "hive": 1}, "one star in three constellations (got %s)" % str(Talents.tracks(s)))
	var bn := Talents.bonus(s)
	_expect(is_equal_approx(float(bn.hp_mult), 0.02) and is_equal_approx(float(bn.gem_xp), 0.03) and is_equal_approx(float(bn.fire_rate), 1.01) and is_equal_approx(float(bn.damage), 1.0) and not bn.has("turret_dmg"), "three stars: hero health +2%, gem XP +3%, fire rate +1%; no turret bonus is left")
	var s0 := s.duplicate(true)
	s0.erase("talent_tracks")
	s0["talents"] = 0
	var st0 := Heroes.stats(s0)
	var st3 := Heroes.stats(s)
	_expect(is_equal_approx(float(st3.fire_rate), float(st0.fire_rate) * 1.01) and is_equal_approx(float(st3.gem_xp), float(st0.gem_xp) + 0.03) and float(st3.hp) > float(st0.hp) and is_equal_approx(float(st3.turret_dmg), float(st0.turret_dmg)), "the hero stats carry the stars")
	# THE WATCHER: its four Ability stars take 8% off the ability's cooldown
	var hw := Heroes.stats({"talent_tracks": {"watcher": 9}})
	_expect(is_equal_approx(float(Talents.bonus({"talent_tracks": {"watcher": 2}}).ability_haste), 0.02) and is_equal_approx(float(hw.ability_cd), float(none.ability_cd) * 0.92), "the ability recharges sooner: %.1f s -> %.1f s" % [float(none.ability_cd), float(hw.ability_cd)])
	# an OLD save (one number) is read in the old map's order; charting writes the four tracks back
	var old := {"talents": 23, "pilot_xp": Turrets.xp_for_level(40), "coins": 999999, "materials": {"ess_solar": 9}}
	_expect(Talents.tracks(old) == {"rifle": 10, "dome": 0, "watcher": 10, "hive": 3} and Talents.count(old) == 23 and Talents.count({"talents": 99}) == 40, "an old save of 23 stars reads rifle 10, watcher 10, hive 3 (got %s)" % str(Talents.tracks(old)))
	_expect(Talents.buy(old, "dome") == "" and Talents.count(old) == 24 and int(old.talents) == 24 and old.talent_tracks == {"rifle": 10, "dome": 1, "watcher": 10, "hive": 3}, "the 24th star goes where the player says, and the tracks are saved")
	_expect(Talents.why_not(old, "rifle") == "Constellation complete" and Talents.buy(old, "rifle") != "" and Talents.count(old) == 24, "a complete constellation takes no more stars")
	_expect(Talents.blocked_by({"talents": 40}, "hive") == "all" and not Talents.affordable({"talents": 40, "coins": 999999}), "a complete chart has nothing to buy")
	# the power cards hang on the total, however it is spread
	var spread := {"talent_tracks": {"rifle": 3, "dome": 3, "watcher": 2, "hive": 1}}
	_expect(Talents.count(spread) == 9 and Talents.cards(spread).is_empty() and String(Talents.next_card(spread).id) == "focus_fire" and int(Talents.next_card(spread).left) == 1, "nine stars over four constellations: no card yet, one star to go")
	spread.talent_tracks["hive"] = 2
	_expect(Talents.count(spread) == 10 and Talents.cards(spread) == ["focus_fire"] and String(Talents.next_card(spread).id) == "salvage", "the tenth star IN TOTAL unlocks Focus Fire")
	_expect(Talents.cards({"talents": 20}) == ["focus_fire", "salvage"] and Talents.next_card({"talents": 40}).is_empty(), "cards unlocked so far")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_expect(not Cards.draw({}, 99, rng, 99, true, [], "rook", 0).has("focus_fire") and Cards.draw({}, 99, rng, 99, true, [], "rook", 10).has("focus_fire") and not Cards.draw({}, 99, rng, 99, true, [], "rook", 10).has("salvage") and Cards.draw({}, 99, rng, 99, true, [], "rook", 40).has("mirror_shell"), "talent cards are offered only once their total is charted")
	for id in Talents.CARD_AT.values():
		_expect(Cards.CARDS.has(id) and Cards.LEVELS.has(id) and ResourceLoader.exists(String(Cards.CARDS[id].pic)), "talent card %s: card, overcharge text, picture" % id)
	# a loadout week (Events.kit_save) fights without the stars; the player's own save keeps them
	var real := {"stage_unlocked": 13, "event_theme_test": "glass_arsenal", "talents": 12, "talent_tracks": {"rifle": 6, "dome": 6}}
	var kit := Events.kit_save(real, 12)
	_expect(Talents.count(kit) == 0 and Talents.count(real) == 12, "a loadout week's kit carries no stars (got %d)" % Talents.count(kit))
	Events.open({})   # (the test week is no longer forced)
	# the old single path, as gear.gd's old Star Map still asks for it
	var leg := {"pilot_xp": 0, "coins": 330}
	_expect(Talents.next(leg) == 1 and String(Talents.node(10).card) == "focus_fire" and String(Talents.node(5).card) == "" and Talents.text(1) == "Bolt damage +1.5%" and Talents.bonus_text(11) == "+1%" and Talents.buy(leg) == "" and Talents.have(leg, "rifle") == 1, "the old path still answers: star n of 40 in the old order")
	# the page and what it draws with
	_expect(ResourceLoader.exists("res://star_chart.tscn"), "the Star Chart page exists")
	for tr in Talents.ORDER:
		_expect(ResourceLoader.exists("res://talents/nebula_%d.png" % int(Talents.TRACKS[tr].sky)), "%s has its sky picture" % tr)

# the Scrap Belt family (Luna, dev198; queue 17 b): machines join from stage 11, the Wrecker and
# the Salvage Queen are planet 2's bosses, every piece is cut
# THE THORNWING (2026-12-02): the Hive's own mini-boss, no brood; spines and a wall of poison with one fair gap
func _check_thornwing() -> void:
	var last: Array = StageData.waves(5)[StageData.waves(5).size() - 1]
	var has_tw := false
	for spec in last:
		if String(spec[0]) == "thornwing":
			has_tw = true
	_expect(has_tw, "stage 5 spawns the Thornwing in its last wave")
	var def: Dictionary = StageData.ENEMIES["thornwing"]
	_expect(StageData.is_boss("thornwing") and not def.has("spawns") and not def.has("lay_every") and not def.has("launches") and String(def.get("intro", "")) != "", "the Thornwing: a boss with no brood, and a line for the Collection")
	_expect(String(StageData.FAMILY_BOSS[0][0]) == "thornwing" and String(StageData.FAMILY_BOSS[0][1]) == "hive_mother" and StageData.family_boss(0, true) == "thornwing","the Hive family: Thornwing young, Hive Mother grown")
	_expect(Codex.enemy_tex("thornwing") != null and ResourceLoader.exists(StageIntel.pic_path("thornwing")), "the Thornwing has a picture in the menus (a stand-in until Luna's)")
	# LUNA'S RENDERS of 2 December (tools/cut_thornwing.gd, cut_wpn_side.gd, cut_base2.gd CUT_ONLY=cores, cut_cards4.gd)
	_expect(StageIntel.pic_path("thornwing") == "res://enemies/thornwing.png", "the Thornwing's menus show Luna's own whole picture, not the stand-in")
	for n in ["body", "glow", "claw_l", "claw_r", "wing"]:
		_expect(ResourceLoader.exists("res://enemies/parts/thornwing_%s.png" % n), "the Thornwing's %s is cut" % n)
	_expect(EnemyRig.thornwing_pieces().size() == 4 and EnemyRig.thornwing_pieces()[0] == EnemyRig._t("thornwing_wing"), "the Thornwing throws its own wings and claws on a boss death")
	for i in 6:
		_expect(ResourceLoader.exists("res://enemies/parts/thornwing_chunk_%d.png" % i), "the Thornwing's death chunk %d is cut (every kill throws them)" % i)
	var bsrc: String = (load("res://battle.gd") as GDScript).source_code
	_expect(bsrc.contains("\"diver\", \"thornwing\", \"mite\", \"hulk\", \"rivet\", \"dart\", \"queen\""), "a killed Thornwing breaks into Luna's chunks (battle.gd _spawn_shards)")
	var tip: Vector2 = EnemyRig.thornwing_tip(Vector2(240.0, 220.0), 104.0 * 1.35)
	_expect(tip.y > 260.0 and tip.y < 330.0, "the Thornwing's spines leave the tip of its head (y %.0f)" % tip.y)
	for hid in ["rook", "sparks", "frost", "hollow", "nyx", "ember", "orbit", "gizmo", "tundra", "inkwell", "mirage", "blaze"]:
		_expect(ResourceLoader.exists("res://gear/wpn_side_%s.png" % hid), "%s's weapon has Luna's side view" % hid)
	for th in Backdrop.CORE_THEME_RECT:
		_expect(ResourceLoader.exists("res://base/core_%s.png" % th) and Base.THEMES.has(th), "the %s theme has Luna's dressed core" % th)
		_expect(Backdrop.theme_of_col(Base.theme_col(String(th))) == String(th), "the core knows the %s theme by its colour" % th)
	_expect(Backdrop.theme_of_col(Color(0, 0, 0, 0)) == "" and not Backdrop.CORE_THEME_RECT.has("starfall"), "no theme = the plain core; Starfall keeps the plain core until she paints one")
	for cid in ["point_blank", "far_reach"]:
		_expect(ResourceLoader.exists("res://cards/pic_%s.png" % cid), "the %s card has Luna's emblem" % cid)
	var B = load("res://battle.gd")
	_expect(B.THORN_ROUND.has("spines") and B.THORN_ROUND.has("wall") and B.THORN_ROUND.has("aim") and String(B.BOSS_SHOT.get("thornwing", "")) == "spine", "the Thornwing's round: spines, the aimed mark, the wall")
	var bn = B.new()
	bn.soldier_pos = Vector2(240.0, 600.0)
	var fair := true
	for i in 60:
		bn.soldier_pos.x = 40.0 + 400.0 * float(i) / 59.0
		var e := {"type": "thornwing", "pos": Vector2(240.0, 220.0), "mini": true, "ph": 0.0, "r": 50.0}
		bn._thorn_start(e, "wall", false)
		var gx: float = float(e.sig.gap)
		if gx < B.THORN_GAP_EDGE - 0.1 or gx > bn.FIELD_W - B.THORN_GAP_EDGE + 0.1 or absf(gx - bn.soldier_pos.x) > B.THORN_GAP_NEAR.y + 0.1:
			fair = false
	_expect(fair, "a wall's gap is never by the screen's edge and always a short slide from the hero")
	var e2 := {"type": "thornwing", "pos": Vector2(240.0, 220.0), "mini": true, "ph": 0.0, "r": 50.0, "hp": 100.0}
	bn.enemies.append(e2)   # a live Thornwing: its walls only hurt while it lives
	bn.soldier_pos = Vector2(240.0, 600.0)
	bn._thorn_start(e2, "spines", false)
	e2.sig.t = 0.0
	bn._thorn_sig(e2, e2.sig)
	var spines := 0
	for eb in bn.enemy_bullets:
		if String(eb.kind) == "spine" and bool(eb.boss) and not bool(eb.base):
			spines += 1
	_expect(spines == 3, "a young Thornwing's fan is three spines at the hero, none at the base (got %d)" % spines)
	bn._thorn_start(e2, "wall", false)
	var gap: float = float(e2.sig.gap)
	e2.sig.t = 0.0
	bn._thorn_sig(e2, e2.sig)
	_expect(bn._thorn_walls.size() == 1, "the wall is breathed")
	bn.soldier_pos.x = gap   # in the gap: it passes him by
	var hp0: float = bn.pilot_hp
	for k in 300:
		bn._thorn_tick(1.0 / 30.0)
	_expect(is_equal_approx(bn.pilot_hp, hp0) and bn._poison_t <= 0.0, "flying in the gap: the wall does nothing")
	bn._thorn_walls.clear()
	bn._thorn_start(e2, "wall", false)
	gap = float(e2.sig.gap)
	e2.sig.t = 0.0
	bn._thorn_sig(e2, e2.sig)
	bn.soldier_pos.x = gap + B.THORN_GAP   # beside the gap
	bn.inv_t = 0.0
	for k in 300:
		bn._thorn_tick(1.0 / 30.0)
	_expect(bn.pilot_hp < hp0 and bn._poison_t > 0.0, "outside the gap: a hit and poison")
	bn.enemies.erase(e2)   # the Thornwing gone: its wall thins away and hurts no one
	bn._thorn_walls.clear()
	bn._thorn_start(e2, "wall", false)
	gap = float(e2.sig.gap)
	e2.sig.t = 0.0
	bn._thorn_sig(e2, e2.sig)
	bn.soldier_pos.x = gap + B.THORN_GAP
	bn.inv_t = 0.0
	bn._poison_t = 0.0
	var hp1: float = bn.pilot_hp
	for k in 300:
		bn._thorn_tick(1.0 / 30.0)
	_expect(is_equal_approx(bn.pilot_hp, hp1) and bn._poison_t <= 0.0 and bn._thorn_walls.is_empty(), "a wall left by a dead Thornwing fades and does no harm")
	bn.free()

func _check_scrap() -> void:
	for id in StageData.SCRAP:
		_expect(StageData.ENEMIES.has(id) and String(StageData.ENEMIES[id].get("family", "")) == "scrap", "machine %s in the enemy table" % id)
		_expect(ResourceLoader.exists("res://enemies/scrap/%s_whole.png" % id) and EnemyRig.is_machine(id), "machine %s: whole picture + rig entry" % id)
	for id in ["mite", "hulk", "rivet", "dart", "queen"]:
		_expect(ResourceLoader.exists("res://enemies/parts/%s_chunk_0.png" % id), "machine %s: death chunks" % id)
	_expect(StageData.is_boss("queen") and StageData.is_boss("wrecker") and StageData.is_boss("hive_mother") and not StageData.is_boss("mite"), "bosses by trait")
	_expect(StageData.boss_id(15, true) == "wrecker" and StageData.boss_id(20, false) == "queen" and StageData.boss_id(10, false) == "hive_mother" and StageData.boss_id(5, true) == "thornwing", "planet 2: the Wrecker at 15, the Queen at 20; on planet 1 the Thornwing at 5, the Hive Mother at 10")
	_expect(StageData.family_mix(10) == [0, 1.0] and StageData.family_mix(11) == [1, 0.5] and StageData.family_mix(15) == [1, 1.0] and StageData.family_mix(21) == [2, 0.5] and StageData.family_mix(60) == [5, 1.0], "one family a planet: half and half on its first stage, alone from its fifth")
	var kinds := func(stage: int) -> Array:
		var out: Array = []
		for w in StageData.waves(stage):
			for spec in w:
				if not out.has(spec[0]):
					out.append(spec[0])
		return out
	var k5: Array = kinds.call(5)
	var k11: Array = kinds.call(11)
	var k15: Array = kinds.call(15)
	var k20: Array = kinds.call(20)
	_expect(not k5.has("mite") and k5.has("thornwing") and not k5.has("hive_mother"), "stage 5: bugs only, the Thornwing as the mini-boss (got %s)" % str(k5))
	_check_thornwing()
	_expect(k11.has("mite") and k11.has("scout") and k11.has("hulk") and not k11.has("rivet") and not k11.has("dart"), "stage 11: Mites and Hulks beside the bugs, no Rivet Gun or Dart yet (got %s)" % str(k11))
	_expect(k15.has("rivet") and k15.has("wrecker") and not k15.has("hive_mother") and k15.has("dart"), "stage 15: Rivet Guns, Darts, the Wrecker as the mini-boss (got %s)" % str(k15))
	_expect(kinds.call(12).has("rivet") and not kinds.call(12).has("dart") and kinds.call(14).has("dart") and not kinds.call(13).has("dart"), "ENEMY STYLES: the Rivet Gun from stage 12, the Dart from 14 (Rudy 2026-12-04)")
	_expect(k20.has("dart") and k20.has("queen") and not k20.has("scout"), "stage 20: Darts, the Queen, the bugs gone (one family a planet; got %s)" % str(k20))
	_expect(ResourceLoader.exists("res://ui/commander_urgent.png") and ResourceLoader.exists("res://ui/commander_calm.png"), "the commander portraits")

# RARITY AND STARS APART (HERO-PROGRESSION-PLAN.md sections 3, 4, 12; 2026-12-04): the ladder is shown as
# stars only; rarity is how rare a hero is to find; a rarer hero arrives a little higher with a small edge
# that shrinks to red 5; the stars unlock power-ups (passive x1.5 / x2 / x3, a free refresh, the hero card)
func _check_ascend() -> void:
	_expect(Gates.step_name(1) == "★" and Gates.step_name(5) == "★★★★★" and Gates.step_name(6) == "Red ★" and Gates.step_name(10) == "Red ★★★★★", "the ladder reads as stars only (gold, then red)")
	_expect(Gates.step_color(3) == Gates.GOLD_COL and Gates.step_color(7) == Gates.RED_COL, "star colours: gold, then red")
	for n in range(1, 11):
		for w in ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"]:
			_expect(not Gates.step_name(n).contains(w), "star %d is not named %s" % [n, w])
	# the rarity map (section 7, decision 1)
	var want := {"rook": 1, "sparks": 1, "gizmo": 2, "tundra": 2, "inkwell": 2, "orbit": 3, "frost": 3, "mirage": 3, "blaze": 3, "hollow": 4, "nyx": 4, "ember": 5}
	for id in Heroes.ORDER:
		_expect(Heroes.rarity(String(id)) == int(want.get(id, 0)), "%s is %s" % [id, Heroes.rarity_name(String(id))])
	_expect(Heroes.rarity_name("ember") == "Legendary" and Heroes.rarity_name("gizmo") == "Uncommon" and Heroes.rarity_key("nyx") == "epic", "rarity names")
	_expect(Heroes.arrive_star("rook") == 1 and Heroes.arrive_star("tundra") == 1 and Heroes.arrive_star("orbit") == 2 and Heroes.arrive_star("hollow") == 2 and Heroes.arrive_star("ember") == 3, "arrive stars: Common/Uncommon 1, Rare/Epic 2, Legendary 3")
	_expect(Heroes.arrive_slots("frost") == 1 and Heroes.arrive_slots("nyx") == 2 and Heroes.arrive_slots("ember") == 2, "Epic and Legendary arrive with an extra chip slot")
	# the edge: biggest on arrival, a straight line down to red 5, always under the element bonus
	_expect(is_zero_approx(Heroes.edge("rook", 1)) and is_zero_approx(Heroes.edge("rook", 10)), "Common: no edge")
	_expect(is_equal_approx(Heroes.edge("ember", 3), 0.13) and is_equal_approx(Heroes.edge("ember", 10), 0.05) and absf(Heroes.edge("ember", 5) - 0.11) < 0.006, "Legendary edge: +13% on arrival, about +11% at 5 stars, +5% at red 5")
	_expect(is_equal_approx(Heroes.edge("nyx", 2), 0.11) and roundi(Heroes.edge("nyx", 5) * 100.0) == 8 and is_equal_approx(Heroes.edge("nyx", 10), 0.04), "Epic edge: 11 / 8 / 4%")
	_expect(is_equal_approx(Heroes.edge("frost", 2), 0.07) and roundi(Heroes.edge("frost", 5) * 100.0) == 5 and roundi(Heroes.edge("tundra", 5) * 100.0) == 3, "Rare 7 -> 5%, Uncommon 3% at 5 stars")
	for id in Heroes.ORDER:
		for n in range(1, 11):
			_expect(Heroes.edge(String(id), n) < Heroes.WEAK_MULT - 1.0, "%s: the edge stays under the element bonus" % id)
	var s := {"coins": 0, "crystals": 0, "pilot_xp": 0, "hero": {"selected": "rook", "owned": ["rook", "frost", "hollow", "nyx", "tundra", "ember"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	var h := Heroes.read(s)
	_expect(Heroes.tier(h, "rook") == 1 and Heroes.tier(h, "tundra") == 1 and Heroes.tier(h, "frost") == 2 and Heroes.tier(h, "hollow") == 2 and Heroes.tier(h, "nyx") == 2 and Heroes.tier(h, "ember") == 3, "arrive: Rook and Tundra 1 star, Frost, Hollow, Nyx 2, Ember 3")
	_expect(Heroes.level_cap(h, "frost") == 20 and Heroes.level_cap(h, "rook") == 10 and Heroes.level_cap(h, "ember") == 30, "a rarer hero arrives with a higher level cap (still Lv.1)")
	# the edge reaches the fight: Frost and Rook at Lv.1 differ by his stars and his +7% edge only
	var fs := s.duplicate(true)
	fs.hero.selected = "frost"
	var ratio := float(Heroes.stats(fs).damage) / float(Heroes.stats(s).damage)
	_expect(absf(ratio - Gates.power_mult(2) * 1.07) < 0.002, "Frost hits +7%% harder than his stars alone (x%.3f)" % ratio)
	var st := Heroes.stats(s)
	_expect(is_equal_approx(float(st.gem_xp), 1.15) and int(st.refreshes) == 0 and not bool(st.start_card), "Rook at 1 star: Gem XP +15%, no star power-ups yet")
	h.tiers["rook"] = 2
	s["hero"] = Heroes.write(h)
	_expect(is_equal_approx(float(Heroes.stats(s).gem_xp), 1.225), "2 stars: passive x1.5 (Gem XP +22%)")
	h.tiers["rook"] = 3
	s["hero"] = Heroes.write(h)
	_expect(int(Heroes.stats(s).refreshes) == 1 and not bool(Heroes.stats(s).start_card), "3 stars: +1 free refresh")
	h.tiers["rook"] = 5
	s["hero"] = Heroes.write(h)
	st = Heroes.stats(s)
	_expect(bool(st.start_card) and is_equal_approx(float(st.gem_xp), 1.3), "5 stars: hero card in hand, passive x2")
	h.tiers["rook"] = 10
	s["hero"] = Heroes.write(h)
	_expect(is_equal_approx(float(Heroes.stats(s).gem_xp), 1.45), "red 5: passive x3")
	h.selected = "hollow"
	h.tiers["hollow"] = 2
	s["hero"] = Heroes.write(h)
	st = Heroes.stats(s)
	_expect(int(st.pierce_every) == 4 and int(st.refreshes) == 1, "Hollow at 3 stars: every 4th bolt pierces, a free refresh")
	_expect(Heroes.passive_text("hollow", 3) == "Every 4th bolt pierces" and Heroes.passive_text("frost", 2) == "Shots chill 20%" and Heroes.passive_text("nyx", 10) == "Crit rate +15%", "passive texts by star")
	_expect(Cards.hero_card("nyx") == "nyx_mark" and Cards.hero_card("nobody") == "", "every hero has his card")
	h.shards["frost"] = 100
	_expect(Heroes.evolve(h, "frost") and Heroes.tier(h, "frost") == 3 and Heroes.ascends(h, "frost") == 2, "Frost: 2 stars -> 3")
	h.tiers["nyx"] = 9
	_expect(Heroes.tier(h, "nyx") == 10 and not Heroes.can_evolve(h, "nyx"), "the ladder ends at red 5 for everyone")
	_check_star_convert()

# OLD SAVES (plan section 12): the save version 2 step keeps every hero's star (Orbit may gain one)
func _check_star_convert() -> void:
	var tiers := {"rook": 3, "frost": 2, "hollow": 1, "nyx": 3, "ember": 2, "orbit": 1, "inkwell": 1, "mirage": 2, "blaze": 1, "tundra": 1}
	var owned := ["rook", "sparks", "frost", "hollow", "nyx", "ember", "orbit", "gizmo", "tundra", "inkwell", "mirage", "blaze"]
	var old := {"version": 1, "coins": 7, "hero": {"selected": "nyx", "owned": owned, "levels": {"nyx": 33}, "def": {}, "tiers": tiers.duplicate(), "shards": {"nyx": 9}}}
	var before := {}
	for id in owned:   # the star each had, by the old sum (saved count + old start step - 1)
		before[id] = clampi(int(tiers.get(id, 1)) + int(Heroes.OLD_GRADE[id]) - 1, 1, 10)
	var d: Dictionary = SaveIO._migrate(old.duplicate(true))
	var h := Heroes.read(d)
	for id in owned:
		var now := Heroes.tier(h, String(id))
		if id == "orbit":
			_expect(now >= int(before[id]), "old save: Orbit keeps his star or gains one (%d -> %d)" % [int(before[id]), now])
		else:
			_expect(now == int(before[id]), "old save: %s keeps star %d (now %d)" % [id, int(before[id]), now])
	_expect(int(d.version) == SaveIO.VERSION and int(d.get("hp_convert", 0)) == 1 and int(d.coins) == 7 and Heroes.level(h, "nyx") == 33 and Heroes.shards(h, "nyx") == 9 and Heroes.selected(h) == "nyx", "old save: stamped, marked, the rest untouched")
	# Nyx had 3 saved on old start 4 (star 6); she arrives at 2 now, so her saved count is 5 (no star lost)
	_expect(Heroes.ascends(h, "nyx") == 5 and Heroes.ascends(h, "tundra") == 2 and Heroes.ascends(h, "frost") == 2, "old save: the saved counts move by the arrive star")
	var again: Dictionary = SaveIO._migrate(d.duplicate(true))
	_expect(JSON.stringify(again.hero) == JSON.stringify(d.hero), "the step runs once (a version 2 save is left alone)")
	var fresh: Dictionary = SaveIO._migrate({"version": 1, "coins": 1})
	_expect(not fresh.has("hero") and not fresh.has("hp_convert"), "an old save with no hero block is left alone")
	var empty: Dictionary = SaveIO._migrate({})
	_expect(empty.is_empty(), "a new player is left alone")
	_check_hero_line()
	_check_parts_early()
	_check_shard_unlocks()

# SHARD UNLOCKS (HERO-PROGRESSION-PLAN.md section 7, build step 4): the price by rarity, shards of a hero you lack
# wait for him and complete him (gain_shards), the old save step (version 5), the roster's shard bar
func _check_shard_unlocks() -> void:
	_expect(Heroes.unlock_shards("rook") == 40 and Heroes.unlock_shards("tundra") == 50 and Heroes.unlock_shards("frost") == 75 and Heroes.unlock_shards("nyx") == 100 and Heroes.unlock_shards("ember") == 160, "unlock shards: Common 40, Uncommon 50, Rare 75, Epic 100, Legendary 160")
	var s := {"stage_unlocked": 30, "coins": 0}
	var h := Heroes.read(s)
	_expect(not Heroes.gain_shards(s, h, "hollow", 60) and not h.owned.has("hollow") and Heroes.shards(h, "hollow") == 60 and is_equal_approx(Heroes.unlock_fill(h, "hollow"), 0.6), "60 Hollow shards wait for him (bar at 60%)")
	_expect(Heroes.gain_shards(s, h, "hollow", 45) and h.owned.has("hollow") and Heroes.shards(h, "hollow") == 5 and Heroes.selected(h) == Heroes.DEFAULT, "45 more complete Hollow: he joins, 5 spare shards go to his stars, Rook stays on duty")
	_expect(not Heroes.gain_shards(s, h, "hollow", 10) and Heroes.shards(h, "hollow") == 15, "an owned hero's shards just add up")
	var g := {"stage_unlocked": 5}
	var gh := Heroes.read(g)
	_expect(not Heroes.gain_shards(g, gh, "sparks", 99) and not gh.owned.has("sparks"), "Sparks never joins by shards before the first boss: he stays its gift")
	# the old save (version 4 -> 5): owned heroes stay, stray shards of heroes you lack go, a 30-day track under way keeps its hero
	var old := {"version": 4, "coins": 10, "hero": {"selected": "frost", "owned": ["rook", "frost"], "levels": {"frost": 12}, "tiers": {"frost": 2}, "shards": {"frost": 7, "nyx": 30, "rook": 3}}, "month": {"n": 20, "owed": [7]}}
	var d: Dictionary = SaveIO._migrate(old.duplicate(true))
	var dh := Heroes.read(d)
	_expect(int(d.version) == SaveIO.VERSION and dh.owned.has("frost") and Heroes.tier(dh, "frost") == Heroes.tier(Heroes.read(old), "frost") and Heroes.shards(dh, "frost") == 7 and Heroes.shards(dh, "rook") == 3 and Heroes.shards(dh, "nyx") == 0, "old save: Frost kept with his star and shards; Nyx's stray shards start at 0")
	_expect(int(Monthly.state(d).keep) == 1 and Monthly.state(d).owed == [7] and int(Monthly.state(d).n) == 20, "old save: the 30-day track under way keeps its whole hero")
	var again: Dictionary = SaveIO._migrate(d.duplicate(true))
	_expect(again == d, "the version 5 step runs once")
	var nomonth: Dictionary = SaveIO._migrate({"version": 4, "coins": 1})
	_expect(not nomonth.has("month") and not nomonth.has("hero"), "an old save with no track and no heroes is left alone")

# PARTS START EARLY (HERO-PROGRESSION-PLAN.md section 5, build step 3): weapon, drone and building levels ask for
# their own line from Lv.5 (buildings: Alloy from Lv.4); no Alloy, Cells or Cores in weapon or drone prices; the
# Forge's tier-1 recipes have daily limits; the Hero Shards recipe is gone; old saves get the welcome stock
func _check_parts_early() -> void:
	var wt := {}
	for l in range(1, GearData.MAX_LEVEL):
		var wn := Materials.weapon_need(l, "ion")
		_expect(l >= 5 or wn.is_empty(), "weapon Lv.%d: coins only" % l)
		_expect(not wn.has("alloy") and not wn.has("cell") and not wn.has("core"), "weapon Lv.%d: no Alloy, Cells or Cores (%s)" % [l, str(wn)])
		for k in wn:
			wt[k] = int(wt.get(k, 0)) + int(wn[k])
		if l == 17:
			_expect(int(wt.get("barrel", 0)) == 23 and int(wt.get("lens", 0)) == 3, "weapon to Lv.18: 23 Barrels, 3 Lenses (%s)" % str(wt))
	_expect(int(wt.barrel) == 27 and int(wt.lens) == 25 and int(wt.coil) == 5 and int(wt.ess_ion) == 5, "weapon to Lv.30: 27 Barrels, 25 Lenses, 5 Coils (%s)" % str(wt))
	var dt := {}
	for l in range(1, DroneData.MAX_LEVEL):
		var dn := Materials.drone_need(l)
		_expect((l >= 5 or dn.is_empty()) and not dn.has("alloy") and not dn.has("cell") and not dn.has("core"), "drone Lv.%d: its own line only, from Lv.5 (%s)" % [l, str(dn)])
		for k in dn:
			dt[k] = int(dt.get(k, 0)) + int(dn[k])
	_expect(dt == {"rotor": 17, "gyro": 15, "flightcore": 5}, "drone, all levels: 17 Rotors, 15 Gyros, 5 Flight Cores (%s)" % str(dt))
	var bt := {}
	for l in range(1, Base.MAX_LEVEL):
		var bn := Base.level_parts(l)
		_expect(l >= 4 or bn.is_empty(), "building Lv.%d: coins only" % l)
		for k in bn:
			bt[k] = int(bt.get(k, 0)) + int(bn[k])
	_expect(bt == {"alloy": 410, "cell": 26, "core": 3}, "a building to Lv.10: 410 Alloy, 26 Cells, 3 Cores (%s)" % str(bt))
	var b4 := Base.level_parts(4)
	b4["alloy"] = 999
	_expect(int(Base.level_parts(4).alloy) == 10, "the building price table cannot be changed by a caller")
	# the page code asks for the line alone (no Parts.need on top of a weapon or drone price)
	for f in ["res://gear.gd", "res://drone_tab.gd", "res://forge.gd"]:
		_expect(not FileAccess.get_file_as_string(f).contains("Parts.need("), "%s: no Parts.need in a weapon or drone price" % f)
	# the Forge: tier-1 recipes from 10 Alloy + 200 coins, 10 a day (5 for the Suit Patch); upper tiers unlimited
	for pair in [["barrel", 10], ["rotor", 10], ["suitpatch", 5]]:
		var r := Materials.recipe(String(pair[0]))
		_expect(Dictionary(r.needs) == {"alloy": 10} and int(r.coins) == 200 and int(r.get("daily", 0)) == int(pair[1]), "Forge: %s from 10 Alloy + 200 coins, %d a day" % [String(pair[0]), int(pair[1])])
	for id in ["lens", "coil", "gyro", "flightcore", "servojoint", "herocore", "key_e", "essence"]:
		_expect(not Materials.recipe(id).has("daily"), "Forge: %s has no daily limit" % id)
	_expect(Materials.recipe(Materials.SHARDS).is_empty(), "Forge: the Hero Shards recipe is gone")
	# Today's Mission: one part line a weekday (Mon weapon, Tue drone, Wed base, Thu hero), Alloy the other days
	var ms := {"stage_unlocked": 30}
	_expect(Promotion.daily_reward(ms, 4).has("barrel") and Promotion.daily_reward(ms, 5).has("rotor") and int(Promotion.daily_reward(ms, 6).get("alloy", 0)) > int(Promotion.daily_reward(ms, 1).get("alloy", 0)) and Promotion.daily_reward(ms, 0).has("suitpatch") and Promotion.daily_reward(ms, 3).has("alloy") and not Promotion.daily_reward(ms, 3).has("barrel"), "Today's Mission: a part line a weekday")
	_expect(Sources.list("barrel").any(func(l) -> bool: return String(l.text).contains("Mondays")), "where to find a Scrap Barrel names Mondays")
	var s := {"coins": 100000, "parts": {"alloy": 1000}}
	var rp := Materials.recipe("suitpatch")
	_expect(Materials.craft_max(s, rp) == 5 and Materials.craft_many(s, rp, "ion", 6) != "" and int(Materials.read(s).suitpatch) == 0, "Forge: 6 Suit Patches at once is refused (5 a day), nothing paid")
	_expect(Materials.craft_many(s, rp, "ion", 5) == "" and int(Materials.read(s).suitpatch) == 5 and int(Parts.read(s).alloy) == 950, "Forge: 5 Suit Patches made")
	_expect(Materials.daily_left(s, rp) == 0 and not Materials.can_craft(s, rp) and Materials.craft(s, rp) == "Back tomorrow" and Materials.craft_max(s, rp) == 0, "Forge: the sixth waits for tomorrow")
	_expect(Materials.daily_left(s, Materials.recipe("barrel")) == 10 and Materials.craft(s, Materials.recipe("barrel")) == "", "Forge: each line has its own limit")
	s.forge_daily["day"] = Progress.today() - 1
	_expect(Materials.daily_left(s, rp) == 5, "Forge: a new day, a new limit")
	# OLD SAVES (plan section 12): the tier-1 parts of the next 5 levels of the highest weapon, the drone and the highest building
	var old := {"version": 3, "hp_convert": 1, "hp_stock": 1, "drone": {"level": 6}, "base": {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 5, "armory": 3}},
		"arsenal": {"rook": {"levels": {Arsenal.first("rook"): 7}}}}
	var d: Dictionary = SaveIO._migrate(old.duplicate(true))
	var want_b := 0
	for l in range(7, 12):
		want_b += int(Materials.weapon_need(l, "ion").get("barrel", 0))
	var want_r := 0
	for l in range(6, 11):
		want_r += int(Materials.drone_need(l).get("rotor", 0))
	var want_a := 0
	for l in range(5, 10):
		want_a += int(Base.level_parts(l).get("alloy", 0))
	var dp := Parts.read(d)
	_expect(int(d.get("hp_stock2", 0)) == 1 and int(dp.barrel) == want_b and int(dp.rotor) == want_r and int(dp.alloy) == want_a, "old save: welcome stock %d Barrels, %d Rotors, %d Alloy (%s)" % [want_b, want_r, want_a, str(dp)])
	_expect(Materials.welcome_lines(d.duplicate(true)).is_empty() and int(SaveIO._migrate(d.duplicate(true)).get("version", 0)) == SaveIO.VERSION, "old save: the stock is given once")
	_expect(not SaveIO._migrate({"version": 3, "drone": {"level": 6}}).has("hp_stock2"), "a save without the step-1 mark gets no stock")

# THE HERO PART LINE (HERO-PROGRESSION-PLAN.md section 5, build step 2): Suit Patch, Servo Joint, Hero Core
func _check_hero_line() -> void:
	_expect(Array(Materials.LINES.hero) == ["suitpatch", "servojoint", "herocore"] and Materials.name_of("suitpatch") == "Suit Patch" and Materials.name_of("servojoint") == "Servo Joint" and Materials.name_of("herocore") == "Hero Core", "hero line: three named parts")
	for k in Materials.LINES.hero:
		_expect(Materials.ORDER.has(k) and Materials.icon(String(k)) != null and Rewards.KIND_RARITY.has(k), "hero line: %s is a material with a picture and a reward rarity" % String(k))
	# the level prices: coins only to Lv.5, then the plan's bands and totals
	var tot := {}
	for l in range(1, 100):
		var pn := Heroes.level_parts(l)
		_expect(l >= 5 or pn.is_empty(), "hero Lv.%d: coins only" % l)
		for k in pn:
			tot[k] = int(tot.get(k, 0)) + int(pn[k])
		if l == 39:
			_expect(int(tot.get("suitpatch", 0)) == 45 and int(tot.get("servojoint", 0)) == 25 and not tot.has("herocore"), "to Lv.40: 45 Patches, 25 Servos (%s)" % str(tot))
	_expect(int(tot.suitpatch) == 45 and int(tot.servojoint) == 95 and int(tot.herocore) == 125, "to Lv.100: 45 Patches, 95 Servos, 125 Cores (%s)" % str(tot))
	_expect(Heroes.level_parts(5) == {"suitpatch": 1} and Heroes.level_parts(25) == {"suitpatch": 2, "servojoint": 1} and Heroes.level_parts(45) == {"servojoint": 3, "herocore": 1}, "hero level bands")
	# a level from Lv.5 takes a Suit Patch; short of it, it is refused and says so
	var s := {"coins": 100000, "pilot_xp": 0, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 5}, "tiers": {}}}
	var h := Heroes.read(s)
	_expect(not Heroes.level_up(s, h, "rook") and Heroes.level(h, "rook") == 5 and int(s.coins) == 100000 and Heroes.why_not_level(s, h, "rook").begins_with("Short of"), "Lv.5 without a Suit Patch: refused, nothing paid (%s)" % Heroes.why_not_level(s, h, "rook"))
	Materials.add(s, "suitpatch", 3)
	_expect(Heroes.level_up(s, h, "rook") and Heroes.level(h, "rook") == 6 and int(Materials.read(s).suitpatch) == 2 and int(s.coins) == 100000 - Heroes.level_cost(5), "Lv.5 -> 6: one Suit Patch + its coins")
	_expect(Heroes.why_not_level({"coins": 0}, h, "rook") == "Not enough coins", "short of coins: says coins first")
	# the star prices: Hero Cores where Prime Coils were (heroes only)
	_expect(Gates.need("hero", 6, "ion").mats.get("herocore", 0) == 2 and not Gates.need("hero", 6, "ion").mats.has("coil") and Gates.need("turret", 6, "ion").mats.has("coil"), "hero stars ask Hero Cores, not Prime Coils")
	# where they drop: from stage 3, a sure Patch and a Servo on a boss stage, Elite twice
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var early := 0
	var mid := 0
	for i in 200:
		early += int(Materials.stage_drop(2, false, rng, false).get("suitpatch", 0))
		mid += int(Materials.stage_drop(7, false, rng).get("suitpatch", 0))
	_expect(early == 0 and mid > 40 and mid < 140, "Suit Patches from stage 3, about every other win (%d / %d in 200)" % [early, mid])
	var bs := Materials.stage_drop(15, false, rng, false)
	var be := Materials.stage_drop(15, true, rng, false)
	_expect(int(bs.get("suitpatch", 0)) == 1 and int(bs.get("servojoint", 0)) == 1 and int(be.get("suitpatch", 0)) == 2 and int(be.get("servojoint", 0)) == 2, "boss stage: a Patch and a Servo, Elite twice")
	_expect(int(Runs.prize(1).get("suitpatch", 0)) > 0 and int(Runs.prize(6).get("herocore", 0)) > 0 and int(Runs.PRIZE_LATE.get("herocore", 0)) > 0, "Expedition prizes pay the hero line")
	_expect(int(BossRush.mile_reward(BossRush.MILE).get("herocore", 0)) == 1, "Boss Rush milestones pay a Hero Core")
	_expect(float(Patrol.per_wave(2).get("suitpatch", 0.0)) == 0.0 and float(Patrol.per_wave(3).get("suitpatch", 0.0)) > 0.0, "Patrol trickles Suit Patches from stage 3")
	var dsv := {"stage_unlocked": 30}
	_expect(Promotion.hero_day(Promotion.HERO_WEEKDAY) and int(Promotion.daily_reward(dsv, Promotion.HERO_WEEKDAY).get("suitpatch", 0)) > 0 and not Promotion.daily_reward(dsv, Promotion.HERO_WEEKDAY + 1).has("suitpatch") and Promotion.daily_reward(dsv, Promotion.HERO_WEEKDAY + 1).has("alloy"), "Today's Mission: the hero line on Thursdays, Alloy the other days")
	var sv := Materials.recipe("servojoint")
	var hc := Materials.recipe("herocore")
	_expect(Dictionary(sv.needs) == {"suitpatch": 3} and Dictionary(hc.needs) == {"servojoint": 3, "core": 1} and not sv.has("daily") and not hc.has("daily"), "Forge: Servo from 3 Patches, Core from 3 Servos + a Void Core, no daily limit")
	# OLD SAVES (plan section 12): Prime Coils -> as many Hero Cores (the Coils stay), the highest hero's next 10 levels in parts
	var old := {"version": 1, "coins": 5, "materials": {"coil": 3}, "hero": {"selected": "rook", "owned": ["rook", "frost"], "levels": {"rook": 33, "frost": 12}, "tiers": {"rook": 4}}}
	var d: Dictionary = SaveIO._migrate(old.duplicate(true))
	var m := Materials.read(d)
	_expect(int(d.get("hp_stock", 0)) == 1 and int(m.coil) == 3 and int(m.herocore) == 3 and int(m.servojoint) == 23 and int(m.suitpatch) == 0, "old save: 3 Coils kept + 3 Hero Cores, Rook's Lv.33-42 in parts: 23 Servos (%s)" % str(m))
	var d2: Dictionary = SaveIO._migrate(d.duplicate(true))
	var d3 := d.duplicate(true)
	_expect(JSON.stringify(Materials.read(d2)) == JSON.stringify(m) and Heroes.welcome_parts(d3).is_empty(), "the welcome stock is given once")
	var v2 := {"version": 2, "materials": {"coil": 2}, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 8}}}
	_expect(int(Materials.read(SaveIO._migrate(v2.duplicate(true))).herocore) == 0, "a version 2 save without the step-1 mark gets no stock")


# the next goal on Home, the daily stage twists, hero abilities (2026-11-10)
func _check_goals() -> void:
	_expect(Goals.next({"stage_unlocked": 1}).text == "Win your first fight" and Goals.stage_goal(3).text == "Clear stage 3: the AUTO pilot", "stage goals: AUTO at 3 (the ability works from stage 1 since 2026-12-02) (%s)" % Goals.stage_goal(3).text)
	_expect(String(Goals.stage_goal(4).text) == "Clear stage 5: The Base", "stage 5 opens the Base (%s)" % Goals.stage_goal(4).text)
	_expect(String(Goals.stage_goal(9).text).contains(String(StageData.AREAS[1].name)) or String(Goals.stage_goal(9).text).contains("Trials"), "stage 9 opens Trials (since 2026-12-02), stage 10 the next planet (%s)" % Goals.stage_goal(9).text)
	var far := {"coins": 0, "stage_unlocked": 4, "pilot_xp": 0, "store_free": {"chest_u": 9999999999, "chest_e": 9999999999, "pack_daily": 9999999999, "pack_weekly": 9999999999, "pack_monthly": 9999999999}}
	_expect(String(Goals.next(far).text).begins_with("Clear stage 5"), "nothing to do now: the next stage unlock (%s)" % Goals.next(far).text)
	far["coins"] = 500
	_expect(Goals.next(far).text == "Level up Rook" and Goals.next(far).go[0] == "NavGear", "coins for a level: Level up Rook")
	far.erase("store_free")
	_expect(Goals.next(far).text == "A free supply pod is waiting", "a free chest comes before a level")
	# the first boss gives the second hero: the stages before it say so, and after it the line says where he is strong
	var nofree := {"chest_u": 9999999999, "chest_e": 9999999999, "pack_daily": 9999999999, "pack_weekly": 9999999999, "pack_monthly": 9999999999}
	var pre := {"coins": 0, "stage_unlocked": 9, "pilot_xp": 0, "store_free": nofree}
	var pre_t := String(Goals.next(pre).text)
	_expect(pre_t == "Beat the Hive Mother: a new hero joins you" or not pre_t.begins_with("Clear stage"), "before the first boss the stage goal names the hero it gives (%s)" % pre_t)
	var post := {"coins": 0, "stage_unlocked": 11, "pilot_xp": 0, "store_free": nofree, "campaign": {"seen_upto": 11}, "boss_gift": 2, "hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 20, "sparks": 10}, "tiers": {"rook": 1}}}
	_expect(Goals.next(post).text == "Sparks is strong on Scrap Belt: fly him", "planet 2 with the gift hero at Lv.10: fly him (%s)" % Goals.next(post).text)
	post.hero.levels["sparks"] = 1
	post["coins"] = 200
	_expect(Goals.next(post).text == "Sparks is strong on Scrap Belt: level him up", "the gift hero behind and coins in hand: level him up (%s)" % Goals.next(post).text)
	_expect(not Goals.next(post).has("hero"), "round2 refix: 'level him up' must not open on (and so put on duty) the weaker hero")
	post.hero.levels["sparks"] = 10
	_expect(String(Goals.next(post).get("hero", "")) == "sparks", "round2: 'fly him' opens the Heroes page on the hero it names")
	# twists: none on planet 1 or on boss stages, a good + bad pair elsewhere, the same all day, different stages differ somewhere
	_expect(Promotion.stage_twist(5, 100).is_empty() and Promotion.stage_twist(20, 100).is_empty(), "no twist before stage 11 or on a boss stage")
	var tw := Promotion.stage_twist(12, 100)
	_expect(tw.size() == 2 and bool(Promotion.MODS[tw[0]].good) and not bool(Promotion.MODS[tw[1]].good) and tw == Promotion.stage_twist(12, 100), "a twist is one advantage + one disadvantage, fixed for the day")
	var seen := {}
	for d in 30:
		seen[str(Promotion.stage_twist(12, 100 + d))] = true
	_expect(seen.size() >= 6, "the pair changes from day to day (%d different in 30 days)" % seen.size())
	for id in Heroes.ORDER:
		_expect(Heroes.ABILITIES.has(id) and String(Heroes.ABILITIES[id].name) != "", "hero %s has an ability" % id)
	_expect(is_equal_approx(Heroes.ability_cd(1), 40.0) and is_equal_approx(Heroes.ability_cd(5), 32.0) and is_equal_approx(Heroes.ability_cd(10), 22.0), "the ability cooldown: 40 s, 2 s less a step")

# the Daily Challenge (2026-11-10): three twists that change with the date, one reward a day
func _check_daily() -> void:
	var s := {"stage_unlocked": 5, "coins": 0}
	_expect(not Promotion.daily_open(s), "the Daily Challenge is closed until stage 5 is cleared")
	s["stage_unlocked"] = 13
	_expect(Promotion.daily_open(s) and Promotion.daily_stage(s) == 12, "it is fought on your best cleared stage")
	s["stage_unlocked"] = 11
	_expect(Promotion.daily_stage(s) == 9, "never on a boss stage (10 cleared -> stage 9)")
	# TODAY'S MISSION (2026-11-30): a named scenario a day, three steps, a streak
	_expect(Promotion.SCENARIOS.size() >= 14, "fourteen scenarios or more (%d)" % Promotion.SCENARIOS.size())
	var ids := {}
	for sc in Promotion.SCENARIOS:
		ids[String(sc.id)] = true
		var good := 0
		var bad := 0
		for m in sc.mods:
			_expect(Promotion.MODS.has(m), "scenario %s: twist %s is in MODS" % [sc.id, m])
			if Promotion.MODS.has(m):
				_expect(Promotion.mod_icon(m) != null, "twist %s has a picture" % m)
				if bool(Promotion.MODS[m].good): good += 1
				else: bad += 1
		_expect(good >= 1 and bad >= 1 and sc.mods.size() <= 3, "scenario %s: something for you, something against you, three twists at most" % sc.id)
		_expect(String(sc.name) != "" and String(sc.text).length() <= 60 and UIKit.ic(String(sc.icon)) != null, "scenario %s: a name, a short line, a picture" % sc.id)
	_expect(ids.size() == Promotion.SCENARIOS.size(), "every scenario has its own id")
	var seen14 := {}
	for d in Promotion.SCENARIOS.size():
		seen14[String(Promotion.daily_scenario(20000 + d).id)] = true
	_expect(seen14.size() == Promotion.SCENARIOS.size(), "the days walk the whole list before a scenario repeats (%d in %d days)" % [seen14.size(), Promotion.SCENARIOS.size()])
	_expect(is_equal_approx(Promotion.fx(["rapid", "rapid2"], "fire_rate"), 1.875) and is_equal_approx(Promotion.fx(["swift_bugs"], "bug_hp"), 1.0) and is_equal_approx(Promotion.fx_add(["sharpshooter", "deadeye"], "crit"), 0.6), "a twist s numbers: multipliers multiply, crit adds, nothing = no change")
	Promotion.daily_force = "rush_hour"
	var rw := Promotion.daily_waves(12)
	var plain: Array = StageData.waves(12)
	var n_r := 0
	var n_p := 0
	for w in rw:
		for sp in w: n_r += int(sp[1])
	for w in plain:
		for sp in w: n_p += int(sp[1])
	_expect(rw.size() == (plain.size() + 1) / 2 and n_r == n_p, "Rush Hour: the same bugs in half as many waves (%d waves of %d, %d bugs of %d)" % [rw.size(), plain.size(), n_r, n_p])
	Promotion.daily_force = "heavy_hitters"
	n_r = 0
	n_p = 0   # (stage 15, where one family has every role: on stage 12 the Rivet Gun now shares the shooter's place with the Spitter (ENEMY STYLES), and each share rounds up)
	for w in Promotion.daily_waves(15):
		for sp in w: n_r += int(sp[1])
	for w in StageData.waves(15):
		for sp in w: n_p += int(sp[1])
	_expect(n_r < n_p * 0.75, "Heavy Hitters: fewer bugs (%d of %d)" % [n_r, n_p])
	Promotion.daily_force = ""
	_expect(Promotion.daily_steps(false, 1.0, 0.0) == 0 and Promotion.daily_steps(true, 0.3, 0.0) == 1 and Promotion.daily_steps(true, 0.6, 5.0) == 2 and Promotion.daily_steps(true, 1.0, 0.0) == 3, "the three steps: win, half the hull, untouched")
	var day0 := 20000
	s = {"stage_unlocked": 11, "coins": 0, "crystals": 0}
	var r1 := Promotion.daily_finish(s, true, 0.2, 9.0, day0)
	_expect(int(r1.steps) == 1 and int(r1.streak) == 1 and bool(r1.streak_up) and int(r1.reward.crystals) == int(Promotion.DAILY_CRYSTALS[0]) + 1 and int(r1.reward.coins) == 200 + 30 * 9 and not r1.reward.has("key_u"), "day 1, a scraped win: step 1 (coins by stage, 6 crystals + 1 for the streak)")
	var r2 := Promotion.daily_finish(s, true, 1.0, 0.0, day0)
	_expect(int(r2.new) == 2 and int(r2.reward.get("alloy", 0)) >= 1 and not r2.reward.has("key_u") and int(r2.reward.crystals) == int(Promotion.DAILY_CRYSTALS[1]) and not bool(r2.streak_up) and int(r2.streak) == 1, "the same day, a clean win: steps 2 and 3 only, the streak stays")
	var r3 := Promotion.daily_finish(s, true, 1.0, 0.0, day0)
	_expect(int(r3.new) == 0 and r3.reward.is_empty(), "a third win the same day pays nothing")
	_expect(int(s.crystals) == int(Promotion.DAILY_CRYSTALS[0]) + int(Promotion.DAILY_CRYSTALS[1]) + 1 and Promotion.daily_steps_taken(s, day0) == 3 and Promotion.daily_steps_taken(s, day0 + 1) == 0, "all three steps: 10 crystals + the streak s one; tomorrow starts at nothing")
	for k in 8:
		Promotion.daily_finish(s, true, 0.2, 9.0, day0 + 1 + k)
	_expect(Promotion.daily_streak(s, day0 + 8) == Promotion.STREAK_MAX, "the streak stops at %d days" % Promotion.STREAK_MAX)
	_expect(Promotion.daily_streak(s, day0 + 10) == Promotion.STREAK_MAX - 1 and Promotion.daily_streak(s, day0 + 12) == Promotion.STREAK_MAX - 3, "a missed day takes one day off the streak, not all of it")
	var r4 := Promotion.daily_finish(s, true, 0.2, 9.0, day0 + 10)
	_expect(int(r4.streak) == Promotion.STREAK_MAX and int(r4.reward.crystals) == int(Promotion.DAILY_CRYSTALS[0]) + Promotion.STREAK_MAX, "back after one missed day: the streak is whole again with that win")
	var r5 := Promotion.daily_finish(s, false, 1.0, 0.0, day0 + 11)
	_expect(int(r5.steps) == 0 and int(s.mission.last) == day0 + 10, "a lost mission pays nothing and is not a day won")
	s = {"stage_unlocked": 11, "coins": 0}
	_expect(not Promotion.daily_done(s) and Promotion.daily_won(s) and Promotion.daily_done(s) and not Promotion.daily_won(s), "the day is marked once")
	_expect(not Promotion.daily_reward(s).has("key_u") and int(Promotion.daily_reward(s).crystals) == int(Promotion.DAILY_CRYSTALS[0]) + int(Promotion.DAILY_CRYSTALS[1]) and int(Promotion.daily_reward(s).coins) == 300 + 45 * 9, "all three steps together: coins by stage, 10 crystals, an Uncommon key")

# the collection book (Codex, 2026-11-10): four categories, a crystal reward per quarter filled
func _check_codex() -> void:
	var s := {"crystals": 0, "stage_unlocked": 1}
	for cat in Codex.CATS:
		var es := Codex.entries(s, String(cat))
		_expect(es.size() >= 5, "the %s page has entries (%d)" % [cat, es.size()])
		for e in es:
			_expect(e.tex != null and String(e.name) != "", "%s / %s has a picture and a name" % [cat, e.id])
	var all_h := Heroes.pool().size()   # (twelve until 2026-12-05; every released hero counts: 18 with the six of wave 1)
	_expect(Codex.count(s, "heroes")[0] == 1 and Codex.count(s, "heroes")[1] == all_h, "a fresh save owns one hero of all %d" % all_h)
	_expect(not Codex.claimable(s), "a fresh save has no collection reward waiting")
	var q1 := ceili(all_h * 0.25)
	s["hero"] = {"selected": "rook", "owned": Heroes.pool().slice(0, q1), "levels": {}, "def": {}, "tiers": {}, "shards": {}}
	_expect(Codex.reached(s, "heroes") == 1 and Codex.claimable(s, "heroes") and Codex.next_goal(s, "heroes").need == q1, "%d heroes of %d: the first quarter is reached" % [q1, all_h])
	_expect(Codex.claim(s, "heroes") == 10 and int(s.crystals) == 10 and not Codex.claimable(s, "heroes") and Codex.claim(s, "heroes") == 0, "the reward pays 10 crystals, once")
	_expect(Codex.next_goal(s, "heroes").need == ceili(all_h * 0.5) and Codex.next_goal(s, "heroes").crystals == 15, "next: half the heroes for 15 crystals")
	# a save that took all four hero rewards with 12 of 12 keeps them when new heroes arrive (nothing is taken back)
	var old := {"crystals": 0, "codex_claimed": {"heroes": 4}, "hero": {"selected": "rook", "owned": Heroes.ORDER.duplicate(), "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	_expect(Codex.claimed(old, "heroes") == 4 and not Codex.claimable(old, "heroes") and Codex.claim(old, "heroes") == 0 and int(old.crystals) == 0 and int(Codex.next_goal(old, "heroes").need) == 0, "collection book: rewards taken with 12 of 12 stay taken after a release")
	_expect(Codex.note_card(s, "heavy_bolts") and not Codex.note_card(s, "heavy_bolts") and not Codex.note_card(s, "no_such_card") and Codex.count(s, "cards")[0] == 1, "a card goes into the book the first time it is picked")
	s["seen_enemies"] = ["scout", "drifter", "spitter", "runner"]
	_expect(Codex.count(s, "enemies")[0] == 3, "enemies met count; the runner tip is not an entry")
	_expect(Progress.attention(s).quests_tabs.size() == 5 and Progress.attention(s).quests_tabs[4] == Codex.claimable(s), "the Collection tab carries its own red dot")
	_check_quests_page()

# the Quests page (rebuilt 2026-11-30): every task has a picture and a short name, time tasks count
# minutes, every book entry has a line to say
func _check_quests_page() -> void:
	var q: GDScript = load("res://quests.gd")
	for m in Progress.DAILY_POOL + Progress.CAREER:
		_expect(q.stat_pic(String(m.stat), float(m.goal)) != null, "quest %s has a picture" % String(m.id))
		var words := String(q.short_title(m)).split(" ", false).size()
		_expect(words >= 1 and words <= 4, "quest %s has a short name (%s)" % [String(m.id), String(q.short_title(m))])
	for m in Progress.REPEAT:
		_expect(q.stat_pic(String(m.stat)) != null, "repeat quest %s has a picture" % String(m.id))
	for t in Progress.TROPHIES:
		_expect(q.stat_pic(String(t.stat)) != null, "trophy %s has a picture" % String(t.id))
	_expect(String(q.count_text("seconds", 300.0, 600.0)) == "5 / 10 min", "a time task counts minutes")
	_expect(String(q.count_text("kills", 9000.0, 5000.0)) == "5,000 / 5,000", "a count never runs past its goal")
	_expect(String(q.reset_text()).begins_with("New tasks in "), "the daily reset clock reads")
	_expect(int(q.trophy_owed({"claimed": 0, "reached": 2})) == int(Progress.TROPHY_REWARD[0].crystals) + int(Progress.TROPHY_REWARD[1].crystals), "two trophy tiers owe their two prizes")
	for cat in Codex.CATS:
		for e in Codex.entries({}, String(cat)):
			_expect(String(q.entry_line(String(cat), String(e.id), true)) != "", "the book has a line for %s" % String(e.id))
			_expect(String(q.entry_line(String(cat), String(e.id), false)) != "", "the book says where to find %s" % String(e.id))

# the wingmate (2026-11-10): a second owned hero lends half his passive
func _check_wing() -> void:
	Heroes.WINGMATE = true   # the wingmate is switched off in the game (Heroes.WINGMATE); its rules are still checked here
	var s := {"pilot_xp": 0, "hero": {"selected": "rook", "owned": ["rook", "nyx", "hollow"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	var h := Heroes.read(s)
	_expect(Heroes.wing(h) == "" and Heroes.wing_choices(h) == ["hollow", "nyx"], "no wingmate at first; the owned heroes not on duty can ride along (%s)" % str(Heroes.wing_choices(h)))
	var base_crit := float(Heroes.stats(s).crit_rate)
	h["wing"] = Heroes.wing_next(h)
	_expect(Heroes.wing(h) == "hollow", "tap: the first choice")
	h["wing"] = Heroes.wing_next(h)
	s["hero"] = Heroes.write(h)
	var st := Heroes.stats(s)
	_expect(String(st.wing) == "nyx" and is_equal_approx(float(st.crit_rate) - base_crit, 0.05 * Heroes.passive_mult(4) * 0.5), "Nyx as wingmate: half her crit passive (+%.3f)" % (float(st.crit_rate) - base_crit))
	_expect(is_equal_approx(float(st.gem_xp), 1.15), "Rook keeps his own passive whole")
	h = Heroes.read(s)
	h["wing"] = Heroes.wing_next(h)
	_expect(Heroes.wing(h) == "", "tap again after the last one: nobody")
	h["wing"] = "hollow"
	s["hero"] = Heroes.write(h)
	_expect(int(Heroes.stats(s).pierce_every) == Heroes.pierce_every(3) * 2, "Hollow as wingmate: his piercing bolt half as often")
	h.selected = "hollow"
	_expect(Heroes.wing(h) == "", "the hero on duty cannot be his own wingmate")
	h["wing"] = "ember"
	_expect(Heroes.wing(h) == "", "a hero you do not own cannot ride along")
	Heroes.WINGMATE = false
	_expect(Heroes.wing({"selected": "rook", "owned": ["rook", "nyx"], "wing": "nyx"}) == "" and Heroes.wing_choices({"selected": "rook", "owned": ["rook", "nyx"]}).is_empty(), "switched off: nobody rides along and the page offers nobody")

# the weekly event (Events, 2026-11-10): a theme a week, points, a track of ten rewards
func _check_events() -> void:
	var s := {"stage_unlocked": Events.EVENT_FROM, "coins": 0, "crystals": 0}
	_expect(not Events.open(s), "the weekly event is closed until stage %d is cleared" % Events.EVENT_FROM)
	s["stage_unlocked"] = Events.EVENT_FROM + 3   # (the event opens after stage 30 since 2026-12-07)
	_expect(Events.open(s) and Events.stage(s) == Events.EVENT_FROM + 2, "it is fought on your best cleared stage")
	for th in Events.THEMES:
		_expect(Array(th.mods).size() == 2 and bool(Promotion.MODS[th.mods[0]].good) and not bool(Promotion.MODS[th.mods[1]].good) and UIKit.ic(String(th.icon)) != null, "theme %s: one advantage, one disadvantage, a picture" % th.id)
	_expect(Events.theme(0).id != Events.theme(1).id and Events.theme(0).id == Events.theme(Events.THEMES.size()).id, "the theme changes every week and comes round again")
	_expect(Events.points_for(true, 1.0, 0.0) == 30 and Events.points_for(true, 0.2, 12.0) == 20 and Events.points_for(false, 0.0, 50.0) == 5, "points: 30 for a clean win, 20 for a rough one, 5 for a loss")
	_expect(int(Events.state(s).points) == 0 and not Events.claimable(s), "a fresh week: no points, nothing to take")
	Events.add_points(s, 45)
	_expect(Events.reached(s) == 2 and Events.claimable(s), "45 points reach the first two rewards")
	_expect(int(Events.next_step(s).points) == 20, "the next reward to take is the first one")
	_expect(Events.tokens(s) == 45, "a point is a token for the Event store")
	for th in Events.THEMES:   # a loadout week has its own bug toughness, an ordinary week none
		_expect((Events.anomaly_hp(th) > 1.0) == th.has("loadout") and Events.anomaly_hp(th, 60) <= 7.0 and Events.anomaly_hp(th, 60) >= Events.anomaly_hp(th, 10), "theme %s: tougher bugs in a loadout week only, more so late (x%.2f at 14, x%.2f at 60)" % [th.id, Events.anomaly_hp(th), Events.anomaly_hp(th, 60)])
	var r1 := Events.claim_next(s)
	var r2 := Events.claim_next(s)
	_expect(int(r1.get("coins", 0)) == 500 and int(s.coins) == 500 and int(r2.get("key_u", 0)) == 1 and int(Materials.read(s).key_u) == 1 and Events.claim_next(s).is_empty(), "the rewards are taken in order, once each")
	s["event"]["week"] = Events.week() - 1
	_expect(int(Events.state(s).points) == 0 and int(Events.state(s).claimed) == 0, "a new week starts the track again")
	var last := 0
	for t in Events.TRACK:
		_expect(int(t.points) > last, "the track rises (%d)" % int(t.points))
		last = int(t.points)

# the ANOMALY weeks (Events.loadout / kit_save): a theme that hands everyone the same kit
func _check_event_loadout() -> void:
	var n := 0
	for th in Events.THEMES:
		if not th.has("loadout"):
			_expect(not Events.has_loadout(th) and Events.loadout(20, th).is_empty(), "theme %s: no loadout, the player s own kit" % th.id)
			continue
		n += 1
		var lo: Dictionary = th.loadout
		_expect(Heroes.ROSTER.has(String(lo.hero)) and Arsenal.classes(String(lo.hero)).has(String(lo.weapon_class)), "theme %s: a real hero and weapon class" % th.id)
		var seen := {}
		for id in lo.base:
			_expect(Base.BUILDINGS.has(String(id)) and not seen.has(id), "theme %s: building %s exists, once" % [th.id, id])
			seen[id] = true
		_expect(Array(lo.base).size() == Base.SLOTS, "theme %s: four buildings" % th.id)
		var lo12 := Events.loadout(12, th)
		var lo50 := Events.loadout(50, th)
		_expect(int(lo50.hero_level) > int(lo12.hero_level) and int(lo50.weapon_level) > int(lo12.weapon_level) and int(lo50.base_level) > int(lo12.base_level), "theme %s: the kit grows with the stage" % th.id)
		for k in [Events.loadout(1, th), lo12, lo50, Events.loadout(StageData.MAX_STAGE, th)]:
			_expect(int(k.hero_level) <= Gates.level_cap("hero", int(k.star)) and int(k.weapon_level) <= int(Arsenal.CAPS[clampi(int(k.star), 1, Arsenal.CAPS.size()) - 1]) and int(k.base_level) <= Base.MAX_LEVEL, "theme %s: levels inside what the step allows" % th.id)
		# the copy the fight reads carries the kit; the save it was made from is not touched
		var real := {"stage_unlocked": 13, "coins": 5, "event_theme_test": String(th.id), "talents": 4,
			"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 7}, "tiers": {"rook": 1}, "def": {}, "shards": {}},
			"arsenal": {"rook": {"equipped": "sidearm", "owned": ["sidearm"], "levels": {"sidearm": 4}}},
			"base": {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 2}}}
		var was := JSON.stringify(real)
		var kit := Events.kit_save(real, 12)
		var gs := Heroes.stats(kit)
		_expect(JSON.stringify(real) == was, "theme %s: the real save is untouched by the kit" % th.id)
		_expect(String(gs.hero) == String(lo.hero) and String(GearData.WEAPON_CLASS.get(gs.weapon, "")) == String(lo.weapon_class) and int(gs.get("weapon_level", 0)) == int(lo12.weapon_level), "theme %s: the copy fights as the given hero with the given weapon" % th.id)
		_expect(Base.read(kit).slots == Array(lo.base) and Array(Base.stats(kit).on).size() == Base.SLOTS, "theme %s: the copy fields the four given buildings" % th.id)
		_expect(String(Heroes.stats(real).hero) == "rook", "theme %s: the player s own hero is still his" % th.id)
	_expect(n >= 2, "two anomaly weeks exist")
	var s := {"stage_unlocked": Events.EVENT_FROM + 1, "event_theme_test": "glass_arsenal"}
	_expect(Events.open(s) and String(Events.theme().id) == "glass_arsenal", "the test key forces a week")
	s.erase("event_theme_test")
	_expect(Events.stage(s) == Promotion.daily_stage(s) and String(Events.theme().id) == String(Events.theme(Events.week()).id), "without the key the calendar decides")
	_expect(Events.kit_save(s, 12) == s or Events.has_loadout(), "a plain week reads the save itself")

# the Expedition (Runs, 2026-11-10): a run of stops, what carries, how it ends, what it pays
func _check_runs() -> void:
	# THE LADDER (2026-11-27): named expeditions, one open at a time, several stages each
	var s := {"stage_unlocked": Runs.RUN_FROM, "coins": 0, "crystals": 0}
	_expect(not Runs.open(s) and not Runs.can_start(s), "the Expedition is closed until stage %d is cleared" % Runs.RUN_FROM + "")
	s["stage_unlocked"] = Runs.RUN_FROM + 8
	Runs.NOW = 2000000
	_expect(Runs.open(s) and Runs.can_start(s) and Runs.open_n(s) == 1 and Runs.done(s) == 0, "the ladder starts at expedition 1")
	var seen: Array = []
	for n in range(1, 500):
		var nm := Runs.exp_name(n)
		if nm.split(" ").size() != 2 or seen.slice(maxi(seen.size() - 60, 0)).has(nm):
			_expect(false, "expedition %d: the name '%s' is not two words, or came up within the last 60" % [n, nm])
		seen.append(nm)
	for a in StageData.AREAS:
		_expect(not Runs.NAMES.has(String(a.name)), "no expedition is named after a planet")
	_expect(Runs.stages_of(1) == 3 and Runs.stages_of(3) == 3 and Runs.stages_of(4) == 4 and Runs.stages_of(8) == 4 and Runs.stages_of(9) == 5 and Runs.stages_of(40) == 5, "expeditions 1-3 have 3 stages, 4-8 have 4, 9 and up 5")
	_expect(Runs.span_text(21 * 3600) == "21 h" and Runs.span_text(52 * 3600) == "2 d 4 h" and Runs.span_text(72 * 3600) == "3 d" and Runs.span_text(7 * 86400) == "7 d" and Runs.span_text(1500) == "25 min", "a wait of any length reads well")
	_expect(Runs.ROWS == 4 and Runs.STEPS == 5 and Runs.MIN_FIGHTS == 3, "a board is four rows of stops and a final platform")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var run := Runs.start(s, rng)
	_expect(int(run.exp) == 1 and int(run.stages) == 3 and int(run.stage) == 0 and int(run.start) == 2000000 and not Runs.active(s).is_empty() and not Runs.can_start(s), "START begins an attempt at the open expedition")
	_expect(Runs.nodes(run, 0).has("fight") and Runs.nodes(run, Runs.STEPS - 1) == ["boss"], "a board starts with a fight on offer and ends with the final platform")
	for st in range(0, Runs.STEPS - 1):
		var ks: Array = Runs.nodes(run, st)
		for k in ks:
			_expect(Runs.KINDS.has(k), "stop %d: %s is a known kind" % [st, k])
		_expect(ks.size() >= 1 and ks.size() <= 4 and ks == Runs.nodes(run, st), "stop %d offers up to 4 things, the same every time it is asked (%s)" % [st, str(ks)])
	run["node"] = "fight"
	Runs.fight_done(run, true, 0.6, 0.5, 0.9, {"heavy_bolts": 2})
	_expect(int(run.step) == 1 and is_equal_approx(float(run.hp), 0.6) and int(run.cards.heavy_bolts) == 2 and bool(run.alive), "a won fight carries the hero's health and the cards to the next stop")
	run["node"] = "rest"   # (he has landed on it: a station is taken once, Runs.at_station)
	Runs.take_rest(run)
	_expect(int(run.step) == 2 and is_equal_approx(float(run.hp), 1.0) and is_equal_approx(float(run.shield), 0.8), "a rest mends and moves on")
	var offers := Runs.cache_offers(run)
	_expect(offers.size() == 2 and offers[0] != offers[1] and Runs.CACHE.has(offers[0]), "a supply cache offers two different things")
	run["node"] = "supply"
	Runs.take_cache(s, run, "refresh")
	_expect(int(run.refreshes) == 2 and int(run.step) == 3, "the spare deck: two refreshes for the rest of the run")
	# a stage's final platform: he flies on with everything; the last one beats the expedition
	run["boosts"] = {"guns": 2}
	run["lives"] = 2
	run["retreats"] = 1
	var shape0 := String(run.shape)
	var seed0 := int(run.seed)
	run["step"] = Runs.STEPS - 1
	run["node"] = "boss"
	Runs.fight_done(run, true, 0.7, 0.3, 0.8, {"heavy_bolts": 3})
	_expect(bool(run.alive) and not bool(run.won) and int(run.stage) == 1 and int(run.step) == 0 and int(run.at) == 0 and int(run.flew) == 1 and int(run.stages_done) == 1, "a won final platform flies him on to stage 2, on its landing pad")
	_expect(String(run.shape) != shape0 and int(run.seed) != seed0 and Runs.has_board(run) and Runs.rows(run).size() == Runs.STEPS + 1 and Runs.on_stone(run) < 0, "the next stage is a new board, another family of layout")
	_expect(is_equal_approx(float(run.hp), 0.7) and is_equal_approx(float(run.shield), 0.3) and int(run.cards.heavy_bolts) == 3 and Runs.boost(run, "guns") == 2 and Runs.lives_left(run) == 2 and Runs.retreats_left(run) == 1 and int(run.refreshes) == 2, "health, shield, cards, field works, lives and retreats all carry across stages")
	var again: Dictionary = JSON.parse_string(JSON.stringify(run))
	_expect(not Runs.ensure_map(again) and Runs.links(again) == Runs.links(run), "the new board survives the save")
	for k in 2:
		run["step"] = Runs.STEPS - 1
		run["node"] = "boss"
		Runs.fight_done(run, true, 0.5, 0.2, 0.7, {})
	_expect(bool(run.won) and Runs.over(run) and int(run.stages_done) == 3, "the last stage's final platform beats the expedition")
	s["run"] = run
	var paid := Runs.collect(s)
	_expect(str(paid) == str(Runs.prize(1)) and int(s.coins) == 1000 and Runs.done(s) == 1 and Runs.open_n(s) == 2 and Runs.active(s).is_empty() and Runs.collect(s).is_empty(), "the prize is paid once and expedition 1 is beaten for good")
	_expect(not Runs.can_start(s) and Runs.wait_s(s) == Runs.NEXT_OPENS_HOURS * 3600, "the next expedition opens %d hours after the win" % Runs.NEXT_OPENS_HOURS)
	Runs.NOW += Runs.NEXT_OPENS_HOURS * 3600 - 1
	_expect(not Runs.can_start(s), "a second before, it is still shut")
	Runs.NOW += 1
	_expect(Runs.can_start(s) and int(Runs.start(s, rng).exp) == 2, "and then it is expedition 2 that starts: a beaten one cannot be entered again")
	# a failed attempt: coins by stages cleared, a lock, then a new roll
	var r2: Dictionary = s.run
	var seed2 := int(r2.seed0)
	r2["step"] = Runs.STEPS - 1
	r2["node"] = "boss"
	Runs.fight_done(r2, true, 1.0, 1.0, 1.0, {})
	r2["lives"] = 1
	r2["node"] = "elite"
	Runs.fight_done(r2, false, 0.0, 0.0, 0.0, {})
	_expect(Runs.over(r2) and not bool(r2.won) and int(r2.stages_done) == 1, "a lost fight with no life left ends the attempt")
	s["run"] = r2
	var c0 := int(s.coins)
	var cons := Runs.collect(s)
	_expect(int(cons.coins) == Runs.CONSOLE_COINS * 2 * 1 and cons.size() == 1 and int(s.coins) == c0 + int(cons.coins) and Runs.done(s) == 1, "a failed attempt pays coins only, by the stages cleared, and beats nothing")
	_expect(Runs.locked_s(s) == Runs.LOCK_HOURS * 3600 and not Runs.can_start(s), "and locks the expedition for %d hours" % Runs.LOCK_HOURS)
	DevTools.on = true
	_expect(Runs.locked_s(s) == 0 and Runs.wait_s(s) == 0 and Runs.can_start(s), "dev mode ignores the lock and the wait")
	DevTools.on = false
	Runs.NOW += Runs.LOCK_HOURS * 3600
	var r3 := Runs.start(s, rng)
	_expect(int(r3.exp) == 2 and int(r3.seed0) != seed2 and Runs.lives_left(r3) == Runs.LIVES, "after the lock it reopens re-rolled, with all its lives")
	Runs.abandon(r3)
	_expect(Runs.over(r3) and not bool(r3.won) and Runs.reward(r3).is_empty(), "an abandoned attempt is a failed one (no stage cleared: nothing to collect)")
	s["run"] = r3
	_expect(not Runs.collect(s).is_empty() and Runs.locked_s(s) == Runs.LOCK_HOURS * 3600, "and locks like one")
	# the clock
	Runs.NOW += Runs.LOCK_HOURS * 3600
	var r4 := Runs.start(s, rng)
	Runs.NOW += Runs.ATTEMPT_HOURS * 3600 - 1
	_expect(Runs.time_left(r4) == 1 and not Runs.tick(r4), "an attempt has %d hours" % Runs.ATTEMPT_HOURS)
	DevTools.on = true
	Runs.NOW += 99999
	_expect(not Runs.tick(r4), "dev mode ignores the clock")
	DevTools.on = false
	_expect(Runs.tick(r4) and Runs.over(r4) and bool(r4.timeout) and not bool(r4.won), "out of time: the attempt is over")
	Runs.NOW = -1
	# who he faces: a lead family a stage, never the same twice running; a second one from expedition 3
	var fams := {}
	for sd in range(1, 201):
		var fr := Runs.new_run(1 + sd % 14, sd * 37)
		for st in int(fr.stages):
			fr["stage"] = st
			fams[Runs.family(fr)] = true
			var bad: bool = st > 0 and int(fr.fams[st]) == int(fr.fams[st - 1])
			bad = bad or (int(fr.exp) < Runs.SECOND_FROM) != (Runs.family2(fr) < 0) or Runs.family2(fr) == Runs.family(fr)
			if bad:
				_expect(false, "seed %d expedition %d stage %d: families %s / %s" % [sd, int(fr.exp), st, str(fr.fams), str(fr.fams2)])
			if Runs.content_stage(fr) != Runs.family(fr) * 10 + (10 if st == int(fr.stages) - 1 else 5) or Runs.boss_mini(fr) != (st < int(fr.stages) - 1):
				_expect(false, "seed %d: the sky and the boss are not the lead family's" % sd)
	_expect(fams.size() == 6, "all six families come up as a lead")
	var sh := Runs.new_run(3, 5)
	_expect(is_equal_approx(Runs.second_share(sh), 0.25) and is_equal_approx(Runs.second_share(Runs.new_run(10, 5)), 0.5) and is_equal_approx(Runs.second_share(Runs.new_run(40, 5)), 0.5) and Runs.second_share(Runs.new_run(2, 5)) == 0.0, "the second family takes a quarter at expedition 3, half from 10; none before 3")
	# the waves of a fight: the families the run rolled, the numbers of its difficulty stage
	var fw := Runs.new_run(1, 77)
	fw["fams"] = [5, 5, 5]   # expedition 1 rolls Sentinels
	var d0 := Runs.diff_stage(fw, "fight")
	for kind in ["fight", "elite", "boss"]:
		var ws := Runs.fight_waves(fw, kind)
		_expect(ws.size() == int(Runs.WAVES[kind]) and str(ws) == str(Runs.fight_waves(fw, kind)), "a %s is %d waves, the same every time it is asked" % [kind, int(Runs.WAVES[kind])])
		var bosses := 0
		for w in ws.size():
			for spec in ws[w]:
				_expect(StageData.SENTINEL.has(String(spec[0])) and int(spec[1]) > 0, "a Sentinel stage fields only Sentinels (%s)" % String(spec[0]))
				if StageData.is_boss(String(spec[0])):
					bosses += 1
					_expect(w == ws.size() - 1 and String(spec[0]) == "overseer", "the family's mini-boss comes with the last wave of a stage before the last")
		_expect(bosses == (1 if kind == "boss" else 0), "only the final platform has a boss")
	fw["stage"] = 2
	_expect(Runs.boss_id(fw) == "prime", "the expedition's last stage ends with the family's big boss")
	fw["stage"] = 0
	fw["fams"] = [0, 0, 0]
	_expect(Runs.diff_stage(fw, "fight") == d0 and d0 == Runs.diff_base(1) and Runs.stage_for(fw, "fight") == d0, "the family changes who he faces, never the difficulty stage")
	_expect(Runs.family_ease(fw) == 1.0 and float(Runs.FAMILY_EASE[5]) < 1.0, "the tougher families are eased so the roll is fair")
	var two := Runs.new_run(6, 9)
	two["fams"] = [1, 2, 3, 4]
	two["fams2"] = [3, 0, 0, 0]
	var lead_n := 0
	var sec_n := 0
	for w in Runs.fight_waves(two, "elite"):
		for spec in w:
			lead_n += int(spec[1]) if StageData.SCRAP.has(String(spec[0])) else 0
			sec_n += int(spec[1]) if StageData.CRYSTAL.has(String(spec[0])) else 0
	_expect(lead_n > sec_n and sec_n > 0 and absf(float(sec_n) / float(lead_n + sec_n) - Runs.second_share(two)) < 0.12, "a second family takes its share of each role (%d of %d)" % [sec_n, lead_n + sec_n])
	# how tough: by the expedition, the stage in it and the row
	var last_d := 0
	for n in range(1, 13):
		var dr := Runs.new_run(n, 3)
		var first := Runs.diff_stage(dr, "fight")
		dr["stage"] = int(dr.stages) - 1
		var top := Runs.diff_stage(dr, "boss")
		_expect(first >= last_d and top > first and top <= StageData.MAX_STAGE, "expedition %d runs from difficulty %d to %d" % [n, first, top])
		last_d = first
	_expect(Runs.diff_base(1) >= 8 and Runs.diff_base(1) <= Runs.RUN_FROM and Runs.diff_base(12) >= 30 and Runs.diff_base(12) > Runs.diff_base(8) and Runs.diff_base(8) > Runs.diff_base(4), "expedition 1 is for a player just past stage 15 (its toughness starts at stage 8 to 15), and the table climbs to expedition 12")   # (8 to 15 since 2026-12-02: the mode opens after stage 15; REVIEW-expedition-retune.md)   # (12 was >= 50 until the economy change of 2026-11-30 made the fair late-game hero far weaker: the table was re-based, REVIEW-expedition-balance-2.md)   # (5 since 2026-11-28: at 6 the fair test kit won 16 of 24, at 5 20 of 24; REVIEW-expedition-balance.md)
	_expect(Runs.diff_base(30) == Runs.diff_base(12) and Runs.late_hp(12) == 1.0 and Runs.late_hp(13) > 1.0 and Runs.late_hp(20) > Runs.late_hp(13) and Runs.late_hp(20) < 1.5, "past expedition 12 it rises gently")
	# NO SINGLE SPIKE ON THE LADDER (2026-12-02, REVIEW-expedition-retune.md: expedition 10's board table was far steeper than 9's
	# and 11's, so its boards 2 to 5 had about three times the bug health of 9's). A board's bug health (its table entry times
	# the expedition's own health) may grow at most x2 from one expedition to the next (the old 10 was x2.2 on board 2, x2.8 on board 3).
	var spike := ""
	for n in range(2, Runs.DIFF.size() + 1):
		for b in range(1, mini((Runs.STAGE_UPS[n - 2] as Array).size(), (Runs.STAGE_UPS[n - 1] as Array).size())):   # (boards both have)
			var was_h: float = Runs.stage_up(b, n - 1) * Runs.exp_hp(n - 1)
			var now_h: float = Runs.stage_up(b, n) * Runs.exp_hp(n)
			if now_h > was_h * 2.0:
				spike += " expedition %d board %d (x%.1f)" % [n, b + 1, now_h / was_h]
	_expect(spike == "", "no expedition is a spike over the one before:" + spike)
	# the prize table
	var crystals := 0
	for n in range(1, 13):
		var pz := Runs.prize(n)
		crystals += int(pz.crystals)
		_expect(int(pz.coins) == 1000 * n and int(pz.key_u) >= 1 and pz.size() >= 4, "expedition %d pays %s" % [n, str(pz)])
	_expect(crystals == 275 and str(Runs.prize(13)) == str(Runs.prize(99)) and int(Runs.prize(13).coins) < int(Runs.prize(12).coins), "275 crystals over the twelve; a capped prize after them")
	# an old save: Route I wins become beaten expeditions, an old run is closed kindly, the planet lock is dropped
	var old := {"stage_unlocked": 30, "coins": 0, "runs_won": {"0": 1, "1": 2, "1_1": 1}, "run_lock": {"2": 99999999999}, "run": {"planet": 2, "route": 1, "cleared": 4, "alive": true, "step": 4, "seed": 9}}
	_expect(Runs.active(old).is_empty(), "a run in the old form is not an attempt")
	var op := Runs.migrate(old)
	_expect(Runs.done(old) == 2 and Runs.open_n(old) == 3 and not old.has("run") and not old.has("run_lock") and int(op.coins) == 1440 and int(old.coins) == 1440 and Runs.can_start(old), "an old save: two planets won = expeditions 1 and 2 beaten; the old run paid for its stops; no lock")
	_expect(Runs.migrate(old).is_empty() and Runs.done(old) == 2, "and only once")

# the base you build (Base, 2026-11-10): buildings in place of turrets, four slots, a level each
func _check_base() -> void:
	var s := {"stage_unlocked": 20, "coins": 5000, "parts": {"alloy": 50, "cell": 20, "core": 5}}
	var b := Base.read(s)
	_expect(b.slots[0] == "shield_gen" and Base.level(b, "shield_gen") == 1 and not Base.owned(b, "armory"), "everyone starts with the Shield Generator on slot 1")
	for id in Base.ORDER:
		_expect(Base.BUILDINGS.has(id) and UIKit.ic(String(Base.BUILDINGS[id].icon)) != null and Base.text(String(id), 1) != "", "building %s: a picture and a line" % id)
	_expect(is_equal_approx(float(Base.stats(s).shield), 0.08) and Base.stats(s).on == ["shield_gen"], "a Lv.1 generator: shield +8%")
	_expect(Base.build(s, b, "refinery") == "Clear stage 25 first" and Base.build(s, b, "armory") == "" and int(s.coins) == 3500 and Base.owned(b, "armory"), "the Armory costs 1500 coins; the Refinery waits for stage 25")
	_expect(Base.build(s, b, "armory") == "Already built", "a building is built once")
	s["base"] = Base.write(b)
	_expect(is_equal_approx(float(Base.stats(s).damage), 0.0), "a building off the base gives nothing")
	Base.place(b, 1, "armory")
	s["base"] = Base.write(b)
	_expect(is_equal_approx(float(Base.stats(s).damage), 0.03), "placed on an open slot it counts")
	var c0 := int(s.coins)
	_expect(Base.level_up(s, b, "armory") == "" and Base.level(b, "armory") == 2 and int(s.coins) == c0 - Base.level_cost(1), "a level costs coins (and parts later)")
	s["base"] = Base.write(b)
	_expect(is_equal_approx(float(Base.stats(s).damage), 0.06), "Lv.2 Armory: hero damage +6%")
	Base.place(b, 0, "armory")
	_expect(b.slots[0] == "armory" and b.slots[1] == "", "a building stands on one slot at a time")
	Base.place(b, 3, "armory")   # the last slot opens after stage 18
	s["stage_unlocked"] = 3
	s["base"] = Base.write(b)
	_expect(Base.stats(s).on.is_empty(), "a closed slot gives nothing")
	# the turrets' coins come back once
	var old := {"stage_unlocked": 20, "coins": 100, "turrets": {"loadout": ["sentry", "lance", "", ""], "owned": ["sentry", "lance"], "tracks": {"sentry": {"atk": 3, "rate": 2, "range": 1}}}}
	var back := Base.migrate(old)
	_expect(back == 3000 + 60 + 120 + 60 and int(old.coins) == 100 + back and Base.migrate(old) == 0 and old.has("base"), "what was spent on turrets comes back as coins, once (%d)" % back)

# the support drone (DroneData.SUPPORT, 2026-11-10): a second drone with a job, flown by the Hangar
func _check_support() -> void:
	var s := {"stage_unlocked": 13, "drone": {"body": "scout", "pod": "blaster", "support": "medic"}}
	_expect(DroneData.read(s).support == "medic" and not DroneData.support_open(s), "a support drone is chosen, but it needs a Hangar on the base")
	s["base"] = {"slots": ["hangar", "", "", ""], "levels": {"hangar": 3}}
	_expect(DroneData.support_open(s) and DroneData.hangar_level(s) == 3, "with a Hangar on an open slot it flies")
	s["drone"]["support"] = "nonsense"
	_expect(DroneData.read(s).support == "", "an unknown job is no drone")
	for id in DroneData.SUPPORT_ORDER:
		_expect(ResourceLoader.exists("res://drone/%s.png" % String(DroneData.SUPPORT[id].art)) and DroneData.support_text(String(id), 1) != "", "support %s: a picture and a line" % id)
	_expect(DroneData.guard_every(10) < DroneData.guard_every(1) and DroneData.medic_rate(10) > DroneData.medic_rate(1) and DroneData.collect_reach(10) > DroneData.collect_reach(1), "a higher Hangar makes every job better")

# weapons that play differently (2026-11-10): each of the six has a style, a line, and its own trick in the table
func _check_weapons() -> void:
	var B = load("res://battle.gd")
	var tricks := {"laser_pistol": "charge", "dual_minis": "spark_every", "pulse_cannon": "splash", "railgun": "rail", "laser_rifle": "range", "frost_rifle": "frost"}
	for set_id in GearData.SET_ORDER:
		var wk := String(GearData.SETS[set_id].weapon)
		var st: Dictionary = GearData.weapon_style("%s_weapon" % set_id)
		_expect(not st.is_empty() and String(st.style) != "" and String(st.text) != "", "the %s weapon has a style and a line" % set_id)
		_expect(B.WEAPONS.has(wk) and B.WEAPONS[wk].has(tricks.get(wk, "?")), "%s carries its trick (%s)" % [wk, tricks.get(wk, "?")])
	_expect(GearData.weapon_style("ion_helmet").is_empty(), "armour has no weapon style")
	# weapon evolutions: two more shapes each, by level
	_expect(GearData.weapon_form(1) == 1 and GearData.weapon_form(9) == 1 and GearData.weapon_form(10) == 2 and GearData.weapon_form(19) == 2 and GearData.weapon_form(20) == 3 and GearData.weapon_form(30) == 3, "weapon shapes change at Lv.10 and Lv.20")
	for set_id in GearData.SET_ORDER:
		var wk2 := String(GearData.SETS[set_id].weapon)
		_expect(GearData.form_mods(wk2, 1).is_empty(), "%s form I changes nothing" % wk2)
		for f in [2, 3]:
			var fi: Dictionary = GearData.form_info("%s_weapon" % set_id, f)
			_expect(String(fi.get("name", "")) != "" and String(fi.get("text", "")) != "" and not GearData.form_mods(wk2, f).is_empty(), "%s form %d has a name, a line and a change" % [wk2, f])
	var ws := {"stage_unlocked": 30, "gear": {"equipped": {"Weapon": "ion_weapon"}, "levels": {"ion_weapon": 20}}}
	_expect(int(Heroes.stats(ws).get("weapon_form", 0)) == 3, "a Lv.20 weapon goes into the fight in form III (%s)" % str(Heroes.stats(ws).get("weapon_form", 0)))

# building perks at level 5 (Base.PERKS, 2026-11-10)
func _check_perks() -> void:
	for id in Base.ORDER:
		_expect(Base.perk_text(String(id)) != "", "building %s has a level-5 perk" % id)
	var s := {"stage_unlocked": 20, "base": {"slots": ["armory", "reactor", "", ""], "levels": {"armory": 5, "reactor": 4, "radar": 9}}}
	_expect(Base.perks(s) == ["armory"], "a perk needs level 5 AND a place on an open slot (%s)" % str(Base.perks(s)))
	s["base"]["levels"]["reactor"] = 5
	_expect(Base.perks(s) == ["armory", "reactor"], "the Reactor reaches level 5: its perk too")

# building evolutions at level 10 (Base.EVOS, 2026-11-18)
func _check_base_evo() -> void:
	_expect(Base.EVO_LEVEL == Base.MAX_LEVEL, "a building evolves at its top level")
	var names: Array = []
	for id in Base.ORDER:
		_expect(Base.EVOS.has(id) and Base.evo_name(String(id)) != "" and Base.evo_text(String(id)) != "", "building %s has an evolution with a name and a line" % id)
		_expect(not names.has(Base.evo_name(String(id))), "evolution names are all different (%s)" % Base.evo_name(String(id)))
		names.append(Base.evo_name(String(id)))
		_expect(Base.evo_text(String(id)) != Base.perk_text(String(id)), "%s: the evolution is not its perk again" % id)
	var s := {"stage_unlocked": 20, "base": {"slots": ["armory", "reactor", "", ""], "levels": {"armory": 9, "reactor": 10, "radar": 10}}}
	_expect(not Base.has_evo(s, "armory") and not Base.has_evo(Base.read(s), "armory"), "no evolution at level 9")
	_expect(Base.has_evo(s, "reactor") and Base.has_evo(Base.read(s), "reactor"), "evolved at level 10 (a save or the read base)")
	_expect(not Base.has_evo(s, "medbay"), "not for a building you do not own")
	_expect(Base.evos(s) == ["reactor"], "in the fight: level 10 AND a place on an open slot (%s)" % str(Base.evos(s)))
	s["base"]["levels"]["armory"] = 10
	_expect(Base.has_evo(s, "armory") and Base.evos(s) == ["armory", "reactor"], "the Armory reaches level 10: evolved too")

func _check_ability_ups() -> void:
	var s := {"pilot_xp": 0, "hero": {"selected": "rook", "owned": ["rook", "frost"], "levels": {}, "def": {}, "tiers": {}, "shards": {"rook": 40, "frost": 3}, "wing": "frost", "ability": {"frost": 2}}}
	var h := Heroes.read(s)
	for id in Heroes.ORDER + Heroes.KIT_DONE:
		_expect(Heroes.ABILITY_UPS.has(id) and Array(Heroes.ABILITY_UPS[id]).size() == 3, "%s has three ability upgrades" % id)
	_expect(Heroes.ability_ups(h, "rook") == 0 and Heroes.ability_up_cost(h, "rook") == 10, "none bought yet; the first costs 10 shards")
	_expect(Heroes.ability_up(h, "rook") == "" and Heroes.shards(h, "rook") == 30 and Heroes.ability_ups(h, "rook") == 1, "bought: 10 shards gone, one upgrade")
	_expect(Heroes.ability_up(h, "rook") == "" and Heroes.shards(h, "rook") == 5, "the second costs 25")
	_expect(Heroes.ability_up(h, "rook") == "40 more shards" and Heroes.ability_ups(h, "rook") == 2, "the third is refused without the shards (%s)" % Heroes.why_not_ability_up(h, "rook"))
	_expect(Heroes.why_not_ability_up(h, "ember") == "Unlock him first", "not for a hero you do not own")
	s["hero"] = Heroes.write(h)
	Heroes.WINGMATE = true   # (switched off in the game; its numbers are still checked)
	var st := Heroes.stats(s)
	Heroes.WINGMATE = false
	_expect(int(st.ability_ups) == 2 and int(st.wing_ups) == 2, "the fight is told: the duty hero's two and the wingmate's two")
	h.ability["frost"] = 3
	_expect(Heroes.why_not_ability_up(h, "frost") == "All three bought" and Heroes.ability_up_cost(h, "frost") == 0, "nothing after the third")

# THEMES (Base.THEMES, 2026-12-02; they replaced the pair links)
func _check_links() -> void:
	var seen := {}
	for th in Base.THEME_ORDER:
		var d: Dictionary = Base.THEMES[th]
		_expect(Array(d.bld).size() == 4, "theme %s: four buildings" % th)
		for id in Array(d.bld):
			_expect(Base.BUILDINGS.has(String(id)), "theme %s: %s is a building" % [th, id])
			seen[String(id)] = int(seen.get(String(id), 0)) + 1
		for st in [2, 3, 4]:
			_expect(not Base.theme_lines(String(th), int(st)).is_empty(), "theme %s: a bonus at %d" % [th, st])
		_expect(String(d.pulse) != "" and String(d.pulse_short) != "", "theme %s: a pulse of its own" % th)
	var twice := 0
	for id in Base.ORDER:
		_expect(int(seen.get(String(id), 0)) >= 1 and not Base.themes_of(String(id)).is_empty(), "%s is in at least one theme" % id)
		twice += 1 if int(seen.get(String(id), 0)) >= 2 else 0
	_expect(twice * 2 > Base.ORDER.size(), "most buildings are in two themes (%d of %d)" % [twice, Base.ORDER.size()])
	var cool := false
	for th in Base.THEME_ORDER:
		var top: Dictionary = Dictionary(Base.THEMES[th].at)[4]
		cool = cool or float(top.get("ult", 0.0)) > 0.0 or float(top.get("pulse", 0.0)) > 0.0
	_expect(cool, "at least one theme cuts a cooldown")
	# counts at 0 / 1 / 2 / 3 / 4: nothing, nothing, small, bigger, big (each step's own numbers, never smaller)
	var lv := {}
	for id in Base.ORDER:
		lv[id] = 1
	var s := {"stage_unlocked": 61, "base": {"slots": ["", "", "", ""], "levels": lv}}
	_expect(Base.themes_live(s).is_empty() and Base.full_theme(s) == "" and float(Base.theme_bonus(s).dr) == 0.0, "an empty base: no theme")
	s.base.slots = ["shield_gen", "medbay", "armory", "refinery"]   # one of Fortress, two of Lifeline, two of Prospector
	var live := Base.themes_live(s)
	_expect(not live.has("fortress") and int(live.get("lifeline", 0)) == 2 and int(live.get("prospector", 0)) == 2, "one building alone gives nothing, two light a theme (%s)" % str(live))
	s.base.slots = ["shield_gen", "plating", "", ""]
	var b2: float = float(Base.theme_bonus(s).dr)
	s.base.slots = ["shield_gen", "plating", "repair_bay", ""]
	var b3: float = float(Base.theme_bonus(s).dr)
	s.base.slots = ["shield_gen", "plating", "repair_bay", "reactor"]
	var b4: float = float(Base.theme_bonus(s).dr)
	_expect(b2 > 0.0 and b3 > b2 and b4 > b3, "Fortress grows 2 -> 3 -> 4 (%.2f %.2f %.2f)" % [b2, b3, b4])
	_expect(int(Base.themes_live(s).get("fortress", 0)) == 4 and Base.full_theme(s) == "fortress", "all four: the whole Fortress")
	_expect(float(Base.theme_bonus(s).pulse) > 0.0, "the whole Fortress: the pulse waits less")
	_expect(Base.pulse_power(s) == "fortress", "a whole theme: the pulse is its power (%s)" % Base.pulse_power(s))
	s["stage_unlocked"] = 15   # pod 4 closed: the fourth does not count
	_expect(int(Base.themes_live(s).get("fortress", 0)) == 3 and Base.full_theme(s) == "" and Base.pulse_power(s) == "shield_gen", "a building on a closed pod does not count (%s)" % str(Base.themes_live(s)))
	s["stage_unlocked"] = 5
	_expect(Base.themes_live(s).is_empty(), "only pod 1 open: no theme")
	for th in Base.THEME_ORDER:
		_expect(Base.full_theme_for(Array(Base.THEMES[th].bld)) == String(th), "the four of %s make it whole" % th)

func _check_pulse_kinds() -> void:
	for id in Base.ORDER:
		_expect(Base.pulse_name(String(id)) != "" and Base.pulse_text(String(id)) != "", "%s shapes the Core Pulse: a name and a line" % id)
	var s := {"stage_unlocked": 20, "base": {"slots": ["radar", "armory", "", ""], "levels": {"radar": 1, "armory": 1}}}
	_expect(Base.pulse_of(s) == "radar", "the building on slot 1 shapes the pulse (%s)" % Base.pulse_of(s))
	s.base.slots = ["", "armory", "", ""]
	_expect(Base.pulse_of(s) == "", "an empty slot 1: a plain pulse")
	_expect(Base.pulse_of({}) == "shield_gen", "a new save: the Shield Generator on slot 1")
	_expect(Base.pulse_open(s) and not Base.pulse_open({"stage_unlocked": Base.PULSE_FROM}), "the pulse opens after stage %d" % Base.PULSE_FROM)
	# NOVA BURST (2026-12-02, Rudy): the power of the whole Starfall theme, with a much longer wait
	var n := {"stage_unlocked": 30, "base": {"slots": ["reactor", "radar", "refinery", "hangar"], "levels": {"reactor": 1, "radar": 1, "refinery": 1, "hangar": 1}}}
	_expect(Base.pulse_power(n) == "starfall" and Base.power_name("starfall") == "Nova Burst", "a whole Starfall makes the pulse Nova Burst (%s)" % Base.pulse_power(n))
	var bsc: Script = load("res://battle.gd")
	var cm: Dictionary = bsc.get_script_constant_map()
	_expect(float(cm.get("NOVA_WAIT_K", 0.0)) >= 2.0, "Nova Burst waits much longer than the Core Pulse")

func _check_season() -> void:
	var s := {"stage_unlocked": 5, "crystals": 100}
	Season.add_xp(s, 500)
	_expect(not s.has("season"), "closed before stage %d: no season XP" % Season.SEASON_FROM)
	s["stage_unlocked"] = 20
	Season.add_xp(s, Season.TIER_XP * 5 / 2)
	_expect(Season.tier(s) == 2 and Season.tier_xp(s) == Season.TIER_XP / 2 and Season.waiting(s) == 2, "two and a half tiers of XP: tier 2, half way to 3, two free rewards waiting")
	_expect(Season.unlock_premium(s) != "" and not bool(Season.state(s).premium), "premium refused without the crystals")
	s["crystals"] = Season.PREMIUM_COST + 7
	_expect(Season.unlock_premium(s) == "" and int(s.crystals) == 7 and Season.waiting(s) == 4, "premium bought: its two tiers wait too")
	var coins0 := int(s.get("coins", 0))
	var got := Season.claim_all(s)
	_expect(got.size() == 4 and Season.waiting(s) == 0 and int(s.get("coins", 0)) > coins0, "claim all: four rewards, nothing left (%d)" % got.size())
	_expect(Season.claim_all(s).is_empty(), "nothing to take twice")
	Season.add_xp(s, 999999)
	_expect(Season.tier(s) == Season.TIERS and Season.waiting(s) == 2 * (Season.TIERS - 2), "XP stops at the last tier")
	for t in range(1, Season.TIERS + 1):
		_expect(not Season.reward(t, false, s).is_empty() and not Season.reward(t, true, s).is_empty(), "tier %d pays on both tracks" % t)
	s["season"]["n"] = Season.number() - 1
	_expect(Season.tier(s) == 0 and not bool(Season.state(s).premium), "a new season starts fresh")

# THE RESEARCH TREE (RESEARCH-TREE-PLAN.md sections 3, 7 and 8): node totals against Research.amount, needs that
# exist, no loops, every node reachable, the old part's price exactly today's Lab, and old saves converted EXACTLY
func _check_research_tree() -> void:
	var nodes: Dictionary = ResearchTree.NODES
	_expect(ResearchTree.ORDER.size() == nodes.size(), "tree: ORDER lists every node once (%d of %d)" % [ResearchTree.ORDER.size(), nodes.size()])
	var steps := 0
	var keys := 0
	var old_n := 0
	for id in nodes:
		if ResearchTree.is_key(String(id)):
			keys += 1
		else:
			steps += 1
		if String(nodes[id].kind) == "old":
			old_n += 1
		for n in nodes[id].needs:
			_expect(nodes.has(String(n)), "tree: %s needs %s, which does not exist" % [id, n])
	_expect(steps == 50 and keys == 9 and old_n == 40, "tree: 50 step nodes (40 old) and 9 keystones drawn (got %d, %d, %d)" % [steps, old_n, keys])
	# no loops, every node reachable: done in rounds from nothing, each round takes every node whose needs are done
	var done: Array = []
	var grew := true
	while grew:
		grew = false
		for id in ResearchTree.ORDER:
			if done.has(id):
				continue
			var ok := true
			for n in nodes[id].needs:
				ok = ok and done.has(String(n))
			if ok:
				done.append(id)
				grew = true
	_expect(done.size() == nodes.size(), "tree: every node can be reached, no loops (%d of %d)" % [done.size(), nodes.size()])
	# each old stat: node k = amount(k) - amount(k - 1), the five add up to Lv.5
	for pid in Research.ORDER:
		var ids := ResearchTree.nodes_of(String(pid))
		_expect(ids.size() == Research.MAX_LEVEL, "tree: %s has five nodes (%d)" % [pid, ids.size()])
		var sum := 0.0
		for k in ids.size():
			var g := Research.node_gain(String(ids[k]))
			_expect(is_equal_approx(float(g.amt), Research.amount(String(pid), k + 1) - Research.amount(String(pid), k)) and Research.tier(String(ids[k])) == k + 1, "tree: %s node %d gives Lv.%d of today's Lab at today's tier" % [pid, k + 1, k + 1])
			sum += float(g.amt)
		_expect(is_equal_approx(sum, Research.amount(String(pid), Research.MAX_LEVEL)), "tree: %s nodes add up to Lv.5 (%.3f)" % [pid, sum])
	# the old part costs exactly today's Lab
	var coins := 0
	var alloy := 0
	var cells := 0
	var secs := 0
	for id in nodes:
		if String(nodes[id].kind) == "old":
			coins += Research.node_cost(String(id))
			alloy += int(Research.node_parts(String(id)).get("alloy", 0))
			cells += int(Research.node_parts(String(id)).get("cell", 0))
			secs += Research.node_time(String(id))
	_expect(coins == 280000 and alloy == 38800 and cells == 5200, "tree: the old 40 nodes cost today's Lab: %d coins, %d Alloy, %d Cells" % [coins, alloy, cells])
	_expect(int(Research.node_parts("A-a").get("core", 0)) == 1 and Research.tier("K3") == 4, "tree: a keystone is tier 4 and takes one Void Core")
	# everything done (one keystone of each pick): the old stats at Lv.5, the new kinds as planned
	var all := {"stage_unlocked": 99, "research_tree": {"done": done.filter(func(x): return not ["A-b", "B-b", "C-b"].has(x))}}
	var rb := Research.bonus(all)
	for pid in Research.ORDER:
		_expect(is_equal_approx(float(rb[String(Research.PROJECTS[pid].stat)]), Research.amount(String(pid), 5)), "tree: all done = %s at Lv.5" % pid)
	_expect(is_equal_approx(float(rb.pierce), 0.15) and is_equal_approx(float(rb.bld), 0.10) and is_equal_approx(float(rb.pulse), 0.2) and is_equal_approx(float(rb.drone_rate), 0.2) and is_equal_approx(float(rb.patrol), 0.2), "tree: the new kinds add up as planned")
	_expect(Research.keys(all).size() == 6 and Research.all_done(Research.read(all)), "tree: six keystones in force, the tree counts as finished")
	# OLD SAVES CONVERT EXACTLY: every level of every project, and random mixes, give the very same eight stats
	for pid in Research.ORDER:
		for k in range(0, Research.MAX_LEVEL + 1):
			var sv := {"research": {"levels": {pid: k}}}
			var b := Research.bonus(sv)
			var ok := is_equal_approx(float(b[String(Research.PROJECTS[pid].stat)]), Research.amount(String(pid), k)) and (Research.read(sv).done as Array).size() == k
			_expect(ok, "convert: %s Lv.%d is exactly the same" % [pid, k])
	var rng := RandomNumberGenerator.new()
	rng.seed = 4122026
	var bad := 0
	for t in 3000:
		var lv := {}
		for pid in Research.ORDER:
			lv[pid] = rng.randi_range(0, Research.MAX_LEVEL)
		var act := ""
		if rng.randf() < 0.3:
			act = String(Research.ORDER[rng.randi_range(0, Research.ORDER.size() - 1)])
		var sv := {"research": {"levels": lv, "active": act, "done_at": Research.now() + 999}}
		var want := {}
		var cnt := 0
		for pid in Research.ORDER:
			var l: int = int(lv[pid]) + (1 if pid == act else 0)   # a running project finishes, free
			l = mini(l, Research.MAX_LEVEL)
			cnt += l
			var st := String(Research.PROJECTS[pid].stat)
			want[st] = float(want.get(st, 0.0)) + Research.amount(String(pid), l)
		var got := Research.bonus(sv)
		var rr := Research.read(sv)
		var same := (rr.done as Array).size() == cnt and String(rr.active) == ""
		for st in want:
			same = same and absf(float(got[st]) - float(want[st])) < 0.000001
		for k in Research.NEW_STATS:
			same = same and float(got[k]) == 0.0
		if not same:
			bad += 1
	_expect(bad == 0, "convert: 3,000 random old labs give exactly the same stats (%d differ)" % bad)
	# the keystone pick and its swap
	var top: Array = done.filter(func(x): return not ResearchTree.is_key(String(x)))
	var ks := {"stage_unlocked": 99, "coins": 100000, "crystals": 99999, "parts": {"alloy": 9999, "cell": 9999, "core": 0}, "research_tree": {"done": top}}
	_expect(Research.start(ks, "A-a") == "1 Void Core needed", "keystone: without a Void Core it waits (%s)" % Research.start(ks, "A-a"))
	ks["parts"]["core"] = 2
	_expect(Research.start(ks, "A-a") == "" and Research.state(Research.read(ks), "A-b") == "dark", "keystone: picking Crit Arc darkens Hot Barrel")
	_expect(Research.rush(ks) == "" and Research.collect(ks) == "A-a" and Research.start(ks, "A-b").begins_with("You picked"), "keystone: the other one of the pair cannot be researched")
	var c0 := int(ks.coins)
	_expect(Research.swap(ks, "A-b") == "" and int(ks.coins) == c0 - ResearchTree.SWAP_COINS and Research.keys(ks).has("A-b") and not Research.keys(ks).has("A-a"), "keystone: a swap costs %d coins and changes the pick" % ResearchTree.SWAP_COINS)
	# the gold button follows the path
	var pth := {"stage_unlocked": 99, "coins": 100000, "parts": {"alloy": 9999, "cell": 9999}, "research_tree": {"done": ["R", "D1"], "last": "D1"}}
	var sug := Research.suggested(pth, Research.read(pth))
	_expect(sug == "D2", "the gold START carries on down the path (D1 -> %s)" % sug)
	_check_pan_zoom()

# THE MAP CONTROL (pan_zoom.gd): a drag moves 1:1 after SLOP, a tap is a tap, a pinch zooms and springs back inside
# its limits, an edge only stretches a little; touches fed straight in (the same events a phone sends)
func _check_pan_zoom() -> void:
	var pz := PanZoom.new()
	root.add_child(pz)
	pz.size = Vector2(480, 960)
	pz.world_size = load("res://research_page.gd").world_size()   # (the Research Lab's own tree)
	pz.show_at(Vector2(600, 900), 1.0)
	var taps: Array = []
	pz.tapped.connect(func(w: Vector2) -> void: taps.append(w))
	var o0 := pz.off
	var t := func(i: int, p: Vector2, down: bool) -> void:
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = p
		e.pressed = down
		pz._gui_input(e)
	var m := func(i: int, p: Vector2) -> void:
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = p
		pz._gui_input(e)
	t.call(0, Vector2(240, 500), true)
	for y in [520, 540, 560]:
		m.call(0, Vector2(240, y))
	t.call(0, Vector2(240, 560), false)
	_expect(absf(pz.off.y - (o0.y - 50.0)) < 0.5 and taps.is_empty(), "map: a drag moves the world 1:1 after the first 10 units (%.1f -> %.1f), and is no tap" % [o0.y, pz.off.y])
	pz.show_at(Vector2(600, 900), 1.0)
	t.call(0, Vector2(240, 500), true)
	m.call(0, Vector2(243, 504))
	t.call(0, Vector2(243, 504), false)
	_expect(taps.size() == 1 and absf(Vector2(taps[0]).distance_to(pz.to_world(Vector2(243, 504)))) < 1.0, "map: a touch that moves under 10 units is a tap, at the world point under it")
	t.call(0, Vector2(200, 500), true)
	t.call(1, Vector2(280, 500), true)
	m.call(1, Vector2(360, 500))
	_expect(pz.zoom > 1.6 and pz.zoom < 1.6 * 1.16 and taps.size() == 1, "map: a pinch past 1.6x meets resistance (%.2f), never a tap" % pz.zoom)
	t.call(1, Vector2(360, 500), false)
	t.call(0, Vector2(200, 500), false)
	for i in 120:
		UIKit.mo().step_for_test(1.0 / 60.0, 1000000 + i)
	_expect(is_equal_approx(pz.zoom, 1.6) and taps.size() == 1, "map: let go, the zoom springs back to 1.6x (%.3f)" % pz.zoom)
	pz.show_at(Vector2(0, 0), 1.0)
	t.call(0, Vector2(240, 300), true)
	for y in range(310, 700, 20):
		m.call(0, Vector2(240, y))
	_expect(pz.off.y < -1.0 and pz.off.y > -KineticScroll.STRETCH_MAX * 960.0, "map: past the top edge it only stretches (%.1f)" % pz.off.y)
	t.call(0, Vector2(240, 690), false)
	for i in 120:
		UIKit.mo().step_for_test(1.0 / 60.0, 2000000 + i)
	_expect(absf(pz.off.y) < 0.2, "map: let go past the edge, it springs back (%.2f)" % pz.off.y)
	pz.show_at(Vector2(600, 900), 0.1)
	_expect(is_equal_approx(pz.zoom, pz.min_zoom) and pz.world_size.x * pz.zoom <= 480.0 and pz.world_size.y * pz.zoom <= 960.0, "map: the overview (0.35x) shows the whole tree on a 480 x 960 screen")
	pz.queue_free()

func _check_research() -> void:
	var s := {"stage_unlocked": 5, "coins": 100000, "crystals": 1000}
	_expect(not Research.open(s) and not Research.idle(s), "closed before stage %d" % Research.RESEARCH_FROM)
	s["stage_unlocked"] = 20
	_expect(Research.idle(s) and not Research.ready(s), "open and free")
	# THE RESEARCH TREE (2026-12-04): a fresh tree has only the root open, and suggests it
	_expect(Research.suggested(s, Research.read(s)) == "R" and Research.start(s, "ammunition") == "Locked", "a fresh tree suggests the root; the rest waits for it")
	_expect(Research.start(s, "R") == "" and int(s.coins) == 100000 - Research.cost(0), "started: the coins are spent")
	var r := Research.read(s)
	_expect(Research.left_s(r) > 50 and Research.left_s(r) <= 60, "the root takes one minute (levels inside nodes, Rudy 2026-12-04; %d s left)" % Research.left_s(r))
	_expect(Research.WAIT_S["t1"] == [60, 180, 300] and Research.WAIT_S["t2"] == [600, 900, 1800] and Research.WAIT_S["t3"] == [2700, 5400, 10800]
		and Research.WAIT_S["t4"] == [21600, 36000] and Research.WAIT_S["key"] == [57600] and Research.WAIT_S["t5"] == [86400, 129600] and Research.WAIT_S["cross"] == [172800],
		"research waits per level: 1/3/5 min, 10/15/30 min, 45 min/1 h 30/3 h, 6/10 h, keystones 16 h, 24/36 h, cross keystones 48 h")
	_expect(Research.start(s, "D1") == "The lab is busy", "one node at a time")
	_expect(Research.collect(s) == "", "nothing to collect while it runs")
	_expect(Research.rush_cost(r) == Research.RUSH_FLOOR, "one minute left = the floor of %d crystals (%d)" % [Research.RUSH_FLOOR, Research.rush_cost(r)])
	_expect(Research.rush(s) == "" and int(s.crystals) == 1000 - Research.RUSH_FLOOR and Research.ready(s), "hurried: ready now")
	_expect(Research.collect(s) == "R" and Research.level(Research.read(s), "salvage") == 1 and Research.idle(s), "collected: the root is Salvage Lv.1, the lab is free")
	_expect(is_equal_approx(float(Research.bonus(s).coins), 0.03), "the fight gets +3% coins")
	_expect(Research.start(s, "ammunition") == "" and String(Research.read(s).active) == "D1" and Research.rush(s) == "" and Research.collect(s) == "D1", "an old project's name starts its next node (Ammunition -> D1)")
	_expect(is_equal_approx(float(Research.bonus(s).damage), 0.005) and Research.levels_done(Research.read(s), "D1") == 1 and not Research.is_done(Research.read(s), "D1"), "level 1 of Hot Rounds: the fight gets +0.5% damage, the node is part-way")
	s["research_tree"]["done"] = ["R"] + ResearchTree.nodes_of("ammunition")
	_expect(Research.start(s, "ammunition") == "Finished", "a finished stat cannot start again")
	s["research_tree"] = {"done": ["R"], "active": "X1", "done_at": Research.now() - 5}
	_expect(Research.ready(s), "a node whose time has passed while away is ready")
	_check_research_tree()
	# THE LAB TAKES ALLOY AND CELLS from level 2 (2026-12-02, REVIEW-materials.md)
	var p := {"stage_unlocked": 20, "coins": 100000, "crystals": 1000, "parts": {"alloy": 50, "cell": 50},
		"research": {"levels": {"optics": 1}, "active": "", "done_at": 0}}
	_expect(Research.parts(0).is_empty() and int(Research.parts(1).alloy) > 0 and int(Research.parts(4).cell) > int(Research.parts(1).cell), "level 1 takes coins only; levels 2-5 also take Alloy and Cells, more each level")
	var x2a := int(Research.level_parts("X2", 1).alloy)   # (Laser Sights, level 1 of 2: its share of the tier-2 price)
	_expect(Research.start(p, "optics").begins_with("%d Alloy" % (x2a - 50)) and int(p.coins) == 100000 and int(p.crystals) == 1000, "short of Alloy: it says how much, takes nothing, and crystals do not stand in (%s)" % Research.why_not_start(p, Research.read(p), "optics"))
	p["parts"] = {"alloy": 150, "cell": 15}   # the whole of a tier-2 node
	_expect(Research.start(p, "optics") == "" and int(p.coins) == 100000 - Research.level_cost("X2", 1) and int(Parts.read(p).alloy) == 150 - x2a and int(Parts.read(p).cell) == 15 - int(Research.level_parts("X2", 1).cell), "started level 1 of a tier-2 node: its share of coins, Alloy and Cells is paid")
	var tot_a := 0
	var tot_c := 0
	for lv in Research.MAX_LEVEL:
		tot_a += int(Research.parts(lv).get("alloy", 0)) * Research.ORDER.size()
		tot_c += int(Research.parts(lv).get("cell", 0)) * Research.ORDER.size()
	_expect(tot_a >= 15000 and tot_c >= 2000, "the whole lab is a real sink: %d Alloy, %d Cells" % [tot_a, tot_c])
	# THE PILOT LEVEL GOES ON PAST 60 (2026-12-02): the same curve as before up to 60, then on
	var old_xp := 0
	var same := true
	for lv in range(1, 61):
		var want: int = 850 if lv == 5 else ([0, 150, 330, 560][lv - 1] if lv < 5 else old_xp + 500 + 150 * (lv - 6))
		old_xp = want
		same = same and Turrets.xp_for_level(lv) == want and Turrets.pilot_level(want) == lv and (lv == 1 or Turrets.pilot_level(want - 1) == lv - 1)
	_expect(same, "pilot levels 1-60 need exactly the XP they always did")
	_expect(Turrets.pilot_level(Turrets.xp_for_level(61)) == 61 and Turrets.pilot_level(Turrets.xp_for_level(150) + 1) == 150 and Turrets.pilot_level(2000000000) == Turrets.PILOT_MAX, "past 60 the level goes on (61, 150), capped only at %d" % Turrets.PILOT_MAX)
	_expect(Gates.DOOR.max() <= 60 and Talents.door(Talents.SIZE) <= 60, "every pilot-level door is at 60 or below: levels past 60 open nothing")

# Horde, the climb (2026-11-30): every wave tougher and bigger, steep enough late that a run ends
func _check_horde_climb() -> void:
	var last := 0.0
	for k in 40:
		_expect(Horde.climb(k) > last and Horde.count(k) >= Horde.count(maxi(k - 1, 0)), "Horde wave %d is tougher than the one before" % (k + 1))
		last = Horde.climb(k)
	_expect(Horde.climb(39) > 40.0 and Horde.climb(9) < 4.0, "the climb is gentle for ten waves and a wall by the 40th (x%.1f at 10, x%.0f at 40)" % [Horde.climb(9), Horde.climb(39)])   # (was "by the 25th" until the 2026-12-02 modes re-check, REVIEW-modes-2.md: runs now end at waves 26-36)
	_expect(Horde.boss_at(20, 9).size() == 2 and Horde.boss_at(20, 8).is_empty(), "a boss closes every tenth wave")
	var s := {"crystals": 0}
	var r := Horde.finish(s, 12, 50)
	_expect(int(r.miles) == 2 and int(s.crystals) == 10 + 15 and Horde.next_mile(s) == 15, "12 waves cleared: the prizes of waves 5 and 10, once")
	_expect(int(Horde.finish(s, 12, 80).miles) == 0 and int(Horde.stats(s).runs) == 2 and int(Horde.stats(s).kills) == 80, "the same climb again pays no prize; runs and best kills are kept")

func _check_bossrush() -> void:
	_check_horde_climb()
	var s := {"stage_unlocked": 12}
	_expect(not BossRush.open(s), "closed before stage %d" % BossRush.RUSH_FROM)
	s["stage_unlocked"] = BossRush.RUSH_FROM + 1   # (35 since 2026-12-07; was 31)
	# THE ENDLESS LADDER (2026-11-27): all twelve bosses in campaign order, then pairs of small ones
	_expect(BossRush.open(s) and BossRush.bosses(s).size() == 12 and BossRush.bosses(s).slice(0, 4) == ["thornwing", "hive_mother", "wrecker", "queen"] and String(BossRush.bosses(s)[11]) == "prime", "the line is all twelve bosses in campaign order (%s)" % str(BossRush.bosses(s)))
	for k in 40:
		var rb := BossRush.round_bosses(k)
		_expect(rb.size() == (1 if k < 12 else 2), "round %d: one boss in the first lap, a pair after" % k)
		_expect(rb.size() < 2 or (String(rb[0][0]) != String(rb[1][0]) and bool(rb[0][1]) and bool(rb[1][1])), "round %d: a pair is two DIFFERENT small bosses (%s)" % [k, str(rb)])
		var wv := BossRush.wave(k)
		for spec in wv:
			_expect(StageData.ENEMIES.has(String(spec[0])), "round %d: %s is not an enemy" % [k, String(spec[0])])
		_expect(k == 0 or BossRush.climb(k) > BossRush.climb(k - 1), "round %d is tougher than the one before" % k)
	var none := BossRush.finish(s, 0, 20.0)
	_expect(int(none.reward.coins) == 0 and not bool(none.new_best) and int(BossRush.best(s).n) == 0, "no round cleared: nothing, no record")
	var two := BossRush.finish(s, 2, 80.0)
	_expect(int(two.reward.coins) == 2 * BossRush.round_coins(BossRush.stage(s)) and BossRush.round_coins(30) > 0 and bool(two.new_best) and not bool(two.first) and int(BossRush.best(s).n) == 2, "two rounds: coins and a record, no milestone yet")
	var nine := BossRush.finish(s, 9, 300.0)
	_expect(bool(nine.first) and int(nine.miles) == 2 and int(BossRush.best(s).paid) == 8 and int(nine.reward.crystals) == 15 + 20 and int(nine.reward.key_u) == 2, "nine rounds: the milestones at 4 and 8 are paid at once (%s)" % str(nine.reward))
	var again := BossRush.finish(s, 9, 330.0)
	_expect(not bool(again.first) and not bool(again.new_best) and not again.reward.has("crystals"), "the same again, slower: coins only")
	var faster := BossRush.finish(s, 9, 250.0)
	_expect(bool(faster.new_best) and is_equal_approx(float(BossRush.best(s).t), 250.0), "as far but faster is the new best")
	var lapd := BossRush.finish(s, 12, 500.0)
	_expect(int(lapd.reward.get("key_e", 0)) == 1 and BossRush.next_mile(s) == 16, "a whole lap pays an Epic key; the next prize is at 16")
	var old := {"stage_unlocked": 31, "bossrush": {"n": 6, "t": 200.0, "paid": 6}}   # a save from the old Boss Rush
	_expect(BossRush.next_mile(old) == 8 and int(BossRush.finish(old, 8, 400.0).miles) == 1, "an old save carries on from where it was paid")

func _check_spin() -> void:
	var s := {"stage_unlocked": 2, "crystals": 40}
	_expect(not Spin.open(s) and Spin.why_not(s) != "", "closed before stage %d" % Spin.SPIN_FROM)
	s["stage_unlocked"] = 10
	_expect(Spin.free_ready(s) and Spin.cost(s) == 0 and Spin.left(s) == 1 + Spin.EXTRA_MAX, "open: the first spin of the day is free")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var pick := Spin.spin(s, rng)
	_expect(pick >= 0 and pick < Spin.SEGMENTS.size() and not Spin.free_ready(s) and int(s.crystals) >= 40, "a free spin lands on a wedge and costs nothing")
	var c0 := int(s.crystals)
	var p2 := Spin.spin(s, rng)
	var won2 := int(Dictionary(Spin.SEGMENTS[p2].reward).get("crystals", 0))
	_expect(int(s.crystals) == c0 - Spin.EXTRA_COST + won2, "the next one costs %d crystals" % Spin.EXTRA_COST)
	s["crystals"] = 0
	_expect(Spin.spin(s, rng) == -1, "refused without the crystals")
	s["crystals"] = 1000
	Spin.spin(s, rng)
	Spin.spin(s, rng)
	_expect(Spin.left(s) == 0 and Spin.spin(s, rng) == -1 and Spin.why_not(s) == "Back tomorrow", "four spins a day at most")
	var sum := 0.0
	for i in Spin.SEGMENTS.size():
		sum += Spin.chance(i)
	_expect(is_equal_approx(sum, 1.0), "the odds add up to 100%")
	s["spin"]["day"] = Spin.day() - 1
	_expect(Spin.free_ready(s), "a new day: the free spin is back")

func _check_contracts() -> void:
	var s := {"stage_unlocked": 3, "hero": {"selected": "rook", "owned": ["rook"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	Contracts.add(s, "rook", true, 50, 2)
	_expect(not s.has("contracts"), "closed before stage %d: nothing counted" % Contracts.CONTRACTS_FROM)
	s["stage_unlocked"] = 10
	for i in 5:
		Contracts.add(s, "rook", true, 100, 5)   # 5 wins, 500 kills, 25 abilities: past the first marks (5 / 300 / 15 since 2026-12-02)
	var l := Contracts.list(s, "rook")
	_expect(l.size() == 3 and bool(l[0].done) and bool(l[1].done) and bool(l[2].done), "5 wins, 500 kills, 25 abilities: all three first marks reached")
	_expect(Contracts.claimable(s), "something to claim")
	var got := Contracts.claim(s, "rook", "wins")
	_expect(int(got.shards.rook) == 5 and Heroes.shards(Heroes.read(s), "rook") == 5, "the wins contract pays 5 Rook shards")
	_expect(Contracts.claim(s, "rook", "wins").is_empty(), "not twice: the next mark is 15 wins")
	_expect(int(Contracts.list(s, "rook")[0].goal) == 15, "the next mark shows (15 since 2026-12-02)")
	_expect(Contracts.list(s, "frost")[0].progress == 0, "every hero has his own tally")

# HERO QUESTS (hero_quests.gd): a fight's end counts for the hero on duty only; a claim pays once and opens
# the next step; a hero you do not own cannot claim; the crystals stay small
func _check_hero_quests() -> void:
	var was_dev := DevTools.on
	DevTools.on = false
	var s := {"stage_unlocked": 3, "hero": {"selected": "rook", "owned": ["rook"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	_expect(HeroQuests.step(s, "rook") == 0 and HeroQuests.count(s, "rook", "kills") == 0, "an old save starts at zero")
	_expect(not HeroQuests.claimable(s, "rook"), "nothing to claim at zero")
	HeroQuests.add(s, "rook", {"kills": 120, "won": true, "ability": 3, "boss": true, "maxed": 1, "evolve": 0, "held": true})
	_expect(HeroQuests.count(s, "rook", "kills") == 120 and HeroQuests.count(s, "rook", "wins") == 1 and HeroQuests.count(s, "rook", "bosses") == 1
		and HeroQuests.count(s, "rook", "held") == 1 and HeroQuests.count(s, "rook", "ability") == 3, "a fight's end counts for the hero on duty")
	_expect(HeroQuests.count(s, "frost", "kills") == 0 and HeroQuests.count(s, "sparks", "wins") == 0, "only the hero on duty counts")
	HeroQuests.add(s, "rook", {"kills": 30, "won": false, "boss": true, "held": true})
	_expect(HeroQuests.count(s, "rook", "wins") == 1 and HeroQuests.count(s, "rook", "bosses") == 1 and HeroQuests.count(s, "rook", "kills") == 150, "a loss counts kills, not wins, bosses or a held base")
	_expect(HeroQuests.claimable(s, "rook") and HeroQuests.ready_count(s) == 1, "100 kills: the first step is ready")
	_expect(bool(Progress.attention(s).quests_tabs[1]), "a ready hero quest lights the Career dot")
	var c0 := int(s.get("coins", 0))
	var got := HeroQuests.claim(s, "rook")
	_expect(not got.is_empty() and int(s.coins) == c0 + int(HeroQuests.STEPS[0].reward.coins) and Heroes.shards(Heroes.read(s), "rook") == int(HeroQuests.STEPS[0].reward.shards), "the first step pays coins and Rook shards")
	_expect(HeroQuests.step(s, "rook") == 1, "the claim opens the next step")
	_expect(HeroQuests.claim(s, "rook").is_empty() and int(s.coins) == c0 + int(HeroQuests.STEPS[0].reward.coins), "pays once: the next step (5 wins) is not done")
	_expect(String(HeroQuests.entry(s, "rook", 1).state) == "live" and String(HeroQuests.entry(s, "rook", 2).state) == "next" and String(HeroQuests.entry(s, "rook", 4).state) == "later", "the ladder reads live, next, later")
	HeroQuests.add(s, "frost", {"kills": 500, "won": true})   # (a hero not owned can still be on the books, e.g. a borrowed save)
	_expect(not HeroQuests.claimable(s, "frost") and HeroQuests.claim(s, "frost").is_empty() and HeroQuests.step(s, "frost") == 0, "a locked hero cannot claim")
	_expect(String(HeroQuests.entry(s, "frost", 0).state) == "live", "a locked hero's done step stays live (not ready)")
	var crys := 0
	var sh := 0
	for st in HeroQuests.STEPS:
		crys += int(st.reward.get("crystals", 0))
		sh += int(st.reward.get("shards", 0))
	_expect(crys <= 30 and crys * Heroes.ORDER.size() <= 400, "a ladder pays at most 30 crystals (all twelve under 400)")
	_expect(sh > 0 and HeroQuests.STEPS.size() >= 8 and HeroQuests.STEPS.size() <= 12, "8-12 steps, paid in his shards")
	_expect(HeroQuests.text("kills", 2000) == "Kill 2,000 enemies", "short words")
	for k in HeroQuests.KINDS:
		_expect(HeroQuests.pic(String(k)) != null, "hero quest kind %s has a picture" % k)
	# HIS OWN QUESTS (REVIEW-hero-quests-2.md): every hero has his own kind on two steps, with words and a picture
	var mines := 0
	for st in HeroQuests.STEPS:
		mines += 1 if String(st.kind) == "mine" else 0
	_expect(mines >= 1 and mines <= 3 and HeroQuests.STEPS.size() == 10, "his own kind on one to three of the ten steps")
	var seen_k := {}
	for hid in Heroes.ORDER:
		var mk := HeroQuests.mine_kind(String(hid))
		_expect(mk != "" and HeroQuests.code(String(hid)) > 0, "%s has his own quest kind" % hid)
		_expect(HeroQuests.text(mk, 300) != mk and HeroQuests.pic(mk) != null, "%s's own kind has words and a picture" % hid)
		seen_k[mk] = true
		var lad := HeroQuests.ladder(s, String(hid))
		var own_n := 0
		var last_goal := 0
		for e in lad:
			if String(e.kind) == mk:
				own_n += 1
				_expect(int(e.goal) > last_goal, "%s's own steps grow" % hid)
				last_goal = int(e.goal)
		_expect(own_n == mines, "%s's ladder carries his own kind" % hid)
	_expect(seen_k.size() == Heroes.ORDER.size(), "twelve heroes, twelve own kinds")
	_expect(HeroQuests.text("slowed", 300) == "Slow 300 enemies", "short words for his own kind")
	HeroQuests.add(s, "frost", {"kills": 10, "won": false, "mine": 40})
	HeroQuests.add(s, "rook", {"kills": 10, "won": false, "mine": 7})
	_expect(HeroQuests.count(s, "frost", "slowed") == 40 and HeroQuests.count(s, "rook", "slowed") == 0 and HeroQuests.count(s, "rook", "shots") == 7,
		"his own kind counts for the hero on duty only")
	# an old save (no "v") keeps the step he stood on: an earned claim stays his; a new save gets his own kind
	var oq := {"hero_q": {"rook": {"step": 8, "kills": 2400}, "frost": {"step": 4, "maxed": 3}, "nyx": {"step": 3}}}
	_expect(String(HeroQuests.entry(oq, "rook", 8).kind) == "kills" and int(HeroQuests.entry(oq, "rook", 8).goal) == 2000
		and String(HeroQuests.entry(oq, "frost", 4).kind) == "maxed" and String(HeroQuests.entry(oq, "nyx", 4).kind) == "crits"
		and String(HeroQuests.entry(oq, "rook", 4).kind) == "shots", "an old save keeps the old quest on the step it stood on, only that one")
	_expect(int(oq.hero_q.get("v", 0)) == HeroQuests.V, "the old save is marked once")
	var nq := {"hero_q": {"v": HeroQuests.V, "rook": {"step": 8, "kills": 2400}}}
	_expect(String(HeroQuests.entry(nq, "rook", 8).kind) == "shots", "a new save's step 9 is his own kind")
	_expect(bool(load("res://store.gd").REAL_MONEY) == BuildInfo.REAL_PURCHASES, "the Store's crystal packs follow BuildInfo.REAL_PURCHASES")
	DevTools.on = was_dev

# the HUD card row and the card pick share one lookup (battle card_tex_of): no card, evolution, bond
# or base card may come back without a picture (an empty square in the row)
func _check_card_pics() -> void:
	var B = load("res://battle.gd")
	var ids: Array = Cards.CARDS.keys() + Cards.FUSIONS.keys() + Cards.BONDS.keys()
	for id in ids:
		_expect(B.card_tex_of(id) != null, "the card %s has a picture for the HUD row" % id)
	for id in Cards.BONDS:
		_expect(B.card_pic_path(id) in ["res://cards/pic_%s.png" % id, "res://base/bld_%s.png" % String(Cards.BONDS[id].building)], "the bond %s shows its own emblem, or its building" % id)
	for id in Cards.CARDS:
		if Cards.CARDS[id].get("bcard", false):
			_expect(B.card_pic_path(id) != "", "the base card %s has a painted picture" % id)
	for id in Cards.FUSIONS:
		_expect(B.card_pic_path(id) != "", "the evolution %s shows its own picture or the card it grew from" % id)

func _check_base_cards() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var seen := {}
	for i in 200:
		for id in Cards.draw({}, 3, rng, 99, false, [], "rook", 0):
			seen[id] = true
	for id in seen:
		_expect(not Cards.CARDS[id].has("building"), "no base card without its building (%s)" % id)
	seen = {}
	for i in 300:
		for id in Cards.draw({}, 3, rng, 99, false, ["armory", "*pulse"], "rook", 0):
			seen[id] = true
	_expect(seen.has("full_magazine") and seen.has("core_overload") and not seen.has("reflective_barrier"), "with the Armory and the Core Pulse: their cards, not the Shield Generator's")
	var two := 0   # base cards: taken once, from in-fight level 4, never two in one pick
	var early_b := 0
	for i in 300:
		var nb := 0
		for id in Cards.draw({}, 3, rng, 99, false, ["armory", "medbay", "radar", "reactor"], "rook", 0):
			if Cards.CARDS[id].get("bcard", false):
				nb += 1
		if nb > 1:
			two += 1
		for id in Cards.draw({}, 3, rng, 3, false, ["armory", "medbay", "radar", "reactor"], "rook", 0):
			if Cards.CARDS[id].get("bcard", false):
				early_b += 1
	_expect(two == 0 and early_b == 0, "base cards: one a pick at most (%d), none before in-fight level 4 (%d)" % [two, early_b])
	for bid in Base.ORDER:
		var n_b := 0
		for id in Cards.CARDS:
			if Cards.CARDS[id].get("bcard", false) and String(Cards.CARDS[id].building) == String(bid) and int(Cards.CARDS[id].max) == 1:
				n_b += 1
		_expect(n_b == 1, "building %s has exactly one base card" % bid)
	# BONDS: one per building, a real five-level attack card, offered only with the building and three levels
	for bid in Base.ORDER:
		var n_bond := 0
		for id in Cards.BONDS:
			if String(Cards.BONDS[id].building) == String(bid):
				n_bond += 1
				_expect(Cards.CARDS.has(String(Cards.BONDS[id].card)) and int(Cards.CARDS[String(Cards.BONDS[id].card)].max) >= Cards.BOND_AT and Cards.is_evo(id) and ResourceLoader.exists(String(Cards.def(id).pic)), "bond %s: a real paired card and a picture" % id)
		_expect(n_bond == 1, "building %s has exactly one bond" % bid)
	_expect(Cards.bonds_open({"split_shot": 3}, ["medbay"]) == ["mending_volley"] and Cards.bonds_open({"split_shot": 2}, ["medbay"]).is_empty() and Cards.bonds_open({"split_shot": 5}, ["armory"]).is_empty() and Cards.bonds_open({"split_shot": 3, "mending_volley": 1}, ["medbay"]).is_empty(), "a bond needs its building, three levels of its card, and is taken once")
	_expect(Cards.bond_of("split_shot", {}, ["medbay"]) == "mending_volley" and Cards.bond_of("split_shot", {}, ["armory"]) == "" and Cards.bond_of("heavy_bolts", {}, ["medbay"]) == "", "the hint on a card: only the pair of a building that stands")
	for dead in ["turret_overclock", "sentry_ricochet", "flak_shrapnel"]:
		_expect(not Cards.CARDS.has(dead), "the turret card %s is gone" % dead)

func _check_welcome() -> void:
	var now := int(Time.get_unix_time_from_system())
	var s := {"stage_unlocked": 20, "coins": 0}
	_expect(Welcome.check(s).is_empty() and int(s.last_seen) >= now, "the first visit only stamps the time")
	s["last_seen"] = now - 3600
	_expect(Welcome.check(s).is_empty(), "an hour away: nothing")
	s["last_seen"] = now - 6 * 3600
	var a := Welcome.check(s)
	_expect(a.is_empty() and int(s.coins) == 0, "six hours away: nothing (no sheet since 2026-12-05, no gift yet)")
	s["last_seen"] = now - 2 * 86400
	var b := Welcome.check(s)
	_expect(int(Dictionary(b.gift).get("coins", 0)) == 600 and int(s.coins) == 600, "two days away: two days of gift, granted")
	_expect(int(Welcome.gift_for(30 * 86400).coins) == 900, "the gift stops at three days")
	s = {"stage_unlocked": 2, "last_seen": now - 86400}
	_expect(Welcome.check(s).is_empty(), "not for a player still in the first stages")

func _check_deals() -> void:
	for dday in range(100, 130):
		var t := Deals.today(dday)
		_expect(t.size() == 3 and String(t[0].id) != String(t[1].id) and String(t[2].cur) == "coins" and String(t[0].cur) == "crystals", "day %d: two different crystal deals and a coin deal" % dday)
	for p in Deals.POOL:
		_expect(int(p.cost) < int(p.was) and Deals.off_percent(p) >= 30, "%s is at least 30%% off" % String(p.id))
	var s := {"stage_unlocked": 3, "crystals": 1000, "coins": 100000}
	var first: Dictionary = Deals.today()[0]
	_expect(Deals.buy(s, String(first.id)) != "", "closed before stage %d" % Deals.DEALS_FROM)
	s["stage_unlocked"] = 20
	_expect(Deals.buy(s, String(first.id)) == "" and int(s.crystals) == 1000 - int(first.cost), "bought: the price is paid")
	_expect(Deals.buy(s, String(first.id)) == "Bought today", "once a day")
	_expect(Deals.buy(s, "no_such") == "Not on offer today", "only today's three")
	s["deals"]["day"] = Deals.day() - 1
	_expect(Deals.bought(s).is_empty(), "a new day: all three back")
	# SWEEP 2026-12-02: every deal comes round (the coin deal was always the Plasma Cells, the two crystal deals always
	# neighbours in POOL), the same three on every phone on a day, never the same goods twice in one day
	var seen := {}
	var pairs := {}
	var coin_ids := {}
	var same_goods := 0
	for dday in range(20000, 20060):
		var t := Deals.today(dday)
		for x in t:
			seen[String(x.id)] = true
		pairs["%s+%s" % [String(t[0].id), String(t[1].id)]] = true
		coin_ids[String(t[2].id)] = true
		if Dictionary(t[2].give) == Dictionary(t[0].give) or Dictionary(t[2].give) == Dictionary(t[1].give):
			same_goods += 1
		_expect(Deals.today(dday) == t, "day %d: the same three every time it is asked" % dday)
	_expect(seen.size() == Deals.POOL.size(), "in 60 days every deal comes up (%d of %d)" % [seen.size(), Deals.POOL.size()])
	_expect(pairs.size() >= 12 and coin_ids.size() == 3 and same_goods == 0, "the crystal pairs change (%d kinds), all three coin deals show (%d), never the same goods twice a day (%d)" % [pairs.size(), coin_ids.size(), same_goods])
	# the Season XP deal is not sold while it would pay nothing: the season track shut (the deals open earlier) or full
	var sx: Dictionary = {}
	for p in Deals.POOL:
		if Dictionary(p.give).has("season_xp"):
			sx = p
	var s_shut := {"stage_unlocked": Season.SEASON_FROM, "crystals": 1000}
	_expect(Deals.open(s_shut) and not Season.open(s_shut) and Deals.locked(s_shut, sx) != "" and Deals.why_not(s_shut, sx) == Deals.locked(s_shut, sx), "Season XP is not sold before the season opens (%s)" % Deals.why_not(s_shut, sx))
	var s_on := {"stage_unlocked": Season.SEASON_FROM + 1, "crystals": 1000}
	_expect(Deals.why_not(s_on, sx) == "", "... and is once it is")
	s_on["season"] = {"n": Season.number(), "xp": Season.TIERS * Season.TIER_XP}
	_expect(Deals.why_not(s_on, sx) != "" and Deals.why_not(s_on, Deals.POOL[0]) == "", "... nor once every tier is reached (the other deals still are)")

# the Campaign: story notes open with progress, star chests at 10 / 20 / 30 stars a planet
func _check_campaign() -> void:
	_expect(Campaign.STORY.size() == StageData.AREAS.size(), "a story chapter per planet")
	for a in Campaign.STORY.size():
		_expect(Campaign.STORY[a].size() == 3, "planet %d has three notes" % (a + 1))
		for n in Campaign.STORY[a]:
			_expect(String(n.title) != "" and String(n.text).length() > 40 and String(n.text).length() < 260, "planet %d note '%s' is a short message" % [a + 1, n.title])
	var s := {"stage_unlocked": 1, "coins": 0, "crystals": 0}
	_expect(Campaign.note_open(s, 0, 0) and not Campaign.note_open(s, 0, 1) and not Campaign.note_open(s, 1, 0), "a new player has the first note only")
	_expect(Campaign.unread(s) == [0, 0], "and it is unread (%s)" % str(Campaign.unread(s)))
	Campaign.mark_read(s, 0, 0)
	_expect(Campaign.unread(s).is_empty() and not Campaign.waiting(s), "read: nothing waits")
	s["stage_unlocked"] = 11
	_expect(Campaign.note_open(s, 0, 2) and Campaign.note_open(s, 1, 0) and not Campaign.note_open(s, 1, 1), "after the first boss: its closing note and planet 2's opening")
	_expect(Campaign.unread(s) == [1, 0], "the newest unread comes first (%s)" % str(Campaign.unread(s)))
	var st := {}
	for i in range(1, 8):
		st[str(i)] = 3
	s["stars"] = st
	_expect(Campaign.planet_stars(s, 0) == 21 and Campaign.planet_stars(s, 1) == 0, "21 stars on planet 1")
	_expect(Campaign.chests_earned(s, 0) == 2 and Campaign.chest_ready(s, 0) and Campaign.next_mark(s, 0) == 10, "two chests earned")
	var r1 := Campaign.claim(s, 0)
	var r2 := Campaign.claim(s, 0)
	_expect(int(r1.get("crystals", 0)) == int(Campaign.CHEST_CRYSTALS[0]) and int(r2.get("crystals", 0)) == int(Campaign.CHEST_CRYSTALS[1]) and int(r2.get("key_u", 0)) == 2, "they pay in order")
	_expect(int(s.crystals) == int(Campaign.CHEST_CRYSTALS[0]) + int(Campaign.CHEST_CRYSTALS[1]) and int(s.coins) == 1200, "and the wallet has it (%s coins, %s crystals)" % [str(s.coins), str(s.crystals)])
	_expect(Campaign.claim(s, 0).is_empty() and Campaign.next_mark(s, 0) == 30 and not Campaign.chest_ready(s, 0), "the third waits for 30 stars")
	_expect(int(Campaign.chest_reward(5, 2).coins) > int(Campaign.chest_reward(0, 2).coins), "later planets pay more")

# Field works: the base built up during an Expedition (Runs.UPGRADES)
func _check_works() -> void:
	for sd in [3, 77, 1234, 99999]:
		var run := Runs.new_run(0, sd)
		var works_n := 0   # (three lanes, 2026-11-27: a Field works stands in the danger lane, often one in the standard lane too)
		for row in Runs.rows(run):
			for p in row:
				works_n += 1 if String(p.k) == "works" else 0
		_expect(works_n <= 4, "seed %d: the map holds %d Field works" % [sd, works_n])
		run["step"] = 2
		var offers := Runs.works_offers(run)
		_expect(offers.size() == 3 and offers == Runs.works_offers(run), "three offers, the same each time asked")
		run["node"] = "works"   # (landed on it)
		Runs.take_works(run, String(offers[0]))
		_expect(Runs.boost(run, String(offers[0])) == 1 and int(run.step) == 3, "taking one builds it and moves on")
	var r2 := Runs.new_run(0, 5)
	for i in 5:
		r2["node"] = "works"
		Runs.take_works(r2, "guns")
	_expect(Runs.boost(r2, "guns") == Runs.UPGRADE_MAX, "an upgrade stops at %d" % Runs.UPGRADE_MAX)
	_expect(not Runs.works_offers(r2).has("guns"), "and is no longer offered")
	var sh := Runs.new_run(1, 1)
	sh["fams"] = [0, 0, 0]
	var hp_a := Runs.step_hp(sh)
	sh["stage"] = 1
	_expect(is_equal_approx(hp_a, Runs.RUN_HP * Runs.FIRST_HP) and Runs.step_hp(sh) > hp_a * 1.3, "each stage of an expedition is tougher than the one before, by multiplying")

# THE MAGMA WORLD family (Luna, 2026-11-10): planet 3
func _check_magma() -> void:
	for id in StageData.MAGMA:
		_expect(StageData.ENEMIES.has(id) and String(StageData.ENEMIES[id].get("family", "")) == "magma", "magma %s in the enemy table" % id)
		_expect(ResourceLoader.exists("res://enemies/magma/%s_whole.png" % id) and EnemyRig.is_machine(id), "magma %s: whole picture + rig entry" % id)
		_expect(Codex.enemy_tex(id) != null, "magma %s has a Collection picture" % id)
	for id in ["cinder", "crust", "spitfire", "comet", "smelter", "caldera"]:
		_expect(ResourceLoader.exists("res://enemies/parts/%s_chunk_0.png" % id), "magma %s: death chunks" % id)
	for p in ["cinder_body", "cinder_wing", "crust_body", "crust_plate_l", "crust_plate_r", "spitfire_body", "spitfire_sac_full", "spitfire_sac_empty", "comet_body", "comet_flame", "smelter_mouth_open", "caldera_body", "caldera_arm_l", "caldera_arm_r", "caldera_vent_open"]:
		_expect(ResourceLoader.exists("res://enemies/magma/%s.png" % p), "magma piece %s" % p)
	_expect(StageData.boss_id(25, true) == "smelter" and StageData.boss_id(30, false) == "caldera" and StageData.is_boss("smelter") and StageData.is_boss("caldera"), "planet 3: the Smelter at 25, the Caldera Queen at 30")
	var count := func(stage: int) -> Dictionary:
		var out := {}
		for w in StageData.waves(stage):
			for spec in w:
				out[spec[0]] = int(out.get(spec[0], 0)) + int(spec[1])
		return out
	var c20: Dictionary = count.call(20)
	var c21: Dictionary = count.call(21)
	var c25: Dictionary = count.call(25)
	var c30: Dictionary = count.call(30)
	var c45: Dictionary = count.call(45)
	_expect(not c20.has("cinder"), "stage 20: no Magma creatures yet")
	_expect(c21.has("cinder") and c21.has("crust") and not c21.has("scout") and c21.has("mite") and not c21.has("spitfire") and not c21.has("comet"), "stage 21: Cinder Flies and Crust Backs beside the fading machines, no bugs (got %s)" % str(c21.keys()))
	_expect(c25.has("spitfire") and c25.has("comet") and c25.has("smelter") and not c25.has("hive_mother"), "stage 25: Spitfires, the first Comets, the Smelter (got %s)" % str(c25.keys()))
	_expect(c30.has("caldera") and int(c30.get("cinder", 0)) > int(c30.get("scout", 0)), "stage 30: the Caldera Queen, more Cinder Flies than Scouts (got %s)" % str(c30))
	_expect(not c45.has("cinder") and not c45.has("mite") and not c45.has("scout"), "stage 45: only its own family (one family a planet)")
	var tot := func(c: Dictionary) -> int:
		var n := 0
		for k in c:
			n += int(c[k])
		return n
	print("  stage 25 mix: %s (%d)   stage 30 mix: %s (%d)" % [str(c25), tot.call(c25), str(c30), tot.call(c30)])

# THE CRYSTAL WORLD family (Luna, 2026-11-26): planet 4. Some pictures arrive later (chunk rows,
# the Monolith's open core): those are checked only for "the game does not need them".
func _check_crystal() -> void:
	for id in StageData.CRYSTAL:
		_expect(StageData.ENEMIES.has(id) and String(StageData.ENEMIES[id].get("family", "")) == "crystal", "crystal %s in the enemy table" % id)
		_expect(ResourceLoader.exists("res://enemies/crystal/%s_whole.png" % id) and EnemyRig.is_machine(id), "crystal %s: whole picture + rig entry" % id)
		_expect(Codex.enemy_tex(id) != null, "crystal %s has a Collection picture" % id)
		_expect(ResourceLoader.exists(StageIntel.pic_path(id)), "crystal %s has a stage-intel picture" % id)
	for id in ["sliver", "geode"]:
		_expect(ResourceLoader.exists("res://enemies/parts/%s_chunk_0.png" % id), "crystal %s: death chunks" % id)
	for id in ["lancer", "spike", "refractor", "monolith"]:   # no chunk row yet: the shards are cut from the body picture
		_expect(ResourceLoader.exists("res://enemies/parts/%s_chunk_0.png" % id) or ResourceLoader.exists("res://enemies/crystal/%s_body.png" % id), "crystal %s: chunks or a body to cut them from" % id)
	for p in ["sliver_body", "sliver_fin", "geode_body", "geode_shell_l", "geode_shell_r", "lancer_body", "lancer_bud_full", "lancer_bud_empty", "spike_body", "spike_trail", "refractor_body", "refractor_ring", "refractor_plate", "refractor_core_open", "monolith_body", "monolith_arm_l", "monolith_arm_r"]:
		_expect(ResourceLoader.exists("res://enemies/crystal/%s.png" % p), "crystal piece %s" % p)
	for id in StageData.CRYSTAL:   # the rig's picture sizes are the cut pictures' sizes
		var wt: Texture2D = load("res://enemies/crystal/%s_whole.png" % id)
		_expect(wt != null and (wt.get_size() - Vector2(EnemyRig.MACHINES[id].whole)).length() < 3.0, "crystal %s: the rig knows its picture size" % id)
	_expect(StageData.boss_id(35, true) == "refractor" and StageData.boss_id(40, false) == "monolith" and StageData.is_boss("refractor") and StageData.is_boss("monolith"), "planet 4: the Refractor at 35, the Monolith Queen at 40")
	_expect(StageData.boss_id(30, false) == "caldera" and StageData.boss_id(5, true) == "thornwing", "planets 3 and 1 keep their bosses")
	var count := func(stage: int) -> Dictionary:
		var out := {}
		for w in StageData.waves(stage):
			for spec in w:
				out[spec[0]] = int(out.get(spec[0], 0)) + int(spec[1])
		return out
	var tot := func(c: Dictionary) -> int:
		var n := 0
		for k in c:
			n += int(c[k])
		return n
	var c30: Dictionary = count.call(30)
	var c31: Dictionary = count.call(31)
	var c35: Dictionary = count.call(35)
	var c40: Dictionary = count.call(40)
	var c45: Dictionary = count.call(45)
	var none := true
	for id in StageData.CRYSTAL:
		none = none and not c30.has(id)
	_expect(none, "stage 30: no Crystal creatures yet")
	_expect(c31.has("sliver") and c31.has("geode") and not c31.has("scout") and not c31.has("mite") and c31.has("cinder") and not c31.has("lancer") and not c31.has("spike"), "stage 31: Slivers and Geodes beside the fading Magma family only (got %s)" % str(c31.keys()))
	_expect(c35.has("lancer") and c35.has("spike") and c35.has("refractor") and not c35.has("hive_mother") and not c35.has("smelter"), "stage 35: Lancers, the first Daggers, the Refractor (got %s)" % str(c35.keys()))
	_expect(c40.has("monolith") and int(c40.get("sliver", 0)) > int(c40.get("scout", 0)), "stage 40: the Monolith Queen, more Slivers than Scouts (got %s)" % str(c40))
	_expect(not c45.has("sliver") and not c45.has("cinder"), "stage 45: the older families are gone")
	# the same number of enemies as before the family came: it takes shares, it adds nothing
	for st in [31, 35, 40, 45]:
		var c: Dictionary = count.call(st)
		var n4 := 0
		for id in StageData.CRYSTAL:
			n4 += int(c.get(id, 0))
		print("  stage %d: %d enemies, %d of them crystal" % [st, tot.call(c), n4])
	_expect(BossRush.bosses().has("monolith") and BossRush.bosses().has("refractor"), "Boss Rush lines up the Refractor and the Monolith Queen (%s)" % str(BossRush.bosses()))

# THE PLASMA STORM family (Luna, 2026-11-26): planet 5.
func _check_plasma() -> void:
	for id in StageData.PLASMA:
		_expect(StageData.ENEMIES.has(id) and String(StageData.ENEMIES[id].get("family", "")) == "plasma", "plasma %s in the enemy table" % id)
		_expect(ResourceLoader.exists("res://enemies/plasma/%s_whole.png" % id) and EnemyRig.is_machine(id), "plasma %s: whole picture + rig entry" % id)
		_expect(Codex.enemy_tex(id) != null, "plasma %s has a Collection picture" % id)
		_expect(ResourceLoader.exists(StageIntel.pic_path(id)), "plasma %s has a stage-intel picture" % id)
	for id in ["mote", "nimbus", "arcer", "flash", "tempest", "stormheart"]:
		_expect(ResourceLoader.exists("res://enemies/parts/%s_chunk_0.png" % id), "plasma %s: death chunks" % id)
	for p in ["mote_body", "mote_fin", "nimbus_body", "nimbus_shell_l", "nimbus_shell_r", "arcer_body", "arcer_sac_full", "arcer_sac_empty", "flash_body", "flash_trail", "tempest_body", "tempest_plate", "tempest_eye_open", "stormheart_body", "stormheart_arm_l", "stormheart_arm_r", "stormheart_cage_open"]:
		_expect(ResourceLoader.exists("res://enemies/plasma/%s.png" % p), "plasma piece %s" % p)
	for id in StageData.PLASMA:   # the rig's picture sizes are the cut pictures' sizes
		var wt: Texture2D = load("res://enemies/plasma/%s_whole.png" % id)
		_expect(wt != null and (wt.get_size() - Vector2(EnemyRig.MACHINES[id].whole)).length() < 3.0, "plasma %s: the rig knows its picture size" % id)
	_expect(StageData.boss_id(45, true) == "tempest" and StageData.boss_id(50, false) == "stormheart" and StageData.is_boss("tempest") and StageData.is_boss("stormheart"), "planet 5: the Tempest at 45, the Stormheart at 50")
	_expect(StageData.boss_id(40, false) == "monolith" and StageData.boss_id(5, true) == "thornwing", "planets 4 and 1 keep their bosses")
	_expect(String(StageData.ENEMIES.arcer.shot) == "arc" and String(preload("res://battle.gd").BOSS_SHOT.stormheart) == "arc", "the Arc Caster and the Stormheart throw arcs")
	var count := func(stage: int) -> Dictionary:
		var out := {}
		for w in StageData.waves(stage):
			for spec in w:
				out[spec[0]] = int(out.get(spec[0], 0)) + int(spec[1])
		return out
	var tot := func(c: Dictionary) -> int:
		var n := 0
		for k in c:
			n += int(c[k])
		return n
	var c40: Dictionary = count.call(40)
	var c41: Dictionary = count.call(41)
	var c45: Dictionary = count.call(45)
	var c50: Dictionary = count.call(50)
	var c54: Dictionary = count.call(54)
	var c55: Dictionary = count.call(55)
	var none := true
	for id in StageData.PLASMA:
		none = none and not c40.has(id)
	_expect(none, "stage 40: no Plasma creatures yet")
	_expect(c41.has("mote") and c41.has("nimbus") and not c41.has("scout") and not c41.has("mite") and not c41.has("cinder") and c41.has("sliver") and not c41.has("arcer") and not c41.has("flash"), "stage 41: Spark Motes and Nimbus beside the fading Crystal family only (got %s)" % str(c41.keys()))
	_expect(c45.has("arcer") and c45.has("flash") and c45.has("tempest") and not c45.has("hive_mother"), "stage 45: Arc Casters, the first Flashes, the Tempest (got %s)" % str(c45.keys()))
	_expect(c50.has("stormheart") and int(c50.get("mote", 0)) > int(c50.get("scout", 0)), "stage 50: the Stormheart, more Spark Motes than Scouts (got %s)" % str(c50))
	_expect(c54.has("overseer"), "stage 54: the planet s mini-boss halfway through (got %s)" % str(c54.keys()))
	_expect(not c55.has("mote") and not c55.has("sliver") and not c55.has("cinder") and not c55.has("mite") and not c55.has("scout"), "stage 55: only the Sentinel family")
	# the same number of enemies as before the family came: it takes shares, it adds nothing
	for st in [41, 45, 50, 55]:
		var c: Dictionary = count.call(st)
		var n5 := 0
		for id in StageData.PLASMA:
			n5 += int(c.get(id, 0))
		StageData.PLASMA_ON = false
		var before: int = tot.call(count.call(st))
		StageData.PLASMA_ON = true
		_expect(before == tot.call(c), "stage %d: as many enemies with the Plasma family as without (%d / %d)" % [st, tot.call(c), before])
		print("  stage %d: %d enemies, %d of them plasma" % [st, tot.call(c), n5])

# Hints: the small one-line first-time pointers
func _check_hints() -> void:
	for id in Hints.HINTS:
		var h: Dictionary = Hints.HINTS[id]
		_expect(String(h.title) != "" and String(h.title).length() <= 22 and String(h.text).length() >= 20 and String(h.text).length() <= 100, "hint %s: a short name and one line (%d chars)" % [id, String(h.text).length()])
	var s := {}
	_expect(Hints.next(s, ["nope", "base", "research"]) == "base", "the first known unseen hint comes up")
	Hints.mark(s, "base")
	_expect(Hints.next(s, ["base", "research"]) == "research" and Hints.seen(s, "base"), "a hint shows once")
	Hints.mark(s, "research")
	_expect(Hints.next(s, ["base", "research"]) == "", "nothing left: nothing shows")
	s["hints_on"] = false
	_expect(Hints.next(s, ["spin"]) == "", "switched off in Settings: none")

# THE PLAIN FORGE AND THE ELEMENTS GUIDE (2026-12-02, REVIEW-crafting-elements.md): merging keeps the reserve of
# the next weapon levels and the gold button says what it does; Craft opens on what the hero is short of; the
# first-time guides start on the real controls; the Elements explainer lists the six. Writes a test save (its own
# folder: override.cfg) and puts the one that was there back.
func _check_forge_guide() -> void:
	for id in Hints.TOURS:
		var steps: Array = Hints.TOURS[id]
		_expect(steps.size() >= 1 and steps.size() <= 4, "guide %s: 1-4 steps" % String(id))
		for st in steps:
			_expect(String(st.title).length() <= 16 and String(st.text).length() <= 112 and Hints._step_pic(String(st.pic), {}) != null, "guide %s: a short title, one short line (%d), a picture: %s" % [String(id), String(st.text).length(), String(st.title)])
	_expect(not Hints.tour_due({"hints": ["elements"]}, "elements") and Hints.tour_due({}, "elements") and not Hints.tour_due({"hints_on": false}, "elements"), "a guide shows once, and not with hints off")
	var keep := Progress.read()
	var cls := Arsenal.first("rook")
	var s := {"hints": ["forge_merge", "forge_craft", "elements", "hero_element"], "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "parts": {"alloy": 600, "cell": 80, "core": 0}, "materials": {"barrel": 10, "suitpatch": 10},
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 20}, "tiers": {"rook": 2}},
		"arsenal": {"rook": {"owned": [cls], "equipped": cls, "levels": {cls: 12}}},
		"base": {"slots": ["shield_gen", "armory", "", ""], "levels": {"shield_gen": 9, "armory": 8}}}   # (build step 3: Merge follows the building to level next, the Armory at Lv.8)
	Progress.write(s)
	var fg: Control = load("res://forge.tscn").instantiate()
	root.add_child(fg)
	await process_frame
	await process_frame
	_expect(String(fg._bt.get("id", "")) == "armory" and int(fg._bt.get("lv", 0)) == 8, "Forge: Merge follows the lowest building on the base (%s)" % str(fg._bt))
	var res: Dictionary = fg._reserve()
	var want := {"alloy": 0, "cell": 0}
	for l in range(8, mini(8 + int(fg.RESERVE_LEVELS), Base.MAX_LEVEL)):
		var nd := Base.level_parts(l)
		want.alloy += int(nd.get("alloy", 0))
		want.cell += int(nd.get("cell", 0))
	_expect(int(res.alloy) == int(want.alloy) and int(res.cell) == int(want.cell), "Forge: merging keeps what the next building levels ask for (%s, want %s)" % [str(res), str(want)])
	var spare: int = maxi(0, 600 - int(want.alloy)) / 3 + maxi(0, 80 - int(want.cell)) / 3
	var lv12 := Base.level_parts(8)   # no Cores held: the gold button first makes the Core Lv.8 -> 9 asks for, from Cells it does not need
	var cores := mini(int(lv12.get("core", 0)), (80 - int(lv12.get("cell", 0))) / 3)
	_expect(cores >= 1, "Forge test: the building level asks for a Core")
	_expect(fg._plan() == {"cell": cores} and String(fg._go_title.text) == fg._go_words({"cell": cores}) and String(fg._go_title.text).begins_with("MAKE ") and String(fg._go_title.text).contains("CORE") and not fg._go_btn.disabled, "Forge: the empty forge's gold button makes the Cores the next level is short of, and says so (%s, %s)" % [str(fg._plan()), fg._go_title.text])
	fg._disp["core"] = 9
	fg._paint()
	_expect(int(fg._spare_left()) == spare and fg._plan_sets(fg._plan()) == spare and String(fg._go_title.text) == fg._go_words(fg._plan()) and not String(fg._go_title.text).contains("INTO"), "Forge: nothing short: it merges every spare set beyond the reserve and says so (%s)" % fg._go_title.text)
	fg._add_all()
	_expect(spare > 0 and 600 - int(fg._in.get("alloy", 0)) >= int(want.alloy) and 80 - int(fg._in.get("cell", 0)) >= int(want.cell), "Forge: All spare leaves the reserve on the shelf")
	fg._clear_forge()
	# (review of 2026-12-02) "Keeps" never more than he holds; a shortage merging cannot fill says what is missing
	var d0: Dictionary = fg._disp.duplicate()
	fg._disp["alloy"] = 10
	fg._disp["cell"] = 2
	fg._disp["core"] = 0
	_expect(String(fg._keep_text()).begins_with("Keeps all your Alloy and Cells") and String(fg._short_text()).contains("short of"), "Forge: a small pile is kept whole, and the shortage is named (%s / %s)" % [fg._keep_text(), fg._short_text()])
	fg._disp = d0
	fg._paint()
	# the guide: no plain hint on top of it; seen only once its last step shows
	var s2 := Progress.read()
	(s2.hints as Array).erase("forge_merge")
	Progress.write(s2)
	fg._guide(true)
	_expect(Hints.tour_on(fg) != null and Hints.show(fg, ["base"]) == "" and not Hints.seen(Progress.read(), "forge_merge"), "Forge: a guide playing blocks a plain hint and is not marked seen at its start")
	await Hints.dbg_advance(fg, Hints.TOURS["forge_merge"].size() - 1)
	_expect(Hints.seen(Progress.read(), "forge_merge") and Hints.tour_on(fg) != null, "Forge: the guide is marked seen at its last step")
	await Hints.dbg_advance(fg, 1)
	await process_frame
	fg._guide(true)
	var lay := Hints.tour_on(fg)
	_expect(lay != null and Hints.dbg_step(fg) == "TourCard0" and (lay.get_child(0) as Hints.TourPointer).target == fg._box, "Forge: the Merge guide starts on the forge itself")
	if lay != null:
		lay.free()
		fg.remove_meta("tour")
	fg._set_tab(1)
	var sn: Dictionary = Heroes.star_need(Heroes.read(s), "rook").get("mats", {})
	var ess := Materials.essence_of(Heroes.element_of("rook"))
	if sn.has(ess):
		_expect(String(fg._recipe) == "essence" and String(fg._el) == Heroes.element_of("rook") and (fg._tiles["essence"].need as Control).visible, "Forge: Craft opens on the essence his next star needs, in his element, tagged NEED (%s %s)" % [fg._recipe, fg._el])
	_expect(fg._need_box.get_child_count() > 0, "Forge: the need strip is filled")
	fg.queue_free()
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	ElementsChart.show(host, 25, 1)   # (the old "All elements" tab: the Field Guide's Elements tab since 2026-12-07)
	var list := host.find_child("ElementList", true, false)
	var tg := ElementsChart._tour_targets(host)
	_expect(list != null and list.get_child_count() == Heroes.ELEMENTS.size() and tg.has("duty") and tg.has("essence") and tg.has("list"), "Elements explainer: six rows, the hero on duty ringed, the guide's targets found")
	for el in Heroes.ELEMENTS:
		_expect(ElementsChart.planet_weak_to(String(el)) >= 0, "Elements: %s is strong on one planet" % String(el))
	host.queue_free()
	# 2026-12-02 audit: a guide on a sheet_frame layer stays visible (the layer's SheetDrag node is named "SheetDrag"
	# and used to hide every such guide), and hides when a real sheet opens over it
	var h2 := Control.new()
	h2.size = Vector2(480, 960)
	root.add_child(h2)
	var fr2 := UIKit.sheet_frame(h2)
	var tl := Control.new()
	(fr2.layer as Control).add_child(tl)
	var tp := Hints.TourPointer.new()
	tl.add_child(tp)
	tp._process(0.0)
	_expect(tl.visible, "a first-time guide on a sheet is not hidden by the sheet's own drag handler")
	var over := Control.new()
	over.name = "OtherSheet"
	(fr2.layer as Control).add_child(over)
	tp._scan_t = 0.0
	tp._process(0.0)
	_expect(not tl.visible, "a first-time guide hides while a sheet is open over it")
	h2.queue_free()
	# 2026-12-02 perf: SaveIO.read hands out copies of one parse: a change to one copy never shows in the next
	var c1 := Progress.read()
	c1["smoke_cache_probe"] = 1
	var c2 := Progress.read()
	_expect(not c2.has("smoke_cache_probe") and c2.hash() == Progress.read().hash(), "SaveIO.read: each read is its own copy, the same as the last")
	Progress.write(keep)
	await create_timer(0.8).timeout   # (the page, the sheet and the timers they started are gone before the smoke quits)
	await process_frame

# the Store after the dev265 playtest: chests give a set, stage offers, the event store
func _check_store2() -> void:
	var STORE = load("res://store.gd")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var s := {"coins": 0, "crystals": 1000, "selected_stage": 12, "stage_unlocked": 13, "materials": {"key_e": 1}}
	for tier in ["u", "e", "l"]:
		var c0 := int(s.coins)
		var r: Dictionary = STORE.chest_open_in(s, tier, "key" if tier == "e" else "crystals", rng)   # (the Epic Pod opens with its Keycard only)
		var items: Array = r.get("items", [])
		_expect(not r.has("why") and items.size() >= 1 + int(STORE.KEY_CHESTS[tier].extra_n), "chest %s gives a set of items (%d)" % [tier, items.size()])
		var best := "common"
		var coin_sum := 0
		for it in items:
			if ChestReveal.RANK.find(String(it.rarity)) > ChestReveal.RANK.find(best):
				best = String(it.rarity)
			if String(it.k) == "coins":
				coin_sum += int(it.n)
			_expect(ChestReveal.icon_of(it) != null and ChestReveal.name_of(it) != "", "chest %s item %s has a picture and a name" % [tier, str(it.k)])
		_expect(best == {"u": "uncommon", "e": "epic", "l": "legendary"}[tier], "chest %s: its best item wears the chest's rarity (%s)" % [tier, best])
		_expect(int(s.coins) - c0 == coin_sum, "chest %s: the coins on the cards are the coins paid (%d = %d)" % [tier, int(s.coins) - c0, coin_sum])
	_expect(ChestReveal.merged([{"k": "coins", "n": 100, "rarity": "common"}, {"k": "coins", "n": 50, "rarity": "common"}, {"k": "core", "n": 1, "rarity": "epic"}]).size() == 2, "the same kind folds into one card")
	# a pod's extra coins and its main coins are ONE card before the deal (phone note 2026-12-02: two coin tiles, both "Now 3072")
	var fd := ChestReveal.fold(Rewards.items({"items": [{"k": "coins", "n": 400, "rarity": "common"}, {"k": "alloy", "n": 2, "rarity": "common"}, {"k": "coins", "n": 600, "rarity": "uncommon"}, {"k": "gear", "n": 1, "rarity": "rare", "gear": {}}, {"k": "gear", "n": 1, "rarity": "rare", "gear": {}}]}))
	var fcoins: Array = fd.filter(func(it): return String(it.k) == "coins")
	_expect(fd.size() == 4 and fcoins.size() == 1 and int(fcoins[0].n) == 1000 and int(fcoins[0].kn) == 1000 and String(fcoins[0].rarity) == "uncommon" and not bool(fcoins[0].get("quiet", false)), "a pod's coins twice fold into one x1000 card (its higher rarity); gear stays one card each (%s)" % str(fd))
	# a bonus find keeps its own card and its own amount (BONUS FIND x400, not x1000); only the last coin card says "Now"
	var fb := ChestReveal.fold(Rewards.items({"items": [{"k": "coins", "n": 600, "rarity": "common"}, {"k": "coins", "n": 400, "rarity": "uncommon", "bonus": true}]}))
	var fbc: Array = fb.filter(func(it): return bool(it.get("bonus", false)))
	var fmc: Array = fb.filter(func(it): return not bool(it.get("bonus", false)))
	var fsv := {"coins": 3072}
	_expect(fb.size() == 2 and fbc.size() == 1 and int(fbc[0].n) == 400 and fmc.size() == 1 and int(fmc[0].n) == 600 and int(fmc[0].kn) == 1000, "a bonus find stays its own x400 card beside the main x600 (%s)" % str(fb))
	_expect(fb.size() == 2 and int(Rewards.detail(fb[0], fsv).have) == -1 and int(Rewards.detail(fb[1], fsv).have) == 3072, "one kind on two cards: only the last says Now (%s)" % str(fb))
	var seen := {}
	for tier in ["u", "e", "l"]:
		var rr := RandomNumberGenerator.new()
		rr.seed = 7
		var s10 := {"coins": 0}
		var all10: Array = []
		for i in 10:
			all10.append_array(Array(STORE.chest_open_in(s10, tier, "gift", rr).get("items", [])))
		for it in ChestReveal.fold(Rewards.items({"items": all10})):
			var kk := "%s/%s/%s/%s" % [tier, String(it.k), String(it.get("hero", "")), str(bool(it.get("bonus", false)))]
			_expect(String(it.k) == "gear" or not seen.has(kk), "ten %s pods: %s appears on one card only (a bonus find on its own)" % [tier, String(it.k)])
			seen[kk] = true
	# the keycard unlock (REVIEW-pods.md "The keycard unlock"): every pod has a slot row and a card, the beat's lengths
	for tier in ["u", "e", "l"]:
		for tab in [HomeProp.SLOT, HomeProp.SLOT2]:   # today's pods, and the keycard pod that takes over when its pictures land
			var row: Dictionary = tab.get(tier, {})
			var whole := true
			for k in ["at", "w", "dir", "depth", "light", "light_r", "ring", "seam", "orb", "orb_r", "orb_grow", "bolts", "bolt_pull", "door"]:
				whole = whole and row.has(k)
			_expect(whole and Vector2(row.dir).length() > 0.5 and float(row.w) > 0.02 and float(row.w) < 0.6 and (Array(row.bolts).size() == 4 or Array(row.bolts).is_empty()) and Array(row.seam).size() >= 1 and float(row.orb_grow) >= 1.0, "pod %s has a whole keycard row" % tier)
		_expect(Vector2(HomeProp.SLOT2[tier].dir).y < 0.0 and Array(HomeProp.SLOT2[tier].bolts).size() == 4, "keycard pod %s: the card goes up into the foot, four bolts" % tier)
		_expect(ChestReveal.key_tex(tier) != null, "pod %s has a Keycard picture for the unlock" % tier)
		_expect(absf(ChestReveal.unlock_len(tier, true) - ChestReveal.unlock_len(tier) * 0.6) < 0.001 and ChestReveal.unlock_len(tier, false, true) < ChestReveal.unlock_len(tier, true), "pod %s: Open another is 0.6 of the unlock, battery saver shorter still" % tier)
	_expect(absf(ChestReveal.unlock_len("u") - 0.9) < 0.001 and absf(ChestReveal.unlock_len("e") - 1.1) < 0.001 and absf(ChestReveal.unlock_len("l") - 1.4) < 0.001, "the unlock is 0.9 / 1.1 / 1.4 s")
	_expect(ChestReveal.K_GEM < ChestReveal.K_FLY and ChestReveal.K_FLY < ChestReveal.K_IN and ChestReveal.K_IN < ChestReveal.K_RUN0 and ChestReveal.K_RUN1 <= ChestReveal.K_BOLT0 and ChestReveal.K_ORB < ChestReveal.K_BOLT1 and ChestReveal.K_BOLT1 < 1.0, "the unlock in order: crystal to card, lined up, in, light to the orb, orb, bolts, a hold")
	# stage offers
	var t := {"stage_unlocked": 5, "crystals": 500, "coins": 0}
	_expect(StageOffers.stages(t).is_empty() and StageOffers.due(t) == 0, "no stage offer before stage 5 is cleared")
	t["stage_unlocked"] = 12
	_expect(StageOffers.stages(t) == [10, 5] and StageOffers.due(t) == 10, "stage 11 cleared: the offers of 10 and 5, the newest announced (%s)" % str(StageOffers.stages(t)))
	StageOffers.mark_seen(t, 10)
	_expect(StageOffers.due(t) == 0 and StageOffers.waiting(t) == 2, "announced once; both still wait in the Store")
	_expect(StageOffers.buy(t, 5) == "" and StageOffers.bought(t, 5) and StageOffers.buy(t, 5) == "Bought" and int(t.crystals) == 500 and int(t.coins) == int(StageOffers.offer(5).reward.coins), "an offer is delivered once, and never takes crystals (real money only)")
	_expect(StageOffers.buy(t, 15) != "" and int(StageOffers.offer(30).cents) > int(StageOffers.offer(5).cents), "a later stage's offer is closed, and dearer")
	_expect(StageOffers.on() == BuildInfo.REAL_PURCHASES and (StageOffers.on() or StageOffers.news({"stage_unlocked": 12}) == 0), "stage offers follow the crystal packs' switch: not announced while real purchases are off")
	# the event store
	var e := {"stage_unlocked": Events.EVENT_FROM + 1, "coins": 0}
	Events.add_points(e, 60)
	_expect(Events.tokens(e) == 60, "event points pay tokens one for one")
	_expect(Events.shop_buy(e, "key_e") != "" and Events.shop_buy(e, "coins") == "" and Events.tokens(e) == 35 and int(e.coins) == 3000, "tokens trade for items")
	_expect(Events.shop_bought(e, "coins") == 1 and Events.shop_why_not({"stage_unlocked": 2}, "coins") != "", "a weekly count is kept; closed before the event opens")
	for it in Events.SHOP:
		_expect(ResourceLoader.exists("res://icons/%s.png" % String(it.icon)), "event store item %s has a picture" % it.id)

# the hero rebuilt for the fight (HeroFight, 2026-11-12): the pieces exist, the pose stays sane
func _check_hero_fight() -> void:
	_expect(HeroFight.has("frost"), "Frost has his fight pieces")
	_expect(HeroFight.has("rook"), "Rook has his fight pieces")
	for hf in ["sparks", "hollow", "nyx", "ember"]:
		_expect(HeroFight.has(hf), hf + " has fight pieces")
	_expect(not HeroFight.has("nobody"), "a hero without fight pieces keeps the old look")
	for p in ["body", "helmet", "flipper", "arm", "leg_l", "leg_r", "flame"]:
		_expect(ResourceLoader.exists("res://heroes/frost/fight/%s.png" % p), "fight piece %s is cut" % p)
	var was := PilotRig.hero
	PilotRig.hero = "frost"
	var s := HeroFight.State.new()
	var at := Vector2(240, 600)
	for i in 120:   # two seconds of hard flying, firing, a hit and the ability
		at += Vector2(sin(i * 0.2) * 9.0, cos(i * 0.13) * 7.0)
		if i % 8 == 0:
			s.fire(2.0)
		if i == 40:
			s.hit()
		if i == 60:
			s.do_cast()
		s.update(1.0 / 60.0, at, -PI / 2.0)
	_expect(absf(s.lean) < 1.5 and absf(s.kick) < 131.0 and absf(s.leg[0]) < 1.2, "the springs stay in range (lean %.2f, kick %.1f)" % [s.lean, s.kick])
	var m := HeroFight.muzzle(s, at, 75.0)
	_expect(m.distance_to(at) < 90.0 and m.y < at.y, "his shots start at the weapon tip, above and near him (%s)" % [m - at])
	HeroFight.on = false
	_expect(not HeroFight.ready(), "the Settings switch brings the old look back")
	HeroFight.on = true
	PilotRig.hero = was

# weapon classes (2026-11-12): every weapon has one, and two pistols fire from both sides in turn
func _check_weapon_classes() -> void:
	var seen := {}
	for id in GearData.ITEMS:
		if String(GearData.ITEMS[id].slot) == "Weapon":
			seen[GearData.weapon_class(id)] = true
			_expect(GearData.CLASS_NAMES.has(GearData.weapon_class(id)), "%s has a class" % id)
	_expect(seen.size() == 4, "all four classes are in use (%d)" % seen.size())
	_expect(GearData.weapon_class("scavenger_weapon") == "twin" and GearData.weapon_class("void_weapon") == "heavy", "the Arc Welder is twin pistols, the Pulse Cannon heavy")
	var was_hero := PilotRig.hero
	var was_held := PilotRig.held
	PilotRig.hero = "frost"
	PilotRig.held = "scavenger_weapon"
	if PilotRig._tex.has("held") or ResourceLoader.exists("res://heroes/frost/weapon.png"):
		var s := HeroFight.State.new()
		var at := Vector2(240, 600)
		s.update(1.0 / 60.0, at, -PI / 2.0)
		var a := HeroFight.muzzle(s, at, 75.0)
		s.fire()
		var b := HeroFight.muzzle(s, at, 75.0)
		_expect(a.x > at.x and b.x < at.x, "two pistols: right then left (%.0f, %.0f)" % [a.x - at.x, b.x - at.x])
		s.fire()
		_expect(s.hand == 0 and s.kick2_v > 0.0, "the left pistol has its own kick")
	PilotRig.hero = was_hero
	PilotRig.held = was_held

# weapon mastery (2026-11-13): kills open a step, coins buy it, five steps, the last bends the trick
func _check_mastery() -> void:
	for cls in GearData.CLASS_NAMES:
		_expect(Mastery.TRACKS.has(cls) and (Mastery.TRACKS[cls] as Array).size() == Mastery.STEPS, "%s has five mastery steps" % cls)
	var s := {"coins": 100000}
	_expect(Mastery.level(s, "main") == 0 and Mastery.why_not(s, "main") == "%d more kills" % int(Mastery.KILLS[0]), "a fresh class needs its first kills")
	Mastery.add_kills(s, "main", int(Mastery.KILLS[0]))
	_expect(Mastery.ready(s, "main") and not Mastery.ready(s, "heavy"), "kills count for their own class only")
	_expect(Mastery.buy(s, "main") and Mastery.level(s, "main") == 1 and int(s.coins) == 100000 - int(Mastery.COST[0]), "a step costs its coins")
	_expect(not Mastery.buy(s, "main"), "the next step waits for more kills")
	Mastery.add_kills(s, "main", int(Mastery.KILLS[4]))
	for i in 4:
		Mastery.buy(s, "main")
	var b := Mastery.bonus(s, "main")
	_expect(Mastery.level(s, "main") == 5 and Mastery.next_step(s, "main").is_empty(), "five steps and no more")
	_expect(is_equal_approx(float(b.atk), 0.08) and is_equal_approx(float(b.rate), 0.16) and int(b.pierce_every) == 4, "the rifle steps add up (atk %.2f, rate %.2f)" % [float(b.atk), float(b.rate)])
	var poor := {"coins": 10, "mastery": {"twin": {"kills": int(Mastery.KILLS[0]), "level": 0}}}
	_expect(Mastery.why_not(poor, "twin") == "Not enough coins", "kills in, coins short")

# ONE WEAPON PER HERO (Arsenal, 2026-11-30): each hero has the one weapon he was designed with (a
# class underneath), levelled per hero, capped by his step; the Specialty opens at the Legendary step;
# an older save with up to four weapons a hero is folded into one, once, everything spent paid back
func _check_four_weapons() -> void:
	var one := {"rook": "sidearm", "sparks": "twin", "frost": "main", "hollow": "heavy", "nyx": "main", "ember": "main",
		"orbit": "main", "gizmo": "heavy", "tundra": "heavy", "inkwell": "main", "mirage": "sidearm", "blaze": "twin", "cinder": "heavy", "tusk": "sidearm", "prism": "main", "arc": "main", "solstice": "sidearm", "berg": "heavy"}
	var names := {}
	for hid in Heroes.ORDER + Heroes.KIT_DONE:
		_expect(Arsenal.classes(hid) == [String(one.get(hid, ""))], "%s has his one weapon (%s)" % [hid, str(Arsenal.classes(hid))])
		var nm := GearData.weapon_name(String(GearData.CLASS_ITEM[Arsenal.first(hid)]), hid)
		_expect(nm != "" and GearData.weapon_text(hid) != "" and not names.has(nm), "%s names his weapon (%s)" % [hid, nm])
		names[nm] = true
		_expect(Shots.text(Heroes.style_of(hid), Arsenal.first(hid)) != "", "%s: his weapon fires something with a name" % hid)
	var s := {"coins": 5000, "hero": {"selected": "frost", "owned": ["rook", "frost"], "levels": {"frost": 4, "rook": 9}, "tiers": {}}, "arsenal": {}}
	var g := GearData.read(s)
	_expect(g.equipped.Weapon == "frost_weapon" and GearData.owned(g, "frost_weapon") and not GearData.owned(g, "ion_weapon"), "the penguin has his sprayer and nothing else")
	_expect(GearData.cap_of(g, "frost_weapon") == 15, "Frost starts Uncommon: his weapon caps at 15 (%d)" % GearData.cap_of(g, "frost_weapon"))
	_expect(Arsenal.why_not(s, "frost", "twin") == "Not his" and not Arsenal.unlock(s, "frost", "twin") and not Arsenal.equip(s, "frost", "twin") and not Arsenal.ready(s, "frost"), "no second weapon can be unlocked or equipped")
	g.levels["frost_weapon"] = 6
	Arsenal.take_view(s, g)
	_expect(Arsenal.level(Arsenal.read(s), "frost", "main") == 6 and Arsenal.level(Arsenal.read(s), "nyx", "main") == 1, "levels are his alone")
	s.hero.selected = "rook"
	_expect(GearData.read(s).equipped.Weapon == "ion_weapon" and GearData.level(GearData.read(s), "ion_weapon") == 1 and GearData.cap_of(GearData.read(s), "ion_weapon") == 10, "switching hero switches the weapon")
	_expect(String(Heroes.stats(s).weapon) == "laser_pistol", "battle stats read the hero s weapon")
	# an equipped class he no longer has falls back to his one weapon
	var gone := {"hero": {"selected": "ember", "owned": ["rook", "ember"], "levels": {}, "tiers": {}}, "arsenal": {"ember": {"equipped": "heavy", "owned": ["sidearm", "heavy"], "levels": {"heavy": 9}}}}
	_expect(Arsenal.equipped(Arsenal.read(gone), "ember") == "main" and String(GearData.read(gone).equipped.Weapon) == "frost_weapon", "a class that is gone falls back to his weapon")
	# the Specialty: at 5 stars
	var sp := {"hero": {"selected": "rook", "owned": ["rook", "nyx"], "levels": {}, "tiers": {"rook": 4, "nyx": 4}}}
	_expect(not Arsenal.special_earned(sp, "rook") and Arsenal.special_earned(sp, "nyx") and Arsenal.SPECIAL_STAR == 5, "the Specialty opens at 5 stars (Rook at 4 not yet; Nyx, who arrives at 2, after three)")
	sp.hero.tiers["rook"] = 5
	_expect(Arsenal.special_earned(sp, "rook") and Arsenal.special_rule() == "Unlocks at ★★★★★", "5 stars earn it (%s)" % Arsenal.special_rule())
	_expect(Chips.why_not_have({"hero": {"tiers": {}}}, "rook", 30, Chips.SPECIAL) == "Unlocks at ★★★★★", "the chip sheet says the same")
	# FOUR BECOME ONE: a save with all four levelled
	var m := {"coins": 1000, "parts": {}, "hero": {"selected": "frost", "owned": ["rook", "frost"], "levels": {"frost": 30, "rook": 20}, "tiers": {"frost": 3, "rook": 2}},
		"arsenal": {"frost": {"equipped": "heavy", "owned": ["sidearm", "twin", "main", "heavy"], "levels": {"sidearm": 6, "twin": 4, "main": 9, "heavy": 14}},
			"rook": {"equipped": "sidearm", "owned": ["sidearm", "twin"], "levels": {"sidearm": 5, "twin": 3}}},
		"chips": {"owned": ["frag", "drill", "cryo"], "fit": {"frost:heavy": ["frag", "drill", ""], "frost:main": ["", "cryo", ""], "rook:twin": ["frag", "", ""]}},
		"mastery": {"frost:sidearm": {"kills": 100, "level": 1}, "frost:heavy": {"kills": 250, "level": 2}, "frost:main": {"kills": 70, "level": 1}}}
	var want := 2000 + 10000 + int(Mastery.COST[0]) + int(Mastery.COST[0]) + int(Mastery.COST[1]) + 2000   # frost s twins + launcher, the bought mastery steps of his pistol and launcher, Rook s twins
	var want_alloy := 0
	for pair in [["frost", 6], ["frost", 4], ["frost", 14], ["rook", 3]]:
		for l in range(1, int(pair[1])):
			want += GearData.upgrade_cost_old(l)
			var need: Dictionary = Parts.need(l)
			need.merge(Materials.weapon_need(l, Heroes.element_of(String(pair[0]))))
			want_alloy += int(need.get("alloy", 0))
	var g0 := GearData.read(m)   # (a read and a write BEFORE the fold must lose nothing)
	Arsenal.take_view(m, g0)
	var paid := Arsenal.settle(m)
	var fa := Arsenal.read(m)
	_expect(paid == want and int(m.coins) == 1000 + want and int(Parts.read(m).get("alloy", 0)) == want_alloy, "the lost weapons pay back every coin and part (%d of %d, alloy %d of %d)" % [paid, want, int(Parts.read(m).get("alloy", 0)), want_alloy])
	_expect(Arsenal.level(fa, "frost", "main") == 14 and Arsenal.equipped(fa, "frost") == "main" and Array(fa["frost"].owned) == ["main"] and Arsenal.level(fa, "rook", "sidearm") == 5, "the kept weapon takes the highest level he had")
	var fit: Dictionary = Chips.read(m).fit
	_expect(not fit.has("frost:heavy") and not fit.has("rook:twin") and Array(fit["frost:main"]) == ["frag", "cryo", "", "drill"] and Array(fit["rook:sidearm"]) == ["", "", "", ""] and Chips.read(m).owned.has("drill"), "chips move into free slots of the kept weapon (the chip slot too, LONGEVITY-MAP.md 3a), the rest stay owned (%s)" % str(fit))
	_expect(Mastery.kills(m, "frost:main") == 420 and Mastery.level(m, "frost:main") == 1 and not Dictionary(m.mastery).has("frost:heavy"), "the lost weapons kills count for the kept one")
	_expect(bool(m.get(Arsenal.FLAG, false)) and not m.has("arsenal_old") and Arsenal.settle(m) == -1 and int(m.coins) == 1000 + want and Dictionary(m.get("weapon_refund", {})).has("coins"), "folded once only")
	# an arsenal that came from the FIRST migration: the shared weapons levels were copied to every hero for
	# free, so the same lost weapon on several heroes is paid back once, and nothing for a hero not owned
	var cp := {"coins": 0, "hero": {"selected": "rook", "owned": ["rook", "frost", "sparks"], "levels": {"rook": 20, "frost": 20, "sparks": 20}, "tiers": {}}, "arsenal": {}}
	for hid in ["rook", "sparks", "frost", "hollow", "nyx", "ember"]:
		cp.arsenal[hid] = {"equipped": "main", "owned": ["sidearm", "main"], "levels": {"sidearm": 8, "main": 14}}
	var once := 0
	for l in range(1, 14):
		once += GearData.upgrade_cost_old(l)
	for l in range(1, 8):
		once += GearData.upgrade_cost_old(l)
	var paid_cp := Arsenal.settle(cp)   # Rook loses main 14 (+ its 5,000), Sparks loses pistol 8 and main 14 (the same: nothing, but 5,000), Frost loses pistol 8 (the same: nothing); the unowned three: nothing
	_expect(paid_cp == once + 5000 + 5000, "copied levels are paid back once, not once a hero (%d of %d)" % [paid_cp, once + 10000])
	_expect(Arsenal.level(Arsenal.read(cp), "hollow", "heavy") == 14 and Arsenal.level(Arsenal.read(cp), "sparks", "twin") == 10, "and every hero still takes his highest level, within his cap")
	_expect(Arsenal.REFUND_CAP >= 150000, "a cap on the whole refund")
	# a level over his cap is brought down to it
	var over := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {}, "tiers": {}}, "arsenal": {"rook": {"equipped": "main", "owned": ["sidearm", "main"], "levels": {"main": 10, "sidearm": 2}}}}
	Arsenal.settle(over)
	_expect(Arsenal.level(Arsenal.read(over), "rook", "sidearm") == 10, "the highest level, within his step s cap")
	# a save from before the arsenal: the shared weapons best level, spare copies paid
	var old := {"coins": 100, "stage_unlocked": 45, "gear": {"equipped": {"Weapon": "nightmare_weapon"}, "levels": {"nightmare_weapon": 14, "frost_weapon": 3, "ion_weapon": 8},
		"copies": {"nightmare_weapon": {"common": 2, "uncommon": 1}}}, "mastery": {"main": {"kills": 150, "level": 1}}}
	var a := Arsenal.read(old)
	_expect(Arsenal.level(a, "frost", "main") == 14 and Arsenal.level(a, "rook", "sidearm") == 14 and Arsenal.equipped(a, "frost") == "main", "old levels carried to each hero")
	var paid2 := Arsenal.settle(old)
	_expect(paid2 == 550 and int(old.coins) == 650 and old.has("arsenal") and Arsenal.settle(old) == -1, "spare copies paid once (%d)" % paid2)
	_expect(Mastery.level(old, Arsenal.key("frost", "main")) == 1 and Mastery.kills(old, Arsenal.key("nyx", "main")) == 150 and not Dictionary(old.mastery).has("main"), "class mastery became per weapon")
	# how each one fires
	var bt = load("res://battle.gd")
	_expect(Shots.shape_of("orbit", "main") == "lance" and Shots.shape_of("nightmare", "main") == "pellet" and Shots.shape_of("solar", "main") == "stream" and Shots.shape_of("frost", "main") == "stream", "Orbit fires a lance, Nyx blades, Ember and Frost a stream")
	_expect(int(bt.ELEM_WPN["nightmare"]["main"].burst) == 3 and float(bt.ELEM_WPN["ion"]["sidearm"].ramp_hit) > 0.0 and float(bt.ELEM_WPN["void"]["heavy"].drain_hit) > 0.0, "Nyx bursts, Rook builds up, Hollow drains")
	var om: Dictionary = bt.HERO_WPN["orbit"]["main"]
	_expect(bool(om.get("rail", false)) and float(om.interval) >= 0.9 and float(om.interval) <= 1.1 and float(om.ramp_hit) > 0.0, "Orbit s round: about one a second, through every bug, with his focus")
	_expect(int(bt.HERO_WPN["gizmo"]["heavy"].get("scatter", 0)) > 0 and float(bt.HERO_WPN["tundra"]["heavy"].get("splash_slow", 0.0)) > 0.0 and int(bt.HERO_WPN["inkwell"]["main"].get("puddle_every", 0)) > 0 and int(bt.HERO_WPN["mirage"]["sidearm"].get("echo_every", 0)) == 3 and float(bt.HERO_WPN["blaze"]["twin"].get("fan", 0.0)) > 0.0, "each of the other five new heroes has his twist")
	# three evolutions each, all different, none a placeholder
	for hid in Heroes.ORDER:
		var item := String(GearData.CLASS_ITEM[Arsenal.first(hid)])
		var key := Heroes.style_of(hid)
		var seen := {}
		for i in [1, 3, 5]:
			var st: Dictionary = WeaponSteps.step(item, key, i)
			_expect(String(st.get("name", "")) != "" and String(st.get("text", "")) != "" and st != WeaponSteps.PEAK and not seen.has(String(st.get("name", ""))), "%s: evolution at Lv.%d has its own name and line (%s)" % [hid, int(WeaponSteps.LEVELS[i]), String(st.get("name", ""))])
			seen[String(st.get("name", ""))] = true
		for i in WeaponSteps.LEVELS.size():
			var tx := String(WeaponSteps.step(item, key, i).get("text", "")).to_lower()
			if Shots.shape_of(key, Arsenal.first(hid)) != "stream":
				_expect(not tx.contains("stream") and not tx.contains("spray") and not tx.contains("nozzle"), "%s: milestone %d does not speak of a stream (%s)" % [hid, i, tx])
	# one big target (REVIEW-sparks-nyx.md): Sparks' welders and Nyx's blades build up on one bug from Lv.10, twice as high from Lv.20; nobody else's weapon changes
	var sp2: Dictionary = WeaponSteps.form_mods("dual_minis", "scavenger", 2)
	var sp3: Dictionary = WeaponSteps.form_mods("dual_minis", "scavenger", 3)
	var nx3: Dictionary = WeaponSteps.form_mods("frost_rifle", "nightmare", 3)
	_expect(float(sp3.get("ramp_hit", 0.0)) > 0.0 and int(sp3.ramp_max) > int(sp2.ramp_max) and int(sp3.get("extra_every", 0)) == 2 and float(sp2.get("splash", 0.0)) > 0.0, "Sparks' welders build up static on one bug and keep their burst and third shot")
	_expect(float(nx3.get("ramp_hit", 0.0)) > 0.0 and int(nx3.get("burst", 0)) == 4 and int(nx3.get("blade_pierce", 0)) == 1, "Nyx's blades cut deeper on one bug and keep their shape")
	_expect(WeaponSteps.form_mods("dual_minis", "scavenger", 1).is_empty() and not WeaponSteps.form_mods("dual_minis", "solar", 3).has("ramp_hit") and not WeaponSteps.form_mods("frost_rifle", "solar", 3).has("ramp_hit") and not GearData.form_mods("dual_minis", 3).has("ramp_hit"), "the build-up is only where BUILD_UP puts it, and not before Lv.10")
	# the slow four on a boss (REVIEW-heroes-balance.md, 2026-12-02): Frost, Inkwell, Patch and Hollow build up on one bug too; Ember and Tundra do not
	_expect(WeaponSteps.form_mods("frost_rifle", "frost", 3).has("ramp_hit") and WeaponSteps.form_mods("frost_rifle", "inkwell", 3).has("ramp_hit") and WeaponSteps.form_mods("pulse_cannon", "gizmo", 3).has("ramp_hit") and WeaponSteps.form_mods("pulse_cannon", "void", 3).has("ramp_hit") and not WeaponSteps.form_mods("pulse_cannon", "tundra", 3).has("ramp_hit") and WeaponSteps.form_mods("pulse_cannon", "void", 1).is_empty(), "the slow four build up on one bug from Lv.10")
	_expect(int(WeaponSteps.bonus("sidearm", "ion", 29).shatter) == 0 and int(WeaponSteps.bonus("sidearm", "ion", 30).shatter) == 6 and not WeaponSteps.STEPS_BY_HERO.has("ion"), "Rook: Prism only at Lv.30, the shared sidearm steps before it (he is the hero the difficulty was measured with)")
	# Orbit's crowd help is the feathers only (2026-12-03): no plain attack at Lv.5, Far Sight +20%
	_expect(not Dictionary(WeaponSteps.step("frost_weapon", "orbit", 0).get("fx", {"atk": 1})).has("atk") and is_equal_approx(float(Heroes.PASSIVES["orbit"].base), 0.2) and int(WeaponSteps.form_mods("frost_rifle", "orbit", 2).get("splinter", 0)) > 0, "Orbit: no plain damage lift; his feathers carry his crowd help")
	var bsrc: String = FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("not own_bu and float(_weapon().get(\"ramp_hit\"") and bsrc.contains("(dmg / ramp_x) if own_bu else dmg"), "Sparks' build-up stays on the bug he hits: his blast neither builds it up on the bugs around nor carries it to them (Orbit's focus is his own)")
	_expect(is_equal_approx(float(WeaponSteps.bonus("main", "orbit", 25).range_x), 1.0) and int(WeaponSteps.bonus("main", "orbit", 30).sure_every) == 3 and int(WeaponSteps.bonus("main", "frost", 30).sure_every) == 0, "the sniper rifle has its own milestones")
	_expect(Chips.every("frag", "main", "orbit") < Chips.every("frag", "sidearm") and Chips.every("frag", "main", "frost") == Chips.every("frag", "main") and Chips.every("frag", "main", "nyx") < Chips.every("frag", "main"), "chips count rounds and blades at their own pace")
	_expect(String(Mastery.track("orbit:main")[4].name) != String(Mastery.TRACKS["main"][4].name) and Mastery.track("frost:main") == Mastery.TRACKS["main"] and Mastery.track("orbit:main").size() == Mastery.STEPS, "the sniper rifle s last mastery step is its own")

# weapon level milestones (WeaponSteps): six per class, named, the capstone by element
func _check_weapon_steps() -> void:
	_expect(WeaponSteps.count(4) == 0 and WeaponSteps.count(5) == 1 and WeaponSteps.count(29) == 5 and WeaponSteps.count(30) == 6, "a milestone every 5 weapon levels")
	_expect(WeaponSteps.next_level(12) == 15 and WeaponSteps.next_level(30) == 0, "the next milestone level")
	for cls in GearData.CLASS_ITEM:
		var item := String(GearData.CLASS_ITEM[cls])
		for i in 6:
			for el in ["frost", "ion"]:
				var st: Dictionary = WeaponSteps.step(item, el, i)
				_expect(String(st.get("name", "")) != "" and String(st.get("text", "")) != "", "%s milestone %d (%s) has a name and a line" % [cls, i + 1, el])
		var b0: Dictionary = WeaponSteps.bonus(String(cls), "frost", 1)
		_expect(is_zero_approx(float(b0.atk)) and is_zero_approx(float(b0.crit)) and is_equal_approx(float(b0.range_x), 1.0), "%s Lv.1 has no milestone bonus" % cls)
	_expect(is_equal_approx(float(WeaponSteps.bonus("main", "frost", 15).range_x), 1.21), "the rifle reaches 21% further at Lv.15")
	_expect(float(WeaponSteps.bonus("main", "frost", 30).chill_dmg) > 0.0 and is_zero_approx(float(WeaponSteps.bonus("main", "ion", 30).chill_dmg)), "Frostbite is the frost capstone only")
	_expect(is_equal_approx(float(WeaponSteps.bonus("heavy", "none", 30).atk), 0.22), "an element without a capstone gets Peak")
	for el2 in ["ion", "scavenger", "void", "nightmare", "solar", "frost"]:
		for cls2 in GearData.CLASS_ITEM:
			_expect(WeaponSteps.step(String(GearData.CLASS_ITEM[cls2]), el2, 5) != WeaponSteps.PEAK, "%s %s has its own Lv.30 capstone" % [el2, cls2])
		_expect(Shots.text(el2, "main") != "" and Shots.stream_fx(el2) != "", "%s has a stream and what it does" % el2)

# a weapon reset pays back exactly what its levels cost (Arsenal.refund / reset)
func _check_weapon_reset() -> void:
	var s := {"coins": 100, "hero": {"selected": "frost", "owned": ["frost"], "levels": {"frost": 30}, "tiers": {"frost": 4}},
		"arsenal": {"frost": {"equipped": "main", "owned": ["sidearm", "main"], "levels": {"main": 12}}}}
	var back: Dictionary = Arsenal.refund(s, "frost", "main")
	var want := 0
	for l in range(1, 12):
		want += GearData.upgrade_cost(l)
	_expect(int(back.coins) == want and int(back.parts.get("barrel", 0)) == 3 + 2 * 4 and not back.parts.has("alloy"), "a Lv.12 weapon refunds the coins and the Scrap Barrels of 11 upgrades (%d)" % int(back.coins))
	_expect(Arsenal.reset(s, "frost", "main") and int(s.coins) == 100 + want and Arsenal.level(Arsenal.read(s), "frost", "main") == 1, "reset: Lv.1 again and the coins are back")
	_expect(not Arsenal.reset(s, "frost", "main"), "a Lv.1 weapon has nothing to reset")

# the Specialty weapons: one per hero, earned with all four weapons at mastery step 3
func _check_specials() -> void:
	for hid in Arsenal.SETS:
		var sp: Dictionary = Arsenal.special(hid)
		_expect(String(sp.get("name", "")) != "" and String(sp.get("text", "")) != "" and float(sp.get("cd", 0.0)) >= 4.0, "%s has a Specialty weapon with a name, a line and a cooldown" % hid)
	var s := {"hero": {"tiers": {"frost": 3}}}
	_expect(not Arsenal.special_earned(s, "frost"), "Epic: the Specialty is not earned")
	s.hero.tiers["frost"] = 4
	_expect(Arsenal.special_earned(s, "frost") and not Arsenal.special_earned(s, "rook"), "Legendary earns his own Specialty only")

# weapon chips: slots by level, own chips by default, buying by rarity, fitting rules
func _check_chips() -> void:
	_expect(Chips.slots(9) == 0 and Chips.slots(10) == 1 and Chips.slots(20) == 2 and Chips.slots(30) == 3, "chip slots open at Lv.10 / 20 / 30")
	for id in Chips.ORDER:
		var c: Dictionary = Chips.def(id)
		_expect(String(c.get("name", "")) != "" and Chips.RARITY.has(String(c.get("rarity", ""))) and int(c.get("every", 0)) >= 2, "chip %s has a name, a rarity and a count" % id)
		_expect(UIKit.ic(String(c.icon)) != null, "chip %s has a picture" % id)
	for r in Chips.RARITIES:
		var found := false
		for id in Chips.ORDER:
			found = found or Chips.rarity_of(id) == r
		_expect(found, "there is a %s chip" % r)
	var s := {"coins": 1000, "stage_unlocked": 1, "hero": {"selected": "frost", "owned": ["frost"]}}
	# an untouched weapon wears its own chips
	var l30: Dictionary = Chips.live(s, "frost", "main", 30)
	_expect(int(l30.form) == 3 and bool(l30.cap) and not bool(l30.special) and l30.chips.is_empty(), "an untouched Lv.30 weapon wears its third shape and its capstone")
	_expect(int(Chips.live(s, "frost", "main", 12).form) == 2 and int(Chips.live(s, "frost", "main", 5).form) == 1, "shape II from Lv.10, plain before")
	# buying: rarity sets the price and the stage
	_expect(Chips.why_not_buy(s, "frag") == "" and Chips.why_not_buy(s, "sure").begins_with("Clear") and Chips.why_not_buy(s, "reaper").begins_with("Clear"), "a Common chip is for sale at once, rarer ones wait for a stage")
	_expect(Chips.buy(s, "frag") and int(s.coins) == 1000 - Chips.cost("frag") and not Chips.buy(s, "frag"), "a chip is bought once")
	# fitting
	_expect(Chips.why_not_fit(s, "frost", "main", 12, 1, "frag") != "", "slot 2 is closed at Lv.12")
	_expect(Chips.fit(s, "frost", "main", 30, 2, "frag"), "a bought chip goes into slot 3")
	_expect(Chips.why_not_fit(s, "frost", "main", 30, 1, "frag") == "Already in this weapon", "one of each per weapon")
	_expect(Chips.why_not_fit(s, "frost", "main", 30, 2, "shape2") == "One shape at a time", "the two shapes never together")
	_expect(Chips.why_not_fit(s, "frost", "main", 30, 2, "drill") == "Not bought", "a chip you do not own does not fit")
	_expect(Chips.why_not_fit(s, "frost", "main", 30, 2, Chips.SPECIAL) != "", "the Specialty chip needs the mastery")
	var lv: Dictionary = Chips.live(s, "frost", "main", 30)
	_expect(lv.chips.size() == 1 and String(lv.chips[0].id) == "frag" and int(lv.chips[0].every) == Chips.every("frag", "main") and bool(lv.cap), "the fight sees the chip beside the capstone")
	_expect(Chips.every("frag", "main") > Chips.every("frag", "sidearm") and Chips.every("frag", "sidearm") > Chips.every("frag", "heavy"), "a stream counts more shots than a cannon for the same chip")
	# taking the capstone out switches it off
	_expect(Chips.fit(s, "frost", "main", 30, 1, "") and not bool(Chips.live(s, "frost", "main", 30).cap), "a capstone out of its slot is off")
	_expect(int(WeaponSteps.bonus("heavy", "frost", 30, false).get("patch", 0.0)) == 0 and float(WeaponSteps.bonus("heavy", "frost", 30, true).patch) > 0.0, "the capstone only counts when its chip is in")
	s["special_test"] = true
	_expect(Chips.fit(s, "frost", "main", 30, 1, Chips.SPECIAL) and bool(Chips.live(s, "frost", "main", 30).special), "the Specialty fires from a slot")
	for hid in Arsenal.SETS:
		for cls in Arsenal.ORDER:
			for id in Chips.OWN:
				_expect(Chips.chip_name(id, hid, String(GearData.CLASS_ITEM[cls])) != "", "%s %s has a named %s chip" % [hid, cls, id])
# stage bounties (bounties.gd): open on a cleared stage from 6 up, one fixed restriction a stage
# that can bite there, a reward Progress.grant understands, paid once
# WHERE TO FIND IT (sources.gd): every currency, part, material and hero's shards names at least one place
func _check_sources() -> void:
	for id in Sources.ids():
		var lines := Sources.list(String(id))
		_expect(not lines.is_empty(), "Sources: '%s' has no source at all" % String(id))
		_expect(Sources.name_of(String(id)) != "" and Sources.icon_of(String(id)) != null, "Sources: '%s' has a name and a picture" % String(id))
		for ln in lines:
			_expect(String(ln.text) != "" and String(ln.text).length() <= 96 and not String(ln.text).contains("%"), "Sources: '%s' line reads cleanly: %s" % [String(id), String(ln.text)])
			var go: Dictionary = ln.get("go", {})
			_expect(go.is_empty() or Sources.TABS.has(String(go.get("tab", ""))) or ResourceLoader.exists(String(go.get("scene", ""))), "Sources: '%s' Go leads somewhere real" % String(id))
	for hid in Heroes.ORDER:
		_expect(Sources.list("shards:" + String(hid)).size() >= 3, "Sources: %s's shards have sources" % String(hid))
	for k in Materials.ORDER:   # a real, repeatable source for every material (not only "crystals stand in")
		var real := 0
		for ln in Sources.list(String(k)):
			if not String(ln.text).begins_with("Short in a weapon"):
				real += 1
		_expect(real >= 1, "Sources: material '%s' can be earned somewhere" % String(k))
	_expect(Sources.first_short({"coins": 10, "parts": {"alloy": 5}}, {"alloy": 3, "cell": 1}, 5) == "cell" and Sources.first_short({"coins": 1}, {}, 5) == "coins" and Sources.first_short({"coins": 9}, {}, 5) == "", "Sources: the first thing short of a price")

func _check_bounties() -> void:
	var s := {"stage_unlocked": 12, "crystals": 0}
	_expect(not Bounties.open(s, 5), "no bounty before stage %d" % Bounties.BOUNTY_FROM)
	_expect(Bounties.open(s, 6) and Bounties.open(s, 11), "a cleared stage has a bounty")
	_expect(not Bounties.open(s, 12), "the stage you are on has none yet")
	var seen := {}
	for st in range(Bounties.BOUNTY_FROM, StageData.MAX_STAGE + 1):
		var k := Bounties.kind_of(st)
		seen[k] = true
		_expect(Bounties.KINDS.has(k) and k == Bounties.kind_of(st), "stage %d has one fixed kind" % st)
		_expect(st >= int(Bounties.KINDS[k].from), "stage %d: '%s' can bite there" % [st, k])
		_expect(Bounties.icon_of(st) != null and Bounties.name_of(st) != "" and Bounties.text_of(st).length() < 40 and not Bounties.text_of(st).contains("%s"), "stage %d: an icon, a name, one short line" % st)
		var r := Bounties.reward(st)
		_expect(int(r.get("crystals", 0)) > 0 and r.size() >= 3 and r.size() <= 5, "stage %d pays crystals and materials" % st)
		for rk in r:
			_expect(String(rk) == "crystals" or Materials.is_material(String(rk)), "stage %d reward '%s' is a material" % [st, rk])
	_expect(seen.size() == Bounties.KINDS.size(), "every kind is used by some stage")
	_expect(Bounties.reward(55).barrel > Bounties.reward(8).barrel and Bounties.reward(10).crystals > Bounties.reward(9).crystals, "later planets and boss stages pay more")
	_expect(not Bounties.start(s, 12) and Bounties.take(s) == 0, "a closed bounty cannot be started")
	_expect(Bounties.start(s, 8) and Bounties.take(s) == 8 and Bounties.take(s) == 0, "the ask is taken once")
	var slow := Bounties.finish(s, 9, 9999.0)
	_expect(Bounties.kind_of(9) == "swift" and not bool(slow.paid) and not Bounties.done(s, 9), "a slow win does not pay the swift bounty")
	var a := Bounties.finish(s, 8, 100.0)
	_expect(bool(a.paid) and Bounties.done(s, 8) and int(s.crystals) == int(Bounties.reward(8).crystals) and int(Materials.read(s).get("barrel", 0)) == int(Bounties.reward(8).barrel), "a win pays the reward")
	var b2 := Bounties.finish(s, 8, 100.0)
	_expect(not bool(b2.paid) and int(s.crystals) == int(Bounties.reward(8).crystals), "it pays once")
	_expect(Bounties.waiting(s) == 5, "five of the six open bounties still wait")

# THE BOSS TROPHY (battle.gd boss_trophy_reward / boss_trophy_take): the first clear of each planet
# boss stage pays once, in keys Progress.grant understands; and every boss stage has a boss with a
# name for its entrance, tougher than the bugs round it
func _check_boss_trophy() -> void:
	var B = load("res://battle.gd")
	var paid := 0
	for st in range(1, StageData.MAX_STAGE + 1):
		var r: Dictionary = B.boss_trophy_reward(st)
		_expect(r.is_empty() == (st % 5 != 0), "stage %d: a trophy on boss stages only (a mini-boss: its Recruit Beacons)" % st)
		for k in r:
			_expect(["crystals", "coins"].has(String(k)) or Parts.all_order().has(String(k)), "stage %d trophy '%s' is something Progress.grant pays" % [st, k])
		if st % 10 == 0:
			paid += 1
			_expect(int(r.crystals) >= 40 and Progress.reward_text(r) != "", "stage %d trophy pays crystals and reads as a reward" % st)
	_expect(paid == 6, "six planet bosses, six trophies")
	_expect(int(B.boss_trophy_reward(10).crystals) == 40 and int(B.boss_trophy_reward(10).key_e) == 1 and int(B.boss_trophy_reward(50).crystals) == 60 and int(B.boss_trophy_reward(60).crystals) == 100, "40 / 60 / 100 crystals by planet")
	var s := {"crystals": 5, "coins": 0}
	_expect(B.boss_trophy_take(s, 9).is_empty() and not s.has("boss_trophies"), "an ordinary stage pays no trophy")
	var a: Dictionary = B.boss_trophy_take(s, 20)
	_expect(not a.is_empty() and int(s.crystals) == 45 and int(Materials.read(s).get("key_e", 0)) == 1 and Array(s.boss_trophies).has(20), "the first clear pays 40 crystals and an Epic key")
	var again: Dictionary = B.boss_trophy_take(JSON.parse_string(JSON.stringify(s)), 20)   # through a save and a load: the list comes back as numbers
	_expect(again.is_empty() and B.boss_trophy_take(s, 20).is_empty() and int(s.crystals) == 45 and int(Materials.read(s).get("key_e", 0)) == 1, "it can never be paid twice")
	_expect(not B.boss_trophy_take(s, 60).is_empty() and int(s.crystals) == 145 and int(s.coins) == 6000 and Array(s.boss_trophies).size() == 2, "stage 60 pays 100 crystals and a Legendary chest's worth")
	for st in range(5, StageData.MAX_STAGE + 1, 5):
		var id := StageData.boss_id(st, st % 10 == 5)
		_expect(StageData.is_boss(id) and String(StageData.ENEMIES[id].get("name", "")) != "", "stage %d: its boss has a name for its entrance" % st)
	_expect(B.BOSS_STAGE_HP > B.BOSS_HP and B.BOSS_LOCK.size() == StageData.AREAS.size() and B.BOSS_ROUND.has("aim") and B.BOSS_ROUND_MINI.has("aim"), "boss stages have their own health dial, and every boss has an aimed attack")

# what a stage throws at you (stage_intel.gd): every stage lists at least one enemy with a real
# picture, shares add up, bosses come last, tags and suggestions stay in bounds
func _check_stage_intel() -> void:
	for st in range(1, StageData.MAX_STAGE + 1):
		var es := StageIntel.enemies(st)
		_expect(not es.is_empty(), "stage %d lists an enemy" % st)
		var sum := 0.0
		var boss_seen := false
		for e in es:
			sum += float(e.share)
			_expect(ResourceLoader.exists(String(e.pic)) and StageIntel.tex(String(e.id)) != null, "stage %d: %s has a picture (%s)" % [st, e.id, e.pic])
			_expect(String(e.name) != "", "stage %d: %s has a name" % [st, e.id])
			_expect(not (boss_seen and not e.boss), "stage %d: bosses come last" % st)
			boss_seen = boss_seen or bool(e.boss)
		_expect(absf(sum - 1.0) < 0.001, "stage %d: shares add up to one (%f)" % [st, sum])
		_expect(boss_seen or st % 5 != 0, "stage %d: a boss is listed on boss stages" % st)
		var sh := StageIntel.short(st, 5)
		_expect(sh.size() >= 1 and sh.size() <= 5, "stage %d: the Home row has one to five" % st)
		_expect(not boss_seen or bool(sh[sh.size() - 1].boss), "stage %d: the Home row keeps the boss" % st)
		var tg := StageIntel.tags(st)
		_expect(tg.size() <= StageIntel.MAX_TAGS, "stage %d: at most three tags" % st)
		for t in tg:
			_expect(StageIntel.TAGS.has(String(t.id)) and StageIntel.ANSWERS.has(String(t.id)), "stage %d: tag %s is known" % [st, t.id])
		var sg := StageIntel.suggest(st)
		_expect(sg.size() <= StageIntel.MAX_SUGGEST and (tg.is_empty() or not sg.is_empty()), "stage %d: up to two suggestions" % st)
		for id in sg:
			_expect(Base.BUILDINGS.has(id), "stage %d: suggestion %s is a building" % [st, id])
	for k in StageIntel.ANSWERS:
		for id in StageIntel.ANSWERS[k]:
			_expect(Base.BUILDINGS.has(id), "answer %s to %s is a building" % [id, k])

# the 30-day track (Monthly, 2026-11-25): a daily gift is a day; 7 / 14 / 21 / 30 leave a prize
func _check_monthly() -> void:
	var d := {"coins": 0, "crystals": 0}
	for i in 30:
		d["attend"] = {"day": (i % 7) + 1, "last": Progress.today() - 1}
		Progress.claim_attend(d)
	var st := Monthly.state(d)
	_expect(int(st.n) == 30 and st.owed == [7, 14, 21, 30], "thirty gifts leave four prizes waiting")
	_expect(Monthly.claim(d, 7).has("text") and int(Materials.read(d).get("key_e", 0)) == int(Monthly.KEYS_REWARD.key_e), "day 7 pays keys")
	_expect(Monthly.claim(d, 7).has("why"), "a prize pays once")
	_expect(Monthly.claim(d, 14).has("why"), "day 14 wants a choice")
	var chip := String(Monthly.options(d, 14)[0].id)
	_expect(Monthly.claim(d, 14, chip).has("text") and Chips.read(d).owned.has(chip), "day 14 gives the chosen chip")
	_expect(Monthly.claim(d, 21).has("chest"), "day 21 opens a Legendary chest")
	# DAY 30 = 50 SHARDS YOU CHOOSE, not Legendary (build step 4): heroes you do not own first; never Ember, never Sparks before the first boss
	var o30 := Monthly.options(d, 30)
	var ids30: Array = o30.map(func(o): return String(o.id))
	_expect(not ids30.has("ember") and not ids30.has("sparks") and ids30.has("rook") and String(ids30[0]) != Heroes.DEFAULT and ids30.find("rook") > ids30.find("tundra"), "day 30: no Legendary, no Sparks before the first boss, heroes you lack first (%s)" % str(ids30))
	var c30 := Monthly.claim(d, 30, "tundra")
	_expect(String(c30.get("hero", "")) == "tundra" and Heroes.read(d).owned.has("tundra") and Heroes.shards(Heroes.read(d), "tundra") == 0, "day 30: 50 shards complete an Uncommon hero, he joins (%s)" % str(c30))
	_expect(not Monthly.waiting(d), "nothing left waiting")
	var dr := {"coins": 0, "crystals": 0, "month": {"n": 30, "owed": [30, 30]}}
	var r1 := Monthly.claim(dr, 30, "frost")
	_expect(not r1.has("hero") and int(Dictionary(Dictionary(r1.get("reward", {})).get("shards", {})).get("frost", 0)) == 50 and not Heroes.read(dr).owned.has("frost") and Heroes.shards(Heroes.read(dr), "frost") == 50, "day 30: 50 Frost shards wait for him (Rare: 75)")
	var r2 := Monthly.claim(dr, 30, "frost")
	_expect(String(r2.get("hero", "")) == "frost" and Heroes.shards(Heroes.read(dr), "frost") == 25 and Heroes.selected(Heroes.read(dr)) == Heroes.DEFAULT, "the next 50 complete Frost: he joins (not on duty), 25 spare shards stay his")
	_expect(Monthly.claim({"month": {"n": 30, "owed": [30]}}, 30, "ember").has("why"), "Ember (Legendary) cannot be picked on day 30")
	# a track started before shard unlocks keeps "a hero you choose" (SaveIO save version 5: Monthly.convert_keep)
	var dk := {"coins": 0, "crystals": 0, "month": {"n": 12, "owed": []}}
	Monthly.convert_keep(dk)
	_expect(int(Monthly.state(dk).keep) == 1 and Monthly.keeps_hero(dk), "an old track on day 12 keeps its whole hero")
	for i in 18:
		Monthly.note_claim(dk)
	_expect(Monthly.owed_n(dk, 30) == 1 and int(Monthly.state(dk).keep) == 1 and Monthly.options(dk, 30).any(func(o): return String(o.id) == "ember"), "its day 30: any hero you lack, Ember too")
	var ck := Monthly.claim(dk, 30, "ember")
	_expect(String(ck.get("hero", "")) == "ember" and Heroes.read(dk).owned.has("ember") and int(Monthly.state(dk).keep) == 0 and not Monthly.keeps_hero(dk), "the old promise: Ember joins whole, once")
	for i in 30:
		Monthly.note_claim(dk)
	_expect(Monthly.claim(dk, 30, "frost").has("reward") and not Heroes.read(dk).owned.has("frost"), "the next round's day 30 pays shards")
	var dk2 := {"month": {"n": 30, "owed": [30]}}
	Monthly.convert_keep(dk2)
	var dk3 := {"month": {"n": 0, "owed": []}}
	Monthly.convert_keep(dk3)
	var dk4 := {"coins": 5}
	Monthly.convert_keep(dk4)
	_expect(int(Monthly.state(dk2).keep) == 1 and int(Monthly.state(dk3).keep) == 0 and not dk4.has("month"), "keep: a waiting day 30 counts, an unstarted track and no track do not")
	var h := Heroes.read(d)
	for id in Heroes.pool():
		if not h.owned.has(id):
			h.owned.append(id)
	d["hero"] = Heroes.write(h)
	d["month"] = {"n": 30, "owed": [30]}
	var below_top := Heroes.pool().filter(func(x: Variant) -> bool: return Heroes.rarity(String(x)) < Monthly.HERO_TOP_RARITY).size()   # (every Legendary is left out: Ember, and Berg since 2026-12-05)
	_expect(Monthly.options(d, 30).size() == below_top and Monthly.claim(d, 30, "frost").has("text") and Heroes.shards(Heroes.read(d), "frost") >= Monthly.HERO_SHARDS, "all heroes owned: day 30 pays shards")
	d["attend"] = {"day": 1, "last": Progress.today() - 1}
	Progress.claim_attend(d)
	_expect(int(Monthly.state(d).n) == 1, "after day 30 the track starts over")
	# SWEEP 2026-12-02: a prize still waiting when the next round reaches its day is not lost: both wait, taken one by one
	var dm := {"coins": 0, "crystals": 0, "month": {"n": 30, "owed": [7]}}
	for i in 7:
		Monthly.note_claim(dm)
	_expect(Monthly.owed_n(dm, 7) == 2 and int(Monthly.state(dm).n) == 7, "a day-7 prize left a whole round: the next one waits beside it (%s)" % str(Monthly.state(dm)))
	var c1 := Monthly.claim(dm, 7)
	var c2 := Monthly.claim(dm, 7)
	_expect(not c1.has("why") and not c2.has("why") and Monthly.claim(dm, 7).has("why") and int(Materials.read(dm).get("key_e", 0)) == 2 * int(Monthly.KEYS_REWARD.key_e), "both are paid, then no more")
	# what a prize says it is (the Store shows a chip or a hero in the unlock moment, a hero's shards on a reward card)
	var dp := {"coins": 0, "crystals": 0, "month": {"n": 30, "owed": [14, 30]}}
	var c14 := String(Monthly.options(dp, 14)[0].id)
	var h30 := "inkwell"   # (Uncommon: 50 shards make him join)
	_expect(String(Monthly.claim(dp, 14, c14).get("chip", "")) == c14 and String(Monthly.claim(dp, 30, h30).get("hero", "")) == h30, "days 14 and 30 say which chip and which hero")
	var ha := Heroes.read(dp)
	for id in Heroes.ROSTER:
		if not ha.owned.has(id):
			ha.owned.append(id)
	dp["hero"] = Heroes.write(ha)
	dp["month"] = {"n": 30, "owed": [30]}
	var r30 := Monthly.claim(dp, 30, "frost")
	_expect(Monthly.missing_heroes(dp).is_empty() and int(Dictionary(Dictionary(r30.get("reward", {})).get("shards", {})).get("frost", 0)) == Monthly.HERO_SHARDS, "every hero owned: day 30's shards come as a reward (%s)" % str(r30))

# THE SENTINEL WORLD family (Luna, 2026-11-26): planet 6, the last.
func _check_sentinel() -> void:
	for id in StageData.SENTINEL:
		_expect(StageData.ENEMIES.has(id) and String(StageData.ENEMIES[id].get("family", "")) == "sentinel", "sentinel %s in the enemy table" % id)
		_expect(ResourceLoader.exists("res://enemies/sentinel/%s_whole.png" % id) and EnemyRig.is_machine(id), "sentinel %s: whole picture + rig entry" % id)
		_expect(Codex.enemy_tex(id) != null, "sentinel %s has a Collection picture" % id)
		_expect(ResourceLoader.exists(StageIntel.pic_path(id)), "sentinel %s has a stage-intel picture" % id)
	for id in ["probe", "bulwark", "gunner", "lancet", "overseer", "prime"]:
		for i in 6:
			_expect(ResourceLoader.exists("res://enemies/parts/%s_chunk_%d.png" % [id, i]), "sentinel %s: death chunk %d" % [id, i])
	for p in ["probe_body", "probe_wing", "bulwark_body", "bulwark_plate_l", "bulwark_plate_r", "gunner_body", "gunner_cell_full", "gunner_cell_empty", "lancet_body", "lancet_flame", "overseer_bay_open", "prime_core_open", "prime_arm_l", "prime_arm_r", "overseer_body", "overseer_arm_l", "overseer_arm_r", "prime_body", "prime_ring", "prime_shield_l", "prime_shield_r", "prime_shoulder_l", "prime_shoulder_r"]:
		_expect(ResourceLoader.exists("res://enemies/sentinel/%s.png" % p), "sentinel piece %s" % p)
	for id in StageData.SENTINEL:   # the rig's picture sizes are the cut pictures' sizes
		var wt: Texture2D = load("res://enemies/sentinel/%s_whole.png" % id)
		_expect(wt != null and (wt.get_size() - Vector2(EnemyRig.MACHINES[id].whole)).length() < 3.0, "sentinel %s: the rig knows its picture size" % id)
	_expect(StageData.boss_id(55, true) == "overseer" and StageData.boss_id(60, false) == "prime" and StageData.is_boss("overseer") and StageData.is_boss("prime"), "planet 6: the Overseer at 55, the Sentinel at 60")
	_expect(StageData.boss_id(50, false) == "stormheart" and StageData.boss_id(45, true) == "tempest", "planet 5 keeps its bosses")
	_expect(String(StageData.AREAS[5].boss) == String(StageData.ENEMIES.prime.name), "planet 6 names its boss (%s)" % String(StageData.AREAS[5].boss))
	_expect(String(StageData.ENEMIES.gunner.shot) == "laser" and String(preload("res://battle.gd").BOSS_SHOT.prime) == "laser" and String(preload("res://battle.gd").BOSS_SHOT.overseer) == "laser", "the Gunner, the Overseer and the Sentinel fire lasers")
	var count := func(stage: int) -> Dictionary:
		var out := {}
		for w in StageData.waves(stage):
			for spec in w:
				out[spec[0]] = int(out.get(spec[0], 0)) + int(spec[1])
		return out
	var tot := func(c: Dictionary) -> int:
		var n := 0
		for k in c:
			n += int(c[k])
		return n
	var c50: Dictionary = count.call(50)
	var c51: Dictionary = count.call(51)
	var c55: Dictionary = count.call(55)
	var c60: Dictionary = count.call(60)
	var none := true
	for id in StageData.SENTINEL:
		none = none and not c50.has(id)
	_expect(none, "stage 50: no Sentinel machines yet")
	_expect(c51.has("probe") and c51.has("bulwark") and not c51.has("scout") and not c51.has("mite") and not c51.has("cinder") and not c51.has("sliver") and c51.has("mote") and not c51.has("gunner") and not c51.has("lancet"), "stage 51: Probes and Bulwarks beside the fading Plasma family only (got %s)" % str(c51.keys()))
	_expect(count.call(52).has("gunner"), "stage 52: the first Gunners")
	_expect(c55.has("gunner") and c55.has("lancet") and c55.has("overseer") and not c55.has("hive_mother"), "stage 55: Gunners, the first Lancets, the Overseer (got %s)" % str(c55.keys()))
	_expect(c60.has("prime") and not c60.has("hive_mother") and int(c60.get("probe", 0)) > int(c60.get("scout", 0)), "stage 60: the Sentinel, more Probes than Scouts (got %s)" % str(c60))
	for st in [52, 54, 56, 58]:   # the last boss is not shown early: no young Sentinel halfway through a stage
		_expect(not count.call(st).has("prime"), "stage %d: no young Sentinel" % st)
	# the same number of enemies as before the family came: it takes shares, it adds nothing
	for st in [51, 53, 55, 58, 60]:
		var c: Dictionary = count.call(st)
		var n6 := 0
		for id in StageData.SENTINEL:
			n6 += int(c.get(id, 0))
		StageData.SENTINEL_ON = false
		var before: int = tot.call(count.call(st))
		StageData.SENTINEL_ON = true
		_expect(before == tot.call(c), "stage %d: as many enemies with the Sentinel family as without (%d / %d)" % [st, tot.call(c), before])
		print("  stage %d: %d enemies, %d of them sentinel" % [st, tot.call(c), n6])

# THE STAR ROUTE (Runs map): EVERY RUN A DIFFERENT LAYOUT (2026-11-27). 200 seeds on each of the three
# routes hold the map's rules whatever its shape; then the walking rules, the supply cache, the Signal
# beacon, the ELITE PRIZE, an old save without a map, and the route tiers
func _route_map_bad(m: Array, seed_n: int, route: int, st: Dictionary) -> String:
	var last := Runs.STEPS - 1
	if m.size() != Runs.STEPS + 1 or m[0].size() != 1 or m[Runs.STEPS].size() != 1 or String(m[Runs.STEPS][0].k) != "boss":
		return "shape"
	if str(m) != str(Runs.build_map(seed_n, route)):
		return "not the same map twice"
	var rests := 0
	var singles := 0
	var into := {"0:0": true}
	for r in range(1, Runs.STEPS):
		var n: int = m[r].size()
		st["w%d" % n] = int(st.get("w%d" % n, 0)) + 1
		if n < 1 or n > Runs.WIDE:
			return "row %d has %d platforms" % [r, n]
		if n == 1:
			singles += 1
			if r == 1 or m[r - 1].size() == 1:
				return "row %d is a forced row (row 1, or after another)" % r
			if not (String(m[r][0].k) in ["fight", "elite", "works", "card"]) or String(m[r][0].l) != "m":
				return "the forced row %d is a %s" % [r, String(m[r][0].k)]
		# nothing off the screen: on a map 456 px wide (a 480 px phone) a platform is 88 px across
		if Runs.stop_x(n, 0) * 456.0 - 44.0 < 16.0 or Runs.stop_x(n, n - 1) * 456.0 + 44.0 > 440.0:
			return "row %d: a platform too near the screen edge" % r
		for i in n:
			var p: Dictionary = m[r][i]
			var k := String(p.k)
			var way := String(p.get("l", ""))
			if not Runs.KINDS.has(k) or k == "boss" or k == "start" or not (way in ["d", "m", "s"]):
				return "row %d holds a %s on way '%s'" % [r, k, way]
			if r == 1 and not (k == "fight" or (k == "elite" and way == "d")):
				return "row 1 holds a %s" % k
			if way == "s" and k in ["elite", "works", "card"]:
				return "row %d: the safer way holds a %s" % [r, k]
			if way == "d" and k in ["rest", "supply"]:
				return "row %d: the riskier way holds a %s" % [r, k]
			if k == "rest":
				rests += 1
				st["heal"] = int(st.get("heal", 0)) + 1
				if way != "s" or not Runs.HEAL_ROWS.has(r) or r <= 1 or n == 1:
					return "the Healing station stands on way %s in row %d" % [way, r]
			st["k_" + k + "_" + way] = int(st.get("k_" + k + "_" + way, 0)) + 1
			var to: Array = p.to
			if to.is_empty() or to.size() > 3:
				return "row %d platform %d has %d ways on" % [r, i, to.size()]
			st["out%d" % to.size()] = int(st.get("out%d" % to.size(), 0)) + 1
			if r == last:
				continue
			for j in to:
				if int(j) < 0 or int(j) >= m[r + 1].size():
					return "row %d: a way to nowhere" % r
				var w2 := String(m[r + 1][int(j)].l)
				if (way == "d" and w2 == "s") or (way == "s" and w2 == "d"):
					return "row %d: a way straight from the riskier side to the safer (or back)" % r
		if r == 1 and n < 2:
			return "row 1 has one platform"
	if rests > 1 or singles > 2:
		return "%d Healing stations, %d forced rows" % [rests, singles]
	# every path, walked: it reaches the boss and fights enough (the boss counted)
	var least := 99
	var stack: Array = [[0, 0, 0]]
	var seen_p := {}
	while not stack.is_empty():
		var cur: Array = stack.pop_back()
		var r: int = cur[0]
		var f: int = int(cur[2]) + (1 if Runs.is_fight(String(m[r][int(cur[1])].k)) else 0)
		seen_p["%d:%d" % [r, int(cur[1])]] = true
		if r == Runs.STEPS:
			least = mini(least, f)
			continue
		for j in m[r][int(cur[1])].to:
			stack.append([r + 1, int(j), f])
	var total := 0
	for row in m:
		total += row.size()
	if seen_p.size() != total:
		return "a platform cannot be reached"
	if least < Runs.MIN_FIGHTS or least != Runs.min_fights(m):
		return "a path fights only %d times" % least
	return ""

func _check_route() -> void:
	for route in Runs.ROUTES:
		var st := {}
		var shapes := {}
		for sd in range(1, 201):
			var seed_n: int = sd * 7919 + 13
			shapes[Runs.shape_of(seed_n, route)] = true
			var bad := _route_map_bad(Runs.build_map(seed_n, route), seed_n, route, st)
			if bad != "":
				_expect(false, "the Star Route map, route %d seed %d (%s): %s" % [route, seed_n, Runs.shape_of(seed_n, route), bad])
				return
		_expect(shapes.size() == Runs.SHAPES.size() and Runs.SHAPES.size() >= 5, "route %d: every family of layout comes up in 200 seeds (%d of %d)" % [route, shapes.size(), Runs.SHAPES.size()])
		_expect(int(st.get("w1", 0)) > 20 and int(st.get("w2", 0)) > 100 and int(st.get("w3", 0)) > 100 and int(st.get("w4", 0)) > 20, "route %d: rows of one, two, three and four stops all come up" % route)
		_expect(int(st.get("out1", 0)) > int(st.get("out2", 0)) and int(st.get("out2", 0)) > int(st.get("out3", 0)) and int(st.get("out3", 0)) > 0, "route %d: one way on is usual, two common, three rare" % route)
		var none := 200 - int(st.get("heal", 0))
		var want_none := float(Runs.NO_HEAL[route]) * 200.0
		_expect(absf(none - want_none) < 30.0, "route %d: %d of 200 boards have no Healing station (about %d wanted)" % [route, none, roundi(want_none)])
		_expect(int(st.get("k_elite_d", 0)) > int(st.get("k_fight_d", 0)) and int(st.get("k_supply_s", 0)) > 50 and int(st.get("k_card_d", 0)) + int(st.get("k_works_d", 0)) > 50, "route %d: the riskier way is mostly elites and holds stations; the safer way holds the caches" % route)
	# walking it: only along a lane; the hero ends on the platform he flew to
	var s := {"stage_unlocked": 13, "coins": 0, "crystals": 0}
	var run := Runs.new_run(0, 4242)
	_expect(int(run.at) == 0 and Runs.links(run).size() == Runs.rows(run)[1].size(), "he starts on the pad with a lane to every platform of row 1")
	var back: Dictionary = JSON.parse_string(JSON.stringify(run))   # as the save file hands it back
	_expect(not Runs.ensure_map(back) and Runs.links(back) == Runs.links(run) and Runs.nodes(back, 0) == Runs.nodes(run, 0), "a run read back from the save has the same map")
	run["map"][1][0]["k"] = "card"
	_expect(Runs.go(run, 7) == "" and Runs.go(run, 0) == "card" and String(run.node) == "card", "no lane, no flight; a lane takes him to the stop")
	var offers := Runs.card_offers(s, run)
	var uniq := {}
	var hero_now := Heroes.selected(Heroes.read(s))
	for id in offers:
		uniq[id] = true
		_expect(Cards.CARDS.has(id) and not Cards.is_evo(id) and not Cards.CARDS[id].has("building") and (not Cards.CARDS[id].has("hero") or String(Cards.CARDS[id].hero) == hero_now), "the beacon offers %s: a plain card this hero may hold" % id)
		_expect(Cards.unlock_level(id) <= Heroes.level(Heroes.read(s), hero_now), "the beacon offers %s only when the hero's level has opened it" % id)
	_expect(offers.size() == 3 and uniq.size() == 3 and offers == Runs.card_offers(s, run), "a Signal beacon offers three different cards, the same each time asked")
	Runs.take_card(run, String(offers[0]))
	_expect(int(run.cards[offers[0]]) == 1 and int(run.step) == 1 and int(run.at) == 0 and Array(run.path) == [0, 0] and not run.has("to"), "the card is carried like one picked in a fight, and he stands on the beacon")
	var top := Runs.new_run(0, 9)
	top["cards"] = {"magnet": int(Cards.CARDS["magnet"].max)}
	top["node"] = "card"
	Runs.take_card(top, "magnet")
	_expect(int(top.cards.magnet) == int(Cards.CARDS["magnet"].max), "a card is never carried past its top level")
	var nxt: Array = Runs.links(run)
	_expect(not Runs.can_go(run, 9) and Runs.has_ways(run), "a platform no way leads to cannot be flown to")
	Runs.go(run, int(nxt[-1]))
	run["node"] = "rest"   # (as if that platform were a Healing station)
	Runs.take_rest(run)
	_expect(int(run.at) == int(nxt[-1]) and int(run.step) == 2, "a station moves him onto its platform")
	# the supply cache: mending is partial, and never both mending offers at once
	var both := 0
	for sd in 300:
		var cr := Runs.new_run(0, 100 + sd)
		cr["step"] = sd % 7
		var co := Runs.cache_offers(cr)
		both += 1 if Runs.MENDS.has(co[0]) and Runs.MENDS.has(co[1]) else 0
		if co.size() != 2 or co[0] == co[1] or not Runs.CACHE.has(co[0]) or not Runs.CACHE.has(co[1]):
			_expect(false, "a supply cache offered %s" % str(co))
	_expect(both == 0, "a supply cache never offers the Medkit and the Repair crew together (%d of 300 did)" % both)
	var hurt := Runs.new_run(0, 5)
	hurt["hp"] = 0.3
	hurt["shield"] = 0.1
	hurt["hull"] = 0.5
	hurt["node"] = "supply"
	Runs.take_cache(s, hurt, "heal")
	hurt["node"] = "supply"
	Runs.take_cache(s, hurt, "patch")
	_expect(is_equal_approx(float(hurt.hp), 0.3 + Runs.CACHE_HEAL) and is_equal_approx(float(hurt.shield), 0.1 + Runs.CACHE_PATCH) and is_equal_approx(float(hurt.hull), 0.5 + Runs.CACHE_PATCH) and Runs.CACHE_HEAL < Runs.REST_HP and Runs.CACHE_PATCH < Runs.REST_BASE, "a cache mends a part, less than the Healing station")
	# THE ELITE PRIZE: offered once after a won elite, two levels, capped, survives the save
	var pr := Runs.new_run(0, 4242)
	pr["map"][1][1]["k"] = "elite"
	_expect(Runs.go(pr, 1) == "elite", "an elite platform")
	Runs.fight_done(pr, true, 0.8, 0.6, 1.0, {"magnet": 1})
	_expect(Runs.prize_due(pr) and int(pr.refreshes) == 1 and int(pr.step) == 1, "a won elite leaves a prize waiting (and still pays its card refresh)")
	_expect(not Runs.can_go(pr, int(Runs.links(pr)[0])) and Runs.go(pr, int(Runs.links(pr)[0])) == "", "he cannot fly on before the prize is taken")
	var po := Runs.prize_offers(s, pr)
	var pu := {}
	for id in po:
		pu[id] = true
		_expect(Cards.CARDS.has(id) and not Cards.is_evo(id) and not Cards.CARDS[id].has("building") and not Cards.BONDS.has(id) and (not Cards.CARDS[id].has("hero") or String(Cards.CARDS[id].hero) == hero_now), "the prize offers %s: a plain card this hero may hold" % id)
	_expect(po.size() == 3 and pu.size() == 3 and po == Runs.prize_offers(s, pr), "the prize offers three different cards, the same each time asked")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(pr))
	_expect(Runs.prize_due(saved) and Runs.prize_offers(s, saved) == po, "a prize not yet taken is still there after the save is read back, with the same offers")
	var pid := String(po[0])
	for id in po:   # one that has room for both levels
		if int(Cards.CARDS[id].max) - int(Runs.card_levels(saved).get(id, 0)) >= 2:
			pid = String(id)
			break
	var lv0 := int(Runs.card_levels(saved).get(pid, 0))
	var want := mini(Runs.PRIZE_LEVELS, int(Cards.CARDS[pid].max) - lv0)
	_expect(Runs.PRIZE_LEVELS == 2 and Runs.prize_gain(saved, pid) == want and Runs.take_prize(s, saved, pid) == want and int(saved.cards[pid]) == lv0 + want, "the prize card %s is carried at two levels at once (%d -> %d)" % [pid, lv0, lv0 + want])
	var after := str(saved.cards)
	_expect(not Runs.prize_due(saved) and Runs.prize_offers(s, saved).is_empty() and Runs.take_prize(s, saved, pid) == 0 and str(saved.cards) == after, "a prize cannot be taken twice")
	_expect(Runs.can_go(saved, int(Runs.links(saved)[0])), "and then he flies on")
	var cap := Runs.new_run(0, 9)
	cap["cards"] = {"magnet": int(Cards.CARDS["magnet"].max) - 1}
	_expect(Runs.prize_gain(cap, "magnet") == 1, "a prize never carries a card past its top level")
	cap["cards"] = {"magnet": int(Cards.CARDS["magnet"].max)}
	_expect(Runs.prize_gain(cap, "magnet") == 0 and Runs.prize_gain(cap, "storm_volley") == 0, "nothing for a card at its top, nothing for an evolution")
	var skip: Dictionary = JSON.parse_string(JSON.stringify(pr))
	_expect(Runs.take_prize(s, skip, "not_a_card") == 0 and not Runs.prize_due(skip) and int(skip.cards.magnet) == 1, "a card that is not on offer gives nothing, and the prize is spent")
	var plain := Runs.new_run(0, 4242)
	plain["map"][1][1]["k"] = "fight"
	Runs.go(plain, 1)
	Runs.fight_done(plain, true, 1.0, 1.0, 1.0, {})
	var lost := Runs.new_run(0, 4242)
	lost["map"][1][1]["k"] = "elite"
	Runs.go(lost, 1)
	Runs.fight_done(lost, false, 0.0, 0.0, 0.0, {})
	_expect(not Runs.prize_due(plain) and not Runs.prize_due(lost) and int(plain.get("refreshes", 0)) == 0, "a plain fight pays no prize; a lost elite pays none")
	_expect(Runs.stage_for(pr, "elite") == Runs.stage_for(pr, "fight") + (Runs.FIRST_UP if Runs.stage_i(pr) == 0 else Runs.ELITE_UP), "an elite is fought further up than a plain fight")
	var bossy := Runs.new_run(1, 1)
	bossy["fams"] = [0, 0, 0]
	bossy["node"] = "boss"
	_expect(is_equal_approx(Runs.step_hp(bossy), Runs.RUN_HP * Runs.BOSS_HP * Runs.FIRST_FINAL_HP * Runs.MINI_PLATFORM_HP), "the final platform is tougher by BOSS_HP")
	# an old save: a run under way with no map
	var old := Runs.new_run(1, 555)
	old.erase("map")
	old.erase("at")
	old.erase("path")
	old["step"] = 3
	_expect(Runs.ensure_map(old) and Array(old.path).size() == 4 and not Runs.links(old).is_empty() and Runs.rows(old)[3].size() > int(old.at), "an old run without a map gets one, the hero on the row his step says")
	# a run begun before the lanes: its map (two or three platforms a row, no lane marks) still walks
	var pre := Runs.new_run(0, 31)
	pre.erase("board")
	pre["map"] = [[{"k": "start", "to": [0, 1]}], [{"k": "fight", "to": [0]}, {"k": "elite", "to": [0, 1]}], [{"k": "rest", "to": [0]}, {"k": "fight", "to": [0]}]]
	for r in range(3, Runs.STEPS):
		pre["map"].append([{"k": "fight", "to": [0]}])
	pre["map"].append([{"k": "boss", "to": []}])
	pre = JSON.parse_string(JSON.stringify(pre))
	_expect(not Runs.ensure_map(pre) and Runs.links(pre) == [0, 1] and Runs.lane_at(pre, 1, 0) == "" and not Runs.has_ways(pre) and Runs.go(pre, 1) == "elite", "a map from before the lanes is kept and walks as it did")


# THE BOARD (stepping stones, debris, slipstreams): the rules of one map's board, read from the raw
# data (not through Runs.hops): "" = fine
func _board_bad(m: Array, b: Array, seed_n: int, route: int, st: Dictionary) -> String:
	if b.size() != Runs.STEPS:
		return "the board has %d gaps" % b.size()
	if str(b) != str(Runs.build_board(m, seed_n, route)):
		return "not the same board twice"
	var deads := 0
	var slips: Array = []
	for r in b.size():
		var g: Dictionary = b[r]
		var na: int = m[r].size()
		var nb: int = m[r + 1].size()
		var slip_k := int(g.get("slip", {}).get("k", -1))
		var n := 0
		for k in Runs.SLOTS:
			if float(Runs.SLOT_X[k]) * 456.0 - 24.0 < 16.0 or float(Runs.SLOT_X[k]) * 456.0 + 24.0 > 440.0:
				return "a stone slot too near the screen edge"
			if int(g.s[k]) == 0:
				if not Array(g.i[k]).is_empty() or not Array(g.o[k]).is_empty():
					return "gap %d: a missing stone has ways" % r
				continue
			n += 1
			if Array(g.i[k]).is_empty():
				return "gap %d stone %d: no stop can hop onto it" % [r, k]
			for c in g.i[k]:
				if not Runs.touches(na, int(c), k):
					return "gap %d stone %d: a hop from a stop that does not touch it" % [r, k]
			for c in g.o[k]:
				if not Runs.touches(nb, int(c), k):
					return "gap %d stone %d: a hop to a stop that does not touch it" % [r, k]
			var side: bool = (k > 0 and int(g.x[k - 1]) == 1) or (k < Runs.SLOTS - 1 and int(g.x[k]) == 1)
			if k == slip_k:
				# THE SLIPSTREAM: its own stone, a landing two rows on, never the boss, the Healing station, or the other extreme
				var to := int(g.slip.to)
				if side or not Array(g.o[k]).is_empty() or r < 1 or r + 2 > Runs.STEPS - 1 or to < 0 or to >= m[r + 2].size():
					return "gap %d: a slipstream that is not a launcher onto a platform two rows on" % r
				var land: Dictionary = m[r + 2][to]
				if String(land.k) == "rest" or String(land.k) == "boss":
					return "gap %d: a slipstream lands on a %s" % [r, String(land.k)]
				for c in g.i[k]:
					var w1 := String(m[r][int(c)].l)
					if (w1 == "d" and String(land.l) == "s") or (w1 == "s" and String(land.l) == "d"):
						return "gap %d: a slipstream from one extreme to the other" % r
				if absf(Runs.stop_x(m[r + 2].size(), to) - float(Runs.SLOT_X[k])) > Runs.SLIP_REACH + 0.001:
					return "gap %d: a slipstream thrown too far across" % r
				slips.append([r, k, to])
			elif Array(g.o[k]).is_empty() and not side:
				deads += 1
		for k in Runs.SLOTS - 1:
			if int(g.x[k]) == 1 and (int(g.s[k]) == 0 or int(g.s[k + 1]) == 0):
				return "gap %d: a sideways hop to a missing stone" % r
		if n < 2 or n > Runs.SLOTS:
			return "gap %d has %d stones" % [r, n]
		# what each stop reaches through this gap is exactly its links on the map
		for i in na:
			var seen := {}
			var todo: Array = []
			for k in Runs.SLOTS:
				if int(g.s[k]) == 1 and Array(g.i[k]).has(i):
					todo.append(k)
			var got := {}
			while not todo.is_empty():
				var s: int = todo.pop_back()
				if seen.has(s):
					continue
				seen[s] = true
				for a in g.o[s]:
					got[int(a)] = true
				for nbr in [s - 1, s + 1]:
					if nbr >= 0 and nbr < Runs.SLOTS and int(g.s[nbr]) == 1 and int(g.x[mini(s, nbr)]) == 1:
						todo.append(nbr)
			var reach: Array = got.keys()
			reach.sort()
			var want: Array = []
			for j in m[r][i].to:
				want.append(int(j))
			want.sort()
			if reach != want:
				return "gap %d: stop %d reaches %s through the stones, the map says %s" % [r, i, str(reach), str(want)]
	if deads < Runs.DEAD_MIN or deads > Runs.DEAD_MAX:
		return "%d dead ends" % deads
	if slips.size() > Runs.SLIP_MAX:
		return "%d slipstreams" % slips.size()
	st["slips"] = int(st.get("slips", 0)) + slips.size()
	st["with_slip"] = int(st.get("with_slip", 0)) + (1 if not slips.is_empty() else 0)
	# every path, slipstreams ridden or not, still fights enough
	var least := 99
	var stack: Array = [[0, 0, 0]]
	while not stack.is_empty():
		var cur: Array = stack.pop_back()
		var r: int = cur[0]
		var i: int = cur[1]
		var f: int = int(cur[2]) + (1 if Runs.is_fight(String(m[r][i].k)) else 0)
		if r == Runs.STEPS:
			least = mini(least, f)
			continue
		for j in m[r][i].to:
			stack.append([r + 1, int(j), f])
		for sl in slips:
			if int(sl[0]) == r and Array(b[r].i[int(sl[1])]).has(i):
				stack.append([r + 2, int(sl[2]), f])
	if least < Runs.MIN_FIGHTS:
		return "over the slipstreams a path fights only %d times" % least
	return ""

func _check_board() -> void:
	var dead_seen := 0
	var st := {}
	for route in Runs.ROUTES:
		for sd in range(1, 201):
			var seed_n: int = sd * 7919 + 13
			var run := Runs.new_run(0, seed_n, route)
			var bad := "" if Runs.has_board(run) else "no board"
			if bad == "":
				bad = _board_bad(run.map, run.board, seed_n, route, st)
			# a walk from the pad to the boss, hop by hop, without a retreat (the first way on at every stop)
			if bad == "":
				var w: Dictionary = JSON.parse_string(JSON.stringify(run))   # as the save hands it back
				while int(w.step) < Runs.STEPS and bad == "":
					var to: int = Runs.links(w)[(sd + int(w.step)) % Runs.links(w).size()]
					var way := Runs.route_to(w, to)
					if way.is_empty():
						bad = "no stones lead on from row %d" % int(w.step)
						break
					for k in way:
						if Runs.is_dead_end(w, int(w.step), int(k)) or not Runs.hop(w, int(k)):
							bad = "row %d: the hop onto stone %d was refused" % [int(w.step), int(k)]
					if bad == "" and (not Runs.hops(w).stops.has(to) or Runs.go(w, to) == ""):
						bad = "row %d: the stop is not beside the last stone" % int(w.step)
					Runs._advance(w)
				if bad == "" and (Runs.retreats_left(w) != Runs.RETREATS or Array(w.stones).size() != Runs.STEPS):
					bad = "the walk used a retreat or lost its trail"
			# every dead end: he can hop onto it, nothing leads on, ONE retreat frees him and another way is open
			for r in Runs.STEPS:
				for k in Runs.SLOTS:
					if bad != "" or not Runs.is_dead_end(run, r, k):
						continue
					dead_seen += 1
					var t: Dictionary = run.duplicate(true)
					t["step"] = r
					t["at"] = int(t.board[r].i[k][0])
					var before: Dictionary = Runs.hops(t)
					if not Runs.hop(t, k) or not Runs.hops(t).stones.is_empty() or not Runs.hops(t).stops.is_empty() or not Runs.links(t).is_empty() or Runs.slip_to(t) >= 0:
						bad = "gap %d stone %d: not a dead end he can hop onto" % [r, k]
					elif not Runs.retreat(t) or Runs.on_stone(t) != -1 or Runs.retreats_left(t) != Runs.RETREATS - 1 or str(Runs.hops(t)) != str(before) or before.stones.size() < 2:
						bad = "gap %d stone %d: one retreat does not free him" % [r, k]
					t["retreats"] = 0
					if bad == "" and Runs.hops(t).stones.has(k):
						bad = "gap %d stone %d: a dead end is offered with no retreat left" % [r, k]
			if bad != "":
				_expect(false, "the Star Route board, route %d seed %d (%s): %s" % [route, seed_n, String(run.get("shape", "")), bad])
				return
	_expect(dead_seen >= 200, "every map has a dead end (%d on 200 maps)" % dead_seen)
	_expect(int(st.get("with_slip", 0)) >= 150 and int(st.get("slips", 0)) == int(st.get("with_slip", 0)), "most boards have a slipstream, never two (%d of 200; %d slipstreams in all)" % [int(st.get("with_slip", 0)), int(st.get("slips", 0))])
	# riding a slipstream: two rows on in one flight, the row between passed but not cleared
	var rode := false
	for sd in range(1, 60):
		var sr := Runs.new_run(0, sd * 7919 + 13)
		for r in range(1, Runs.STEPS - 2):
			var sl: Dictionary = Runs.slip_of(sr, r)
			if rode or sl.is_empty():
				continue
			rode = true
			sr["step"] = r
			sr["cleared"] = r
			sr["path"] = range(r + 1)
			sr["at"] = int(sr.board[r].i[int(sl.k)][0])
			var plain := Runs.stage_for(sr, "fight")
			_expect(Runs.slip_to(sr) == -1 and Runs.hops(sr).stones.has(int(sl.k)) and Runs.hop(sr, int(sl.k)), "a launcher is hopped onto like a stone")
			_expect(Runs.slip_to(sr) == int(sl.to) and Runs.hops(sr).stops.is_empty() and Runs.links(sr).is_empty(), "standing on it, the only way on is its throw")
			var saved: Dictionary = JSON.parse_string(JSON.stringify(sr))
			_expect(Runs.slip_to(saved) == int(sl.to), "and that survives the save")
			var kind := Runs.go_slip(sr)
			_expect(kind == Runs.kind_at(sr, r + 2, int(sl.to)) and kind != "" and bool(sr.skip) and Runs.eff_step(sr) == r + 1 and Runs.step_hp(sr) > Runs.FIRST_HP * Runs.RUN_HP * (1.0 + Runs.STEP_HP * r) * Runs.family_ease(sr) * 0.999, "the throw lands him on a stop two rows on; its fight is a row tougher")
			_expect(Runs.stage_for(sr, "fight") >= plain - 2, "and is built from a stage about as late")
			Runs._advance(sr)
			_expect(int(sr.step) == r + 2 and int(sr.at) == int(sl.to) and int(sr.cleared) == r + 1 and Array(sr.path).size() == r + 3 and int(sr.path[r + 1]) == -1 and not sr.has("skip") and Array(sr.stones).size() == 2, "the row between is passed, not cleared: the run is two rows on, one stop richer")
			_expect(Runs.reward(sr).is_empty(), "a stage not finished pays nothing yet")
	_expect(rode, "a slipstream was found and ridden")
	# hop by hop
	var run := Runs.new_run(0, 4242)
	var h0: Dictionary = Runs.hops(run)
	_expect(Runs.has_board(run) and Runs.on_stone(run) == -1 and h0.stops.is_empty() and not h0.stones.is_empty(), "from a stop he can hop only onto stepping stones")
	_expect(not Runs.can_retreat(run) and not Runs.retreat(run), "there is no retreat from a stop")
	var far := -1
	for k in Runs.SLOTS:
		if not h0.stones.has(k):
			far = k
	_expect(far < 0 or not Runs.hop(run, far), "a stone that is not beside him, missing, or behind debris cannot be hopped onto")
	var k0: int = h0.stones[0]
	_expect(Runs.hop(run, k0) and Runs.on_stone(run) == k0 and int(run.step) == 0 and int(run.get("cleared", 0)) == 0, "a stone costs nothing and triggers nothing")
	var h1: Dictionary = Runs.hops(run)
	_expect(not h1.stops.is_empty() and Runs.nodes(run, 0).size() == Runs.links(run).size() and not Runs.links(run).is_empty(), "from a stone: the stops beside it; nodes() answers with the stops it leads to")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(run))
	_expect(Runs.on_stone(saved) == k0 and str(Runs.hops(saved)) == str(h1) and Runs.links(saved) == Runs.links(run), "where he stands on the board survives the save")
	_expect(Runs.can_retreat(run) and Runs.retreat_to(run) == -1 and Runs.retreat(run) and Runs.on_stone(run) == -1 and Runs.retreats_left(run) == Runs.RETREATS - 1 and str(Runs.hops(run)) == str(h0), "a retreat steps him back one hop and is spent")
	Runs.hop(run, k0)
	Runs.retreat(run)
	Runs.hop(run, k0)
	_expect(Runs.retreats_left(run) == 0 and not Runs.can_retreat(run) and not Runs.retreat(run), "two retreats a run, then none")
	var to_i: int = Runs.hops(run).stops[0]
	var kind := Runs.go(run, to_i)
	_expect(kind != "" and Runs.hops(run).stones.is_empty() and Runs.hops(run).stops.is_empty() and not Runs.can_retreat(run), "landed on a stop: no hop and no retreat until it is done")
	Runs.fight_done(run, true, 1.0, 1.0, 1.0, {})
	_expect(int(run.step) == 1 and int(run.at) == to_i and Runs.on_stone(run) == -1 and not run.has("trail") and Array(run.stones) == [[k0]], "the stop done: he stands on it, the stones he walked are his trail")
	var old := Runs.new_run(0, 31)
	old.erase("board")
	_expect(Runs.ensure_map(old) and Runs.has_board(old) and str(old.board) == str(Runs.new_run(0, 31).board), "a laned run saved before the board gets its board")

# THREE LIVES, THEN A LOCKOUT (Runs, 2026-11-27); who you face; a new seed every run
func _check_lives() -> void:
	var s := {"stage_unlocked": 13, "coins": 0, "crystals": 0}
	Runs.NOW = 1000000
	var run := Runs.new_run(0, 4242)
	run["hp"] = 0.55
	run["shield"] = 0.4
	run["hull"] = 0.9
	run["cards"] = {"magnet": 2}
	run["boosts"] = {"guns": 1}
	var k0: int = Runs.hops(run).stones[0]
	Runs.hop(run, k0)
	var to_i: int = Runs.hops(run).stops[0]
	var kind := Runs.go(run, to_i)
	var st0 := Runs.stage_for(run, kind)
	var v0 := str(Runs.vary(run))
	var before := JSON.stringify([run.hp, maxf(float(run.shield), Runs.LIFE_MEND), run.hull, run.cards, run.boosts, run.step, run.at, run.cleared, run.path])
	Runs.fight_done(run, false, 0.0, 0.0, 0.0, {"magnet": 3, "heavy_bolts": 1})
	_expect(Runs.lives_left(run) == Runs.LIVES - 1 and bool(run.alive) and not Runs.over(run), "a lost fight costs a life, not the run (%d lives a run)" % Runs.LIVES)
	_expect(JSON.stringify([run.hp, run.shield, run.hull, run.cards, run.boosts, run.step, run.at, run.cleared, run.path]) == before, "he is where he was before the fight, patched up to LIFE_MEND: cards, field works, the stop he stood on")
	_expect(Runs.on_stone(run) == -1 and not run.has("to") and String(run.node) == "" and not Runs.hops(run).stones.is_empty(), "back on the platform he flew from, free to hop again")
	var back: Dictionary = JSON.parse_string(JSON.stringify(run))
	_expect(Runs.lives_left(back) == Runs.LIVES - 1 and Runs.links(back).has(to_i), "the stop he failed stays open (and the lives survive the save)")
	Runs.go(back, to_i)
	_expect(Runs.stage_for(back, kind) == st0 and str(Runs.vary(back)) == v0, "tried again, it is the same fight")
	Runs.fight_done(back, false, 0.0, 0.0, 0.0, {})
	_expect(Runs.lives_left(back) == 1 and bool(back.alive), "a second loss: one life left")
	Runs.go(back, to_i)
	Runs.fight_done(back, false, 0.0, 0.0, 0.0, {})
	_expect(Runs.lives_left(back) == 0 and Runs.over(back) and not bool(back.won) and int(back.ended) == 1000000, "out of lives: the run is over")
	# (the lock, the wait between expeditions and the clock: _check_runs)
	Runs.NOW = -1
	# a new seed every run, and never the same family of layout twice running
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var last_seed := 0
	var last_shape := ""
	var same := 0
	for i in 200:
		var sd := Runs.fresh_seed(s, 0, rng)
		same += 1 if (sd == last_seed or Runs.shape_of(sd, 0) == last_shape) else 0
		last_seed = sd
		last_shape = Runs.shape_of(sd, 0)
	_expect(same == 0 and int(s.run_last.seed) == last_seed, "200 runs in a row: never the seed or the layout family of the run before")
	# who you face: by the seed and the stop, within fair limits
	var offs := {}
	var slices := {}
	for sd in range(1, 121):
		var vr := Runs.new_run(2, sd * 31)
		vr["step"] = 3
		vr["to"] = 0
		var v: Dictionary = Runs.vary(vr)
		offs[int(v.stage)] = true
		slices[int(v.wave)] = true
		var stg := Runs.stage_for(vr, "fight")
		if absi(stg - (Runs.diff_base(2) + 1)) > 1 or Runs.stage_for(vr, "boss") != Runs.diff_base(2) + Runs.FIRST_UP:
			_expect(false, "seed %d: a stop of expedition 2 fights at difficulty %d" % [sd, stg])
		var cut := Runs.fight_waves(vr, "fight")
		if cut.size() != 4 or str(cut) != str(Runs.fight_waves(vr, "fight")):
			_expect(false, "seed %d: the fight is not four waves, the same each time asked" % sd)
	_expect(offs.size() == 3 and slices.size() == 3, "the same stop meets a stage earlier, the same or later, and one of three slices of its waves, by the seed")
	var first := Runs.new_run(2, 99)
	first["to"] = 0
	_expect(int(Runs.vary(first).stage) == 0 and Runs.stage_for(first, "fight") == Runs.diff_base(2), "the first row is never moved: a gentle start")

# EXPEDITION CARDS (RouteCards, 2026-11-27): the deck, what each card gives the fight, stacking and
# caps, who gives what, pick-two, the champion, the list; and that an attempt from before them still works
func _check_route_cards() -> void:
	Runs.RC_NEW = true
	var s := {"stage_unlocked": 13, "coins": 0, "crystals": 0}
	var by := {"common": 0, "uncommon": 0, "epic": 0, "legendary": 0}
	for id in RouteCards.CARDS:
		var c: Dictionary = RouteCards.CARDS[id]
		by[String(c.tier)] += 1
		_expect(RouteCards.TIERS.has(String(c.tier)) and int(c.max) >= 1 and (c.has("stat") or c.has("card") or c.has("after") or c.has("wind") or c.has("life")), "the card %s has a tier, a max and an effect" % id)
		_expect(RouteCards.name_of(String(id), "rook") != "" and RouteCards.text_of(String(id), "rook") != "" and RouteCards.tex_of(String(id), "rook") != null, "the card %s has a name, a line and a picture" % id)
		for k in c.get("card", {}):
			var g := "sig_rook" if String(k) == "sig_*" else String(k)
			_expect(Cards.CARDS.has(g) or Cards.FUSIONS.has(g), "%s grants %s, which the fight knows" % [id, g])
			_expect(not Cards.CARDS.has(g) or int(c.card[k]) <= int(Cards.CARDS[g].max), "%s grants no more levels of %s than it has" % [id, g])
		_expect(String(c.tier) != "legendary" or int(c.max) == 1, "a legendary is held once (%s)" % id)
	_expect(int(by.common) >= 7 and int(by.uncommon) >= 8 and int(by.epic) >= 6 and int(by.legendary) >= 6, "four tiers: %s" % str(by))
	for hid in ["rook", "sparks", "frost", "hollow", "nyx", "ember"]:
		_expect(RouteCards.grant_id("l_sig", hid) == "sig_" + hid and RouteCards.name_of("l_sig", hid) == String(Cards.FUSIONS["sig_" + hid].name), "the signature legendary is %s's own" % hid)
	# a new attempt plays by them; numbers stack by multiplying, with caps
	var run := Runs.new_run(1, 4242)
	_expect(RouteCards.on(run) and RouteCards.count(run) == 0 and is_equal_approx(float(RouteCards.stats(run).dmg), 1.0), "a new attempt holds no cards")
	RouteCards.take(run, "c_dmg")
	RouteCards.take(run, "c_dmg")
	_expect(is_equal_approx(float(RouteCards.stats(run).dmg), 1.44), "two Sharpened Rounds: damage x1.2 x1.2")
	RouteCards.take(run, "u_dmg")
	_expect(is_equal_approx(float(RouteCards.stats(run).dmg), 1.44 * 1.4) and RouteCards.count(run) == 3, "and a Heavy Rounds on top: x1.4")
	for i in 9:
		RouteCards.take(run, "c_dmg")
	_expect(int(RouteCards.held(run).c_dmg) == int(RouteCards.CARDS.c_dmg.max) and not RouteCards.can_take(run, "c_dmg", s) and not RouteCards.take(run, "c_dmg"), "a card stops at its max")
	for i in 6:
		RouteCards.take(run, "c_rate")
		RouteCards.take(run, "u_rate")
		RouteCards.take(run, "c_crit")
		RouteCards.take(run, "u_guard")
	var st := RouteCards.stats(run)
	_expect(is_equal_approx(float(st.rate), RouteCards.RATE_CAP) and float(st.crit) <= RouteCards.CRIT_CAP + 0.001 and is_equal_approx(float(st.dr), RouteCards.DR_CAP) and is_equal_approx(float(st.ult), 1.0) and not RouteCards.CARDS.has("c_ult"), "the caps hold: fire rate, crit, base hits; no Quick Charge card (Rudy 2026-12-02) (%s)" % str(st))
	for k in ["c_hp", "c_shield", "c_hull", "c_coins"]:
		var one := Runs.new_run(1, 5)
		RouteCards.take(one, k)
		var key: String = RouteCards.CARDS[k].stat.keys()[0]
		_expect(is_equal_approx(float(RouteCards.stats(one)[key]), float(RouteCards.CARDS[k].stat[key])) and float(RouteCards.stats(one)[key]) > 1.0, "%s raises %s" % [k, key])
	# campaign cards and evolutions for the fight
	var fc := Runs.new_run(1, 6)
	RouteCards.take(fc, "u_pierce")
	_expect(int(RouteCards.fight_cards(fc, "rook").piercing_rounds) == 2, "Piercing Rounds: two levels at once")
	RouteCards.take(fc, "u_pierce")
	RouteCards.take(fc, "e_pierce")
	_expect(int(RouteCards.fight_cards(fc, "rook").piercing_rounds) == int(Cards.CARDS.piercing_rounds.max) and not RouteCards.can_take(fc, "u_pierce", s), "never past the campaign card's top level; nothing more of it is offered")
	RouteCards.take(fc, "e_medic")
	RouteCards.take(fc, "u_mend")
	RouteCards.take(fc, "l_storm")
	RouteCards.take(fc, "l_sig")
	var got := RouteCards.fight_cards(fc, "frost")
	_expect(int(got.field_medic) == 3 and int(got.shield_recharge) == 1 and int(got.storm_volley) == 1 and int(got.get("sig_frost", 0)) == 1 and not got.has("sig_rook"), "an epic is the card's top level; a legendary is the evolution; the signature is the hero's own")
	_expect(not RouteCards.can_take(fc, "l_storm", s) and not RouteCards.take(fc, "l_storm"), "a legendary is never held twice")
	RouteCards.take(fc, "e_wind")
	_expect(int(RouteCards.stats(fc).wind) == 1, "Second Wind")
	var l0 := Runs.lives_left(fc)
	RouteCards.take(fc, "e_life")
	_expect(int(fc.lives) == l0 + 1 and not RouteCards.take(fc, "e_life") and int(fc.lives) == l0 + 1, "Spare Wings: one more life, once")
	_expect(not RouteCards.can_take(fc, "e_pulse", {"stage_unlocked": 6}) and RouteCards.can_take(fc, "e_pulse", {"stage_unlocked": 9}), "a Core Pulse card waits for the Core Pulse")
	# healing between fights
	var hr := Runs.new_run(1, 4242)
	RouteCards.take(hr, "u_heal")
	RouteCards.take(hr, "u_heal")
	hr["node"] = "fight"
	Runs.fight_done(hr, true, 0.5, 0.4, 0.9, {"heavy_bolts": 3})
	_expect(is_equal_approx(float(hr.hp), 0.7) and is_equal_approx(float(hr.shield), 0.6) and hr.cards.is_empty(), "two Field Dressings mend 20% of his health and of the shield after a won fight; nothing picked in a fight is carried")
	# the pick a won fight pays
	_expect(Runs.prize_due(hr) and String(hr.prize_k) == "fight" and Runs.prize_picks(s, hr) == 1 and not Runs.can_go(hr, int(Runs.links(hr)[0])), "a won fight leaves a pick; he cannot fly on before it is taken")
	var po := Runs.prize_offers(s, hr)
	_expect(po.size() == 3 and po == Runs.prize_offers(s, hr) and po == Runs.prize_offers(s, JSON.parse_string(JSON.stringify(hr))), "three cards, the same each time asked and after the save")
	var n0 := RouteCards.count(hr)
	_expect(Runs.take_prizes(s, hr, [po[0], po[1]]) == 1 and RouteCards.count(hr) == n0 + 1 and not Runs.prize_due(hr) and Runs.take_prizes(s, hr, [po[2]]) == 0, "a plain fight: ONE of the three, once")
	var er := Runs.new_run(1, 4242)
	er["node"] = "elite"
	Runs.fight_done(er, true, 1.0, 1.0, 1.0, {})
	var eo := Runs.prize_offers(s, er)
	_expect(Runs.prize_picks(s, er) == 2 and Runs.take_prizes(s, er, [eo[0], "not_a_card", eo[2]]) == 2 and RouteCards.count(er) == 2 and int(er.get("refreshes", 0)) == 0, "an elite: TWO of the three")
	var sp := Runs.new_run(1, 4242)
	_expect(Runs.prize_due(sp) and String(sp.prize_k) == "card" and Runs.prize_picks(s, sp) == 1 and not Runs.can_go(sp, int(Runs.links(sp)[0])), "an attempt opens with a card to start with: one of three, before he flies")
	_expect(Runs.prize_picks(s, Runs.new_run(6, 4242)) == 2 and Runs.prize_picks(s, Runs.new_run(9, 4242)) == 3 and Runs.prize_picks(s, Runs.new_run(30, 4242)) == 3, "two to start with from expedition 5, all three from 9")
	var so := Runs.prize_offers(s, sp)
	_expect(Runs.take_prizes(s, sp, [so[1]]) == 1 and RouteCards.count(sp) == 1 and not Runs.prize_due(sp) and Runs.can_go(sp, int(Runs.links(sp)[0])), "taken, he flies")
	var lost := Runs.new_run(1, 4242)
	Runs.take_prizes(s, lost, [])
	lost["node"] = "elite"
	Runs.fight_done(lost, false, 0.0, 0.0, 0.0, {})
	_expect(not Runs.prize_due(lost), "a lost fight pays nothing")
	var fin := Runs.new_run(1, 4242)
	fin["step"] = Runs.STEPS - 1
	fin["node"] = "boss"
	Runs.fight_done(fin, true, 1.0, 1.0, 1.0, {})
	_expect(Runs.prize_due(fin) and String(fin.prize_k) == "boss" and int(fin.stage) == 1, "a stage's final platform pays its pick on the next board")
	fin["stage"] = 2
	fin["step"] = Runs.STEPS - 1
	fin["node"] = "boss"
	fin.erase("prize")
	Runs.fight_done(fin, true, 1.0, 1.0, 1.0, {})
	_expect(bool(fin.won) and not Runs.prize_due(fin), "the last one beats the expedition: no pick")
	# the beacon
	var br := Runs.new_run(1, 4242)
	br["map"][1][0]["k"] = "card"
	br.erase("prize")   # (the free first pick is not this check's: with it waiting he cannot fly, and a beacon he has not landed on gives nothing since the sweep's Runs.at_station)
	_expect(Runs.go(br, 0) == "card", "he lands on the beacon")
	var bo := Runs.card_offers(s, br)
	_expect(bo.size() == 3 and RouteCards.CARDS.has(bo[0]), "the Signal beacon offers Expedition cards")
	Runs.take_card(br, String(bo[0]))
	_expect(RouteCards.count(br) == 1 and int(br.step) == 1, "its free pick is carried, and he stands on the beacon")
	# who gives what: tiers by the kind of stop
	var seen := {"fight_up": 0, "elite_up": 0, "boss_up": 0, "card_u": 0, "card_c": 0}
	var fresh := Runs.new_run(1, 9)
	for sd in 300:
		for kind in ["fight", "elite", "boss", "champ", "card"]:
			var off := RouteCards.offers(s, fresh, kind, sd * 97 + 11)
			var tiers: Array = []
			var uniq := {}
			for id in off:
				tiers.append(RouteCards.tier_of(String(id)))
				uniq[id] = true
			var base: String = {"fight": "common", "elite": "uncommon", "boss": "epic", "champ": "legendary", "card": ""}[kind]
			var up: String = {"fight": "uncommon", "elite": "epic", "boss": "legendary", "champ": "", "card": ""}[kind]
			var bad: bool = off.size() != 3 or uniq.size() != 3
			if kind == "card":
				bad = bad or tiers.has("epic") or tiers.has("legendary")
				seen["card_u"] += tiers.count("uncommon")
				seen["card_c"] += tiers.count("common")
			else:
				bad = bad or tiers.count(base) + tiers.count(up) != 3 or tiers.count(up) > 1
				if up != "" and tiers.has(up):
					seen[kind + "_up"] += 1
			if bad:
				_expect(false, "seed %d: a %s offered %s" % [sd, kind, str(tiers)])
	_expect(int(seen.fight_up) > 60 and int(seen.fight_up) < 150 and int(seen.elite_up) > 50 and int(seen.elite_up) < 140 and int(seen.boss_up) > 20 and int(seen.boss_up) < 80, "a fight sometimes shows an uncommon, an elite an epic, a final platform a legendary (%s)" % str(seen))
	_expect(int(seen.card_u) > int(seen.card_c) * 1.5, "the beacon leans uncommon")
	_expect(RouteCards.picks_for("elite") == 2 and RouteCards.picks_for("fight") == 1 and RouteCards.picks_for("boss") == 1 and RouteCards.picks_for("champ") == 1, "only an elite is pick-two")
	# never a legendary already held, never a card at its max
	var full := Runs.new_run(1, 9)
	for id in RouteCards.CARDS:
		if RouteCards.tier_of(String(id)) == "legendary" and String(id) != "l_prism":
			RouteCards.take(full, String(id))
	for i in 9:
		RouteCards.take(full, "c_dmg")
	for sd in 60:
		var ch := RouteCards.offers(s, full, "champ", sd)
		_expect(ch.has("l_prism") and ch.size() == 3, "the one legendary left is offered, the other slots fall to the tier below")
		for id in ch + RouteCards.offers(s, full, "fight", sd):
			_expect(RouteCards.can_take(full, String(id), s), "never offered: %s, which he cannot take" % id)
	_expect(RouteCards.list(full).size() == RouteCards.held(full).size() and String(RouteCards.list(full)[0].tier) == "legendary" and int(RouteCards.tiers_held(full).legendary) == 6, "the list: every card held, best tier first")
	# the champion: at most one a board, late, never forced
	var with_champ := 0
	for sd in range(1, 301):
		var m := Runs.build_map(sd * 7919 + 13)
		var n := 0
		for r in m.size():
			for j in m[r].size():
				if String(m[r][j].k) != "champ":
					continue
				n += 1
				var ok: bool = r >= Runs.ROWS - 1 and r <= Runs.ROWS and m[r].size() >= 2 and String(m[r][j].l) == "d"
				for p in m[r - 1]:
					if Runs._has(p.to, j) and Array(p.to).size() < 2:
						ok = false
				if not ok:
					_expect(false, "seed %d: a champion in row %d that is forced or misplaced" % [sd, r])
		_expect(n <= 1, "seed %d: %d champions on one board" % [sd, n])
		with_champ += 1 if n == 1 else 0
	_expect(with_champ > 40 and with_champ < 260, "some boards have a champion, some none (%d of 300)" % with_champ)
	var cr := Runs.new_run(1, 4242)
	cr["node"] = "champ"
	cr["fams"] = [0, 0, 0]
	_expect(Runs.is_fight("champ") and is_equal_approx(Runs.step_hp(cr), Runs.RUN_HP * Runs.ELITE_HP * Runs.CHAMP_HP * Runs.FIRST_HP) and Runs.diff_stage(cr, "champ") == Runs.diff_stage(cr, "elite") + Runs.CHAMP_UP + Runs.ELITE_UP - Runs.FIRST_UP, "a champion is much harder than an elite")
	Runs.fight_done(cr, true, 1.0, 1.0, 1.0, {})
	var co := Runs.prize_offers(s, cr)
	_expect(String(cr.prize_k) == "champ" and co.size() == 3 and RouteCards.tier_of(String(co[0])) == "legendary" and RouteCards.tier_of(String(co[2])) == "legendary" and Runs.prize_picks(s, cr) == 1, "and pays a LEGENDARY pick")
	# AN ENRAGED PACK (2026-11-30): a flag on one ordinary fight platform of a later expedition's board
	var rage_chance0 := Runs.RAGE_CHANCE
	Runs.RAGE_CHANCE = 1.0
	var rage_max0 := Runs.RAGE_CHANCE_MAX
	Runs.RAGE_CHANCE_MAX = 1.0
	_expect(is_zero_approx(Runs.rage_chance(Runs.RAGE_FROM - 1)) and Runs.rage_chance(Runs.RAGE_FROM + 3) <= Runs.RAGE_CHANCE_MAX + 1.0, "no enraged pack before expedition %d" % Runs.RAGE_FROM)
	for sd in [11, 4242, 90210]:
		var early := Runs.new_run(Runs.RAGE_FROM - 1, sd)
		var rr := Runs.new_run(Runs.RAGE_FROM, sd)
		var n_rage := 0
		var cands := 0
		var at_r := -1
		var at_i := -1
		for r in rr.map.size():
			for i in rr.map[r].size():
				_expect(not bool(early.map[r][i].get("rage", false)), "seed %d: expedition %d has no enraged pack" % [sd, Runs.RAGE_FROM - 1])
				cands += 1 if r >= 2 and r < Runs.STEPS and String(rr.map[r][i].k) == "fight" else 0
				if bool(rr.map[r][i].get("rage", false)):
					n_rage += 1
					at_r = r
					at_i = i
		_expect((n_rage == 0 and cands == 0) or (n_rage == 1 and at_r >= 2 and at_r < Runs.STEPS and Runs.kind_at(rr, at_r, at_i) == "fight" and Runs.rage_at(rr, at_r, at_i) and Runs.is_fight(Runs.kind_at(rr, at_r, at_i))), "seed %d: one enraged pack, an ordinary fight after row 1 (%d at row %d)" % [sd, n_rage, at_r])
		var again2: Dictionary = JSON.parse_string(JSON.stringify(rr))
		_expect(not Runs.ensure_map(again2) and (n_rage == 0 or Runs.rage_at(again2, at_r, at_i)), "seed %d: it survives the save" % sd)
		if n_rage == 1:
			rr["step"] = at_r - 1
			rr["node"] = "fight"
			var plain_st := Runs.diff_stage(rr, "fight")
			var plain_n := 0
			for w in Runs.fight_waves(rr, "fight"):
				for spec in w:
					plain_n += int(spec[1])
			rr["rage"] = true
			var rage_n := 0
			for w in Runs.fight_waves(rr, "fight"):
				for spec in w:
					rage_n += int(spec[1])
			_expect(Runs.diff_stage(rr, "fight") == mini(plain_st + Runs.RAGE_UP, StageData.MAX_STAGE) and rage_n > plain_n, "seed %d: an enraged pack is fought further up with more bugs (%d against %d)" % [sd, rage_n, plain_n])
			Runs.fight_done(rr, true, 1.0, 1.0, 1.0, {})
			var ro := Runs.prize_offers(s, rr)
			_expect(String(rr.get("prize_k", "")) == "rage" and not Runs.raged(rr) and Runs.prize_picks(s, rr) == 1 and ro.size() == 3 and RouteCards.tier_of(String(ro[0])) != "common", "seed %d: it pays one pick of an elite-grade offer, and the flag is gone from the run" % sd)
	Runs.RAGE_CHANCE = rage_chance0
	Runs.RAGE_CHANCE_MAX = rage_max0
	# an attempt from before the cards keeps levelling in its fights
	Runs.RC_NEW = false
	var old := Runs.new_run(1, 4242)
	old["node"] = "fight"
	Runs.fight_done(old, true, 0.5, 0.5, 0.5, {"heavy_bolts": 2})
	_expect(not RouteCards.on(old) and int(old.cards.heavy_bolts) == 2 and not Runs.prize_due(old), "an attempt from before the Expedition cards keeps the cards it picks in its fights")
	# LEAVE, GET STRONGER, COME BACK (Rudy 2026-11-27): the attempt holds no copy of the hero. It carries
	# SHARES (health, shield, hull) and cards; every fight reads his upgrades from the save as they are then.
	Runs.RC_NEW = true
	var gs := {"stage_unlocked": 13, "coins": 0, "crystals": 0}
	var hsel := Heroes.selected(Heroes.read(gs))
	var att := Runs.start(gs)
	Runs.take_prizes(gs, att, ["c_dmg"] if Runs.prize_offers(gs, att).has("c_dmg") else [String(Runs.prize_offers(gs, att)[0])])
	att["hp"] = 0.5
	gs["run"] = att
	var hp0 := float(Heroes.stats(gs).hp)
	var snap := JSON.stringify(att)
	for k in att:
		_expect(not (String(k) in ["hero", "level", "atk", "damage", "weapon", "base", "talents", "stats"]), "the attempt keeps a copy of the hero's '%s'" % String(k))
	var hd := Heroes.read(gs)
	hd.levels[hsel] = int(hd.levels.get(hsel, 1)) + 9
	gs["hero"] = hd
	_expect(float(Heroes.stats(gs).hp) > hp0 and JSON.stringify(Runs.active(gs)) == snap, "levelling the hero between two fights of an attempt: the next fight reads the stronger hero, the attempt is untouched")
	_expect(is_equal_approx(float(Runs.active(gs).hp), 0.5) and float(Heroes.stats(gs).hp) * 0.5 > hp0 * 0.5 and RouteCards.count(Runs.active(gs)) == 1, "his health is carried as a SHARE (half of more is more), and his cards are still his")
	Runs.RC_NEW = false

# WAVE 1 OF THE NEW HEROES (2026-12-05, REVIEW-new-heroes-wave1.md): six more in ROSTER, none in the twelve every
# player list walks until his fight body is painted (the release switch); dev mode shows the ones whose kit is built.
# Every built one has every table entry, stays inside the stat band of the twelve, and his own tricks work.
func _check_wave1() -> void:
	var want := {"cinder": [1, "solar"], "tusk": [1, "frost"], "prism": [4, "ion"], "arc": [3, "scavenger"], "solstice": [4, "scavenger"], "berg": [5, "frost"]}
	_expect(Heroes.WAVE1.size() == 6 and Heroes.ROSTER.size() == 18 and Heroes.ORDER.size() == 12, "wave 1: six new heroes in the roster, the twelve unchanged")
	for id in want:
		_expect(Heroes.ROSTER.has(id) and Heroes.rarity(id) == int(want[id][0]) and Heroes.element_of(id) == String(want[id][1]) and not Heroes.ORDER.has(id), "wave 1: %s is %s %s (rarity by looks) and not in the twelve" % [id, Heroes.rarity_name(id), Heroes.element_name(String(want[id][1]))])
		_expect(ResourceLoader.exists("res://heroes/%s/portrait.png" % id) and ResourceLoader.exists("res://heroes/%s/pose.png" % id) and ResourceLoader.exists("res://heroes/%s/turn_1.png" % id), "wave 1: %s has his menu pictures cut from his concept" % id)
		if Heroes.has_fight_art(id):   # released: Luna's fight pieces are in (Cinder and Tusk, 2026-12-05)
			_expect(Heroes.has_own_art(id) and not Heroes.art_pending(id) and Heroes.fight_art_id(id) == id and Heroes.fight_tint(id) == Color.WHITE and HeroFight.has(id), "wave 1: %s flies in his own fight pieces, untinted, and the ART COMING chip is gone" % id)
		else:
			_expect(Heroes.has_own_art(id) and Heroes.art_pending(id) and HeroFight.has(Heroes.fight_art_id(id)), "wave 1: %s shows his own face in menus and flies as the stand-in (ART COMING)" % id)
	# THE RELEASE SWITCH: a fight body = released (every pool, list and count); none yet = in no pool, list or count;
	# dev mode shows the built ones only. Cinder and Tusk are released since 2026-12-05 (REVIEW-cinder-tusk-fight.md),
	# Prism, Arc, Solstice and Berg the same day (REVIEW-wave1-fight-four.md): all six.
	var rel: Array = []
	var wait: Array = []
	for id in Heroes.WAVE1:
		(rel if Heroes.has_fight_art(String(id)) else wait).append(String(id))
	_expect(wait.is_empty() and rel.size() == Heroes.WAVE1.size(), "release switch: all six of wave 1 have their fight bodies (%s released)" % ", ".join(rel))
	# the held-back path keeps its checks: Berg is played as a hero whose fight body is not in yet (the cached answer
	# of has_fight_art is faked for this block only, and forgotten at its end)
	var faked := ""
	if wait.is_empty():
		faked = "berg"
		Heroes._own_fight[faked] = false
		rel.erase(faked)
		wait.append(faked)
	var dev0: bool = DevTools.on
	DevTools.on = false
	for id in wait:
		_expect(not Heroes.released(String(id)) and not Heroes.shown(String(id)), "release switch: %s is not released before his fight body" % id)
	for id in rel:
		_expect(Heroes.released(String(id)) and Heroes.shown(String(id)), "release switch: %s is released once his fight body is in" % id)
	_expect(Heroes.pool() == Heroes.ORDER + rel and Heroes.list() == Heroes.ORDER + rel, "release switch: the pools and the roster are the twelve and the released (%d)" % Heroes.pool().size())
	for r in range(1, 6):
		for id in Beacons.of_rarity(r):
			_expect(not wait.has(String(id)), "release switch: %s is not in the beacon pool" % id)
	for id in rel:
		_expect(Beacons.of_rarity(Heroes.rarity(String(id))).has(id), "release switch: %s is in the beacon pool of his rarity" % id)
	for id in Beacons.shop_heroes({}):
		_expect(not wait.has(String(id)), "release switch: %s is not in the Marks shop" % id)
	for id in rel:
		_expect(Beacons.shop_heroes({}).has(id), "release switch: the Marks shop sells %s" % id)
	_expect(int(Codex.count({}, "heroes")[1]) == Heroes.pool().size(), "release switch: the collection book counts every released hero (%d)" % Heroes.pool().size())
	var w1_cards := 0
	var wait_cards := 0
	for cid in Cards.CARDS:
		var ch := String(Cards.CARDS[cid].get("hero", ""))
		if Heroes.WAVE1.has(ch):
			w1_cards += 1
			if wait.has(ch):
				wait_cards += 1
	_expect(w1_cards == Heroes.KIT_DONE.size() and int(Codex.count({}, "cards")[1]) == Cards.CARDS.size() - wait_cards, "release switch: the book's cards leave out the unreleased heroes' own cards, and take in the released ones'")
	var held: String = String(wait[0]) if not wait.is_empty() else ""
	if held != "":
		var shard_sv := {"hero": {"selected": held, "owned": ["rook"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
		for stg in [5, 15, 25, 35, 45, 55]:
			_expect(not wait.has(Heroes.hero_for_planet_owned(Heroes.read(shard_sv), stg, held)), "release switch: boss shards never go to an unreleased hero (stage %d)" % stg)
		var qs := {}
		HeroQuests.add(qs, held, {"kills": 50, "won": true})
		_expect(not qs.has("hero_q") or not Dictionary(qs.hero_q).has(held), "release switch: a fight with an unreleased hero leaves no quest tally in the save")
		var sel := {"hero": {"selected": held, "owned": ["rook", held], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
		_expect(Heroes.selected(Heroes.read(sel)) == "rook" and Arsenal.raw_selected(sel) == "rook", "release switch: a new hero picked in dev mode falls back to Rook once dev mode is off")
	for id in rel:
		_wave1_released_ok(String(id))
	DevTools.on = true
	for id in Heroes.WAVE1:
		_expect(Heroes.shown(String(id)) == Heroes.KIT_DONE.has(id) and Heroes.released(String(id)) == rel.has(id), "release switch: dev mode shows %s only if his kit is built, and releases only the ones with a fight body" % id)
	_expect(Heroes.list().size() == 12 + Heroes.KIT_DONE.size() and Heroes.pool().size() == 12 + rel.size(), "release switch: dev mode lists the built new heroes, the pools hold the released ones")
	if held != "":
		var sel2 := {"hero": {"selected": held, "owned": ["rook", held], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
		_expect(Heroes.selected(Heroes.read(sel2)) == held and Arsenal.raw_selected(sel2) == held, "release switch: dev mode flies the new hero")
	DevTools.on = dev0
	if faked != "":
		Heroes._own_fight.erase(faked)
		_expect(Heroes.released(faked) and Heroes.pool().size() == 12 + Heroes.WAVE1.size() and int(Codex.count({}, "heroes")[1]) == 18, "release switch: %s is back in every pool once his fight body is seen again (18 heroes)" % faked)
		# (review 2026-12-05: the held-back block took him out of `rel`, so the release checks above skipped him: run them now)
		DevTools.on = false
		_wave1_released_ok(faked)
		DevTools.on = dev0
	for id in ["prism", "arc", "solstice", "berg"]:
		var parts: Array = ["body", "helmet", "arm", "flame"]
		for k in ["flipper", "leg_l", "leg_r"]:
			if HeroFight.SETS[id].has(k):
				parts.append(k)
		for ex in HeroFight.SETS[id].get("extras", []):
			parts.append(String(ex.p))
		var miss: Array = []
		for p in parts:
			if not ResourceLoader.exists("res://heroes/%s/fight/%s.png" % [id, p]):
				miss.append(p)
		_expect(miss.is_empty() and HeroFight.has(id) and ResourceLoader.exists("res://heroes/%s/fight/top_%s.png" % [id, Arsenal.first(id)]), "release: %s has every fight piece his kit names, and his weapon from above (missing %s)" % [id, str(miss)])
	# ARC READS AT FIGHT SIZE (Luna's dev479 review): his own light (aura + edge), an electric outline, brighter coils;
	# NO other hero (or look) carries any of it, and every other outline is the shared one
	var rd := ""
	var au: Dictionary = HeroFight.SETS["arc"].get("aura", {})
	for key in ["at", "r", "col", "a", "edge", "edge_a", "edge_d"]:
		if not au.has(key):
			rd += " Arc's aura lacks %s" % key
	if not au.is_empty() and (float(au.a) > 0.3 or float(au.edge_a) > 0.35):   # (subtle: never a bright disc that reads as a power-up)
		rd += " Arc's light is too strong (%.2f / %.2f)" % [float(au.a), float(au.edge_a)]
	var lifted := 0
	for ex in HeroFight.SETS["arc"].get("extras", []):
		if (ex as Dictionary).has("lift"):
			lifted += 1
	if lifted != 2:
		rd += " Arc's two coils are not lifted (%d)" % lifted
	var others: Array = HeroFight.SETS.keys() + HeroFight.LOOK_SETS.keys()
	for key in others:
		if String(key) == "arc":
			continue
		var kt: Dictionary = HeroFight.SETS[key] if HeroFight.SETS.has(key) else HeroFight.LOOK_SETS[key]
		if kt.has("aura") or kt.has("rim"):
			rd += " %s has an aura or a rim of its own" % String(key)
		for ex in kt.get("extras", []):
			if (ex as Dictionary).has("lift"):
				rd += " %s has a lifted piece" % String(key)
	var fh0 := PilotRig.fight_hero
	PilotRig.fight_hero = "rook"
	var rook_rim := HeroFight.rim_of()
	var rook_aura := HeroFight.aura_of()
	PilotRig.fight_hero = "arc"
	var arc_rim := HeroFight.rim_of()
	PilotRig.fight_hero = fh0
	if rook_rim != PilotRig.RIM or not rook_aura.is_empty() or arc_rim == PilotRig.RIM:
		rd += " the outline / aura do not follow the hero (rook %s, arc %s)" % [str(rook_rim), str(arc_rim)]
	_expect(rd == "", "Arc reads at fight size: his own aura, edge light, outline and brighter coils; nobody else's drawing changed (%s)" % rd)
	# every built one: every table entry, in his rarity's stat band (sideways, not power creep)
	var B = load("res://battle.gd")
	var bw: Dictionary = (B as Script).get_script_constant_map()
	var dps_lo := 1e9
	var dps_hi := 0.0
	var tough_hi := 0.0
	for id in Heroes.ORDER:
		var hid := String(id)
		var cls := Arsenal.first(hid)
		var item := String(GearData.CLASS_ITEM[cls])
		var mw: Dictionary = B.menu_weapon(hid, String(GearData.SETS[GearData.ITEMS[item].set].weapon), 1, 1)
		var dps := float(mw.damage) * float(mw.get("projectiles", 1)) * maxf(float(mw.get("burst", 1)), 1.0) / float(mw.interval)
		dps_lo = minf(dps_lo, dps)
		dps_hi = maxf(dps_hi, dps)
		tough_hi = maxf(tough_hi, float(Heroes.ROSTER[hid].build.tough))
	for id in Heroes.KIT_DONE:
		var hid := String(id)
		var cls := Arsenal.first(hid)
		var item := String(GearData.CLASS_ITEM[cls])
		var key := Heroes.style_of(hid)
		_expect(key == hid and Shots.is_hero(hid) and Shots.text(key, cls) != "" and not Shots.hero_style(key, cls).is_empty(), "wave 1 %s: his own firing style" % hid)
		_expect(Heroes.PASSIVES.has(hid) and Heroes.passive_text(hid, 1) != "" and not Heroes.passive_text(hid, 10).contains("%d"), "wave 1 %s: his passive reads at every step" % hid)
		_expect(Heroes.ABILITIES.has(hid) and Heroes.ABILITY_UPS.has(hid) and Array(Heroes.ABILITY_UPS[hid]).size() == 3 and Heroes.ability_stats(hid, 3).size() >= 1, "wave 1 %s: an ability, three upgrades, its numbers" % hid)
		_expect(Chips.CHIPS.has(Heroes.veteran_chip(hid)) and Heroes.VETERAN_CHIP.has(hid), "wave 1 %s: his Lv.95 veteran chip" % hid)
		var card := Cards.hero_card(hid)
		_expect(card != "" and Cards.type_of(card) == "off" and Array(Cards.LEVELS.get(card, [])).size() == 5, "wave 1 %s: his own five-level card" % hid)
		_expect(Cards.FUSIONS.has("sig_" + hid) and String(Cards.FUSIONS["sig_" + hid].parts[0]) == card and Cards.CARDS.has(Cards.sig_partner(hid)), "wave 1 %s: his signature grows from his card with a real partner" % hid)
		_expect(Cards.evos_open(hid, 1, {}).has("sig_" + hid) and Cards.draw({}, 60, null, 99, false, [], hid).has(card), "wave 1 %s: his card and signature are on offer for him" % hid)
		_expect(Arsenal.classes(hid).size() == 1 and String(Arsenal.special(hid).get("name", "")) != "" and GearData.weapon_text(hid) != "", "wave 1 %s: one weapon, named, and a Specialty" % hid)
		_expect(Dictionary(bw.HERO_WPN).has(hid) and Dictionary(bw.HERO_WPN[hid]).has(cls), "wave 1 %s: the fight knows his %s" % [hid, cls])
		for i in WeaponSteps.LEVELS.size():
			var st: Dictionary = WeaponSteps.step(item, key, i)
			_expect(String(st.get("name", "")) != "" and String(st.get("text", "")) != "", "wave 1 %s: weapon milestone %d has a name and a line" % [hid, i])
		_expect(WeaponSteps.step(item, key, 5) != WeaponSteps.PEAK and WeaponSteps.bonus(cls, key, 30).has("atk"), "wave 1 %s: his own Lv.30 capstone, and the bonus adds up" % hid)
		for cid in ["shape2", "shape3", "cap"]:
			_expect(Chips.chip_name(cid, hid, item) != "" and Chips.text(cid, hid, item) != "", "wave 1 %s: chip %s has a name and a line" % [hid, cid])
		_expect(HeroQuests.mine_kind(hid) != "" and HeroQuests.code(hid) > 0 and HeroQuests.text(HeroQuests.mine_kind(hid), 100) != HeroQuests.mine_kind(hid), "wave 1 %s: his own quest kind, in words" % hid)
		_expect(Sfx.ALIAS.has("ab_" + hid), "wave 1 %s: his ability has a sound" % hid)
		var mw: Dictionary = B.menu_weapon(hid, String(GearData.SETS[GearData.ITEMS[item].set].weapon), 1, 1)
		var dps := float(mw.damage) * float(mw.get("projectiles", 1)) / float(mw.interval)
		_expect(dps >= dps_lo * 0.85 and dps <= dps_hi * 1.0, "wave 1 %s: his weapon (%.2f a second) inside the twelve's band (%.2f-%.2f)" % [hid, dps, dps_lo, dps_hi])
		_expect(float(Heroes.ROSTER[hid].build.tough) <= tough_hi, "wave 1 %s: no tougher than the toughest of the twelve" % hid)
	# their tricks, on a battle node with no scene (no numbers on screen, no effects)
	var bn = B.new()
	bn._mx.setup()
	bn._dmg_numbers = false
	bn._replaying = true
	bn.soldier_pos = Vector2(240.0, 600.0)
	bn._hero_id = "cinder"
	bn._hk_setup({"blast": 0.15})
	bn.weapon_id = "pulse_cannon"
	bn._wpn_dirty = true
	_expect(bn._hk == "cinder" and bool(bn._weapon().get("lob", false)), "Cinder: his launcher lobs")
	var foe: Dictionary = {"id": 7, "pos": Vector2(300.0, 300.0), "vel": Vector2.ZERO, "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	bn.enemies = [foe]
	var lb: Dictionary = {"pos": Vector2(240.0, 580.0), "vel": Vector2(0.0, -430.0), "tid": -2}
	bn._hk_lob(lb, Vector2(240.0, 580.0), Vector2.UP, 640.0, 0.6, -1)
	_expect(lb.get("ghost", false) and Vector2(lb.lob_to).distance_to(foe.pos) < 2.0 and int(lb.tid) == 7, "Cinder: a bomb is aimed at the enemy nearest his line of fire and touches nothing on the way")
	lb["splash"] = 56.0
	lb["r"] = 30.0
	for i in 40:
		if not lb.get("ghost", false):
			break
		bn._hk_move(lb, 1.0 / 60.0)
		lb.pos = Vector2(lb.pos) + Vector2(lb.vel) / 60.0
	_expect(not lb.get("ghost", false) and Vector2(lb.pos).distance_to(foe.pos) < 3.0 and float(lb.r) >= 30.0 and float(lb.ttl) <= 0.1, "Cinder: ... it comes down on that spot as a short-lived wide shot")
	bn._hk_ability("cinder", 0, 10.0, false)
	var bombs: Dictionary = bn._hk_ab[bn._hk_ab.size() - 1]
	_expect(String(bombs.kind) == "bombs" and Array(bombs.drops).size() == 8, "Cinder: Carpet Bomb drops 8 bombs")
	bn._elem_mult = 1.0
	for i in 120:
		bn._hk_tick(1.0 / 60.0)
	_expect(float(foe.hp) < 100.0, "Cinder: ... and they hurt what they land on")
	bn._hk_ab.clear()
	# Tusk: his slugs hit harder up close
	bn._hero_id = "tusk"
	bn._hk_setup({"brawl": 0.12})
	bn.weapon_id = "laser_pistol"
	bn._wpn_dirty = true
	var shot: Dictionary = {"dmg": 10.0}
	var near_d: float = bn._hk_pre(shot, {"id": 1, "pos": Vector2(240.0, 500.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}, 10.0)
	var far_d: float = bn._hk_pre(shot, {"id": 2, "pos": Vector2(240.0, 220.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}, 10.0)
	_expect(near_d > far_d * 1.4 and is_equal_approx(far_d, 10.0), "Tusk: close enemies take far more (%.1f against %.1f)" % [near_d, far_d])
	bn._hk_ability("tusk", 0, 10.0, false)
	var lane: Dictionary = {"id": 3, "pos": Vector2(250.0, 420.0), "vel": Vector2.ZERO, "hp": 500.0, "hp_max": 500.0, "r": 16.0, "type": "scout"}
	var aside: Dictionary = {"id": 4, "pos": Vector2(60.0, 420.0), "vel": Vector2.ZERO, "hp": 500.0, "hp_max": 500.0, "r": 16.0, "type": "scout"}
	bn.enemies = [lane, aside]
	for i in 40:
		bn._hk_tick(1.0 / 60.0)
	_expect(float(lane.hp) < 500.0 and float(lane.pos.y) < 420.0 and float(lane.get("freeze_t", 0.0)) > 0.0 and is_equal_approx(float(aside.hp), 500.0), "Tusk: Tusk Charge knocks back, stuns and hits what is in his lane, not beside it")
	bn._hk_ab.clear()
	# Prism: the beam splits where it strikes, and the rays dazzle
	bn._hero_id = "prism"
	bn._hk_setup({"facet": 0.12})
	bn.weapon_id = "frost_rifle"
	bn._wpn_dirty = true
	_expect(int(bn._weapon().get("refract", 0)) == 2 and not bool(bn._weapon().get("frost", true)), "Prism: his beam splits in two, and does not chill")
	var hit_foe: Dictionary = {"id": 9, "pos": Vector2(240.0, 300.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	var beam: Dictionary = {"pos": Vector2(240.0, 300.0), "vel": Vector2(0.0, -820.0), "dmg": 10.0, "refract": 2, "refract_dmg": 0.4, "hits": [], "tid": -2, "col": "cyan", "big": false, "pierce": false, "pierce_left": 0, "splash": 0.0, "spark": 0, "weld": 0, "chip": [], "charged": false, "shape": "pellet"}
	bn._shard_q = []
	bn._hk_post(beam, hit_foe, 10.0)
	_expect(bn._shard_q.size() == 2 and is_equal_approx(float(bn._shard_q[0].dmg), 4.0) and Array(bn._shard_q[0].hits).has(9) and float(bn._shard_q[0].get("dazzle", 0.0)) > 0.0 and not beam.has("refract"), "Prism: a beam that strikes splits into two rays at 40%%, which dazzle")
	_expect(Vector2(bn._shard_q[0].vel).y < 0.0 and Vector2(bn._shard_q[1].vel).y < 0.0 and Vector2(bn._shard_q[0].vel).x * Vector2(bn._shard_q[1].vel).x < 0.0, "Prism: ... fanned out ahead of it, one each side")
	var dull: Dictionary = {"id": 10, "pos": Vector2(240.0, 200.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	var dazzled: Dictionary = {"id": 11, "pos": Vector2(240.0, 200.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout", "blind_until": 99.0}
	_expect(float(bn._hk_pre({"dmg": 10.0}, dazzled, 10.0)) > float(bn._hk_pre({"dmg": 10.0}, dull, 10.0)), "Prism: a dazzled enemy takes more (his passive)")
	bn._hk_ability("prism", 0, 10.0, false)
	var kb: Dictionary = {"dmg": 10.0, "pos": Vector2(240, 590), "vel": Vector2(0, -820), "splash": 0.0, "lucky": false, "big": false, "pierce": false, "pierce_left": 0, "tid": -2}
	bn._hk_shot(kb, bn._weapon(), 0, 1, Vector2.UP, false)
	_expect(String(bn._ult_kind) == "kaleido" and int(kb.get("refract", 0)) >= 3, "Prism: Kaleidoscope makes every hit split into three")
	bn._ult_live = 0.0
	bn._ult_kind = ""
	_check_wave1_b(bn)
	bn.free()

# WAVE 1, BUILDER B: Arc's chain lightning, Solstice's motes (the summoner cap), Berg's frost aura, on the bare battle
# node _check_wave1 made; and Berg stays sideways of Tundra (the tank of his element)
# a released new hero, for a player (dev mode off): owned, he flies, has his quest ladder, and a boss of his element's
# planet pays HIS shards when he is the only owned hero of that element (flying Rook)
func _wave1_released_ok(id: String) -> void:
	var own := {"hero": {"selected": id, "owned": ["rook", id], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	_expect(Heroes.selected(Heroes.read(own)) == id and Arsenal.raw_selected(own) == id and HeroQuests.owned(own, id) and not HeroQuests.ladder(own, id).is_empty(), "release: %s, owned, flies for a player and has his quest ladder" % id)
	var mine := {"hero": {"selected": "rook", "owned": ["rook", id], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	for stg in [5, 15, 25, 35, 45, 55]:
		if String(Heroes.family(stg).weak) == Heroes.element_of(id) and Heroes.element_of(Heroes.DEFAULT) != Heroes.element_of(id):
			_expect(Heroes.hero_for_planet_owned(Heroes.read(mine), stg, "rook") == id, "release: the stage %d boss pays shards to %s, the owned hero of its weakness" % [stg, id])

func _check_wave1_b(bn) -> void:
	var t_m: Dictionary = load("res://battle.gd").menu_weapon("tundra", "pulse_cannon", 1, 1)
	var b_m: Dictionary = load("res://battle.gd").menu_weapon("berg", "pulse_cannon", 1, 1)
	_expect(float(b_m.damage) / float(b_m.interval) <= float(t_m.damage) / float(t_m.interval) and float(Heroes.ROSTER.berg.build.tough) < float(Heroes.ROSTER.tundra.build.tough), "Berg: sideways of Tundra (no more damage a second, less tough: his aura is his tanking)")
	bn._elem_mult = 1.0
	# ARC
	bn._hero_id = "arc"
	bn._hk_reset()
	bn._hk_setup({"shock": 0.15})
	bn.weapon_id = "frost_rifle"
	bn._wpn_dirty = true
	_expect(bn._hk == "arc" and int(bn._weapon().get("chain", 0)) == 2 and not bool(bn._weapon().get("frost", true)), "Arc: his bolt jumps on to two more, and does not chill")
	var struck: Dictionary = {"id": 21, "pos": Vector2(240.0, 300.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	var j1: Dictionary = {"id": 22, "pos": Vector2(320.0, 300.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	var j2: Dictionary = {"id": 23, "pos": Vector2(420.0, 300.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	var away: Dictionary = {"id": 24, "pos": Vector2(60.0, 700.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	bn.enemies = [struck, j1, j2, away]
	var bolt: Dictionary = {"pos": Vector2(240.0, 300.0), "vel": Vector2(0.0, -760.0), "dmg": 10.0, "hits": [], "tid": -2}
	var kb2: Dictionary = {"dmg": 10.0, "pos": Vector2(240, 590), "vel": Vector2(0, -760), "splash": 0.0, "lucky": false, "big": false, "pierce": false, "pierce_left": 0, "tid": -2}
	bn._hk_shot(kb2, bn._weapon(), 0, 1, Vector2.UP, false)
	bolt["chain"] = int(kb2.get("chain", 0))
	bolt["chain_k"] = float(kb2.get("chain_k", 0.0))
	bolt["chain_r"] = float(kb2.get("chain_r", 0.0))
	bn._hk_post(bolt, struck, 10.0)
	_expect(is_equal_approx(float(j1.hp), 95.5) and is_equal_approx(float(j2.hp), 95.5) and is_equal_approx(float(away.hp), 100.0) and is_equal_approx(float(struck.hp), 100.0) and not bolt.has("chain"),
		"Arc: the lightning jumps from enemy to enemy at 45%%, never back, never out of reach (%.1f, %.1f, %.1f)" % [float(j1.hp), float(j2.hp), float(away.hp)])
	_expect(float(j1.get("slow", 0.0)) >= 0.15 and float(j2.get("slow_t", 0.0)) > 0.0, "Arc: what his lightning jumps to is slowed (his passive)")
	bn._hk_card("arc_fork", 5)
	var kb3: Dictionary = kb2.duplicate()
	kb3.erase("chain")
	bn._hk_shot(kb3, bn._weapon(), 0, 1, Vector2.UP, false)
	_expect(int(kb3.get("chain", 0)) == 4 and float(kb3.chain_r) > 150.0 and float(kb3.chain_k) > 0.45 * 1.3, "Arc: Forked Bolt 5 = two more jumps, further, harder")
	var netted: Array = []
	for i in 12:
		netted.append({"id": 40 + i, "pos": Vector2(40.0 + 34.0 * i, 200.0 + 20.0 * (i % 3)), "vel": Vector2.ZERO, "hp": 500.0, "hp_max": 500.0, "r": 14.0, "type": "scout"})
	bn.enemies = netted
	bn._hk_ability("arc", 0, 10.0, false)
	var held := 0
	for e in netted:
		if float(e.hp) < 500.0 and float(e.get("freeze_t", 0.0)) >= 2.0:
			held += 1
	_expect(held == 10 and String(bn._hk_ab[bn._hk_ab.size() - 1].kind) == "net", "Storm Net: the 10 nearest are hit and held (%d)" % held)
	bn._hk_ab.clear()
	# SOLSTICE
	bn._hero_id = "solstice"
	bn._hk_reset()
	bn._hk_setup({"motes": 0.2})
	bn.weapon_id = "laser_pistol"
	bn._wpn_dirty = true
	_expect(bn._hk == "solstice" and int(bn._weapon().get("mote_every", 0)) == 5 and not bn._weapon().has("charge"), "Solstice: no charged shot; every 5th wakes a mote")
	for i in 5:
		var sb: Dictionary = kb2.duplicate()
		sb.erase("chain")
		bn._hk_shot(sb, bn._weapon(), 0, 1, Vector2.UP, false)
	_expect(bn._motes.size() == 1, "Solstice: her 5th shot wakes a mote (%d)" % bn._motes.size())
	for i in 12:
		bn._mote_wake(8.0)
	_expect(bn._motes.size() == bn.MOTE_CAP, "Solstice: never more than %d motes alive (%d)" % [bn.MOTE_CAP, bn._motes.size()])
	bn._hk_card("solstice_swarm", 3)
	for i in 12:
		bn._mote_wake(8.0)
	bn._mote_jump = true   # (Nebula, her signature)
	bn._hk_ability("solstice", 3, 10.0, false)
	_expect(bn._motes.size() == bn.MOTE_CAP_MAX and String(bn._ult_kind) == "constel", "Solstice: Star Swarm 3 and Constellation fill to %d, never past it (%d)" % [bn.MOTE_CAP_MAX, bn._motes.size()])
	var slots := {}
	for m in bn._motes:
		slots[int(m.slot)] = true
	_expect(slots.size() == bn._motes.size(), "Solstice: each mote has its own place round her")
	var target: Dictionary = {"id": 60, "pos": bn.soldier_pos + Vector2(0.0, -160.0), "hp": 1000.0, "hp_max": 1000.0, "r": 16.0, "type": "scout"}
	bn.enemies = [target]
	for m in bn._motes:
		m.cd = 0.0
	bn._mote_tick(1.0 / 60.0)
	_expect(float(target.hp) < 1000.0 and bn.MOTE_K < 1.0, "Solstice: her motes fire at the nearest enemy (%.1f left)" % float(target.hp))
	bn._ult_live = 0.0
	bn._hk_tick(1.0 / 60.0)   # Constellation ends: Supernova (upgrade 3) bursts the motes
	_expect(bn._motes.is_empty() and String(bn._ult_kind) == "", "Solstice: Supernova spends the motes as Constellation ends")
	# BERG
	bn._hero_id = "berg"
	bn._hk_reset()
	bn._hk_setup({"aura": 0.15})
	bn.weapon_id = "pulse_cannon"
	bn._wpn_dirty = true
	_expect(bn._hk == "berg" and int(bn._weapon().get("pierce1", 0)) == 2 and float(bn._weapon().get("splash", 1.0)) == 0.0, "Berg: his spike runs through two, no blast")
	var near_e: Dictionary = {"id": 70, "pos": bn.soldier_pos + Vector2(0.0, -90.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	var far_e: Dictionary = {"id": 71, "pos": bn.soldier_pos + Vector2(0.0, -400.0), "hp": 100.0, "hp_max": 100.0, "r": 16.0, "type": "scout"}
	bn.enemies = [near_e, far_e]
	bn._aura_tick(0.3)
	_expect(float(near_e.get("slow", 0.0)) >= 0.15 and float(far_e.get("slow_t", 0.0)) <= 0.0, "Berg: his frost aura slows what is near him, not what is far")
	bn._hk_ability("berg", 2, 10.0, false)
	_expect(String(bn._ult_kind) == "glacier" and bn._aura_r() >= bn.BERG_AURA_R * 2.0 and float(near_e.get("freeze_t", 0.0)) >= 2.0, "Glacier: the aura doubles; with Flash Freeze what is in it freezes")
	var shot_in: Dictionary = {"pos": bn.soldier_pos + Vector2(30.0, -60.0), "vel": Vector2(0.0, 120.0), "kind": "goo", "ph": 0.0}
	var shot_out: Dictionary = {"pos": bn.soldier_pos + Vector2(0.0, -500.0), "vel": Vector2(0.0, 120.0), "kind": "goo", "ph": 0.0}
	var boss_in: Dictionary = {"pos": bn.soldier_pos + Vector2(-30.0, -60.0), "vel": Vector2(0.0, 120.0), "kind": "orb", "ph": 0.0, "boss": true, "base": false}
	bn.enemy_bullets = [shot_in, shot_out, boss_in]
	bn._aura_tick(1.0 / 60.0)
	_expect(not bn.enemy_bullets.has(shot_in) and bn.enemy_bullets.has(shot_out) and bn.enemy_bullets.has(boss_in) and float(Vector2(boss_in.vel).y) < 120.0, "Glacier: enemy shots in the aura shatter (a boss's only slow down)")
	bn.enemy_bullets = []
	bn._ult_live = 0.0
	bn._ult_kind = ""
	bn._hk_card("berg_cold", 5)
	_expect(bn._aura_r() > bn.BERG_AURA_R * 1.25 and float(bn._hk_pre({"dmg": 10.0}, near_e, 10.0)) > float(bn._hk_pre({"dmg": 10.0}, far_e, 10.0)), "Berg: Glacial Aura widens the aura, and enemies in it take more")
	bn._hk_reset()

# THE SECOND SIX (2026-11-27): twelve heroes, two per element. Every hero has every table entry, every
# picture lookup resolves (a hero without art borrows through Heroes.art_id), each has all four weapon
# classes with his own steps, and each of the new six differs from the first hero of his element.
func _check_second_six() -> void:
	_expect(Heroes.ORDER.size() == 12 and Heroes.SECOND.size() == 6, "twelve heroes in the player lists")
	var per_el := {}
	var bt = load("res://battle.gd")
	for id in Heroes.ORDER:
		var hid := String(id)
		var h: Dictionary = Heroes.ROSTER[hid]
		per_el[String(h.element)] = int(per_el.get(String(h.element), 0)) + 1
		for k in ["name", "title", "element", "rarity", "weapon", "passive", "cost", "crystals", "build", "blurb"]:
			_expect(h.has(k), "hero %s has %s" % [hid, k])
		_expect(Heroes.PASSIVES.has(hid) and Heroes.passive_text(hid, 1) != "" and not Heroes.passive_text(hid, 5).contains("%d") and not Heroes.passive_text(hid, 10).contains("%s"), "hero %s: his passive reads at every step" % hid)
		_expect(Heroes.ABILITIES.has(hid) and Heroes.ABILITY_UPS.has(hid) and Array(Heroes.ABILITY_UPS[hid]).size() == 3, "hero %s: an ability and three upgrades" % hid)
		var card := Cards.hero_card(hid)
		_expect(card != "" and int(Cards.CARDS[card].max) == 5 and Cards.type_of(card) == "off" and Cards.LEVELS.has(card) and Array(Cards.LEVELS[card]).size() == 5, "hero %s: his own five-level card with every line" % hid)
		_expect(Cards.FUSIONS.has("sig_" + hid) and String(Cards.FUSIONS["sig_" + hid].parts[0]) == card, "hero %s: his signature evolution grows from his card" % hid)
		_expect(Cards.evos_open(hid, 1, {}).has("sig_" + hid) and Cards.draw({}, 60, null, 99, false, [], hid).has(card), "hero %s: his card and signature are on offer for him" % hid)
		_expect(Arsenal.SETS.has(hid) and Arsenal.classes(hid).size() == 1 and String(Arsenal.special(hid).get("name", "")) != "" and float(Arsenal.special(hid).get("cd", 0.0)) > 0.0, "hero %s: one weapon and a Specialty" % hid)
		var key := Heroes.style_of(hid)
		for cls in Arsenal.ORDER:
			var item := String(GearData.CLASS_ITEM[cls])
			_expect(Shots.text(key, String(cls)) != "", "hero %s: his %s fires something with a name" % [hid, cls])
			for i in WeaponSteps.LEVELS.size():
				var st: Dictionary = WeaponSteps.step(item, key, i)
				_expect(String(st.get("name", "")) != "" and String(st.get("text", "")) != "", "hero %s %s: milestone %d has a name and a line" % [hid, cls, i])
			_expect(WeaponSteps.step(item, key, 5) != WeaponSteps.PEAK, "hero %s %s: his own Lv.30 capstone" % [hid, cls])
			var b30: Dictionary = WeaponSteps.bonus(String(cls), key, 30)
			_expect(b30.has("atk") and b30.has("trick_all"), "hero %s %s: the Lv.30 bonus adds up" % [hid, cls])
			for cid in ["shape2", "shape3", "cap"]:
				_expect(Chips.chip_name(cid, hid, item) != "" and Chips.text(cid, hid, item) != "", "hero %s %s: chip %s has a name and a line" % [hid, cls, cid])
		_expect(Shots.twin_trick(key).size() == 2 and Shots.stream_fx(key) != "" and Shots.colours(key).size() == 2, "hero %s: a twin trick, a stream effect, colours" % hid)
		# pictures: every lookup resolves (his own art, or the art he borrows)
		var aid := Heroes.art_id(hid)
		_expect(Heroes.ROSTER.has(aid), "hero %s: his pictures come from a hero that exists (%s)" % [hid, aid])
		_expect(Codex.hero_tex(hid) != null, "hero %s: a face for the collection book" % hid)
		_expect(HeroFight.has(Heroes.fight_art_id(hid)), "hero %s: fight pieces (%s)" % [hid, aid])
		_expect(aid == "rook" or ResourceLoader.exists("res://heroes/%s/turn_3.png" % aid), "hero %s: menu frames (%s)" % [hid, aid])
		_expect(aid == "rook" or ResourceLoader.exists("res://heroes/%s/portrait.png" % aid), "hero %s: a portrait (%s)" % [hid, aid])
		_expect(Contracts.list({"stage_unlocked": 10}, hid).size() == 3, "hero %s: three contracts" % hid)
		# on duty: the battle's numbers are all there
		var s := {"coins": 0, "stage_unlocked": 30, "hero": {"selected": hid, "owned": ["rook", hid], "levels": {hid: 10}, "def": {}, "tiers": {}, "shards": {}}}
		var gs := Heroes.stats(s)
		_expect(String(gs.hero) == hid and float(gs.hp) > 0.0 and float(gs.damage) > 0.0 and String(gs.element) == String(h.element), "hero %s on duty: stats" % hid)
		PilotRig.set_gear(s)
		_expect(PilotRig.hero == aid and (PilotRig.hero_tint != Color.WHITE) == Heroes.stand_in(hid), "hero %s: the rig draws %s%s" % [hid, aid, ", tinted" if Heroes.stand_in(hid) else ""])
	for el in Heroes.ELEMENTS:
		_expect(int(per_el.get(el, 0)) == 2, "two heroes of %s" % el)
	PilotRig.set_gear({})
	# the new six are NOT the first hero of their element in another colour
	for id in Heroes.SECOND:
		var hid := String(id)
		var el := Heroes.element_of(hid)
		var first := String(Heroes.ART_OF[hid])
		_expect(Heroes.element_of(first) == el and not Heroes.SECOND.has(first), "%s stands in for by a first-six hero of his element" % hid)
		_expect(Heroes.stand_in(hid) == (not ResourceLoader.exists("res://heroes/%s/turn_1.png" % hid) and not ResourceLoader.exists("res://heroes/%s/portrait.png" % hid) and not ResourceLoader.exists("res://heroes/%s/fight/body.png" % hid)), "%s: a stand-in exactly while he has no art" % hid)
		_expect(Shots.is_hero(hid) and Heroes.style_of(hid) == hid and Heroes.style_of(first) == el, "%s has his own firing style" % hid)
		_expect(Shots.kind(hid) != Shots.kind(el) and Shots.colours(hid)[1] == Heroes.hero_color(hid) and Heroes.hero_color(hid) != Heroes.element_color(el), "%s: his own shot material and colour" % hid)
		_expect(Shots.stream_fx(hid) != Shots.stream_fx(el) or Shots.stream_look(hid) != "", "%s: his rifle does not do what %s's does" % [hid, first])
		_expect(String(Shots.twin_trick(hid)[0]) != String(Shots.twin_trick(el)[0]), "%s: his own twin trick" % hid)
		_expect(String(Heroes.ABILITIES[hid].name) != String(Heroes.ABILITIES[first].name) and String(Arsenal.special(hid).name) != String(Arsenal.special(first).name) and String(Heroes.PASSIVES[hid].text) != String(Heroes.PASSIVES[first].text), "%s: his own ability, Specialty and passive" % hid)
		for cls in Arsenal.ORDER:
			var item := String(GearData.CLASS_ITEM[cls])
			_expect(Shots.text(hid, String(cls)) != Shots.text(el, String(cls)), "%s: his %s fires something else than %s's" % [hid, cls, first])
			_expect(String(WeaponSteps.step(item, hid, 5).name) != String(WeaponSteps.step(item, el, 5).name), "%s %s: another capstone than %s's" % [hid, cls, first])
			_expect(bt.HERO_WPN.has(hid) and Dictionary(bt.HERO_WPN[hid]).has(cls) and not Dictionary(bt.HERO_WPN[hid][cls]).is_empty(), "%s: the fight has his own %s" % [hid, cls])
			_expect(Shots.hero_style(hid, String(cls)).has("text") and Shots.hero_tags(hid, String(cls)).size() == 2, "%s %s: a line and two tags for the Weapon page" % [hid, cls])
		for cls in ["twin", "main", "heavy"]:
			var item := String(GearData.CLASS_ITEM[cls])
			for f in [2, 3]:
				var fi: Dictionary = WeaponSteps.form(item, hid, f)
				_expect(String(fi.get("name", "")) != "" and not Dictionary(fi.get("mods", {})).is_empty() and String(fi.name) != String(WeaponSteps.form(item, el, f).get("name", "")), "%s %s: his own shape %d" % [hid, cls, f])
	# their passives reach the battle
	var keys := {"orbit": "far_sight", "inkwell": "arms", "mirage": "dodge", "blaze": "pride"}
	for hid in keys:
		var s2 := {"hero": {"selected": hid, "owned": ["rook", hid], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
		_expect(float(Heroes.stats(s2).get(keys[hid], 0.0)) > 0.0, "%s: his passive is in the stats (%s)" % [hid, keys[hid]])
	var sg := {"hero": {"selected": "gizmo", "owned": ["rook", "gizmo"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	var sr := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	_expect(float(Heroes.stats(sg).coins) > float(Heroes.stats(sr).coins) and float(Heroes.stats(sg).magnet) > float(Heroes.stats(sr).magnet), "Gizmo: more coins, a wider magnet")
	var st2 := {"hero": {"selected": "tundra", "owned": ["rook", "tundra"], "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	_expect(float(Heroes.stats(st2).def) >= 0.15 and float(Heroes.stats(st2).hp) > float(Heroes.stats(sr).hp) * 1.3 and float(Heroes.stats(st2).speed) < 1.0, "Tundra: tough, slow, takes less")
	# an old save (six heroes, an arsenal of six) reads on: nothing lost, the new six simply not owned
	var old := {"coins": 5000, "parts": {"alloy": 20}, "stage_unlocked": 20, "hero": {"selected": "frost", "owned": ["rook", "frost"], "levels": {"frost": 12}, "def": {}, "tiers": {"frost": 2}, "shards": {"frost": 7}},
		"arsenal": {"frost": {"equipped": "main", "owned": ["sidearm", "main"], "levels": {"main": 9}}, "rook": {"equipped": "sidearm", "owned": ["sidearm"], "levels": {}}}}
	var oh := Heroes.read(old)
	var oa := Arsenal.read(old)
	_expect(Heroes.selected(oh) == "frost" and Heroes.level(oh, "frost") == 12 and Heroes.shards(oh, "frost") == 7 and not Heroes.owned(oh, "tundra"), "an old save keeps its heroes; the new six are not owned")
	_expect(oa.has("orbit") and String(oa["orbit"].equipped) == "main" and int(Arsenal.level(oa, "frost", "main")) == 9, "an old arsenal gains the new heroes' rows and keeps its levels")
	Heroes.add_shards(oh, "orbit", Heroes.unlock_shards("orbit"))
	_expect(Heroes.unlock(old, oh, "orbit") == "" and Heroes.owned(oh, "orbit") and int(old.coins) == 5000, "Orbit is unlocked with his shards like any hero")
	_expect(Heroes.hero_for_planet(15) == "sparks" and Heroes.hero_for_planet_of(15, "gizmo") == "gizmo" and Heroes.hero_for_planet_of(15, "orbit") == "sparks", "planet shards go to the hero on duty when the planet is weak to his element")

# THE WEAPON PAGE (2026-12-02): every hero has his one weapon, a picture of HIS weapon to show (Luna's side
# view gear/wpn_side_<id>.png, else his own side view: gear.gd _side_pic), its three steps and a Specialty
func _check_weapon_pictures() -> void:
	for id in Heroes.ORDER:
		var hid := String(id)
		_expect(Arsenal.SETS.has(hid), "%s has one weapon in Arsenal.SETS" % hid)
		var cls := Arsenal.first(hid)
		var fa := Heroes.fight_art_id(hid)
		var one := "sidearm" if cls == "twin" else cls
		var tries: Array = ["res://gear/wpn_side_%s.png" % hid, "res://heroes/%s/side_weapon.png" % hid, "res://heroes/%s/side_%s.png" % [fa, one],
			"res://heroes/%s/weapon.png" % fa, "res://heroes/%s/fight/show_%s.png" % [fa, one]]
		_expect(tries.any(func(p): return ResourceLoader.exists(String(p))), "%s has a weapon picture of his own" % hid)
		var item := String(GearData.CLASS_ITEM[cls])
		for n in [1, 3, 5]:
			var st: Dictionary = WeaponSteps.step(item, Heroes.style_of(hid), n)
			_expect(String(st.get("name", "")) != "" and String(st.get("text", "")) != "", "%s weapon step %d has a name and a line" % [hid, n])
		_expect(not Arsenal.special(hid).is_empty(), "%s has a Specialty" % hid)

# THE TITLE (title.gd, REVIEW-title-screen.md): the game starts on it, it loads, and it leads to Home
func _check_title() -> void:
	_expect(String(ProjectSettings.get_setting("application/run/main_scene", "")) == "res://title.tscn", "the game starts on the title screen (run/main_scene)")
	_expect(not bool(ProjectSettings.get_setting("application/boot_splash/show_image", true)), "the boot splash is plain navy (no second logo before the title's)")
	var ps = load("res://title.tscn")
	_expect(ps is PackedScene, "title.tscn loads")
	if ps is PackedScene:
		var t = (ps as PackedScene).instantiate()
		_expect(t != null and t.get_script() != null and String(t.NEXT) == "res://hub.tscn", "the title's next scene is hub.tscn")
		_expect(ResourceLoader.exists(String(t.NEXT)), "the title's next scene exists")
		var missing := 0
		for p in t.WARM:
			if not ResourceLoader.exists(String(p)):
				missing += 1
		_expect(missing <= 3, "the title loads ahead what Home shows (%d of its paths are gone: update title.gd WARM)" % missing)
		t.free()
	_expect(not Cloud.sign_in_offered(), "no sign-in offered until Play Games is wired (cloud.gd)")
	# Luna's title painting and logo (tools/cut_title.gd) and her app icon (tools/make_app_icon.gd)
	var art := load("res://title/title_art.png") as Texture2D
	_expect(art != null and art.get_width() == 1080 and art.get_height() >= 2000, "the title painting is there, full size (title/title_art.png)")
	var logo := load("res://title/logo_full.png") as Texture2D
	_expect(logo != null and logo.get_width() >= 600 and logo.get_width() > logo.get_height(), "the title logo is there (title/logo_full.png)")
	if logo != null:   # keyed: the corners are see-through, the middle is not
		var li := logo.get_image()
		if li.is_compressed():
			li.decompress()
		_expect(li.get_pixel(1, 1).a < 0.05 and li.get_pixel(li.get_width() - 2, li.get_height() - 2).a < 0.05 and li.get_pixel(li.get_width() / 2, li.get_height() / 2).a > 0.9, "the title logo's black is keyed away")
	var icons := {"main_192x192": ["res://icon/icon_192.png", 192], "adaptive_foreground_432x432": ["res://icon/icon_fg_432.png", 432],
		"adaptive_background_432x432": ["res://icon/icon_bg_432.png", 432]}
	for k in icons:
		var p := String(icons[k][0])
		var ic := Image.load_from_file(ProjectSettings.globalize_path(p))
		_expect(ic != null and not ic.is_empty() and ic.get_width() == int(icons[k][1]) and ic.get_height() == int(icons[k][1]), "app icon %s is there at %d px" % [p, int(icons[k][1])])
	var pc := ConfigFile.new()
	_expect(pc.load("res://export_presets.cfg") == OK, "export_presets.cfg reads")
	var androids := 0
	for sec in pc.get_sections():
		if String(sec).ends_with(".options") and String(pc.get_value(String(sec).trim_suffix(".options"), "platform", "")) == "Android":
			androids += 1
			for k in icons:
				_expect(String(pc.get_value(sec, "launcher_icons/" + String(k), "")) == String(icons[k][0]), "%s: launcher icon %s is Luna's (%s)" % [String(pc.get_value(String(sec).trim_suffix(".options"), "name", sec)), k, String(icons[k][0])])
	_expect(androids >= 2, "both Android presets were checked for the icon (%d)" % androids)
	_expect(String(ProjectSettings.get_setting("application/config/icon", "")) == "res://icon/icon_192.png", "the project icon is Luna's app icon")

# THE MOTION PASS (2026-12-02, REVIEW-motion.md): the shared curves land where they should, a sub-tab row
# remembers the tab it came from (its pill glides from there), a node in the "motion" group keeps the
# screen from resting at 30 fps, a press never leaves two tweens fighting, the quests sheet is a drawer.
func _check_motion(host: Control) -> void:
	_expect(is_equal_approx(UIKit.back_out(0.0), 0.0) and is_equal_approx(UIKit.back_out(1.0), 1.0) and UIKit.back_out(0.8) > 1.0, "motion: back_out starts at 0, overshoots, ends at 1")
	_expect(absf(UIKit.chase(13.4, 1.0 / 60.0) - 0.2) < 0.01 and UIKit.chase(13.4, 1.0 / 30.0) > UIKit.chase(13.4, 1.0 / 120.0), "motion: chase = 0.2 a frame at 60 fps and frame-rate fair")
	# (phase 2: sub_tabs is a TabStrip; the pill's place is its float `pos`, in cells)
	var rows: Array = []
	var row1 := UIKit.sub_tabs(["A", "B", "C"], 0, func(i: int): rows.append(UIKit.sub_tabs(["A", "B", "C"], i, func(_j: int): pass)))
	(row1.get_child(2) as BaseButton).pressed.emit()
	var row2: TabStrip = rows[0] if rows.size() > 0 else null
	_expect(row1 is TabStrip and row2 != null and is_equal_approx(row2.pos, 0.0) and row2.current == 2, "motion: a sub-tab row rebuilt on a new pick starts its pill at the old tab (and glides to the new one)")
	var row3 := UIKit.sub_tabs(["A", "B", "C"], 1, func(_i: int): pass) as TabStrip
	_expect(row3 != null and is_equal_approx(row3.pos, 1.0), "motion: a page built again later starts still on its own tab (no glide from the last visit)")
	row1.free()
	if row2 != null:
		row2.free()
	row3.free()
	var pi: Node = root.get_node_or_null("Motion")   # (PerfIdle folded into Motion's frame policy, phase 1)
	var m := Control.new()
	m.add_to_group("motion")
	host.add_child(m)
	if m.is_inside_tree():   # (in _initialize the root is not running yet: the group is checked when it is)
		_expect(get_node_count_in_group("motion") > 0 and (pi == null or not bool(pi.call("may_park"))), "motion: the screen does not rest while something is moving")
	m.free()
	var b := Button.new()
	host.add_child(b)
	UIKit.press_fx(b)
	# (phase 2) the press is a spring on Motion: touch-down squeezes (outside a list at once), the release retargets
	# the SAME spring (no second animation fighting over the scale); styleboxes never swap
	b.size = Vector2(104, 92)
	b.button_down.emit()
	var squeezing: bool = root.get_node("Motion").moving(b, "scale")
	b.set_meta("press_in", -100000)   # (as if the pressed look had been held long enough)
	b.button_up.emit()
	_expect(squeezing and root.get_node("Motion").moving(b, "scale") and is_equal_approx(UIKit.press_depth(b), 0.95), "motion: the press squeezes on a spring (a 104 px tile to 0.95) and the release retargets it")
	var wide := Button.new()
	wide.size = Vector2(448, 54)
	_expect(is_equal_approx(UIKit.press_depth(wide), 0.98), "motion: a full-width button squeezes to 0.98 (the size rule)")
	wide.free()
	var styled := UIKit.gold_button("Go")
	_expect(styled.get_theme_stylebox("pressed") == styled.get_theme_stylebox("normal") and styled.get_theme_stylebox("hover") == styled.get_theme_stylebox("normal"), "motion: a kit button's pressed and hover boxes are its normal box (no one-frame swap)")
	styled.free()
	root.get_node("Motion").stop(b, "scale")
	root.get_node("Motion").stop(b, "self_modulate")
	b.free()
	var q: Node = (load("res://quests.tscn") as PackedScene).instantiate()
	host.add_child(q)
	var made: Array = q.call("_sheet", "Test")
	var layer: Control = made[0]
	_expect(layer.has_meta("sheet_drag") and layer.has_meta("slider"), "motion: the Quests sheet is a drawer (drag down to close)")
	q.queue_free()   # (queued: the house sheet has a deferred fit waiting, night round 4)

# Luna's motion extras (motion_fx.gd, tools/cut_fx_motion.gd): every picture cut and loading, the shards' places
# inside the dome, the pools fixed in size (a burst of hits never grows them), the card glint cleans up after itself
func _check_motion_fx(host: Control) -> void:
	var missing: Array = []
	for n in MotionFx.NAMES:
		if MotionFx.tex(n) == null:
			missing.append(n)
	_expect(missing.is_empty(), "motion fx: every picture of Luna's motion extras is in fx/motion/ (missing: %s)" % [missing])
	var inside := true
	for r in MotionFx.SHARD_AT:
		var sr: Rect2 = r
		inside = inside and sr.position.x >= 0.0 and sr.position.y >= 0.0 and sr.end.x <= 1.001 and sr.end.y <= 1.001
	_expect(MotionFx.SHARD_AT.size() == 8 and inside, "motion fx: eight shards, each placed inside the dome shell's box")
	var mx := MotionFx.new()
	mx.setup()
	for i in 50:
		mx.spark(Vector2(i, i), Color.WHITE, 30.0)
		mx.ripple(Vector2(i, 300), Color.CYAN)
	_expect(mx._sp_t.size() <= MotionFx.SPARKS and mx._rp_t.size() <= MotionFx.RIPPLES, "motion fx: sparks and ripples live in fixed pools (50 hits make no more)")
	mx.shatter(Vector2(240, 700), 300.0, 112.0, Color.CYAN)
	mx.evolve(0.28)
	mx.dust(Vector2(240, 210), Color.WHITE)
	mx.flare()
	for i in 90:
		mx.step(1.0 / 60.0)
	var quiet := mx._sh_t == 0.0 and mx._evo_t == 0.0 and mx._dust_t == 0.0 and mx._flare_t == 0.0
	for t in mx._sp_t:
		quiet = quiet and t == 0.0
	_expect(quiet, "motion fx: every moment is over after 1.5 s")
	var card := Control.new()
	card.size = Vector2(144, 200)
	host.add_child(card)
	MotionFx.card_glint(card)
	_expect(Perf.lite() or card.get_child_count() == 1, "motion fx: the picked card gets its glint sweep")
	card.free()

# HERO LOOKS (skins.gd, 2026-12-02): a look exists only with its art, equip survives a save, an old save looks as
# before, a skin without fight pieces flies in his normal ones, the Store takes the crystals once
func _check_skins() -> void:
	_expect(Skins.available("rook", "ceremonial"), "skins: Rook's Ceremonial art is on disk but not available")
	_expect(not Skins.available("rook", "nosuch"), "skins: a look with no art shows as available")
	_expect(not Skins.available("rook", "basic/nosuch"), "skins: a colourway with no art shows as available")
	_expect(Skins.available("rook", "basic/veteran"), "skins: Rook's Veteran colourway (Luna, 4 Dec) is on disk but not available")
	var keys: Array = []
	for e in Skins.looks("rook"):
		keys.append(String(e.key))
	_expect(keys.has("basic") and keys.has("ceremonial") and not keys.has("nosuch"), "skins: Rook's looks are %s" % str(keys))
	# an old save: nothing worn, the star rule as before
	var old := {}
	_expect(Skins.equipped(old, "rook") == "" and Skins.shown(old, "rook") == "basic", "skins: an old save does not default to basic")
	PilotRig._gear_sig = ""
	PilotRig.set_gear(old)
	_expect(PilotRig.look_dir == "" and PilotRig.fight_look_dir == "", "skins: an old save sets a look folder")
	# equip: locked first, then owned, then it survives the save round trip
	var sv := {"crystals": 500}
	_expect(Skins.equip(sv, "rook", "ceremonial") != "", "skins: an unowned look was equipped")
	_expect(Skins.buy(sv, "rook", "ceremonial") == "" and int(sv.crystals) == 500 - Skins.SKIN_PRICE, "skins: buying Ceremonial did not take %d crystals (%d left)" % [Skins.SKIN_PRICE, int(sv.crystals)])
	_expect(Skins.buy(sv, "rook", "ceremonial") != "" and int(sv.crystals) == 500 - Skins.SKIN_PRICE, "skins: a second buy took crystals again")
	var poor := {"crystals": Skins.SKIN_PRICE - 1}
	_expect(Skins.buy(poor, "rook", "ceremonial") != "" and int(poor.crystals) == Skins.SKIN_PRICE - 1 and not Skins.owned(poor, "rook", "ceremonial"), "skins: bought without enough crystals")
	_expect(Skins.equip(sv, "rook", "ceremonial") == "", "skins: an owned look would not equip")
	var back = JSON.parse_string(JSON.stringify(sv))
	_expect(typeof(back) == TYPE_DICTIONARY and Skins.equipped(back, "rook") == "ceremonial", "skins: the worn look did not survive the save")
	PilotRig._gear_sig = ""
	PilotRig.set_gear(back)
	_expect(PilotRig.look_dir == "res://heroes/rook/skins/ceremonial/", "skins: the menu figure ignores the worn look (%s)" % PilotRig.look_dir)
	_expect(PilotRig.hero_mode() and PilotRig.pose_path() in ["", "res://heroes/rook/skins/ceremonial/pose.png"], "skins: Ceremonial shows its own pose or its turn frames, never the basic pose (%s)" % PilotRig.pose_path())
	_expect(Skins.portrait_path("rook") == "res://heroes/rook/skins/ceremonial/portrait.png", "skins: the portrait ignores the worn look")
	# the fight: no fight/ pieces painted for Ceremonial yet, so his normal pieces
	_expect(not Skins.has_fight("rook", "ceremonial") and PilotRig.fight_look_dir == "", "skins: a skin without fight pieces set a fight folder")
	_expect(HeroFight.piece_path("rook", "body") == "res://heroes/rook/fight/body.png", "skins: the fight does not fall back to his normal pieces")
	# the Store lists it, owned now
	var sold := false
	for it in Skins.store_items(back):
		if String(it.hero) == "rook" and String(it.key) == "ceremonial":
			sold = bool(it.owned)
	_expect(sold, "skins: the Store does not list Ceremonial as owned")
	# the hero quests' look: earned with the ladder's top step (not on disk yet, so not shown)
	var q := {"hero_q": {"rook": {"step": HeroQuests.STEPS.size()}}}
	_expect(Skins.owned(q, "rook", "basic/veteran") and not Skins.owned({}, "rook", "basic/veteran"), "skins: the hero quest look is not tied to the ladder's top")
	_expect(Skins.swatch("rook", "ceremonial").a > 0.9, "skins: no swatch colour")
	# a colourway counts only with its look (no cheap way into a skin, none past the five-star step)
	var cwsave := {"crystals": 1000}
	Skins.grant(cwsave, "rook", "ceremonial/dawn")
	_expect(not Skins.owned(cwsave, "rook", "ceremonial/dawn") and Skins.parent_missing(cwsave, "rook", "ceremonial/dawn") == "Ceremonial", "skins: a colourway counts without its look")
	_expect(not Skins.owned(cwsave, "rook", "five/dawn"), "skins: a five-star colourway counts before five stars")
	Skins.grant(cwsave, "rook", "ceremonial")
	_expect(Skins.owned(cwsave, "rook", "ceremonial/dawn"), "skins: a colourway with its look is not owned")
	_expect(Skins.store_items({"crystals": 0}).all(func(it): return Heroes.unlocked({}, String(it.hero))), "skins: the Store sells looks for a hero he does not have")
	PilotRig._gear_sig = ""
	PilotRig.set_gear({})

# THE LOOK LADDER AND LOOK SHARDS (skins.gd, REVIEW-look-ladder.md): a look never changes a number, Look Shards are
# earned in play and buy a CHOSEN look at a fixed price, no random draw ever gives a look, old saves keep their looks
func _check_look_ladder() -> void:
	# 1. looks never change numbers: the fight's stats and power are equal whatever he wears
	var sv := {"crystals": 5000, "materials": {Skins.SHARD: 1000}}
	var before := JSON.stringify(Heroes.stats(sv)) + "|" + str(Heroes.power(sv))
	for k in ["ceremonial", "neon", "neon/arcade", "basic/veteran"]:
		Skins.grant(sv, "rook", String(k))
		if Skins.available("rook", String(k)):
			_expect(Skins.equip(sv, "rook", String(k)) == "", "look ladder: %s would not equip" % String(k))
		Skins.sync(sv)
		_expect(JSON.stringify(Heroes.stats(sv)) + "|" + str(Heroes.power(sv)) == before, "look ladder: wearing %s changed a number (damage, health or speed)" % String(k))
	Skins.sync({})
	const LOOK_KEYS := ["id", "theme", "name", "source", "price", "dot", "shot", "shards"]   # (nothing a fight reads)
	for hid in Skins.THEMED:
		for s in Skins.THEMED[hid]:
			for f in (s as Dictionary):
				_expect(LOOK_KEYS.has(String(f)), "look ladder: %s's look %s carries '%s' (a look holds no stat)" % [String(hid), String(s.id), String(f)])
	for ln in Skins.LINES:
		for f in (Skins.LINES[ln] as Dictionary):
			_expect(LOOK_KEYS.has(String(f)), "look ladder: the %s line carries '%s'" % [String(ln), String(f)])
	# the shot tint (rung 3) is colour only, and no look carries one yet
	_expect(Skins.shot_tint("rook").a == 0.0, "look ladder: a look tints his shots before any effects look exists")
	var shape_before := Shots.shape_of("frost", "sidearm")
	Shots.set_tint("frost", Color(1, 0, 0))
	_expect(Color(Shots.colours("frost")[1]).is_equal_approx(Color(1, 0, 0)) and Shots.shape_of("frost", "sidearm") == shape_before, "look ladder: the shot tint changed more than the colour")
	_expect(not Color(Shots.colours("solar")[1]).is_equal_approx(Color(1, 0, 0)), "look ladder: the shot tint reached another hero's shots")
	Shots.set_tint("", Color(0, 0, 0, 0))
	_expect(not Color(Shots.colours("frost")[1]).is_equal_approx(Color(1, 0, 0)), "look ladder: the shot tint stayed after it was cleared")
	# 2. the ladder: four rungs, each look on its rung, Galactic shown only with its art
	_expect(Skins.RUNGS.size() == 4 and Skins.rungs({}, "rook").size() == 4, "look ladder: not four rungs")
	_expect(Skins.tier("rook", "basic/veteran") == 1 and Skins.tier("rook", "five") == 1 and Skins.tier("rook", Skins.GALACTIC) == 2 and Skins.tier("rook", "neon") == 4 and Skins.tier("rook", "neon/arcade") == 4 and Skins.tier("rook", "ceremonial") == 4, "look ladder: a look on the wrong rung")
	var keys: Array = []
	for e in Skins.looks("rook"):
		keys.append(String(e.key))
	_expect(keys.has(Skins.GALACTIC) == Skins.available("rook", Skins.GALACTIC), "look ladder: the Galactic tile shows without its art (or hides with it)")
	_expect(not Skins.themed("rook").any(func(s): return String(s.id) == Skins.GALACTIC), "look ladder: Galactic is listed as a themed skin")
	var gi := Skins.info("rook", Skins.GALACTIC)
	_expect(String(gi.source) == "quest" and int(gi.price) == 0 and int(gi.shards) == 0, "look ladder: Galactic is sold (it is earned on hero quests)")
	_expect(Skins.owned({"hero_q": {"rook": {"step": HeroQuests.STEPS.size()}}}, "rook", Skins.GALACTIC) and not Skins.owned({}, "rook", Skins.GALACTIC), "look ladder: Galactic is not tied to the hero quest ladder")
	# 3. fixed, shown prices: a themed skin and a colourway, in crystals AND Look Shards, the same every time
	for i in 3:
		_expect(Skins.shard_price("rook", "neon") == Skins.SHARD_SKIN and Skins.shard_price("rook", "neon/arcade") == Skins.SHARD_CW and int(Skins.info("rook", "neon").price) == Skins.SKIN_PRICE and int(Skins.info("rook", "neon/arcade").price) == Skins.CW_PRICE, "look ladder: a price moved")
	_expect(Skins.shard_price("rook", "basic") == 0 and Skins.shard_price("rook", "basic/veteran") == 0, "look ladder: a free or earned look has a shard price")
	_expect(Skins.store_items({}).all(func(it): return int(it.shards) > 0 and int(it.price) > 0), "look ladder: a look in the Store without both prices")
	# 4. spend: refused when short (nothing taken), paid once, a colourway needs its look first
	var poor := {"materials": {Skins.SHARD: Skins.SHARD_SKIN - 1}}
	_expect(Skins.buy_shards(poor, "rook", "neon") != "" and Skins.shards(poor) == Skins.SHARD_SKIN - 1 and not Skins.owned(poor, "rook", "neon"), "look ladder: bought with too few Look Shards")
	var rich := {"materials": {Skins.SHARD: Skins.SHARD_SKIN + Skins.SHARD_CW}, "crystals": 0}
	_expect(Skins.buy_shards(rich, "rook", "neon/arcade") != "" and Skins.shards(rich) == Skins.SHARD_SKIN + Skins.SHARD_CW, "look ladder: a colourway bought before its look")
	_expect(Skins.buy_shards(rich, "rook", "neon") == "" and Skins.shards(rich) == Skins.SHARD_CW and Skins.owned(rich, "rook", "neon"), "look ladder: Neon Runner for %d Look Shards" % Skins.SHARD_SKIN)
	_expect(Skins.buy_shards(rich, "rook", "neon") != "" and Skins.shards(rich) == Skins.SHARD_CW, "look ladder: a second shard buy took shards again")
	_expect(Skins.buy_shards(rich, "rook", "neon/arcade") == "" and Skins.shards(rich) == 0 and int(rich.crystals) == 0, "look ladder: the colourway for %d Look Shards (and no crystals)" % Skins.SHARD_CW)
	_expect(Skins.buy_shards({"materials": {Skins.SHARD: 999}}, "rook", "basic/veteran") != "", "look ladder: an earned look was bought with Look Shards")
	# 5. earn: Patrol (about SHARD_PATROL_DAY a full day), the Weekly Event track, hero quests' top steps; a reward pays them
	var day := float(Patrol.per_wave(12).get(Skins.SHARD, 0.0)) * Patrol.DAY_WORTH_S / Patrol.WAVE_S
	_expect(absf(day - Skins.SHARD_PATROL_DAY) < 0.01, "look ladder: a full Patrol day pays %.2f Look Shards" % day)
	var wk := 0
	for i in Events.TRACK.size():
		wk += int(Events.track_reward(i).get(Skins.SHARD, 0))
	var hq := 0
	for s in HeroQuests.STEPS:
		hq += int((s.reward as Dictionary).get(Skins.SHARD, 0))
	_expect(wk > 0 and hq > 0, "look ladder: the Weekly Event (%d) or hero quests (%d) pay no Look Shards" % [wk, hq])
	_expect(Sources.list(Skins.SHARD).size() >= 3, "look ladder: Look Shards' sources are %s" % str(Sources.list(Skins.SHARD)))
	var g := {}
	Progress.grant(g, {Skins.SHARD: 7})
	_expect(Skins.shards(g) == 7 and Progress.reward_text({Skins.SHARD: 7}).contains("Look Shards"), "look ladder: a reward does not pay Look Shards")
	_expect(not Sources.list(Skins.SHARD).is_empty() and Materials.icon(Skins.SHARD) != null and Rewards.KIND_RARITY.has(Skins.SHARD), "look ladder: Look Shards have no source, icon or reward rarity")
	# 6. NO RANDOM DRAW: no pod, spin, beacon or sale gives a look or Look Shards, and the look code rolls no dice
	_expect(not Skins.SOURCE_TEXT.has("pod"), "look ladder: a look can still come from a pod")
	var sk_src := FileAccess.get_file_as_string("res://skins.gd")
	_expect(not sk_src.contains("randi") and not sk_src.contains("randf") and not sk_src.contains("RandomNumberGenerator") and not sk_src.contains(".pick_random"), "look ladder: skins.gd rolls dice")
	for f in ["res://spin.gd", "res://beacons.gd", "res://chest_reveal.gd", "res://deals.gd", "res://monthly.gd"]:   # (rewards.gd only names its colour)
		var tx := FileAccess.get_file_as_string(String(f))
		_expect(not tx.contains("Skins.grant") and not tx.contains("look_shard") and not tx.contains("Skins.SHARD"), "look ladder: %s gives a look or Look Shards (a random draw path)" % String(f))
	var store: GDScript = load("res://store.gd")
	for t in store.CHEST_ORDER:
		var c: Dictionary = store.KEY_CHESTS[t]
		_expect(not JSON.stringify(c).contains(Skins.SHARD), "look ladder: the %s pod can drop Look Shards" % String(t))
	# 7. an old save: its looks stay owned, it holds no Look Shards, the worn look stays on
	var old := {"looks": {"own": {"rook": ["ceremonial"]}, "on": {"rook": "ceremonial"}}}
	_expect(Skins.owned(old, "rook", "ceremonial") and Skins.equipped(old, "rook") == "ceremonial" and Skins.shards(old) == 0, "look ladder: an old save lost a look")
	# 8. (review 2026-12-05) each price pays ONE currency: a crystal buy takes no shards, a shard buy no crystals
	var both := {"crystals": 1000, "materials": {Skins.SHARD: 500}}
	_expect(Skins.buy(both, "rook", "neon") == "" and int(both.crystals) == 1000 - Skins.SKIN_PRICE and Skins.shards(both) == 500, "look ladder: a crystal buy took Look Shards too")
	_expect(Skins.buy_shards(both, "rook", "neon/arcade") == "" and int(both.crystals) == 1000 - Skins.SKIN_PRICE and Skins.shards(both) == 500 - Skins.SHARD_CW, "look ladder: a shard buy took crystals too")
	_expect(Skins.buy(both, "rook", "neon/arcade") != "" and int(both.crystals) == 1000 - Skins.SKIN_PRICE, "look ladder: a look bought with shards was charged crystals again")
	# 9. (review) a crystal buy in the Looks drawer asks once first (store.gd CONFIRM_FROM's rule), cheapest look included
	var gear_s: GDScript = load("res://gear.gd")
	var ask_from := int(gear_s.get_script_constant_map().get("LOOK_CONFIRM_FROM", 999999))
	_expect(ask_from <= Skins.CW_PRICE and ask_from <= Skins.SKIN_PRICE, "look ladder: a %d-crystal look is bought on one tap (asks from %d)" % [Skins.CW_PRICE, ask_from])
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	var buy_at := gsrc.find("func _looks_buy(")
	var buy_body := gsrc.substr(buy_at, gsrc.find("\nfunc ", buy_at + 10) - buy_at) if buy_at >= 0 else ""
	_expect(buy_body.contains("_looks_ask(") and buy_body.contains("await _confirm("), "look ladder: the drawer's crystal buy no longer asks first")
	# 10. (review) Luna's Look Shard icon is in and used (not the star token stand-in)
	var lsi := Materials.icon(Skins.SHARD)
	_expect(lsi != null and (not ResourceLoader.exists("res://icons/look_shard.png") or lsi.resource_path == "res://icons/look_shard.png"), "look ladder: Look Shards show the stand-in although icons/look_shard.png is in")

# The bottom bar picks Luna's new nav4 icons for a tab as soon as its whole picture is imported (with every
# piece: animated pieces; without: the whole-picture pop), and the nav3 set otherwise (nav_icon.gd source_of).
func _check_nav4() -> void:
	var have := {}
	var has := func(p: String) -> bool: return have.has(p)
	for k in NavIcon.PARTS:
		for p in NavIcon.PARTS[k]:
			have[NavIcon.DIR + "%s_%s.png" % [k, p]] = true
	have[NavIcon.DIR + "modes_moon.png"] = true
	have[NavIcon.DIR + "spark.png"] = true
	for k in NavIcon.PARTS:
		_expect(NavIcon.pick_source(k, has) == "nav3", "nav icon %s: nav3 while there is no nav4 picture" % k)
	have[NavIcon.DIR4 + "store.png"] = true
	_expect(NavIcon.pick_source("store", has) == "nav4_whole", "nav icon store: nav4 whole picture alone -> the whole-picture pop")
	for p in NavIcon.PARTS4["store"]:
		have[NavIcon.DIR4 + "store_%s.png" % p] = true
	_expect(NavIcon.pick_source("store", has) == "nav4", "nav icon store: nav4 with every piece -> its pieces")
	_expect(NavIcon.pick_source("heroes", has) == "nav3", "nav icon heroes: still nav3 while only Store has nav4")
	have.erase(NavIcon.DIR + "spark.png")
	_expect(NavIcon.pick_source("store", has) == "nav4", "nav icon store: nav4 does not need nav3's spark")
	# the cutter writes exactly the pieces NavIcon reads
	var cut_src := FileAccess.get_file_as_string("res://tools/cut_nav4.gd")
	for k in NavIcon.PARTS4:
		for p in NavIcon.PARTS4[k]:
			_expect(cut_src.contains("\"_%s\"" % p), "cut_nav4.gd cuts the %s piece %s" % [k, p])
	# the real project: every tab has a source today (nav3 now, nav4 once Luna's set is cut)
	for k in NavIcon.PARTS:
		var s := NavIcon.source_of(k)
		_expect(s != "", "nav icon %s has pictures" % k)
		if not ResourceLoader.exists(NavIcon.DIR4 + k + ".png"):
			_expect(s == "nav3", "nav icon %s: nav3 while icons/nav4/%s.png is not there" % [k, k])
	_expect(NavIcon.pictures_ready(), "NavIcon.pictures_ready() with the pictures in the project")

# THE HOME SWEEP (2026-12-02, REVIEW-sweep-home.md): the coin pill follows the save, the pods sheet keeps its pod
# open, PLAY charges nothing while a change is under way, fuel (Energy.WORD) shows once a stage costs, the side
# column's buttons carry their word, the calendar and the gift show only with something to claim, the enemy chip
# says "Enemies". Builds Home on a test save (its own folder: override.cfg) and puts the save that was there back.
func _check_home_sweep() -> void:
	var hub_s: GDScript = load("res://hub.gd")
	var dev0: bool = DevTools.on
	DevTools.on = false
	_expect(Energy.WORD == "Fuel", "the fuel word is Energy.WORD")
	_expect(not hub_s.fuel_shown({"stage_unlocked": Energy.FREE_STAGES}) and hub_s.fuel_shown({"stage_unlocked": Energy.FREE_STAGES + 1}), "fuel shows on Home from stage %d, the first that costs" % (Energy.FREE_STAGES + 1))
	var today := Progress.today()
	var fresh := {"stage_unlocked": 2}
	_expect(hub_s.rail_claim("GiftsButton", fresh) and not hub_s.rail_claim("DailyButton", fresh), "Home rail: a new day shows Gifts (the daily gift waits), not Daily (no mission done)")
	_expect(hub_s.gifts_go(fresh) == ["NavStore", "store_tab", 0], "Gifts opens the Store tab that holds the daily gift")
	var offer := {"stage_unlocked": 2, "attend": {"day": 2, "last": today}, "stage_offer_dot": true}
	var offer_go: Array = ["NavStore", "store_tab", 1, "offers_tab", 3] if StageOffers.on() else ["NavStore", "store_tab", 2]   # (otherwise Supplies, where the free spin is since LONGEVITY-MAP.md item 7)
	_expect(hub_s.rail_claim("GiftsButton", offer) == StageOffers.on() and hub_s.gifts_go(offer) == offer_go, "Gifts opens Offers > Stage for a new stage offer (only while stage offers are on sale)")
	var none := {"stage_unlocked": 2, "attend": {"day": 2, "last": today}}
	_expect(not hub_s.rail_claim("GiftsButton", none), "Gifts hides when the Store holds nothing to claim")
	var dd := {"stage_unlocked": 2}
	var ms := Progress.daily(dd)
	if not ms.is_empty():
		var m0: Dictionary = ms[0].def
		dd.daily.base[m0.stat] = float(dd.daily.base.get(m0.stat, 0.0)) - float(m0.goal)
		_expect(hub_s.rail_claim("DailyButton", dd), "Daily shows when a daily mission waits to be claimed")
	# Home itself: stage 3 (every stage it offers is free), a new day (the daily gift waits), no daily mission done
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 3, "coins": 1234, "crystals": 55, "energy": Energy.MAX, "energy_t": Time.get_unix_time_from_system(), "hints_on": false})
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 4:
		await process_frame
	var eb: Button = hub._energy_btn
	_expect(eb != null and not eb.visible, "Home: no fuel counter while every stage is free")
	var iw := hub.find_child("IntelWord", true, false) as Label
	_expect(iw != null and iw.text == "Enemies" and iw.is_visible_in_tree(), "Home: the enemy chip says Enemies")
	var pods: Button = hub._find_button(hub, "ChestButton")
	var tag: Node = pods.get_node_or_null("FootTag") if pods != null else null
	_expect(tag != null and (tag.get_child(0) as Label).text == "PODS", "Home: the pods button carries its word")
	var gifts: Button = hub._find_button(hub, "GiftsButton")
	var daily: Button = hub._find_button(hub, "DailyButton")
	_expect(gifts != null and gifts.visible and gifts.get_node_or_null("FootTag") != null and daily != null and not daily.visible, "Home: Gifts shows with its word (the daily gift waits), the calendar hides (nothing to claim)")
	var sv := Progress.read()
	sv["coins"] = 777
	Progress.write(sv)
	hub._on_energy_changed()
	_expect(String(hub._coin_btn.text) == "777", "Home: the coin pill follows the save (shows %s)" % String(hub._coin_btn.text))
	hub._chest_popup()
	var prop: HomeProp = pods.get_node_or_null("Prop") as HomeProp if pods != null else null
	_expect(prop != null and prop.hold, "Home: the pod stays open while its sheet shows")
	hub._hide_panels()
	_expect(prop != null and not prop.hold, "Home: the pod settles once its sheet goes")
	sv = Progress.read()
	sv["stage_unlocked"] = 10
	sv["selected_stage"] = 6
	Progress.write(sv)
	hub._load_save()
	hub._on_energy_changed()
	_expect(eb != null and eb.visible, "Home: the fuel counter shows once a stage costs")
	var play: Button = hub._find_button(hub, "PlayButton")
	var e0: int = Energy.update(Progress.read())
	hub._transitioning = true
	if play != null:
		play.pressed.emit()
	_expect(play != null and Energy.update(Progress.read()) == e0 and not play.disabled and int(hub.stage) == 6, "Home: PLAY charges no fuel while a page is changing (%d -> %d)" % [e0, Energy.update(Progress.read())])
	hub._transitioning = false
	hub.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0

# HEROES SWEEP (2026-12-02, REVIEW-sweep-heroes.md), the logic: a saved kit keeps its hero and its base, the Star
# Chart's Back returns to the Heroes tab, unlocking a hero puts the page on him, NEW chips in the card book and
# on the weapon's ladder (a first look takes what is there as seen)
func _check_sweep_heroes() -> void:
	var lk := {"stage_unlocked": 20, "pilot_xp": 99999, "hero": {"selected": "rook", "owned": ["rook", "sparks"]},
		"base": {"slots": ["shield_gen", "armory", "", ""], "levels": {"shield_gen": 1, "armory": 2, "medbay": 1, "hangar": 1}}}
	var lv_b: Dictionary = lk.base.levels
	Loadouts.save_slot(lk, 0, "Rook kit")
	var hh := Heroes.read(lk)
	hh.selected = "sparks"
	lk["hero"] = Heroes.write(hh)
	lk["base"] = {"slots": ["shield_gen", "medbay", "hangar", ""], "levels": lv_b}
	Loadouts.save_slot(lk, 1, "Sparks kit")
	Loadouts.rename(lk, 1, "Sparky")   # (a rename rewrites every kit: their heroes must live through it)
	_expect(String(Loadouts.read(lk)[0].get("hero", "")) == "rook" and String(Loadouts.read(lk)[1].get("hero", "")) == "sparks", "kits keep their hero through a save and a rename")
	_expect(Loadouts.apply(lk, 0) and Heroes.selected(Heroes.read(lk)) == "rook", "a kit puts its hero back on duty")
	var bs: Array = Base.read(lk).slots
	_expect(String(bs[0]) == "shield_gen" and String(bs[1]) == "armory" and String(bs[2]) == "hangar", "a kit puts its buildings back, and a pod it left empty keeps its building (%s)" % str(bs))
	_expect(Loadouts.apply(lk, 1) and Heroes.selected(Heroes.read(lk)) == "sparks" and String(Base.read(lk).slots[1]) == "medbay", "and the other kit brings back its own hero and base")
	lk["base"] = {"slots": ["shield_gen", "hangar", "armory", ""], "levels": lv_b}
	Loadouts.apply(lk, 0)
	bs = Base.read(lk).slots
	_expect(String(bs[1]) == "armory" and String(bs[2]) == "hangar", "a kit's building trades pods with the one it moves, nothing is lost (%s)" % str(bs))
	var lj = JSON.parse_string(JSON.stringify(lk))
	_expect(String(Loadouts.read(lj)[1].get("hero", "")) == "sparks" and Array(Loadouts.read(lj)[0].get("base", [])).has("armory"), "kits keep hero and base in the save file")
	var nb := {"stage_unlocked": 20, "hero": {"selected": "rook", "owned": ["rook"]}}
	Loadouts.save_slot(nb, 0)
	_expect(Loadouts.apply(nb, 0) and not nb.has("base"), "a kit does not hand a base to a save before its migration (the turrets' refund)")
	# the Star Chart is opened only from the Heroes page: its Back returns there; an unlocked hero takes the page
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	_expect(gsrc.contains("set_meta(\"hub_tab\", \"NavGear\")   # Back returns to Home on the Heroes tab, as from the Forge and the Lab\n\t\t\tUIKit.go(self, \"res://star_chart.tscn\")"), "the Star Chart's Back returns to the Heroes tab")
	var ou_at := gsrc.find("func _on_unlock(")
	var ou_end := gsrc.find("\nfunc ", ou_at + 10)
	var ou := gsrc.substr(ou_at, (ou_end if ou_end > ou_at else gsrc.length()) - ou_at)
	_expect(ou.contains("\t_select_hero(id)\n") and not ou.contains("PilotRig.set_gear(data)"), "unlocking a hero puts the page on him (weapon view, lit showcase, Weapon tile)")
	# the card book: what is open at the first look is not NEW; a card a level opens is NEW until tapped
	var cs := {"stage_unlocked": 30, "pilot_xp": 0, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 5}}}
	_expect(HeroCards.news(cs, "rook").is_empty() and Dictionary(cs.get("new_seen", {})).has(HeroCards.NEW_CAT + "rook"), "card book: the first look takes what is open as seen (no flood)")
	var o5 := HeroCards.open_ids(cs, "rook")
	var want: Array = []
	var at_lv := 0
	for l in range(6, 31):
		cs.hero.levels["rook"] = l
		for id in HeroCards.open_ids(cs, "rook"):
			if not o5.has(id):
				want.append(id)
		if not want.is_empty():
			at_lv = l
			break
	var nw := HeroCards.news(cs, "rook")
	var same := nw.size() == want.size() and not nw.is_empty()
	for id in want:
		same = same and nw.has(id)
	_expect(same, "card book: the cards Lv.%d opens are NEW (%s, want %s)" % [at_lv, str(nw), str(want)])
	if not nw.is_empty():
		Unlocks._add_seen(cs, HeroCards.NEW_CAT + "rook", String(nw[0]))
		_expect(not HeroCards.news(cs, "rook").has(nw[0]), "card book: a NEW card tapped is NEW no more")
	_expect(HeroCards.news(cs, "sparks").is_empty() and not Dictionary(cs.new_seen).has(HeroCards.NEW_CAT + "sparks"), "card book: no NEW cards for a hero he does not have")
	# the weapon's ladder: rows at Lv.10, 15, 20, 30; a row the weapon reaches is NEW until seen
	_expect(WeaponSteps.row_levels() == [10, Heroes.CD_WEAPON_LV, 20, 30], "weapon ladder: its rows (%s)" % str(WeaponSteps.row_levels()))
	var cls := Arsenal.first("rook")
	var ws := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 30}}, "arsenal": {"rook": {"owned": [cls], "equipped": cls, "levels": {cls: 9}}}}
	_expect(WeaponSteps.news(ws).is_empty() and Dictionary(ws.get("new_seen", {})).has(WeaponSteps.NEW_CAT), "weapon ladder: the first look takes what is reached as seen")
	ws.arsenal.rook.levels[cls] = 16
	var wn := WeaponSteps.news(ws)
	_expect(wn.size() == 2 and wn.has("rook:10") and wn.has("rook:15"), "weapon ladder: the rows a weapon reaches are NEW (%s)" % str(wn))
	Unlocks._add_seen(ws, WeaponSteps.NEW_CAT, "rook:10")
	_expect(WeaponSteps.news(ws) == ["rook:15"], "weapon ladder: a row seen is NEW no more")

# HOME TIDY (2026-12-05, Luna's dev478 review, Rudy "Yes, tidy it"; REVIEW-home-tidy.md): Home's top from six rows to
# four. NEXT is a quiet sub-line under the big stage name (one block); "Rook is ready to ASCEND" left Home: the Heroes
# button of the bar wears the gold up-arrow badge (not the red dot) and so does the ready hero's face in the roster.
func _check_home_tidy() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var hub_s: GDScript = load("res://hub.gd")
	var nofree := {"chest_u": 9999999999, "chest_e": 9999999999, "pack_daily": 9999999999, "pack_weekly": 9999999999, "pack_monthly": 9999999999}
	var ess := {}
	for k in ["ess_ion", "ess_frost", "ess_nightmare", "ess_scavenger", "ess_solar", "ess_void"]:
		ess[k] = 99
	var rs := {"hints_on": false, "stage_unlocked": 27, "selected_stage": 26, "coins": 50000, "crystals": 0, "pilot_xp": 999999, "store_free": nofree,
		"energy": Energy.MAX, "energy_t": Time.get_unix_time_from_system(), "materials": ess,
		"hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 20, "sparks": 5}, "tiers": {"rook": 2}, "shards": {"rook": 40}}}
	# 1. the rules: who is ready, the goal carries "ascend", the bar mark follows it
	_expect(Heroes.ascend_hero(rs) == "rook" and bool(hub_s.ascend_mark(rs)), "home tidy: Rook at his cap with all in hand is ready to ascend")
	_expect(bool(Goals.next(rs).get("ascend", false)), "home tidy: the ascend goal is marked so Home leaves it off (%s)" % Goals.next(rs).get("text", ""))
	var short: Dictionary = rs.duplicate(true)
	short.hero.shards["rook"] = 0
	_expect(Heroes.ascend_hero(short) == "" and not bool(hub_s.ascend_mark(short)), "home tidy: short of shards, no badge")
	var other: Dictionary = short.duplicate(true)
	other.hero.levels["sparks"] = Heroes.level_cap(Heroes.read(other), "sparks")
	other.hero.shards["sparks"] = 999
	_expect(Heroes.ascend_hero(other) == "sparks", "home tidy: a hero off duty who is ready lights the badge too (%s)" % Heroes.ascend_hero(other))
	var unowned: Dictionary = short.duplicate(true)
	unowned.hero.levels["frost"] = 99
	unowned.hero.shards["frost"] = 999
	_expect(Heroes.ascend_hero(unowned) == "", "home tidy: a hero you do not own never lights it")
	# 2. the badge itself: replaces the red dot while it shows, gives it back when it goes
	var bt := Button.new()
	root.add_child(bt)
	UIKit.dot(bt, true)
	UIKit.ascend_badge(bt, true)
	_expect(bt.get_node_or_null("AscendBadge") != null and not (bt.get_node("Dot") as CanvasItem).visible, "home tidy: the ascend badge hides the red dot under it")
	UIKit.ascend_badge(bt, true)
	_expect(bt.find_children("AscendBadge", "", false, false).size() == 1, "home tidy: one badge, however often it is asked")
	UIKit.ascend_badge(bt, false)
	_expect(bt.get_node_or_null("AscendBadge") == null and (bt.get_node("Dot") as CanvasItem).visible, "home tidy: the badge goes and the red dot is back")
	bt.queue_free()
	_expect(UIKit.next_line({}) == null and UIKit.next_line({"name": "Crystal World", "when": "after stage 30"}) is HBoxContainer, "home tidy: the quiet Next line")
	# 3. Home itself
	var keep := Progress.read()
	Progress.write(rs)
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 4:
		await process_frame
	hub._on_energy_changed()
	var goal: Button = hub._goal_btn
	_expect(goal != null and not goal.visible, "home tidy: no 'ready to ASCEND' line on Home (%s)" % (goal.text if goal != null else "none"))
	var nb := hub.find_child("NameBlock", true, false)
	var ns := hub.find_child("NextSlot", true, false) as Control
	_expect(nb != null and ns != null and ns.get_parent() == nb and (nb.get_child(0) as Control) == hub._stage_btn.get_parent(), "home tidy: NEXT sits in the stage name's block, under the name (the name row: the name and its Map chip)")
	var nu := Unlocks.next_up(Progress.read())
	_expect(nu.is_empty() or (ns.visible and ns.get_child_count() == 1 and not (ns.get_child(0) is PanelContainer)), "home tidy: the next unlock shows as a quiet line, no pill")
	var rows := 0
	for c in (hub.find_child("StageBlock", true, false) as Control).get_children():
		if c is Control and (c as Control).visible:
			rows += 1
	_expect(rows <= 5, "home tidy: the stage line + four rows at most (%d)" % rows)
	var gb: Button = hub._nav_btn("NavGear")
	var gdot := gb.get_node_or_null("Dot") as CanvasItem
	_expect(gb.get_node_or_null("AscendBadge") != null and (gdot == null or not gdot.visible), "home tidy: the Heroes button wears the ascend badge, not the red dot")
	Progress.write(short)
	hub._on_energy_changed()
	_expect(gb.get_node_or_null("AscendBadge") == null, "home tidy: the badge goes once nobody can ascend")
	hub.queue_free()
	await process_frame
	# 4. the Heroes page: the ready hero's face wears the badge, the others do not
	Progress.write(other)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	var faces: Dictionary = {}
	for fb in gp._roster_faces:
		if is_instance_valid(fb):
			faces[String((fb as Control).tooltip_text)] = fb
	var fs: Control = faces.get(String(Heroes.ROSTER["sparks"].name), null)
	var fr: Control = faces.get(String(Heroes.ROSTER["rook"].name), null)
	_expect(fs != null and fs.get_node_or_null("AscendBadge") != null and fr != null and fr.get_node_or_null("AscendBadge") == null, "home tidy: the roster face of the hero who can ascend wears the badge (and only his)")
	# (review 2026-12-05) he ASCENDS on this very page: the row is not rebuilt (_paint_roster's quick path), yet his
	# badge must go; and a hero brought to his cap on the page lights it without a rebuild
	gp._tap_hero("sparks")
	await process_frame
	gp._on_evolve()
	await process_frame
	_expect(Heroes.tier(Heroes.read(Progress.read()), "sparks") > Heroes.tier(Heroes.read(other), "sparks") and is_instance_valid(fs) and fs.get_node_or_null("AscendBadge") == null, "home tidy: after the ASCEND on the Heroes page his face loses the badge")
	var lit: Dictionary = Progress.read()
	lit.hero.levels["rook"] = Heroes.level_cap(Heroes.read(lit), "rook")
	lit.hero.shards["rook"] = 999
	lit["coins"] = 50000
	Progress.write(lit)
	gp.hero = Heroes.read(lit)
	gp._paint_roster()
	_expect(is_instance_valid(fr) and fr.get_node_or_null("AscendBadge") != null, "home tidy: a hero who becomes ready while the page is open lights the badge on the quick repaint")
	gp.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0

# HEROES SWEEP, on the real page: the ability hint waits for shards he can spend, LEVEL UP carries its price,
# holding the Loadout square with no kit in use opens the first kit, the Weapons page's UPGRADE follows the
# wallet, and the NEW chips come and go on the Weapon tile, the ladder, the Cards square and the card book
func _check_heroes_page() -> void:
	var keep := Progress.read()
	var cls := Arsenal.first("rook")
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 100, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 5}, "tiers": {"rook": 1}},
		"arsenal": {"rook": {"owned": [cls], "equipped": cls, "levels": {cls: 9}}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	# 1. the "spend his shards" hint: not while he cannot pay, yes once he can
	_expect(not gp._ability_hint_due(), "Heroes: no ability hint while he cannot pay its first upgrade")
	gp.hero.shards["rook"] = Heroes.ability_up_cost(gp.hero, "rook")
	_expect(gp._ability_hint_due(), "Heroes: the ability hint once he can pay it")
	gp.hero.shards["rook"] = 0
	# 2. LEVEL UP with its price inside
	var lv: int = Heroes.level(gp.hero, "rook")
	_expect(gp._level_box != null and gp._level_box.visible and String(gp._level_cost.text) == UIKit.num(Heroes.level_cost(lv)) and String(gp._level_btn.text) == "", "Heroes: LEVEL UP carries its price (%s)" % (gp._level_cost.text if gp._level_cost != null else "none"))
	# 3. holding the Loadout square with no kit in use: the first kit, not "Loadout 0" reading the third
	var n0: int = gp.get_child_count()
	gp._loadout_box(-1)
	var eds: Array = gp.find_children("*", "LineEdit", true, false)
	_expect(not eds.is_empty() and String((eds[eds.size() - 1] as LineEdit).text) == "Loadout 1", "Heroes: the Loadout sheet with no kit in use opens kit 1")
	_drop_children(gp, n0)
	# 4. the Weapons page's UPGRADE follows the wallet
	var wid: String = gp.gear.equipped["Weapon"]
	if gp._lvl(wid) < GearData.cap_of(gp.gear, wid):
		gp.coins = 99999999
		gp._weapons_screen()
		var wl: Control = gp.get_child(gp.get_child_count() - 1)
		var ub := wl.find_child("UpgradeGo", true, false) as Button
		_expect(ub != null and not ub.disabled, "Weapons page: UPGRADE lit with the coins for it")
		_expect(ub != null and ub.text.contains("ATK %s" % gp._stat_text("Weapon", gp._lvl(wid) + 1)), "Weapons page: UPGRADE says what the next level gives (value before spending)")
		gp.coins = 0
		gp._repaint_upgrade(wl)
		_expect(ub != null and ub.disabled, "Weapons page: UPGRADE goes dark once a purchase on the page leaves him short")
		_drop_children(gp, gp.get_child_count() - 1)
	gp.coins = int(gp._read().get("coins", 0))
	# 5. NEW on the Weapon tile when his weapon reaches a ladder row; its page shows the row and clears the tile
	var tile: Control = gp._slot_tiles["Weapon"]
	_expect(tile.get_node_or_null("NewChip") == null, "Weapon tile: no NEW at the first look")
	gp.gear.levels[wid] = 10
	gp._save()
	gp._select("Weapon")
	_expect(tile.get_node_or_null("NewChip") != null, "Weapon tile: NEW once his weapon reaches Lv.10")
	gp._weapons_screen()
	var wl2: Control = gp.get_child(gp.get_child_count() - 1)
	_expect(wl2.find_child("NewOver", true, false) != null and tile.get_node_or_null("NewChip") == null and not Unlocks.is_new(Progress.read(), WeaponSteps.NEW_CAT, "rook:10"), "Weapons page: the Lv.10 row wears NEW, the tile's chip goes, the row counts as seen")
	_drop_children(gp, gp.get_child_count() - 1)
	gp._select("Weapon")
	_expect(tile.get_node_or_null("NewChip") == null, "Weapon tile: NEW no more once its page was opened")
	# 6. the Cards square and the card book: a card his next level opens
	_expect(gp._cards_btn.get_node_or_null("NewChip") == null, "Cards square: no NEW at the first look")
	var o_now := HeroCards.open_ids(gp._read(), "rook")
	var newc := ""
	var lvl_to := lv
	while newc == "" and lvl_to < 30:
		lvl_to += 1
		var probe: Dictionary = gp._read()
		probe["hero"]["levels"]["rook"] = lvl_to
		for id in HeroCards.open_ids(probe, "rook"):
			if not o_now.has(id) and newc == "":
				newc = String(id)
	var d2: Dictionary = gp._read()
	gp.hero.levels["rook"] = lvl_to
	d2["hero"] = Heroes.write(gp.hero)
	gp._write_data(d2)
	gp._paint_hero()
	_expect(newc != "" and gp._cards_btn.get_node_or_null("NewChip") != null, "Cards square: NEW once Lv.%d opens %s" % [lvl_to, newc])
	var c0: int = gp.get_child_count()
	gp._cards_book()
	var book: Control = gp.get_child(gp.get_child_count() - 1)
	var ki := -1
	for k in Cards.KIND_ORDER.size():
		if HeroCards.of_kind(String(Cards.KIND_ORDER[k]), "rook").has(newc):
			ki = k
			break
	if ki >= 0:
		(book.get_meta("pick_tab") as Callable).call(ki)
		var tabs := book.find_child("Tabs", true, false) as HBoxContainer
		var tb := UIKit.tab_button(tabs, ki)
		var tile_c := book.find_child(("Recipe_" if Cards.KIND_ORDER[ki] == "evo" else "Tile_") + newc, true, false) as Button
		_expect(tb != null and tb.get_node_or_null("NewChip") != null and tile_c != null and tile_c.get_node_or_null("NewChip") != null, "card book: NEW on the new card and on its tab")
		if tile_c != null:
			tile_c.pressed.emit()
			_expect(tile_c.get_node_or_null("NewChip") == null and not Unlocks.is_new(Progress.read(), HeroCards.NEW_CAT + "rook", newc), "card book: a NEW card tapped loses its chip, and is seen in the save")
	_drop_children(gp, c0)
	gp._cards_new_chip()
	var still := HeroCards.news(gp._read(), "rook")
	_expect((gp._cards_btn.get_node_or_null("NewChip") != null) == not still.is_empty(), "Cards square: its NEW follows what is left unseen (%s)" % str(still))
	gp.queue_free()
	Progress.write(keep)
	await create_timer(0.8).timeout
	await process_frame

# take the sheets and pages a check opened off a page (every child from index `from` on), at once
# WEAPON PAGE (SETTLED-2026-12-07.md "WEAPON PAGE", the weapon builder): three bands (a fixed stage of about 40%, the
# socket row, the track); the track's state language and its ONE panel; Preview of a locked step at that step's level
# (the Specialty's = the final form); the Specialty in gold, not the chips' Mythic red; its name apart from Sparks';
# the Mastery drawer slimmed to mastery, the cap line and Reset; a Preview never writes the real save
func _check_weapon_page() -> void:
	var keep := Progress.read()
	var cls := Arsenal.first("rook")
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 100, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 20}, "tiers": {"rook": 3}},
		"arsenal": {"rook": {"owned": [cls], "equipped": cls, "levels": {cls: 17}}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	var n0: int = gp.get_child_count()
	var item: String = gp.gear.equipped["Weapon"]
	gp._weapons_screen()
	await process_frame
	var wl: Control = gp.get_child(gp.get_child_count() - 1)
	var stage := wl.find_child("WeaponStage", true, false) as Control
	var mid: Variant = wl.get_meta("mid", null)
	var st_h := stage.custom_minimum_size.y if stage != null else -1.0
	_expect(stage != null and mid is Node and not (mid as Node).is_ancestor_of(stage) and st_h >= gp.size.y * 0.39, "weapon page: the stage is fixed (outside the scroll) and about 40%% of the page (%d of %d)" % [int(st_h), int(gp.size.y)])
	_expect(stage != null and bool(stage.get("idle")) and stage.find_child("FireCaption", true, false) != null and stage.find_child("MasteryButton", true, false) != null, "weapon page: the stage hovers and carries the shot name as its caption and the Mastery icon")
	_expect(wl.find_child("OwnSlot1", true, false) != null and wl.find_child("ChipSlot", true, false) != null, "weapon page: the socket row stays")
	var tr: Variant = wl.find_child("WeaponTrack", true, false)
	var states := {}
	if tr != null:
		for nd in tr.nodes:
			states[int(nd.at)] = String(nd.state)
	_expect(tr != null and states.size() == WeaponSteps.LEVELS.size() + 1 and states.get(5) == "done" and states.get(10) == "live" and states.get(15) == "done" and states.get(20) == "next" and states.get(25) == "locked" and states.get(0) == "locked", "weapon track: Lv.5..30 and the Specialty in the state language (%s)" % str(states))
	_expect(tr != null and String(tr.nodes[3].sub) == "3 Lv. to go", "weapon track: the next node says how far it is")
	for at in [5, 10, 15, 20, 25, 30]:
		_expect(wl.find_child("Step%d" % at, true, false) is Button, "weapon track: a tap target on Lv.%d" % at)
	var spb := wl.find_child("StepSp", true, false) as Button
	_expect(spb != null, "weapon track: a tap target on the Specialty")
	if spb != null:   # the one panel follows the tapped node: the locked Specialty shows its name, its rule and a Preview
		spb.pressed.emit()
		await process_frame
		var pn := wl.find_child("StepPanel", true, false) as Control
		var txt := ""
		for l in pn.find_children("*", "Label", true, false):
			if not l.is_queued_for_deletion():
				txt += (l as Label).text + "|"
		_expect(txt.contains(String(Arsenal.special("rook").name)) and txt.contains(Arsenal.special_rule()) and pn.find_child("StepPreview", true, false) != null, "weapon track: tapping the Specialty shows it in the one panel with a Preview (%s)" % txt)
	# Preview of a locked step fights at that step's level with its chip in; the Specialty's = the final form
	var row20: Array = gp._wt_preview_row("rook", item, 20, "shape3")
	var ps: Dictionary = gp._preview_save("rook", item, row20, gp._wt_preview_lv(item, 20), false)
	_expect(row20.has("shape3") and not row20.has("shape2") and Arsenal.level(Arsenal.read(ps), "rook", cls) == 20 and Chips.fitted(ps, "rook", cls, 20).has("shape3"), "weapon track: Preview on Lv.20 fights at Lv.20 with its shape in (%s)" % str(row20))
	var rowsp: Array = gp._wt_preview_row("rook", item, 0, Chips.SPECIAL)
	var pss: Dictionary = gp._preview_save("rook", item, rowsp, gp._wt_preview_lv(item, 0), true)
	var lv_sp: Dictionary = Chips.live(pss, "rook", cls, GearData.MAX_LEVEL)
	_expect(bool(lv_sp.special) and int(lv_sp.form) == 3 and bool(lv_sp.cap) and Arsenal.level(Arsenal.read(pss), "rook", cls) == GearData.MAX_LEVEL, "weapon track: the Specialty's Preview is the final form (Lv.30, best shape, capstone, Specialty) (%s)" % str(rowsp))
	var real_a := Arsenal.read(Progress.read())
	_expect(Arsenal.level(real_a, "rook", cls) == 17 and not bool(Progress.read().get("special_test", false)), "weapon track: a Preview never touches the real save")
	# the Mastery drawer: mastery, the cap line, Reset (how it fires went behind the caption, the level steps onto the track)
	gp._weapon_info(wl, "rook", item)
	await process_frame
	var sh := wl.get_node_or_null("WeaponSheet")
	var shtxt := ""
	if sh != null:
		for l in sh.find_children("*", "Label", true, false):
			shtxt += (l as Label).text + "|"
	_expect(sh != null and shtxt.contains("mastery") and not shtxt.contains("Level steps") and not shtxt.contains(String(Shots.text(Heroes.style_of("rook"), cls)) + ":"), "weapon page: the Mastery drawer keeps only mastery, the cap line and Reset")
	# the Specialty in gold (still Mythic underneath: prices and counters unchanged), every Specialty named apart
	_expect(Chips.color(Chips.SPECIAL) == Chips.RARITY.legendary.col and Chips.rarity_name(Chips.SPECIAL) == "Legendary" and Chips.rarity_of(Chips.SPECIAL) == "mythic", "weapon page: the Specialty shows in Legendary gold, not Mythic red")
	var seen_n := {}
	var dup := ""
	for h in Arsenal.SPECIALS:
		var sn := String(Arsenal.SPECIALS[h].name)
		if seen_n.has(sn):
			dup = sn
		seen_n[sn] = true
	_expect(dup == "", "weapon page: every Specialty has its own name (%s twice)" % dup)
	_expect(gp._spec_pic("rook") != null and gp._spec_pic("sparks") != null, "weapon track: the Specialty node shows Luna's fight art")
	_expect(gp._wpn_look_path("rook") == "" and gp._stage_pic("rook", GearData.MAX_LEVEL) == gp._side_pic("rook"), "weapon page: no look worn and no final form painted = today's side view")
	_drop_children(gp, n0)
	gp.queue_free()
	await process_frame
	Progress.write(keep)

func _drop_children(host: Node, from: int) -> void:
	for i in range(host.get_child_count() - 1, from - 1, -1):
		var c := host.get_child(i)
		host.remove_child(c)
		c.queue_free()

# THE INFRA SWEEP (2026-12-02, REVIEW-sweep-infra.md): a sheet's button runs once however fast it is tapped while the
# sheet slides out; the spare copy of the save is made the safe way (never from a file that does not read; a finished
# temp copy is a spare too; AppGuard goes through it); every switch the Settings page saves is read back by the game;
# the privacy sheet names the tab that has the Vibration switch; a motion moment before setup() is skipped.
func _check_infra() -> void:
	# 1. a double tap on a sheet's gold button: the second tap lands while the sheet leaves and must not run it again
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	var runs: Array = [0, 0]
	var r := UIKit.sheet(host, {"title": "Test", "main": ["GO", func(): runs[0] = int(runs[0]) + 1]})
	var go_btn: Button = (r.foot as Node).get_child(0) as Button
	go_btn.pressed.emit()
	go_btn.pressed.emit()
	_expect(int(runs[0]) == 1, "infra: a double tap on a sheet's button ran it %d times (once wanted)" % int(runs[0]))
	_expect(go_btn.mouse_filter == Control.MOUSE_FILTER_IGNORE, "infra: a closing sheet's buttons still answer a finger")
	_expect((r.panel as Control).mouse_filter == Control.MOUSE_FILTER_STOP and (r.layer as Control).mouse_filter == Control.MOUSE_FILTER_STOP, "infra: a closing sheet lets a tap through to the page behind it")
	var rk := UIKit.sheet(host, {"title": "Keep", "keep": true, "main": ["+1", func(): runs[1] = int(runs[1]) + 1]})
	var k_btn: Button = (rk.foot as Node).get_child(0) as Button
	k_btn.pressed.emit()
	k_btn.pressed.emit()
	_expect(int(runs[1]) == 2, "infra: a sheet that stays open ran its button %d times for two taps" % int(runs[1]))
	UIKit.close_sheet(rk.layer)
	host.queue_free()
	# 2. the spare copy (SaveIO.backup, used by AppGuard at start and when the app goes to the background)
	var dir := "user://infra_check/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + f))
	SaveIO.use_dir(dir)
	SaveIO.quiet = true
	_expect(not SaveIO.backup() and not FileAccess.file_exists(SaveIO.BAK), "infra: a spare copy was made with no save")
	SaveIO.write({"coins": 5})
	_expect(SaveIO.backup() and _coins_in(SaveIO.BAK) == 5 and not FileAccess.file_exists(SaveIO.BAK_TMP), "infra: the spare copy does not hold the save, or its temp file was left")
	_expect(SaveIO.backup() and _coins_in(SaveIO.BAK) == 5, "infra: the same spare copy twice in a row failed")
	var cut := FileAccess.open(SaveIO.PATH, FileAccess.WRITE)
	cut.store_string("{\"coins\": 9")
	cut.close()
	_expect(not SaveIO.backup() and _coins_in(SaveIO.BAK) == 5, "infra: a save that does not read became the spare copy")
	# a spare copy finished but killed before its rename, then the save and the .bak lost: it brings the save back
	DirAccess.rename_absolute(ProjectSettings.globalize_path(SaveIO.BAK), ProjectSettings.globalize_path(SaveIO.BAK_TMP))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveIO.PATH))
	SaveIO.use_dir(dir)   # (the next start)
	_expect(SaveIO.exists() and int(SaveIO.read().get("coins", 0)) == 5, "infra: a finished spare temp copy did not bring the save back")
	SaveIO.wipe()
	_expect(not FileAccess.file_exists(SaveIO.BAK_TMP) and not SaveIO.exists(), "infra: a reset on purpose left the spare temp copy")
	SaveIO.write({"coins": 7})
	var guard: Node = load("res://app_guard.gd").new()
	guard.call("guard_save")
	_expect(_coins_in(SaveIO.BAK) == 7 and not FileAccess.file_exists(SaveIO.BAK_TMP), "infra: AppGuard's start-up copy is not the save")
	guard.free()
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))
	SaveIO.use_dir("user://")
	SaveIO.quiet = false
	# 3. every switch the Settings page saves is read back somewhere else (else it would not stick after a restart)
	var src := FileAccess.get_file_as_string("res://settings.gd")
	var others := ""
	for f in DirAccess.get_files_at("res://"):
		if f.ends_with(".gd") and f != "settings.gd":
			others += FileAccess.get_file_as_string("res://" + f)
	var keys: Array = ["perf"]   # (saved through Perf.set_mode)
	for m in RegEx.create_from_string("_save\\(\"([a-z_]+)\"").search_all(src):
		keys.append(m.get_string(1))
	for k in keys:
		_expect(others.contains("get(\"%s\"" % String(k)), "infra: Settings saves \"%s\" but nothing reads it back" % String(k))
	_expect(keys.size() >= 12, "infra: the Settings switches were not all found (%d)" % keys.size())
	# 4. the privacy sheet sends the player to the tab that has the Vibration switch
	var vib_at := src.find("\"Vibration\"")
	var priv := ""
	for row in Legal.PRIVACY:
		if String(row[0]).to_lower().contains("vibration"):
			priv = String(row[1])
	_expect(vib_at > src.find("func _fill_general") and vib_at < src.find("func _fill_fight") and priv.contains("under General"), "infra: the privacy sheet names the wrong Settings tab for vibration")
	# 5. the store achievement for owning every hero counts every hero
	var full := Achievements.by_id("heroes_all")
	_expect(not full.is_empty() and Achievements.goal(full) == Heroes.pool().size() and not bool(full.inc), "infra: 'Full Squadron' does not ask for all %d heroes (an unlock, not steps: the number grows with each release)" % Heroes.pool().size())
	# a player who owned 12 of 12 before a release keeps Full Squadron once it was earned; a new one needs every hero
	var dev_a: bool = DevTools.on
	DevTools.on = false
	var twelve := {"hero": {"selected": "rook", "owned": Heroes.ORDER.duplicate(), "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	var every := {"hero": {"selected": "rook", "owned": Heroes.pool().duplicate(), "levels": {}, "def": {}, "tiers": {}, "shards": {}}}
	_expect(Achievements.value(twelve, full) == 12 and Achievements.earned(twelve, full, ["heroes_all"]) and Achievements.earned(every, full, []) and (Heroes.pool().size() == 12 or not Achievements.earned(twelve, full, [])), "infra: Full Squadron, once earned with 12 of 12, stays earned after a release; owning every hero earns it")
	DevTools.on = dev_a
	# 6. a motion moment before setup() is skipped (the pictures may already be loaded by another page)
	MotionFx.tex("_")
	var mx := MotionFx.new()
	mx.spark(Vector2.ZERO, Color.WHITE, 20.0)
	mx.ripple(Vector2.ZERO, Color.WHITE)
	mx.step(0.1)
	_expect(mx._n_sp == 0 and mx._n_rp == 0 and mx._sp_t.is_empty(), "infra: a motion moment before setup() reached an empty pool")

func _coins_in(path: String) -> int:
	if not FileAccess.file_exists(path):
		return -1
	var j = JSON.parse_string(FileAccess.get_file_as_string(path))
	return int((j as Dictionary).get("coins", -1)) if j is Dictionary else -1

# the stand-in ad (ads.gd) ends by itself and pays once. It used to wait on a lambda that called the empty
# placeholder it had replaced, so the "AD 1 of 1" screen never left and blocked every touch.
func _check_ad_stand_in() -> void:
	var was: bool = Ads.LIVE
	Ads.LIVE = true
	var paid: Array = [0]
	Ads.show(root, 1, func(): paid[0] = int(paid[0]) + 1)
	var layer: Node = root.get_node_or_null("AdStandIn")
	_expect(layer != null, "infra: the stand-in ad did not show")
	await create_timer(Ads.STAND_IN_S + 0.3).timeout
	_expect(int(paid[0]) == 1 and (layer == null or not is_instance_valid(layer) or layer.is_queued_for_deletion()), "infra: the stand-in ad did not end by itself and pay once (paid %d)" % int(paid[0]))
	Ads.LIVE = was

# NIGHT ROUND 4 (2026-12-03, REVIEW-night-round4.md): a phone clock moved back or forth pays nothing twice; side
# modes and the end of the campaign; the phone's Back on every layer; the last hand-built drawers on the house sheet
func _check_night_round4() -> void:
	var now := int(Time.get_unix_time_from_system())
	# 1. Today's Mission: a clock set back past a day already played pays nothing again
	var ms := {"stage_unlocked": 30}
	var first := Promotion.daily_finish(ms, true, 1.0, 0.0)
	_expect(int(first.new) == 3 and not Dictionary(first.reward).is_empty(), "round4: a first clean Mission win pays its three steps (%s)" % str(first))
	var back := Promotion.daily_finish(ms, true, 1.0, 0.0, Promotion.day() - 1)
	_expect(int(back.new) == 0 and Dictionary(back.reward).is_empty() and int(ms.daily_day) == Promotion.day(), "round4: the Mission must not pay again with the clock a day back (%s)" % str(back))
	_expect(not Promotion.daily_won(ms, Promotion.day() - 1), "round4: a day back is no new first win")
	# 2. Welcome back: the stamp never moves backwards
	var ws := {"stage_unlocked": 20, "last_seen": now + 3 * 86400}
	Welcome.check(ws)
	_expect(int(ws.last_seen) == now + 3 * 86400 or int(ws.last_seen) >= now + 3 * 86400, "round4: Welcome.check must not move last_seen back")
	# 3. Fuel: a full bar keeps a refill stamp that is ahead of the clock
	var es := {"energy": Energy.MAX, "energy_t": float(now + 3600)}
	Energy.update(es)
	_expect(float(es.energy_t) >= float(now + 3600) - 1.0, "round4: a full Fuel bar must not move its refill clock back")
	_expect(Energy.try_spend(es, 1) and float(es.energy_t) >= float(now + 3600) - 1.0, "round4: the first spend must not move the refill clock back")
	# 4. the weekly event and its store: a week saved ahead of the clock is kept, not started fresh
	var ev := {"stage_unlocked": 40, "event": {"week": Events.week() + 1, "points": 120, "claimed": 4}}
	var st := Events.state(ev)
	_expect(int(st.points) == 120 and int(st.claimed) == 4 and int(st.week) == Events.week() + 1, "round4: a clock set back must not hand out a fresh event track (%s)" % str(st))
	ev["event_shop"] = {"week": Events.week() + 1, "bought": {"key_e": 1}}
	_expect(Events.shop_bought(ev, "key_e") == 1, "round4: the event store limit must hold with the clock set back")
	# ... and an ended week pays what it reached but did not claim
	var old := {"event": {"week": Events.week() - 1, "points": 100, "claimed": 1}, "crystals": 0}
	var paid := Events.settle_week(old)
	_expect(int(paid.get("crystals", 0)) == 10 and int(paid.get("cell", 0)) == 5 and int(paid.get("key_u", 0)) == 1 and int(old.crystals) == 10, "round4: last week's reached steps 2-4 must be paid (%s)" % str(paid))
	_expect(int(Events.state(old).points) == 0 and Events.settle_week(old).is_empty(), "round4: the new week starts fresh and pays once")
	# 5. the Season: a season saved ahead is kept (and its premium)
	var sn := {"stage_unlocked": 30, "season": {"n": Season.number() + 1, "xp": 900, "free": 2, "prem": 0, "premium": true}}
	_expect(int(Season.state(sn).xp) == 900 and bool(Season.state(sn).premium), "round4: a clock set back must not wipe the Season or its premium")
	# 6. deals: with the saved day ahead, today's three count as taken
	var ds := {"deals": {"day": Deals.day() + 1, "bought": []}}
	_expect(Deals.bought(ds).size() >= 3, "round4: a clock set back must not open a second set of deals")
	# 7. the lab: a start counts from its high-water clock; time left is never more than one level
	var rs := {"stage_unlocked": 30, "coins": 100000, "research": {"levels": {}, "active": "", "done_at": 0, "hw": now + 7200}}
	_expect(Research.start(rs, "R") == "" and int(rs.research_tree.done_at) >= now + 7200 + Research.level_time("R", 1), "round4: a lab start must not count from a clock set back")
	var rl := Research.read(rs)
	_expect(Research.left_s(rl) <= Research.level_time("R", 1), "round4: time left is never more than the whole level")
	# 8. a number just under a million
	_expect(UIKit.num(999970) == "1.0M" and UIKit.num(999949) == "999.9k", "round4: 999,970 must read 1.0M (%s)" % UIKit.num(999970))
	# 9-12. source checks: Horde / Boss Rush leave ends the run, Elite peek keeps the Standard stage, the profile and
	# the Campaign know the whole campaign is won, the streak line names what today's win pays
	var bat := FileAccess.get_file_as_string("res://battle.gd")
	var hub_src := FileAccess.get_file_as_string("res://hub.gd")
	_expect(bat.contains("var ends: bool = (horde or boss_rush) and not game_over and not stage_cleared") and bat.contains("_end_run(false)   # the HORDE OVER"), "round4: leaving a Horde or Boss Rush run must end and pay it")
	_expect(hub_src.contains("stage = clampi(int(_stage_of.get(m, _top_stage())), 1, _top_stage())"), "round4: a peek at Elite must not cut the Standard stage")
	_expect(not hub_src.contains("maxi(stage_unlocked - 1, 0), StageData.MAX_STAGE"), "round4: the profile must read the real stage count")
	_expect(FileAccess.get_file_as_string("res://stage_map.gd").contains("var current := s == unlocked and not cleared"), "round4: stage 60 won must not show as the next stage")
	var at4: Dictionary = Progress.attention({"stage_unlocked": 1})   # (the Home dots are one table since 2026-12-05: hub.gd home_marks)
	at4["modes"] = true
	_expect(hub_src.contains("UIKit.dot(_nav_btn(nav)") and Progress.attention({"stage_unlocked": 1}).has("modes") and bool((load("res://hub.gd") as GDScript).call("home_marks", {"stage_unlocked": 1}, at4).NavModes), "round4: the Modes tab must wear a dot for a waiting event reward")
	_expect(FileAccess.get_file_as_string("res://mode_page.gd").contains("\"Win today: day %d  ·  +%d crystals\" % [pay_streak, pay_streak]"), "round4: the streak line must name what today's win pays")   # (Today's Mission has its own page since 2026-12-07)
	_expect(not hub_src.contains("load(\"res://icons/gear_on.png\") if kind == \"gear\""), "round4: the Patrol sheet must not show a weapon it never pays")
	# 13. the phone's Back on a layer that names its own Back, and a sheet inside it first
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.add_child(page)
	page.add_child(Control.new())
	var hits: Array = [0]
	page.set_meta("back", func(): hits[0] = int(hits[0]) + 1)
	var inner := UIKit.sheet_frame(page)
	var guard: GDScript = load("res://app_guard.gd")
	_expect(guard.close_top_sheet(host) and (inner.layer as Node).has_meta("closing") and int(hits[0]) == 0, "round4: Back must close the sheet inside a page first")
	_expect(guard.close_top_sheet(host) and int(hits[0]) == 1, "round4: Back must then run the page's own back")
	page.remove_meta("back")
	for src in ["res://moment.gd", "res://chest_reveal.gd", "res://hub.gd", "res://gear.gd"]:
		var src_text := FileAccess.get_file_as_string(src)   # (UIKit.dialog names the Back of every dialog: Home's drop-down, phase 2)
		_expect(src_text.contains("set_meta(\"back\"") or src_text.contains("UIKit.dialog("), "round4: %s must name its Back" % src)
	# 14. the last hand-built drawers are house sheets: they slide, and Back closes them
	for kind in ["whats_new", "privacy", "spin"]:   # (the Welcome back sheet went 2026-12-05: home_marks)
		var before := host.get_child_count()
		match kind:
			"whats_new": WhatsNew.show(host)
			"privacy": Legal.show_privacy(host)
			"spin": SpinSheet.show(host)
		var top: Node = host.get_child(host.get_child_count() - 1) if host.get_child_count() > before else null
		_expect(top != null and top.has_meta("slider") and top.has_meta("panel"), "round4: %s must be a house sheet (UIKit.sheet_frame)" % kind)
		_expect(guard.close_top_sheet(host) and top != null and top.has_meta("closing"), "round4: Back must close %s" % kind)
	for pair in [["res://store.gd", "var fr := UIKit.sheet_frame(self, Callable(), Color(col, 0.8))"], ["res://quests.gd", "layer.name = \"Sheet\"\n\tvar v: VBoxContainer = fr.body"],
			["res://gear.gd", "_lvl_layer = layer\n\tvar v: VBoxContainer = fr.body"], ["res://gear.gd", "_abl_layer.set_meta(\"abl_body\", v)"]]:
		_expect(FileAccess.get_file_as_string(String(pair[0])).contains(String(pair[1])), "round4: %s must use the house sheet" % String(pair[0]))
	host.queue_free()   # (queued: each sheet has a deferred fit waiting)

# NIGHT ROUND 2 (2026-12-03, REVIEW-night-round2.md): the player-journey findings that were real
func _check_night_round2() -> void:
	var hub_src := FileAccess.get_file_as_string("res://hub.gd")
	var bat := FileAccess.get_file_as_string("res://battle.gd")
	var store_src := FileAccess.get_file_as_string("res://store.gd")
	# 1. Home opened straight onto a tab marks no moment seen
	_expect(hub_src.contains("elif tab_wait:"), "round2: Home opened onto a tab must leave its moments for the next visit")
	# 2. the first boss's hero is not shown again on a later loss
	_expect(bat.contains("_gift_got = \"\"   # (set again below"), "round2: _end_run must clear the gift hero first")
	# 3. no NEW SUIT line while Rook wears the Commander armour from the start
	_expect(bat.contains("if PilotRig.ROOKIE_SUIT and not UIKit.CLEAN:"), "round2: the stage 10 card must not promise a suit that changes nothing")
	# 4. a free pack points to Offers, a free pod to Pods
	var STORE = load("res://store.gd")
	var gs := {"stage_unlocked": 40, "store_free": {"chest_u": int(STORE.now_s())}}
	var gg := Goals.free_store_go(gs)
	_expect(String(gg.get("text", "")) == "A free pack is waiting" and int((gg.go as Array)[2]) == 2 and not gg.has("offers"), "round2: a ready Daily Pack must point to Store > Supplies (its Today section since LONGEVITY-MAP.md item 7) (%s)" % str(gg))
	var gp := Goals.free_store_go({"stage_unlocked": 40})
	_expect(String(gp.get("text", "")) == "A free supply pod is waiting" and int((gp.go as Array)[2]) == 0, "round2: a free pod points to the Pods tab (%s)" % str(gp))
	# 5. a goal naming another hero opens the Heroes page on him
	_expect(FileAccess.get_file_as_string("res://goals.gd").contains("\"hero\": oid") and hub_src.contains("set_meta(\"gear_hero\", String(_goal.hero))"), "round2: the weak-to goal must open on the hero it names")
	# 6. the day 7 gift cell draws its crystals, not an Epic Pod
	_expect(not store_src.contains("ch.texture = UIKit.ic(\"chest2_e_closed\", \"ic_chest_e\")"), "round2: day 7 of the daily gift must not draw a pod it does not give")
	# 7. Season XP deal: locked when the track has less room than it sells
	var sx: Dictionary = {}
	for p in Deals.POOL:
		if String(p.id) == "season_xp":
			sx = p
	if not sx.is_empty():
		var ss := {"stage_unlocked": 20, "crystals": 1000, "season": {"n": Season.number(), "xp": Season.TIERS * Season.TIER_XP - 1}}
		_expect(Deals.locked(ss, sx) != "", "round2: the Season XP deal must be locked with 1 XP of room left")
		ss["season"] = {"n": Season.number(), "xp": 0}
		_expect(Deals.locked(ss, sx) == "", "round2: the Season XP deal is open on an empty track")
	# 8. a menu action rolls the day's quests before it is counted
	var prog := FileAccess.get_file_as_string("res://progress.gd")
	_expect(prog.contains("var d := read()\n\tbump_in(d, key, n)") and prog.contains("-> void:\n\t_roll_daily(d)   # the day's quests take their starting values BEFORE"), "round2: Progress.bump must roll the daily quests first (bump_in, week track 2026-12-05)")
	# 9. big crystal spends ask once
	_expect(store_src.contains("const CONFIRM_FROM := 100") and store_src.count("await _spend_ok(") >= 4, "round2: the big crystal spends must ask once")
	# 10. no pause during the winning flight
	_expect(bat.contains("if _outro_t >= 0.0 and not paused:   # the winning flight"), "round2: the pause must be shut during the winning flight")
	# 13. the crash note keeps the damage, parts and coins
	_expect(bat.contains("\"hp_lost\": _hp_lost, \"hurt\": _took_damage, \"parts\": _parts_got.duplicate()") and bat.contains("coins_earned = int(_coins_f)   # (the coin tile and the pay"), "round2: the crash note must keep damage, parts and coins")
	# 14. the crash note is for the hero who flew it
	_expect(bat.contains("rs_hero != Heroes.selected(Heroes.read(d))") and hub_src.contains("var rid := String(rz.get(\"hero\", \"\"))"), "round2: a resumed fight must be flown by the hero of its note")
	# 12 / 15. a leftover mode request is dropped by Home and every Campaign PLAY
	var ca := {"selected_mode": "horde"}
	_expect(Promotion.clear_ask(ca) and String(ca.selected_mode) == "normal", "round2: a leftover Horde request is cleared")
	_expect(not Promotion.clear_ask({"selected_mode": "normal"}), "round2: a normal request is left alone")
	_expect(hub_src.count("_clear_ask()") >= 2 and hub_src.contains("Promotion.clear_ask(ps)") and FileAccess.get_file_as_string("res://stage_map.gd").contains("Promotion.clear_ask(d)") and FileAccess.get_file_as_string("res://quests.gd").contains("Promotion.clear_ask(qd)"), "round2: every Campaign PLAY must clear a leftover mode request")
	# 16. a save that has used AUTO gets no beginner ring
	_expect(bat.contains("and not sv.has(\"auto_play\")"), "round2: an old save that used AUTO must not get its first-fight ring")

func _check_night_round5() -> void:
	var bat5 := FileAccess.get_file_as_string("res://battle.gd")
	var BAT = load("res://battle.gd")
	# 1. side shots, small shells, Eight Arms and Mirror Image copy the volley's own main shot
	_expect(bat5.contains("var big_b: Dictionary = main_nb") and bat5.contains("var main_b: Dictionary = main_nb") and bat5.contains("var last: Dictionary = main_nb"), "round5: side shots must copy the volley's main shot, not the last bullet")
	# 2. the Arsenal Volley echo does not use up a count
	_expect(bat5.contains("var vn: int = _volley_n") and bat5.contains("_volley_n = vn"), "round5: the Arsenal Volley echo must not shift the 4-volley count")
	# 3. slows: Ink Stain Lv.3 and Deep Freeze keep their balance (the cards say "at least"), a frost hit never lowers a slow, a slow wears off
	_expect(not bat5.contains("(0.15 if _stain_slow else 0.0), bool(w.get") and String(Cards.LEVELS["inkwell_stain"][2]) == "Coated enemies slowed at least 15%", "round5 review: Ink Stain Lv.3 keeps its balance and says 'at least'")
	_expect(bat5.contains("minf(0.12 * _freeze_level, 0.6))") and bat5.contains("if float(e.slow) >= 0.6 and not _is_boss(e)") and bat5.contains("e.slow = maxf(float(e.get(\"slow\", 0.0)), shot_chill)"), "round5 review: Deep Freeze keeps its old balance (higher of the two, freeze-solid at 60%); a frost hit keeps a stronger slow")
	_expect(bat5.contains("if float(e.slow_t) <= 0.0:\n\t\t\t\te.slow = 0.0"), "round5: a slow must wear off with its timer")
	# 4. blind and frozen spitters hold their fire, also under a booster; a blinded Nimbus holds its lightning
	_expect(bat5.contains("if e.fire_t <= 0.0 and e.pos.y > 40.0 and float(e.get(\"freeze_t\", 0.0)) <= 0.0 and not _hk_blind(e):") and bat5.contains("if def.has(\"fire_every\") and float(e.get(\"freeze_t\", 0.0)) <= 0.0 and not _hk_blind(e):"), "round5: a blinded or frozen spitter must not fire under a booster")
	# 5. base: support drone needs the Hangar this fight fields; Ram knocks pickers off; Warden guards with any pod; Repair Bay reads hull once
	_expect(bat5.contains("_base_slots.has(\"hangar\")") and not bat5.contains("DroneData.support_open(sv)) else"), "round5: the support drone must fly only with a fielded Hangar")
	var ram_at := bat5.find("\t\t\"plating\":\n\t\t\tfor e in caught:\n\t\t\t\tif e.has(\"pick_at\"):")
	_expect(ram_at > 0, "round5: the Ram pulse must knock pickers off the shield")
	_expect(bat5.find("if body.has(\"guard\"):") < bat5.find("match DroneData.pod_job(String(_drone.pod)):"), "round5: the Warden must guard before the support pods return")
	_expect(bat5.contains("(2.0 if low else 1.0), hull_max)") and bat5.contains("(WAVE_PATCH + _base_repair * (2.0 if low else 1.0))"), "round5: Repair Bay doubles both repairs from one reading")
	# 6. the NEW ENEMY card uses the enemy's real name
	_expect(bat5.contains("var nm: String = String(StageData.ENEMIES[id].get(\"name\""), "round5: the new-enemy card must use the real name")
	# 7. the Stats sheet builds his weapon as the fight does
	var ow: Dictionary = BAT.menu_weapon("orbit", "frost_rifle", 1, 1)   # (his rifle: the class row says 10 shots a second, his own sniper round one)
	var ocls := "main"
	var ohw: Dictionary = Dictionary(BAT.HERO_WPN.orbit).get(ocls, {})
	_expect(ohw.has("interval") and is_equal_approx(float(ow.interval), float(ohw.interval)), "round5: menu_weapon must lay Orbit's own row over the class (%s)" % str(ow.get("interval")))
	_expect(not ohw.has("damage") or is_equal_approx(float(ow.damage), float(ohw.damage)), "round5: menu_weapon must use Orbit's own damage (%s)" % str(ow.get("damage")))
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	_expect(gsrc.contains("BATTLE.menu_weapon(") and gsrc.contains("WeaponSteps.bonus(s_cls"), "round5: the Stats sheet must read the weapon the fight builds")
	# 8. a hero's passive is shown at his own step (a grade 4 hero arrives on step 4)
	_expect(gsrc.contains("[h.blurb, p_txt, ") and Heroes.passive_text("ember", 4) != String(Heroes.ROSTER.ember.passive), "round5: a locked hero's passive must read at his grade's step")
	_expect(gsrc.contains("for i in WeaponSteps.LEVELS.size():") and gsrc.contains("func _weapon_track("), "round5: the weapon's Lv.5 / 15 / 25 steps must be shown somewhere (the weapon track, SETTLED 7 Dec)")
	# 9. words that matched nothing
	_expect(String(Cards.LEVELS.aegis[0]) == "+30 HP" and String(Cards.LEVELS.burst_fire[2]) == "Bursts come faster", "round5: Aegis and Burst Fire Lv.3 say what they do")
	_expect(String(Heroes.ABILITY_UPS.gizmo[2].text).begins_with("About one enemy in three"), "round5: Loose Change says one in three")
	_expect(StageIntel.line("gunner") == "Fires at your hero" and StageIntel.line("spitter") == "Spits goo at you", "round5: the Home stage sheet says what an enemy does (%s)" % StageIntel.line("gunner"))
	_expect(not FileAccess.get_file_as_string("res://campaign.gd").contains("That was a young one"), "round5: the stage 5 note must not call the Thornwing a young Hive Mother")
	# 10. every enemy intro fits the two lines of its card (236 px, size 11, the HUD font)
	var hf: Font = load("res://fonts/inter_text.tres")
	var two: float = hf.get_height(11) * 2.0 + 1.0
	for eid in StageData.ENEMIES:
		var it := String(StageData.ENEMIES[eid].get("intro", ""))
		if it == "":
			continue
		var sz: Vector2 = hf.get_multiline_string_size(it, HORIZONTAL_ALIGNMENT_LEFT, 236.0, 11)
		_expect(sz.y <= two, "round5: the %s intro is cut off on its card (%d px over 2 lines): %s" % [eid, roundi(sz.y - two), it])

# LUNA'S JOB 5 READY (REVIEW-fx5-prep.md): the death pop and the shots of Orbit, Tundra, Inkwell and Blaze use her
# pictures only when they are there; without them the fight looks exactly as before (the thin ring and the dots,
# the code shots), and every shot of the four still draws
# Luna's job 6 (tools/cut_fx6.gd): a picture is used only when its file is there, else today's stand-in
func _check_fx6_prep() -> void:
	_expect(load("res://tools/cut_fx6.gd") != null, "fx6: the cutter tools/cut_fx6.gd loads")
	var B = load("res://battle.gd")
	B._fx6_load()
	var bad := []
	var ab: Dictionary = B._ab_tex
	for n in B.FX6_AB:
		var c: int = int(B.FX6_AB[n])
		var on := 0
		for i in c:
			if ResourceLoader.exists("res://fx/ability/%s.png" % (String(n) if c == 1 else "%s_%d" % [n, i])):
				on += 1
		if (ab.get(n, []) as Array).size() != on:
			bad.append(n)
	var blast := 0
	for i in 6:
		if ResourceLoader.exists("res://fx/boss/blast_%d.png" % i):
			blast += 1
	if (B._blast_tex as Array).size() != blast:
		bad.append("blast")
	if (B._shock_tex != null) != ResourceLoader.exists("res://fx/boss/shock.png"):
		bad.append("shock")
	var deb := 0
	for i in 4:
		if ResourceLoader.exists("res://fx/boss/debris_%d.png" % i):
			deb += 1
	if (B._debris_tex as Array).size() != deb:
		bad.append("debris")
	_expect(bad.is_empty(), "fx6: each ability / boss blast picture is loaded only when its file is there (%s)" % str(bad))
	print("fx6: pictures in: abilities %s, blast %d, shock %s, debris %d" % [str(ab.keys()), blast, str(B._shock_tex != null), deb])

func _check_fx5_prep() -> void:
	_expect(load("res://tools/cut_fx5.gd") != null, "fx5: the cutter tools/cut_fx5.gd loads")
	var B = load("res://battle.gd")
	B._death_load()
	var has_pop := ResourceLoader.exists("res://fx/death/pop_0.png")
	var bn = B.new()
	bn._death_burst(Vector2(100, 100), 20.0, Color(1.0, 0.8, 0.4), 7)
	if has_pop:
		_expect(bn._pops.size() == 1 and bn.rings.is_empty() and bn.sparks.size() == 7, "fx5: with Luna's pop an enemy's death plays her frames (no ring) and throws its 7 sparks")
	else:
		_expect(bn._pops.is_empty() and bn.rings.size() == 1 and bn.sparks.size() == 7 and not (bn.sparks[0] as Dictionary).has("pic"), "fx5: without Luna's pop an enemy's death is today's ring and 7 dots")
	bn.free()
	var miss := []
	for h in ["orbit", "tundra", "inkwell", "blaze"]:
		for p in ["lance", "ball", "boulder", "hit", "burst", "stream", "stream_end", "bit_0"]:
			if Shots.tex(h, p) != null and not ResourceLoader.exists("res://fx/shots/%s_%s.png" % [h, p]):
				miss.append("%s_%s" % [h, p])
	_expect(miss.is_empty(), "fx5: a shot picture is only used when its file is there (%s)" % str(miss))
	# every shape the four fire, drawn for real (pictures or the code stand-ins), and their streams
	var gs := GDScript.new()
	gs.source_code = "extends Node2D\nvar n := 0\nfunc _draw() -> void:\n\tn = 0\n\tfor h in [\"orbit\", \"tundra\", \"inkwell\", \"blaze\"]:\n\t\tfor sh in [\"pellet\", \"ball\", \"stream\", \"boulder\", \"lance\"]:\n\t\t\tfor big in [1.0, 1.6]:\n\t\t\t\tdraw_set_transform(Vector2(200, 300), -PI / 2.0, Vector2.ONE)\n\t\t\t\tif Shots.draw(self, sh, h, big, 3, 1.25, 0.1):\n\t\t\t\t\tn += 1\n\t\tdraw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)\n\t\tShots.draw_stream(self, PackedVector2Array([Vector2(200, 600), Vector2(200, 500), Vector2(205, 400), Vector2(210, 300)]), h, 1.25, 340.0)\n"
	_expect(gs.reload() == OK, "fx5: the shot drawing test builds")
	var nd: Node2D = Node2D.new()
	nd.set_script(gs)
	root.add_child(nd)
	nd.queue_redraw()
	await process_frame
	await process_frame
	_expect(int(nd.get("n")) == 40, "fx5: every shape of Orbit, Tundra, Inkwell and Blaze draws (%d of 40)" % int(nd.get("n")))
	nd.queue_free()

# GAMEPLAY POLISH (REVIEW-gameplay-polish.md, 2026-12-03): the fight-side fixes of that round stay in
func _check_gameplay_polish() -> void:
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	var hsrc := FileAccess.get_file_as_string("res://hero_fight.gd")
	# 1-2. Night Watch's ring is drawn for a wingmate's Night Watch; the Roar ring's centre is on him
	_expect(bsrc.contains("and not (_ult_live > 0.0 and _ult_kind == \"watch\"):") and not bsrc.contains("_phantoms = 1   # (only so"), "polish: a wingmate's Night Watch draws its ring (no debug workaround)")
	_expect(bsrc.contains("soldier_pos.y - rh * ROAR_MID, rw, rh)"), "polish: Luna's roar ring is centred on Blaze")
	# 3-4. a colourway borrows its skin's pieces before his normal ones; a borrowed normal flame is scaled to the look
	_expect(HeroFight._skin_parent("res://heroes/rook/skins/neon/arcade/fight/") == "res://heroes/rook/skins/neon/fight/" and HeroFight._skin_parent("res://heroes/rook/skins/neon/fight/") == "" and HeroFight._skin_parent("") == "", "polish: a colourway's parent skin folder")
	_expect(hsrc.contains("Vector2(tx.get_width() * 1.5, tx.get_height() * 2.0 * ln) * fk") and hsrc.contains("static func _flame_scale("), "polish: a borrowed flame is drawn at the look's scale")
	var was_h: String = PilotRig.fight_hero
	var was_d: String = PilotRig.fight_look_dir
	PilotRig.fight_hero = "rook"
	PilotRig.fight_look_dir = "res://heroes/rook/skins/neon/arcade/fight/"
	var arcade_gun := HeroFight.piece_path("rook", "top_sidearm")
	var arcade_k := HeroFight._flame_scale("rook", HeroFight.kit_for("rook"))
	PilotRig.fight_look_dir = ""
	var plain_k := HeroFight._flame_scale("rook", HeroFight.kit_for("rook"))
	PilotRig.fight_hero = was_h
	PilotRig.fight_look_dir = was_d
	_expect(arcade_gun == "res://heroes/rook/skins/neon/fight/top_sidearm.png", "polish: Rook Arcade carries the Neon pistol (%s)" % arcade_gun)
	_expect(is_equal_approx(arcade_k, 1.2) and is_equal_approx(plain_k, 1.0), "polish: Rook Arcade's borrowed flame x1.2, plain Rook x1 (%.2f / %.2f)" % [arcade_k, plain_k])
	# 5. the hero's fire pace carries the time past a shot (at most a frame): the same at any frame rate or game speed
	_expect(bsrc.contains("fire_timer = (maxf(fire_timer, -delta) if FIRE_CARRY else 0.0) + interval   #") and bsrc.contains("_ks_pace = interval * idle_fire_ratio") and bsrc.contains("fire_timer = (maxf(fire_timer, -delta) if FIRE_CARRY else 0.0) + _ks_pace") and load("res://battle.gd").FIRE_CARRY and not bsrc.contains("\t\tfire_timer = interval\n"), "polish: the fire timer carries its overshoot (manual and AUTO)")
	for fps in [30.0, 60.0, 120.0]:   # the rule itself: a 0.077 s gun held down for 10 s fires 10 / 0.077 shots whatever the frame rate
		var ft := 0.0
		var shots := 0
		var dt: float = 1.0 / fps
		for f in int(10.0 * fps):
			ft -= dt
			if ft <= 0.0:
				ft = maxf(ft, -dt) + 0.077
				shots += 1
		_expect(absi(shots - 130) <= 1, "polish: a 0.077 s gun fires 130 shots in 10 s at %d fps (%d)" % [int(fps), shots])
	# 6. an enemy shot that leaves by the top or a side is dropped (not only below the screen)
	_expect(bsrc.contains("if b.pos.y < FIELD_H + 20.0 and b.pos.y > -80.0 and b.pos.x > -80.0 and b.pos.x < FIELD_W + 80.0:"), "polish: enemy shots off the top or a side are dropped")
	# 7. a boss never starts her brood in the middle of her own move
	_expect(bsrc.contains("not e.has(\"lock\") and not e.has(\"sig\") and not e.has(\"charge\") and int(e.get(\"atk_left\", 0)) <= 0:"), "polish: a boss lays only between her moves")
	# 8-9. while a planet boss goes down nothing hurts him or the base, her bugs leave nothing behind, no pick opens
	var bn = load("res://battle.gd").new()
	bn._boss_falling = true
	bn.pilot_hp = 50.0
	bn.hull = 40.0
	bn.shield = 0.0
	var hit: bool = bn._hurt_pilot(30.0)
	bn._hurt_base(30.0)
	bn.run_xp = 0.0
	bn.run_level = 1
	bn._gain_xp(5000.0)
	_expect(not hit and is_equal_approx(float(bn.pilot_hp), 50.0) and is_equal_approx(float(bn.hull), 40.0), "polish: nothing hurts him or the base while a planet boss goes down")
	_expect(int(bn.run_level) == 1 and float(bn.run_xp) >= 5000.0, "polish: her gems open no pick while she goes down (the XP is kept)")
	bn.free()
	_expect(bsrc.contains("if not e.get(\"boom_kill\", false):") and bsrc.contains("o[\"boom_kill\"] = true") and bsrc.contains("_boss_falling = false   # she is gone"), "polish: bugs killed by her burst drop no lava, wreck or spores; the flag clears when she is gone")
	# 10. sparks, gem drift and boss pieces slow per second, not per frame
	# 11. the phone's Back does nothing while the planet briefing holds the fight
	var bb = load("res://battle.gd").new()
	var card := Control.new()
	bb._brief_panel = card
	bb.paused = true
	bb._toggle_pause()
	_expect(bool(bb.paused), "polish: Back does not unpause the fight behind the planet briefing")
	card.free()
	# 12. a crate broken with the last bug pays its Bounty and opens no choice over the winning flight
	bb.paused = false
	bb._outro_t = 0.4
	bb.stage = 18
	bb._coins_f = 0.0
	bb._supply_pending = true
	bb._update_supply(0.016)
	_expect(not bool(bb.picking) and not bool(bb._supply_pending) and int(bb.coins_earned) == 60 + 12 * 18, "polish: a supply won with the stage pays its Bounty without a choice (%d coins)" % int(bb.coins_earned))
	_expect(bsrc.contains("_crate_due = -1.0   # (a supply crate still due"), "polish: no supply crate drops over the winning flight")
	# 13. two guns: what shows on a gun after a shot sits on the gun that fired; the Railshot beam keeps to one gun
	var pv := FileAccess.get_file_as_string("res://pilot_rig_view.gd")
	_expect(hsrc.contains("shot = hand if cls == \"twin\" else 0\n\t\thand = (1 - hand)") and pv.contains("HeroFight.muzzle(fstate, pos, fh, fstate.shot)") and bsrc.contains("_muzzle_at(0 if fs > 0.0 else 1) if two_guns else _muzzle_at(-2) - _hk_dir.orthogonal()") and bsrc.contains("var bx: float = _muzzle_at(0).x") and bsrc.contains("Backdrop.dot(self, _muzzle_at(-2), 3.0 + 4.0 * heat"), "polish: flash, flame cones on each gun (one cone per blaster), heat dot on the gun that fired; the beam on the right gun")
	# 14. Twin Trigger and the Lv.35 twin copy the volley's own main shot
	_expect(bsrc.contains("var tw: Dictionary = nb.duplicate(true)") and not bsrc.contains("var tw: Dictionary = bullets[-1]"), "polish: the twin copies the main shot, not a stray bolt appended after it")
	# 15-16. a boss shot aimed at him never costs the base (even once she is dead); it is gone on the dome only once past him
	_expect(bsrc.contains("if not b.get(\"nobase\", false) and not at_him:") and bsrc.contains("and (not at_him or b.pos.y > soldier_pos.y + 16.0):"), "polish: a boss shot at the hero never hurts the base, and reaches a hero sitting low")
	_expect(bsrc.contains("DOME_RY + 22.0, eb.pos) and float(eb.pos.y) > soldier_pos.y + 16.0:") and bsrc.contains("float(w.y) > soldier_pos.y + THORN_WALL_H):"), "polish: boss shots and Thornwing walls fade on the dome only once past him")
	# 17. a frozen picker on the shield does not peck
	var bp = load("res://battle.gd").new()
	var pk := {"pick_at": Vector2(240, 680), "pos": Vector2(240, 680), "pick_t": 0.01, "pick_left": 5.0, "freeze_t": 1.0, "t": 0.0, "ph": 0.0}
	bp.shield = 100.0
	bp.shield_max = 100.0
	var sat: bool = bp._pick_step(pk, Vector2(240, 786), 0.1)
	_expect(sat and is_equal_approx(float(pk.pick_t), 0.01) and is_equal_approx(float(bp.shield), 100.0), "polish: a frozen picker sits still and does not peck")
	bp.free()
	# 18. a Wrecker goes for a pod whose holder died
	_expect(bsrc.contains("if t.drop >= 1.0 and not _pod_held(int(t.mount)):"), "polish: a pod held by a dead Wrecker is free again")
	# 19-21, 23. drawing order: the burning ground under every shot; the shots on their own layer above the bugs and the
	# hero; the spit warning over the bug's body, on the very point the shot leaves from
	var d0 := bsrc.find("func _draw() -> void:")
	_expect(bsrc.find("\t_draw_fire_patches()", d0) < bsrc.find("\t_draw_lanes()", d0) and bsrc.find("\t_draw_lava_pools()", d0) < bsrc.find("\t_draw_lanes()", d0), "polish: the burning ground is drawn under lanes, gems and shots")
	_expect(bsrc.contains("_eb_layer.draw.connect(_draw_eb_layer)") and bsrc.find("_eb_layer.draw.connect") > bsrc.find("add_child(_rig_view)") and bsrc.find("_eb_layer.draw.connect") < bsrc.find("add_child(_fx)") and bsrc.contains("_eb_layer.queue_redraw()"), "polish: the enemy shots have their own layer between the hero and the light layer")
	var es := bsrc.substr(bsrc.find("func _draw_enemy_shots(c: CanvasItem)"), 9000)
	es = es.substr(0, es.find("\nfunc ", 10))
	_expect(not es.contains("self") and es.contains("for eb in enemy_bullets:") and not bsrc.substr(d0, bsrc.find("\nfunc ", d0 + 10) - d0).contains("for eb in enemy_bullets:"), "polish: every enemy shot is drawn on the shot layer, none in the fight's own _draw")
	_expect(bsrc.contains("var mouth := _muzzle_of(e, float(def.size) * 1.35, ang)") and bsrc.find("if warn_k >= 0.0:") > bsrc.find("EnemyRig.tint = Color.WHITE\n\tif warn_k"), "polish: the spit warning is drawn over the body, on the shot's own mouth point")
	# 22. the screen shake keeps its own clock, not slowed by a hitstop
	_expect(bsrc.contains("Vector2(sin(_shake_clock * 93.0), cos(_shake_clock * 71.0)) * sk") and bsrc.find("_shake_clock += delta") < bsrc.find("\t\tdelta *= 0.2\n\tshake = maxf("), "polish: the shake is a shudder in a hitstop, not a slow sway")
	bb.free()
	_expect(bsrc.contains("s.vel *= pow(0.92, delta * 60.0)") and bsrc.contains("g.vel.x *= pow(0.98, delta * 60.0)") and bsrc.contains("sh.vel.x *= pow(0.985, delta * 60.0)") and not bsrc.contains("s.vel *= 0.92\n"), "polish: the fades are per second")

# A DRAWER OPENED BY A PRESS SURVIVES THAT PRESS'S LIFT (drawerfix 2026-12-03, Rudy on his S25: a Base pod's
# "choose a building" drawer went at once on a tap, and on the lift after a hold). On a phone one touch comes as the
# mouse press Godot makes from it, THEN the screen touch itself; a drawer built by the first must not let the second
# (or its lift) reach its dim. Real routing: the events go through the window, in the phone's order.
func _touch_ev(p: Vector2, down: bool, mouse: bool) -> InputEvent:
	if mouse:
		var m := InputEventMouseButton.new()
		m.device = InputEvent.DEVICE_ID_EMULATION
		m.button_index = MOUSE_BUTTON_LEFT
		m.pressed = down
		m.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		m.position = p
		m.global_position = p
		return m
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.pressed = down
	t.position = p
	return t

func _phone_tap(vp: Viewport, p: Vector2, lift: bool = true) -> void:
	vp.push_input(_touch_ev(p, true, true), true)
	vp.push_input(_touch_ev(p, true, false), true)
	if lift:
		vp.push_input(_touch_ev(p, false, true), true)
		vp.push_input(_touch_ev(p, false, false), true)

func _check_sheet_opening_touch(host: Control) -> void:
	var vp := host.get_viewport()
	var opened: Array = [null]
	var opener := Button.new()
	opener.position = Vector2(200, 100)
	opener.size = Vector2(80, 80)
	host.add_child(opener)
	opener.button_down.connect(func():   # opened ON PRESS, as a Base pod and the Loadout long-press do
		SheetDrag.test_finger = 1        # (the finger is down: what Input says on the phone at this moment)
		opened[0] = UIKit.sheet_frame(host)
		SheetDrag.test_finger = -1)
	var at := Vector2(240, 140)
	_phone_tap(vp, at)
	var r: Variant = opened[0]
	_expect(r is Dictionary and not ((r as Dictionary).layer as Control).has_meta("closing"), "a drawer opened by a tap survives that tap's lift (phone order: mouse, then touch)")
	if r is Dictionary:
		var lay: Control = (r as Dictionary).layer
		_expect(not ((r as Dictionary).drag as SheetDrag).born_down, "... and the touch that opened it is over once it lifted")
		_phone_tap(vp, at)   # a NEW tap on the dim (outside the sheet): that one closes it
		_expect(lay.has_meta("closing"), "... while a new tap outside still closes it")
	await process_frame   # (the closed one is gone: the next tap must not land on it)
	# a hold: the drawer shows while the finger is down and stays when it lifts
	opened[0] = null
	Gesture.touch_ended()
	_phone_tap(vp, at, false)
	r = opened[0]
	_expect(r is Dictionary and ((r as Dictionary).drag as SheetDrag).born_down, "a drawer opened under a held finger knows that touch")
	vp.push_input(_touch_ev(at, false, true), true)
	vp.push_input(_touch_ev(at, false, false), true)
	_expect(r is Dictionary and not ((r as Dictionary).layer as Control).has_meta("closing"), "... and stays when the finger lifts")
	if r is Dictionary:
		UIKit.close_sheet((r as Dictionary).layer)
	Gesture.touch_ended()
	opener.queue_free()

func _check_sheet_opening_touch_live() -> void:
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	await process_frame
	await _check_sheet_opening_touch(host)
	await process_frame
	host.queue_free()
	await _check_tour_box()

# THE FIRST-TIME GUIDE'S BOX (drawerfix 2026-12-03, Rudy: "the box sits far away", "OK hard to find", "it stayed over
# the elements panel until I tapped outside"): beside the control, on screen, its gold button, and a tap on the
# ringed control itself moves it on (the control still gets the tap); a sheet opened over the page hides it at once
func _tour_card(host: Control) -> Control:
	var lay := Hints.tour_on(host)
	if lay != null:
		for c in lay.get_children():
			if String(c.name).begins_with("TourCard"):
				return c
	return null

func _check_tour_box() -> void:
	var keep := Progress.read()
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	var tgt := Button.new()
	tgt.position = Vector2(180, 520)
	tgt.size = Vector2(120, 44)
	host.add_child(tgt)
	var taps := [0]
	tgt.pressed.connect(func(): taps[0] = int(taps[0]) + 1)
	var main_btn := UIKit.gold_button("MAIN")   # the page's own main button: with the guide on, still the ONE gold one
	main_btn.position = Vector2(20, 880)
	main_btn.size = Vector2(440, 46)
	host.add_child(main_btn)
	_expect(Hints.tour(host, "hero_element", {"element": tgt}, true), "guide: it starts")
	await process_frame
	await process_frame
	var lay := Hints.tour_on(host)
	var box: Control = null
	if lay != null:
		for c in lay.get_children():
			if String(c.name).begins_with("TourCard"):
				box = c
	_expect(box != null and box.get_meta("next_btn") is Button, "guide: the step's box has its gold button")
	if box != null:
		var br := box.get_global_rect()
		var tr := tgt.get_global_rect()
		var dist := minf(absf(br.position.y - tr.end.y), absf(tr.position.y - br.end.y))
		_expect(not br.intersects(tr) and dist < 40.0, "guide: the box sits right beside the control (%.0f px), never on it" % dist)
		_expect(br.position.y >= 0.0 and br.end.y <= 960.0 and br.position.x >= 0.0 and br.end.x <= 480.0, "guide: the box is on screen (%s)" % str(br))
		_expect(Vector2(box.get_meta("tail", Vector2.ZERO)).y != 0.0, "guide: its tail points at the control")
		var nr := (box.get_meta("next_btn") as Button).get_global_rect()
		_expect((box.get_meta("next_btn") as Button).size.y >= 44.0 and nr.get_center().distance_to(tr.get_center()) < 220.0, "guide: its button is a finger's size and near the pointer (%s vs %s)" % [str(nr), str(tr)])
		var golds := _gold_buttons(host).size()
		_expect(golds == 1, "guide: the page's main button plus the guide's box give ONE gold button, not %d" % golds)
	# a sheet opened over the page: the guide hides in that same frame
	var sh := Control.new()
	sh.name = "KitSheet"
	host.add_child(sh)
	_expect(lay != null and not lay.visible, "guide: a sheet opened over the page hides it at once")
	sh.free()
	await process_frame
	_expect(lay != null and lay.visible, "guide: ... and it comes back when the sheet goes")
	# a tap on the ringed control: the guide moves on (here: its last step, so it ends) and the control gets the tap
	Gesture.touch_ended()
	_phone_tap(host.get_viewport(), tgt.get_global_rect().get_center())
	await process_frame
	await process_frame
	_expect(int(taps[0]) == 1 and Hints.tour_on(host) == null, "guide: a tap on the ringed control closes it, and the control still answers (%d)" % int(taps[0]))
	# a very tall target (a whole list on a sheet, under the sheet's tabs): pointed at by its top band, the box
	# stays inside the target's area and never climbs over the header above it
	var tall := Control.new()
	tall.position = Vector2(16, 300)
	tall.size = Vector2(448, 600)
	host.add_child(tall)
	_expect(Hints.tour(host, "hero_element", {"element": tall}, true), "guide: it starts on a tall target")
	await process_frame
	await process_frame
	var tbox := _tour_card(host)
	if tbox != null:
		_expect(tbox.get_global_rect().position.y >= tall.get_global_rect().position.y, "guide: on a tall target the box stays below its top (%s)" % str(tbox.get_global_rect()))
	if Hints.tour_on(host) != null:
		Hints.tour_on(host).free()
		host.remove_meta("tour")
	# a step's "tip": the forge's "What you need" row is tapped at its LEFT end (its have / need numbers sit at the right)
	var row := Control.new()
	row.position = Vector2(16, 400)
	row.size = Vector2(448, 50)
	host.add_child(row)
	_expect(Hints.tour(host, "forge_merge", {"need": row}, true), "guide: the Forge guide starts")
	await process_frame
	await Hints.dbg_advance(host, 1)
	var lay2 := Hints.tour_on(host)
	var ptr2: Hints.TourPointer = null
	if lay2 != null:
		for c in lay2.get_children():
			if c is Hints.TourPointer:
				ptr2 = c
	_expect(ptr2 != null and ptr2.tap_point(ptr2.aim_rect()).x < row.get_global_rect().position.x + 120.0, "guide: 'What you need' is tapped at the row's left end, the numbers stay readable")
	host.queue_free()
	Progress.write(keep)
	await process_frame

# RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8, build step 5; beacons.gd): the tables, the six rules as the odds
# show them, open 1 / open 10 and its bonus, the luck counter, crystals and their daily limits, the stage-20
# guarantee, the tags, where beacons come from, the pods' beacon roll and the old-save open-10
# THE STELLAR BEACON (beacons.gd, 2026-12-05; REVIEW-stellar-beacon.md): its odds, its own luck counter, the hard rule
# (no hero Stellar-only), Marks, crystals and limits, Belgium, the pull history's door, where it comes from
func _check_stellar() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	Fair.locale_override = "en_US"
	var rng := RandomNumberGenerator.new()
	rng.seed = 4040
	# 1. the odds: every table sums to 100; Stellar has no Common, more Epic+ and a real Legendary chance
	for tb in [["Recruit", Beacons.SINGLE], ["Recruit bonus", Beacons.BONUS], ["Stellar", Beacons.STELLAR], ["Stellar bonus", Beacons.STELLAR_BONUS]]:
		var sum := 0.0
		for row in tb[1]:
			sum += float(row[1])
		_expect(absf(sum - 100.0) < 0.001, "stellar: the %s odds sum to 100 (%.1f)" % [String(tb[0]), sum])
	var ep := func(t: Array, from_r: int) -> float:
		var p := 0.0
		for row in t:
			if int(row[0]) >= from_r:
				p += float(row[1])
		return p
	var no_common := true
	for row in Beacons.STELLAR:
		no_common = no_common and int(row[0]) >= 2
	_expect(no_common and float(ep.call(Beacons.STELLAR, 4)) > float(ep.call(Beacons.SINGLE, 4)) * 2.0 and float(ep.call(Beacons.STELLAR, 5)) >= 3.0 * float(ep.call(Beacons.SINGLE, 5)), "stellar: no Common, Epic+ %d%% (Recruit %d%%), Legendary %d%% (Recruit %d%%)" % [int(ep.call(Beacons.STELLAR, 4)), int(ep.call(Beacons.SINGLE, 4)), int(ep.call(Beacons.STELLAR, 5)), int(ep.call(Beacons.SINGLE, 5))])
	_expect(float(ep.call(Beacons.STELLAR_BONUS, 4)) == 100.0, "stellar: its open-10's bonus is always Epic or better")
	var sv := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	var hsum := 0.0
	for o in Beacons.odds(sv, Beacons.STELLAR):
		for e in o.heroes:
			hsum += float(e[1])
	_expect(absf(hsum - 100.0) < 0.01, "stellar: the per-hero odds shown sum to 100 (%.2f)" % hsum)
	# 2. THE HARD RULE: no hero is ever Stellar-only (three saves: new, mid, everyone owned)
	var all_owned: Array = []
	for id in Heroes.ORDER:
		all_owned.append(String(id))
	var only_ok := true
	var only_txt := ""
	for s in [{"stage_unlocked": 3, "hero": {"selected": "rook", "owned": ["rook"]}}, sv, {"stage_unlocked": 60, "hero": {"selected": "rook", "owned": all_owned}}]:
		var bad: Array = Beacons.stellar_only(s)
		for id in Heroes.ORDER:   # and by the shown odds: a hero Stellar can deal, Recruit deals too
			if Beacons.chance(s, String(id), Beacons.STELLAR) > 0.0 and Beacons.chance(s, String(id), Beacons.SINGLE) <= 0.0:
				bad.append(String(id))
		if not bad.is_empty():
			only_ok = false
			only_txt = str(bad)
	for id in Heroes.ORDER:
		if not Beacons.shop_heroes(sv).has(String(id)):
			only_ok = false
			only_txt += " not in the Marks shop: " + String(id)
	_expect(only_ok, "stellar: no hero is Stellar-only; every hero comes from Recruit Beacons and the Marks shop %s" % only_txt)
	# 3. its OWN luck counter: every LUCK_EVERY_S Stellar opens, the whole result to a wanted Legendary; Recruit's untouched
	var lk := {"stage_unlocked": 30, "materials": {"stellar": 1, "beacon": 1}, "beacon": {"sopens": Beacons.LUCK_EVERY_S - 1, "opens": 7, "wanted": "ember"}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	_expect(Beacons.luck_line(lk, "stellar") == "Legendary in 1: Ember" and Beacons.luck_left(lk) == Beacons.LUCK_EVERY - 7, "stellar: its own luck line (%s), the Recruit one apart (%d)" % [Beacons.luck_line(lk, "stellar"), Beacons.luck_left(lk)])
	var rl := Beacons.open(lk, "stellar", 1, "have", rng)
	_expect(not rl.has("why") and int(Dictionary(rl.dealt).get("ember", 0)) >= Beacons.LUCK_SHARDS and Beacons.luck_left(lk, "stellar") == Beacons.LUCK_EVERY_S and int(Beacons.state(lk).opens) == 7, "stellar: the %dth Stellar open pays %d Legendary shards to the wanted Ember; the Recruit counter does not move" % [Beacons.LUCK_EVERY_S, Beacons.LUCK_SHARDS])
	Beacons.open(lk, "beacon", 1, "have", rng)
	_expect(int(Beacons.state(lk).sopens) == Beacons.LUCK_EVERY_S and int(Beacons.state(lk).opens) == 8, "stellar: a Recruit open does not move the Stellar counter")
	# 4. Marks: one an open, as any beacon; the open-10's bonus is Epic or better
	var mk := {"stage_unlocked": 30, "materials": {"stellar": 11}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Beacons.open(mk, "stellar", 1, "have", rng)
	var r10 := Beacons.open(mk, "stellar", 10, "have", rng)
	_expect(Beacons.marks(mk) == 11 and Beacons.have(mk, "stellar") == 0, "stellar: Marks per open (1 + 10 = %d)" % Beacons.marks(mk))
	_expect(Heroes.rarity(String(r10.get("bonus_hero", "rook"))) >= 4, "stellar: the open-10's bonus result went to an Epic or Legendary hero (%s)" % String(r10.get("bonus_hero", "")))
	# 5. crystals: its own price and daily limits, apart from Recruit's
	var cr := {"stage_unlocked": 30, "crystals": 5000, "beacon": {"day": Progress.today(), "b1": Beacons.DAY_ONE, "s1": Beacons.DAY_S_ONE - 1}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	_expect(Beacons.why_not(cr, "beacon", 1, "crystals") == "Back tomorrow" and Beacons.why_not(cr, "stellar", 1, "crystals") == "", "stellar: the Recruit day limit does not block a Stellar buy")
	var rc := Beacons.open(cr, "stellar", 1, "crystals", rng)
	_expect(not rc.has("why") and int(cr.crystals) == 5000 - Beacons.PRICE_S_ONE and Beacons.why_not(cr, "stellar", 1, "crystals") == "Back tomorrow" and Beacons.buys_left(cr, 10, "stellar") == Beacons.DAY_S_TEN, "stellar: %d crystals, %d a day" % [Beacons.PRICE_S_ONE, Beacons.DAY_S_ONE])
	_expect(Beacons.price(10, "stellar") == Beacons.PRICE_S_TEN and Beacons.price(10, "stellar") < 10 * Beacons.PRICE_S_ONE and Beacons.price(1) == Beacons.PRICE_ONE, "stellar: an open-10 costs less than ten singles; Recruit's price unchanged")
	_expect(Beacons.why_not({"crystals": 100}, "stellar", 1, "crystals") == "Not enough crystals", "stellar: not enough crystals")
	# 6. Belgium: crystals cannot open a Stellar either; an earned one still opens
	Fair.locale_override = "nl_BE"
	var be := {"stage_unlocked": 30, "crystals": 5000, "materials": {"stellar": 1}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	_expect(Beacons.why_not(be, "stellar", 1, "crystals") == Fair.BLOCK_TEXT and Beacons.open(be, "stellar", 10, "crystals", rng).has("why") and int(be.crystals) == 5000, "stellar (Belgium): crystals cannot open one")
	_expect(not Beacons.open(be, "stellar", 1, "have", rng).has("why"), "stellar (Belgium): an earned one still opens")
	var bsrc := false
	for e in Sources._build("stellar"):
		bsrc = bsrc or String(Dictionary(e).get("text", "")).contains("crystals")
	_expect(not bsrc, "stellar (Belgium): 'where to find it' offers no crystal buy")
	Fair.locale_override = "en_US"
	# 7. the pull history records the door
	var hs := {"stage_unlocked": 30, "materials": {"stellar": 1, "beacon": 1, "beacon_e": 1}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Beacons.open(hs, "beacon", 1, "have", rng)
	Beacons.open(hs, "beacon_e", 1, "have", rng)
	Beacons.open(hs, "stellar", 1, "have", rng)
	var hl := Fair.history(hs)
	var e0 := Dictionary(hl[0]) if not hl.is_empty() else {}
	var doors_ok := hl.size() >= 3 and String(e0.get("d", "")) == "stellar" and Fair.source_text(e0).begins_with("Stellar")
	for e in hl.slice(1):
		doors_ok = doors_ok and String(Dictionary(e).get("d", "")) == "recruit" and Fair.source_text(Dictionary(e)).begins_with("Recruit")
	_expect(doors_ok, "stellar: the pull history records which door (%s)" % (Fair.source_text(e0) if not e0.is_empty() else "none"))
	_expect(Fair.source_text({"k": "beacon_e", "how": "have"}).begins_with("Recruit") and Fair.source_text({"k": "beacon_e"}).contains("Epic"), "stellar: an old history entry (no door) reads its door from the beacon (%s)" % Fair.source_text({"k": "beacon_e"}))
	# 8. where it comes from: the Week track's last chest, Expeditions 2, 6 and 10, the Platform for crystals
	var week_n := 0
	for st in Progress.WEEKLY_LADDER:
		week_n += int(Dictionary(st.reward).get("stellar", 0))
	_expect(week_n == 1 and int(Dictionary(Progress.WEEKLY_LADDER[-1].reward).get("stellar", 0)) == 1, "stellar: the Week track's last chest pays one (a few a month)")
	_expect(int(Runs.prize(2).get("stellar", 0)) == 1 and int(Runs.prize(6).get("stellar", 0)) == 1 and int(Runs.prize(10).get("stellar", 0)) == 1 and not Runs.prize(3).has("stellar") and not Runs.PRIZE_LATE.has("stellar"), "stellar: Expedition first clears 2, 6 and 10 pay one")
	var to_st := false
	for ln in Sources.list("stellar"):
		var go: Dictionary = Dictionary(ln).get("go", {})
		to_st = to_st or String(Dictionary(go.get("meta", {})).get("beacon_door", "")) == "stellar"
	_expect(Materials.is_material("stellar") and Materials.name_of("stellar") == "Stellar Beacon" and Materials.icon("stellar") != null and Sources.list("stellar").size() >= 3 and to_st, "stellar: a material with its name, its picture and its sources (the crystal line opens the Stellar door)")
	_expect(ResourceLoader.exists("res://icons/stellar_beacon.png") and Beacons.door_icon("stellar") != Beacons.door_icon("recruit"), "stellar: Luna's Stellar Beacon picture, not the Recruit one")
	# 9. (review 2026-12-05) an old save (no Stellar keys) reads clean: counter 0, no buys today, Recruit's untouched
	var old := {"beacon": {"opens": 30, "marks": 4, "day": Progress.today(), "b1": 2}}
	var ost := Beacons.state(old)
	_expect(int(ost.sopens) == 0 and int(ost.s1) == 0 and int(ost.s10) == 0 and Beacons.luck_left(old, "stellar") == Beacons.LUCK_EVERY_S and Beacons.luck_left(old) == Beacons.LUCK_EVERY - 30 and Beacons.buys_left(old, 1, "stellar") == Beacons.DAY_S_ONE and Beacons.buys_left(old, 1) == Beacons.DAY_ONE - 2, "stellar: an old save reads clean (no Stellar opens, no Stellar buys; Recruit's kept)")
	# 10. (review 2026-12-05) Home's beacon hums for the fuller counter (a Stellar one near its Legendary too); the Store
	# link names both doors' beacons it counts
	var bp := BeaconProp.new()
	bp.set_state({"beacon": {"opens": 0, "sopens": Beacons.LUCK_EVERY_S - 2}})
	var hum_s := bp.hum()
	bp.set_state({"beacon": {"opens": 0, "sopens": 0}})
	_expect(hum_s > 0.9 and bp.hum() < 0.1, "stellar: Home's beacon hums when the Stellar luck counter is nearly full (%.2f)" % hum_s)
	bp.free()
	var stsrc := FileAccess.get_file_as_string("res://store.gd")
	_expect(stsrc.contains("\"Beacons  ·  %d  →\" % held") and not stsrc.contains("\"Recruit Beacons  ·  %d"), "stellar: the Store link says Beacons (its count holds Stellar ones too)")
	DevTools.on = dev0

# ---- DRONE TAB (SETTLED-2026-12-07.md "DRONE TAB", REVIEW-drone.md): one screen; CHASSIS / WEAPON / WINGMAN sockets
# with a drawer that previews a pick live and keeps it on USE; the progression strip; the hero page's LEVEL UP; the
# practice show off under battery saver; old saves still open ----
func _drone_texts(dt: Node) -> Array:
	var out: Array = []
	for l in dt.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	return out

func _check_drone_tab() -> void:
	var keep := Progress.read()
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "crystals": 0, "pilot_xp": Turrets.xp_for_level(20),
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 3}, "tiers": {"rook": 1}},
		"base": {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 1}},
		"drone": {"body": "striker", "pod": "missile", "level": 3, "stars": {"striker": 2}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	gp.call("_refresh_drone")
	await process_frame
	var dt = gp.get("_drone_tab")   # (untyped: smoke.gd is compiled before the autoloads the tab uses)
	_expect(dt != null, "drone tab: built")
	if dt == null:
		gp.queue_free()
		Progress.write(keep)
		return
	# 1. no sub-tabs; three sockets; no Hangar = the dim wingman card; the role over the stage
	var tx := _drone_texts(dt)
	_expect(not tx.has("Bodies") and not tx.has("Weapons") and not tx.has("Support"), "drone tab: the Bodies / Weapons / Support sub-tabs are gone")
	_expect(tx.has("CHASSIS") and tx.has("WEAPON") and tx.has("WINGMAN"), "drone tab: three sockets, CHASSIS / WEAPON / WINGMAN")
	_expect(tx.has("Hangar on your base") and not tx.has("Pick a wingman"), "drone tab: no Hangar, the wingman socket says where one comes from")
	_expect(DroneData.role("striker", "missile") == "Artillery" and DroneData.role("warden", "repair") == "Guardian" and DroneData.role("scout", "magnet") == "Salvager", "drone tab: role names from body + weapon")
	_expect(tx.has("ARTILLERY"), "drone tab: the stage names its role")
	# 2. the strip's Next line and the hero page's LEVEL UP (price inside the gold button)
	var nx := dt.find_child("Next", true, false) as Label
	_expect(nx != null and nx.text.begins_with("Next: Lv.5"), "drone tab: Next names the Lv.5 milestone (%s)" % (nx.text if nx != null else "none"))
	var up := dt.find_child("LevelUp", true, false) as Button
	_expect(up != null and up.get_node_or_null("LevelCost") != null, "drone tab: LEVEL UP is the hero page's button, its price inside")
	# 3. the drawer: a pick previews live, the save keeps its weapon; closing drops the preview
	dt._open_drawer(1)
	_expect(dt.find_child("Drawer", true, false) != null and dt._slot == 1, "drone tab: a socket raises its drawer")
	dt._preview("pod", "beam")
	_expect(dt._shown_pod() == "beam" and String(DroneData.read(Progress.read()).pod) == "missile", "drone tab: a pick previews live, the save keeps its weapon")
	var cmp: Node = dt.find_child("Compare", true, false)
	_expect(cmp != null and cmp.get_child_count() >= 2, "drone tab: the drawer compares the numbers")
	dt._close_drawer(false)
	_expect(dt._shown_pod() == "missile" and dt._slot == -1, "drone tab: closing the drawer drops the preview")
	# 3b. (review) the phone's Back closes the drawer first, not the Heroes page
	dt._open_drawer(1)
	var guard: GDScript = load("res://app_guard.gd")
	_expect(guard.close_top_sheet(gp) and dt._slot == -1 and not is_instance_valid(dt._drawer), "drone tab: the phone's Back closes the drawer first")
	await process_frame
	_expect(gp.find_child("DroneDrawerBack", false, false) == null, "drone tab: no Back marker left once the drawer is down")
	# 4. USE keeps it
	dt._open_drawer(1)
	dt._preview("pod", "beam")
	var use := dt.find_child("Use", true, false) as Button
	_expect(use != null, "drone tab: USE on a pick")
	if use != null:
		use.pressed.emit()
	_expect(String(DroneData.read(Progress.read()).pod) == "beam" and dt._slot == -1, "drone tab: USE keeps the pick in the save and closes the drawer")
	# 5. the body drawer: owned first, the ones for sale after
	var page_sz: Vector2 = dt._page.size
	dt._page.size = Vector2(480, 640)   # (a 480 x 800 phone's page under the top bar: the drawer must fit its cap there)
	dt._open_drawer(0)
	var names: Array = []
	for c in dt.find_children("Part_*", "", true, false):
		names.append(String(c.name))
	_expect(names.has("Part_spark") and names.find("Part_scout") < names.find("Part_spark") and names.find("Part_striker") < names.find("Part_spark"), "drone tab: owned bodies before the ones for sale (%s)" % str(names))
	# (review-kit4) the parts scroll in a list, so the drawer's content fits under its cap and its button stays on screen
	var dmin: float = dt._drawer.get_combined_minimum_size().y
	_expect(dt.find_child("PartList", true, false) is KineticScroll and dmin <= dt._page.size.y * dt.DRAWER_CAP + 1.0,
		"drone tab: the body drawer fits its cap (%.0f of %.0f), the parts scroll" % [dmin, dt._page.size.y * dt.DRAWER_CAP])
	dt._close_drawer(false)
	dt._page.size = page_sz
	# 6. a Hangar and no wingman: "Pick a wingman"
	var d := Progress.read()
	d["base"] = {"slots": ["shield_gen", "hangar", "", ""], "levels": {"shield_gen": 1, "hangar": 1}}
	gp._write_data(d)
	dt.refresh()
	_expect(_drone_texts(dt).has("Pick a wingman"), "drone tab: a Hangar and no wingman, the socket asks for one")
	# 7. one screen: the page is as tall as the view (never shorter than what it holds)
	var pg := dt.find_child("DronePage", true, false) as Control
	_expect(pg != null and pg.custom_minimum_size.y >= 560.0 and pg.custom_minimum_size.y >= dt._col.get_combined_minimum_size().y, "drone tab: the page fills the view")
	# 8. the show fires at the practice targets, and never under battery saver
	dt._dims = dt._drone_dims("striker", dt._geo())
	dt._clock = float(dt.DEMO_EVERY)
	dt._step(0.01)
	_expect(not dt._shots.is_empty() or not dt._fx.is_empty(), "drone tab: the show fires")
	var pm := Perf.mode
	Perf.mode = "saver"
	_expect(not dt._demo_on(), "drone tab: no show under battery saver")
	Perf.mode = pm
	# (review) "Remove animations": no loop runs, so the level-up ring and the snap must not start (they stayed on screen)
	var mo: Node = root.get_node_or_null("Motion")
	if mo != null:
		var red0: bool = bool(mo.get("reduced"))
		mo.set("reduced", true)
		dt._flourish = 0.0
		dt._spark_t = 0.0
		dt._flourish_up(4)
		_expect(is_zero_approx(float(dt._flourish)) and is_zero_approx(float(dt._spark_t)), "drone tab: no level-up ring left standing under Remove animations")
		mo.set("reduced", red0)
	# 9. an old save (a Lv.6 drone with no stars saved): the page opens on ASCEND, the level is kept
	d = Progress.read()
	d["drone"] = {"body": "striker", "pod": "beam", "level": 6}
	gp._write_data(d)
	gp.set("drone", DroneData.read(d))
	dt.refresh(true)
	_expect(dt.find_child("Ascend", true, false) != null and int(DroneData.read(Progress.read()).level) == 6, "drone tab: an old Lv.6 drone opens on ASCEND, its level kept")
	var nx2 := dt.find_child("Next", true, false) as Label
	_expect(nx2 != null and not nx2.text.contains("cap Lv.4"), "drone tab: an old save over its cap is not told 'cap Lv.4' under Lv.6 (%s)" % (nx2.text if nx2 != null else "none"))
	gp.queue_free()
	Progress.write(keep)

# THE PLATFORM'S TWO DOORS (beacon_page.gd, the Stellar Beacon): the switch, the foot of each door, the tags inside the
# Recruit door, the odds sheet's Stellar tab, a Stellar open, Belgium, and Sources' door
func _check_stellar_page() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var keep := Progress.read()
	var hs := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 2000, "hints_on": false, "tips": ["calendar"],
		"energy": Energy.MAX, "energy_t": Time.get_unix_time_from_system(), "materials": {"beacon": 3, "beacon_e": 1, "stellar": 2},
		"beacon": {"opens": 12, "sopens": 5, "marks": 9}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Progress.write(hs)
	var pg: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	pg.size = Vector2(480, 960)
	root.add_child(pg)
	await process_frame
	await process_frame
	var dr := pg.find_child("Door_recruit", true, false) as Button
	var ds := pg.find_child("Door_stellar", true, false) as Button
	_expect(dr != null and ds != null and String(pg.get("_door")) == "recruit" and ds.text == "Stellar  2" and dr.text.begins_with("Recruit") and ds.icon != null, "Platform: two doors, Recruit open first (%s | %s)" % [dr.text if dr != null else "-", ds.text if ds != null else "-"])
	_expect(pg.find_child("Open_beacon_e", true, false) != null and (pg.find_child("LuckLine", true, false) as Label).text == "Legendary in %d" % (Beacons.LUCK_EVERY - 12), "Platform: the Recruit door holds its tagged beacon and its own luck line")
	var dtop := dr.get_global_rect().end.y if dr != null else 9999.0
	_expect(dtop < 140.0 and dr.size.y >= 44.0, "Platform: the doors sit under the title, finger-sized (bottom %d)" % int(dtop))
	if ds != null:
		ds.pressed.emit()
		await process_frame
	var ll := pg.find_child("LuckLine", true, false) as Label
	var o1 := pg.find_child("BeaconOpen1", true, false) as Button
	var o10 := pg.find_child("BeaconOpen10", true, false) as Button
	_expect(String(pg.get("_door")) == "stellar" and ll != null and ll.text == "Legendary in %d" % (Beacons.LUCK_EVERY_S - 5), "Platform (Stellar): its own luck counter (%s)" % (ll.text if ll != null else "none"))
	_expect(pg.find_child("Open_beacon_e", true, false) == null and pg.find_child("GuaranteeLine", true, false) == null, "Platform (Stellar): the Recruit tags and the stage-20 guarantee stay in the Recruit door")
	_expect(o1 != null and o1.text == "OPEN" and o10 != null and o10.text.contains(str(Beacons.PRICE_S_TEN)) and _gold_buttons(pg).size() == 1, "Platform (Stellar): OPEN (2 held), OPEN 10 for %d crystals, one gold button" % Beacons.PRICE_S_TEN)
	_expect((pg.call("idle_col") as Color).is_equal_approx(BeaconPage.STELLAR_RING), "Platform (Stellar): the platform's light turns violet")
	# the odds sheet opens on the Stellar tab; the Recruit tab still has the tag's pick
	pg.call("_odds_sheet")
	await process_frame
	var sh := pg.find_child("BeaconSheet", true, false)
	var tab_s := sh.find_child("OddsTab_stellar", true, false) if sh != null else null
	var rules := ""
	if sh != null:
		for c in sh.find_children("RuleLine*", "Label", true, false):
			rules += (c as Label).text + " | "
	_expect(tab_s != null and sh.find_child("OddsTab_recruit", true, false) != null and sh.find_child("TagOdds_beacon_e", true, false) == null and rules.contains("Every hero also comes from Recruit Beacons") and rules.contains("every %d Stellar opens" % Beacons.LUCK_EVERY_S), "Odds sheet: a Stellar tab with its own rules (%s)" % rules)
	var tr := sh.find_child("OddsTab_recruit", true, false) as Button if sh != null else null
	if tr != null:
		tr.pressed.emit()
		await process_frame
		await process_frame
	_expect(sh != null and sh.find_child("TagOdds_beacon_e", true, false) != null and pg.find_child("BeaconSheet", true, false) == sh, "Odds sheet: the Recruit tab refills in place, with the Epic tag's pick")
	if sh != null:
		sh.queue_free()
	await process_frame
	# a Stellar open: dealt, the Stellar counter, a Mark, the door in the history; the doors wait while the row shows
	pg.call("_open", "stellar", 1, "have")
	for i in 4:
		await process_frame
	var sv := Progress.read()
	var hl := Fair.history(sv)
	_expect(Beacons.have(sv, "stellar") == 1 and int(Beacons.state(sv).sopens) == 6 and int(Beacons.state(sv).opens) == 12 and Beacons.marks(sv) == 10 and not hl.is_empty() and String(Dictionary(hl[0]).get("d", "")) == "stellar", "Platform: a Stellar open counts on its own counter, gives a Mark, and its history says Stellar")
	var doors := pg.find_child("DoorTabs", true, false) as Control
	_expect(doors != null and not doors.visible and (pg.get("_after") as Control).visible, "Platform: the doors wait while the finished row shows")
	pg.call("_done")
	await process_frame
	_expect(doors != null and doors.visible and String(pg.get("_door")) == "stellar", "Platform: Done brings the doors back, the Stellar door still open")
	pg.queue_free()
	await process_frame
	# Belgium: the Stellar door with none held offers no crystal open
	var hb := hs.duplicate(true)
	hb["materials"] = {}
	hb.erase("rev")   # (a fresh test save, not an old copy written over a newer one)
	Progress.write(hb)
	Fair.locale_override = "nl_BE"
	root.set_meta("beacon_door", "stellar")   # (Sources' "Stellar: 120 crystals" line opens this door)
	var p2: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	p2.size = Vector2(480, 960)
	root.add_child(p2)
	await process_frame
	_expect(String(p2.get("_door")) == "stellar" and p2.find_child("BeaconOpen1", true, false) == null and p2.find_child("BeaconOpen10", true, false) == null and p2.find_child("RegionLine", true, false) != null, "Platform (Belgium, Stellar door): no crystal open, one short line says why")
	p2.queue_free()
	Fair.locale_override = "en_US"
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)

# THE BEACON BUNDLE AND THE FAIR-PLAY PACK (2026-12-05; REVIEW-fairplay-beacons.md)
func _check_fairplay() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 505
	# 1. MARKS: one a beacon opened (an open-10 ten, a tagged beacon one), never reset
	var m := {"stage_unlocked": 30, "materials": {"beacon": 11, "beacon_e": 1}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Beacons.open(m, "beacon", 1, "have", rng)
	_expect(Beacons.marks(m) == 1, "marks: one open, one Mark")
	Beacons.open(m, "beacon", 10, "have", rng)
	_expect(Beacons.marks(m) == 11, "marks: an open-10 gives ten (the bonus result is not an open)")
	Beacons.open(m, "beacon_e", 1, "have", rng)
	_expect(Beacons.marks(m) == 12, "marks: a tagged beacon counts too")
	var mday: Dictionary = Beacons.state(m)
	mday["day"] = int(mday.day) - 3   # (a new day resets the buy limits, never the Marks)
	m["beacon"] = mday
	_expect(Beacons.marks(m) == 12 and int(Beacons.state(m).opens) == 12, "marks: a new day keeps every Mark")
	var c := {"stage_unlocked": 30, "crystals": 1000, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Beacons.open(c, "beacon", 1, "crystals", rng)
	_expect(Beacons.marks(c) == 1, "marks: a beacon bought with crystals gives its Mark too")
	# 2. THE PRICES, by rarity: a Legendary from nothing about 200 Marks, a Common a small part of that
	var ok_up := true
	for i in range(1, Beacons.MARK_PRICE.size()):
		ok_up = ok_up and int(Beacons.MARK_PRICE[i]) >= int(Beacons.MARK_PRICE[i - 1])
	_expect(ok_up and Beacons.MARK_PRICE.size() == Heroes.RARITIES.size(), "marks: the price per %d shards rises with rarity (%s)" % [Beacons.MARK_LOT, str(Beacons.MARK_PRICE)])
	_expect(Beacons.unlock_price("ember") >= 180 and Beacons.unlock_price("ember") <= 220, "marks: a Legendary from no shards costs about 200 Marks (%d)" % Beacons.unlock_price("ember"))
	_expect(Beacons.unlock_price("rook") * 5 <= Beacons.unlock_price("ember"), "marks: a Common costs a small part of a Legendary (%d of %d)" % [Beacons.unlock_price("rook"), Beacons.unlock_price("ember")])
	for id in Heroes.ORDER:
		_expect(Beacons.lot_price(String(id)) == int(Beacons.MARK_PRICE[Heroes.rarity(String(id)) - 1]), "marks: %s is priced by his rarity" % String(id))
	# 3. BUYING: shards of a hero you do not own; the rest of him in one go; short; the gift hero; Star Dust
	var b := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}, "beacon": {"marks": 200, "dust": 9}}
	var r1 := Beacons.buy_shards(b, "frost", 1, "marks")
	_expect(not r1.has("why") and Heroes.shards(Heroes.read(b), "frost") == 5 and Beacons.marks(b) == 200 - Beacons.lot_price("frost"), "marks: 5 Frost shards for %d Marks" % Beacons.lot_price("frost"))
	var lots := Beacons.lots_to_unlock(b, "frost")
	var r2 := Beacons.buy_shards(b, "frost", lots, "marks")
	_expect(lots == 14 and bool(r2.get("joined", false)) and Heroes.read(b).owned.has("frost") and Beacons.lots_to_unlock(b, "frost") == 0, "marks: buying the rest of Frost (14 lots) makes him join")
	_expect(Beacons.why_not_buy(b, "ember", 40, "marks") == "Not enough Marks", "marks: not enough Marks, nothing bought")
	var rd := Beacons.buy_shards(b, "tundra", 3, "dust")
	_expect(not rd.has("why") and Beacons.dust(b) == 0 and Heroes.shards(Heroes.read(b), "tundra") == 15, "star dust: it buys any hero's shards at the same price (3 lots of Tundra for 9)")
	var g := {"stage_unlocked": 3, "hero": {"selected": "rook", "owned": ["rook"]}, "beacon": {"marks": 50}}
	_expect(Beacons.why_not_buy(g, "sparks", 1, "marks") == "Beat the first boss" and not Beacons.shop_heroes(g).has("sparks") and Beacons.shop_heroes(g).has("ember") and String(Beacons.shop_heroes(g)[0]) == "ember", "marks: the gift hero is not in the shop before the first boss; Legendary first")
	# 4. THE TOP STAR: a hero at red 5 with every ability upgrade has no room; with upgrades to buy, only that many
	var top := Gates.MAX_STAR - Heroes.arrive_star("rook") + 1
	var full := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 100}, "tiers": {"rook": top}, "shards": {"rook": 0}, "ability": {"rook": 3}}, "beacon": {"marks": 50}}
	_expect(Heroes.tier(Heroes.read(full), "rook") == Gates.MAX_STAR and Beacons.shop_room(full, "rook") == 0 and Beacons.why_not_buy(full, "rook", 1, "marks") == "Max stars", "marks: a hero at red 5 with every upgrade cannot be bought for")
	var room := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 100}, "tiers": {"rook": top}, "shards": {"rook": 0}, "ability": {"rook": 2}}, "beacon": {"marks": 50}}
	_expect(Beacons.shop_room(room, "rook") == 45 and Beacons.why_not_buy(room, "rook", 9, "marks") == "" and Beacons.why_not_buy(room, "rook", 10, "marks") == "Max stars", "marks: at red 5 only what his last upgrade wants (45 shards, 9 lots)")
	# 5. SPARE SHARDS -> STAR DUST, 3 to 1, by themselves when the save is written
	var sp := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 100}, "tiers": {"rook": top}, "shards": {"rook": 80}, "ability": {"rook": 3}}}
	Progress.write(sp)
	var sp2 := Progress.read()
	_expect(Beacons.dust(sp) == 26 and Heroes.shards(Heroes.read(sp), "rook") == 2 and Beacons.dust(sp2) == 26 and Heroes.shards(Heroes.read(sp2), "rook") == 2, "star dust: 80 spare shards at red 5 become 26 Star Dust when saved, 2 stay (got %d)" % Beacons.dust(sp2))
	Progress.write(sp2)
	_expect(Beacons.dust(Progress.read()) == 26, "star dust: a second save pays nothing more")
	var below := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 90}, "tiers": {"rook": top - 1}, "shards": {"rook": 500}}}
	_expect(Beacons.settle_spare(below) == 0 and Heroes.shards(Heroes.read(below), "rook") == 500, "star dust: below the top star every shard stays his")
	# the one-time step for old saves (save version 8)
	var old := {"version": 7, "stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 100}, "tiers": {"rook": top}, "shards": {"rook": 31}, "ability": {"rook": 3}}}
	SaveIO._migrate(old)
	_expect(int(old.version) == SaveIO.VERSION and Beacons.dust(old) == 10 and Heroes.shards(Heroes.read(old), "rook") == 1, "star dust: an old save past red 5 gets its spare shards turned once (31: 10 dust, 1 stays)")
	SaveIO._migrate(old)
	_expect(Beacons.dust(old) == 10 and Beacons.settle_spare(old) == 0, "star dust: no double pay")
	# 6. THE LUCK COUNTER pays the wanted Legendary, whole
	var lk := {"stage_unlocked": 30, "materials": {"beacon": 1}, "beacon": {"opens": Beacons.LUCK_EVERY - 1, "wanted": "ember"}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	_expect(Beacons.luck_hero(lk) == "ember" and Beacons.luck_line(lk) == "Legendary in 1: Ember", "luck: the wanted Legendary is named on the luck line (%s)" % Beacons.luck_line(lk))
	var rl := Beacons.open(lk, "beacon", 1, "have", rng)
	var lucky := false
	for e in Fair.history(lk):
		if String(Dictionary(e).x) == "luck":
			lucky = String(Dictionary(e).h) == "ember" and int(Dictionary(e).n) == Beacons.LUCK_SHARDS
	_expect(lucky and int(Dictionary(rl.dealt).get("ember", 0)) >= Beacons.LUCK_SHARDS, "luck: the 100th open's 25 Legendary shards all go to the wanted Ember")
	var lr := {"stage_unlocked": 30, "beacon": {"opens": 3, "wanted": "frost"}}
	_expect(Beacons.luck_hero(lr) == "" and Beacons.luck_line(lr) == "Legendary in 97", "luck: a wanted Rare leaves the luck line as it was")
	var lsrc := FileAccess.get_file_as_string("res://beacons.gd")
	_expect(lsrc.contains("results.append([lh if lh != \"\" else _pick(save, r, 5), LUCK_SHARDS, true, \"luck\"])"), "luck: the luck result goes to luck_hero first, else a Legendary pick")
	# 7. THE PULL HISTORY: every result, newest first, kept to 100
	var hs := {"stage_unlocked": 30, "materials": {"beacon": 120}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Beacons.open(hs, "beacon", 10, "have", rng)
	var h1 := Fair.history(hs)
	_expect(h1.size() >= 11 and String(Dictionary(h1[h1.size() - 1]).x) == "" and Dictionary(h1[0]).has("t") and Dictionary(h1[0]).has("h") and Dictionary(h1[0]).has("r") and Dictionary(h1[0]).has("n") and Dictionary(h1[0]).has("k"), "history: an open-10 logs every result with when, beacon, rarity, hero and shards (%d)" % h1.size())
	var bonus_first := String(Dictionary(h1[0]).x) in ["bonus", "guar", "luck"]
	_expect(bonus_first, "history: newest first (the open-10's bonus is the last result dealt)")
	for i in 11:
		Beacons.open(hs, "beacon", 10, "have", rng)
	_expect(Fair.history(hs).size() == Fair.HISTORY_MAX and Array(hs[Fair.LOG_KEY]).size() == Fair.HISTORY_MAX, "history: kept to the last %d results" % Fair.HISTORY_MAX)
	# 8. THE REAL-MONEY PRICE: from the best-value pack; shown only while crystals are sold
	Fair.preview = false
	_expect(BuildInfo.REAL_PURCHASES or Fair.money_text(450) == "", "money: no real-money line while nothing is sold")
	Fair.preview = true
	_expect(absf(Fair.rate() - 10000.0 / 99.99) < 0.01, "money: the rate is the best-value pack's (%.2f crystals a dollar)" % Fair.rate())
	_expect(Fair.money_text(450) == "≈ $4.50" and Fair.money_text(50) == "≈ $0.50" and Fair.suffix(300) == "  ≈ $3.00", "money: 450 crystals read ≈ $4.50 (%s)" % Fair.money_text(450))
	Fair.preview = false
	# 9. THE BELGIUM RULE: no crystals on a random result; earned beacons still open
	_expect(not Fair.paid_random_blocked({}), "belgium: not blocked elsewhere")
	_expect(Fair.paid_random_blocked({"region": "BE"}), "belgium: the save's region BE blocks")
	Fair.locale_override = "nl_BE"
	var be := {"stage_unlocked": 30, "crystals": 5000, "materials": {"beacon": 1}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	_expect(Fair.paid_random_blocked(be) and Beacons.why_not(be, "beacon", 1, "crystals") == Fair.BLOCK_TEXT and Beacons.open(be, "beacon", 10, "crystals", rng).has("why") and int(be.crystals) == 5000, "belgium: crystals cannot open a beacon")
	_expect(not Beacons.open(be, "beacon", 1, "have", rng).has("why"), "belgium: an earned beacon still opens")
	var STORE = load("res://store.gd")
	var pod: Dictionary = STORE.chest_open_in(be, "l", "crystals", rng)
	_expect(String(pod.get("why", "")) == Fair.BLOCK_TEXT and int(be.crystals) == 5000, "belgium: crystals cannot open a pod")
	var spn := {"stage_unlocked": 30, "crystals": 5000, "spin": {"day": Spin.day(), "used": 1}}
	_expect(Spin.cost(spn) > 0 and Spin.why_not(spn) == Fair.BLOCK_TEXT, "belgium: a bought spin is not offered (%s)" % Spin.why_not(spn))
	Fair.locale_override = "fr_BE"
	_expect(Fair.paid_random_blocked({}), "belgium: French-speaking Belgium too")
	Fair.locale_override = "en_US"
	# 10. LEGAL: the store label lines are written down
	_expect(Legal.STORE_LABELS.size() >= 2 and String(Legal.STORE_LABELS[0]).contains("random items"), "legal: the store's in-app purchase label names random items")
	DevTools.on = dev0

func _check_fairplay_page() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var hs := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 2000, "hints_on": false, "tips": ["calendar"],
		"energy": Energy.MAX, "energy_t": Time.get_unix_time_from_system(), "materials": {"beacon": 3},
		"beacon": {"opens": 95, "wanted": "ember", "marks": 60, "dust": 4}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	Progress.write(hs)
	var pg: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	pg.size = Vector2(480, 960)
	root.add_child(pg)
	await process_frame
	await process_frame
	var ll := pg.find_child("LuckLine", true, false) as Label
	_expect(ll != null and ll.text == "Legendary in 5: Ember", "Platform: the luck line names the wanted Legendary (%s)" % (ll.text if ll != null else "none"))
	var mb := pg.find_child("MarksButton", true, false) as Button
	_expect(mb != null and mb.text.begins_with("60") and mb.is_visible_in_tree(), "Platform: the Marks button shows the Marks held")
	# the shop: a row a hero, the gift hero there once the first boss fell, +5 for Marks
	pg.call("_marks_sheet")
	await process_frame
	var ms := pg.find_child("MarksSheet", true, false)
	_expect(ms != null and ms.find_child("Shop_ember", true, false) != null and ms.find_child("Shop_sparks", true, false) != null and ms.find_child("Cur_dust", true, false) != null, "Marks shop: every hero has a row; Marks and Star Dust as tabs")
	var buy := ms.find_child("Buy_mirage", true, false) as Button if ms != null else null
	var had_buy := buy != null
	if buy != null:
		buy.pressed.emit()
		await process_frame
		await process_frame
	var sv := Progress.read()
	_expect(had_buy and Beacons.marks(sv) == 60 - Beacons.lot_price("mirage") and Heroes.shards(Heroes.read(sv), "mirage") == Beacons.MARK_LOT, "Marks shop: +5 Mirage shards for %d Marks (btn %s, marks %d, shards %d)" % [Beacons.lot_price("mirage"), str(had_buy), Beacons.marks(sv), Heroes.shards(Heroes.read(sv), "mirage")])
	if ms != null and is_instance_valid(ms):
		ms.queue_free()
	await process_frame
	# the odds sheet: three short rule lines and History
	pg.call("_open", "beacon", 1, "have")
	for i in 4:
		await process_frame
	pg.call("_odds_sheet")
	await process_frame
	var os := pg.find_child("BeaconSheet", true, false)
	var rules: Array = os.find_children("RuleLine*", "Label", true, false) if os != null else []
	_expect(rules.size() == 3 and String((rules[2] as Label).text).contains("Marks") and String((rules[0] as Label).text).contains("for Ember"), "Odds sheet: three short lines (luck, wanted hero, Marks) (%d: %s)" % [rules.size(), (rules[0] as Label).text if rules.size() > 0 else ""])
	var hb := os.find_child("HistoryButton", true, false) as Button if os != null else null
	if hb != null:
		hb.pressed.emit()
		await process_frame
	var hsh := pg.find_child("HistorySheet", true, false)
	_expect(hsh != null and hsh.find_child("HistoryList", true, false) != null and hsh.find_child("HistoryList", true, false).get_child_count() >= 1, "Odds sheet: History lists the last results")
	for nm in ["HistorySheet", "BeaconSheet"]:
		var x := pg.find_child(nm, true, false)
		if x != null:
			x.queue_free()
	await process_frame
	pg.queue_free()
	await process_frame
	# the money line and the Belgium foot (no beacons held: the crystal prices show)
	var hs0 := hs.duplicate(true)
	hs0["materials"] = {}
	hs0.erase("rev")   # (a fresh test save, not an old copy written over a newer one)
	Progress.write(hs0)
	Fair.preview = true
	var p2: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	p2.size = Vector2(480, 960)
	root.add_child(p2)
	await process_frame
	var mr := p2.find_child("MoneyRow", true, false)
	_expect(mr != null and (mr.get_child(0) as Label).text == "≈ $0.50" and (mr.get_child(1) as Label).text == "≈ $4.50", "Platform: the crystal prices carry their real-money price")
	# (review, screens: "OPEN ANOTHER · 50" after a crystal open is a crystal price too: its real-money price under it)
	p2.set("_last", {"kind": "beacon", "n": 1, "how": "crystals"})
	p2.call("_show_after")
	var agc := p2.find_child("AgainCol", true, false)
	var agh := agc.find_child("MoneyHint", true, false) as Label if agc != null else null
	_expect(agh != null and agh.text == "≈ $0.50" and agc.find_child("BeaconAgain", true, false) != null, "Platform: OPEN ANOTHER for crystals carries its real-money price")
	p2.queue_free()
	# (review, screens: every other crystal price on sale carries it too: the daily deals, the pod's "open another",
	# the premium track's second button, the drone and parts questions, the Home pods sheet)
	var src_of := func(path: String) -> String:
		var f := FileAccess.open(path, FileAccess.READ)
		return f.get_as_text() if f != null else ""
	var stx: String = src_of.call("res://store.gd")
	_expect(stx.count("_price_pill(int(dl.cost), can)") == 1, "money: the daily deals (one list since the 7 Dec store) price crystals with _price_pill (the ≈ line)")
	_expect(stx.contains("% price) + Fair.suffix(price), \"icon\""), "money: a pod's OPEN ANOTHER for crystals carries the ≈ line")
	_expect(String(src_of.call("res://season_page.gd")).count("Fair.suffix(Season.PREMIUM_COST)") >= 3, "money: every premium-track button carries the ≈ line")
	_expect(String(src_of.call("res://drone_tab.gd")).contains("Use %d crystals%s instead?") and String(src_of.call("res://gear.gd")).contains("Use %d crystals%s for the missing parts?") and String(src_of.call("res://hub.gd")).contains("Fair.suffix(int(c.crystals))"), "money: the drone and parts questions and the Home pods sheet carry the ≈ line")
	Fair.preview = false
	Fair.locale_override = "nl_BE"
	var p3: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	p3.size = Vector2(480, 960)
	root.add_child(p3)
	await process_frame
	_expect(p3.find_child("BeaconOpen1", true, false) == null and p3.find_child("BeaconOpen10", true, false) == null and p3.find_child("RegionLine", true, false) != null, "Platform (Belgium): no crystal open, one short line says why")
	# (review, screens: after an open, no "OPEN ANOTHER · 50" for crystals there either; "where to find it" sends nobody to buy one)
	p3.set("_last", {"kind": "beacon", "n": 1, "how": "crystals"})
	p3.call("_show_after")
	_expect(p3.find_child("BeaconAgain", true, false) == null, "Platform (Belgium): no OPEN ANOTHER for crystals")
	var be_src := false
	for e in Sources._build("beacon"):
		if String(Dictionary(e).get("text", "")).contains("crystals"):
			be_src = true
			print("  beacon source with crystals: ", Dictionary(e).text)
	_expect(not be_src, "Sources (Belgium): no 'Recruit: 50 crystals' line for beacons")
	p3.queue_free()
	Fair.locale_override = "en_US"
	await process_frame
	DevTools.on = dev0
	await _check_fairplay_rules_review()

# REVIEW (rules and economy, 2026-12-05): the shop's cap below red 5, Marks on the stage-20 guarantee and on a refused
# open, and the Heroes page never paying the same spare shards twice
func _check_fairplay_rules_review() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 2012
	var top := Gates.MAX_STAR - Heroes.arrive_star("rook") + 1
	var red5_need := int(Gates.need("hero", Gates.MAX_STAR, "ion").shards)
	var keep_all := 0
	for c in Heroes.ABILITY_UP_COST:
		keep_all += int(c)
	# 1. THE SHOP'S CAP: a red-4 hero already holding every shard to the top and his upgrades has no room left
	var r4 := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 90}, "tiers": {"rook": top - 1}, "shards": {"rook": red5_need + keep_all}}, "beacon": {"marks": 50}}
	_expect(Beacons.shop_room(r4, "rook") == 0 and Beacons.why_not_buy(r4, "rook", 1, "marks") == Beacons.FULL_TEXT and Beacons.buy_shards(r4, "rook", 1, "marks").has("why") and Beacons.marks(r4) == 50, "marks review: a red-4 hero holding every shard to the top cannot be bought for (%d room)" % Beacons.shop_room(r4, "rook"))
	r4.hero.shards.rook = red5_need + keep_all - 2
	_expect(Beacons.shop_room(r4, "rook") == 2 and Beacons.why_not_buy(r4, "rook", 1, "marks") == "" and Beacons.why_not_buy(r4, "rook", 2, "marks") == Beacons.FULL_TEXT, "marks review: 2 shards short of the top: one lot, not two")
	r4.hero.shards.rook = 0
	_expect(Beacons.shop_room(r4, "rook") == red5_need + keep_all, "marks review: a red-4 hero with no shards has room for red 5 and his upgrades (%d)" % Beacons.shop_room(r4, "rook"))
	var nf := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}, "beacon": {"marks": 500}}
	_expect(Beacons.shop_room(nf, "ember") > Heroes.unlock_shards("ember") and Beacons.why_not_buy(nf, "ember", Beacons.lots_to_unlock(nf, "ember"), "marks") == "", "marks review: a hero you do not own can be bought for up to his unlock and beyond")
	# 2. MARKS: the stage-20 guarantee open-10 gives ten, no more; a refused open gives none
	var gu := {"stage_unlocked": 30, "materials": {"beacon": 10}, "beacon": {"guar": 1}, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	var gr := Beacons.open(gu, "beacon", 10, "have", rng)
	_expect(String(gr.get("guaranteed", "")) != "" and Beacons.marks(gu) == 10, "marks review: the guaranteed open-10 gives 10 Marks (%d)" % Beacons.marks(gu))
	_expect(Beacons.open(gu, "beacon", 1, "have", rng).has("why") and Beacons.marks(gu) == 10, "marks review: an open refused (no beacon) gives no Mark")
	# 3. THE HEROES PAGE: Evolve to red 5 turns his spare shards into Star Dust on the write; the page's next write of
	# its hero block (here the Wingmate square) must not put them back to be paid again
	DevTools.on = true   # (Evolve free of coins and parts: only the shards move; the save carries the switch, as the page reads it)
	var cls := Arsenal.first("rook")
	var s := {"dev_mode": true, "hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 100, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": Gates.level_cap("hero", Gates.MAX_STAR - 1)}, "tiers": {"rook": top - 1}, "shards": {"rook": 500}, "ability": {"rook": 0}},
		"arsenal": {"rook": {"owned": [cls], "equipped": cls, "levels": {cls: 9}}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	gp._view_id = "rook"
	gp._on_evolve()
	var after_evo := Progress.read()
	var dust1 := Beacons.dust(after_evo)
	var left := 500 - red5_need
	var want_dust := (left - keep_all) / Beacons.DUST_PER
	_expect(Heroes.tier(Heroes.read(after_evo), "rook") == Gates.MAX_STAR and dust1 == want_dust and Heroes.shards(Heroes.read(after_evo), "rook") == left - want_dust * Beacons.DUST_PER, "star dust review: Evolve to red 5 turns the spare shards into %d Star Dust (%d)" % [want_dust, dust1])
	_expect(Heroes.shards(gp.hero, "rook") == Heroes.shards(Heroes.read(after_evo), "rook"), "star dust review: the Heroes page holds the shards as saved (%d)" % Heroes.shards(gp.hero, "rook"))
	gp._on_wing()
	_expect(Beacons.dust(Progress.read()) == dust1 and Heroes.shards(Heroes.read(Progress.read()), "rook") == left - want_dust * Beacons.DUST_PER, "star dust review: the page's next write pays nothing twice (%d dust)" % Beacons.dust(Progress.read()))
	gp.queue_free()
	await process_frame
	var off := Progress.read()
	off["dev_mode"] = false   # (the switch rides on the save: off again for the checks after this one)
	Progress.write(off)
	DevTools.on = dev0

func _check_beacons() -> void:
	var sum1 := 0
	for row in Beacons.SINGLE:
		sum1 += int(row[1])
	var sumb := 0
	var bonus_rare := true
	for row in Beacons.BONUS:
		sumb += int(row[1])
		bonus_rare = bonus_rare and int(row[0]) >= 3
	_expect(sum1 == 100 and sumb == 100 and bonus_rare, "beacons: one open 42/30/22/5/1, the open-10 bonus Rare or better, each adds up to 100")
	# Rudy 2026-12-04: Legendary and Epic rarer (one open was 8% Epic / 2% Legendary; the bonus 34% / 6%)
	_expect(int(Beacons.SINGLE[4][1]) == 1 and int(Beacons.SINGLE[3][1]) == 5 and int(Beacons.BONUS[2][1]) == 3 and int(Beacons.BONUS[1][1]) == 23, "beacons: Legendary 1% an open (3% the bonus), Epic 5% (23% the bonus)")
	for k in Beacons.KINDS:
		_expect(Materials.ORDER.has(k) and Materials.icon(String(k)) != null and Rewards.KIND_RARITY.has(k) and not Sources.list(String(k)).is_empty(), "beacons: %s is a material with a picture, a reward rarity and a source" % String(k))
	# the odds as shown (rule 6), per hero, add up to 100
	var s := {"stage_unlocked": 15, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}   # (before the weekly event opens: no featured hero)
	for tb in [Beacons.SINGLE, Beacons.BONUS]:
		var tot := 0.0
		for o in Beacons.odds(s, tb):
			for e in o.heroes:
				tot += float(e[1])
		_expect(absf(tot - 100.0) < 0.01, "beacons: the odds per hero add up to 100 (%.2f)" % tot)
	# (2026-12-05: Cinder and Tusk are Commons too: a save without them gets its Common results on them first, rule 1)
	var commons := Beacons.of_rarity(1)
	var rares := Beacons.of_rarity(3)   # (2026-12-05: Arc joins the four Rares)
	var sc := {"stage_unlocked": 15, "hero": {"selected": "rook", "owned": ["rook", "sparks"] + commons}}
	_expect(is_equal_approx(Beacons.chance(sc, "rook"), float(Beacons.SINGLE[0][1]) / commons.size()) and is_equal_approx(Beacons.chance(sc, "tundra"), 10.0) and is_equal_approx(Beacons.chance(sc, "frost"), float(Beacons.SINGLE[2][1]) / rares.size()), "beacons: Commons all owned go to their stars (Rook %.1f%%), Uncommons to the three you lack (10%%), Rares shared (%.1f%% each of %d)" % [float(Beacons.SINGLE[0][1]) / commons.size(), float(Beacons.SINGLE[2][1]) / rares.size(), rares.size()])
	for id in commons:
		if id != "rook" and id != "sparks":
			_expect(is_equal_approx(Beacons.chance(s, String(id)), float(Beacons.SINGLE[0][1]) / (commons.size() - 2)), "beacons: a Common you lack (%s) takes the Common results first" % id)
	# rule 1: the ones you lack first
	var s1 := {"stage_unlocked": 15, "hero": {"selected": "rook", "owned": ["rook", "sparks", "gizmo"]}}
	_expect(is_equal_approx(Beacons.chance(s1, "gizmo"), 0.0) and is_equal_approx(Beacons.chance(s1, "tundra"), 15.0), "beacons: an Uncommon you own gets no Uncommon result while others are missing")
	# rules 2-3: the wanted hero
	_expect(not Beacons.set_wanted(s, "rook") and Beacons.wanted(s) == "", "beacons: a Common hero cannot be wanted")
	_expect(Beacons.set_wanted(s, "frost") and Beacons.wanted(s) == "frost", "beacons: Frost (Rare) is the wanted hero")
	var r_n := float(rares.size())
	var r_pct := float(Beacons.SINGLE[2][1])
	_expect(is_equal_approx(Beacons.chance(s, "frost"), r_pct * (Beacons.WANTED_SHARE + (1.0 - Beacons.WANTED_SHARE) / r_n)) and is_equal_approx(Beacons.chance(s, "orbit"), r_pct * (1.0 - Beacons.WANTED_SHARE) / r_n), "beacons: the wanted Rare gets half of the Rare results plus his share of the rest (%.2f%% an open with %d Rares), the other Rares %.2f%%" % [Beacons.chance(s, "frost"), rares.size(), Beacons.chance(s, "orbit")])
	var bon := 0.0
	for o in Beacons.odds(s, Beacons.BONUS):
		for e in o.heroes:
			if String(e[0]) == "frost":
				bon += float(e[1])
	_expect(is_equal_approx(bon, float(Beacons.BONUS[0][1]) * (Beacons.WANTED_SHARE + (1.0 - Beacons.WANTED_SHARE) / r_n)), "beacons: the wanted hero counts for the bonus result too (%.2f%%)" % bon)
	# the gift hero is never dealt shards before the first boss
	var g := {"stage_unlocked": 5}
	var g_ids: Array = Beacons.pool(g, 1).map(func(e: Array) -> String: return String(e[0]))
	_expect(not g_ids.is_empty() and not g_ids.has("sparks") and (Beacons.of_rarity(1).size() > 2 or g_ids == [Heroes.DEFAULT]), "beacons: before the first boss a Common result never goes to Sparks (%s)" % ", ".join(g_ids))
	# rule 4: the featured hero is a real hero; the event track's top tier every 4th week
	_expect(Heroes.ROSTER.has(Events.featured()), "beacons: the event has a featured hero")
	var fs := {"stage_unlocked": Events.EVENT_FROM + 1, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}}
	var fe := Beacons.featured(fs)
	var fr := Heroes.rarity(fe)
	var fcount := Beacons.of_rarity(fr).size()
	_expect(fe != "" and is_equal_approx(Beacons.chance(fs, fe), float(Beacons.SINGLE[fr - 1][1]) * 2.0 / float(fcount + 1)), "beacons: while the event runs, the featured hero's share is doubled (%s)" % fe)
	_expect(Events.track_reward(Events.TRACK.size() - 1, 8).has("beacon_l") and Events.track_reward(Events.TRACK.size() - 1, 9).has("beacon_e") and not Events.track_reward(Events.TRACK.size() - 1, 9).has("beacon_l"), "beacons: the event's top tier is Epic-tagged, Legendary-tagged every 4th week")
	# open 1 and open 10 from beacons held
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var o1 := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}, "materials": {"beacon": 11}}
	var r1 := Beacons.open(o1, "beacon", 1, "have", rng)
	_expect(not r1.has("why") and Beacons.have(o1) == 10 and Array(r1.items).size() == 1 and int(Beacons.state(o1).opens) == 1, "beacons: open one: one beacon used, one result")
	var before := 0
	for id in Heroes.pool():
		before += Heroes.shards(Heroes.read(o1), String(id))
	var r10 := Beacons.open(o1, "beacon", 10, "have", rng)
	var after := 0
	for id in Heroes.pool():
		after += Heroes.shards(Heroes.read(o1), String(id))
	var dealt := 0
	var bonus_n := 0
	for it in r10.items:
		dealt += int(it.n)
		if bool(it.get("bonus", false)):
			bonus_n += 1
			_expect(Rewards.rank(String(it.rarity)) >= 2, "beacons: the open-10 bonus is Rare or better (%s)" % String(it.rarity))
	var joined_cost := 0
	for jid in r10.joined:
		joined_cost += Heroes.unlock_shards(String(jid))
	_expect(Array(r10.items).size() == r10.dealt.size() and bonus_n >= 1 and Beacons.have(o1) == 0 and int(Beacons.state(o1).opens) == 11 and after + joined_cost - before == dealt, "beacons: open 10: ten results and one bonus, every shard dealt (%d items, %d bonus)" % [Array(r10.items).size(), bonus_n])
	var shown := 0
	for it in Rewards.items(r10):
		shown += int(it.n)
	_expect(shown == dealt, "beacons: the opening shows each shard once (%d shown, %d dealt)" % [shown, dealt])
	# ONE card a hero (bug 2026-12-04: an open-10 summary showed "x6 Mirage" with no "Now" and then "x12 Mirage Now 18"):
	# a fixed seed where the bonus result goes to a hero the ten already dealt -> one card, his whole total, granted == shown
	var both_seed := -1
	for sd in range(1, 400):
		var bs := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}, "materials": {"beacon": 10}}
		var br := RandomNumberGenerator.new()
		br.seed = sd
		var bres := Beacons.open(bs, "beacon", 10, "have", br)
		for it in bres.items:
			var bshards := 0
			for row in Beacons.BONUS:
				if int(row[0]) == Heroes.rarity(String(it.hero)):
					bshards = int(row[2])
			if bool(it.get("bonus", false)) and bshards > 0 and int(it.n) > bshards:
				both_seed = sd
		if both_seed > 0:
			break
	_expect(both_seed > 0, "beacons: a seed found where the bonus hero is also dealt by the ten")
	var bsv := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}, "materials": {"beacon": 10}}
	var bh0 := Heroes.read(bsv)
	var b_before := {}
	for id in Heroes.ORDER:
		b_before[String(id)] = Heroes.shards(bh0, String(id))
	var brng := RandomNumberGenerator.new()
	brng.seed = maxi(both_seed, 1)
	var bopen := Beacons.open(bsv, "beacon", 10, "have", brng)
	var bh1 := Heroes.read(bsv)
	var cards := ChestReveal.fold(Rewards.items(bopen))
	var seen := {}
	var once_ok := true
	var grant_ok := true
	var now_ok := true
	for it in cards:
		var hid := String(it.hero)
		if seen.has(hid):
			once_ok = false
		seen[hid] = true
		var got := Heroes.shards(bh1, hid) - int(b_before.get(hid, 0)) + (Heroes.unlock_shards(hid) if Array(bopen.joined).has(hid) else 0)
		if got != int(it.n) or int(Dictionary(bopen.dealt).get(hid, -1)) != int(it.n):
			grant_ok = false
		var det := Rewards.detail(it, bsv)
		if bool(it.get("quiet", false)) or int(det.have) != Heroes.shards(bh1, hid):
			now_ok = false
	_expect(once_ok and seen.size() == Dictionary(bopen.dealt).size(), "beacons: open-10 summary: each hero ONCE (%d cards, %d heroes, seed %d)" % [cards.size(), Dictionary(bopen.dealt).size(), both_seed])
	_expect(grant_ok, "beacons: open-10 summary: each hero's amount is his whole total and equals the shards granted")
	_expect(now_ok, "beacons: open-10 summary: every hero card says 'Now' with his real count")
	var b1s := {"stage_unlocked": 30, "materials": {"beacon": 1, "beacon_e": 1, "beacon_l": 1, "stellar": 1}, "beacon": {"opens": 49}}
	for kd in Beacons.KINDS:
		var o1r := Beacons.open(b1s, String(kd), 1, "have", brng)
		var bc1cards := ChestReveal.fold(Rewards.items(o1r))
		var bs1sum := 0
		for it in bc1cards:
			bs1sum += int(it.n)
		var bd1sum := 0
		for v in Dictionary(o1r.dealt).values():
			bd1sum += int(v)
		_expect(bc1cards.size() == Dictionary(o1r.dealt).size() and bs1sum == bd1sum, "beacons: open-1 %s: one card a hero, shown == dealt" % String(kd))
	_expect(Beacons.open(o1, "beacon", 1, "have").get("why", "") == "Not enough beacons", "beacons: none left, none opened")
	# rule 5: the luck counter
	var lk := {"stage_unlocked": 30, "materials": {"beacon": 1}, "beacon": {"opens": Beacons.LUCK_EVERY - 1}}
	_expect(Beacons.luck_left(lk) == 1, "beacons: 'Legendary in 1'")
	var rl := Beacons.open(lk, "beacon", 1, "have", rng)
	var luck_ok := false
	for it in rl.items:
		if bool(it.get("bonus", false)) and String(it.hero) == "ember" and int(it.n) >= Beacons.LUCK_SHARDS and int(it.n) == int(Dictionary(rl.dealt).get("ember", 0)):   # (one card a hero: the single may be Ember too)
			luck_ok = true
	_expect(luck_ok and Beacons.luck_left(lk) == Beacons.LUCK_EVERY and Heroes.shards(Heroes.read(lk), "ember") >= Beacons.LUCK_SHARDS, "beacons: the 100th open pays 25 Legendary shards on top; the counter goes on")
	_expect(Beacons.LUCK_EVERY == 100, "beacons: the luck counter pays every 100 opens (Rudy 2026-12-04: Legendary rarer; was 50)")
	# crystals and the daily limits
	var c := {"stage_unlocked": 30, "crystals": 10000}
	_expect(Beacons.open(c, "beacon", 10, "crystals", rng).has("items") and int(c.crystals) == 10000 - Beacons.PRICE_TEN, "beacons: an open-10 for 450 crystals")
	_expect(Beacons.open(c, "beacon", 10, "crystals", rng).has("items") and Beacons.why_not(c, "beacon", 10, "crystals") == "Back tomorrow", "beacons: two open-10s a day")
	for i in Beacons.DAY_ONE:
		Beacons.open(c, "beacon", 1, "crystals", rng)
	_expect(Beacons.why_not(c, "beacon", 1, "crystals") == "Back tomorrow" and int(c.crystals) == 10000 - 2 * Beacons.PRICE_TEN - Beacons.DAY_ONE * Beacons.PRICE_ONE, "beacons: ten singles a day for 50 each")
	var cs: Dictionary = c.beacon.duplicate()
	cs["day"] = Progress.today() - 1
	c["beacon"] = cs
	_expect(Beacons.why_not(c, "beacon", 1, "crystals") == "" and Beacons.why_not(c, "beacon_e", 1, "crystals") != "", "beacons: a new day, new limits; a tagged beacon is not sold here")
	_expect(Beacons.why_not({"crystals": 49}, "beacon", 1, "crystals") == "Not enough crystals", "beacons: not enough crystals")
	# the tags
	var t := {"stage_unlocked": 30, "materials": {"beacon_e": 1, "beacon_l": 1}}
	var te := Beacons.open(t, "beacon_e", 1, "have", rng)
	var tl := Beacons.open(t, "beacon_l", 1, "have", rng)
	_expect(Heroes.rarity(String(te.items[0].hero)) == 4 and int(te.items[0].n) == Beacons.TAG_SHARDS and Heroes.rarity(String(tl.items[0].hero)) == 5 and int(tl.items[0].n) == Beacons.TAG_SHARDS, "beacons: an Epic tag gives 15 Epic shards, a Legendary tag 15 Legendary shards")
	# the stage-20 guarantee: the planet's open-10 completes an Uncommon hero you lack
	var gs := {"stage_unlocked": 20, "crystals": 0, "coins": 0, "hero": {"selected": "rook", "owned": ["rook", "sparks"], "shards": {"tundra": 12}}}
	var B = load("res://battle.gd")
	B.boss_trophy_take(gs, 20)
	_expect(Beacons.have(gs) == 10 and Beacons.guarantee_due(gs) and Beacons.guarantee_target(gs) == "tundra", "beacons: clearing stage 20 pays 10 beacons and the guarantee (Tundra, the Uncommon with most shards)")
	var rg := Beacons.open(gs, "beacon", 10, "have", rng)
	_expect(Heroes.read(gs).owned.has("tundra") and Array(rg.joined).has("tundra") and String(rg.guaranteed) == "tundra" and not Beacons.guarantee_due(gs), "beacons: the guaranteed open-10 makes Tundra join, once")
	_expect(Beacons.campaign_first(10) == {"beacon": 10} and Beacons.campaign_first(5) == {"beacon": 2} and int(Beacons.campaign_first(60).get("beacon_l", 0)) == 1 and Beacons.campaign_first(7).is_empty(), "beacons: a planet 10, a mini-boss 2, stage 60 a Legendary tag too")
	_expect(Beacons.elite_first(10) == {"beacon_e": 1} and Beacons.elite_first(15) == {"beacon": 1} and Beacons.elite_first(12).is_empty(), "beacons: Elite first clears: a mini-boss 1, a planet an Epic tag")
	# the other sources
	_expect(int(Runs.prize(1).beacon) == 3 and int(Runs.prize(4).get("beacon_e", 0)) == 1 and not Runs.prize(5).has("beacon_e") and int(Runs.prize(12).get("beacon_e", 0)) == 1, "beacons: an expedition 3, Expeditions 4, 8, 12 an Epic tag")
	_expect(int(BossRush.mile_reward(BossRush.MILE).get("beacon", 0)) == 1 and int(Monthly.KEYS_REWARD.get("beacon", 0)) == 3, "beacons: Boss Rush milestones 1, day 7 of the track 3")
	var sun := -1
	for dd in range(7):
		if Promotion.beacon_day(dd):
			sun = dd
	_expect(sun >= 0 and int(Promotion.daily_reward({"stage_unlocked": 30}, sun).get("beacon", 0)) == 1 and not Promotion.daily_reward({"stage_unlocked": 30}, sun + 1).has("beacon"), "beacons: Today's Mission pays one on Sundays")
	var sl := Sources.list("shards:frost")
	_expect(not sl.is_empty() and String(sl[0].text).begins_with("Recruit Beacons"), "beacons: a hero's shards list the beacons first")
	# the pods' own beacon roll, and its odds shown
	var STORE = load("res://store.gd")
	_expect(String(STORE.odds_text(STORE.KEY_CHESTS["e"])).contains("25% 2 Recruit Beacon") and String(STORE.odds_text(STORE.KEY_CHESTS["u"])).contains("3% 1 Recruit Beacon"), "beacons: the pods' odds show the beacon roll")
	var pr := RandomNumberGenerator.new()
	pr.seed = 77
	var pods := {"materials": {"key_e": 40}}
	for i in 40:
		STORE.chest_open_in(pods, "e", "key", pr)
	var got_b := Beacons.have(pods)
	_expect(got_b > 0 and got_b % 2 == 0 and got_b <= 40, "beacons: about a quarter of Epic pods hold 2 beacons (%d from 40)" % got_b)
	# the old save: one free open-10, once; past stage 20 the guarantee with it
	var old := {"version": 5, "hp_convert": 1, "stage_unlocked": 33, "coins": 1}
	var m: Dictionary = SaveIO._migrate(old.duplicate(true))
	_expect(int(m.version) == SaveIO.VERSION and Beacons.have(m) == 10 and Beacons.guarantee_due(m) and int(m.get("hp_beacons", 0)) == 1, "beacons: an old save gets one free open-10 (and the stage-20 guarantee)")
	Beacons.convert_save(m)
	_expect(Beacons.have(m) == 10, "beacons: given once")
	var fresh: Dictionary = SaveIO._migrate({"version": 5, "stage_unlocked": 33})
	_expect(Beacons.have(fresh) == 0 and not fresh.has("beacon"), "beacons: a save without the old-save mark gets none")

# HERO CHIPS (hero_chips.gd, HERO-PROGRESSION-PLAN.md section 6, build step 6): the 13 perks with weapon-chip
# rarities and prices, Keen Eye free and worn by default, slots by star (an Epic or Legendary hero's second slot
# early), bought behind stages, one of each per hero, and the perks as the fight reads them
func _check_hero_chips() -> void:
	_expect(HeroChips.ORDER.size() == 13 and HeroChips.PERKS.size() == 13, "hero chips: thirteen perks")
	var rar := {}
	for id in HeroChips.ORDER:
		var p: Dictionary = HeroChips.def(String(id))
		_expect(Chips.RARITY.has(String(p.get("rarity", ""))) and String(p.get("name", "")) != "" and String(p.get("text", "")) != "", "hero chip %s: a name, a text and a weapon-chip rarity" % id)
		var low_t := String(p.get("text", "")).to_lower()
		_expect(not low_t.contains("cooldown") and not low_t.contains("coin") and not low_t.contains("heals") and not low_t.contains("back") and not low_t.contains("mend"),"hero chip %s: no cooldown cut, coins or healing" % id)
		_expect(not Chips.CHIPS.has(String(id)), "hero chip %s: not also a weapon chip" % id)
		rar[String(p.rarity)] = int(rar.get(String(p.rarity), 0)) + 1
		if String(id) != HeroChips.STARTER:
			_expect(HeroChips.cost(String(id)) == int(Chips.RARITY[String(p.rarity)].cost) and HeroChips.stage_needed(String(id)) == int(Chips.RARITY[String(p.rarity)].stage), "hero chip %s: the price and stage of a weapon chip of its rarity" % id)
	_expect(int(rar.get("common", 0)) == 4 and int(rar.get("uncommon", 0)) == 4 and int(rar.get("epic", 0)) == 3 and int(rar.get("legendary", 0)) == 1 and int(rar.get("mythic", 0)) == 1, "hero chips: 4 Common, 4 Uncommon, 3 Epic, 1 Legendary, 1 Mythic")
	_expect(HeroChips.cost("keen") == 0, "hero chips: Keen Eye is free")
	var tot := 0
	for id in HeroChips.ORDER:
		tot += HeroChips.cost(String(id))
	_expect(tot == 96400, "hero chips: all thirteen cost about 96,000 coins (%d)" % tot)
	# slots by star
	_expect(HeroChips.slots_for("rook", 1) == 1 and HeroChips.slots_for("rook", 2) == 1 and HeroChips.slots_for("rook", 3) == 2 and HeroChips.slots_for("rook", 5) == 3 and HeroChips.slots_for("rook", 6) == 4 and HeroChips.slots_for("rook", 8) == 5 and HeroChips.slots_for("rook", 10) == 5, "hero chips: slots open at star 1, 3, 5, red 1 and red 3")
	_expect(HeroChips.slots_for("frost", 2) == 1 and HeroChips.slots_for("nyx", 2) == 2 and HeroChips.slots_for("ember", 3) == 2 and HeroChips.slots_for("ember", 5) == 3, "hero chips: an Epic or Legendary hero arrives with his second slot")
	_expect(HeroChips.slot_star("nyx", 1) == 2 and HeroChips.slot_star("rook", 1) == 3, "hero chips: the star a slot opens at, his own")
	# an old save with no hero chips: Keen Eye owned and worn, nothing else
	var old := {"stage_unlocked": 5, "coins": 100, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 8}, "tiers": {"rook": 1}}}
	_expect(HeroChips.owned(old, "keen") and not HeroChips.owned(old, "heavy") and Array(HeroChips.fitted(old, "rook")) == ["keen", "", "", "", ""], "hero chips: an old save owns Keen Eye and every hero wears it")
	_expect(is_equal_approx(float(HeroChips.live(old, "rook").crit), 0.04), "hero chips: Keen Eye reaches the fight (+4% crit)")
	# buying, behind stages
	_expect(HeroChips.why_not_buy(old, "heavy") == "Clear stage 8" and HeroChips.why_not_buy(old, "keen") == "Owned", "hero chips: an Uncommon chip waits for stage 8")
	old.stage_unlocked = 9
	_expect(HeroChips.why_not_buy(old, "heavy").ends_with("coins") and not HeroChips.buy(old, "heavy"), "hero chips: short of coins")
	old.coins = 3000
	_expect(HeroChips.buy(old, "heavy") and int(old.coins) == 500 and HeroChips.owned(old, "heavy") and HeroChips.why_not_buy(old, "heavy") == "Owned", "hero chips: bought once with coins")
	_expect(HeroChips.why_not_fit(old, "rook", 1, "heavy") != "" and not HeroChips.fit(old, "rook", 1, "heavy"), "hero chips: a slot his star has not opened takes nothing")
	_expect(HeroChips.why_not_fit(old, "rook", 0, "heavy") == "" and HeroChips.fit(old, "rook", 0, "heavy") and String(Array(HeroChips.fitted(old, "rook"))[0]) == "heavy", "hero chips: fitted into slot 1")
	_expect(String(Array(HeroChips.fitted(old, "frost"))[0]) == "keen", "hero chips: another hero still wears his own Keen Eye")
	# a red-3 hero with five
	old.hero.tiers["rook"] = 8
	old.stage_unlocked = 60
	old.coins = 999999
	for id in ["learner", "boss", "tap", "steady"]:
		HeroChips.buy(old, String(id))
	_expect(HeroChips.slots(old, "rook") == 5, "hero chips: five slots at red 3")
	_expect(HeroChips.fit(old, "rook", 1, "learner") and HeroChips.fit(old, "rook", 2, "boss") and HeroChips.fit(old, "rook", 3, "tap") and HeroChips.fit(old, "rook", 4, "steady"), "hero chips: five fitted")
	_expect(HeroChips.why_not_fit(old, "rook", 0, "boss") == "In another slot", "hero chips: one of each per hero")
	_expect(not HeroChips.can_fill(old, "rook"), "hero chips: no dot with every slot full")
	var lv: Dictionary = HeroChips.live(old, "rook")
	_expect(is_equal_approx(float(lv.crit_dmg), 0.25) and is_equal_approx(float(lv.xp), 0.12) and is_equal_approx(float(lv.boss), 0.12) and int(lv.tap) == 7 and is_equal_approx(float(lv.still), 0.08) and is_zero_approx(float(lv.crit)), "hero chips: the fight reads the five fitted perks")
	HeroChips.fit(old, "rook", 4, "")
	_expect(HeroChips.can_fill(old, "rook") and is_zero_approx(float(HeroChips.live(old, "rook").still)), "hero chips: taken out for free, and the slot can be filled again")
	# the fight
	var B = load("res://battle.gd")
	var bn = B.new()
	bn._hero_id = "rook"
	bn._crit_rate = 0.05
	bn._crit_dmg = 1.5
	bn.pilot_hp_max = 100.0
	bn._magnet_base = 80.0
	bn._gem_xp_mult = 1.0
	bn.damage_mult = 1.0
	bn._elem_mult = 1.2
	var full := {"stage_unlocked": 60, "coins": 0, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 80}, "tiers": {"rook": 8}},
		"hero_chips": {"owned": ["keen", "magnet", "plating", "planet", "evasive"], "fit": {"rook": ["keen", "magnet", "plating", "planet", "evasive"]}}}
	bn._hero_chips_setup(full)
	_expect(is_equal_approx(bn._crit_rate, 0.09) and is_equal_approx(bn.pilot_hp_max, 108.0) and is_equal_approx(bn.pilot_hp, 108.0) and is_equal_approx(bn._magnet_base, 104.0) and is_equal_approx(bn.damage_mult, 1.1) and is_equal_approx(bn._hc_evade, 0.04), "hero chips in the fight: crit, health, magnet, Planet Hunter where his element is strong, Evasive")
	bn._elem_mult = 0.9
	bn.damage_mult = 1.0
	bn._hero_chips_setup(full)
	_expect(is_equal_approx(bn.damage_mult, 1.0), "hero chips in the fight: Planet Hunter does nothing where his element is not strong")
	var hits := {"stage_unlocked": 60, "coins": 0, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 80}, "tiers": {"rook": 8}},
		"hero_chips": {"owned": ["steady", "lastline", "boss", "headstart", "longburst"], "fit": {"rook": ["steady", "lastline", "boss", "headstart", "longburst"]}}}
	bn._hero_chips_setup(hits)
	var high := {"type": "grunt", "pos": Vector2(240, 100)}
	var low := {"type": "grunt", "pos": Vector2(240, float(bn.BASE_Y) - 60.0)}
	var boss := {"type": "hive_mother", "pos": Vector2(240, 100)}
	_expect(is_equal_approx(bn._hc_hit(high), 1.0) and is_equal_approx(bn._hc_hit(low), 1.12) and is_equal_approx(bn._hc_hit(boss), 1.12), "hero chips in the fight: Last Line low in the sky, Boss Breaker on a boss")
	bn.soldier_pos = Vector2(200, 600)
	bn._hc_motion(0.2)   # (he just arrived here: the clock starts)
	_expect(is_equal_approx(bn._hc_hit(high), 1.0), "hero chips in the fight: no Steady Aim the moment he stops")
	bn._hc_motion(0.2)
	bn._hc_motion(0.2)
	_expect(is_equal_approx(bn._hc_hit(high), 1.08), "hero chips in the fight: Steady Aim once he has held still")
	bn.soldier_pos = Vector2(260, 600)
	bn._hc_motion(0.02)
	_expect(is_equal_approx(bn._hc_hit(high), 1.0), "hero chips in the fight: Steady Aim off as soon as he moves")
	bn.run_level = 1
	bn.stage = 1
	var need1: float = bn._xp_need()
	_expect(is_equal_approx(bn._hc_long, 1.2) and is_equal_approx(bn._hc_first, 0.8) and need1 < 8.0 * float(bn._xp_cut) * 0.81, "hero chips in the fight: Long Burst and Head Start (first pick at %.1f gem XP)" % need1)
	var tap := {"stage_unlocked": 60, "coins": 0, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 80}, "tiers": {"rook": 8}},
		"hero_chips": {"owned": ["tap"], "fit": {"rook": ["tap", "", "", "", ""]}}}
	bn._hero_chips_setup(tap)
	var main_nb := {"pos": Vector2(200, 600), "vel": Vector2(0, -900), "chip": ["frag"], "dmg": 10.0}
	var shots := 0
	for i in 14:
		bn._volley_n = i + 1
		var before: int = bn.bullets.size()
		bn._hc_double_tap(main_nb)
		shots += bn.bullets.size() - before
	_expect(shots == 2 and bn.bullets.size() == 2 and not (bn.bullets[0] as Dictionary).has("chip"), "hero chips in the fight: Double Tap, one extra shot every 7th volley, with no weapon chip trick on it")
	var src := FileAccess.get_file_as_string("res://battle.gd")
	var hc_src := src.substr(src.find("# ------------------------------------------------------------------ HERO CHIPS"))
	_expect(hc_src.length() > 100 and not hc_src.contains("_float_text") and not hc_src.contains("_shout"), "hero chips in the fight: no new text on the fight screen")
	bn.free()

# THE HERO CHIP DRAWER on the hero page: the five shields beside ATK and HP, the drawer with five sockets and thirteen
# chips, one gold button, a buy then a fit
func _check_hero_chip_drawer() -> void:
	var keep := Progress.read()
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 9000, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 25}, "tiers": {"rook": 3}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	var pill := gp.find_child("LoadoutBtn", true, false) as Button
	_expect(pill != null and pill.custom_minimum_size.y >= 44.0, "Heroes: his chip slots live on the Loadout rail button, 44 px to the finger (SETTLED-2026-12-07.md)")
	_expect(pill != null and pill.get_node_or_null("Dot") == null, "Heroes: no dot on the Loadout button while he owns no chip to put in the open one")
	gp._hero_chip_sheet()
	await process_frame
	var sh := gp.find_child("HeroChipSheet", true, false)
	var socks := 0
	for i in HeroChips.MAX_SLOTS:
		if sh != null and sh.find_child("HeroSocket%d" % i, true, false) != null:
			socks += 1
	_expect(sh != null and socks == 5, "hero chip drawer: five sockets")
	_expect(sh != null and _gold_buttons(sh).size() == 1, "hero chip drawer: one gold button")
	_expect(int(gp.get("_hc_slot")) == 1, "hero chip drawer: it opens on his first empty slot (%d)" % int(gp.get("_hc_slot")))
	gp._hero_chip_sheet(1, "heavy", false)
	await process_frame
	var go: Button = null
	if sh != null:
		go = sh.find_child("HeroChipGo", true, false) as Button
	_expect(go != null and String(go.text).begins_with("BUY") and not go.disabled, "hero chip drawer: BUY for a chip not owned (%s)" % (go.text if go != null else "none"))
	if go != null:
		go.pressed.emit()
	await process_frame
	var d := Progress.read()
	_expect(HeroChips.owned(d, "heavy") and int(d.get("coins", 0)) == 6500, "hero chip drawer: bought for 2,500 coins")
	go = null
	if is_instance_valid(sh):
		go = sh.find_child("HeroChipGo", true, false) as Button
	_expect(go != null and String(go.text) == "FIT", "hero chip drawer: then FIT")
	if go != null:
		go.pressed.emit()
	await process_frame
	_expect(Array(HeroChips.fitted(Progress.read(), "rook")) == ["keen", "heavy", "", "", ""], "hero chip drawer: fitted into slot 2")
	gp.queue_free()
	await process_frame
	Progress.write(keep)

# SUPPLIES, ONE PAGE (Rudy 2026-12-04): no sub-menus; Daily sale, Coin packs, Parts, Special parts in that order; six
# coin packs whose rate never drops with the size; six real-money crystal packs at the standard prices with a growing
# bonus; today's deals live in Supplies only (not twice); a link by section name opens the page at that section
func _check_supplies_page() -> void:
	var keep := Progress.read()
	var STORE = load("res://store.gd")
	var coin_rates: Array = []
	for o in STORE.OFFERS:
		if Dictionary(o.get("reward", {})).has("coins"):
			coin_rates.append(float(o.reward.coins) / float(o.price))
	var rising := true
	for i in range(1, coin_rates.size()):
		rising = rising and float(coin_rates[i]) >= float(coin_rates[i - 1])
	_expect(coin_rates.size() == 6 and rising, "Supplies: six coin packs, the rate never lower than the smaller pack's (%s)" % str(coin_rates.map(func(r): return snappedf(float(r), 0.1))))
	var prices: Array = []
	var bonuses: Array = []
	for pk in STORE.PACKS:
		if String(pk[0]).begins_with("Crystals x"):
			prices.append(String(pk[2]))
			bonuses.append(int(STORE.pack_bonus(int(String(pk[0]).get_slice("x", 1)), String(pk[2]))))
	var b_up := true
	for i in range(1, bonuses.size()):
		b_up = b_up and int(bonuses[i]) > int(bonuses[i - 1])
	_expect(prices == ["$0.99", "$4.99", "$9.99", "$19.99", "$49.99", "$99.99"] and b_up and int(bonuses[0]) == 0, "Crystals: six packs at the standard prices, the bonus growing with the size (%s)" % str(bonuses))
	var s := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 500, "hints_on": false, "tips": ["calendar"],
		"attend": {"day": 4, "last": Progress.today()}, "month": {"n": 13, "owed": []}, "store_free": {"chest_u": int(STORE.now_s())}}
	Progress.write(s)
	root.set_meta("store_tab", 2)
	root.set_meta("supply_kind", "Special")
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	for i in 6:
		await process_frame
	var page: VBoxContainer = st.get("_page")
	var heads: Array = []
	for c in page.get_children():
		if String(c.name).begins_with("Head"):
			heads.append(String(c.name))
	_expect(heads == ["HeadSale", "HeadWeek", "HeadMonth", "HeadCoins", "HeadFuel", "HeadParts", "HeadSpecial"], "Supplies: one page, Today, This week, This month, Coins, Fuel, Parts, Special parts in order (%s)" % str(heads))
	var clock := page.find_child("SaleClock", true, false) as Label
	_expect(clock != null and clock.text.begins_with("Ends in "), "Supplies: Today says how long it has left")
	var ks := KineticScroll.of(page)
	var sp := page.get_node_or_null("HeadSpecial") as Control
	var at_special: bool = ks != null and sp != null and (absf(ks.scroll_y - (sp.position.y - 4.0)) < 2.0 or ks.scroll_y >= ks.max_scroll() - 1.0) and ks.scroll_y > 0.0
	_expect(at_special, "Supplies: a link to Special parts opens the page there (at %.0f, header at %.0f)" % [ks.scroll_y if ks != null else -1.0, sp.position.y if sp != null else -1.0])
	_expect(_gold_buttons(page).size() <= 1, "Supplies: at most one gold thing")
	var coins0 := int(Progress.read().get("coins", 0))
	await st.call("_buy", STORE.OFFERS[1])
	_expect(int(Progress.read().get("coins", 0)) == coins0 + int(STORE.OFFERS[1].reward.coins) and int(Progress.read().get("crystals", 0)) == 500 - int(STORE.OFFERS[1].price), "Supplies: a coin pack buys for its crystals")
	# today's deals are in one place only (Supplies > Today), never on the Pods page too
	var pods: VBoxContainer = st.get("_tab_pages")[0]
	st.call("_prep_tab", 0, true)
	await process_frame
	var deal_n := 0
	for tp in st.get("_tab_pages"):
		deal_n += (tp as Node).find_children("Deal_*", "Button", true, false).size()
	_expect(pods.find_children("Deal_*", "Button", true, false).is_empty() and deal_n == Deals.today().size(), "Store: today's deals are shown once, under Supplies (%d tiles)" % deal_n)
	st.queue_free()
	await process_frame
	Progress.write(keep)

# THE BEACON PLATFORM (beacon_page.gd, 5 Dec 2026): the beacon on Home (a finger-sized target that covers nothing, its
# dot and badge), the page itself (OPEN, OPEN 10, the gold one the best open, the wanted hero, the luck counter, Odds,
# the guarantee line, a tagged beacon's OPEN; the odds drawer with the wanted pick refilled in place), the ceremony
# each result gets (with the bonus rule), a real open-10 to its finished row, the Store's small link and the Heroes
# page's Recruit button on a locked hero
func _check_beacon_platform() -> void:
	var keep := Progress.read()
	var dev0: bool = DevTools.on
	DevTools.on = false
	# 1. the ceremony by rarity, and the bonus card's rule
	var by_r := {}
	for id in Heroes.ORDER:
		by_r[Heroes.rarity(String(id))] = String(id)
	var it := func(r: int) -> Dictionary: return {"k": "shards", "hero": String(by_r.get(r, "rook")), "n": 6}
	_expect(BeaconPage.ceremony(it.call(1)) == "none" and BeaconPage.ceremony(it.call(2)) == "none", "beacon reveal: Common and Uncommon just flip in")
	_expect(BeaconPage.ceremony(it.call(3)) == "flash", "beacon reveal: a Rare gets a brighter flip")
	_expect(BeaconPage.ceremony(it.call(4)) == "pop", "beacon reveal: an Epic pops forward")
	_expect(BeaconPage.ceremony(it.call(5)) == "full", "beacon reveal: a Legendary gets the full ceremony")
	_expect(BeaconPage.ceremony(it.call(3), true) == "pop" and BeaconPage.ceremony(it.call(1), true) == "pop", "beacon reveal: the open-10's bonus card always pops, whatever its rarity")
	_expect(BeaconPage.ceremony(it.call(5), true) == "full", "beacon reveal: a Legendary bonus still gets the full ceremony")
	_expect(BeaconPage.ceremony({"k": "shards", "rarity": "epic"}) == "pop", "beacon reveal: the rarity key is read when there is no hero")
	# the order: who joined first, the bonus last
	var fake := {"items": [it.call(1), it.call(2), it.call(3)], "joined": [String(by_r[2])], "bonus_hero": String(by_r[1])}
	var ord := BeaconPage.order(fake, 10)
	_expect(ord.size() == 3 and String(Dictionary(ord[0][0]).hero) == String(by_r[2]) and String(Dictionary(ord[2][0]).hero) == String(by_r[1]) and bool(ord[2][2]) and String(ord[2][1]) == "pop", "beacon reveal: a hero who joined lands first, the bonus card last, and it pops")
	var b10 := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook", "sparks"]}, "materials": {"beacon": 10}}
	var r10 := Beacons.open(b10, "beacon", 10, "have")
	var bh := String(r10.get("bonus_hero", ""))
	var in_items := false
	for x in r10.items:
		if String(Dictionary(x).hero) == bh:
			in_items = true
	_expect(bh != "" and in_items, "beacons: an open-10 names who got its bonus result (bonus_hero), and he has a card")
	# 2. Home: the beacon prop
	var hs := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 500, "hints_on": false, "tips": ["calendar"],
		"energy": Energy.MAX, "energy_t": Time.get_unix_time_from_system(), "materials": {"beacon": 12, "beacon_e": 1},
		"beacon": {"opens": 95, "wanted": "frost", "guar": 1}}
	_expect(not BeaconPage.home_open({"stage_unlocked": 3}) and BeaconPage.home_open({"stage_unlocked": 6}) and BeaconPage.home_open({"stage_unlocked": 2, "materials": {"beacon": 1}}), "Home: the beacon shows after the first mini-boss, or once a beacon is held")
	Progress.write(hs)
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 4:
		await process_frame
	var bb := hub.find_child("BeaconButton", true, false) as Button
	var prop := bb.get_node_or_null("Prop") as BeaconProp if bb != null else null
	_expect(bb != null and bb.is_visible_in_tree() and bb.size.x >= 44.0 and bb.size.y >= 44.0 and bb.pressed.get_connections().size() > 0, "Home: the Recruit Beacon is a finger-sized button (%s)" % (str(bb.size) if bb != null else "none"))
	_expect(prop != null and prop.held == 13 and prop.hum() > 0.9 and bb.get_node_or_null("Dot") != null, "Home: the beacon shows the beacons held, hums at 95 of 100 opens, and wears a red dot")
	if bb != null:
		var br := bb.get_global_rect()
		var clash := ""
		for nm in ["ChestButton", "PatrolButton", "StageBlock", "SideColumn"]:
			var o := hub.find_child(nm, true, false) as Control
			if o != null and o.is_visible_in_tree() and o.get_global_rect().intersects(br):
				clash = nm
		var play := hub.find_child("ActionRow", true, false) as Control
		if play != null and play.get_child_count() > 0 and (play.get_child(0) as Control).get_global_rect().intersects(br):
			clash = "PLAY"
		_expect(clash == "", "Home: the beacon covers no other button (%s)" % clash)
		_expect(br.position.x < hub.size.x * 0.5, "Home: the beacon stands on the left, opposite the pods")
	_expect(FileAccess.get_file_as_string("res://hub.gd").contains("\"res://beacon_page.tscn\""), "Home: a tap on the beacon opens the Beacon Platform")
	hub.queue_free()
	await process_frame
	# 3. the page
	Progress.write(hs)
	var pg: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	pg.size = Vector2(480, 960)
	root.add_child(pg)
	await process_frame
	await process_frame
	_expect(pg.find_child("BeaconOpen1", true, false) != null and pg.find_child("BeaconOpen10", true, false) != null and pg.find_child("Open_beacon_e", true, false) != null, "Platform: OPEN, OPEN 10 and the Epic-tagged beacon's own OPEN")
	_expect(pg.find_child("WantedButton", true, false) != null and pg.find_child("OddsButton", true, false) != null and pg.find_child("GuaranteeLine", true, false) != null, "Platform: the wanted hero, Odds and the stage-20 guarantee line")
	var ll := pg.find_child("LuckLine", true, false) as Label
	_expect(ll != null and ll.text == "Legendary in %d" % Beacons.luck_left(hs), "Platform: the luck counter as small numbers (%s)" % (ll.text if ll != null else "none"))
	var golds := _gold_buttons(pg)
	_expect(golds.size() == 1 and String((golds[0] as Button).name) == "BeaconOpen10", "Platform: with 12 beacons held, OPEN 10 is the one gold button (%d gold)" % golds.size())
	var ar: Rect2 = pg.art_rect()
	_expect(ar.size.x >= 480.0 - 0.5 and ar.position.y <= 0.0 and ar.end.y >= 960.0 * 0.9, "Platform: Luna's picture covers the screen (%s)" % str(ar))
	var fp: Vector2 = pg.foot_pos()
	var foot := pg.find_child("Foot", true, false) as Control
	_expect(foot != null and fp.y < foot.get_global_rect().position.y + 30.0, "Platform: the disc stands above the bottom quiet zone (disc %d, zone %d)" % [int(fp.y), int(foot.get_global_rect().position.y) if foot != null else -1])
	# the odds drawer, the wanted pick refilled in place
	pg.call("_odds_sheet")
	await process_frame
	var sh := pg.find_child("BeaconSheet", true, false)
	_expect(sh != null and sh.find_child("Want_frost", true, false) != null and sh.find_child("Want_ember", true, false) != null and sh.find_child("Want_rook", true, false) == null, "Platform: the odds drawer, with the wanted hero picked from Rare and above")
	_expect(sh != null and sh.find_child("BonusOdds", true, false) != null and sh.find_child("GuaranteeLine", true, false) != null and sh.find_child("TagOdds_beacon_e", true, false) != null and sh.find_child("TagOdds_beacon_l", true, false) == null, "Platform: the bonus odds, the guarantee and the held Epic tag's pick show")
	var wb := sh.find_child("Want_orbit", true, false) as Button if sh != null else null
	var had_wb := wb != null
	if wb != null:
		wb.pressed.emit()
		await process_frame
		await process_frame
	var sh2 := pg.find_child("BeaconSheet", true, false)
	_expect(had_wb and sh2 == sh and is_instance_valid(sh) and not sh.has_meta("closing") and Beacons.wanted(Progress.read()) == "orbit" and String((sh.find_child("WantedLine", true, false) as Label).text).contains("%"), "Platform: picking a wanted hero refills the open drawer in place")
	if sh != null and is_instance_valid(sh):
		sh.queue_free()
	await process_frame
	# a real open-10 (beacons held): dealt as beacons.gd says, then the finished row (headless: no animation)
	var before := Beacons.have(Progress.read())
	pg.call("_open", "beacon", 10, "have")
	for i in 6:
		await process_frame
	var sv := Progress.read()
	var cards: Array = pg.get("_cards")
	var after := pg.find_child("After", true, false) as Control
	_expect(Beacons.have(sv) == before - 10 and int(Beacons.state(sv).opens) == 105 and int(Beacons.state(sv).guar) == 0, "Platform: OPEN 10 opens ten held beacons (the luck counter and the guarantee as beacons.gd says)")
	_expect(not cards.is_empty() and after != null and after.visible and not bool(pg.get("_busy")), "Platform: the open ends on its finished row with Done (%d cards)" % cards.size())
	var last_c: Control = cards[cards.size() - 1] if not cards.is_empty() else null
	_expect(last_c != null and bool(last_c.get("bonus")) and String(last_c.get("cer")) in ["pop", "full"], "Platform: the bonus card lands last and pops")
	var all_up := true
	for c in cards:
		if float((c as Control).get("flip")) < 1.0 or (c as Control).modulate.a < 0.99:
			all_up = false
	_expect(all_up, "Platform: every card ends face up")
	_expect(pg.find_child("BeaconDone", true, false) != null, "Platform: Done after the row")
	# (review 2026-12-05) the finished row follows a new screen size onto its new slots
	var c0 := cards[0] as Control if not cards.is_empty() else null
	var slot0: Vector2 = c0.get("slot") if c0 != null else Vector2.ZERO
	pg.size = Vector2(480, 854)
	pg.call("_relayout")
	var slot1: Vector2 = c0.get("slot") if c0 != null else Vector2.ZERO
	_expect(c0 != null and not slot1.is_equal_approx(slot0) and c0.position.is_equal_approx(slot1), "Platform: a new screen size puts the finished row on its new slots")
	pg.size = Vector2(480, 960)
	# (review 2026-12-05) Back on the finished row while a new hero waits: his moment first, the page stays
	var lj := Dictionary(pg.get("_last"))
	lj["joined"] = ["sparks"]
	pg.set("_last", lj)
	pg.call("_on_back")
	await process_frame
	_expect(pg.is_inside_tree() and pg.find_child("Moment", true, false) != null and Array(Dictionary(pg.get("_last")).joined).is_empty() and not (pg.get("_after") as Control).visible, "Platform: Back on the row with a new hero shows his moment before leaving")
	pg.queue_free()
	await process_frame
	await _check_beacon_cards_only(hs)
	# 4. the Store keeps a small link, no beacon bay
	Progress.write(hs)
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	await process_frame
	await process_frame
	var page: VBoxContainer = st.get("_page")
	var link := page.find_child("BeaconLink", true, false) as Button
	_expect(link != null and link.pressed.get_connections().size() > 0 and page.find_child("BeaconBay", true, false) == null and page.find_child("BeaconOpen1", true, false) == null, "Store: the beacon bay is gone, a small Recruit Beacons link stays")
	# (review 2026-12-05) "where do I get this" sends beacon lines to the platform, not to the Store's pods
	var to_store := ""
	for sid in ["beacon", "shards:frost"]:
		for ln in Sources.list(String(sid)):
			var tx := String(Dictionary(ln).text)
			if tx.contains("Recruit") and String(Dictionary(Dictionary(ln).go).get("scene", "")) != "res://beacon_page.tscn":
				to_store = tx
	_expect(to_store == "", "Sources: the Recruit Beacon lines open the Beacon Platform (%s)" % to_store)
	st.queue_free()
	await process_frame
	# 5. the Heroes page: a locked hero's Recruit button
	var gs := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 100, "crystals": 0,
		"hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 5}, "tiers": {"rook": 1}}}
	Progress.write(gs)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	var locked := ""
	for hid in Heroes.ORDER:
		if not Heroes.owned(Heroes.read(gs), String(hid)) and not Heroes.gift_locked(gs, String(hid)):
			locked = String(hid)
			break
	gp.call("_tap_hero", locked)
	await process_frame
	var rb := gp.find_child("RecruitButton", true, false) as Button
	_expect(locked != "" and rb != null and rb.is_visible_in_tree() and rb.pressed.get_connections().size() > 0 and String(rb.get_meta("hero", "")) == locked, "Heroes: a locked hero (%s) gets a Recruit button to the Beacon Platform" % locked)
	gp.call("_tap_hero", "rook")
	await process_frame
	_expect(rb != null and not rb.is_visible_in_tree(), "Heroes: a hero you own has no Recruit button")
	gp.queue_free()
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)

# THE BEACON REVEAL, CARDS ONLY (Rudy, 5 Dec evening; REVIEW-beacon-cards.md): no hero figure on the platform any more;
# a Rare's shine sweep stays on the card; the tagged beacon opens from a small chip of its own; and the show played for
# real (sped up): the Epic rises face down from the disc over a violet beam, turns over in the middle and goes to its
# place; the Legendary dims the row, comes down face down INSIDE a gold beam, turns over with a burst ring and gold
# sparks, shows LARGE, then joins the row; everything ends face up on its slot
func _check_beacon_cards_only(hs: Dictionary) -> void:
	var src := FileAccess.get_file_as_string("res://beacon_page.gd")
	_expect(not src.contains("pose.png") and not src.contains("ShaderMaterial") and not src.contains("HeroFeet"), "beacon reveal: no hero pose or silhouette on the platform any more (cards only)")
	# the shine: on the card while it sweeps, nowhere at its two ends
	var cr := Rect2(10, 20, 82, 112)
	var mid_parts: Array = BeaconPage.BCard.shine_band(cr, 0.5, 9.0)
	var inside := not mid_parts.is_empty()
	for pp in mid_parts:
		for p in PackedVector2Array(pp):
			if not cr.grow(0.5).has_point(p):
				inside = false
	_expect(inside and BeaconPage.BCard.shine_band(cr, 0.0, 22.0).is_empty() and BeaconPage.BCard.shine_band(cr, 1.0, 22.0).is_empty(), "beacon reveal: the shine sweep stays on the card and starts and ends off it")
	# the tagged beacon: a small chip of its own beside the beacons held, not a third OPEN button
	Progress.write(hs)
	var pg: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	pg.size = Vector2(480, 960)
	root.add_child(pg)
	await process_frame
	await process_frame
	var chip := pg.find_child("Open_beacon_e", true, false) as Button
	var open1 := pg.find_child("BeaconOpen1", true, false) as Button
	_expect(chip != null and chip.text.begins_with("Epic Beacon") and chip.text.ends_with("Open") and chip.get_parent().name == "HeldLine" and chip.icon != null, "Platform: the tagged beacon is its own chip beside the beacons held (%s)" % (chip.text if chip != null else "none"))
	_expect(chip != null and open1 != null and chip.size.x < pg.size.x * 0.6 and chip.size.y < open1.size.y and chip.size.y >= 44.0, "Platform: the chip is small (%s) next to OPEN (%s), still finger-sized" % [str(chip.size) if chip != null else "-", str(open1.size) if open1 != null else "-"])
	# an Epic AND a Legendary tag held (review 5 Dec): the count and both chips stay on a 480-wide screen (they wrap)
	var hs2 := hs.duplicate(true)
	var m2: Dictionary = hs2.get("materials", {})
	m2["beacon_e"] = 3
	m2["beacon_l"] = 2
	hs2["materials"] = m2
	Progress.write(hs2)
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	var pg2: Control = (load("res://beacon_page.tscn") as PackedScene).instantiate()
	host.add_child(pg2)
	await process_frame
	await process_frame
	await process_frame
	var fits := pg2.find_child("Open_beacon_e", true, false) != null and pg2.find_child("Open_beacon_l", true, false) != null
	var hl := pg2.find_child("HeldLine", true, false) as Control
	if hl != null:
		for ch in hl.get_children():
			var cc := ch as Control
			if cc.global_position.x < 0.0 or cc.global_position.x + cc.size.x > 480.0:
				fits = false
	_expect(fits and hl != null and hl.size.x <= 480.0, "Platform: with an Epic and a Legendary tag held, the count and both chips fit the screen (%s)" % (str(hl.size) if hl != null else "-"))
	host.queue_free()
	await process_frame
	Progress.write(hs)
	# the show, played (sped up x6): an open-10 with an Epic and a Legendary
	var ts0 := Engine.time_scale
	Engine.time_scale = 6.0
	pg.set("dbg_animate", true)
	var mo := UIKit.mo()
	var red0: bool = mo.reduced if mo != null else false
	if mo != null:
		mo.reduced = false
	var res: Dictionary = pg.call("dbg_result", true)
	pg.set("_last", {"kind": "beacon", "n": 10, "how": "have", "joined": []})
	pg.call("reveal", res, 10, Progress.read())
	var seen := {"epic_rise_down": false, "epic_mid_up": false, "violet": false, "leg_dim": false, "leg_down_in_beam": false, "leg_large": false, "burst": false, "sparks": false, "gold": false}
	var leg: Control = null
	var epic: Control = null
	var frames := 0
	var t_end := Time.get_ticks_msec() + 30000
	while bool(pg.get("_busy")) and Time.get_ticks_msec() < t_end:
		await process_frame
		frames += 1
		var cards: Array = pg.get("_cards")
		var sp0: Vector2 = pg.call("_show_pos")
		var show_y := sp0.y
		var beam_a: float = pg.get("_beam_a")
		var bcol: Color = pg.get("_beam_col")
		for c in cards:
			var bc := c as Control
			var cer := String(bc.get("cer"))
			if cer == "full":
				leg = bc
			elif cer == "pop" and epic == null and Heroes.rarity(String(Dictionary(bc.get("item")).get("hero", ""))) == 4:
				epic = bc
		if epic != null and int(epic.z_index) > 0:
			if float(epic.get("flip")) < 0.5 and epic.modulate.a > 0.1 and epic.position.y > show_y + 20.0:
				seen.epic_rise_down = true
			if float(epic.get("flip")) >= 0.99 and absf(epic.position.y - show_y) < 2.0 and epic.scale.x > 1.8:
				seen.epic_mid_up = true
			if beam_a > 0.5 and bcol.is_equal_approx(BeaconPage.VIOLET):
				seen.violet = true
		if leg != null and int(leg.z_index) > 0:
			var dimmed := true
			var any := false
			for c in cards:
				var bc := c as Control
				if bc != leg and float(bc.get("flip")) >= 0.99:
					any = true
					if bc.modulate.a > 0.5:
						dimmed = false
			if any and dimmed:
				seen.leg_dim = true
			if beam_a > 0.5 and bcol.is_equal_approx(BeaconPage.GOLD_BEAM):
				seen.gold = true
				if float(leg.get("flip")) < 0.5 and leg.modulate.a > 0.1 and leg.position.y < show_y - 10.0:
					seen.leg_down_in_beam = true
			if float(leg.get("flip")) >= 0.99 and leg.scale.x >= 2.4:
				seen.leg_large = true
			if float(pg.get("_burst_k")) >= 0.0:
				seen.burst = true
			if not (pg.get("_sparks") as Array).is_empty():
				seen.sparks = true
	Engine.time_scale = ts0
	if mo != null:
		mo.reduced = red0
	var missed: Array = []
	for k in seen:
		if not bool(seen[k]):
			missed.append(k)
	_expect(not bool(pg.get("_busy")), "beacon show: the open plays to its end (%d frames)" % frames)
	_expect(missed.is_empty(), "beacon show: Epic rises face down over a violet beam and turns in the middle; Legendary dims the row, comes down face down in a gold beam, turns with a burst and sparks, shows LARGE (missed %s)" % str(missed))
	var ok_row := true
	for c in (pg.get("_cards") as Array):
		var bc := c as Control
		if float(bc.get("flip")) < 1.0 or bc.modulate.a < 0.99 or not bc.position.is_equal_approx(bc.get("slot")) or int(bc.z_index) != 0 or float(bc.get("shine")) >= 0.0:
			ok_row = false
	_expect(ok_row and (pg.get("_after") as Control).visible and (pg.get("_sparks") as Array).is_empty(), "beacon show: every card ends face up on its slot, the sparks gone, Done shows")
	pg.queue_free()
	await process_frame

# HERO PROGRESSION, SECOND REVIEW (REVIEW-hero-progression-build.md "Second review", 2026-12-04): each line's first
# parts drop before they are needed, Long Burst works on an ability that strikes at once, the beacon odds drawer shows
# every table that is rolled and no false line, and a mini-boss's escorts go with her
func _check_hero2_review() -> void:
	# 1. the parts of each line's first levels drop before they are needed
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var barrels := 0
	var rotors := 0
	for st in range(3, 11):
		for i in 50:
			barrels += int(Materials.stage_drop(st, false, rng, false).get("barrel", 0))
	for st in range(6, 16):
		for i in 50:
			rotors += int(Materials.stage_drop(st, false, rng, false).get("rotor", 0))
	_expect(barrels > 150 and rotors > 150, "parts before they are needed: Scrap Barrels from stage 3 (%d in 400 wins), Rotors from stage 6 (%d in 500)" % [barrels, rotors])
	_expect(int(Materials.stage_drop(5, false, rng, false).get("barrel", 0)) == 1 and int(Materials.stage_drop(10, false, rng, false).get("rotor", 0)) == 1, "parts before they are needed: a sure Barrel / Rotor on an early boss stage")
	var none := 0
	for i in 50:
		none += int(Materials.stage_drop(2, false, rng, false).get("barrel", 0)) + int(Materials.stage_drop(5, false, rng, false).get("rotor", 0))
	_expect(none == 0, "parts before they are needed: no Barrel before stage 3, no Rotor before stage 6")
	_expect(int(Materials.stage_drop(1, false, rng, true).get("suitpatch", 0)) == 1 and int(Materials.stage_drop(2, false, rng, true).get("suitpatch", 0)) == 1 and not Materials.stage_drop(1, false, rng, false).has("suitpatch"), "parts before they are needed: a Suit Patch on the first clears of stages 1 and 2 (Rook's Lv.5 comes on their coins)")
	# a fresh player who clears stages 1-10 once gets, on average, the Barrels weapon Lv.5-9 ask (1+1+1+2+2 = 7)
	var need := 0
	for l in range(5, 10):
		need += int(Materials.weapon_need(l, "ion").get("barrel", 0))
	var got := 0.0
	var r2 := RandomNumberGenerator.new()
	r2.seed = 9
	for t in 200:
		for st in range(1, 11):
			got += float(Materials.stage_drop(st, false, r2, true).get("barrel", 0)) / 200.0
	_expect(need == 7 and got > 4.0, "parts before they are needed: stages 1-10 cleared once pay %.1f Barrels on average (Lv.5-9 ask %d; pods and replays the rest)" % [got, need])
	# 2. Long Burst on an ability that strikes at once
	var B = load("res://battle.gd")
	var bn = B.new()
	bn._hc_long = 1.2
	_expect(is_equal_approx(bn._ab_long("frost", false), 1.2) and is_equal_approx(bn._ab_long("inkwell", false), 1.2) and is_equal_approx(bn._ab_long("frost", true), 1.0) and is_equal_approx(bn._ab_long("rook", false), 1.0), "Long Burst: an instant ability x1.2 (his own cast), a timed move runs longer instead, an assist untouched")
	var src := FileAccess.get_file_as_string("res://battle.gd")
	var ae := src.substr(src.find("func _ability_effect("), 6000)
	var hk := src.substr(src.find("func _hk_ability("), 4000)
	_expect(ae.contains("base *= lb") and ae.contains("var hold: float = (4.5 if ups >= 1 else 3.0) * lb") and ae.contains("e.mark_t = (10.0 if ups >= 2 else 6.0) * lb") and hk.contains("_ink_t = (6.0 if ups >= 1 else 4.0) * _ab_long(hid, assist)") and hk.contains("var jt: float = (6.0 if ups >= 1 else 4.0) * _ab_long(hid, assist)"), "Long Burst: the instant abilities hit harder and their freeze, mark, cloud and storm last longer")
	for hid in Heroes.ORDER:
		var t := HeroChips.text_for("longburst", String(hid))
		_expect((t == HeroChips.text("longburst")) == Heroes.timed_ability(String(hid)), "Long Burst says what it does for %s: %s" % [String(hid), t])
	_expect(Heroes.timed_ability("rook") == B._timed_move("rook") and Heroes.timed_ability("frost") == B._timed_move("frost"), "Long Burst: one list of the timed moves (Heroes.timed_ability)")
	# 4. a mini-boss's escorts go with her
	var boss := {"type": "wrecker", "hp": 0.0, "mini": true, "pos": Vector2(240, 200)}
	var esc1 := {"type": "mite", "hp": 10.0, "escort": true, "esc": true, "pos": Vector2(200, 400)}
	var esc2 := {"type": "mite", "hp": 10.0, "escort": true, "pos": Vector2(260, 400)}
	var plain := {"type": "mite", "hp": 10.0, "pos": Vector2(100, 300)}
	var late := {"type": "mite", "hp": 10.0, "escort": true, "esc": true, "pos": Vector2(-40, 120)}
	bn.enemies = [boss, esc1, esc2, plain]
	bn.spawned = [late]
	bn._escorts_go_with(boss)
	_expect(float(esc1.hp) == 0.0 and float(esc2.hp) == 0.0 and float(late.hp) == 0.0 and esc1.get("boom_kill", false) and float(plain.hp) == 10.0, "a mini-boss down: her escorts burst with her (and the one still coming in), the wave's own bugs stay")
	var other := {"type": "hive_mother", "hp": 50.0, "pos": Vector2(240, 150)}
	var esc3 := {"type": "mite", "hp": 10.0, "escort": true, "esc": true, "pos": Vector2(200, 400)}
	bn.enemies = [boss, other, esc3]
	bn.spawned = []
	bn._escorts_go_with(boss)
	_expect(float(esc3.hp) == 10.0, "a boss down while another boss still fights: the escorts stay")
	var kl := src.substr(src.find("func _kill(e: Dictionary)"), 6000)
	_expect(kl.contains("_escorts_go_with(e)"), "every boss kill (a mini-boss too) runs the escort release")
	bn.free()
	# 3. the beacon odds: the featured line only where doubling changes a share
	var fs := {"stage_unlocked": 30, "hero": {"selected": "rook", "owned": ["rook"]}}
	var fe := Beacons.featured(fs)
	if fe != "":
		var many := Beacons.pool(fs, Heroes.rarity(fe)).size() >= 2
		_expect(Beacons.featured_doubles(fs) == many, "beacons: 'chance is doubled' only when it changes a share (%s, %d in his rarity)" % [fe, Beacons.pool(fs, Heroes.rarity(fe)).size()])
	var w1 := {"stage_unlocked": 30, "beacon": {"wanted": "ember"}}
	if Beacons.pool(w1, 5).size() == 1:
		_expect(String(BeaconPage.wanted_line(w1)) == "All of his rarity's results go to him", "beacons: the wanted line for Ember (the only Legendary) says all, not half")
	else:   # (Berg is a Legendary too since 2026-12-05: Ember gets half and his share of the rest)
		_expect(String(BeaconPage.wanted_line(w1)) == "%s%% of his rarity's results go to him" % BeaconPage.pct(100.0 * (Beacons.WANTED_SHARE + (1.0 - Beacons.WANTED_SHARE) / Beacons.pool(w1, 5).size())), "beacons: the wanted line for Ember, one of %d Legendaries, is worded from the pool (%s)" % [Beacons.pool(w1, 5).size(), String(BeaconPage.wanted_line(w1))])
	var w2 := {"stage_unlocked": 30, "beacon": {"wanted": "frost"}}
	_expect(String(BeaconPage.wanted_line(w2)).ends_with("% of his rarity's results go to him"), "beacons: the wanted line for a Rare is worded from the pool (%s)" % String(BeaconPage.wanted_line(w2)))


# STORE NUMBERS (review of the one Supplies page): every pack amount and price on a Store tile in full with a thousands
# comma, so "18,500" / "10,000" sit beside "4,500" in the same style (UIKit.num had made only the biggest "18.5k" / "10.0k")
func _check_store_numbers() -> void:
	var keep := Progress.read()
	var STORE = load("res://store.gd")
	_expect(STORE.full_num(0) == "0" and STORE.full_num(999) == "999" and STORE.full_num(1250) == "1,250" and STORE.full_num(10000) == "10,000"
		and STORE.full_num(1234567) == "1,234,567" and STORE.full_num(-4500) == "-4,500", "Store: full_num writes 1,250 / 10,000 / 1,234,567 (%s)" % STORE.full_num(1234567))
	var s := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 500, "hints_on": false, "tips": ["calendar"],
		"attend": {"day": 4, "last": Progress.today()}, "month": {"n": 13, "owed": []}, "store_free": {"chest_u": int(STORE.now_s())}}
	Progress.write(s)
	root.set_meta("store_tab", 2)
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	for i in 6:
		await process_frame
	var page: VBoxContainer = st.get("_page")
	var texts: Array = []
	for l in page.find_children("*", "Label", true, false):
		texts.append(String((l as Label).text))
	var want: Array = []
	for o in STORE.OFFERS:
		if Dictionary(o.get("reward", {})).has("coins"):
			want.append(String(STORE.full_num(int(o.reward.coins))))   # (the count in the tile's corner since the 7 Dec one tile)
	var missing: Array = want.filter(func(w): return not texts.has(w))
	var k_style: Array = texts.filter(func(t): return String(t).ends_with("k") and String(t).trim_prefix("+").trim_suffix("k").replace(",", "").is_valid_float())
	_expect(missing.is_empty() and k_style.is_empty() and want.has("18,500"), "Supplies: every coin pack in full with a comma, none in k (missing %s, k %s)" % [str(missing), str(k_style)])
	st.queue_free()
	await process_frame
	Progress.write(keep)
# LEVELS INSIDE NODES (Rudy 2026-12-04, RESEARCH-TREE-PLAN.md section 13): how many levels, the wait of each, gains
# that add up to the node and never read under +0.5%, prices that add up to the node's, one level a start (paid then,
# nothing continues by itself), the next node opens only when ALL levels are done, old saves, rush per level, the page
func _check_research_levels() -> void:
	var lv_want := {"R": 1, "D1": 3, "X1": 2, "X2": 2, "W1": 3, "D3": 3, "D4": 2, "W2": 2, "D5": 2, "A-a": 1, "B-b": 1, "K1": 1, "K3": 1}
	for id in lv_want:
		_expect(Research.node_levels(String(id)) == int(lv_want[id]), "levels: %s has %d (%d)" % [id, int(lv_want[id]), Research.node_levels(String(id))])
	var waits := {"R": [60], "D1": [60, 180, 300], "X1": [60, 180], "D2": [600, 900, 1800], "D3": [2700, 5400, 10800], "D4": [21600, 36000],
		"A-a": [57600], "D5": [86400, 129600], "K1": [172800], "K3": [172800]}
	for id in waits:
		var got: Array = []
		for k in range(1, Research.node_levels(String(id)) + 1):
			got.append(Research.level_time(String(id), k))
		_expect(got == waits[id], "levels: %s waits %s (%s)" % [id, str(waits[id]), str(got)])
	var bad_gain := 0
	var bad_cost := 0
	var lv_sum := 0
	for id in ResearchTree.ORDER:
		var sid := String(id)
		var n := Research.node_levels(sid)
		var c := 0
		var parts_sum := {}
		for k in range(1, n + 1):
			c += Research.level_cost(sid, k)
			var lp := Research.level_parts(sid, k)
			for pk in lp:
				parts_sum[pk] = int(parts_sum.get(pk, 0)) + int(lp[pk])
		var whole := Research.node_parts(sid)
		var same := c == Research.node_cost(sid)
		for pk in whole:
			same = same and int(parts_sum.get(pk, 0)) == int(whole[pk])
		if not same:
			bad_cost += 1
			print("   price split off: %s %d vs %d, %s vs %s" % [sid, c, Research.node_cost(sid), str(parts_sum), str(whole)])
		var gs := Research.level_gains(sid)
		if ResearchTree.is_key(sid):
			continue
		var tot := 0.0
		var ok := gs.size() == n
		for i in gs.size():
			var x := float(gs[i])
			tot += x
			ok = ok and x >= Research.GAIN_STEP - 0.000001 and absf(x / Research.GAIN_STEP - roundf(x / Research.GAIN_STEP)) < 0.0001
			if i > 0:
				ok = ok and x >= float(gs[i - 1]) - 0.000001   # growing (or flat), never shrinking
		ok = ok and absf(tot - float(Research.node_gain(sid).amt)) < 0.000001
		if not ok:
			bad_gain += 1
			print("   gain split off: %s %s (node %.4f)" % [sid, str(gs), float(Research.node_gain(sid).amt)])
		lv_sum += n
	_expect(bad_cost == 0, "levels: every node's level prices add up to its whole price, parts too (%d off)" % bad_cost)
	_expect(bad_gain == 0, "levels: every level gives at least +0.5%% in 0.5%% steps, growing, adding up to the node (%d off)" % bad_gain)
	_expect(Research.level_gains("D1").size() == 3 and is_equal_approx(float(Research.level_gains("D1")[0]), 0.005) and is_equal_approx(float(Research.level_gains("D1")[2]), 0.01), "levels: a +2% node is +0.5%, +0.5%, +1% (the flatter split)")
	_expect(is_equal_approx(float(Research.level_gains("N1")[0]), 0.01) and is_equal_approx(float(Research.level_gains("N1")[2]), 0.025) and is_equal_approx(float(Research.level_gains("D4")[0]), 0.025), "levels: +5% is +1%, +1.5%, +2.5%; +6% in two is +2.5%, +3.5%")
	_expect(Research.level_cost("D1", 1) == 125 and Research.level_cost("N1", 1) == 100 and Research.level_cost("N1", 3) == 250 and Research.level_cost("D4", 2) == 5400, "levels: prices split as the gains (125 / 100, 250 / 5,400)")
	_expect(Research.levels_all() == 131, "levels: 131 levels in the tree, one keystone of each pick (%d)" % Research.levels_all())
	# the flow: one level a start, paid then; the lab stops after it; the node above waits for ALL levels
	var s := {"stage_unlocked": 30, "coins": 100000, "crystals": 1000, "parts": {"alloy": 9999, "cell": 9999}, "research_tree": {"done": ["R"]}}
	var c0 := int(s.coins)
	_expect(Research.start(s, "D1") == "" and int(s.coins) == c0 - Research.level_cost("D1", 1) and Research.left_s(Research.read(s)) <= 60, "levels: START runs level 1 only and pays only its share")
	_expect(Research.rush(s) == "" and Research.collect(s) == "D1" and Research.idle(s) and Research.levels_done(Research.read(s), "D1") == 1, "levels: collected level 1, the lab stops (nothing continues by itself)")
	var rr := Research.read(s)
	_expect(Research.state(rr, "D1") == "open" and Research.part_way(rr, "D1") and Research.state(rr, "D2") == "locked", "levels: part-way is open, not done; the node above stays locked")
	_expect(Research.suggested(s, rr) == "D1" and Research.why_not_start(s, rr, "D1") == "", "levels: the gold START carries on with the node part-way")
	_expect(Research.start(s, "D1") == "" and Research.left_s(Research.read(s)) > 170 and Research.left_s(Research.read(s)) <= 180 and Research.rush_cost(Research.read(s)) == 2, "levels: level 2 waits 3 min, the rush is per level")
	Research.rush(s)
	Research.collect(s)
	_expect(is_equal_approx(float(Research.bonus(s).damage), 0.01), "levels: two levels of Hot Rounds give +1%% damage (%.4f)" % float(Research.bonus(s).damage))
	var saved: Dictionary = (s.research_tree as Dictionary).duplicate(true)
	_expect(not (saved.done as Array).has("D1") and int((saved.lv as Dictionary).get("D1", 0)) == 2, "levels: the save keeps D1 at level 2 in \"lv\", not in \"done\" (an older build sees it unfinished)")
	Research.start(s, "D1")
	_expect(Research.left_s(Research.read(s)) > 290 and Research.left_s(Research.read(s)) <= 300, "levels: level 3 waits 5 min")
	Research.rush(s)
	Research.collect(s)
	rr = Research.read(s)
	_expect(Research.is_done(rr, "D1") and not (rr.lv as Dictionary).has("D1") and Research.state(rr, "D2") == "open" and is_equal_approx(float(Research.bonus(s).damage), 0.02), "levels: all three done = the node done (+2%), D2 opens")
	_expect(Research.start(s, "D3") == "Locked", "levels: a deeper node still needs its own needs")
	# a deep level: rush on its own time left
	var dp := {"stage_unlocked": 30, "coins": 999999, "crystals": 9999, "parts": {"alloy": 99999, "cell": 99999}, "research_tree": {"done": ["R", "D1", "D2", "X1", "W1"]}}
	_expect(Research.start(dp, "D3") == "" and Research.rush_cost(Research.read(dp)) == 30, "levels: a 45-minute level rushes for 30 crystals (%d)" % Research.rush_cost(Research.read(dp)))
	# OLD SAVES: a done node is all its levels; a node running when the levels landed keeps its end time, finishes whole (it was paid whole)
	var now := Research.now()
	var old := {"stage_unlocked": 30, "research_tree": {"done": ["R", "X1"], "active": "X2", "done_at": now + 5000, "hw": now, "last": "X2"}}
	var ro := Research.read(old)
	_expect(Research.levels_done(ro, "X1") == Research.node_levels("X1") and Research.left_s(ro) > 4990 and Research.left_s(ro) <= 5000, "old save: a done node is all its levels; the running one keeps its end time (%d s left)" % Research.left_s(ro))
	_expect(Research.share(ro) > 0.25 and Research.share(ro) < 0.35, "old save: its ring fills against its old 2 h (%.2f)" % Research.share(ro))
	old["research_tree"]["done_at"] = now - 5
	# (overnight research + save reviews 2026-12-05: it was paid WHOLE when it started, so it finishes ALL its levels, not level 1)
	_expect(Research.collect(old) == "X2" and Research.is_done(Research.read(old), "X2"), "old save: it finishes ALL its levels (that start paid the whole node; was: level 1)")
	# the Home / Base tile names the running level
	var tl := {"stage_unlocked": 30, "research_tree": {"done": ["R"], "lv": {"D1": 1}, "active": "D1", "done_at": now + 100, "run_s": 180}}
	_expect(Research.run_name(Research.read(tl)) == "Hot Rounds Lv.2" and Research.run_name(Research.read({"research_tree": {"done": ["R", "D1", "X1"], "active": "W1", "done_at": now + 9, "run_s": 60}})) == "Rifled Barrel Lv.1", "levels: the tile says Hot Rounds Lv.2")
	# the page: pips, "Level k of n", the done badge only for a whole node
	var pg := FileAccess.get_file_as_string("res://research_page.gd")
	_expect(pg.find("func _pips(") >= 0 and pg.find("\"Level %d of %d") >= 0 and pg.find("if st == \"done\":\n\t\t_done_badge(") >= 0, "levels: the page draws pips, says Level k of n, the done badge only when all levels are done")

# PHONE NOTES 2026-12-04 item 1: a finished research node is unmistakable (research_page.gd DONE_*): a green badge
# bigger than the old 7-unit tick, still readable on the 0.35x overview, its green apart from the Support branch's
func _check_pn_research_done() -> void:
	var RP = load("res://research_page.gd")
	var dg: Color = RP.DONE_GREEN
	var sup: Color = ResearchTree.BRANCHES["C"].col
	_expect(float(RP.DONE_BADGE) >= 12.0 and float(RP.DONE_BADGE_MIN) >= 6.0 and float(RP.DONE_BADGE) * 0.35 < float(RP.DONE_BADGE_MIN), "research: the done badge is 12 units, at least 6 px on the overview")
	_expect(dg.s > sup.s + 0.2, "research: the done green is more saturated than the Support branch's (%.2f vs %.2f)" % [dg.s, sup.s])
	# review: a finished, NOT yet collected node is READY everywhere (Home badge, Home goal, the Lab's red dot on Home:
	# the Welcome back sheet that also said so went 2026-12-05); "Done" = collected
	var rdy := {"stage_unlocked": 20, "research_tree": {"done": ["R", "D1"], "active": "X1", "done_at": Research.now() - 5}}
	_expect(Research.ready(rdy) and bool((load("res://hub.gd") as GDScript).call("home_marks", rdy).ResearchButton), "research: a node to collect lights the Lab's red dot on Home")
	for src in ["res://research_badge.gd", "res://goals.gd"]:
		var code := FileAccess.get_file_as_string(src)
		_expect(code.find("is done: collect") < 0 and code.find("\"Research is done\"") < 0 and code.find("(\"DONE\" if left == 0") < 0, "research: %s words a node to collect as ready, not done" % src)

# CARD BOOK: A RECIPE'S PIECE TAKES YOU TO THAT CARD (Rudy's phone notes 2026-12-04, item 2): in a card's own sheet the
# pieces of a recipe are buttons (Go_<id>); a tap closes the sheet, turns the book to the card's sub-tab, rings its
# tile (JumpRing) and then opens its own sheet. The evolution itself, the card being looked at and another hero's card
# never answer; the Evolutions tab's rows still open the evolution; jump_to is the hook the card deck will use.
func _check_card_jump() -> void:
	var keep := Progress.read()
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	await process_frame
	var book := HeroCards.show(host, "rook", Progress.read())
	await process_frame
	var ctx: Dictionary = book.get_meta("ctx")
	var r := HeroCards.detail(host, "storm_volley", ctx)
	var sheet: Control = r.layer
	_expect(sheet.find_child("Go_burst_fire", true, false) != null and sheet.find_child("Go_rapid_pulse", true, false) != null, "card jump: both pieces of Storm Volley's recipe are buttons")
	_expect(sheet.find_child("Go_storm_volley", true, false) == null, "card jump: the evolution in its own sheet is not a button")
	var other := Cards.hero_card("frost")
	_expect(other != "" and not HeroCards.in_book(other, "rook") and not HeroCards.jump_to(book, other), "card jump: another hero's card is not in his book and is no jump")
	for f in HeroCards.evolutions("rook"):
		for p in Cards.FUSIONS[f].parts:
			_expect(HeroCards.in_book(String(p), "rook"), "card jump: every piece of his evolutions is in his book (%s in %s)" % [String(p), String(f)])
	# a tap on B: the sheet goes, the book is on Offence with the ring on the tile, then the card's sheet opens
	await process_frame
	(sheet.find_child("Go_rapid_pulse", true, false) as Button).pressed.emit()
	await process_frame
	await process_frame
	await process_frame
	var k_off := Cards.KIND_ORDER.find(Cards.kind_of("rapid_pulse"))
	_expect(int(book.get_meta("tab", -1)) == k_off, "card jump: the book turned to the card's sub-tab (%d, wanted %d)" % [int(book.get_meta("tab", -1)), k_off])
	var tile := book.find_child("Tile_rapid_pulse", true, false) as Control
	_expect(tile != null and tile.get_node_or_null("JumpRing") != null, "card jump: the card's tile wears the ring")
	_expect(not is_instance_valid(sheet) or sheet.has_meta("closing"), "card jump: the evolution's sheet closed")
	await create_timer(HeroCards.JUMP_OPEN_S + 0.25).timeout
	var top := host.get_child(host.get_child_count() - 1) as Control
	_expect(top != book and HeroCards._find_label(top, String(Cards.def("rapid_pulse").name)) != null, "card jump: the card's own sheet opened after the ring")
	# from that card's EVOLVES row: its partner and the evolution answer, the card itself does not
	_expect(top.find_child("Go_burst_fire", true, false) != null and top.find_child("Go_storm_volley", true, false) != null and top.find_child("Go_rapid_pulse", true, false) == null, "card jump: a plain card's Evolves row: partner and evolution are buttons, the card itself not")
	UIKit.close_sheet(top)
	# his signature: its hero card lands on the Hero tab
	var sig := HeroCards.detail(host, "sig_rook", ctx)
	await process_frame   # (a finger comes a frame later at the soonest: a sheet freed in the frame it was made trips its own deferred fit)
	var hc := Cards.hero_card("rook")
	var go_h := (sig.layer as Control).find_child("Go_" + hc, true, false) as Button
	_expect(go_h != null, "card jump: the signature's hero card is a button")
	if go_h != null:
		go_h.pressed.emit()
		await process_frame
		await process_frame
		await process_frame
		_expect(int(book.get_meta("tab", -1)) == Cards.KIND_ORDER.find("hero"), "card jump: the hero card lands on the Hero tab")
	# a base card (the hook as the deck will call it): the Base tab, the ring, then on_land gets the sheet
	var bids := HeroCards.of_kind("base", "rook")
	if not bids.is_empty():
		var landed := [null]
		_expect(HeroCards.jump_to(book, String(bids[0]), func(d: Dictionary) -> void: landed[0] = d.layer), "card jump: jump_to a base card")
		await process_frame
		await process_frame
		await process_frame
		_expect(int(book.get_meta("tab", -1)) == Cards.KIND_ORDER.find("base"), "card jump: a base card lands on the Base tab")
		var bt := book.find_child("Tile_" + String(bids[0]), true, false) as Control
		_expect(bt != null and bt.get_node_or_null("JumpRing") != null, "card jump: the base card's tile wears the ring")
		await create_timer(HeroCards.JUMP_OPEN_S + 0.25).timeout
		_expect(landed[0] is Control and is_instance_valid(landed[0]), "card jump: on_land gets the card's sheet")
	# the Evolutions tab's rows open the evolution itself: no piece buttons there
	(book.get_meta("pick_tab") as Callable).call(Cards.KIND_ORDER.find("evo"))
	await process_frame
	var bodyc := book.get_meta("body") as Control
	_expect(bodyc.find_child("Recipe_storm_volley", true, false) != null and bodyc.find_child("Go_*", true, false) == null, "card jump: the Evolutions tab's rows stay whole (no piece buttons)")
	# the recipe pieces press like every other button of the book (UIKit.press_fx: sound, haptic, held-back squeeze)
	for c in host.get_children():   # (the base card's landed sheet is still open)
		if String(c.name).begins_with("CardDetail"):
			UIKit.close_sheet(c)
	await create_timer(0.5).timeout
	var r2 :=HeroCards.detail(host, "storm_volley", ctx)
	await process_frame
	var go2 := (r2.layer as Control).find_child("Go_rapid_pulse", true, false) as Button
	_expect(go2 != null and go2.has_meta("press_fx") and go2.find_child("Lit", false, false) != null, "card jump: a recipe piece has the house press (press_fx) and its lit edge")
	# a tap on the ringed tile while the ring waits: his sheet opens, the landing does not open a second one on top
	if go2 != null:
		go2.pressed.emit()
		await process_frame
		await process_frame
		await process_frame
		var rt := book.find_child("Tile_rapid_pulse", true, false) as Button
		_expect(rt != null and rt.get_node_or_null("JumpRing") != null, "card jump: (second jump) the tile wears the ring")
		if rt != null:
			rt.pressed.emit()
		await create_timer(HeroCards.JUMP_OPEN_S + 0.25).timeout
		var open_n := 0
		for c in host.get_children():
			if String(c.name).begins_with("CardDetail") and not c.has_meta("closing") and not c.is_queued_for_deletion():
				open_n += 1
		_expect(open_n == 1, "card jump: a tap on the ringed tile in the wait opens one sheet, not two (%d open)" % open_n)
		for c in host.get_children():
			if String(c.name).begins_with("CardDetail"):
				UIKit.close_sheet(c)
	# the book closed while the ring waits: the landing simply ends (the book is held weakly: no freed object in typed calls)
	await create_timer(0.5).timeout
	var r3 := HeroCards.detail(host, "storm_volley", ctx)
	await process_frame
	var go3 := (r3.layer as Control).find_child("Go_rapid_pulse", true, false) as Button
	if go3 != null:
		go3.pressed.emit()
		await process_frame
		book.queue_free()
		await create_timer(HeroCards.JUMP_OPEN_S + 0.35).timeout
		var late := 0
		for c in host.get_children():
			if String(c.name).begins_with("CardDetail") and not c.has_meta("closing") and not c.is_queued_for_deletion():
				late += 1
		_expect(late == 0, "card jump: a book closed in the wait opens no sheet (%d open)" % late)
	host.queue_free()
	await process_frame
	Progress.write(keep)
# PHONE NOTES 3 AND 6 (2026-12-04): the Core tab is about the Core Pulse alone, in one wording; a row of sub-tabs with
# no pager of its own moves with a sideways swipe over the page under it, and a touch whose lift was lost lets go
func _sw_ev_down(p: Vector2) -> void:
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = true
	mb.position = p
	mb.global_position = p
	mb.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(mb, true)   # (canvas units, as the page reads them)

func _sw_ev_move(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = p
	mm.global_position = p
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(mm, true)

func _sw_ev_up(p: Vector2) -> void:
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = false
	mb.position = p
	mb.global_position = p
	root.push_input(mb, true)

func _check_core_tab_and_subswipe() -> void:
	# 3. the words
	var bw: Dictionary = (preload("res://battle.gd") as Script).get_script_constant_map()
	_expect(Base.power_name("") == Base.PLAIN and Base.PLAIN == "Plain pulse", "core tab: an empty pod 1 is a 'Plain pulse' everywhere (no 'Plain wall' / 'No shape')")
	_expect(Base.extra_text("repair_bay") == "+ Patch-Up: mends 8% of the hull", "core tab: pod 1's extra reads '+ Name: what it does' (%s)" % Base.extra_text("repair_bay"))
	_expect(not String(Base.LINE.medbay).to_lower().contains("patch"), "core tab: 'Patch-Up' is only the Repair Bay's extra (Med Bay: %s)" % String(Base.LINE.medbay))
	_expect(is_equal_approx(float(Base.PULSE_SAFE_S), float(bw.PULSE_T)), "core tab: 'Base safe %d s' = battle.gd PULSE_T" % Base.PULSE_SAFE_S)
	var bt := FileAccess.get_file_as_string("res://base_tab.gd")
	_expect(not bt.contains("func _shape_sheet") and not bt.contains("MOVE TO POD 1"), "core tab: 'Change shape' and its MOVE TO POD 1 sheet are gone")
	# (2026-12-05, Rudy: the Core tab itself is gone; its pulse is one row on Loadout: _check_pn5b_base_sets)
	_expect(not bt.contains("func _core(") and bt.substr(bt.find("func _loadout("), 4000).contains("_lab_tile(data)") and bt.substr(bt.find("func _loadout("), 4000).contains("_pulse_row(data, b)"), "core tab: gone; Loadout holds the Core Pulse row and, at its foot, the lab tile")
	# 6. the sub-tab swipe, through the viewport's input (mouse events, as the PC and the phone's emulation send)
	var host := Control.new()
	host.position = Vector2.ZERO
	host.size = Vector2(480, 800)
	root.add_child(host)
	var col := VBoxContainer.new()
	col.position = Vector2.ZERO
	col.size = Vector2(480, 800)
	host.add_child(col)
	var picked: Array = []
	var strip := UIKit.sub_tabs(["A", "B", "C"], 0, func(i: int): picked.append(i)) as TabStrip
	col.add_child(strip)
	var body := Control.new()
	body.custom_minimum_size = Vector2(480, 600)
	col.add_child(body)
	await process_frame
	await process_frame
	var at := Vector2(240, 400)
	_sw_ev_down(at)
	for k in 8:
		_sw_ev_move(at + Vector2(-30.0 * float(k + 1), 2.0))
	var mid := body.position.x
	var mid_pick := picked.duplicate()
	_sw_ev_up(at + Vector2(-240.0, 2.0))
	var vw := root.get_visible_rect().size.x   # (the incoming body waits one screen width to the side)
	_expect(mid_pick == [1] and absf(mid - (vw - 240.0)) < 40.0 and Gesture.owner() == null, "sub-tab swipe: the next sub-tab opens as the swipe starts and its body comes in beside the old page, with the finger (x %.0f at -240, width %.0f; picks %s); the row lets the touch go on the lift" % [mid, vw, str(mid_pick)])
	await create_timer(1.2).timeout
	_expect(picked == [1] and strip.current == 1 and absf(body.position.x) < 0.5 and not body.has_meta("sub_slide"), "sub-tab swipe: a swipe left opens the next sub-tab (the page's own pick) and its body rests at its place (%s, x %.1f)" % [str(picked), body.position.x])
	# a vertical drag is not the row's
	_sw_ev_down(at)
	for k in 8:
		_sw_ev_move(at + Vector2(3.0, -30.0 * float(k + 1)))
	_sw_ev_up(at + Vector2(3.0, -240.0))
	await create_timer(0.5).timeout
	_expect(picked == [1] and absf(body.position.x) < 0.5, "sub-tab swipe: a vertical drag changes no sub-tab")
	# (review 2026-12-04) with a mouse, moves with no button held never start a swipe (a lift a sideways list took)
	_sw_ev_down(at)
	for k in 6:
		var hm := InputEventMouseMotion.new()
		hm.position = at + Vector2(-20.0 * float(k + 1), 0.0)
		hm.global_position = hm.position
		hm.button_mask = 0
		root.push_input(hm, true)
	_expect(picked == [1] and not Gesture.owned_by(strip) and absf(body.position.x) < 0.5 and not strip._sw_down, "sub-tab swipe: a mouse moving with no button held starts nothing")
	_sw_ev_up(at)
	# a short slow drag springs back (the finger rested before the lift: no speed; the events here all come in one frame)
	_sw_ev_down(at)
	for k in 4:
		_sw_ev_move(at + Vector2(-15.0 * float(k + 1), 0.0))
	strip._sw_vt.reset()
	_sw_ev_up(at + Vector2(-60.0, 0.0))
	await create_timer(0.8).timeout
	_expect(picked == [1, 2, 1] and strip.current == 1 and absf(body.position.x) < 0.5, "sub-tab swipe: a short slow drag springs back (the first sub-tab opens again under its picture: %s)" % str(picked))
	# the lift is lost (an event handled on the way): when the last finger is up the row lets go anyway
	_sw_ev_down(at)
	for k in 9:
		_sw_ev_move(at + Vector2(30.0 * float(k + 1), 0.0))
	_expect(Gesture.owned_by(strip) and absf(body.position.x) > 50.0, "(the row holds the touch mid-swipe)")
	Gesture.touch_ended()
	await create_timer(1.2).timeout
	_expect(not Gesture.owned_by(strip) and picked == [1, 2, 1, 0] and strip.current == 0 and absf(body.position.x) < 0.5, "sub-tab swipe: a lost lift does not freeze it: the row lets go and the swipe finishes (%s)" % str(picked))
	_sw_ev_up(at)   # (the stray lift that comes after does nothing)
	host.queue_free()
	# the top tabs: a pager whose lift was lost settles on a page
	var ph := Control.new()
	ph.size = Vector2(480, 600)
	ph.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (as a page's boxes: the hover is a page inside the pager)
	root.add_child(ph)
	var pg := TabPager.new()
	pg.fit_height = false
	pg.position = Vector2(0, 0)
	pg.size = Vector2(480, 600)
	ph.add_child(pg)
	var pa := Control.new()
	var pb := Control.new()
	pg.add_page(0, pa)
	pg.add_page(1, pb)
	# (review 2026-12-04) a row on a page of the top tabs hit-tests against ITS page, never the whole pager: a
	# neighbouring page's row, off screen while the pager settles, must not take a swipe meant for the page on show
	var pbox := VBoxContainer.new()
	pb.add_child(pbox)
	var prow := UIKit.sub_tabs(["A", "B"], 0, func(_i: int): pass) as TabStrip
	pbox.add_child(prow)
	_expect(prow._sw_page_of() == pb, "sub-tab swipe: a row's page is its own page of the top tabs, not the pager")
	pg.show_now(0)
	await process_frame
	await process_frame
	_sw_ev_move(Vector2(240, 300))   # (the GUI's hover is here first, as a finger's first small move puts it)
	_sw_ev_down(Vector2(240, 300))
	_sw_ev_move(Vector2(238, 300))
	for k in 6:
		_sw_ev_move(Vector2(240.0 - 40.0 * float(k + 1), 300))
	var held := Gesture.owned_by(pg) and pg.pos > 0.1
	Gesture.touch_ended()
	await create_timer(1.0).timeout
	_expect(held and not Gesture.owned_by(pg) and absf(pg.pos - roundf(pg.pos)) < 0.01, "top tabs: a lost lift does not leave the pages between two (pos %.2f)" % pg.pos)
	_sw_ev_up(Vector2(0, 300))
	ph.queue_free()
	await process_frame
# HOME'S FAR FIGHT (Rudy's phone notes 2026-12-04, item 4: "the hero sometimes freezes; sometimes he shoots with no
# enemies on screen, the shots fly into space or hit an invisible wall"). The long version: tools/dev/home_afk_probe.gd.
func _check_home_afk() -> void:
	var w = load("res://afk_wallpaper.gd").new()   # (by path: a class name here would compile it before the autoloads exist)
	w.size = Vector2(480, 1040)
	root.add_child(w)
	await process_frame
	w.call("_layout")
	var own_top: float = w.fly_top
	w.fly_top = 999.0   # hub writes its screen numbers every frame, after the fight has stepped
	w.fly_bottom = 5.0
	_expect(is_equal_approx(w.fly_top, own_top) and w.fly_bottom > w.fly_top, "home afk: the far fight keeps its own band (hub's screen numbers do not move where bugs fade in)")
	var stop: float = w.call("_screen_top")   # (the screen's top edge in the far fight's space)
	_expect(is_equal_approx(w.shot_alpha(Vector2(240, w.fly_top - 64.0)), 1.0) and w.shot_alpha(Vector2(240, w.fly_top - 300.0)) > 0.8 and w.shot_alpha(Vector2(240, stop + 4.0)) >= 0.55 and w.shot_alpha(Vector2(240, stop - 60.0)) == 0.0, "home afk: a missed shot flies on off the top of the screen (no line in the sky where it stops)")
	# 60 s of the fight: he fires only at a bug on screen, keeps moving, and the sky is rarely empty
	var blind := 0
	var still := 0
	var empty := 0
	var shots := 0
	var last: Vector2 = w.get("_soldier")
	for i in 3600:
		var seen := 0
		for e: Dictionary in w.get("_enemies"):
			if w.on_screen(e) and float(e.get("inc", 0.0)) < float(e.hp) - 0.01:
				seen += 1
		var n0: int = int(w.get("_shot_n"))
		w.call("_run", 1.0 / 60.0)
		var fired: int = int(w.get("_shot_n")) - n0
		shots += fired
		if fired > 0 and seen == 0:
			blind += 1
		var p: Vector2 = w.get("_soldier")
		if p == last:
			still += 1
		last = p
		if i % 60 == 0 and seen == 0 and (w.get("_enemies") as Array).filter(func(e: Dictionary) -> bool: return w.on_screen(e)).is_empty():
			empty += 1
	_expect(blind == 0 and shots > 100, "home afk: he fires only at a bug on screen that his shots in the air do not already finish (%d shots, %d blind)" % [shots, blind])
	_expect(still == 0, "home afk: the hero never stands still (%d still frames in 60 s)" % still)
	_expect(empty <= 6, "home afk: bugs keep coming, the sky is rarely empty (%d of 60 s)" % empty)
	# past 20 s without a touch it goes on CALM (held to 30 a second), it does not park
	var mo: Node = root.get_node_or_null("Motion")
	if mo != null and bool(mo.call("_ambient_may_run")):
		var tt: float = mo.get("_touch_t")
		mo.set("_touch_t", float(mo.get("_now")) - 100.0)
		for a: Dictionary in mo.get("_ambient"):   # (it was registered a moment ago: born long ago too)
			if int(a["id"]) == w.get_instance_id():
				a["born"] = float(mo.get("_now")) - 100.0
		var p0: Vector2 = w.get("_soldier")
		mo.call("_step_ambient", 1.0 / 30.0)
		mo.call("_step_ambient", 1.0 / 30.0)
		_expect(int(mo.call("calm_running")) >= 1 and w.get("_soldier") != p0, "home afk: 20 s after the last touch the far fight goes on, calm (it used to park: the hero froze)")
		mo.set("_still", 2.0)
		mo.call("apply_policy")
		_expect(Engine.max_fps == Perf.REST_FPS and not OS.low_processor_usage_mode, "home afk: while it runs calm the screen is held to %d a second (now %d)" % [Perf.REST_FPS, Engine.max_fps])
		w.visible = false
		mo.call("_step_ambient", 1.0 / 30.0)
		_expect(int(mo.call("calm_running")) == 0 and (w.get("_bullets") as Array).is_empty(), "home afk: covered by a page it parks (no shots left in the air)")
		mo.set("_touch_t", tt)
		mo.set("_still", 0.0)
		mo.call("apply_policy")
	w.queue_free()
	await process_frame
	# a 16:9 phone and a 16:10 tablet: the bugs fade in under the stage block, not over its NEXT / ASCEND rows
	for h: float in [854.0, 768.0, 1040.0]:
		var ws = load("res://afk_wallpaper.gd").new()
		ws.size = Vector2(480, h)
		root.add_child(ws)
		ws.menu_floor = 395.0
		ws.call("_layout")
		var far: Node2D = ws.get("_far")
		var fade_screen: float = far.position.y + (float(ws.fly_top) - float(load("res://afk_wallpaper.gd").get("FADE_FROM"))) * far.scale.y
		_expect(fade_screen >= 395.0 + 5.0 and float(ws.fly_bottom) - float(ws.fly_top) >= 150.0, "home afk: at 480x%d bugs start to fade in under the stage block (screen y %d, block ends at 395)" % [int(h), int(fade_screen)])
		ws.queue_free()
	# battery saver / Remove animations: no ambient steps, only the still placement; no shot, flash or cone hangs
	if mo != null:
		var off: bool = mo.get("ambient_off")
		mo.set("ambient_off", true)
		var w2 = load("res://afk_wallpaper.gd").new()
		w2.size = Vector2(480, 1040)
		root.add_child(w2)
		for k in 4:
			await process_frame
		w2.menu_floor = 395.0
		for k in 3:
			await process_frame
		var far2: Node2D = w2.get("_far")
		var high := 9999.0
		for e: Dictionary in w2.get("_enemies"):
			high = minf(high, far2.position.y + float((e.pos as Vector2).y) * far2.scale.y)
		_expect(int(w2.get("_shot_n")) == 0 and (w2.get("_bullets") as Array).is_empty() and float(w2.get("_flash")) == 0.0 and float(w2.get("_fire_t")) >= 0.16,
			"home afk: in battery saver the still Home has no shot, flash or cone frozen at the barrel (shots %d, flash %.2f)" % [int(w2.get("_shot_n")), float(w2.get("_flash"))])
		_expect((w2.get("_enemies") as Array).size() >= 3 and high > 395.0, "home afk: in battery saver the still Home shows its bugs under the stage block (highest at screen y %d)" % int(high))
		mo.set("ambient_off", off)
		w2.queue_free()
		await process_frame
# PHONE NOTES 4 DEC, ITEMS 5 AND 7 (the Heroes page): tapping locked heroes leaves ONE white "looking at" edge (every
# face redraws on a tap, not only the tapped one), no button on the page takes focus (the engine's pale focus box),
# and the Forge is the page's fourth tab (built inside it, no scene of its own, its notes on the page)
func _check_heroes_roster_and_forge_tab() -> void:
	var keep := Progress.read()
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "crystals": 0, "pilot_xp": 0,
		"parts": {"alloy": 60, "cell": 12}, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 20}, "tiers": {"rook": 2}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	gp._all_heroes()   # (HEROES PAGE, CHANGE: every hero is in the All heroes drawer; the left column holds his own)
	await process_frame
	var faces: Array = gp.get("_grid_faces")
	var drawn: Array = []
	for i in faces.size():
		drawn.append(0)
		var at := i
		(faces[i] as Button).draw.connect(func() -> void: drawn[at] = int(drawn[at]) + 1)
	var locked: Array = []
	for hid in Heroes.ORDER:
		if not Heroes.owned(Heroes.read(s), String(hid)):
			locked.append(String(hid))
	var a_i := Heroes.ORDER.find(locked[0])
	gp._tap_hero(String(locked[0]))
	await process_frame
	for i in drawn.size():
		drawn[i] = 0
	gp._tap_hero(String(locked[1]))
	await process_frame
	gp._tap_hero(String(locked[2]))
	await process_frame
	_expect(faces.size() == Heroes.list().size() and int(drawn[a_i]) >= 1 and String(gp.get("_view_id")) == String(locked[2]), "Heroes: a tap on a locked hero redraws the face looked at before (its white edge goes; %d)" % int(drawn[a_i]))
	var focusable: Array = []
	for b in gp.find_children("*", "BaseButton", true, false):
		if (b as BaseButton).focus_mode != Control.FOCUS_NONE:
			focusable.append(String(b.name))
	_expect(focusable.is_empty(), "Heroes: no button on the page takes focus (no engine focus box): %s" % str(focusable.slice(0, 5)))
	var ts := gp.get("_tabs_row") as TabStrip
	var pg := gp.get("_pager") as TabPager
	_expect(ts != null and ts.cell_of(3) >= 0 and pg != null and pg.has_tab(3), "Heroes: the Forge is a page of the Heroes pager")
	if ts != null and pg != null and pg.has_tab(3):
		ts.tap(3)
		await process_frame
		await process_frame
		var fg: Control = gp.get("_forge")
		_expect(fg != null and is_instance_valid(fg) and bool(fg.get("embedded")) and pg.page_of(3).is_ancestor_of(fg) and gp.is_inside_tree(), "Heroes: the Forge tab builds the Forge inside the page (no scene change)")
		if fg != null and is_instance_valid(fg):
			_expect(_gold_buttons(fg).size() == 1, "Heroes > Forge: one gold button (%d)" % _gold_buttons(fg).size())
			var nb := 0
			for b in fg.find_children("*", "BaseButton", true, false):
				if (b as BaseButton).focus_mode != Control.FOCUS_NONE:
					nb += 1
			_expect(nb == 0, "Heroes > Forge: no button takes focus (%d)" % nb)
			fg.call("_toast", "test")
			_expect(gp.get_node_or_null("Toast") != null, "Heroes > Forge: its note shows on the Heroes page (the sliding pager clips)")
			var sv := Progress.read()
			sv["coins"] = 41000
			Progress.write(sv)
			fg.emit_signal("saved")
			_expect(int(gp.get("coins")) == 41000 and bool(gp.get("_hero_stale")), "Heroes > Forge: what the Forge writes reaches the page's wallet at once, and the Hero page when next shown")
			pg.show_now(0)   # (the slide's end, at once: the pager hides every page but the one on show)
			gp._show_page(0)
			await process_frame
			await process_frame
			var box: Control = fg.get("_box")
			_expect(not fg.is_visible_in_tree() and box != null and not box.is_processing(), "Heroes > Forge: off screen, the forge machine stops redrawing every frame (shown %s, processing %s)" % [str(fg.is_visible_in_tree()), str(box != null and box.is_processing())])
			pg.show_now(3)
			await process_frame
			_expect(box != null and box.is_processing(), "Heroes > Forge: back on show, the machine runs again")
	gp.queue_free()
	await process_frame
	var src := FileAccess.get_file_as_string("res://gear.gd")
	_expect(not src.contains("\"res://forge.tscn\""), "Heroes: the Forge tab no longer jumps to forge.tscn")
	_expect(String(Sources.GO_MERGE.get("tab", "")) == "NavGear" and int(Sources.GO_CRAFT.meta.gear_page) == 3, "Sources: 'Forge' lines open the Heroes page on its Forge tab")
	Progress.write(keep)

# LEVELS INSIDE NODES, review fixes (2026-12-04): the number under a node is its WHOLE gain whether it is open,
# part-way or done (a next-level number in the same spot read as the node's total; each level's gain is on the
# bench), and the level pips show at every zoom, never under PIP_R_MIN on screen, so a part-way node is seen on the
# 0.35x overview too
func _check_research_levels_review() -> void:
	var RP = load("res://research_page.gd")
	var pg: Control = RP.new()
	var now := Research.now()
	pg.set("_r", Research.read({"stage_unlocked": 30, "research_tree": {"done": ["R", "D1", "X1"], "lv": {"W1": 2}, "active": "", "done_at": now}}))
	for id in ["W1", "D1", "D2"]:
		var want := Research.gain_pct(float(Research.node_gain(String(id)).amt))
		var got := String(pg.call("_gain_short", id))
		_expect(got == want, "levels review: under %s the whole gain %s (%s)" % [id, want, got])
	var rr: Dictionary = pg.get("_r")
	_expect(Research.levels_done(rr, "W1") == 2 and String(pg.call("_gain_short", "W1")) != Research.gain_pct(Research.level_gain("W1", 3)), "levels review: a part-way node does not show its next level's gain")
	pg.free()
	_expect(float(RP.PIP_R_MIN) >= 3.0 and float(RP.PIP_R) * 0.75 >= 3.5 and float(RP.PIP_R) * 0.35 < float(RP.PIP_R_MIN), "levels review: a pip at least 6 px across on the overview, 7 px at 0.75x")
	var code := FileAccess.get_file_as_string("res://research_page.gd")
	_expect(code.find("st != \"dark\" and r >= ") < 0, "levels review: the pips are not hidden when zoomed out")

# ==== FEWER DAILY CHORES + WEEKLY TRACK (LONGEVITY-MAP.md item 7, REVIEW-fz-chores.md) ====
# Patrol fills with two collects a day and pays the old three-collect day; the Daily Pack and the spin sit with the
# daily sale (Supplies > Today, one red dot); the weekly track counts from any day, pays a ladder, rides the Daily dot.
func _check_fz_chores() -> void:
	var keep := Progress.read()
	var dev0: bool = DevTools.on
	DevTools.on = false
	# --- Patrol: two collects, the same best day
	var h := 3600.0
	var old_best := 3.0 * (2.0 * h + 2.0 * h * 0.5)   # the old rule: three collects 4 h apart (full 2 h, half to 6 h)
	var new_best := 2.0 * Patrol._full_speed_s(0.0, 6.0 * h)
	_expect(absf(new_best - old_best) < 1.0 and absf(Patrol.DAY_WORTH_S - old_best) < 1.0, "chores: Patrol's day holds the old best day (%.1f h; two collects 6 h apart %.1f h)" % [old_best / h, new_best / h])
	_expect(Patrol._full_speed_s(0.0, Patrol.CAP_S) >= 4.5 * h and Patrol.CAP_S >= 0.5 * Patrol.DAY_CAP_S, "chores: Patrol's store holds half a day; one collect pays at least the old full store")
	var now := Time.get_unix_time_from_system()
	var ps := {"stage_unlocked": 20, "patrol": {"stage": 19, "since": now - 6.0 * h, "stored_s": 0.0, "store": {}, "day": Patrol.today(), "day_s": 0.0, "day_claims": 0}}
	var c1 := Patrol.claim(ps)
	ps.patrol["since"] = float(ps.patrol.since) - 6.0 * h
	var c2 := Patrol.claim(ps)
	ps.patrol["since"] = float(ps.patrol.since) - 6.0 * h
	var c3 := Patrol.claim(ps)
	_expect(not c1.is_empty() and not c2.is_empty() and c3.is_empty(), "chores: two Patrol collects 6 h apart fill the day; a third finds nothing new (collects are not counted: pn5b)")
	# --- the week turns on Monday (posmod(day, 7) == 4 is a Monday: promotion.gd)
	var wk := Progress.week()
	_expect(posmod(wk * 7 - 3, 7) == 4 and Progress.week_left_s() > 0 and Progress.week_left_s() <= 7 * 86400, "chores: the week starts on Monday 00:00 UTC and ends within seven days")
	# --- the weekly track
	_expect(Progress.weekly({"stage_unlocked": Progress.WEEKLY_FROM - 1}).is_empty(), "chores: no weekly goals before the first boss is beaten")
	var ws := {"stage_unlocked": 12, "coins": 0, "crystals": 0, "stats": {"kills": 5000.0, "stages": 40.0}}
	var goals := Progress.weekly(ws)
	_expect(goals.size() == Progress.WEEKLY.size() and goals.size() == 10 and Progress.weekly_ready(ws) == 0, "chores: %d weekly goals, counted from the week's start (old kills do not count)" % goals.size())
	ws.stats["kills"] = 5000.0 + 1000.0
	ws.stats["stages"] = 40.0 + 10.0
	_expect(Progress.weekly_ready(ws) == 2 and bool(Progress.attention(ws).quests_tabs[0]) and Progress.has_claimable(ws), "chores: done weekly goals light the Daily tab's dot (the same one, no new dot)")
	_expect(Progress.attention(ws).keys().size() == Progress.attention({"stage_unlocked": 3}).keys().size() and Array(Progress.attention(ws).quests_tabs).size() == 5, "chores: no new red-dot key")
	var paid1 := Progress.claim_weekly_in(ws, "w_kill800")
	var c_after1 := int(ws.coins)
	var paid2 := Progress.claim_weekly_in(ws, "w_win10")
	var step1: Dictionary = Progress.WEEKLY_LADDER[0].reward
	_expect(paid1.is_empty() and paid2 == step1 and int(ws.coins) == c_after1 + int(Progress.WEEKLY[1].reward.coins) + int(step1.get("coins", 0)) and int(ws.crystals) == int(step1.get("crystals", 0)), "chores: a goal pays its reward, the second claim also pays the ladder's first step (%s)" % str(paid2))
	_expect(Progress.claim_weekly_in(ws, "w_win10").is_empty() and Progress.weekly_claimed_n(ws) == 2 and Progress.weekly_step(2) == 1, "chores: a goal claims once")
	ws.weekly["week"] = Progress.week() + 1   # a phone clock set back a week: nothing rolls (and pays) again
	_expect(Progress.weekly_claimed_n(ws) == 2 and Progress.weekly(ws).size() == Progress.WEEKLY.size() and Array(ws.weekly.claimed).size() == 2, "chores: a clock set back does not reset the week")
	ws.weekly["week"] = Progress.week() - 1   # last week's record: a new week starts from today's numbers
	_expect(Progress.weekly_ready(ws) == 0 and Progress.weekly_claimed_n(ws) == 0, "chores: a new week starts fresh")
	var lsum := 0
	for lstep in Progress.WEEKLY_LADDER:
		lsum += int(Dictionary(lstep.reward).get("crystals", 0))
	_expect(int(Progress.WEEKLY_LADDER[-1].at) == Progress.WEEKLY.size() and lsum > 0 and lsum <= 30, "chores: the ladder's last step is every goal; %d crystals a week at most" % lsum)
	# --- a daily claim counts toward "Finish 14 daily quests"
	var dq := {"stage_unlocked": 12}
	var dms := Progress.daily(dq)
	Progress.weekly(dq)
	var first_id := String(dms[0].def.id)
	dq.daily.base[String(dms[0].def.stat)] = Progress.stat(dq, String(dms[0].def.stat)) - float(dms[0].def.goal)
	Progress.write(dq)
	var dq2 := Progress.claim_daily(first_id)
	var wq: Dictionary = {}
	for m in Progress.weekly(dq2):
		if String(m.def.id) == "w_daily14":
			wq = m
	_expect(not wq.is_empty() and float(wq.progress) == 1.0, "chores: a daily quest claimed moves the weekly goal (%s)" % str(wq.get("progress", -1)))
	# --- the Store: the Daily Pack and the spin under Supplies > Today, one dot there, no Daily under Offers
	var STORE = load("res://store.gd")
	var s := {"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 500, "hints_on": false, "tips": ["calendar"],
		"attend": {"day": 4, "last": Progress.today()}, "month": {"n": 13, "owed": []}, "store_free": {"chest_u": int(STORE.now_s()), "pack_weekly": int(STORE.now_s()), "pack_monthly": int(STORE.now_s())}}
	_expect(bool(STORE.today_free(s)), "chores: a fresh day's free pack and spin light Supplies")
	Progress.write(s)
	root.set_meta("store_tab", 2)
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	for i in 6:
		await process_frame
	var page: VBoxContainer = st.get("_page")
	var heads: Array = []
	for c in page.get_children():
		if String(c.name).begins_with("Head"):
			heads.append(String(c.name))
	var tf := page.get_node_or_null("TodayFree")
	# (7 Dec store: Today holds the Daily Pack FIRST, then the spin, then the deals, in one grid)
	_expect(not heads.is_empty() and String(heads[0]) == "HeadSale" and tf != null and tf.get_child_count() >= 2 and String(tf.get_child(0).name) == "Pack_daily" and String(tf.get_child(1).name) == "DailySpin" and tf.get_index() > page.get_node("HeadSale").get_index(), "chores: Supplies opens on Today: the Daily Pack first, then the Daily Spin (%s)" % str(heads))
	_expect(page.find_child("SaleClock", true, false) != null and _gold_buttons(page).size() <= 1, "chores: the daily sale is in the same section; one gold thing")
	var tabs_row: HBoxContainer = st.get("_tabs_row")
	var sup_b := UIKit.tab_button(tabs_row, 1)
	var store_b := UIKit.tab_button(tabs_row, 0)
	_expect(int(st.get("tab")) == 1 and sup_b != null and sup_b.get_node_or_null("Dot") != null and store_b.get_node_or_null("Dot") == null, "chores: one red dot for the day's pack and spin, on Supplies")
	st.queue_free()
	await process_frame
	# --- Quests: Daily > Today | Week from stage 6, the ladder on Week
	var qsv := {"stage_unlocked": 12, "hints_on": false, "stats": {"kills": 0.0}}
	Progress.write(qsv)
	var qp: Control = (load("res://quests.tscn") as PackedScene).instantiate()
	root.add_child(qp)
	for i in 3:
		await process_frame
	var lst: VBoxContainer = qp.get("_list")
	_expect(lst.get_node_or_null("DailySubs") != null, "chores: the Daily tab has Today | Week sub-tabs once the week is open")
	qp.call("_dbg_sub", "week")
	for i in 2:
		await process_frame
	lst = qp.get("_list")
	_expect(lst.find_child("WeekLadder", true, false) != null and _gold_buttons(lst).size() <= 1, "chores: Week shows the prize ladder; one gold thing at most")
	qp.queue_free()
	await process_frame
	Progress.write({"stage_unlocked": 3, "hints_on": false})
	var qp2: Control = (load("res://quests.tscn") as PackedScene).instantiate()
	root.add_child(qp2)
	for i in 3:
		await process_frame
	_expect((qp2.get("_list") as VBoxContainer).get_node_or_null("DailySubs") == null, "chores: before the week opens the Daily tab is as it was")
	qp2.queue_free()
	await process_frame
	if root.has_meta("store_tab"):
		root.remove_meta("store_tab")
	DevTools.on = dev0
	Progress.write(keep)

# ==== THE WEEK TRACK (Rudy 2026-12-05: 10 weekly goals, 5 chests on a straight track; REVIEW-week-track.md) ====
# Ten goals (a goal whose page is shut swaps for its stand-in for the week), the week pays about what the six did,
# five chests at 2/4/6/8/10, an old six-goal week carried over without paying twice, the new counters, the look.
func _check_week_track() -> void:
	var keep := Progress.read()
	var dev0: bool = DevTools.on
	DevTools.on = false
	# --- ten goals; every one counts a stat the game keeps; the ones that need a page have a stand-in
	_expect(Progress.WEEKLY.size() == 10, "week: ten goals (%d)" % Progress.WEEKLY.size())
	var kept := ["kills", "cards", "seconds", "stages", "perfect", "bosses_any", "upgrades", "turret_upgrades", "merges", "chests", "daily_claimed", "mode_fights"]
	for m in Progress.weekly_defs():
		_expect(kept.has(String(m.stat)), "week: goal %s counts a stat the game keeps (%s)" % [String(m.id), String(m.stat)])
		_expect(not (m as Dictionary).has("needs") or ((m as Dictionary).has("alt") and Unlocks.UNLOCKS.has(String(m.needs))), "week: goal %s that needs a page has a stand-in" % String(m.id))
	var fresh := {"stage_unlocked": Progress.WEEKLY_FROM}
	var fids: Array = Progress.weekly(fresh).map(func(e: Dictionary) -> String: return String(e.def.id))
	var late := {"stage_unlocked": 30}
	var lids: Array = Progress.weekly(late).map(func(e: Dictionary) -> String: return String(e.def.id))
	_expect(fids.size() == 10 and fids.has("w_stars3") and fids.has("w_cards40") and not fids.has("w_modes3") and not fids.has("w_forge3"), "week: a player who just opened the week gets stand-ins for Modes and the Forge (%s)" % str(fids))
	_expect(lids.size() == 10 and lids.has("w_modes3") and lids.has("w_forge3") and not lids.has("w_stars3"), "week: a later player gets the Modes and Forge goals (%s)" % str(lids))
	for m in Progress.WEEKLY:
		if (m as Dictionary).has("needs"):
			var st := Unlocks.stage_of(String(m.needs))
			var fdef: Dictionary = Progress.weekly_def(String(fids[Progress.WEEKLY.find(m)]))
			_expect(st < Progress.WEEKLY_FROM or not fdef.has("needs"), "week: no goal at stage %d needs a shut page (%s)" % [Progress.WEEKLY_FROM, String(fdef.get("id", ""))])
	# --- totals: the week pays about what the six goals and three steps did (6 x 250 coins + 6 x 150 XP + the ladder)
	var coins := 0
	var xp := 0
	var cry := 0
	var keys := 0
	for m in Progress.WEEKLY:
		coins += int(m.reward.get("coins", 0))
		xp += int(m.reward.get("pilot_xp", 0))
	var ats: Array = []
	for stp in Progress.WEEKLY_LADDER:
		ats.append(int(stp.at))
		coins += int(stp.reward.get("coins", 0))
		cry += int(stp.reward.get("crystals", 0))
		keys += int(stp.reward.get("key_u", 0))
	_expect(ats == [2, 4, 6, 8, 10], "week: five chests at 2, 4, 6, 8 and 10 (%s)" % str(ats))
	_expect(absi(coins - 3600) <= 360 and absi(xp - 900) <= 90 and cry >= 20 and cry <= 30 and keys >= 2, "week: the total holds (coins %d of 3600, XP %d of 900, crystals %d of 20, Uncommon Keycards %d of 2)" % [coins, xp, cry, keys])
	# --- an old six-goal week (no "ids") mid-week: claims carried over under the new names, chests paid stay paid
	var old := {"stage_unlocked": 12, "coins": 0, "crystals": 0, "stats": {"kills": 3000.0, "stages": 30.0, "chests": 2.0, "turret_upgrades": 1.0},
		"weekly": {"week": Progress.week(), "base": {"kills": 1000.0, "stages": 10.0, "daily_claimed": 0.0, "bosses_any": 0.0, "seconds": 0.0, "upgrades": 0.0},
			"claimed": ["w_kill1000", "w_win12", "w_daily14", "w_boss4", "w_time60", "w_up10"], "paid": 3}}
	var ows := Progress.weekly(old)
	_expect(ows.size() == 10 and Progress.weekly_claimed_n(old) == 6 and Progress.weekly_paid(old) == 3 and Progress.weekly_ready(old) == 0, "week: an old week carries over: 10 goals, 6 claimed, 3 chests paid, nothing to claim again (%d ready)" % Progress.weekly_ready(old))
	_expect(Progress.claim_weekly_in(old, "w_kill800").is_empty() and int(old.coins) == 0, "week: an old claim is not paid again under its new name")
	var old20 := {"stage_unlocked": 12, "coins": 0, "stats": {"daily_claimed": 20.0},
		"weekly": {"week": Progress.week(), "base": {"daily_claimed": 0.0}, "claimed": ["w_daily20"], "paid": 0}}
	Progress.weekly(old20)
	_expect(Progress.claim_weekly_in(old20, "w_daily14").is_empty() and int(old20.coins) == 0 and Progress.weekly_claimed_n(old20) == 1, "week: the first track's 'w_daily20' claim carries over as 'w_daily14' (no pay twice)")
	old.stats["chests"] = 2.0 + 5.0   # the new goals count from the carry-over, not from the save's whole life
	old.stats["turret_upgrades"] = 1.0 + 3.0
	var p7 := Progress.claim_weekly_in(old, "w_pods5")
	var p8 := Progress.claim_weekly_in(old, "w_base3")
	_expect(p7.is_empty() and p8 == Dictionary(Progress.WEEKLY_LADDER[3].reward) and Progress.weekly_paid(old) == 4 and int(old.coins) == 2 * int(Progress.WEEKLY_PAY.coins), "week: the 8th claim pays the 4th chest once (%s)" % str(p8))
	# --- the counters: a pod opened counts once wherever it opens; a fight in Modes counts
	var STORE = load("res://store.gd")
	var ps := {"stage_unlocked": 12, "materials": {"key_u": 2}}
	STORE.chest_open_in(ps, "u", "key")
	STORE.chest_open_in(ps, "u", "key")
	_expect(is_equal_approx(Progress.stat(ps, "chests"), 2.0), "week: two pods opened count two (%.0f)" % Progress.stat(ps, "chests"))
	var rs := {"stage_unlocked": 20}
	Progress.record_run_in(rs, {"kills": 10, "won": true, "mode": true})
	Progress.record_run_in(rs, {"kills": 10, "won": true})
	_expect(is_equal_approx(Progress.stat(rs, "mode_fights"), 1.0) and is_equal_approx(Progress.stat(rs, "stages"), 2.0), "week: a fight in Modes counts for the Modes goal, a Campaign fight does not")
	# --- the look: the track on top (no "This week" box), five chests on one line, each reward on one line
	Progress.write({"stage_unlocked": 30, "hints_on": false, "stats": {"kills": 900.0},
		"weekly": {"week": Progress.week(), "v": 2, "ids": Progress.weekly(late).map(func(e: Dictionary) -> String: return String(e.def.id)), "base": {"kills": 0.0, "stages": 0.0},
			"claimed": ["w_win10", "w_daily14", "w_up8"], "paid": 1}})
	var mo: Node = root.get_node("Motion")
	var reduced0: bool = mo.get("reduced")
	mo.set("reduced", true)   # (review: "Remove animations" on, the bar stands at the goals claimed at once, so its fill can be checked exactly)
	var qp: Control = (load("res://quests.tscn") as PackedScene).instantiate()
	root.add_child(qp)
	for i in 3:
		await process_frame
	qp.call("_dbg_sub", "week")
	for i in 4:
		await process_frame
	var lst: VBoxContainer = qp.get("_list")
	var tr: Control = lst.find_child("WeekTrack", true, false)
	_expect(tr != null and lst.find_child("WeekLadder", true, false) != null, "week: the Week view shows the track")
	if tr != null:
		var chests: Array = tr.get("chests")
		var rows: Array = tr.get("rows")
		var cys: Array = chests.map(func(c: Control) -> int: return roundi(c.position.y + c.size.y * 0.5))
		var rys: Array = rows.map(func(r: Control) -> int: return roundi(r.position.y))
		var one_line := true
		var inside := true
		for k in rows.size():
			var r: Control = rows[k]
			one_line = one_line and r.size.y <= 20.0
			inside = inside and r.position.x >= -0.5 and r.position.x + r.size.x <= tr.size.x + 0.5
			if k > 0:
				var c0: Control = chests[k - 1]
				var c1: Control = chests[k]
				inside = inside and c1.position.x >= c0.position.x + c0.size.x - 2.0
				var r0: Control = rows[k - 1]
				inside = inside and r.position.x >= r0.position.x + r0.size.x
		_expect(chests.size() == 5 and cys.count(cys[0]) == 5 and rys.count(rys[0]) == 5, "week: five chests on one line, their rewards on one line under them (%s / %s)" % [str(cys), str(rys)])
		_expect(one_line and inside, "week: every chest's reward fits on one line, inside the card, nothing overlaps")
		var sizes: Array = chests.map(func(c: Control) -> int: return roundi(c.size.x))
		_expect(sizes[0] < sizes[4] and Array(tr.get("states")) == ["paid", "ready", "shut", "shut", "shut"], "week: chests grow along the bar; paid, ready (the goals done open it), shut (%s %s)" % [str(sizes), str(tr.get("states"))])
		_expect(is_equal_approx(float(tr.get("frac")), 0.3), "week: the bar fills to the goals claimed (%.2f of 0.30)" % float(tr.get("frac")))
	var ring_left := false
	for c in lst.find_children("*", "Label", true, false):
		ring_left = ring_left or (c as Label).text == "This week" or (c as Label).text == "Any day counts."
	_expect(not ring_left and _gold_buttons(lst).size() <= 1, "week: no 'This week' box; one gold thing at most")
	qp.queue_free()
	await process_frame
	mo.set("reduced", reduced0)
	DevTools.on = dev0
	Progress.write(keep)

# ==== FZ CHORES FIXES (review of LONGEVITY-MAP.md item 7, REVIEW-fz-choresfx.md) ====
# 1. "Finish 14 daily quests": two days of play can finish it (a weekend player reaches the top of the ladder).
# 2. The Store never shows two "free pack" dots: Offers waits while the day's pack or spin is on Supplies.
# 3. "Where do I get this" points to Quests > Daily > Week for what the weekly track pays.
# 4. The boss goal says "or mini-bosses", as it counts them.
func _check_fz_chores_fixes() -> void:
	var keep := Progress.read()
	var dev0 := DevTools.on
	DevTools.on = false
	var dgoal := -1
	var btext := ""
	for m in Progress.WEEKLY:
		if String(m.stat) == "daily_claimed":
			dgoal = int(m.goal)
		if String(m.stat) == "bosses_any":
			btext = String(m.text)
	_expect(dgoal > 0 and dgoal <= 2 * Progress.DAILY_COUNT, "chores fix: two days of daily quests can finish the weekly daily goal (%d of %d)" % [dgoal, 2 * Progress.DAILY_COUNT])
	_expect(btext.contains("mini-boss"), "chores fix: the boss goal says it counts mini-bosses (%s)" % btext)
	# --- dots (7 Dec store: five tabs): the weekly pack free + the day's pack free -> one dot, on Supplies; the day taken -> still Supplies (the weekly pack is there too); all taken -> none
	var STORE = load("res://store.gd")
	var now := int(STORE.now_s())
	var sv := {"stage_unlocked": 27, "attend": {"day": 2, "last": Progress.today()}, "month": {"n": 1, "owed": []}, "store_free": {"chest_u": now, "pack_weekly": 0, "pack_monthly": now}}
	var dots: Array = STORE.tab_dot_list(sv)
	_expect(bool(dots[1]) and not bool(dots[0]) and dots.size() == 5, "chores fix: day's pack + weekly pack free: one dot, on Supplies (%s)" % str(dots))
	sv["store_free"]["pack_daily"] = now
	sv["spin"] = {"day": Spin.day(), "used": 1}
	dots = STORE.tab_dot_list(sv)
	_expect(bool(dots[1]) and dots.count(true) == 1, "chores fix: the day taken, the weekly pack keeps the Supplies dot (%s)" % str(dots))
	sv["store_free"]["pack_weekly"] = now
	_expect(not STORE.tab_dot_list(sv).has(true), "store: everything taken, no Store tab dot (%s)" % str(STORE.tab_dot_list(sv)))
	# --- the sources sheet: Suit Patches, Uncommon Keycards and crystals point to the week
	for id in ["suitpatch", "key_u", "crystals"]:
		var found := false
		for ln in Sources.list(id):
			var go: Dictionary = Dictionary(ln).get("go", {})
			found = found or String(Dictionary(go.get("meta", {})).get("quests_daily", "")) == "week"
		_expect(found, "chores fix: 'where do I get this' for %s names Quests > Daily > Week" % id)
	# --- the link opens Daily > Week
	Progress.write({"stage_unlocked": 12, "hints_on": false})
	root.set_meta("quests_tab", 0)
	root.set_meta("quests_daily", "week")
	var qp: Control = (load("res://quests.tscn") as PackedScene).instantiate()
	root.add_child(qp)
	for i in 3:
		await process_frame
	_expect((qp.get("_list") as VBoxContainer).find_child("WeekLadder", true, false) != null, "chores fix: the Week link opens Daily > Week")
	qp.queue_free()
	await process_frame
	for mk in ["quests_tab", "quests_daily"]:
		if root.has_meta(mk):
			root.remove_meta(mk)
	DevTools.on = dev0
	Progress.write(keep)
# ==== FREEZE: KEEP THE PROMISES (LONGEVITY-MAP.md item 3, REVIEW-fz-promises.md) ====
# (a) the round chip slot from weapon Lv.10, (b) the third star at under a tenth of health lost, (c) the Lv.95 veteran
# edge, (d) spare shards at red 5 into beacons, (e) the Veteran look honest until its art lands
func _check_fz_promises() -> void:
	# (a) THE CHIP SLOT
	_expect(not Chips.slot_open(9, Chips.CHIP_SLOT) and Chips.slot_open(Chips.CHIP_SLOT_LEVEL, Chips.CHIP_SLOT) and Chips.open_slots(10) == 2 and Chips.open_slots(30) == 4 and Chips.slots(30) == 3, "fz promises: the chip slot opens at weapon Lv.10, the three own slots as before")
	var cs := {"stage_unlocked": 30, "coins": 0, "chips": {"owned": ["frag", "cryo"], "fit": {"rook:sidearm": ["shape2", "", ""]}}}
	_expect(Array(Chips.fitted(cs, "rook", "sidearm", 12)) == ["shape2", "", "", ""], "fz promises: an old row of three reads with the chip slot empty")
	_expect(Chips.can_fill(cs, "rook", "laser_pistol", 12), "fz promises: a bought chip has a place even with the shape in the first slot")
	_expect(Chips.why_not_fit(cs, "rook", "sidearm", 12, Chips.CHIP_SLOT, "shape3") != "" and Chips.why_not_fit(cs, "rook", "sidearm", 12, Chips.CHIP_SLOT, "shape2") == "Chips only", "fz promises: the chip slot takes general chips only")
	_expect(Chips.fit(cs, "rook", "sidearm", 12, Chips.CHIP_SLOT, "frag"), "fz promises: a chip goes into the chip slot")
	var lv: Dictionary = Chips.live(cs, "rook", "sidearm", 12)
	_expect(int(lv.form) == 2 and (lv.chips as Array).size() == 1 and String(lv.chips[0].id) == "frag", "fz promises: the fight reads the shape AND the chip (%s)" % str(lv))
	_expect(Chips.why_not_fit(cs, "rook", "sidearm", 9, Chips.CHIP_SLOT, "cryo") == "Weapon Lv.10" and Array(Chips.fitted(cs, "rook", "sidearm", 9))[Chips.CHIP_SLOT] == "", "fz promises: below Lv.10 the chip slot is shut")
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	_expect(gsrc.contains("for i in Chips.SLOT_COUNT:") and gsrc.contains("s.shape = \"circ\" if chip_slot else \"hex\""), "fz promises: the weapon page draws four sockets, the chip slot round")
	# (b) THE THIRD STAR / MISSION STEP 3 / EVENT +5
	_expect(Promotion.untouched(0.0) and Promotion.untouched(0.099) and not Promotion.untouched(Promotion.UNTOUCHED_SHARE), "fz promises: under the share of health lost (a quarter since 4 Dec) counts as untouched")
	_expect(Promotion.daily_steps(true, 1.0, 0.05) == 3 and Promotion.daily_steps(true, 1.0, 0.3) == 2 and Events.points_for(true, 1.0, 0.05) == 30 and Events.points_for(true, 1.0, 0.3) == 25, "fz promises: mission step 3 and the event's +5 take the share")
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("(1 if Promotion.untouched(_hp_share()) else 0)") and bsrc.contains("return _hp_lost / maxf(pilot_hp_max, 1.0)") and not bsrc.contains("{\"text\": \"Take no damage\""), "fz promises: the campaign's third star reads the share")
	# (c) THE LV.95 VETERAN EDGE
	_expect(String(Heroes.milestone_at(95).stat) == "veteran" and String(Heroes.milestone_at(35).stat) == "twin_shot" and String(Heroes.milestone_at(100).stat) == "crit_rate", "fz promises: Lv.95 is the veteran edge, the others unchanged")
	var vok := true
	for hid in Heroes.ROSTER:
		vok = vok and Chips.CHIPS.has(Heroes.veteran_chip(String(hid)))
	_expect(vok and Heroes.milestone_at(95, "rook").text.contains("Sure Shot"), "fz promises: every hero's veteran chip is a real chip, named on his page")
	var h95 := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 95}, "tiers": {"rook": Gates.MAX_STAR}}}
	var h94 := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 94}, "tiers": {"rook": Gates.MAX_STAR}}}
	_expect(float(Heroes.stats(h95).get("veteran", 0.0)) > 0.0 and float(Heroes.stats(h94).get("veteran", 0.0)) == 0.0 and float(Heroes.stats(h95).twin_shot) == 1.0, "fz promises: the fight's stats carry the veteran flag from Lv.95 (and no second twin)")
	_expect(bsrc.contains("\t_veteran_edge(gs)") and bsrc.contains("func _veteran_edge(gs: Dictionary) -> void:"), "fz promises: the fight adds the veteran chip")
	# (d) SPARE SHARDS
	var top := Gates.MAX_STAR - Heroes.arrive_star("rook") + 1   # the saved ascends that put Rook at red 5
	var sp := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 100}, "tiers": {"rook": top}, "shards": {"rook": 105}, "ability": {"rook": 1}}}
	_expect(Beacons.spare_shards(sp, "rook") == 105 - 70, "fz promises: spare shards are his shards past red 5 less the ability upgrades still to buy (%d)" % Beacons.spare_shards(sp, "rook"))
	var made := Beacons.settle_spare(sp)
	_expect(made == 11 and Heroes.shards(Heroes.read(sp), "rook") == 72 and Beacons.dust(sp) == 11 and Beacons.settle_spare(sp) == 0, "fz promises: spare shards become Star Dust, three to one (35 spare: 11 dust, 2 stay)")
	var low := {"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 90}, "tiers": {"rook": top - 1}, "shards": {"rook": 500}}}
	_expect(Beacons.spare_shards(low, "rook") == 0 and Beacons.settle_spare(low) == 0, "fz promises: below red 5 no shard is spare")
	# (e) THE VETERAN LOOK
	var vet_art := HeroQuests.veteran_tex("rook") != null
	_expect(vet_art == HeroQuests.veteran_ready("rook") and vet_art == Skins.available("rook", HeroQuests.VETERAN), "fz promises: the Veteran look shows only with its art")
	var qsrc := FileAccess.get_file_as_string("res://quests.gd")
	_expect(qsrc.contains("v.add_child(_hq_veteran(hid, at >= lad.size(), own))") and qsrc.contains("UIKit.chip(\"Coming soon\", UIKit.SOFT)"), "fz promises: the ladder card names its top reward, and says when it is not painted yet")

# FREEZE item 3, FIXED AFTER REVIEW (REVIEW-fz-promisesfx.md): the five confirmed findings held in place
func _check_fz_promisesfx() -> void:
	# the Veteran row's art/"Yours"/Looks state needs the look in his Looks drawer (a portrait alone is not enough)
	var vok := true
	for hid in Heroes.ROSTER:
		vok = vok and (HeroQuests.veteran_tex(String(hid)) == null or HeroQuests.veteran_ready(String(hid)))
	var qsrc := FileAccess.get_file_as_string("res://quests.gd")
	_expect(vok and qsrc.contains("HeroQuests.veteran_tex(hid) if HeroQuests.veteran_ready(hid) else null"), "fz promises fix: the Veteran row shows the look only when the Looks drawer has it")
	# each chip once a shot: the Lv.95 Veteran edge never stacks on the same chip fitted in a slot
	var B = load("res://battle.gd")
	var bn = B.new()
	bn._chips = [{"id": "over", "every": 10}, {"id": "over", "every": 15, "veteran": true}, {"id": "frag", "every": 10}, {"id": "frag", "every": 15, "veteran": true}]
	var nb := {"sn": 30, "dmg": 10.0, "big": false, "lucky": false, "splash": 40.0, "vel": Vector2(0, -1), "hits": []}
	bn._chip_shot(nb)
	_expect(is_equal_approx(float(nb.dmg), 25.0) and is_equal_approx(float(nb.splash), 50.0) and (nb.chip as Array).size() == 2, "fz promises fix: Overload and Frag twice in the list apply once a shot (dmg %s, splash %s)" % [str(nb.dmg), str(nb.splash)])
	var nb2 := {"sn": 15, "dmg": 10.0, "big": false, "lucky": false, "splash": 40.0, "vel": Vector2(0, -1), "hits": []}
	bn._chip_shot(nb2)
	_expect(is_equal_approx(float(nb2.dmg), 25.0), "fz promises fix: the veteran copy still fires on its own shots")
	bn.free()
	# the 'Untouchable' achievement says what its rule counts (3 stars), not "without taking damage"
	var ach := ""
	for a in Achievements.TABLE:
		if String(a.id) == "perfect_10":
			ach = String(a.text)
	_expect(ach.contains("3 stars") and not ach.contains("damage"), "fz promises fix: the Untouchable achievement reads 3 stars (%s)" % ach)
	# step 3's words come from UNTOUCHED_SHARE on every page (Mission page, its objectives, "Still open today", the stage map)
	var pct := "%d%%" % roundi(Promotion.UNTOUCHED_SHARE * 100.0)
	_expect(Promotion.daily_step(2) == Promotion.untouched_text() and Promotion.untouched_text().contains(pct) and Promotion.daily_step(0) == "Win", "fz promises fix: step 3 is worded from the share (%s)" % Promotion.daily_step(2))
	var stale := false
	for f in ["res://battle.gd", "res://modes.gd", "res://stage_map.gd"]:
		var s := FileAccess.get_file_as_string(f)
		stale = stale or s.contains("DAILY_STEPS[") or s.contains("\"Take no damage\"]")
	_expect(not stale, "fz promises fix: no page reads the step words straight from DAILY_STEPS or says 'Take no damage'")
# ==== FZ MODES: HORDE AND BOSS RUSH GROW WITH YOU (LONGEVITY-MAP.md item 5; REVIEW-fz-modes.md) ====
func _check_fz_modes() -> void:
	# one scale: the same wave for a stage-20 and a stage-60 player while the Hive holds the sky (waves 1-20; below stage 20 his own stage: _check_fz_modes_fixes)
	_expect(Horde.wave(20, 3) == Horde.wave(60, 3), "fz modes: Horde wave 4 is the same for a stage-20 and a stage-60 player (%s / %s)" % [str(Horde.wave(20, 3)), str(Horde.wave(60, 3))])
	_expect(Horde.family_at(15, 25) == 1 and Horde.family_at(15, 45) == 0 and Horde.family_at(60, 105) == 5, "fz modes: the families he has met take turns, twenty waves each")
	var fam_ok := true
	for spec in Horde.wave(60, 105):
		fam_ok = fam_ok and (StageData.family_of(String(spec[0])) == 5 or StageData.is_boss(String(spec[0])))
	_expect(fam_ok, "fz modes: Horde wave 106 of a stage-60 player is all Sentinel bugs (%s)" % str(Horde.wave(60, 105)))
	# a start that fits the kit, a true wave number
	_expect(Horde.start_wave({}, 15) == 0 and Horde.start_wave({}, 20) == 0, "fz modes: a stage-15 or stage-20 player starts Horde at wave 1")
	var s60 := Horde.start_wave({}, 60)
	_expect(s60 > 0 and s60 % Horde.MILE == 0 and Horde.climb(s60) <= Horde.START_K * StageData.hp_mult(60, false) / StageData.hp_mult(Horde.SCALE_STAGE, false), "fz modes: a stage-60 player starts further up, at a milestone (wave %d)" % (s60 + 1))
	var hb := {"horde": {"v": Horde.V, "best": 52}}
	_expect(Horde.start_wave(hb, 60) == 20 and Horde.start_wave({"horde": {"v": Horde.V, "best": 120}}, 60) == s60 + Horde.BEST_LIFT, "fz modes: a best of 52 starts a stage-60 run at wave 21, and no best lifts it more than %d waves (got %d)" % [Horde.BEST_LIFT, Horde.start_wave(hb, 60) + 1])
	_expect(Horde.start_wave({"horde": {"v": Horde.V, "best": 44}}, 40) == 10, "fz modes: a stage-40 best of 44 starts at wave 11")
	# records: an old best is not on the scale; the all-time number is never lowered
	var ho := {"best_horde": 33, "best_horde_score": 9000, "horde": {"paid": 30, "runs": 7, "kills": 900}}
	_expect(Horde.best(ho) == 0 and Horde.best_score(ho) == 0 and Horde.start_wave(ho, 15) == 0, "fz modes: a best from before the one scale is not shown and does not move the start")
	_expect(Horde.record(ho, 12, 400) and Horde.best(ho) == 12 and int(ho.best_horde) == 33 and int(ho.best_horde_score) == 9000 and int(ho.horde.paid) == 30, "fz modes: the first run on the scale is its best; the old all-time number and the paid prizes stay (%s)" % str(ho))
	_expect(not Horde.record(ho, 9, 100) and Horde.best(ho) == 12, "fz modes: a shorter run keeps the best")
	Horde.finish(ho, 11, 50)
	_expect(Horde.best(ho) == 12 and int(Horde.stats(ho).runs) == 8, "fz modes: settling a run keeps the best on the scale (%s)" % str(ho.horde))
	# prizes that keep coming
	var m35 := Horde.mile_reward(35)
	var m40 := Horde.mile_reward(40)
	var m50 := Horde.mile_reward(50)
	_expect(not m35.has("beacon") and int(m40.get("beacon", 0)) == 1 and int(m40.get("herocore", 0)) == 1 and int(m50.get("beacon", 0)) == 1 and not m50.has("herocore"), "fz modes: from wave 40 a Recruit Beacon every tenth wave, a Hero Core every twentieth")
	_expect(int(Horde.mile_reward(205).crystals) > int(Horde.mile_reward(200).crystals) and Horde.mile_reward(400).has("herocore"), "fz modes: the Horde ladder has no end")
	# Boss Rush: one scale, an old best kept as n_old, coins for the rounds fought
	var bo := {"stage_unlocked": 41, "bossrush": {"n": 20, "t": 400.0, "paid": 8}}
	var bb := BossRush.best(bo)
	_expect(int(bb.n) == 0 and int(bb.n_old) == 20 and int(bb.paid) == 8 and BossRush.played(bo), "fz modes: an old Boss Rush best is kept aside, still counts as played (%s)" % str(bb))
	var fin := BossRush.finish(bo, 10, 200.0, 4)
	_expect(int(fin.reward.coins) == 6 * BossRush.round_coins(BossRush.stage(bo)) and bool(fin.new_best) and int(BossRush.best(bo).n) == 10 and int(BossRush.best(bo).n_old) == 20, "fz modes: a rush from round 5 to 10 pays six rounds of coins and is the new best (%s)" % str(bo.bossrush))
	_expect(BossRush.start_round({}, 22) == 0 and BossRush.start_round({}, 60) <= BossRush.KIT_START_MAX and BossRush.start_round(bo, 22) == 0, "fz modes: Boss Rush starts at round 1 early, at most round %d from the stage alone" % (BossRush.KIT_START_MAX + 1))
	_expect(BossRush.start_round({"bossrush": {"v": BossRush.V, "n": 33}}, 60) == 20, "fz modes: a Boss Rush best of 33 starts at round 21")
	# the Home goal line never ends on a mode that cannot grow
	var late := {"stage_unlocked": 61, "heat": {}}
	for a in Heat.planets():   # (every Heat step cleared: the Heat line of the integration, Goals.heat_goal, takes one day in three; _check_fz_integrated)
		late.heat[str(a)] = {"best": Heat.MAX, "pick": 0}
	var g1 := Goals.endless_goal(late)
	_expect(String(g1.text).begins_with("Expedition"), "fz modes: late on, the goal line points at the Expedition first ('%s')" % String(g1.text))
	late["exped"] = {"done": 30, "next_at": Runs.now() + 9000}
	var g2 := String(Goals.endless_goal(late).text)
	_expect((g2.begins_with("Boss Rush: a prize at") or g2.begins_with("Horde: a prize at")) and g2.find("Beat your best") < 0, "fz modes: with the Expedition waiting, it names the next Boss Rush or Horde prize ('%s')" % g2)
	_expect(FileAccess.get_file_as_string("res://goals.gd").find("\"Beat your best in Horde\"") < 0, "fz modes: the goal line no longer ends on 'Beat your best in Horde'")

# ==== FZ MODES, FIXED AFTER REVIEW (REVIEW-fz-modes.md "Fixed after review"; REVIEW-fz-modesfx.md) ====
func _check_fz_modes_fixes() -> void:
	# 1 + 4: the Boss Rush time breaks a tie only between runs from the same start
	var r := {"stage_unlocked": 61, "bossrush": {"v": BossRush.V, "n": 0, "paid": 0}}
	var f1 := BossRush.finish(r, 33, 900.0, 0)
	_expect(bool(f1.new_best) and int(BossRush.best(r).f) == 0, "fz fixes: a best of 33 from round 1 keeps its start (%s)" % str(r.bossrush))
	var f2 := BossRush.finish(r, 33, 360.0, 20)
	_expect(not bool(f2.new_best) and is_equal_approx(float(BossRush.best(r).t), 900.0) and int(BossRush.best(r).f) == 0, "fz fixes: tying 33 from round 21 in less time is NOT a new best, the best time stays (%s)" % str(r.bossrush))
	var f3 := BossRush.finish(r, 33, 800.0, 0)
	_expect(bool(f3.new_best) and is_equal_approx(float(BossRush.best(r).t), 800.0), "fz fixes: tying from the same start, faster, is a new best")
	var f4 := BossRush.finish(r, 34, 500.0, 20)
	_expect(bool(f4.new_best) and int(BossRush.best(r).f) == 20, "fz fixes: more rounds from any start is a new best and keeps its start")
	var ro := {"bossrush": {"v": BossRush.V, "n": 9, "t": 300.0, "paid": 8}}   # a best saved without its start: no tie-break against it
	_expect(not bool(BossRush.finish(ro, 9, 100.0, 0).new_best), "fz fixes: a tie against a best of unknown start is not a new best")
	# 2: the all-time best_horde (achievement 'Survive 20 waves') counts the waves fought
	var h := {"horde": {"v": Horde.V}}
	Horde.record(h, 20, 500, 10)
	_expect(int(h.best_horde) == 10 and Horde.best(h) == 20, "fz fixes: a run from wave 11 to 20 counts 10 waves fought, the best on the scale is wave 20 (%s)" % str(h))
	Horde.record(h, 25, 500)
	_expect(int(h.best_horde) == 25, "fz fixes: a run from wave 1 counts every wave, as before")
	# 3: below Horde.SCALE_STAGE a player meets his own stage (Horde opens at stage 12)
	_expect(Horde.scale_stage(12) == 12 and Horde.scale_stage(15) == 15 and Horde.scale_stage(20) == Horde.SCALE_STAGE and Horde.scale_stage(60) == Horde.SCALE_STAGE, "fz fixes: Horde's scale stage is never above his own")
	var sum15 := 0
	for spec in Horde.wave(15, 3):
		sum15 += int(spec[1])
	var sum20 := 0
	for spec in Horde.wave(20, 3):
		sum20 += int(spec[1])
	_expect(sum15 > 0 and sum15 < sum20, "fz fixes: a stage-15 Horde wave 4 is built from stage 15's waves, smaller than stage 20's (%d / %d bugs)" % [sum15, sum20])
	var btl: String = FileAccess.get_file_as_string("res://battle.gd")
	_expect(btl.find("Horde.scale = _fz_stage_hp(Horde.scale_stage(stage))") > 0 and btl.find("BossRush.scale = _fz_stage_hp(mini(BossRush.SCALE_STAGE, stage))") > 0, "fz fixes: battle never scales Horde or Boss Rush bugs above his own stage")
	# 5: a veteran on a fresh board still sees his next prize (since 2026-12-07 on the mode's own page: its prize picture
	# is the next milestone by the prizes paid, Horde.next_mile / BossRush.next_mile, whatever the board's best)
	var mg: String = FileAccess.get_file_as_string("res://mode_page.gd")
	_expect(mg.find("_prize(Horde.mile_reward(Horde.next_mile(_save)), \"Wave %d\" % Horde.next_mile(_save))") > 0 and mg.find("_prize(BossRush.mile_reward(BossRush.next_mile(_save)), \"Round %d\" % BossRush.next_mile(_save))") > 0, "fz fixes: the Horde and Boss Rush pages show the next prize when prizes were paid but the board is fresh")
# ==== HEAT (LONGEVITY-MAP.md item 6; heat.gd): a dial 1-10 on a cleared planet. The rules, the fight's numbers
# (more bugs, health from the "like stage", fixed twists, pay), the first-clear reward and badges, and the sheet ====
func _check_heat() -> void:
	var was_sim: int = Heat.SIM
	Heat.SIM = -1
	var s20 := {"stage_unlocked": 15, "heat": {"0": {"best": 0, "pick": 1}}}
	_expect(not Heat.cleared(s20, 0) and not Heat.cleared(s20, 1) and Heat.top_pick(s20, 0) == 0 and Heat.for_fight(s20, 5) == 0, "heat: opens after the Campaign (stage %d), not as soon as planet 1 is cleared (review fix)" % Heat.OPEN_TOP)
	var s55 := {"stage_unlocked": 56}
	_expect(not Heat.open(s55) and Heat.open({"stage_unlocked": Heat.OPEN_TOP + 1}) and Heat.OPEN_TOP == 60, "heat: the door is your best stage reaching %d" % Heat.OPEN_TOP)
	var s := {"stage_unlocked": 61}
	_expect(Heat.top_pick(s, 0) == 1 and Heat.set_pick(s, 0, 7) == 1 and Heat.pick(s, 0) == 1, "heat: the first step opens first, a pick never runs past best + 1")
	_expect(Heat.for_fight(s, 3) == 1 and Heat.for_fight(s, 13) == 0, "heat: every stage of the planet plays at its pick, other planets not")
	_expect(is_equal_approx(Heat.hp(10, 0, 60), 1.0) and is_equal_approx(Heat.count(0), 1.0) and is_equal_approx(Heat.pay(0), 1.0) and Heat.mods(0).is_empty(), "heat: off = the stage as it was")
	_expect(Heat.hp(10, 5, 60) > Heat.hp(10, 1, 60) and Heat.hp(10, 10, 60) > Heat.hp(10, 5, 60) and Heat.count(10) > Heat.count(5), "heat: each step brings more and tougher bugs")
	_expect(Heat.like_stage(60, 10, 60) > 60.0 and Heat.hp(60, 1, 60) > 1.0 and Heat.like_stage(10, 10, 90) > Heat.like_stage(10, 10, 60), "heat: it grows with the player and past stage 60")
	_expect(Heat.mods(2).is_empty() and Heat.mods(3) == ["swift_bugs"] and Heat.mods(10).size() == 3, "heat: twists from steps 3, 6 and 9")
	var hurt := ["damage", "hero_hp", "fire_rate", "shield_start", "hull_start"]
	var ok_tw := true
	for m in Heat.mods(Heat.MAX):
		ok_tw = ok_tw and Promotion.MODS.has(m) and not bool(Promotion.MODS[m].good)
		for k in hurt:
			ok_tw = ok_tw and not Dictionary(Promotion.MODS[m].get("fx", {})).has(k)
	_expect(ok_tw, "heat: its twists are existing disadvantages that never weaken the hero's hits or health")
	_expect(Heat.pay(10) > Heat.pay(5) and Heat.pay(5) > 1.0, "heat: each step pays more")
	_expect(Heat.FIRST.size() == Heat.MAX and Heat.BADGES == [5, 10], "heat: a first-clear reward for each step, badges at 5 and 10")
	# a win: only the planet's boss stage at best + 1 clears a step, once
	var d := {"stage_unlocked": 61, "materials": {}}
	Heat.set_pick(d, 0, 1)
	_expect(Heat.won(d, 7, 1).is_empty() and Heat.best(d, 0) == 0, "heat: a plain stage at Heat clears no step")
	var w1 := Heat.won(d, 10, 1)
	_expect(int(w1.get("step", 0)) == 1 and Heat.best(d, 0) == 1 and Heat.pick(d, 0) == 1 and Heat.top_pick(d, 0) == 2 and int(Materials.read(d).get("beacon", 0)) == 1, "heat: the boss at Heat 1 clears it, pays its reward, opens the next step but keeps the pick (review fix) (%s)" % str(w1))
	_expect(Heat.won(d, 10, 1).is_empty() and int(Materials.read(d).get("beacon", 0)) == 1, "heat: a cleared step pays once")
	for hh in range(2, 6):
		Heat.won(d, 10, hh)
	_expect(Heat.best(d, 0) == 5 and Heat.badges(d, 0) == 1 and Heat.badges(d, 1) == 0, "heat: Heat 5 cleared = the planet's first badge")
	# the fight: Heat is read for a plain Campaign stage only, and changes count, health, coins
	var B = load("res://battle.gd")
	var bt = B.new()
	bt.stage = 10
	bt._heat_load({"stage_unlocked": 61, "heat": {"0": {"best": 4, "pick": 5}}})
	_expect(int(bt.heat) == 5 and float(bt._heat_hp_k) > 1.5 and float(bt._heat_n()) > 1.0, "heat: a plain stage of a cleared planet fights at its pick (heat %d, hp x%.2f)" % [int(bt.heat), float(bt._heat_hp_k)])
	bt.wave_index = 12
	var c5: float = bt._crowd(B.CROWD)
	bt._heat_load({"stage_unlocked": 61, "heat": {"0": {"best": 9, "pick": 10}}})
	var c10: float = bt._crowd(B.CROWD)
	bt.elite = true
	bt._heat_load({"stage_unlocked": 61, "heat": {"0": {"best": 4, "pick": 5}}})
	_expect(int(bt.heat) == 0 and is_equal_approx(float(bt._heat_hp_k), 1.0), "heat: never in Elite")
	bt.elite = false
	bt.daily = true
	bt._heat_load({"stage_unlocked": 61, "heat": {"0": {"best": 4, "pick": 5}}})
	_expect(int(bt.heat) == 0, "heat: never in a mode (Today's Mission)")
	bt.daily = false
	bt._heat_load({"stage_unlocked": 61})
	var c0: float = bt._crowd(B.CROWD)
	_expect(int(bt.heat) == 0 and c5 >= c0 and c10 > c0, "heat: the crowd of the like stage, never less than the stage's own (%.2f / %.2f against %.2f)" % [c5, c10, c0])
	bt.free()
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("* _heat_hp_k\n") and bsrc.contains("_crowd(CROWD) * _heat_n()))") and bsrc.contains("_coin_mult *= Heat.pay(heat)") and bsrc.contains("_heat_parts()   # HEAT"), "heat: health, count, coins and parts go through the fight")
	var hb := bsrc.substr(bsrc.find("# ==== HEAT (LONGEVITY-MAP.md"))
	_expect(not hb.contains("_draw_hud") and not hb.contains("_float_text"), "heat: nothing new on the fight screen")
	# the Campaign: the Heat sheet on a cleared planet, one gold button, the stepper saves the pick
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 61, "selected_stage": 60, "hints_on": false, "tips": ["campaign", "bounty"], "campaign": {"read": ["0/0", "0/1", "0/2", "1/0", "1/1", "1/2", "2/0", "2/1", "2/2", "3/0", "3/1", "3/2", "4/0", "4/1", "4/2", "5/0", "5/1", "5/2"]},
		"heat": {"0": {"best": 4, "pick": 3}}})
	var sm: Control = (load("res://stage_map.tscn") as PackedScene).instantiate()
	sm.set("_dbg_no_note", 1)
	root.add_child(sm)
	await process_frame
	await process_frame
	sm.call("_open_heat", 0)
	await process_frame
	await process_frame
	var layer: Control = sm.get("_card_layer")
	_expect(layer != null and _gold_buttons(layer).size() == 1, "heat: the Heat sheet has one gold button")
	var plus: Button = null
	if layer != null:
		for b in layer.find_children("*", "Button", true, false):
			if (b as Button).text == "+":
				plus = b
	if plus != null:
		plus.emit_signal("pressed")
		plus.emit_signal("pressed")
		plus.emit_signal("pressed")
	_expect(plus != null and Heat.pick(Progress.read(), 0) == 5 and plus.disabled, "heat: + saves the pick and stops at best + 1 (%d)" % Heat.pick(Progress.read(), 0))
	sm.call("_open_card", 4)
	await process_frame
	await process_frame
	layer = sm.get("_card_layer")
	var found := false
	if layer != null:
		for l in layer.find_children("*", "Label", true, false):
			found = found or (l as Label).text == "HEAT"
	_expect(found and _gold_buttons(layer).size() == 1, "heat: a stage sheet of a cleared planet carries the Heat row and still one gold button")
	sm.queue_free()
	await process_frame
	Progress.write(keep)
	# REVIEW FIXES (REVIEW-fz-heat.md "Fixed after review"): every stage start reads Heat again (Next stage / Play again
	# stay in the scene), and Home says HEAT n when its PLAY would fight at it
	var ss := bsrc.substr(bsrc.find("func _start_stage() -> void:"))
	ss = ss.substr(0, ss.find("\nfunc "))
	_expect(ss.contains("_heat_load(sv0)") and ss.find("_heat_load(sv0)") < ss.find("Heat.mods(heat)"), "heat: each stage start reads its own Heat before the twists (Next stage carried the old one)")
	var bt2 = B.new()
	var hs := {"stage_unlocked": 61, "heat": {"0": {"best": 4, "pick": 5}}}
	bt2.stage = 10
	bt2._heat_load(hs)
	var h10: int = int(bt2.heat)
	bt2.stage = 11
	bt2._heat_load(hs)
	_expect(h10 == 5 and int(bt2.heat) == 0 and is_equal_approx(float(bt2._heat_hp_k), 1.0), "heat: the next planet's stage plays at its own pick, not the last stage's (%d -> %d)" % [h10, int(bt2.heat)])
	bt2.free()
	var hsrc2 := FileAccess.get_file_as_string("res://hub.gd")
	_expect(hsrc2.contains("\"STAGE %d  ·  HEAT %d\" % [stage, hh]") and hsrc2.contains("_paint_twist(0 if is_elite else Heat.for_fight(psv, stage))"), "heat: Home's stage line and twist row show the Heat its PLAY fights at")
	Heat.SIM = was_sim
# ==== FREEZE: EACH HERO WORTH PLAYING (LONGEVITY-MAP.md item 4 a/b/c, 2026-12-04; REVIEW-fz-rotation.md) ====
# a) every signature brings a power of his own (battle.gd SIGNATURE POWERS) instead of the flat +25% / -15%
# b) a hero far behind your best pays the catch-up price for his levels and his weapon's
# c) the week's spotlight hero earns double hero-quest progress and extra shards
func _check_fz_rotation() -> void:
	var B = load("res://battle.gd")
	var src := FileAccess.get_file_as_string("res://battle.gd")
	var bw: Dictionary = (B as Script).get_script_constant_map()
	_expect(not bw.has("SIG_DMG") and src.contains("\t\t\t\t\t_sigp_start(id)") and not bool(B.SIGP_OLD), "signatures: the flat +25% damage is gone, each takes his own power (SIGP_OLD only for the sim)")
	for hid in Heroes.ORDER:
		var st: Array = Cards.stats("sig_" + String(hid))
		_expect(not st.is_empty() and not String(st[0]).contains("damage taken") and String(st[0]).length() <= 46, "signatures: %s's card names his own power, short (%s)" % [hid, st[0] if not st.is_empty() else ""])
	var bn = B.new()
	bn._mx.setup()
	bn.soldier_pos = Vector2(240.0, 600.0)
	bn.pilot_hp_max = 100.0
	bn.pilot_hp = 100.0
	bn._sig_id = "sig_frost"
	bn._sigp_start("sig_frost")
	var fe: Dictionary = {"hp": 1000.0, "hp_max": 1000.0, "type": "scout", "slow_t": 1.0, "pos": Vector2(240, 200), "r": 16.0}
	_expect(is_equal_approx(float(bn._sigp_hit({}, fe, 100.0, true)), 100.0 * (1.0 + float(bw.SIGP_FROST_BRITTLE))), "signatures: Frost's cold makes a slowed enemy take more")
	_expect(is_equal_approx(float(bn._sigp_hit({}, fe, 100.0, false)), 100.0), "signatures: ... and only one slowed BEFORE this hit (his own shot's chill does not count: review fix)")
	bn._sigp_reset()
	bn._sig_id = "sig_nyx"
	bn._sigp_start("sig_nyx")
	var ne: Dictionary = {"hp": 100.0, "hp_max": 100.0, "type": "scout", "pos": Vector2(240, 200), "r": 16.0}
	_expect(is_equal_approx(float(bn._sigp_hit({}, ne, 75.0, false)), 75.0), "signatures: Nyx's finishing blow no longer swells the hit's own damage (review fix)")
	ne.hp = 25.0
	bn._sigp_finish({}, ne)
	var ne2: Dictionary = {"hp": 50.0, "hp_max": 100.0, "type": "scout", "pos": Vector2(240, 200), "r": 16.0}
	bn._sigp_finish({}, ne2)
	_expect(float(ne.hp) <= 0.0 and is_equal_approx(float(ne2.hp), 50.0), "signatures: Nyx finishes an enemy left under %d%%, not one left above" % roundi(float(bw.SIGP_NYX_LINE) * 100.0))
	ne.hp = 100.0
	bn._sigp_reset()
	bn._sig_id = "sig_orbit"
	bn._sigp_start("sig_orbit")
	var big := 0
	for i in int(bw.SIGP_ORBIT_EVERY):
		var nb: Dictionary = {"dmg": 10.0, "pierce": false, "big": false, "pos": Vector2(240, 590)}
		bn._sigp_shot(nb)
		if nb.pierce and is_equal_approx(float(nb.dmg), 10.0 * float(bw.SIGP_ORBIT_MULT)):
			big += 1
	_expect(big == 1, "signatures: one of Orbit's every %d shots hits %dx and pierces" % [int(bw.SIGP_ORBIT_EVERY), roundi(float(bw.SIGP_ORBIT_MULT))])
	bn._sigp_reset()
	bn._sig_id = "sig_mirage"
	bn._sigp_start("sig_mirage")
	bn.bullets = []
	bn._sigp_shot({"dmg": 10.0, "pierce": false, "big": false, "pos": Vector2(240, 590), "hits": [], "shape": "pellet"})
	_expect(bn.bullets.size() == 1 and String(bn.bullets[0].get("evo", "")) == "sig_mirage" and is_equal_approx(float(bn.bullets[0].dmg), 10.0 * float(bw.SIGP_MIRAGE_DMG)), "signatures: Mirage's fox-fire copy fires his shot again, under the signature's row")
	bn._sigp_reset()
	bn._sig_id = "sig_hollow"
	bn._sigp_start("sig_hollow")
	bn._sigp_hit({"splash": 60.0, "pos": Vector2(240, 200)}, ne, 40.0, false)
	_expect(bn._sigp_echoes.size() == 1 and is_equal_approx(float(bn._sigp_echoes[0].dmg), 40.0 * float(bw.SIGP_HOLLOW_ECHO)), "signatures: Hollow's shell leaves an echo that bursts again")
	bn._sigp_reset()
	bn._sig_id = "sig_tundra"
	bn._sigp_start("sig_tundra")
	bn.inv_t = 0.0
	var landed: bool = bn._hurt_pilot(30.0)
	_expect(not landed and is_equal_approx(bn.pilot_hp, 100.0) and int(bn._sigp_blocked) == 1 and not bn._sigp_shell, "signatures: Tundra's ice shell stops a hit and breaks")
	bn.inv_t = 0.0
	_expect(bn._hurt_pilot(30.0) and bn.pilot_hp < 100.0, "signatures: ... the next hit lands while it grows back")
	bn._sigp_tick(float(bw.SIGP_TUNDRA_EVERY) + 0.1)
	_expect(bn._sigp_shell, "signatures: ... and it is back %d s later" % roundi(float(bw.SIGP_TUNDRA_EVERY)))
	bn._sigp_reset()
	bn._sig_id = "sig_blaze"
	bn._sigp_start("sig_blaze")
	for i in int(bw.SIGP_BLAZE_KILLS) - 1:
		bn._sigp_kill({"pos": Vector2(240, 200), "type": "scout"})
	_expect(int(bn._sigp_n) == int(bw.SIGP_BLAZE_KILLS) - 1, "signatures: Blaze counts his kills toward a free Roar")
	bn._sigp_kill({"pos": Vector2(240, 200), "type": "scout"})
	_expect(int(bn._sigp_n) == 0, "signatures: ... and roars on the %dth" % int(bw.SIGP_BLAZE_KILLS))
	bn.free()
	# b) catch-up
	var h := {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 30, "sparks": 5}, "def": {}, "tiers": {}, "shards": {}, "ability": {}}
	_expect(Heroes.best_level(h) == 30 and Heroes.catch_up(h, "sparks") and not Heroes.catch_up(h, "rook"), "catch-up: a hero more than %d levels below the best catches up, the best does not" % Heroes.CATCHUP_GAP)
	_expect(Heroes.level_price(h, "sparks") == roundi(Heroes.level_cost(5) * Heroes.CATCHUP_K) and Heroes.level_price(h, "rook") == Heroes.level_cost(30), "catch-up: his level costs %d%% of the coins" % roundi(Heroes.CATCHUP_K * 100.0))
	_expect(Heroes.weapon_price(h, "sparks", 4) == roundi(GearData.upgrade_cost(4) * Heroes.CATCHUP_K) and Heroes.weapon_price(h, "rook", 4) == GearData.upgrade_cost(4), "catch-up: and so does his weapon's level")
	h.levels.sparks = 20
	_expect(not Heroes.catch_up(h, "sparks") and Heroes.level_price(h, "sparks") == Heroes.level_cost(20), "catch-up: it ends within %d levels of the best" % Heroes.CATCHUP_GAP)
	var cs := {}
	Arsenal.note_discount(cs, "sparks", "twin", 400)
	Arsenal.note_discount(cs, "sparks", "twin", 100)
	_expect(Arsenal.discount(cs, "sparks", "twin") == 500 and Arsenal.discount(cs, "rook", "sidearm") == 0, "catch-up: a weapon remembers what its cheap levels saved, so a reset pays back only what was paid")
	var asrc := FileAccess.get_file_as_string("res://arsenal.gd")
	_expect(asrc.contains("out.coins = maxi(int(out.coins) - discount(save, hid, cls), 0)"), "catch-up: Arsenal.refund takes the saving off")
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	_expect(gsrc.contains("_tag(_level_btn, \"CatchUp\"") and gsrc.contains("_tag(go, \"CatchUp\"") and gsrc.contains("_tag(ub, \"CatchUp\""), "catch-up: the chip on the level buttons and the weapon's UPGRADE")
	# c) the weekly spotlight
	var sv := {"stage_unlocked": 99}
	var sh := Spotlight.hero(sv)
	_expect(sh != "" and Spotlight.on(sv, sh) and sh == Beacons.featured(sv), "spotlight: the week's hero is the beacons' featured one (%s)" % sh)
	var other := "rook" if sh != "rook" else "sparks"
	HeroQuests.add(sv, sh, {"kills": 10, "won": true})
	HeroQuests.add(sv, other, {"kills": 10, "won": true})
	_expect(HeroQuests.count(sv, sh, "kills") == 10 * Spotlight.QUEST_K and HeroQuests.count(sv, sh, "wins") == Spotlight.QUEST_K and HeroQuests.count(sv, other, "kills") == 10, "spotlight: his hero-quest progress counts x%d, another hero's does not" % Spotlight.QUEST_K)
	_expect(Spotlight.extra_shards(0) == Spotlight.SHARDS_WIN and Spotlight.extra_shards(3) == Spotlight.SHARDS_WIN + 3 * (Spotlight.SHARDS_BOSS_K - 1), "spotlight: shards on a win, his boss shards doubled")
	_expect(src.contains("Spotlight.extra_shards(") and gsrc.contains("\"Spotlight\"") and FileAccess.get_file_as_string("res://goals.gd").contains("Spotlight.hero(save)"), "spotlight: the fight pays it, the Heroes page and Home's goal line show it")

# ==== FREEZE item 4, fixes after review (REVIEW-fz-rotationfx.md) ====
# Frost's cold reads the enemy BEFORE his hit chills it; Nyx's finish is a kill of its own; Rook's free Volley is the
# plain one and, with Blaze's free Roar, stays off where abilities are off; Home's Spotlight line sits after the
# progress lines and shows on one visit a day; the Spotlight shards get their own tile when the boss shards went elsewhere
func _check_fz_rotationfx() -> void:
	var B = load("res://battle.gd")
	var src := FileAccess.get_file_as_string("res://battle.gd")
	var bw: Dictionary = (B as Script).get_script_constant_map()
	var cold_at: int = src.find("var sigp_cold: bool = ")
	var chill_at: int = src.find("shot_chill = minf(maxf(float(FROST_SLOW")
	_expect(cold_at > 0 and cold_at < chill_at and src.contains("dmg = _sigp_hit(b, e, dmg, sigp_cold)"), "signatures fix: Frost's cold is read before his own shot chills the enemy")
	var fin_at: int = src.find("_sigp_finish(b, e)   # SIGNATURE POWERS")
	var arc_at: int = src.find("_ks_after_hit(b, e, dmg)   # the Research Tree")
	_expect(fin_at > 0 and fin_at < arc_at and src.find("add = float(e.hp) - dmg + 1.0") < 0, "signatures fix: Nyx's finish is its own kill, the hit's dmg (Crit Arc, arcs) stays the hit's")
	var bn = B.new()
	bn._mx.setup()
	bn.soldier_pos = Vector2(240.0, 600.0)
	bn.pilot_hp_max = 100.0
	bn.pilot_hp = 100.0
	bn.enemies = [{"hp": 500.0, "hp_max": 500.0, "type": "scout", "pos": Vector2(240, 200), "r": 16.0, "id": 1}]
	bn._sig_id = "sig_rook"
	bn._sigp_start("sig_rook")
	bn._ult_ups = 3
	bn._sigp_tick(1.1)
	_expect(String(bn._ult_kind) == "volley" and float(bn._ult_live) > 0.0 and int(bn._live_ups) == 0, "signatures fix: Rook's free Volley is the plain one (his upgrades are for his own)")
	bn._ult_live = 0.0
	bn._sigp_reset()
	bn._sigp_start("sig_rook")
	bn.bounty = "no_ability"
	bn._sigp_tick(1.1)
	_expect(float(bn._ult_live) <= 0.0, "signatures fix: no free Volley in a no-ability bounty")
	bn._sigp_reset()
	bn._sig_id = "sig_blaze"
	bn._sigp_start("sig_blaze")
	for i in int(bw.SIGP_BLAZE_KILLS) + 1:
		bn._sigp_kill({"pos": Vector2(240, 200), "type": "scout"})
	_expect(int(bn._sigp_n) == 0, "signatures fix: no free Roar (nor its count) in a no-ability bounty")
	bn.free()
	_expect(src.contains("_shards_spot = {\"id\": _hero_id, \"n\": sp_n}") and src.contains("for sg in [_shards_got, _shards_spot]:"), "spotlight fix: his shards get their own tile when the boss shards went to another hero")
	var gsrc := FileAccess.get_file_as_string("res://goals.gd")
	var spot_at: int = gsrc.find("var spot := Spotlight.hero(save)")
	_expect(spot_at > gsrc.rfind("\"Level up %s\"") and spot_at > gsrc.find("The lab is free") and spot_at < gsrc.find("var st := stage_goal(int(save.get(\"stage_unlocked\", 1)))"), "spotlight fix: Home's line comes after the level, shard, base, hero, mission and lab lines, before the stage goal")
	var sv := {"stage_unlocked": 99}
	_expect(Spotlight.goal_due(sv), "spotlight fix: the line is due on a day it was not shown")
	Spotlight.goal_shown(sv)
	_expect(not Spotlight.goal_due(sv), "spotlight fix: ... and not again that day")
	var sh := Spotlight.hero(sv)
	var duty := "rook" if sh != "rook" else "sparks"
	var gs := {"coins": 0, "stage_unlocked": 99, "pilot_xp": 0, "boss_gift": 2, "hero": {"selected": duty, "owned": [duty, sh], "levels": {duty: 20, sh: 20}, "tiers": {duty: 1, sh: 1}}}
	Spotlight.goal_shown(gs)
	_expect(not String(Goals.next(gs).text).begins_with("Spotlight"), "spotlight fix: once shown today, Home's goal line moves on (%s)" % Goals.next(gs).text)
	gs["coins"] = 999999
	_expect(not String(Goals.next(gs, true).text).begins_with("Spotlight"), "spotlight fix: a level he can buy comes first (%s)" % Goals.next(gs, true).text)
# ==== CORE TAP (LONGEVITY-MAP.md, REVIEW-fz-core.md, 2026-12-04) ====
# One tap on the core fires the hero's move and the base layer, each on its own timer; a drag never fires it; the
# phone's mouse copy of a touch is one tap; the bounty and twist switches still hold; 2 / 3 of a theme add a taste.
func _ct_ev(kind: String, p: Vector2, down: bool = true, idx: int = 0) -> InputEvent:
	if kind == "touch":
		var t := InputEventScreenTouch.new()
		t.position = p
		t.pressed = down
		t.index = idx
		return t
	if kind == "drag":
		var d := InputEventScreenDrag.new()
		d.position = p
		d.index = idx
		return d
	if kind == "motion":
		var m := InputEventMouseMotion.new()
		m.position = p
		return m
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.position = p
	mb.pressed = down
	return mb

func _check_core_tap() -> void:
	var src := FileAccess.get_file_as_string("res://battle.gd")
	_expect(not src.contains("_ult_btn") and not src.contains("_pulse_btn") and not src.contains("_ult_rect"), "core tap: the ability button bottom left and the core's own button are gone")
	_expect(src.contains("\t_core_input(event)") and src.substr(src.find("func _draw_lesson("), 200).contains("_core_eye()"), "core tap: the fight reads the tap in _input, and the stage-1 lesson points at the core")
	var B = load("res://battle.gd")
	var bn = B.new()
	bn.stage_unlocked = 20
	bn._hero_id = "rook"
	bn.shield_max = 100.0
	bn.shield = 50.0
	bn.hull_max = 100.0
	bn.hull = 100.0
	# both ready: one tap fires both, each starts its own wait
	bn._ult_t = 0.0
	bn._pulse_t = 0.0
	var ab0: int = bn._abilities_used
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 1 and is_equal_approx(bn._ult_t, bn._ult_cd) and is_equal_approx(bn._pulse_t, bn._pulse_wait()) and bn._pulse_live > 0.0, "core tap: both ready, one tap fires the hero's move and the pulse")
	# only the hero's move ready: the base layer keeps its wait
	bn._ult_t = 0.0
	bn._pulse_t = 33.0
	bn._pulse_live = 0.0
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 2 and is_equal_approx(bn._pulse_t, 33.0) and is_zero_approx(bn._pulse_live), "core tap: two timers, the hero's move fires alone while the base layer charges")
	# only the base ready
	bn._ult_t = 9.0
	bn._pulse_t = 0.0
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 2 and is_equal_approx(bn._ult_t, 9.0) and bn._pulse_live > 0.0, "core tap: the base layer fires alone while the hero's move charges")
	_expect(not bn._core_tap(), "core tap: nothing ready, nothing fires")
	# the switches: a bounty with no pulse still fires the hero's move; one with no ability still fires the pulse
	bn._pulse_live = 0.0
	bn.bounty = "no_pulse"
	bn._ult_t = 0.0
	bn._pulse_t = 0.0
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 3 and is_zero_approx(bn._pulse_t), "core tap: bounty 'no_pulse', the tap fires the hero's move only")
	bn.bounty = "no_ability"
	bn._ult_t = 0.0
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 3 and is_zero_approx(bn._ult_t) and bn._pulse_t > 0.0, "core tap: bounty 'no_ability', the tap fires the pulse only")
	bn.bounty = ""
	bn._mods = ["no_turrets"]
	bn._ult_t = 0.0
	bn._pulse_t = 0.0
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 4 and is_zero_approx(bn._pulse_t), "core tap: the 'Base offline' twist, the tap still fires the hero's move")
	bn._mods = []
	bn.stage_unlocked = 3
	bn._ult_t = 0.0
	bn._pulse_t = 0.0
	_expect(bn._core_tap() and bn._abilities_used == ab0 + 5 and is_zero_approx(bn._pulse_t), "core tap: before stage %d the tap is the hero's move alone" % int(B.PULSE_FROM))
	bn.stage_unlocked = 20
	# THE FINGER: a tap on the core fires; a drag that starts on it, or a touch that starts elsewhere, never does
	var eye: Vector2 = bn._core_eye()
	var taps := func(evs: Array) -> int:
		bn._ult_t = 0.0
		bn._pulse_t = 0.0
		bn._ct = {}
		bn._ct_last_ms = -100000
		var n0: int = bn._core_taps
		for ev in evs:
			bn._core_input(ev)
		return bn._core_taps - n0
	_expect(taps.call([_ct_ev("mouse", eye + Vector2(5, 3)), _ct_ev("mouse", eye + Vector2(6, 4), false)]) == 1, "core tap: a click on the core fires")
	_expect(taps.call([_ct_ev("touch", eye), _ct_ev("mouse", eye), _ct_ev("touch", eye, false), _ct_ev("mouse", eye, false)]) == 1, "core tap: a phone's touch and its mouse copy are ONE tap")
	_expect(taps.call([_ct_ev("mouse", eye), _ct_ev("touch", eye), _ct_ev("mouse", eye, false), _ct_ev("touch", eye, false)]) == 1, "core tap: ... in either order")
	_expect(taps.call([_ct_ev("touch", eye), _ct_ev("drag", eye + Vector2(40, -20)), _ct_ev("drag", eye + Vector2(2, 1)), _ct_ev("touch", eye + Vector2(2, 1), false)]) == 0, "core tap: a touch that began on the core and became a drag (steering) never fires")
	_expect(taps.call([_ct_ev("mouse", eye + Vector2(0, -150)), _ct_ev("motion", eye), _ct_ev("mouse", eye, false)]) == 0, "core tap: a drag that ends on the core never fires")
	_expect(taps.call([_ct_ev("mouse", eye + Vector2(float(B.CORE_TAP_R) + 6.0, 0)), _ct_ev("mouse", eye + Vector2(float(B.CORE_TAP_R) + 6.0, 0), false)]) == 0, "core tap: a tap beside the core (past CORE_TAP_R) does nothing")
	_expect(taps.call([_ct_ev("touch", eye + Vector2(0, -300), true, 0), _ct_ev("touch", eye, true, 1), _ct_ev("drag", eye + Vector2(60, -300), 0), _ct_ev("touch", eye + Vector2(60, -300), false, 0), _ct_ev("touch", eye, false, 1)]) == 1, "core tap: a second finger taps the core while the first steers: one tap, the steering finger's lift is not it")
	# THE THEME BONUS GROWS: 2 = a small taste, 3 = a stronger one, 4 = the power itself (no taste then)
	_expect(Base.core_taste_for(["shield_gen", "plating"]) == {"th": "fortress", "step": 2} and Base.core_taste_for(["shield_gen", "plating", "repair_bay"]) == {"th": "fortress", "step": 3}, "core tap: 2 / 3 of Fortress give its taste at step 2 / 3")
	_expect(Base.core_taste_for(Array(Base.THEMES["war_machine"].bld)).is_empty() and Base.core_taste_for(["medbay"]).is_empty(), "core tap: a whole theme (its own power) or one building alone: no taste")
	_expect(Base.taste_text({"th": "fortress", "step": 2}) == "+ Bastion Burst, small", "core tap: the Core tab's taste line (%s)" % Base.taste_text({"th": "fortress", "step": 2}))
	bn.enemies = []
	var bug: Dictionary = bn._make_enemy("scout", Vector2(240.0, bn.BASE_Y - 200.0), true)
	bn.enemies.append(bug)
	for step in [2, 3]:
		bn._base_slots = ["shield_gen", "plating", "repair_bay" if step == 3 else "", ""]
		bn._theme_full = ""
		bn._pulse_theme = ""
		bn._pulse_kind = "shield_gen"
		bug.freeze_t = 0.0
		bug.pos = Vector2(240.0, bn.BASE_Y - 200.0)
		bn._pulse_live = 0.0
		bn._pulse_shape([])
		var k: float = float(B.CORE_THEME_K[step])
		_expect(bn._core_part_did >= 1.0 and is_equal_approx(float(bug.freeze_t), float(B.TP_BASTION_STUN) * k) and is_equal_approx(bn._pulse_live, float(B.PULSE_WALL_ADD) + float(B.TP_BASTION_WALL) * k), "core tap: Fortress at %d, a %d%% Bastion Burst on top of Pod 1's extra" % [step, roundi(k * 100.0)])
	bn._base_slots = ["", "", "", ""]
	# the words
	_expect(Base.CORE_LINE.contains("hero") and Base.CORE_LINE.contains("core") and String(Unlocks.UNLOCKS.ability.text).contains("core"), "core tap: the Core tab and the unlock card say the core fires the hero's move")
	bn.free()
	print("core tap: checked (%d failures in all so far)" % fails)
# ==== END CORE TAP ====

# ==== CORE TAP REVIEW (REVIEW-fz-core.md "Fixed after review", 2026-12-04) ====
# A touch the phone cancels is never a tap; Starfall at 3 hurts a boss less per minute than the whole theme; the base
# ring has its own colour (never the hero's); one open layer never glows gold for the hero; the lesson's new save key.
func _check_core_tap_review() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	bn.stage_unlocked = 20
	bn._hero_id = "rook"
	var eye: Vector2 = bn._core_eye()
	var taps := func(evs: Array) -> int:
		bn._ult_t = 0.0
		bn._pulse_t = 0.0
		bn._ct = {}
		bn._ct_last_ms = -100000
		var n0: int = bn._core_taps
		for ev in evs:
			bn._core_input(ev)
		return bn._core_taps - n0
	var cut := InputEventScreenTouch.new()
	cut.position = eye
	cut.pressed = false
	cut.canceled = true
	_expect(taps.call([_ct_ev("touch", eye), cut]) == 0, "core tap review: a touch the phone cancels (gesture bar, shade, palm) never fires")
	_expect(taps.call([_ct_ev("touch", eye), _ct_ev("mouse", eye), cut, _ct_ev("mouse", eye, false)]) == 0, "core tap review: ... nor does its mouse copy lifting after it")
	_expect(taps.call([_ct_ev("touch", eye), _ct_ev("touch", eye, false)]) == 1, "core tap review: a plain touch still fires after a cancel")
	# Starfall: per minute, 2 < 3 < the whole theme, against a boss and against a bug
	var boss_id := ""
	for id in StageData.ENEMIES:
		if StageData.is_boss(String(id)):
			boss_id = String(id)
			break
	var per_min := func(id: String, k: float) -> float:
		bn.enemies = []
		var e: Dictionary = bn._make_enemy(id, Vector2(240.0, bn.BASE_Y - 220.0), true)
		e["arrived"] = true   # (a boss is hurt only once she has arrived)
		bn.enemies.append(e)
		var hp0: float = float(e.hp)
		bn._core_star_taste(k)
		return (hp0 - float(e.hp)) / float(e.hp_max) * 60.0 / float(B.PULSE_CD)
	var whole_boss: float = float(B.NOVA_BOSS) * 60.0 / (float(B.PULSE_CD) * float(B.NOVA_WAIT_K))
	var b2: float = per_min.call(boss_id, float(B.CORE_THEME_K[2]))
	var b3: float = per_min.call(boss_id, float(B.CORE_THEME_K[3]))
	_expect(boss_id != "" and b2 > 0.0 and b2 < b3 and b3 < whole_boss, "core tap review: Starfall vs a boss per minute: 2 = %.1f%%, 3 = %.1f%%, whole theme = %.1f%%" % [b2 * 100.0, b3 * 100.0, whole_boss * 100.0])
	var s3: float = per_min.call("scout", float(B.CORE_THEME_K[3])) * float(B.PULSE_CD) / 60.0
	_expect(s3 > 0.0 and s3 < float(B.TP_GOLD_HP), "core tap review: Starfall at 3 takes %.0f%% of a bug, under Gold Rush's whole power (%.0f%%)" % [s3 * 100.0, float(B.TP_GOLD_HP) * 100.0])
	bn.enemies = []
	# the rings: the base ring's colour is its own; a Solar hero's ring turns flame so it never reads as the base's gold
	var src := FileAccess.get_file_as_string("res://battle.gd")
	var rings := src.substr(src.find("func _draw_core_rings("), 2600)
	_expect(rings.contains("var bcol: Color = CORE_GOLD.darkened(CORE_GOLD_DIM)") and not rings.contains("_pulse_col()"), "core tap review: the base ring is dim gold filling, gold full, never the building's colour")
	_expect(rings.contains("var all_full: bool = hero_on and base_on and h_full and b_full"), "core tap review: with one layer open a full ring glows in its own colour (gold only means the base)")
	for hid in Heroes.ROSTER:
		bn._hero_id = String(hid)
		var hc: Color = bn._core_hero_col()
		var d := Vector3(hc.r - B.CORE_GOLD.r, hc.g - B.CORE_GOLD.g, hc.b - B.CORE_GOLD.b).length()
		_expect(d >= 0.25, "core tap review: %s's ring (%s) reads apart from the base's gold" % [String(hid), hc.to_html(false)])
	bn._hero_id = "ember"
	_expect(bn._core_hero_col() == B.CORE_HERO_GOLD_SWAP, "core tap review: a Solar hero's ring is flame orange")
	# the lesson: a new save key, and an old save that learned the button is shown it again on the core
	var due := src.substr(src.find("func _lesson_due("), 500)
	_expect(due.contains("\"core_taught\"") and due.contains("stage == 1 or bool(sv.get(\"ability_taught\", false))") and src.contains("_write_save({\"core_taught\": true})"), "core tap review: the lesson is kept as core_taught; an old ability_taught save is taught the core once")
	bn.free()
	print("core tap review: checked (%d failures in all so far)" % fails)
# ==== END CORE TAP REVIEW ====

# ==== FREEZE INTEGRATION (REVIEW-fz-integrated.md): where two freeze items touch the same thing ====
func _check_fz_integrated() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	# Heat (item 6) joins Home's endless goal line (item 5): one day in Goals.HEAT_GOAL_EVERY, after an Expedition under way
	_expect(Goals.heat_goal({"stage_unlocked": 41}).is_empty(), "fz integ: no Heat line before the Campaign is beaten")
	var hs := {"stage_unlocked": 61}
	var h1 := Goals.heat_goal(hs)
	_expect(String(h1.get("text", "")) == "Heat 1 is open: %s" % String(StageData.AREAS[0].name) and int(h1.get("stage", 0)) == Heat.boss_stage(0) and (h1.get("go", [0]) as Array).is_empty(), "fz integ: the Heat line names planet 1's first step and selects its boss stage (%s)" % str(h1))
	hs["heat"] = {"0": {"best": Heat.MAX, "pick": 3}}
	_expect(int(Goals.heat_goal(hs).get("stage", 0)) == Heat.boss_stage(1), "fz integ: planet 1 at Heat 10, the line moves to planet 2")
	var on_day: bool = Promotion.day() % Goals.HEAT_GOAL_EVERY == 0
	_expect(bool(Goals.endless_goal(hs).get("heat", false)) == on_day, "fz integ: the Heat line takes its day in %d, no more (today %s)" % [Goals.HEAT_GOAL_EVERY, str(on_day)])
	hs["run"] = {"exp": 1}
	_expect(String(Goals.endless_goal(hs).text) == "Your Expedition is waiting", "fz integ: an Expedition under way comes before Heat")
	# promises (the round chip slot) + rotation (the Catch-up price) on the weapon line of the Heroes page
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	_expect(gsrc.contains("[Chips.open_slots(lv), Chips.SLOT_COUNT]") and gsrc.contains("var cost := _wpn_price(lv)\n\t_upgrade_btn.disabled"), "fz integ: the weapon line counts the round chip slot and the Catch-up price")
	# Heat stays off in Horde, Boss Rush and Expeditions (the modes' one scale is their own)
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	var hl := bsrc.substr(bsrc.find("func _heat_load("), 400)
	_expect(hl.contains("horde") and hl.contains("boss_rush") and hl.contains("run_mode"), "fz integ: Heat is never read in Horde, Boss Rush or an Expedition")
	DevTools.on = dev0
	print("fz integration: checked (%d failures in all so far)" % fails)
# ==== END FREEZE INTEGRATION ====

# ==== OVERNIGHT FIGHT FIXES (REVIEW-overnight-fight.md, 2026-12-05) ====
func _check_overnight_fight() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	bn.stage_unlocked = 60
	bn._hero_id = "rook"
	# 1. Evasive gets ONE roll against an escort's dive, not one a frame
	bn.soldier_pos = Vector2(240.0, 600.0)
	bn.pilot_hp = 100.0
	bn.pilot_hp_max = 100.0
	var e: Dictionary = {"state": "dive", "pos": Vector2(240.0, 600.0), "dive_v": Vector2(0.0, 250.0), "target": Vector2(240.0, 800.0), "r": 12.0, "speed": 100.0}
	bn._hc_evade = 1.0   # this roll misses for sure
	bn._escort_step(e, 1.0 / 60.0)
	_expect(e.has("esc_miss") and not e.has("esc_hit"), "overnight fight: an escort dive Evasive dodged is marked as missed")
	bn._hc_evade = 0.0   # a re-roll would now land
	bn.inv_t = 0.0
	bn._escort_step(e, 1.0 / 60.0)
	_expect(not e.has("esc_hit") and is_equal_approx(float(bn.pilot_hp), 100.0), "overnight fight: the dodged dive does not roll again on the next frame (hp %.1f)" % float(bn.pilot_hp))
	var src := FileAccess.get_file_as_string("res://battle.gd")
	_expect(src.contains("e.erase(\"aimed\")\n\t\t\t\te.erase(\"esc_miss\")"), "overnight fight: the escort's next dive rolls afresh")
	# 2. Heat's field ceiling: never more bugs at once than the plain campaign's fullest sky
	var top: int = bn._field_top()
	_expect(top >= 60 and top <= 72, "overnight fight: the Heat ceiling is stage 60's field cap (%d)" % top)
	bn.stage = 59
	bn.heat = 10
	bn._heat_top = 60
	bn.wave_index = 12
	var raw: int = roundi(bn._crowd(float(B.CROWD_CAP)) * bn._heat_n())
	_expect(raw > top, "overnight fight: Heat 10 at stage 59 asked for %d on the field (ceiling %d)" % [raw, top])
	bn.enemies = []
	for i in top:
		bn.enemies.append({"pos": Vector2(240.0, 200.0)})
	bn.wave_queue = ["scout", "scout", "scout", "scout"]
	bn.wave_spawn_t = 0.0
	bn._spawn_step(1.0 / 60.0)
	_expect(bn.enemies.size() == top and bn.wave_queue.size() == 4, "overnight fight: a full Heat sky spawns nothing more (%d live)" % bn.enemies.size())
	bn.enemies.resize(top - 3)
	_expect(bn._heat_room(10) == 3, "overnight fight: a group is cut to the room left (%d)" % bn._heat_room(10))
	bn.heat = 0
	_expect(bn._heat_room(10) == 10, "overnight fight: plain fights are not cut")
	bn.enemies = []
	bn.wave_queue = []
	# 3. the core-tap re-teach never slows an AUTO fight
	bn.stage = 5
	bn.wave_index = 0
	for i in 5:
		var m: Dictionary = bn._make_enemy("scout", Vector2(80.0 + 70.0 * i, 300.0), true)
		bn.enemies.append(m)
	bn._ult_t = 0.0
	bn._lesson = 1
	bn.auto_on = true
	bn._lesson_step(0.1)
	_expect(bn._lesson == 1, "overnight fight: the re-teach waits while AUTO plays")
	bn.auto_on = false
	bn._lesson_step(0.1)
	_expect(bn._lesson == 3, "overnight fight: ... and comes when he plays by hand")
	_expect(is_equal_approx(float(bn._lesson_step(0.1)), 0.1 * float(B.LESSON_SLOW)), "overnight fight: by hand the world waits for his tap")
	bn.auto_on = true
	_expect(is_equal_approx(float(bn._lesson_step(0.1)), 0.1), "overnight fight: AUTO switched on mid-lesson runs the world at full speed")
	bn.enemies = []
	bn.free()
	print("overnight fight: checked (%d failures in all so far)" % fails)
# ==== END OVERNIGHT FIGHT FIXES ====

# ==== OVERNIGHT HEROES (REVIEW-overnight-heroes.md): three confirmed bugs of the heroes area, fixed ====
func _check_overnight_heroes() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	# 1. an Anomaly week (Events.kit_save) fights with the default hero chips, never the player's own
	for th in Events.THEMES:
		if not th.has("loadout"):
			continue
		var lh := String(th.loadout.hero)
		var bought := ["keen", "boss", "heavy", "plating", "magnet"]
		var real := {"stage_unlocked": 13, "event_theme_test": String(th.id),
			"hero": {"selected": "rook", "owned": ["rook", lh], "levels": {"rook": 7, lh: 30}, "tiers": {"rook": 1, lh: 6}, "def": {}, "shards": {}},
			"hero_chips": {"owned": bought, "fit": {lh: ["boss", "heavy", "plating", "magnet", "keen"]}}}
		var was := JSON.stringify(real)
		var kl := HeroChips.live(Events.kit_save(real, 12), lh)
		var dl := HeroChips.live({}, lh)
		_expect(is_zero_approx(float(kl.boss)) and is_zero_approx(float(kl.crit_dmg)) and is_zero_approx(float(kl.hp)) and is_equal_approx(float(kl.crit), float(dl.crit)) and float(kl.crit) > 0.0, "overnight heroes: anomaly %s fights with the default hero chips only (%s)" % [String(th.id), str(kl)])
		_expect(JSON.stringify(real) == was, "overnight heroes: anomaly %s leaves the player's own hero chips untouched" % String(th.id))
		real["hero_chips"] = {"owned": bought, "fit": {lh: ["", "", "", "", ""]}}
		_expect(float(HeroChips.live(Events.kit_save(real, 12), lh).crit) > 0.0, "overnight heroes: anomaly %s gives Keen Eye back to a hero whose owner took it out" % String(th.id))
	DevTools.on = dev0
	# 2. the roster's red "he can join" dot follows the save on a page already built
	var keep := Progress.read()
	var dev1: bool = DevTools.on
	DevTools.on = false
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 9000, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 25}, "tiers": {"rook": 3}, "shards": {"nyx": 500}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	gp._all_heroes()   # (HEROES PAGE, CHANGE: the faces of heroes you do not own live in the All heroes drawer)
	await process_frame
	var faces: Array = gp.get("_grid_faces")
	var ni := Heroes.ORDER.find("nyx")
	var oi := Heroes.ORDER.find("ember")
	if UIKit.CLEAN and faces.size() == Heroes.list().size():
		var nf: Control = faces[ni]
		var ef: Control = faces[oi]
		_expect(nf.get_node_or_null("Dot") != null and ef.get_node_or_null("Dot") == null, "overnight heroes: the red dot on the hero who can join, none on the one who cannot")
		gp.set("_view_id", "nyx")
		gp._on_unlock()
		await process_frame
		await process_frame
		_expect(Heroes.owned(Heroes.read(Progress.read()), "nyx"), "overnight heroes: Nyx joins")
		_expect(is_instance_valid(nf) and nf.get_node_or_null("Dot") == null, "overnight heroes: his red dot goes once he is unlocked on the page")
		var d := Progress.read()
		var h := Heroes.read(d)
		h.shards["ember"] = 500
		d["hero"] = Heroes.write(h)
		Progress.write(d)
		gp._paint_roster()
		await process_frame
		_expect(is_instance_valid(ef) and ef.get_node_or_null("Dot") != null, "overnight heroes: shards that complete a hero while the page is open light his dot")
	else:
		_expect(false, "overnight heroes: the clean roster was built (%d faces)" % faces.size())
	gp.queue_free()
	await process_frame
	# 3. buying a hero chip in the drawer refreshes the hero panel (the pill's "can fill" dot)
	Progress.write({"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 9000, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 25}, "tiers": {"rook": 3}}})
	gp = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	var pill := gp.find_child("LoadoutBtn", true, false) as Button
	_expect(pill != null and pill.get_node_or_null("Dot") == null, "overnight heroes: no dot on the Loadout button (his chips) before the buy")
	gp._hero_chip_sheet(1, "magnet", false)
	await process_frame
	var go := gp.find_child("HeroChipGo", true, false) as Button
	if go != null:
		go.pressed.emit()
	await process_frame
	await process_frame
	_expect(HeroChips.owned(Progress.read(), "magnet"), "overnight heroes: Gem Magnet bought in the drawer")
	pill = null
	for n in gp.find_children("LoadoutBtn", "Button", true, false):
		if not (n as Node).is_queued_for_deletion():
			pill = n as Button
	_expect(pill != null and pill.get_node_or_null("Dot") != null, "overnight heroes: the Loadout button (his chips) shows its 'can fill' dot right after the buy")
	gp.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev1
	print("overnight heroes: checked (%d failures in all so far)" % fails)
# ==== END OVERNIGHT HEROES ====

# ==== OVERNIGHT RESEARCH (2026-12-05, REVIEW-overnight-research.md): the confirmed research bugs, one check each ====
func _check_ov_research() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var now := Research.now()
	# 1. a node running in a save from before the levels was paid WHOLE: it finishes whole, also after a rush
	var old := {"stage_unlocked": 30, "crystals": 999, "research_tree": {"done": ["R", "D1", "D2", "D3", "X1", "X2", "W1", "W2"], "active": "D4", "done_at": now + 3000, "hw": now, "last": "D4"}}
	var ro := Research.read(old)
	_expect(bool(ro.whole) and Research.run_name(ro) == Research.node_name("D4"), "ov research: an old running node is read as the whole node (%s)" % Research.run_name(ro))
	_expect(Research.rush(old) == "" and bool(old.research_tree.get("whole", false)), "ov research: a rush keeps the whole mark in the save")
	_expect(Research.collect(old) == "D4" and Research.is_done(Research.read(old), "D4") and not old.research_tree.has("whole") and Research.idle(old), "ov research: collected, the whole node is done and the mark is gone")
	var nw := {"stage_unlocked": 30, "coins": 999999, "crystals": 999, "parts": {"alloy": 99999, "cell": 99999}, "research_tree": {"done": ["R"]}}
	_expect(Research.start(nw, "D1") == "" and not bool(Research.read(nw).whole) and not nw.research_tree.has("whole"), "ov research: a level started now is never marked whole")
	Research.rush(nw)
	_expect(Research.collect(nw) == "D1" and Research.levels_done(Research.read(nw), "D1") == 1 and not Research.is_done(Research.read(nw), "D1"), "ov research: a new level 1 still finishes as level 1")
	# 2. the Lab's red dot on Home says the lab is free only when something can be started (the Welcome back sheet
	# that said it too went 2026-12-05)
	var broke := {"stage_unlocked": 30, "coins": 0, "research_tree": {"done": ["R"]}}
	var rich := {"stage_unlocked": 30, "coins": 999999, "parts": {"alloy": 99999, "cell": 99999}, "research_tree": {"done": ["R"]}}
	var hub_rs: GDScript = load("res://hub.gd")
	_expect(Research.idle(broke) and not bool(hub_rs.call("home_marks", broke).ResearchButton) and bool(hub_rs.call("home_marks", rich).ResearchButton), "ov research: the Lab's dot names a free lab only when a level can start")
	# 6. the shade's top inset is cached (no JNI call a frame)
	var pgs := FileAccess.get_file_as_string("res://research_page.gd")
	var sh := pgs.substr(pgs.find("func _draw_shade("), 300)
	_expect(sh.find("SafeAreaMargin") < 0 and sh.find("_top_inset()") >= 0 and pgs.find("\t_top_in = -1.0") >= 0, "ov research: the shade reads the cached top inset, cleared on a resize")
	# 3 + 4. the page: a READY level elsewhere says Collect first; a tap under the top bar's shade selects nothing
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 30, "coins": 50000, "hints_on": false, "tips": ["research"], "parts": {"alloy": 9999, "cell": 9999},
		"research_tree": {"done": ["R", "D1", "X1"], "active": "D2", "done_at": now - 5, "run_s": 600, "hw": now}})
	var pg: Control = (load("res://research_page.tscn") as PackedScene).instantiate()
	root.add_child(pg)
	await process_frame
	await process_frame
	pg.call("_select", "W1", false)
	var slot: Control = pg.get("_b_slot")
	var btxt := ""
	for c in slot.get_children():
		if c is Button:
			btxt = (c as Button).text
	_expect(btxt == "Collect first", "ov research: the bench says 'Collect first' while the lab waits to be collected (%s)" % btxt)
	var pz: PanZoom = pg.get("_pz")
	var nid := "D3"
	var wn: Vector2 = load("res://research_page.gd").wpos(nid)
	pz.zoom = 1.0
	pz.off = wn - Vector2(240.0, 60.0)   # (the node 60 px from the top: under the chips, whatever the window's height)
	var sy := pz.to_screen(wn).y
	pg.call("_select", "R", false)
	pg.call("_on_tap", wn)
	var under := String(pg.get("_sel"))
	pz.show_at(wn, 1.0)
	pg.call("_on_tap", wn)
	_expect(sy < 104.0 and under == "R" and String(pg.get("_sel")) == nid, "ov research: a tap on a node under the top shade (y %.0f) selects nothing; in the open it does (%s / %s)" % [sy, under, String(pg.get("_sel"))])
	pg.queue_free()
	await process_frame
	Progress.write(keep)
	# 5. a touch the system cancels is never a tap
	var z := PanZoom.new()
	root.add_child(z)
	z.size = Vector2(480, 960)
	z.world_size = load("res://research_page.gd").world_size()
	z.show_at(Vector2(600, 900), 1.0)
	var taps: Array = []
	z.tapped.connect(func(w: Vector2) -> void: taps.append(w))
	var dn := InputEventScreenTouch.new()
	dn.index = 0
	dn.position = Vector2(240, 500)
	dn.pressed = true
	z._gui_input(dn)
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.position = Vector2(242, 502)
	up.pressed = false
	up.canceled = true
	z._gui_input(up)
	_expect(taps.is_empty() and not z.moving(), "ov research: a touch cancelled by the system (back swipe) is no tap")
	up.canceled = false
	z._gui_input(dn)
	z._gui_input(up)
	_expect(taps.size() == 1, "ov research: a plain lift is still a tap")
	z.queue_free()
	# 7. the lab badge: no disk read while nobody wrote the save, never in the middle of a motion
	var host := Control.new()
	root.add_child(host)
	var bd := ResearchBadge.attach(host)
	var s0: Dictionary = bd.get("_save")
	bd.call("_on_timer")
	_expect(UIKit.mo().count() > 0 or is_same(s0, bd.get("_save")), "ov research: the badge's 10-second look reuses the save while nobody wrote it")
	var ks := Progress.read()
	ks["ov_probe"] = now   # (a real change: an unchanged write is skipped)
	Progress.write(ks)
	bd.call("_on_timer")
	_expect(UIKit.mo().count() > 0 or not is_same(s0, bd.get("_save")), "ov research: a written save is read again")
	var bsrc := FileAccess.get_file_as_string("res://research_badge.gd")
	_expect(bsrc.substr(bsrc.find("func _on_timer("), 160).contains("UIKit.mo().count() > 0"), "ov research: the badge skips its look while a motion runs")
	host.queue_free()
	Progress.write(keep)
	DevTools.on = dev0
	print("ov research: checked (%d failures in all so far)" % fails)
# ==== END OVERNIGHT RESEARCH ====

# ==== OVERNIGHT ECONOMY FIXES (REVIEW-overnight-economy.md, 2026-12-05) ====
func _check_overnight_economy() -> void:
	var keep := Progress.read()
	var dev0: bool = DevTools.on
	DevTools.on = false
	var today := Progress.today()
	# 1. the 3-star daily quest's tile says what it counts
	var QUESTS = load("res://quests.gd")
	var pdef := {}
	for m in Progress.DAILY_POOL:
		if String(m.id) == "d_perfect1":
			pdef = m
	var ptitle: String = QUESTS.short_title(pdef)
	_expect(ptitle.contains("3 stars"), "economy fix: the 3-star daily quest's tile says 3 stars (%s)" % ptitle)
	# 2. a claim across the week / day turn pays nothing and says so (no coins fly)
	Progress.write({"stage_unlocked": 12, "hints_on": false})
	var qp: Control = (load("res://quests.tscn") as PackedScene).instantiate()
	root.add_child(qp)
	await process_frame
	Progress.write({"stage_unlocked": 12, "hints_on": false, "coins": 0, "stats": {"kills": 5000.0},
		"weekly": {"week": Progress.week() - 1, "base": {"kills": 0.0}, "claimed": [], "paid": 0}})
	var wpaid: bool = qp.call("_claim_week_goal", "w_kill800")
	_expect(not wpaid and int(Progress.read().get("coins", 0)) == 0, "economy fix: a week goal claimed after Monday 00:00 UTC says it paid nothing")
	Progress.write({"stage_unlocked": 12, "hints_on": false, "coins": 0, "stats": {"kills": 5000.0},
		"weekly": {"week": Progress.week(), "base": {"kills": 0.0}, "claimed": [], "paid": 0}})
	wpaid = qp.call("_claim_week_goal", "w_kill800")
	_expect(wpaid and int(Progress.read().get("coins", 0)) > 0, "economy fix: a week goal claimed in its week pays and says so")
	Progress.write({"stage_unlocked": 12, "hints_on": false, "coins": 0, "stats": {"perfect": 1.0},
		"daily": {"day": today - 1, "ids": ["d_perfect1"], "base": {"perfect": 0.0}, "claimed": []}})
	var dpaid: bool = qp.call("_claim_daily_q", "d_perfect1")
	_expect(not dpaid and int(Progress.read().get("coins", 0)) == 0, "economy fix: a daily quest claimed after midnight UTC says it paid nothing")
	var qsrc := FileAccess.get_file_as_string("res://quests.gd")
	_expect(qsrc.contains("\tif paid:\n\t\t_pay_fx(card, got)"), "economy fix: the claim flies coins only when it paid")
	qp.queue_free()
	await process_frame
	# 3. the beacon and Forge daily limits hold when the phone clock is set back
	var bst := Beacons.state({"beacon": {"day": today + 1, "b1": Beacons.DAY_ONE, "b10": Beacons.DAY_TEN}})
	_expect(int(bst.b1) == Beacons.DAY_ONE and int(bst.b10) == Beacons.DAY_TEN and int(bst.day) == today + 1, "economy fix: a clock set back keeps the beacon day's counts (%s)" % str(bst))
	_expect(int(Beacons.state({"beacon": {"day": today - 1, "b1": 4, "b10": 1}}).b1) == 0, "economy fix: a new day still resets the beacon counts")
	var rcp := Materials.recipe("barrel")
	_expect(not rcp.is_empty() and Materials.daily_left({"forge_daily": {"day": today + 1, "barrel": int(rcp.get("daily", 0))}}, rcp) == 0, "economy fix: a clock set back keeps the Forge's day count")
	# 4. the summary's crystal OPEN ANOTHER / OPEN 10 MORE asks first, as the bay's buttons do
	var ssrc := FileAccess.get_file_as_string("res://store.gd")
	var bsrc := FileAccess.get_file_as_string("res://beacon_page.gd")   # (beacons open on their own platform since 2026-12-05)
	var ba := bsrc.substr(bsrc.find("func _buy_open("), 700)
	var pa := ssrc.substr(ssrc.find("func _pod_again_crystals("), 400)
	_expect(bsrc.contains("_buy_open(n, kind))") and ba.contains("UIKit.confirm(") and ssrc.contains("_pod_again_crystals.bind(tier, n, price)") and pa.contains("_spend_ok("), "economy fix: a crystal opening's 'again' asks once from 100 crystals (a beacon's always asks)")
	# 5. the Store tab's dot for a 30-day prize put off with Later
	var STORE = load("res://store.gd")
	var msv := {"stage_unlocked": 27, "attend": {"day": 3, "last": today}, "month": {"n": 2, "owed": [30]}, "store_free": {"chest_u": int(STORE.now_s())}}
	var mdots: Array = STORE.tab_dot_list(msv)
	_expect(bool(mdots[0]), "economy fix: a waiting 30-day prize lights the Store tab (%s)" % str(mdots))
	# 6 + 7. the Gifts drawer offers a prize owed from the last round; a new UTC day refills the open Store
	Progress.write({"stage_unlocked": 27, "selected_stage": 26, "coins": 5000, "crystals": 500, "hints_on": false, "tips": ["calendar"],
		"attend": {"day": 1, "last": today - 1}, "month": {"n": 30, "owed": [30]}, "store_free": {"chest_u": int(STORE.now_s())}})
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	await process_frame
	await process_frame
	st.call("_gifts_drawer")
	await process_frame
	var gd := st.find_child("GiftsDrawer", true, false)
	_expect(gd != null and gd.find_child("MonthPrize30", true, false) != null, "economy fix: the Gifts drawer can claim day 30's prize owed from the last round")
	if gd != null:
		UIKit.close_sheet(gd as Control)
	_expect(st.find_child("DayWatch", true, false) is Timer, "economy fix: the Store watches for a new UTC day")
	var pg: VBoxContainer = st.get("_page")   # (the tab open now: a link left by an earlier check may open another)
	var first0: Node = pg.get_child(0) if pg != null and pg.get_child_count() > 0 else null
	var had_first: bool = first0 != null
	st.set("_day_seen", today - 1)
	st.call("_day_check")
	await process_frame
	_expect(int(st.get("_day_seen")) == today and had_first and (not is_instance_valid(first0) or first0.is_queued_for_deletion() or first0.get_parent() != pg), "economy fix: a new UTC day refills the open Store page (tab %s, first %s)" % [str(st.get("tab")), str(had_first)])
	st.queue_free()
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)
	print("overnight economy: checked (%d failures in all so far)" % fails)
# ==== END OVERNIGHT ECONOMY FIXES ====

# ==== OVERNIGHT MENUS (REVIEW-overnight-menus.md): fixes of the menus review, 2026-12-05 ====
func _om_list(host: Control) -> KineticScroll:
	var ks := KineticScroll.new()
	ks.position = Vector2(0, 100)
	ks.size = Vector2(480, 600)
	host.add_child(ks)
	var col := VBoxContainer.new()
	for i in 40:
		var row := Button.new()
		row.text = "Row %d" % i
		row.custom_minimum_size = Vector2(440, 60)
		col.add_child(row)
	ks.set_content(col)
	return ks

func _om_motion(p: Vector2, mask: int) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = p
	mm.global_position = p
	mm.button_mask = mask
	root.push_input(mm, true)

func _check_overnight_menus() -> void:
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	var nav := Button.new()   # a bar button outside the list (the hover a tap there leaves behind)
	nav.position = Vector2(0, 20)
	nav.size = Vector2(120, 60)
	host.add_child(nav)
	var ks := _om_list(host)
	await process_frame
	await process_frame
	await process_frame
	_expect(ks.max_scroll() > 100.0, "overnight menus: the test list can scroll (%.0f)" % ks.max_scroll())
	# 1a. a hover left on a bar button from an earlier touch does not stop a quick flick on the list
	# (the phone case: this touch's press and its first move reach the list only, so the GUI's hover is the earlier one)
	_om_motion(Vector2(60, 50), 0)   # plain hover over the bar button (no button down)
	await process_frame
	var hov := root.gui_get_hovered_control()
	_expect(hov == nav, "overnight menus: (setup) the hover sits on the bar button (%s)" % str(hov))
	ks._down(Vector2(240, 500))
	ks._move(Vector2(240, 440))   # one move, already well past SLOP (a phone batches moves)
	_expect(ks._state == KineticScroll.DRAG, "overnight menus: a flick takes the list even with a hover left on the bar (state %d)" % ks._state)
	ks._up(Vector2(240, 430))
	ks.scroll_to(0.0, false)
	await process_frame
	# 1b. a pop-up layer drawn over the list (UIKit.dialog) keeps the drag, whatever hover a scroll before left behind
	_om_motion(Vector2(240, 500), 0)   # the hover left on a row of the list
	await process_frame
	var row_hov := root.gui_get_hovered_control()
	_expect(row_hov != null and ks.is_ancestor_of(row_hov), "overnight menus: (setup) the hover sits on a row of the list (%s)" % str(row_hov))
	var layer := Control.new()
	layer.position = Vector2.ZERO
	layer.size = Vector2(480, 960)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(layer)
	for at: Vector2 in [Vector2(240, 500), Vector2(240, 300)]:   # on that row, and away from it
		ks._down(at)
		ks._move(at + Vector2(0, -60))
		_expect(ks._state != KineticScroll.DRAG, "overnight menus: a drag on a pop-up over the list is not the list's (at %s, state %d)" % [str(at), ks._state])
		ks._up(at + Vector2(0, -70))
		ks._stop_motion()
	layer.free()
	ks._stop_motion()
	ks.scroll_to(0.0, false)
	await process_frame
	# 4. a list left DOWN (its lift taken by something else) does not scroll with plain mouse hover
	_sw_ev_down(Vector2(240, 500))
	_expect(ks._state == KineticScroll.DOWN, "overnight menus: a press on the list leaves it DOWN (state %d)" % ks._state)
	_om_motion(Vector2(240, 300), 0)
	_expect(ks._state == KineticScroll.IDLE, "overnight menus: a move with no button down ends a list left DOWN (state %d)" % ks._state)
	_om_motion(Vector2(240, 200), 0)
	_expect(ks._state == KineticScroll.IDLE and not ks._dragged, "overnight menus: plain hover never scrolls the list")
	host.queue_free()
	await process_frame
	# 3. reduced motion ("Remove animations"): a speed written into a driven spring after drive does not glide
	var m: UIKit.MotionT = UIKit.mo()
	var red0: bool = m.reduced
	m.reduced = true
	var holder := Node.new()
	root.add_child(holder)
	var got := [0.0]
	var s := m.drive(holder, &"om_test", 0.0, 1.0, UIKit.MotionT.SETTLE, func(x: float) -> void: got[0] = x)
	_expect(s != null, "overnight menus: drive returns its spring")
	if s != null:
		s.x = 0.4
		s.v = 25.0   # (a flick's speed, as TabPager / SheetDrag / KineticScroll write it)
		m.step_for_test(1.0 / 60.0, 3000000)
		_expect(is_equal_approx(float(got[0]), 1.0) and is_equal_approx(s.v, 0.0), "overnight menus: with Remove animations a flicked spring lands at once (x %.3f)" % float(got[0]))
	m.reduced = false
	var s2 := m.drive(holder, &"om_test2", 0.0, 1.0, UIKit.MotionT.SETTLE, func(_x: float) -> void: pass)
	_expect(s2 != null and not s2.snap, "overnight menus: with animations on a spring moves as before")
	m.stop(holder, "@om_test2")
	m.reduced = red0
	holder.free()
	# 5. a bar tap during a pod opening is kept and carried out when the opening has gone
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	var nt := hsrc.substr(hsrc.find("func _on_nav_tap("), 1400)
	_expect(nt.contains("_nav_queued = [tapped, path]\n\t\t_nav_modals = _modal_ids()") and hsrc.contains("pod.tree_exited.connect(_nav_after_pod") and hsrc.contains("func _run_nav_queued() -> void:"), "overnight menus: a bar tap during a pod opening is queued, not dropped")
	# 6. a hint's and a guide's page watcher goes with the card / layer
	var page := Control.new()
	page.size = Vector2(480, 960)
	root.add_child(page)
	var before := page.child_entered_tree.get_connections().size()
	var card := Control.new()
	page.add_child(card)
	var f := func(_n: Node) -> void: pass
	page.child_entered_tree.connect(f)
	Hints._unhook_with(card, page, f)
	_expect(page.child_entered_tree.get_connections().size() == before + 1, "overnight menus: the watcher is on while the card is up")
	card.free()
	_expect(page.child_entered_tree.get_connections().size() == before, "overnight menus: the watcher goes with the card")
	var tkeep := Progress.read()
	var tgt := Button.new()
	tgt.position = Vector2(180, 520)
	tgt.size = Vector2(120, 44)
	page.add_child(tgt)
	var n0 := page.child_entered_tree.get_connections().size()
	if Hints.tour(page, "hero_element", {"element": tgt}, true):
		_expect(page.child_entered_tree.get_connections().size() == n0 + 1, "overnight menus: a guide watches its page")
		var lay := Hints.tour_on(page)
		if lay != null:
			lay.free()
		_expect(page.child_entered_tree.get_connections().size() == n0, "overnight menus: the guide's watcher goes with its layer")
	else:
		_fail("overnight menus: the test guide did not start")
	page.queue_free()
	await process_frame
	Progress.write(tkeep)
	print("overnight menus: checked (%d failures in all so far)" % fails)
# ==== END OVERNIGHT MENUS ====

# ==== OVERNIGHT MODES (REVIEW-overnight-modes.md): six confirmed bugs in the modes, fixed 2026-12-05 ====
# EXPEDITION 1 TRAILS (2026-12-05, REVIEW-exp1-trails.md): the landed map draws one trail per LINK of the run's map,
# from stop to stop; stops in rows clear of her water; filler never on a trail or a stop; all from the seed
func _check_exp1_trails() -> void:
	_expect(ExpLand.way_kind("fight", false) == "gold" and ExpLand.way_kind("supply", false) == "green" and ExpLand.way_kind("rest", false) == "green" and ExpLand.way_kind("works", false) == "green" and ExpLand.way_kind("card", false) == "green", "exp1 trails: calm fight = gold, every station = green")
	_expect(ExpLand.way_kind("elite", false) == "dark" and ExpLand.way_kind("champ", false) == "dark" and ExpLand.way_kind("fight", true) == "dark" and ExpLand.way_kind("boss", false) == "dark", "exp1 trails: elite, champion, enraged, boss = dark")
	var bad := ""
	var shapes := {}
	for sd in range(1, 61):
		var run := Runs.new_run(1, sd * 4271 + 9)
		var l := ExpLand.for_run(run)
		if l == null:
			bad = "no landed map for exp 1"
			break
		var m := Runs.rows(run)
		var links := 0
		for r in m.size():
			var row: Array = l.pos[r]
			if row.size() != m[r].size():
				bad = "seed %d row %d: %d spots for %d stops" % [sd, r, row.size(), m[r].size()]
			for i in row.size():
				var p: Vector2 = row[i]
				if r > 0 and r < m.size() - 1 and (p.x < ExpLand.STOP_BAND.x - 0.5 or p.x > ExpLand.STOP_BAND.y + 0.5):
					bad = "seed %d stop %d:%d off the band (%s)" % [sd, r, i, str(p)]
				if i > 0 and p.x - Vector2(row[i - 1]).x < ExpLand.STOP_GAP - 40.0:
					bad = "seed %d stops %d:%d and %d crowd" % [sd, r, i - 1, i]
				if r < m.size() - 1:
					for j in m[r][i].get("to", []):
						links += 1
						var w := l.way(r, i, int(j))
						if w.size() < 2 or w[0].distance_to(p) > 0.5 or w[w.size() - 1].distance_to(l.stop(r + 1, int(j))) > 0.5:
							bad = "seed %d link %d:%d -> %d: the trail does not run stop to stop" % [sd, r, i, int(j)]
		if links != l.ways.size():
			bad = "seed %d: %d links, %d trails" % [sd, links, l.ways.size()]
		for wk in l.ways:   # (review) no trail runs under a stop it does not join: it would read as leading there
			var wl: PackedVector2Array = l.ways[wk]
			for row in l.pos:
				for sp in row:
					var spv: Vector2 = sp
					if spv.distance_to(wl[0]) > 1.0 and spv.distance_to(wl[wl.size() - 1]) > 1.0 and ExpLand._dist(wl, spv) < 45.0:
						bad = "seed %d: trail %s runs under the stop at %s" % [sd, String(wk), str(spv)]
		if l.filler.size() < 20 or l.filler.size() > ExpLand.FILL_MAX:
			bad = "seed %d: %d filler pieces" % [sd, l.filler.size()]
		for f in l.filler:
			var foot: Vector2 = f[1]
			if l.trail_dist(foot) < ExpLand.TRAIL_HALF:
				bad = "seed %d: %s stands on a trail (%s)" % [sd, String(f[0]), str(foot)]
			for row in l.pos:
				for sp in row:
					if foot.distance_to(sp) < ExpLand.HEDGE_CLEAR:
						bad = "seed %d: %s on a stop" % [sd, String(f[0])]
		var again := ExpLand.for_run(run)
		if str(again.filler) != str(l.filler) or str(again.pos) != str(l.pos):
			bad = "seed %d: the same run laid out twice differs" % sd
		shapes[str(l.pos) + str(l.filler.size())] = true
		if bad != "":
			break
	_expect(bad == "", "exp1 trails: 60 runs: stops in rows on the band, a trail for every link from stop to stop, 20+ filler off trails and stops, the same each time (%s)" % bad)
	_expect(shapes.size() >= 55, "exp1 trails: different runs look different (%d layouts of 60)" % shapes.size())
	var lp := ExpLand.for_run(Runs.new_run(1, 5))   # (review) her landing pod, cut from art_src/exp1_kit, is what he travels in
	_expect(not FileAccess.file_exists("res://art_src/exp1_kit/exp1_pod.png") or (lp != null and lp.rover != null and lp.rover.resource_path.ends_with("lm_pod.png")), "exp1 trails: Luna's landing pod is cut and replaces the rover")
	# the page: a strip per trail, its picture never wrapped (UVs 0..1), each trail from stop middle to stop middle
	var keep := Progress.read()
	var run := Runs.new_run(1, 777)
	run["lz"] = 1
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {}, "run": run})
	var rm: Control = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	for i in 3:
		await process_frame
	var ld: ExpLand = rm.get("_ld")
	var why := ""
	if ld == null:
		why = "no landed map"
	else:
		var cache: Dictionary = rm.call("_ld_cached")
		if (cache.ways as Array).size() != ld.ways.size() or (cache.fill as Array).size() != ld.filler.size():
			why = "the page has %d trails / %d pieces for %d / %d" % [(cache.ways as Array).size(), (cache.fill as Array).size(), ld.ways.size(), ld.filler.size()]
		for w in cache.ways:
			var mesh: ArrayMesh = w[4]
			var line: PackedVector2Array = w[3]
			if mesh == null or w[5] == null:
				why = "a trail without its strip"
				continue
			var uv: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
			for u in uv:
				if u.x < -0.001 or u.x > 1.001:
					why = "a strip's picture wraps (u %.3f)" % u.x
			if line[0].distance_to(rm.call("_ppos", int(w[0]), int(w[1]))) > 0.5 or line[line.size() - 1].distance_to(rm.call("_ppos", int(w[0]) + 1, int(w[2]))) > 0.5:
				why = "a trail on the page misses its stop"
	_expect(why == "", "exp1 trails: the page lays a strip on every trail, stop to stop, no wrap (%s)" % why)
	rm.queue_free()
	await process_frame
	Progress.write(keep)
	_check_exp1_stops()

# EXPEDITION 1 STOP SET (2026-12-05, REVIEW-exp1-trails.md "Her stop set"): Luna's sheet of eight stop pieces is cut
# (tools/cut_exp1_kit.gd) into route/exp1/stop_<name>.png and every kind of stop draws its own piece: a different
# picture for each kind, an enraged pack on the fight's mound, the boss gate drawn the largest, a thin pylon not
# drawn taller than the boss gate, every piece about an old landmark's area
func _check_exp1_stops() -> void:
	if not FileAccess.file_exists("res://art_src/exp1_kit/exp1_stops.png"):
		return
	var l := ExpLand.for_run(Runs.new_run(1, 6))
	var why := ""
	if l == null:
		why = "no landed map"
	else:
		var want := {"fight": "fight", "rage": "fight", "elite": "elite", "champ": "champ", "boss": "gate", "supply": "cache", "rest": "heal", "works": "works", "card": "signal"}
		var seen := {}
		var areas := {}
		for k in want:
			var t := l.landmark(k)
			if t == null or not t.resource_path.ends_with("stop_%s.png" % want[k]):
				why += " %s: %s" % [k, "none" if t == null else t.resource_path.get_file()]
				continue
			if k != "rage":
				if seen.has(t.resource_path):
					why += " %s shares a piece" % k
				seen[t.resource_path] = true
			# drawn as run_map _ld_draw_stop does: the stop's width x (1.5 boss, 1.12 champion) x landmark_k
			var w := (1.5 if k == "boss" else (1.12 if k == "champ" else 1.0)) * l.landmark_k(k)
			var h := w * float(t.get_height()) / float(t.get_width())
			areas[k] = [w * h, h]
			if t.get_width() < 100 or t.get_height() < 100 or t.get_width() > 440 or t.get_height() > 440:
				why += " %s cut %dx%d" % [k, t.get_width(), t.get_height()]
		if areas.size() == want.size():
			for k in areas:
				var a: float = areas[k][0]
				if k != "boss" and (a >= float(areas["boss"][0]) or float(areas[k][1]) > float(areas["boss"][1])):
					why += " %s drawn as big as the boss gate" % k
				if k != "boss" and k != "champ" and (a < ExpLand.LM_ASPECT * 0.6 or a > ExpLand.LM_ASPECT * 1.5):
					why += " %s area %.2f" % [k, a]
		if l.boss_stand_in():
			why += " the boss still stands in with the nest"
		# her glows are cut as light, not as solid dark smudges (review 2026-12-05, tools/cut_exp1_kit.gd _halo): the
		# pool's mist and the pylon's lamp fill the tops of their pieces, so there next to nothing is dark and solid
		for nm in ["heal", "signal"]:
			var im := Image.load_from_file(ProjectSettings.globalize_path("res://route/exp1/stop_%s.png" % nm))
			im.convert(Image.FORMAT_RGBA8)
			var shown := 0
			var dark := 0
			for y in im.get_height() / 3:
				for x in im.get_width():
					var c := im.get_pixel(x, y)
					if c.a < 0.05:
						continue
					shown += 1
					if c.a > 0.9 and maxf(maxf(c.r, c.g), c.b) < 0.3:
						dark += 1
			if float(dark) > 0.04 * float(maxi(shown, 1)):
				why += " stop_%s: its glow cut as a dark smudge (%d of %d solid dark)" % [nm, dark, shown]
	_expect(why == "", "exp1 stops: every kind of stop draws its own piece of Luna's stop set, the boss gate the largest, her glows cut as light (%s)" % why)

# ANY EXPEDITION LANDS (2026-12-05, REVIEW-landed-any-expedition.md): the landed map is data-driven, a KIT per
# expedition (exp_land.gd KITS + route/exp<n>/). Expedition 1 lays out EXACTLY as before the change (the fingerprint
# of 60 seeds and of the smoke's page run was taken on the code before it, tools/dev/land_print.gd); an expedition
# without a kit keeps the floating board; Expedition 2 lands once its kit exists (until then: a stand-in kit proves it).
const LAND_EXP1_PRINT := 2423898194   # 60 seeds (sd * 4271 + 9), ExpLand.print_of
const LAND_EXP1_PAGE := 334185749     # the page of seed 777 at 800 px wide (run_map _ld_cached)
const LAND_EMBER := Color(1.0, 0.45, 0.08, 0.72)

func _land_page(run: Dictionary) -> Control:
	run["lz"] = 1
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {}, "run": run})
	var rm: Control = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	return rm

func _check_landed_kits() -> void:
	# the table: every kit has every key, Expedition 1's entry is its old constants, every accent is dark
	var why := ""
	for n in ExpLand.KITS:
		var k := ExpLand.kit(int(n))
		for key in ExpLand.KIT_BASE:
			if not k.has(key):
				why += " kit %d lacks %s" % [int(n), String(key)]
		for ko in k.keep_out:
			if not (ko is Vector4):
				why += " kit %d: a keep-out that is not x, y, half w, half h" % int(n)
		var dk: Color = k.dark
		if dk.get_luminance() >= 0.6:
			why += " kit %d: its dark trail is not dark" % int(n)
		if ExpLand.has_kit(int(n)):
			for nm in k.fill:
				if not ResourceLoader.exists(String(k.dir) + "fill_%s.png" % nm):
					why += " kit %d: fill_%s not cut" % [int(n), String(nm)]
	var k1 := ExpLand.kit(1)
	if str(k1.keep_out) != str(ExpLand.KEEP_OUT) or str(k1.fill) != str(ExpLand.FILL) or k1.dark != Color(0.5, 0.41, 0.4) or k1.dark_edge != Color(0.86, 0.12, 0.06, 0.6) or String(k1.dir) != "res://route/exp1/":
		why += " Expedition 1's entry is not its old table"
	_expect(why == "", "landed kits: the per-kit table (every key, keep-outs, a dark elite accent, every filler cut; Expedition 1 = its old values) (%s)" % why)
	# THE GATE'S LIGHT (Luna's dev479 review): Expeditions 1 and 2 keep the shared warm red halo and colour exactly;
	# Expedition 3's gate burns cold (violet-white: blue over red, no warm cast) and softer (alpha 0.4-0.8: a pale light at
	# full strength washes the gate out in milky fog); the instance takes the kit's
	var gl := ""
	for n in [1, 2]:
		var kn := ExpLand.kit(n)
		if kn.boss_glow != Color(1.0, 0.25, 0.2) or kn.boss_col != Color(1.0, 0.4, 0.45) or kn.boss_col != Runs.KINDS["boss"].col:
			gl += " Expedition %d's gate is not its old red (%s / %s)" % [n, str(kn.boss_glow), str(kn.boss_col)]
	var k3 := ExpLand.kit(3)
	var g3: Color = k3.boss_glow
	if g3.b < g3.r or g3.a < 0.4 or g3.a > 0.8 or g3.b < 0.9 or g3.g < 0.7 or (k3.boss_col as Color).b < (k3.boss_col as Color).r:
		gl += " Expedition 3's gate is not cold violet-white (%s)" % str(g3)
	var l3 := ExpLand.for_run(Runs.new_run(3, 5))
	if l3 == null or l3.boss_glow != g3 or l3.boss_col != k3.boss_col:
		gl += " Expedition 3's map does not take its kit's gate light"
	_expect(gl == "", "landed kits: the gate's light is the kit's own (1 and 2 the old red, 3 cold violet-white) (%s)" % gl)
	# Expedition 1 unchanged: the same layout for the same seeds as before the change, and the same page
	var all := ""
	for sd in range(1, 61):
		var l := ExpLand.for_run(Runs.new_run(1, sd * 4271 + 9))
		all += ExpLand.print_of(l) if l != null else "none"
	_expect(hash(all) == LAND_EXP1_PRINT, "landed kits: Expedition 1 lays out exactly as before (60 seeds: %d, want %d; a change to Runs' maps also moves this)" % [hash(all), LAND_EXP1_PRINT])
	var keep := Progress.read()
	var rm := _land_page(Runs.new_run(1, 777))
	for i in 3:
		await process_frame
	var ld: ExpLand = rm.get("_ld")
	if ld == null:
		_fail("landed kits: Expedition 1's page has no landed map")
	elif not is_equal_approx(float(rm.call("_ld_w0")), 800.0):   # (review: never skip the page check in silence)
		_fail("landed kits: Expedition 1's page is %.0f wide, not 800: its fingerprint cannot be compared" % float(rm.call("_ld_w0")))
	else:
		var cache: Dictionary = rm.call("_ld_cached")
		var ps := ""
		for w in cache.ways:
			ps += "%d:%d:%d %s %s|" % [int(w[0]), int(w[1]), int(w[2]), str(w[3]), String(w[6])]
		for f in cache.fill:
			ps += "%s %s %s|" % [str(f[0]), str(f[2]), str(f[3])]
		_expect(hash(ps) == LAND_EXP1_PAGE, "landed kits: Expedition 1's page lays its trails and pieces exactly as before (%d)" % hash(ps))
		_expect(ld.dark_edge == Color(0.86, 0.12, 0.06, 0.6) and ld.clearing == Color(0.99, 0.95, 0.8) and ld.pic == ExpLand.PIC, "landed kits: Expedition 1 keeps its red-edged dark trail, its clearings, its ground's size")
	rm.queue_free()
	await process_frame
	# an expedition without a kit: the floating board
	var board := ""
	for n in range(2, 13):
		if ExpLand.KITS.has(n):
			continue
		if ExpLand.has_kit(n) or ExpLand.for_run(Runs.new_run(n, 5)) != null:
			board += " %d" % n
	rm = _land_page(Runs.new_run(4, 5))   # (Expedition 3 lands since 2026-12-05: the first without a kit is 4)
	for i in 3:
		await process_frame
	if rm.get("_ld") != null or not (rm.get("_backdrop") as Control).visible:
		board += " the page of Expedition 4 is not the board"
	rm.queue_free()
	await process_frame
	_expect(board == "", "landed kits: an expedition without a kit keeps the floating board (%s)" % board)
	# Expedition 2 lands when its kit exists: its own (once cut and entered) or, until then, a stand-in kit
	# (Expedition 1's pictures, no filler table: every piece found, the ember accent of SETTLED-2026-12-05.md)
	var real := ExpLand.has_kit(2)
	if not real:
		ExpLand.test_kits[2] = {"dir": "res://route/exp1/", "keep_out": ExpLand.KEEP_OUT, "dark": Color(0.34, 0.29, 0.28), "dark_edge": LAND_EMBER}
	var l2 := ExpLand.for_run(Runs.new_run(2, 41))
	var w2 := ""
	if l2 == null:
		w2 = "no landed map"
	else:
		var m := Runs.rows(Runs.new_run(2, 41))
		var links := 0
		for r in m.size() - 1:
			for i in m[r].size():
				links += (m[r][i].get("to", []) as Array).size()
		if l2.exp_n != 2 or l2.ways.size() != links:
			w2 += " exp %d, %d trails for %d links" % [l2.exp_n, l2.ways.size(), links]
		if l2.dark_edge.r < 0.9 or l2.dark_edge.g < 0.3 or l2.dark_edge.b > 0.25:
			w2 += " its elite accent is not ember-orange (%s)" % str(l2.dark_edge)
		if l2.filler.size() < 20 or l2.fills.is_empty():
			w2 += " %d filler pieces" % l2.filler.size()
		if not real and l2.fill.size() != ExpLand.FILL.size():
			w2 += " the stand-in found %d of 13 pieces by itself" % l2.fill.size()
		if real:   # (her real kit, 2026-12-05: all eight stop pieces cut; over 60 runs no stop stands on her lava)
			for nm in ExpLand.STOPS:
				if not l2.tex.has("stop_" + nm):
					w2 += " stop_%s not cut" % nm
			var wet := 0
			var lava_feet := 0   # (review 2026-12-05: her orange itself, not only the zones: a gap between two zones let spires and vents stand on the left river's bend)
			var gimg := (load("res://route/exp2/ground.png") as Texture2D).get_image()
			gimg.decompress()
			for sd in range(1, 61):
				var lr := ExpLand.for_run(Runs.new_run(2, sd * 4271 + 9))
				for r in range(1, lr.pos.size() - 1):
					for p in lr.pos[r]:
						if lr._in_keep(p, 0.0, 0.6):
							wet += 1
				for f in lr.filler:
					var fp: Vector2 = f[1]
					for dy in range(-6, 7, 3):
						var hot := false
						for dx in range(-6, 7, 3):
							var px := clampi(int(fp.x) + dx, 0, gimg.get_width() - 1)
							var py := clampi(int(fp.y) + dy, 0, gimg.get_height() - 1)
							var c := gimg.get_pixel(px, py)
							if c.r > 0.85 and c.g > 0.45 and c.b < 0.5:
								hot = true
						if hot:
							lava_feet += 1
							break
			if wet > 0:
				w2 += " %d stops on her lava in 60 runs" % wet
			if lava_feet > 0:
				w2 += " %d filler pieces standing on her lava in 60 runs" % lava_feet
		rm = _land_page(Runs.new_run(2, 41))
		for i in 3:
			await process_frame
		var pl: ExpLand = rm.get("_ld")
		if pl == null or pl.exp_n != 2 or (rm.get("_backdrop") as Control).visible:
			w2 += " its page is not landed"
		rm.queue_free()
		await process_frame
	ExpLand.test_kits.clear()
	_expect(w2 == "", "landed kits: Expedition 2 lands when its kit exists (%s; a trail per link, ember seams, filler, the page) (%s)" % ["its own kit" if real else "a stand-in kit: its own is not cut yet", w2])
	await _check_land_exp3()
	Progress.write(keep)

# EXPEDITION 3 "Hollow Meridian" lands on Luna's kit (2026-12-05, REVIEW-landed-any-expedition.md "Expedition 3 switched
# on"): a trail per link, the cold violet-white elite accent, filler, all eight stops, the page landed; and over 60 runs
# nothing stands on her rim or her glowing seam. Her seam is read off her ground itself (bright saturated violet): per
# row, the innermost seam pixel on each side bounds the crater's floor (rows above the seam's top are all rim stone);
# no stop and no filler foot may stand outside that floor, nor with violet under it (the seam, her floor crystals).
func _check_land_exp3() -> void:
	var w3 := ""
	var l3 := ExpLand.for_run(Runs.new_run(3, 41))
	if not ExpLand.has_kit(3) or l3 == null:
		_fail("landed kits: Expedition 3 has no landed map (its kit: exp_land.gd KITS[3] + route/exp3/)")
		return
	var m := Runs.rows(Runs.new_run(3, 41))
	var links := 0
	for r in m.size() - 1:
		for i in m[r].size():
			links += (m[r][i].get("to", []) as Array).size()
	if l3.exp_n != 3 or l3.ways.size() != links:
		w3 += " exp %d, %d trails for %d links" % [l3.exp_n, l3.ways.size(), links]
	var de := l3.dark_edge
	if de.b < 0.95 or de.r < 0.7 or absf(de.r - de.g) > 0.08 or de.a < 0.8:   # (violet-white: brighter and colder than her violet seam, about (0.53, 0.41, 0.72))
		w3 += " its elite accent is not a cold violet-white (%s)" % str(de)
	if l3.dark_tint.get_luminance() > 0.3:
		w3 += " its dark trail is not darker than her dusk floor"
	if l3.filler.size() < 20 or l3.fills.size() < 11:
		w3 += " %d filler pieces (%d pictures)" % [l3.filler.size(), l3.fills.size()]
	for nm in ExpLand.STOPS:
		if not l3.tex.has("stop_" + nm):
			w3 += " stop_%s not cut" % nm
	var gimg := (load("res://route/exp3/ground.png") as Texture2D).get_image()
	gimg.decompress()
	gimg.convert(Image.FORMAT_RGBA8)
	var gw := gimg.get_width()
	var gh := gimg.get_height()
	var gd := gimg.get_data()
	var lx := PackedInt32Array(); lx.resize(gh); lx.fill(-1)   # the innermost seam pixel left of the middle, per row
	var rx := PackedInt32Array(); rx.resize(gh); rx.fill(-1)   # ... and right of it
	for y in gh:
		for x in range(0, gw, 2):
			if _seam_px(gd, (y * gw + x) * 4):
				if x < gw / 2:
					lx[y] = x
				elif rx[y] < 0:
					rx[y] = x
	var top := 0   # the seam's highest row (above it: all rim)
	while top < gh and (lx[top] < 0 or rx[top] < 0):
		top += 1
	for y in range(top, gh):   # (a row where her thin seam fades: the row above's)
		if lx[y] < 0:
			lx[y] = lx[y - 1]
		if rx[y] < 0:
			rx[y] = rx[y - 1]
	var wet := 0
	var rim := 0
	var seam := 0
	for sd in range(1, 61):
		var lr := ExpLand.for_run(Runs.new_run(3, sd * 4271 + 9))
		for r in range(1, lr.pos.size() - 1):
			for p in lr.pos[r]:
				if lr._in_keep(p, 0.0, 0.6):
					wet += 1
		var feet: Array = []
		for row in lr.pos:
			for p in row:
				feet.append(p)
		for f in lr.filler:
			feet.append(f[1])
		for fv in feet:
			var fp: Vector2 = fv
			var fy := clampi(int(fp.y), 0, gh - 1)
			if fy < top or fp.x <= lx[fy] or fp.x >= rx[fy]:
				rim += 1
				continue
			var hot := false
			for dy in range(-6, 7, 3):
				for dx in range(-6, 7, 3):
					var px := clampi(int(fp.x) + dx, 0, gw - 1)
					var py := clampi(int(fp.y) + dy, 0, gh - 1)
					if _seam_px(gd, (py * gw + px) * 4, 125.0):   # (her dimmer crystal chips too, about 125-140)
						hot = true
			if hot:
				seam += 1
	var loose := 0   # (review: whatever the seeds) her violet on the ground pieces can reach, outside every zone
	for y in range(270, gh):
		for x in range(130, 895):
			if _seam_px(gd, (y * gw + x) * 4, 125.0) and not l3._in_keep(Vector2(x, y), 0.0, 0.5):
				loose += 1
	if loose > 0:
		w3 += " %d of her violet pixels (seam or crystal, x 130-894 below y 270) outside every keep-out zone" % loose
	if top < 150 or top > 230:
		w3 += " her seam's top read at row %d (want about 180: her ground changed?)" % top
	if wet > 0:
		w3 += " %d stops in her keep-out zones in 60 runs" % wet
	if rim > 0:
		w3 += " %d stops or filler pieces standing on her rim (outside the seam) in 60 runs" % rim
	if seam > 0:
		w3 += " %d stops or filler pieces with her violet seam or crystals under their foot in 60 runs" % seam
	var rm := _land_page(Runs.new_run(3, 41))
	for i in 3:
		await process_frame
	var pl: ExpLand = rm.get("_ld")
	if pl == null or pl.exp_n != 3 or (rm.get("_backdrop") as Control).visible:
		w3 += " its page is not landed"
	rm.queue_free()
	await process_frame
	_expect(w3 == "", "landed kits: Expedition 3 lands on her kit (a trail per link, violet-white elite seams, filler, all stops, the page; nothing on her rim or her seam in 60 runs) (%s)" % w3)

# her seam's glow (Expedition 3): bright, saturated violet (blue at least red, red over green); her floor is at most
# about 0.47 bright, her rim stone grey
func _seam_px(d: PackedByteArray, i: int, lo: float = 140.0) -> bool:
	var r := float(d[i]); var g := float(d[i + 1]); var b := float(d[i + 2])
	var mx := maxf(maxf(r, g), b)
	return mx > lo and (mx - minf(minf(r, g), b)) / mx > 0.3 and b >= r and r > g

func _check_overnight_modes() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var B = load("res://battle.gd")
	# 1. Heat health = the like stage's health through every stage dial (no hidden extra on planets 1-3)
	var bt = B.new()
	bt.stage = 10
	bt._heat_load({"stage_unlocked": 61, "heat": {"0": {"best": 9, "pick": 10}}})
	var like10: int = roundi(Heat.like_stage(10, 10, 60))
	var real: float = float(bt._fz_stage_hp(10)) * float(bt._heat_hp_k)
	var want: float = float(bt._fz_stage_hp(like10))
	_expect(int(bt.heat) == 10 and like10 == 70 and absf(real / want - 1.0) < 0.001, "overnight modes 1: planet 1 at Heat 10 has the health of stage %d, as its sheet says (x%.3f of it)" % [like10, real / maxf(want, 0.001)])
	bt.stage = 15
	bt._heat_load({"stage_unlocked": 61, "heat": {"1": {"best": 4, "pick": 5}}})
	var like15: int = roundi(Heat.like_stage(15, 5, 60))
	_expect(int(bt.heat) == 5 and absf(float(bt._fz_stage_hp(15)) * float(bt._heat_hp_k) / float(bt._fz_stage_hp(like15)) - 1.0) < 0.001, "overnight modes 1: a planet-2 stage at Heat 5 has the health of its like stage %d" % like15)
	bt._heat_load({"stage_unlocked": 61})
	_expect(int(bt.heat) == 0 and is_equal_approx(float(bt._heat_hp_k), 1.0), "overnight modes 1: no Heat = the stage as it was")
	# 3. the field cap under Heat stops at the cap of a plain stage 60; without Heat it is the old cap
	bt.stage = 60
	bt.wave_index = 12
	bt._heat_load({"stage_unlocked": 61})
	var cap60: int = int(bt._field_cap())
	_expect(cap60 == roundi(float(bt._crowd(float(B.CROWD_CAP)))) and cap60 >= 60, "overnight modes 3: without Heat the field cap is the stage's own (%d)" % cap60)
	bt._heat_load({"stage_unlocked": 61, "heat": {"5": {"best": 9, "pick": 10}}})
	var capd: int = roundi(float(bt._crowd(float(B.CROWD_CAP))) * float(bt._heat_n()))
	_expect(int(bt.heat) == 10 and int(bt._field_cap()) <= cap60 and capd > cap60, "overnight modes 3: Heat 10 on stage 60 holds the field at %d bugs (it was %d)" % [int(bt._field_cap()), capd])
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("if enemies.size() < _field_cap() else 2.4") and bsrc.contains("_crowd(CROWD) * _heat_n()))"), "overnight modes 3: the pace reads the field cap; the wave counts keep every Heat bug")
	bt.free()
	# 2. Home's Heat line opens the Campaign map on that planet's Heat sheet (its + raises the step)
	var hg := Goals.heat_goal({"stage_unlocked": 61, "heat": {"0": {"best": 1, "pick": 1}}})
	_expect(int(hg.get("heat_planet", -1)) == 0 and String(hg.get("text", "")).begins_with("Heat 2 is open"), "overnight modes 2: the Heat line names the planet it opens (%s)" % str(hg))
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	var og := hsrc.substr(hsrc.find("func _on_goal() -> void:"))
	og = og.substr(0, og.find("\nfunc "))
	_expect(og.contains("set_meta(\"campaign_heat\"") and og.find("heat_planet") < og.find("if go.is_empty()"), "overnight modes 2: a tap on the Heat line goes to the Campaign map with the planet")
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 61, "selected_stage": 10, "hints_on": false, "tips": ["campaign", "bounty"], "campaign": {"read": ["0/0", "0/1", "0/2", "1/0", "1/1", "1/2", "2/0", "2/1", "2/2", "3/0", "3/1", "3/2", "4/0", "4/1", "4/2", "5/0", "5/1", "5/2"]},
		"heat": {"0": {"best": 1, "pick": 1}}})
	root.set_meta("campaign_heat", 0)
	var sm: Control = (load("res://stage_map.tscn") as PackedScene).instantiate()
	sm.set("_dbg_no_note", 1)
	root.add_child(sm)
	await create_timer(0.5).timeout   # (the sheet opens after the map's fade-in)
	await process_frame
	var layer: Control = sm.get("_card_layer")
	var plus: Button = null
	if layer != null:
		for b in layer.find_children("*", "Button", true, false):
			if (b as Button).text == "+":
				plus = b
	_expect(layer != null and plus != null and not plus.disabled and not root.has_meta("campaign_heat"), "overnight modes 2: the Campaign map opens on the planet's Heat sheet, + ready for Heat 2")
	if plus != null:
		plus.emit_signal("pressed")
	_expect(Heat.pick(Progress.read(), 0) == 2 and Heat.for_fight(Progress.read(), 10) == 2, "overnight modes 2: one + and stage 10 fights at the step the line named")
	sm.queue_free()
	await process_frame
	# 4. a run left on a dead-end stone by the floating board is put back on its stop by the landed map
	var run := {}
	var dead := -1
	var drow := -1
	for sd in range(1, 80):
		var rr := Runs.new_run(1, sd * 7919 + 13)
		for r in Runs.STEPS:
			for k in Runs.SLOTS:
				if dead < 0 and Runs.is_dead_end(rr, r, k) and Array(rr.board[r].i[k]).size() > 0:
					run = rr
					dead = k
					drow = r
		if dead >= 0:
			break
	var stuck := false
	if dead >= 0:
		run = JSON.parse_string(JSON.stringify(run))   # (as the save hands it back)
		while int(run.step) < drow:   # walk to that row as a player would (the first way on at every stop)
			var to: int = int(Runs.links(run)[0])
			for k in Runs.route_to(run, to):
				Runs.hop(run, int(k))
			Runs.go(run, to)
			Runs._advance(run)
		run.erase("prize")
		run.erase("prize_k")
		run.erase("prize_n")
		var near := -1
		for k in Runs.hops(run).stones:
			if Runs.is_dead_end(run, drow, int(k)):
				near = int(k)
		if near >= 0:
			dead = near
		else:
			run["at"] = int(run.board[drow].i[dead][0])
		stuck = Runs.hop(run, dead) and Runs.links(run).is_empty()
	_expect(stuck, "overnight modes 4: a dead-end stone found and stepped onto (the stuck state of an old save)")
	var t: Dictionary = run.duplicate(true)
	_expect(Runs.off_dead_end(t) and Runs.on_stone(t) == -1 and not Runs.links(t).is_empty() and Runs.retreats_left(t) == Runs.retreats_left(run) and not Runs.off_dead_end(t), "overnight modes 4: off the dead end, back on the stop, free, and only once")
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works"], "exped": {}, "run": run})
	var rm: Control = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	for i in 3:
		await process_frame
	var saved := Runs.active(Progress.read())
	var landed: bool = rm.get("_ld") != null
	_expect(landed and Runs.on_stone(saved) == -1 and not (rm.call("_ld_choices") as Array).is_empty(), "overnight modes 4: the landed map opens with a way on, not a dead end (landed %s)" % str(landed))
	rm.queue_free()
	await process_frame
	Progress.write(keep)
	# 5. a Boss Rush / Horde run that fell in the round it started at: no best, no NEW BEST, no milestone
	var s := {}
	var f0 := BossRush.finish(s, 8, 40.0, 8)
	_expect(not bool(f0.new_best) and int(f0.miles) == 0 and int(BossRush.best(s).n) == 0 and int(BossRush.best(s).paid) == 0, "overnight modes 5: Boss Rush from round 8, no boss down: no best, no prize (%s)" % str(f0))
	var f1 := BossRush.finish(s, 9, 80.0, 8)
	_expect(bool(f1.new_best) and int(f1.miles) == 2 and int(BossRush.best(s).n) == 9, "overnight modes 5: one boss down from round 8 = the best, and the skipped prizes paid (%s)" % str(f1))
	_expect(bool(BossRush.finish({}, 1, 20.0, 0).new_best), "overnight modes 5: from round 1 a boss down is a best, as before")
	var h := {}
	_expect(not Horde.record(h, 11, 100, 10) and Horde.best(h) == 0 and int(Horde.finish(h, 10, 3, 10).miles) == 0 and Horde.paid(h) == 0, "overnight modes 5: Horde from wave 11, fell in it: no best, no prize")
	_expect(Horde.record(h, 12, 300, 10) and Horde.best(h) == 12 and int(Horde.finish(h, 11, 9, 10).miles) > 0, "overnight modes 5: one wave cleared from wave 11 = the best and the skipped prizes")
	_expect(Horde.record({}, 1, 10, 0), "overnight modes 5: from wave 1 the old rule stands")
	_expect(bsrc.contains("Horde.finish(d, wave_index, kills, _fz_from)") and bsrc.contains("(wave_index + 1) if _horde_new_best else _horde_best"), "overnight modes 5: the fight passes its start wave, and the end card's BEST is the saved one")
	# 6. the landed map's mist drifts by the time drawn, not the clock (no jump after a rest)
	var rsrc := FileAccess.get_file_as_string("res://run_map.gd")
	var lp := rsrc.substr(rsrc.find("func _ld_process("))
	lp = lp.substr(0, lp.find("\nfunc "))
	_expect(rsrc.contains("fmod(_mist_t * 6.0, mw)") and not rsrc.contains("fmod(_t * 6.0, mw)") and lp.find("_mist_t += delta") > lp.find("if not live:"), "overnight modes 6: the mist counts only the time it is drawn")
	DevTools.on = dev0
	print("overnight modes: checked (%d failures in all so far)" % fails)
# ==== END OVERNIGHT MODES ====

# ---- OVERNIGHT: SAVE (REVIEW-overnight-save.md) ----
# 1 a weapon reset pays back what an old save PAID; 2 a resumed fight keeps its Heat; 3 a Lab node running when the
# levels came finishes whole; 4 dev mode keeps nothing in beacons, Heat, the Lab and hero chips
func _check_overnight_save() -> void:
	var was_dev := DevTools.on
	DevTools.on = false
	# 1
	var el := String(Heroes.ROSTER["rook"].element)
	var old := {"version": 3, "one_weapon": true, "arsenal": {"rook": {"equipped": "sidearm", "owned": ["sidearm"], "levels": {"sidearm": 25}}}}
	var d: Dictionary = SaveIO._migrate(old.duplicate(true))
	var want := {}
	var want_now := {}
	for l in range(1, 25):
		var n1 := Arsenal.old_need(l, el)
		for k in n1:
			want[k] = int(want.get(k, 0)) + int(n1[k])
		var n2 := Materials.weapon_need(l, el)
		for k in n2:
			want_now[k] = int(want_now.get(k, 0)) + int(n2[k])
	var back: Dictionary = Arsenal.refund(d, "rook", "sidearm").parts
	_expect(Arsenal.paid_old(d, "rook", "sidearm") == 25 and JSON.stringify(back) == JSON.stringify(want) and int(back.get("alloy", 0)) > 1000 and int(back.get("core", 0)) > 50,
		"overnight save: an old save's weapon reset pays back the Alloy, Cells and Cores it paid (%s)" % str(back))
	var newer := old.duplicate(true)
	newer["version"] = 6
	var dn: Dictionary = SaveIO._migrate(newer)
	_expect(Arsenal.paid_old(dn, "rook", "sidearm") == 0 and JSON.stringify(Arsenal.refund(dn, "rook", "sidearm").parts) == JSON.stringify(want_now),
		"overnight save: levels bought at today's price pay back today's price")
	var a0 := int(Parts.read(d).get("alloy", 0))
	_expect(Arsenal.reset(d, "rook", "sidearm") and Arsenal.paid_old(d, "rook", "sidearm") == 0 and int(Parts.read(d).get("alloy", 0)) == a0 + int(want.alloy),
		"overnight save: the reset pays it and forgets the old price")
	# 2
	var was_sim: int = Heat.SIM
	Heat.SIM = -1
	var B = load("res://battle.gd")
	var bt = B.new()
	bt.stage = 10
	var hs := {"stage_unlocked": 61, "heat": {"0": {"best": 4, "pick": 5}}}
	bt._resume = {"stage": 10, "heat": 0}
	bt._heat_load(hs)
	var h_low := int(bt.heat)
	bt._resume = {"stage": 10, "heat": 3}
	bt._heat_load(hs)
	var h_mid := int(bt.heat)
	bt._resume = {"stage": 10}
	bt._heat_load(hs)
	var h_old := int(bt.heat)
	bt._resume = {}
	bt.free()
	Heat.SIM = was_sim
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(h_low == 0 and h_mid == 3 and h_old == 5 and bsrc.contains("\"abilities\": _abilities_used, \"heat\": heat}})"),
		"overnight save: a fight resumed after a crash keeps the Heat it was fought at (%d %d %d)" % [h_low, h_mid, h_old])
	# 3
	var past := Research.now() - 10
	var rs := {"stage_unlocked": 99, "research_tree": {"done": ["R"], "active": "D3", "done_at": past, "hw": past}}
	_expect(Research.node_levels("D3") == 3 and Research.collect(rs) == "D3" and Research.is_done(Research.read(rs), "D3"),
		"overnight save: a node running from before the levels finishes all its levels (it was paid whole)")
	var rs2 := {"stage_unlocked": 99, "crystals": 999, "research_tree": {"done": ["R"], "active": "D3", "done_at": past + 3000, "hw": past}}
	var rush_why := Research.rush(rs2)
	_expect(rush_why == "" and Research.collect(rs2) == "D3" and Research.is_done(Research.read(rs2), "D3"), "overnight save: and still whole after a rush wrote it back (%s)" % rush_why)
	var rs3 := {"stage_unlocked": 99, "research_tree": {"done": ["R"], "active": "D3", "done_at": past, "run_s": 2700, "hw": past}}
	_expect(Research.collect(rs3) == "D3" and Research.levels_done(Research.read(rs3), "D3") == 1, "overnight save: a level started today still gives one level")
	# 4
	DevTools.on = true
	var lab := {"stage_unlocked": 99, "coins": 0}
	var lab_ok := Research.start(lab, "R") == "" and Research.rush(lab) == "" and Research.collect(lab) == "R" and Research.is_done(Research.read(lab), "R")
	var lab2 := {"stage_unlocked": 99, "research_tree": {"done": ["R", "S1"], "lv": {"D3": 2}, "dev": {"R": 1, "D3": 1}, "active": "S2", "done_at": past, "run_s": 60, "dev_run": true}}
	DevTools.on = false
	var r_off := Research.read(lab)
	var r2 := Research.read(lab2)
	_expect(lab_ok and not Research.is_done(r_off, "R") and not Research.is_done(r2, "R") and Research.is_done(r2, "S1") and Research.levels_done(r2, "D3") == 1 and String(r2.active) == "",
		"overnight save: Lab levels started free in dev mode are gone once it is off; real ones stay")
	DevTools.on = true
	var bs := {"stage_unlocked": 30, "crystals": 7}
	var bs0 := JSON.stringify(bs)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var bo := Beacons.open(bs, "beacon", 10, "crystals", rng)
	var hd := {"stage_unlocked": 5}
	var hw := Heat.won(hd, 10, 1)
	var cs := {"stage_unlocked": 99}
	var cb := HeroChips.buy(cs, String(HeroChips.ORDER[HeroChips.ORDER.size() - 1]))
	DevTools.on = false
	_expect(not bo.has("why") and (bo.get("items", []) as Array).size() > 0 and JSON.stringify(bs) == bs0, "overnight save: a free open in dev mode shows its roll and deals nothing for real")
	_expect(hw.is_empty() and not hd.has("heat"), "overnight save: Heat cleared only by dev mode writes no step and pays no FIRST reward")
	_expect(cb and not cs.has("hero_chips"), "overnight save: a hero chip in dev mode is not kept")
	DevTools.on = was_dev
# ---- end OVERNIGHT: SAVE ----

# OVERNIGHT UI FIXES (2026-12-05, REVIEW-overnight-ui.md): ten things the overnight captures found
func _check_overnight_ui() -> void:
	var keep := Progress.read()
	# 1. Research Lab: the bench is as tall as what it holds, collapsed it hides exactly its pulled-up part, and the
	# strip's own line is not said twice in the drawer
	Progress.write({"hints_on": false, "coins": 12500, "stage_unlocked": 30, "research": {}})
	var rp: Control = load("res://research_page.tscn").instantiate()
	root.add_child(rp)
	for i in 4:
		await process_frame
	rp.call("_dbg_at", "R", "1.6", "0")
	for i in 6:
		await process_frame
	var bench: PanelContainer = rp.get("_bench")
	var more: VBoxContainer = rp.get("_bench_more")
	var line: Label = rp.get("_b_line")
	if bench != null and more != null:
		var need_h := bench.get_combined_minimum_size().y
		var mh: float = rp.call("_more_h")
		_expect(absf(bench.size.y - need_h) < 1.0, "overnight ui: the Research bench is as tall as its content (%.0f vs %.0f)" % [bench.size.y, need_h])
		_expect(absf(float(rp.get("_bench_off")) - mh) < 1.0 and absf(bench.position.y - (rp.size.y - need_h + mh)) < 1.0, "overnight ui: the collapsed bench hides exactly its pulled-up part (off %.0f, part %.0f)" % [float(rp.get("_bench_off")), mh])
		var twice := false
		for c in more.get_children():
			if c is Label and (c as Label).text == line.text:
				twice = true
		_expect(not twice, "overnight ui: the bench drawer does not repeat the strip's line ('%s')" % line.text)
	else:
		_fail("overnight ui: the Research page built no bench")
	_expect(float(rp.get("TOP_ROW_H")) >= 44.0 and float(rp.get("SHADE_A")) >= 0.95 and int(rp.get("SUB_MIN_FS")) >= 10, "overnight ui: Research chips a finger tall, the top bar backed, the line under a node readable")
	rp.queue_free()
	await process_frame
	# 2. a MAIN tab strip with icons: Quests' four tabs show a word on every tab (never three bare icons)
	var qs := UIKit.tabs(["Daily", "Career", "Trophies", "Endless", "Collection"], Callable(), 0, [], [3],
		[UIKit.ic("tab_daily"), UIKit.ic("tab_career"), UIKit.ic("tab_trophies"), UIKit.ic("tab_repeat"), UIKit.ic("ic_pack")]) as TabStrip
	root.add_child(qs)
	qs.size = Vector2(448, 44)
	qs.call("_fit")
	_expect(qs != null and int(qs.fit_mode) != TabStrip.FIT_CROWDED and not qs.crowded, "overnight ui: Quests' tabs show their names (fit %d)" % int(qs.fit_mode))
	var hs := UIKit.tabs(["Hero", "Base", "Drone", "Forge"], Callable(), 0, [], [], [UIKit.ic("tab_hero"), UIKit.ic("ic_base"), UIKit.ic("tab_drone"), UIKit.ic("tab_workshop")]) as TabStrip
	root.add_child(hs)
	hs.size = Vector2(448, 44)
	hs.call("_fit")
	_expect(int(hs.fit_mode) == TabStrip.FIT_FULL, "overnight ui: Heroes' tabs keep icon + name (fit %d)" % int(hs.fit_mode))
	qs.queue_free()
	hs.queue_free()
	# 3. the Expedition map's Field works hint only when a works stop is still ahead
	var rm: Control = load("res://run_map.gd").new()
	var rows: Array = []
	for r in Runs.STEPS + 1:
		rows.append([{"k": "start" if r == 0 else "fight"}])
	rm.set("run", {"step": 0, "map": rows, "at": 0, "path": [], "no_board": true})
	_expect(not bool(rm.call("_works_ahead")), "overnight ui: no works stop on the board, no Field works hint")
	rows[3] = [{"k": "works"}]
	_expect(bool(rm.call("_works_ahead")), "overnight ui: a works stop ahead, the hint may show")
	rm.set("run", {"step": 4, "map": rows, "at": 0, "path": [], "no_board": true})
	_expect(not bool(rm.call("_works_ahead")), "overnight ui: a works stop already passed does not count")
	rm.free()
	# 4. a level bar's right number is never below the level shown on its left
	var lb := TabKit.level_bar(6, 2)
	_expect((lb.get_child(lb.get_child_count() - 1) as Label).text == "6", "overnight ui: a drone above its body's cap reads Lv.6 .. 6, not .. 2")
	lb.free()
	lb = TabKit.level_bar(3, 10)
	_expect((lb.get_child(lb.get_child_count() - 1) as Label).text == "10", "overnight ui: under the cap the bar still ends at the cap")
	lb.free()
	_expect(FileAccess.get_file_as_string("res://gear.gd").contains("UIKit.title(str(maxi(cap, lv))"), "overnight ui: the hero's level bar ends at his level when it is above the cap")
	# 5. the Forge: no "needs no parts" line beside "Keeps n Alloy for the next levels"
	var fsrc := FileAccess.get_file_as_string("res://forge.gd")
	_expect(not fsrc.contains("Your next building level needs no parts") and fsrc.contains("\" Later levels do.\" if _keep_text() != \"\""), "overnight ui: the Forge's need line agrees with what the machine keeps")
	# 6. Campaign: the star bar ends far enough in for the 30-star pod's ring and glow (36 px pod at most)
	_expect(float(load("res://stage_map.gd").BAR_END_IN) >= 36.0, "overnight ui: the planet plate's last pod stays on the card")
	# 7. Campaign title on the left after Back, as every page
	var ssrc := FileAccess.get_file_as_string("res://stage_map.gd")
	_expect(ssrc.contains("UIKit.screen_title(\"Campaign\")") and not ssrc.contains("UIKit.title(\"CAMPAIGN\", 20, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)"), "overnight ui: the Campaign title sits left like the other pages")
	# 8. the end card: no frozen fight text behind it, a finger-sized Auto next tick
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("func _show_end(won: bool) -> void:\n\tfloaters.clear()") and bsrc.contains("tick.custom_minimum_size = Vector2(0, 44)"), "overnight ui: the end card clears the fight's floating text and its tick is 44 tall")
	# 10. one spelling of What's New
	_expect(WhatsNew.TITLE == "What's New" and FileAccess.get_file_as_string("res://settings.gd").contains("_link(WhatsNew.TITLE") and FileAccess.get_file_as_string("res://hub.gd").contains("[WhatsNew.TITLE,") and not FileAccess.get_file_as_string("res://settings.gd").contains("\"What is new\""), "overnight ui: What's New is spelt one way")
	Progress.write(keep)

# ==== SECOND LOOK (REVIEW-overnight.md "Second look"): the overnight fixes checked again, the slips fixed ====
func _check_second_look() -> void:
	var was_dev := DevTools.on
	DevTools.on = false
	var keep := Progress.read()
	# 1. a save dev465-dev470 already brought to version 6 (Rudy's phone) gets its old weapon price noted (version 7)
	var el := String(Heroes.ROSTER["rook"].element)
	var want := {}
	for l in range(1, 25):
		var n1 := Arsenal.old_need(l, el)
		for k in n1:
			want[k] = int(want.get(k, 0)) + int(n1[k])
	var v6 := {"version": 6, "hp_convert": 1, "one_weapon": true, "arsenal": {"rook": {"equipped": "sidearm", "owned": ["sidearm"], "levels": {"sidearm": 25}}}}
	var m6: Dictionary = SaveIO._migrate(v6.duplicate(true))
	_expect(SaveIO.VERSION >= 7 and int(m6.version) == SaveIO.VERSION and Arsenal.paid_old(m6, "rook", "sidearm") == 25 and JSON.stringify(Arsenal.refund(m6, "rook", "sidearm").parts) == JSON.stringify(want),
		"second look: a version-6 save brought over from dev462 pays back the old price on a reset")
	var fresh6 := v6.duplicate(true)
	fresh6.erase("hp_convert")
	_expect(Arsenal.paid_old(SaveIO._migrate(fresh6), "rook", "sidearm") == 0, "second look: a save started on dev465 or later keeps today's price")
	var m7: Dictionary = SaveIO._migrate(m6.duplicate(true))
	_expect(Arsenal.reset(m7, "rook", "sidearm") and Arsenal.paid_old(SaveIO._migrate(m7), "rook", "sidearm") == 0, "second look: a version-7 save is not noted again after a reset")
	# 2 + 8. a bar tap kept through a pod opening is dropped when the opening's close put up a pop-up
	Progress.write({"stage_unlocked": 3, "coins": 100, "crystals": 10, "energy": Energy.MAX, "energy_t": Time.get_unix_time_from_system(), "hints_on": false})
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 4:
		await process_frame
	var before: Dictionary = hub._modal_ids()
	hub._nav_modals = before
	hub._nav_queued = ["NavGear", "res://gear.tscn"]
	var dlg: Dictionary = UIKit.dialog(hub, Control.new())
	var dlayer: Control = dlg.layer
	_expect(dlayer.is_in_group("kit_modal") and hub._modal_new().size() == 1, "second look: a pop-up put up after the tap is seen")
	hub._nav_after_pod()
	_expect(Array(hub._nav_queued).is_empty() and hub._current_view == null and not bool(hub._transitioning), "second look: the kept tap is dropped, the page under the pop-up stays")
	hub._nav_modals = hub._modal_ids()
	_expect(Array(hub._modal_new()).is_empty(), "second look: a pop-up already up when the tap was kept does not count")
	var sh: Dictionary = UIKit.sheet_frame(hub)
	var slayer: Control = sh.layer
	_expect(slayer.is_in_group("kit_modal"), "second look: a drawer marks itself as a pop-up too")
	# (the layers go with the hub: freed alone, their motion callbacks logged freed captures)
	hub.queue_free()
	await process_frame
	# 3. "Open another" for crystals keeps the short unlock beat past its question
	var st: Control = load("res://store.gd").new()
	var seen := [false, true]
	st._again_open(true, func() -> void: seen[0] = ChestReveal._again_next)
	seen[1] = ChestReveal._again_next
	_expect(bool(seen[0]) and not bool(seen[1]), "second look: the opening after the question is an 'again' one, and the flag is cleared after")
	st.free()
	var ssrc := FileAccess.get_file_as_string("res://store.gd")
	for f in ["func _pod_again_crystals("]:   # (a beacon's again is the Beacon Platform's own button since 2026-12-05)
		var body := ssrc.substr(ssrc.find(f), 700)
		var at_read := body.find("var again := ChestReveal._again_next")
		var at_wait := body.find("await _spend_ok(")
		_expect(at_read > 0 and at_wait > at_read and body.contains("_again_open(again, "), "second look: %s reads the again flag before its question" % f)
	# 4 + 6. Heat's sky ceiling is a hard one: nothing past it, the second formation and the escort included
	var B = load("res://battle.gd")
	var bn = B.new()
	bn.stage_unlocked = 60
	bn._hero_id = "rook"
	bn.stage = 59
	bn.heat = 10
	bn._heat_top = 60
	bn.wave_index = 12
	var top: int = bn._field_top()
	bn.enemies = []
	for i in top:
		bn.enemies.append({"pos": Vector2(240.0, 200.0)})
	_expect(bn._heat_room(10) == 0, "second look: a full Heat sky has no room (%d)" % bn._heat_room(10))
	bn.wave_queue = ["probe", "probe", "probe", "gunner", "scout", "scout", "scout", "scout"]
	bn._spawn_formation(1.0)
	_expect(bn.enemies.size() == top and bn.wave_queue.size() == 8, "second look: a second formation into a full Heat sky waits (%d live)" % bn.enemies.size())
	bn.enemies.resize(top - 3)
	bn._spawn_formation(0.0)
	_expect(bn.enemies.size() <= top and bn.wave_queue.has("gunner"), "second look: a wedge's escort counts against the ceiling (%d live of %d)" % [bn.enemies.size(), top])
	bn.heat = 0
	_expect(bn._heat_room(10) == 10, "second look: plain fights are not cut")
	bn.enemies = []
	bn.wave_queue = []
	bn.free()
	# 7. the Field works hint sits under the top strip, clear of the hero at the foot of the board
	var page := Control.new()
	page.size = Vector2(480, 960)
	root.add_child(page)
	Progress.write({"hints_on": true, "hints": []})
	_expect(Hints.show(page, ["works"], 140.0) == "works", "second look: the Field works hint shows")
	var card := page.get_meta("hint_card") as Control
	_expect(card != null and is_equal_approx(card.anchor_top, 0.0) and is_equal_approx(card.anchor_bottom, 0.0) and card.offset_top >= 140.0 and card.offset_top <= 171.0 and card.offset_bottom - card.offset_top > 40.0,
		"second look: the hint card sits at the top of the board, not over the hero's start")
	_expect(FileAccess.get_file_as_string("res://run_map.gd").contains("Hints.show(self, [\"works\"], _hint_top())"), "second look: the Expedition board asks for the top place")
	page.queue_free()
	# 10. Research's top bar: solid, with a gradient in it (no flat band)
	var rp = load("res://research_page.gd")
	var rsrc := FileAccess.get_file_as_string("res://research_page.gd")
	_expect(float(rp.get("SHADE_A")) >= 0.95 and Color(rp.get("SHADE_TOP")) != Color(0.012, 0.024, 0.055) and rsrc.contains("PackedColorArray([lift, lift, deep, deep])"),
		"second look: the Research top bar is solid and shaded, not one flat colour")
	Progress.write(keep)
	DevTools.on = was_dev
	print("second look: checked (%d failures in all so far)" % fails)
# ==== END SECOND LOOK ====

# PHONE NOTES 2026-12-05 #12 (Modes > Campaign card): no "WAITING FOR YOU" tag in the card's top corner; what waits
# on the trail is a gold "Continue" line UNDER the stage name, so the stage name leads; the play disc stays the one gold button
func _check_pn5_campaign_card() -> void:
	var was_dev := DevTools.on
	DevTools.on = false
	var keep := Progress.read()
	var all_read := []
	for a in Campaign.STORY.size():
		for i in Campaign.STORY[a].size():
			all_read.append("%d/%d" % [a, i])
	var stars := {}
	for s in range(1, 11):
		stars[str(s)] = 3
	var cases := [
		[{"stage_unlocked": 26, "selected_stage": 26, "hints_on": false, "campaign": {"read": [], "chests": {}}}, ""],
		[{"stage_unlocked": 26, "selected_stage": 26, "hints_on": false, "stars": stars, "campaign": {"read": all_read, "chests": {}}}, "Star chest ready"],
		[{"stage_unlocked": 26, "selected_stage": 26, "hints_on": false, "stars": stars, "campaign": {"read": all_read, "chests": {"0": 3}}}, ""]]
	for c in cases:
		Progress.write(c[0])
		var pg: Control = (load("res://modes.tscn") as PackedScene).instantiate()
		root.add_child(pg)
		for k in 3:
			await process_frame
		var card: Button = pg.find_child("Mode_standard", true, false) as Button
		var texts: Array[String] = []
		var gold_line: Label = null
		if card:
			for l in card.find_children("*", "Label", true, false):
				texts.append((l as Label).text)
				if (l as Label).text == "Star chest ready":   # (the new Modes banner, 7 Dec: only a chest gets a line; a story note shows on the Map chip)
					gold_line = l as Label
		var want: String = c[1]
		_expect(card != null and card.find_child("State", true, false) == null, "pn5 campaign card: no state tag in the corner (%s)" % str(texts))
		var at_stage := texts.find("Stage 26  ·  %s" % StageData.stage_name(26))
		if want == "":
			_expect(at_stage > 0 and gold_line == null, "pn5 campaign card: nothing waiting = no Continue line (%s)" % str(texts))
		else:
			_expect(at_stage > 0 and texts.find(want) == at_stage + 1 and gold_line != null and gold_line.get_theme_color("font_color").is_equal_approx(UIKit.GOLD),
				"pn5 campaign card: '%s' sits in gold right under the stage name (%s)" % [want, str(texts)])
		pg.queue_free()
		await process_frame
	Progress.write(keep)
	DevTools.on = was_dev

# ==== PHONE NOTE 7, 2026-12-05 (PHONE-NOTES-2026-12-05.md): the Base's LEVEL UP = the hero page's ====
# "Base > building: the gold LEVEL UP bar grows and shrinks; its font is smaller and not aligned. Match the hero page."
# The pod card's and the building sheet's LEVEL UP come from the hero page's own builder (gear.gd _level_cost_box):
# the same height, the word in the same title font and size, the price on the same one centred line; nothing breathes.
func _pn7_shape(b: Button) -> Dictionary:
	if b == null:
		return {}
	var box := b.get_node_or_null("LevelCost") as HBoxContainer
	if box == null:
		return {}
	var labels: Array = []
	for c in box.get_children():
		if c is Label:
			labels.append(c)
	var t: Label = labels[0]
	return {"h": b.custom_minimum_size.y, "fill": b.size_flags_horizontal == Control.SIZE_EXPAND_FILL, "align": int(box.alignment),
		"word_px": t.get_theme_font_size("font_size"), "word_font": t.get_theme_font("font") == UIKit.title_font(),
		"price_px": (labels[1] as Label).get_theme_font_size("font_size") if labels.size() > 1 else 0}

func _check_pn7_base_level_btn() -> void:
	var keep := Progress.read()
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "crystals": 0, "pilot_xp": 0,
		"parts": {"alloy": 60, "cell": 12}, "hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 3}, "tiers": {"rook": 1}},
		"base": {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 1}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	var hb: Button = gp.get("_level_btn")
	var hbox: HBoxContainer = gp.get("_level_box")
	_expect(hbox != null and hbox.visible, "note 7: the hero page shows LEVEL UP with its price inside the gold button")
	var hero := _pn7_shape(hb)
	gp.call("_dbg_base", "pod", "0")
	await process_frame
	await process_frame
	var bt: Node = gp.get("_base_tab")
	var pod_btn: Button = null
	for n in bt.find_children("*", "Button", true, false):
		if (n as Button).get_node_or_null("LevelCost") != null:
			pod_btn = n
	var pod := _pn7_shape(pod_btn)
	_expect(not hero.is_empty() and not pod.is_empty() and hero.h == pod.h and hero.fill == pod.fill and hero.align == pod.align and hero.word_px == pod.word_px and bool(pod.word_font) and hero.price_px == pod.price_px,
		"note 7: the pod card's LEVEL UP has the hero page's size, title font, price line and centring (hero %s, pod %s)" % [str(hero), str(pod)])
	# the building sheet's LEVEL UP too
	bt.call("building_sheet", "shield_gen")
	await process_frame
	var sheet_btn: Button = null
	for n in gp.find_children("*", "Button", true, false):
		if n != pod_btn and n != hb and (n as Button).get_node_or_null("LevelCost") != null:
			sheet_btn = n
	var sh := _pn7_shape(sheet_btn)
	_expect(not sh.is_empty() and not hero.is_empty() and sh.h == hero.h and sh.word_px == hero.word_px and sh.price_px == hero.price_px and sh.align == hero.align,
		"note 7: the building sheet's LEVEL UP matches the hero page's (%s)" % str(sh))
	# nothing breathes (headless never starts the tween, so the source says it): the hero page's button stands still too
	var src := FileAccess.get_file_as_string("res://base_tab.gd")
	_expect(not src.contains("UIKit.breathe(up") and not src.contains("UIKit.breathe(pick") and not src.contains("_cost_btn(\"LEVEL UP\""),
		"note 7: the Base's LEVEL UP and CHOOSE A BUILDING do not breathe, and no LEVEL UP uses the old two-line cost button")
	# a late building's four costs fit on the one line: the price steps down, the word does not
	var late: HBoxContainer = gp.call("_level_cost_box", "LEVEL UP", 24600, {"alloy": 110, "cell": 8, "core": 1})
	var lw: Label = late.get_child(0)
	_expect(lw.get_theme_font_size("font_size") == 20 and late.get_combined_minimum_size().x < 400.0,
		"note 7: LEVEL UP with coins + three parts keeps the word at 20 and fits the card (%.0f px)" % late.get_combined_minimum_size().x)
	late.free()
	gp.queue_free()
	await process_frame
	Progress.write(keep)
	print("note 7: checked")
# ==== END PHONE NOTE 7 ====

# ==== PHONE NOTE 7 FIX: only the coin is tinted on the gold LEVEL UP ====
# The shared LEVEL UP once tinted every picture in its price coin-amber, so Alloy read as a second coin and the Cell
# as olive. Only the coin takes the dark amber (and gets its colours back when the button is off); parts keep theirs.
func _check_pn7_part_colours() -> void:
	var gp: Control = load("res://gear.gd").new()
	var late: HBoxContainer = gp.call("_level_cost_box", "LEVEL UP", 24600, {"alloy": 110, "cell": 8})
	var coin_tint := false
	var parts_plain := true
	var n_parts := 0
	var i := 0
	for c in late.get_children():
		if c is TextureRect:
			if i == 0:
				coin_tint = (c as TextureRect).modulate == UIKit.COIN_ON_GOLD and c.has_meta("on_gold")
			else:
				n_parts += 1
				if (c as TextureRect).modulate != Color.WHITE or c.has_meta("on_gold"):
					parts_plain = false
			i += 1
	_expect(coin_tint, "note 7 fix: the coin on the gold LEVEL UP is tinted dark amber (it vanishes otherwise)")
	_expect(n_parts == 2 and parts_plain, "note 7 fix: Alloy and Cell on the gold LEVEL UP keep their own colours (%d parts)" % n_parts)
	late.free()
	gp.free()
	print("note 7 fix: checked")
# ==== END PHONE NOTE 7 FIX ====

# ==== PN5B PATROL (REVIEW-pn5b-patrol.md) ====
# Collecting is free and not counted (no "collects left"); the day still farms at most the old best day
# (Patrol.DAY_WORTH_S = 9 h at full speed); two instant fills a day for Fuel (5, then 10), each a full store at once,
# outside the day's limits; the counters reset at the day change and a clock set back gives nothing new.
func _check_pn5b_patrol() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var h := 3600.0
	var now := Time.get_unix_time_from_system()
	# 1. collects: four 3 h apart, each pays until the day's worth is reached; no counter anywhere
	var ps := {"stage_unlocked": 20, "coins": 0, "energy": Energy.MAX, "energy_t": now,
		"patrol": {"stage": 19, "since": now - 3.0 * h, "stored_s": 0.0, "store": {}, "day": Patrol.today(), "day_s": 0.0}}
	var paid := 0
	for i in 4:
		if not Patrol.claim(ps).is_empty():
			paid += 1
		ps.patrol["since"] = float(ps.patrol.since) - 3.0 * h
	var pr := Patrol.read(ps)
	_expect(Patrol.day_done(pr) and not Patrol.day_done({"day_w": 2.0 * h, "day_s": 3.0 * h}) and Patrol.day_done({"day_w": 6.0 * h, "day_s": Patrol.DAY_CAP_S}), "pn5b patrol: day_done when the day's worth or the day's time is used up")
	_expect(paid == 3 and absf(float(pr.day_w) - Patrol.DAY_WORTH_S) < 1.0,"pn5b patrol: collects are free and not counted; three 3 h collects reach the day's worth, a fourth finds nothing (%d, %.2f h)" % [paid, float(pr.day_w) / h])
	_expect(Patrol.claim({"stage_unlocked": 20, "patrol": {"stage": 19, "since": now, "stored_s": 0.0, "store": {"coins": 0.4}, "day": Patrol.today()}}).is_empty(),"pn5b patrol: nothing whole stored = nothing collected")
	_expect(absf(Patrol._time_for_worth(0.0, Patrol._full_speed_s(0.0, 7.0 * h)) - 7.0 * h) < 1.0 and absf(Patrol._time_for_worth(4.0 * h, Patrol._full_speed_s(4.0 * h, 9.0 * h)) - 5.0 * h) < 1.0, "pn5b patrol: the worth-to-time helper inverts the speed curve")
	# 2. fills: 5, then 10, then none; a full store at once; the store, its clock and the day's limits untouched
	var fs := {"stage_unlocked": 20, "coins": 0, "energy": 30, "energy_t": now,
		"patrol": {"stage": 19, "since": now, "stored_s": 2.0 * h, "store": {"coins": 7.5}, "day": Patrol.today(), "day_s": 2.0 * h, "day_w": 2.0 * h}}
	var full := Patrol.full_store(fs, 19)
	_expect(Patrol.fill_cost(Patrol.read(fs)) == 5 and Patrol.fills_left(Patrol.read(fs)) == 2, "pn5b patrol: the first fill of the day costs 5 Fuel")
	var f1 := Patrol.fill(fs)
	var p1 := Patrol.read(fs)
	_expect(not f1.is_empty() and int(fs.energy) == 25 and int(fs.coins) >= int(floor(float(full.coins))) and int(floor(float(full.coins))) > 0, "pn5b patrol: a fill pays a full store at once for 5 Fuel (coins %d, full %.0f)" % [int(fs.coins), float(full.coins)])
	_expect(absf(float(p1.stored_s) - 2.0 * h) < 5.0 and absf(float(p1.day_w) - 2.0 * h) < 5.0 and int(floor(float(p1.store.coins))) == 7, "pn5b patrol: a fill leaves what is stored (its whole amounts), the store's clock and the day's limits alone")
	_expect(Patrol.fill_cost(p1) == 10, "pn5b patrol: the second fill costs 10")
	var f2 := Patrol.fill(fs)
	var e2 := int(fs.energy)
	var f3 := Patrol.fill(fs)
	_expect(not f2.is_empty() and e2 == 15 and f3.is_empty() and int(fs.energy) == 15 and Patrol.fill_cost(Patrol.read(fs)) == 0, "pn5b patrol: two fills a day, the third is refused and costs nothing")
	var poor := {"stage_unlocked": 20, "energy": 3, "energy_t": now, "patrol": {"stage": 19, "since": now, "day": Patrol.today()}}
	_expect(Patrol.fill(poor).is_empty() and int(poor.energy) == 3 and int(Patrol.read(poor).day_fills) == 0, "pn5b patrol: not enough Fuel = no fill, nothing counted")
	_expect(Patrol.fill({"stage_unlocked": 1, "energy": 60, "energy_t": now}).is_empty(), "pn5b patrol: no fill before stage 1 is cleared")
	# 3. the day change resets the fills; a clock set back does not
	_expect(Patrol.fill_cost(Patrol.read({"stage_unlocked": 20, "patrol": {"day": Patrol.today() - 1, "day_fills": 2, "day_w": Patrol.DAY_WORTH_S}})) == 5, "pn5b patrol: a new day brings the fills back")
	var back := Patrol.read({"stage_unlocked": 20, "patrol": {"day": Patrol.today() + 1, "day_fills": 2, "day_w": Patrol.DAY_WORTH_S}})
	_expect(Patrol.fill_cost(back) == 0 and float(back.day_w) >= Patrol.DAY_WORTH_S, "pn5b patrol: a clock set back gives no fresh fills or farming")
	# 4. an old save (day_claims, no day_w) works: its day's seconds stand in for the worth
	var old := {"stage_unlocked": 20, "patrol": {"stage": 19, "since": now - 2.0 * h, "stored_s": 0.0, "store": {}, "day": Patrol.today(), "day_s": 6.0 * h, "day_claims": 2}}
	var og := Patrol.claim(old)
	_expect(not og.is_empty() and not (old.patrol as Dictionary).has("day_claims") and absf(float(old.patrol.day_w) - 8.0 * h) < 5.0, "pn5b patrol: an old save with two collects used still collects; day_claims is dropped")
	# 5. the red dot: a good haul stored, whatever was collected before
	var dot := {"stage_unlocked": 20, "patrol": {"stage": 19, "since": now - 6.5 * h, "stored_s": 0.0, "store": {}, "day": Patrol.today(), "day_s": 0.0}}
	_expect(bool(Progress.attention(dot).patrol), "pn5b patrol: six hours stored lights the Patrol dot")
	Patrol.claim(dot)
	_expect(not bool(Progress.attention(dot).patrol), "pn5b patrol: collecting clears the dot")
	# 6. no "collects left" wording, no Fuel on COLLECT
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	_expect(not hsrc.contains("collect%s left today") and not hsrc.contains("Collect Patrol") and not hsrc.contains("PATROL_COST"), "pn5b patrol: no collects-left line, collecting costs no Fuel")
	# 7. the Patrol page (patrol_page.tscn since 2026-12-07; it was a sheet on Home): COLLECT gold, Claim again with its
	# price and a "2 left today" badge, Back tomorrow after both
	var keep := Progress.read()
	var sv := {"stage_unlocked": 20, "selected_stage": 19, "coins": 0, "crystals": 0, "energy": Energy.MAX, "energy_t": now, "hints_on": false,
		"last_seen": now, "seen_build": BuildInfo.BUILD, "patrol": {"stage": 19, "since": now - 4.0 * h, "stored_s": 0.0, "store": {}, "day": Patrol.today()}}
	Progress.write(sv)
	var hub: Control = (load("res://patrol_page.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 2:
		await process_frame
	var col: Button = hub.find_child("PatrolCollect", true, false) as Button
	var fil: Button = hub.find_child("PatrolFill", true, false) as Button
	var badge := hub.find_child("FillsLeft", true, false)
	_expect(col != null and not col.disabled and fil != null and not fil.disabled and _texts_of(fil).contains("Claim again") and _texts_of(fil).contains("5 Fuel") and badge != null and _texts_of(badge).contains("2 left today"), "pn5b patrol: the page shows COLLECT and Claim again · 5 Fuel, 2 left today (%s)" % (_texts_of(fil) if fil != null else "none"))
	if fil != null:
		fil.pressed.emit()
		await process_frame
		var f2b: Button = hub.find_child("PatrolFill", true, false) as Button
		_expect(f2b != null and _texts_of(f2b).contains("10") and _texts_of(f2b).contains("1 left today") and int(Progress.read().energy) == Energy.MAX - 5, "pn5b patrol: after one fill the button asks 10, 1 left today (%s)" % (_texts_of(f2b) if f2b != null else "none"))
		if f2b != null:
			f2b.pressed.emit()
			await process_frame
		var f3b: Button = hub.find_child("PatrolFill", true, false) as Button
		_expect(f3b != null and f3b.disabled and _texts_of(f3b).contains("Back tomorrow") and not _texts_of(f3b).contains("Claim again") and f3b.find_child("FillsLeft", true, false) == null and int(Progress.read().energy) == Energy.MAX - 15, "pn5b patrol: both fills used: Back tomorrow, greyed, no badge")
	hub.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0
	print("pn5b patrol: checked")

# every Label's text under a node, joined (for buttons drawn as a row of labels)
func _texts_of(n: Node) -> String:
	var out := ""
	for l in n.find_children("*", "Label", true, false):
		out += (l as Label).text + " "
	return out
# ==== END PN5B PATROL ====
# ==== PATROL PAGE (SETTLED-2026-12-07.md "Patrol page", REVIEW-patrol.md) ====
# Patrol is its own page (patrol_page.tscn), not a sheet on Home: the header with the drone, the WHY line and the nudge
# (none at the top stage), the rate strip, the store bar's words, ten loot slots plainest first, one gold button.
func _check_patrol_page() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var now := Time.get_unix_time_from_system()
	var h := 3600.0
	var keep := Progress.read()
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	_expect(hsrc.contains("_smooth_change_scene(\"res://patrol_page.tscn\")") and not hsrc.contains("func _patrol_fill") and not hsrc.contains("_patrol_body"), "patrol page: the Home drone opens the page; the old sheet code is gone")
	# a stage-20 save, 7h 20m stored, a few kinds whole
	var cases := [[20, 7.0 * h + 20.0 * 60.0, {"coins": 140.4, "alloy": 9.2, "cell": 1.5, "suitpatch": 2.1}], [StageData.MAX_STAGE + 1, Patrol.CAP_S, {}]]
	for cs in cases:
		var su := int(cs[0])
		Progress.write({"stage_unlocked": su, "selected_stage": su - 1, "coins": 0, "crystals": 0, "energy": 30, "energy_t": now, "hints_on": false,
			"last_seen": now, "seen_build": BuildInfo.BUILD, "patrol": {"stage": su - 1, "since": now, "stored_s": float(cs[1]), "store": cs[2], "day": Patrol.today()}})
		var pg: Control = (load("res://patrol_page.tscn") as PackedScene).instantiate()
		root.add_child(pg)
		await process_frame
		var why := pg.find_child("WhyLine", true, false) as Label
		var nudge := pg.find_child("Nudge", true, false) as Label
		var tl := pg.find_child("StoreTime", true, false) as Label
		var col := pg.find_child("PatrolCollect", true, false) as Button
		var loot := pg.find_child("Loot", true, false)
		_expect(pg.find_child("BackButton", true, false) != null and pg.find_child("Scene", true, false) != null and pg.find_child("Rates", true, false) != null and _gold_buttons(pg).size() == 1, "patrol page (stage %d): Back, the drone header, the rates, one gold button" % (su - 1))
		var why_want := ("Stage %d  ·  rises with every stage you clear" if su - 1 < StageData.MAX_STAGE else "Stage %d  ·  the top stage") % (su - 1)
		_expect(why != null and why.text == why_want, "patrol page: the WHY line names the stage, and says the top stage at %d (%s)" % [StageData.MAX_STAGE, why.text if why != null else "none"])
		if su - 1 < StageData.MAX_STAGE:
			_expect(nudge != null and nudge.text == "Clear Stage %d to raise your rates" % su, "patrol page: the nudge names the next stage (%s)" % (nudge.text if nudge != null else "none"))
			_expect(tl != null and tl.text == "7h 20m of 12h", "patrol page: the store says 7h 20m of 12h (%s)" % (tl.text if tl != null else "none"))
			var first: Node = loot.get_child(0) if loot != null else null
			var kinds: Array = []
			for sl in (loot.get_children() if loot != null else []):
				if sl.has_meta("item"):
					kinds.append(String(Dictionary(sl.get_meta("item")).k))
			_expect(loot != null and loot.get_child_count() == 10 and kinds == ["coins", "alloy", "cell", "suitpatch"] and first != null and first.find_child("Count", true, false) != null, "patrol page: ten slots, the loot plainest first, a count in the corner (%s)" % str(kinds))
			_expect(col != null and not col.disabled, "patrol page: COLLECT is lit while something whole is stored")
		else:
			_expect(nudge == null, "patrol page: at the top stage only the WHY line")
			_expect(tl != null and tl.text == "Store full", "patrol page: a full store says Store full (%s)" % (tl.text if tl != null else "none"))
			_expect(col != null and col.disabled, "patrol page: COLLECT greyed while nothing whole is stored")
		pg.queue_free()
		await process_frame
	# the rate strip is Patrol.per_wave at full speed, an hour's waves
	var rs := {"stage_unlocked": 31}
	var pscript: GDScript = load("res://patrol_page.gd")
	var rates: Dictionary = pscript.call("per_hour", rs, 30)
	_expect(absf(float(rates.coins) - float(Patrol.per_wave(30).coins) * Patrol.WAVES_PER_HOUR * (1.0 + float(Research.bonus(rs).patrol))) < 0.01 and String(pscript.call("headline", rates)) != "coins", "patrol page: coins an hour = a wave's coins x %d waves; one headline item beside them" % int(Patrol.WAVES_PER_HOUR))
	var gs: Array = pscript.call("slot_items", {"gear": 2, "alloy": 3})
	_expect(gs.size() == 2 and String(gs[0].k) == "coins" and bool(gs[0].more), "patrol page: salvage alone still shows the coin slot with a + (%s)" % str(gs))
	# (review 2026-12-07) an old save with more than ten kinds stored: the grid grows a row, nothing hidden
	var many := {"coins": 5.0, "alloy": 5.0, "cell": 5.0, "core": 5.0, "barrel": 5.0, "rotor": 5.0, "suitpatch": 5.0, "look_shard": 5.0, "ess_ion": 5.0, "ess_frost": 5.0, "ess_scavenger": 5.0}
	Progress.write({"stage_unlocked": 40, "selected_stage": 39, "coins": 0, "crystals": 0, "energy": 30, "energy_t": now, "hints_on": false,
		"last_seen": now, "seen_build": BuildInfo.BUILD, "patrol": {"stage": 39, "since": now, "stored_s": h, "store": many, "day": Patrol.today()}})
	var pgm: Control = (load("res://patrol_page.tscn") as PackedScene).instantiate()
	root.add_child(pgm)
	await process_frame
	var lm := pgm.find_child("Loot", true, false)
	var lit := 0
	for sl in (lm.get_children() if lm != null else []):
		if sl.has_meta("item"):
			lit += 1
	_expect(lm != null and lit == many.size() and lm.get_child_count() == 15, "patrol page: eleven kinds stored show all eleven, the grid grows to 15 slots (%d shown of %d slots)" % [lit, lm.get_child_count() if lm != null else -1])
	pgm.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0
	print("patrol page: checked")
# ==== END PATROL PAGE ====
# ==== PHONE NOTES 5 DEC, TASK B (REVIEW-pn5b-base.md): Base tab "Themes" -> "Sets", the Core tab gone ====
# Three sub-tabs: Loadout, Buildings, Sets (the word lives in Base.SET_WORD, one place). The Core tab's pulse is ONE
# row on Loadout (a whole set's power, else Pod 1's extra, else a plain pulse), shown once the pulse is open.
func _pn5b_texts(n: Node) -> String:
	var out := ""
	for l in n.find_children("*", "Label", true, false):
		out += String((l as Label).text) + "\n"
	return out

func _pn5b_strip(bt: Node) -> TabStrip:
	for st in bt.find_children("*", "TabStrip", true, false):
		if (st as TabStrip).style == TabStrip.SUB:
			return st as TabStrip
	return null

func _check_pn5b_base_sets() -> void:
	_expect(BaseTab.NAMES == ["Loadout", "Buildings", Base.SETS_WORD] and Base.SETS_WORD == Base.SET_WORD + "s" and Base.SET_WORD == "Set", "pn5b: the Base sub-tabs are Loadout / Buildings / %s, the word from Base.SET_WORD" % Base.SETS_WORD)
	_expect(Base.set_title("fortress") == "Fortress set" and Base.set_title("war_machine") == "War Machine set", "pn5b: a set reads 'Fortress set' (%s)" % Base.set_title("fortress"))
	var src := FileAccess.get_file_as_string("res://base_tab.gd")
	_expect(not src.contains("\"Themes\"") and not src.contains("%s theme") and not src.contains("func _core(") and not src.contains("sub == 3"), "pn5b: base_tab.gd has no 'Themes' word, no '<name> theme', no Core tab and no sub-tab 3")
	var keep := Progress.read()
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 3}, "tiers": {"rook": 1}},
		"base": {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 1}}}
	Progress.write(s)
	BaseTab.sub = 3   # an old session's Core tab: it must land on Loadout
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	gp.call("_dbg_base", "core", "shield_gen,plating,repair_bay,reactor")   # the whole Fortress set
	await process_frame
	await process_frame
	var bt: Node = gp.get("_base_tab")
	var strip := _pn5b_strip(bt)
	_expect(BaseTab.sub == 0 and strip != null and strip.cells.size() == 3, "pn5b: three sub-tabs on the Base tab, Loadout open (%d)" % (strip.cells.size() if strip != null else -1))
	var row: Node = bt.find_child("PulseRow", true, false)
	var rt := _pn5b_texts(row) if row != null else ""
	_expect(row != null and rt.contains("CORE PULSE") and rt.contains("Bastion Burst") and rt.contains("Fortress set"), "pn5b: a whole Fortress set: the Loadout's Core Pulse row names its power and the set (%s)" % rt.replace("\n", " | "))
	_expect(row != null and rt.contains("%d s" % roundi(float(Heroes.cd_total(Progress.read(), Base.PULSE_WAIT).pulse))), "pn5b: the row shows the pulse's wait")
	var body: Node = bt.get("_body")
	var lab: Node = body.get_node_or_null("LabTile")
	_expect(lab == null or (row != null and lab.get_index() > (row as Control).get_parent().get_index()), "pn5b: the lab tile stays at the foot of Loadout, under the pulse row")
	gp.call("_dbg_base", "core", "repair_bay,-,-,-")
	await process_frame
	row = bt.find_child("PulseRow", true, false)
	rt = _pn5b_texts(row) if row != null else ""
	_expect(row != null and rt.contains(Base.pulse_name("repair_bay")) and rt.contains("Pod 1"), "pn5b: a building on Pod 1: the row names its extra (%s)" % rt.replace("\n", " | "))
	gp.call("_dbg_base", "core", "-,shield_gen,plating,-")
	await process_frame
	row = bt.find_child("PulseRow", true, false)
	rt = _pn5b_texts(row) if row != null else ""
	_expect(row != null and rt.contains(Base.PLAIN) and rt.contains(Base.taste_text({"th": "fortress", "step": 2})) and not rt.contains("no extra"), "pn5b: an empty Pod 1 with 2 of a set: a plain pulse plus the set's taste, no 'no extra' before it (%s)" % rt.replace("\n", " | "))
	gp.call("_dbg_base", "core", "-,shield_gen,-,-")   # an empty Pod 1 and no taste: 'no extra'
	await process_frame
	row = bt.find_child("PulseRow", true, false)
	rt = _pn5b_texts(row) if row != null else ""
	_expect(row != null and rt.contains(Base.PLAIN) and rt.contains("Pod 1 is empty: no extra"), "pn5b: an empty Pod 1 and no set taste: 'Pod 1 is empty: no extra' (%s)" % rt.replace("\n", " | "))
	# the Sets sub-tab: one card a set, and no 'theme' anywhere on the page
	gp.call("_dbg_base", "sets", "shield_gen,plating,repair_bay,reactor")
	await process_frame
	await process_frame
	var cards := 0
	for c in (body as Control).get_children():
		if c is VBoxContainer:
			cards += (c as VBoxContainer).get_child_count()
	var all := _pn5b_texts(gp)
	_expect(BaseTab.sub == BaseTab.SUB_SETS and cards == Base.THEME_ORDER.size(), "pn5b: the Sets sub-tab holds one card a set (%d)" % cards)
	_expect(not all.to_lower().contains("theme"), "pn5b: no 'theme' on the Sets sub-tab")
	bt.call("building_sheet", "shield_gen")
	await process_frame
	var sh: Node = bt.get("_sheet")
	var sheet_t := _pn5b_texts(sh) if is_instance_valid(sh) else ""
	_expect(sheet_t.contains("Fortress set") and not sheet_t.to_lower().contains(" theme"), "pn5b: a building's sheet names its sets as 'Fortress set'")
	# the pulse not open yet: no row on Loadout
	var s2 := Progress.read()
	s2["stage_unlocked"] = Base.PULSE_FROM
	Progress.write(s2)
	gp.call("_dbg_base", "pod", "0")
	await process_frame
	_expect(DevTools.on or bt.find_child("PulseRow", true, false) == null, "pn5b: before the pulse opens, Loadout shows no pulse row")
	gp.queue_free()
	await process_frame
	BaseTab.sub = 0
	Progress.write(keep)
	print("pn5b base sets: checked")
# ==== END PHONE NOTES 5 DEC, TASK B ====

# ==== BASE TAB 7 DEC (SETTLED-2026-12-07.md "BASE TAB", REVIEW-base.md) ====
# The deck is the star (drawn 1.3x on the Base tab only), three looks a building (Base.pic(id, lv), today's picture
# until Luna paints them), the pod card in four rows (picture + name + bar + swap / i, one big line, the Next strip,
# one gold LEVEL UP), the tier-up moments at Lv.5 and Lv.10.
func _bt7_card(bt: Node) -> Control:
	var slot: Node = bt.get("_card_slot")
	return (slot as Node).get_child(0) as Control if slot != null and slot.get_child_count() > 0 else null

func _check_base_tab_7dec() -> void:
	# 1. the three looks: the tiers sit on the perk and the evolution levels; no painting yet = today's picture
	_expect(Base.tier(1) == 1 and Base.tier(4) == 1 and Base.tier(5) == 2 and Base.tier(9) == 2 and Base.tier(10) == 3, "base 7 dec: looks I / II / III at Lv.1-4 / 5-9 / 10")
	_expect(Base.next_tier_level(1) == 5 and Base.next_tier_level(4) == 5 and Base.next_tier_level(5) == 10 and Base.next_tier_level(10) == 0, "base 7 dec: the next look comes at Lv.5, then Lv.10, then none")
	for bid in Base.ORDER:
		var id := String(bid)
		for n in [1, 2, 3]:
			if not Base.has_tier_pic(id, n):
				var lv := int(Base.TIER_FROM[n - 1])
				var below: Texture2D = Base.pic(id, int(Base.TIER_FROM[n - 2])) if n > 1 else Base.pic(id)
				_expect(Base.pic(id, lv) == below, "base 7 dec: %s has no look %d painted: Lv.%d shows the look below it" % [id, n, lv])
		_expect(Base.has_tier_pic(id, 1) or Base.pic(id).resource_path == "res://base/bld_%s.png" % id, "base 7 dec: %s's first look is today's picture until Luna paints bld_%s_t1" % [id, id])
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("_tex[\"bld_\" + id] = Base.pic(id, lv)"), "base 7 dec: the fight draws each building at the look of its level")
	_expect(bsrc.contains("Backdrop.draw_core_base(self, FIELD_W, BASE_Y, FIELD_H, time_alive, pods, shield / maxf(shield_max, 1.0), _theme_col)"), "base 7 dec: the fight draws the base at its own size (no scale argument)")
	var csrc := FileAccess.get_file_as_string("res://tools/cut_base2.gd")
	_expect(csrc.contains("func _cut_tiers(") and csrc.contains("\"b_%s_t%d\"") and csrc.contains("\"bld_%s_t%d\"") and csrc.contains("_over"), "base 7 dec: cut_base2.gd cuts b_<id>_t2 / _t3 (whole or _over pieces) into bld_<id>_t<n>")
	# 2. the deck: bigger on this page only, the fight's layout unchanged, the outer pods stay on the page when lifted
	_expect(BaseDeck.H >= 250.0 and is_equal_approx(BaseDeck.S, 1.3), "base 7 dec: the deck is about 270 px and draws the base 1.3x (%.0f px, %.2fx)" % [BaseDeck.H, BaseDeck.S])
	for w in [440.0, 456.0, 480.0]:
		var k: float = w / 480.0
		var same := true
		for i in 4:
			same = same and Backdrop.pod_pos(i, w, 100.0).is_equal_approx(Vector2(w * 0.5, 100.0) + Backdrop.POD_OFFS[i] * k)
		_expect(same and Backdrop.core_eye(w, 100.0).is_equal_approx(Vector2(w * 0.5, 100.0) + Backdrop.CORE_EYE * k), "base 7 dec: at size 1 the pods and the core sit where the fight always had them (%.0f px)" % w)
		var r: float = Backdrop.POD_D * 0.5 * k * BaseDeck.S * 1.12
		_expect(Backdrop.pod_pos(0, w, 100.0, BaseDeck.S).x - r >= 0.0 and Backdrop.pod_pos(3, w, 100.0, BaseDeck.S).x + r <= w, "base 7 dec: a lifted outer pod stays on a %.0f px page" % w)
		var d := Backdrop.pod_pos(0, w, 100.0, BaseDeck.S).distance_to(Backdrop.pod_pos(1, w, 100.0, BaseDeck.S))
		_expect(d >= Backdrop.POD_D * k * BaseDeck.S, "base 7 dec: the bigger pods do not overlap their neighbours (%.0f px apart)" % d)
	# 3. the pod card in four rows
	var keep := Progress.read()
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 999999, "crystals": 0, "pilot_xp": 0,
		"parts": {"alloy": 9999, "cell": 999, "core": 999},
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 3}, "tiers": {"rook": 1}},
		"base": {"slots": ["shield_gen", "plating", "repair_bay", "reactor"], "levels": {"shield_gen": 4, "plating": 9, "repair_bay": 10, "reactor": 3}}}
	Progress.write(s)
	BaseTab.sub = 0
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	gp.call("_dbg_base", "pod", "0")
	await process_frame
	var bt: Node = gp.get("_base_tab")
	var card := _bt7_card(bt)
	var rows: Node = card.get_child(0) if card != null and card.get_child_count() > 0 else null
	var t := _pn5b_texts(card) if card != null else ""
	_expect(rows != null and rows.get_child_count() == 4, "base 7 dec: the pod card has four rows (%d)" % (rows.get_child_count() if rows != null else -1))
	_expect(card != null and card.find_child("Change", true, false) is Button and card.find_child("Details", true, false) is Button, "base 7 dec: Change and Details are two small icon buttons in the card's head")
	_expect(t.contains("Shield Generator") and t.contains("Next: Lv.5") and t.contains("1 level to go") and t.contains(String(Base.PERK_SHORT["shield_gen"])), "base 7 dec: a Lv.4 building's Next strip names its Lv.5 perk and '1 level to go' (%s)" % t.replace("\n", " | "))
	_expect(not t.contains("Fortress set") and not t.contains("Pulse +") and not t.contains(Base.line("shield_gen")), "base 7 dec: the set chips, the pulse chip and the line of what it does moved to Details")
	var big: Node = card.find_child("BigLine", true, false) if card != null else null
	var nl: Label = big.find_child("Next", true, false) as Label if big != null else null
	_expect(nl != null and nl.text == Base.gain("shield_gen", 5) and nl.get_theme_font_size("font_size") > (big.get_child(1) as Label).get_theme_font_size("font_size"), "base 7 dec: ONE big line, the next value larger (and green)")
	var lb := 0
	for n in card.find_children("*", "Button", true, false):
		if (n as Button).get_node_or_null("LevelCost") != null:
			lb += 1
	_expect(lb == 1, "base 7 dec: one gold LEVEL UP on the card (%d)" % lb)
	gp.call("_dbg_base", "pod", "1")   # Lv.9: the evolution next, by name
	await process_frame
	t = _pn5b_texts(_bt7_card(bt))
	_expect(t.contains("Next: Lv.10 " + Base.evo_name("plating")) and t.contains("1 level to go"), "base 7 dec: a Lv.9 building's Next strip names its evolution (%s)" % t.replace("\n", " | "))
	gp.call("_dbg_base", "pod", "2")   # Lv.10: the final form, no LEVEL UP
	await process_frame
	card = _bt7_card(bt)
	t = _pn5b_texts(card)
	var lb10 := 0
	for n in card.find_children("*", "Button", true, false):
		if (n as Button).get_node_or_null("LevelCost") != null:
			lb10 += 1
	_expect(t.contains(Base.evo_name("repair_bay")) and t.contains("MAX") and lb10 == 0, "base 7 dec: a Lv.10 building shows its evolution as the final form, no LEVEL UP")
	# 4. Details: no looks row until Luna's later looks exist; the sets and the pulse are there
	bt.call("building_sheet", "shield_gen")
	await process_frame
	var sh: Node = bt.get("_sheet")
	var st := _pn5b_texts(sh) if is_instance_valid(sh) else ""
	_expect(st.contains("Fortress set") and st.contains(Base.pulse_name("shield_gen")) and st.contains(Base.line("shield_gen")), "base 7 dec: Details holds the line, the sets and the pulse")
	_expect(is_instance_valid(sh) and ((sh.find_child("Looks", true, false) != null) == (Base.has_tier_pic("shield_gen", 2) or Base.has_tier_pic("shield_gen", 3))), "base 7 dec: the three looks show in Details only once Luna has painted them")
	if is_instance_valid(sh):
		sh.queue_free()
	await process_frame
	# 5. the tier-up moments: Lv.4 -> 5 opens one, Lv.5 -> 6 does not
	gp.call("_dbg_base", "pod", "0")
	await process_frame
	bt.call("_level_up", "shield_gen")
	await process_frame
	var m := gp.find_child("Moment", false, false)
	_expect(Base.level(Base.read(Progress.read()), "shield_gen") == 5 and m != null, "base 7 dec: reaching Lv.5 plays the tier-up moment")
	if m != null:
		m.free()
	bt.call("_level_up", "shield_gen")
	await process_frame
	_expect(Base.level(Base.read(Progress.read()), "shield_gen") == 6 and gp.find_child("Moment", false, false) == null, "base 7 dec: an ordinary level has no moment (sparks on its pod only)")
	# (review 7 Dec) a Lv.5 reached from inside Details: its moment stands OVER the sheet (it opened under it, unseen,
	# while its full-screen layer took every tap)
	gp.call("_dbg_base", "lv", "0,4")
	await process_frame
	bt.call("building_sheet", "shield_gen")
	await process_frame
	var sh2: Node = bt.get("_sheet")
	bt.call("_level_up", "shield_gen", true)
	await process_frame
	var m2 := gp.find_child("Moment", false, false) as Control
	_expect(m2 != null and is_instance_valid(sh2) and m2.z_index > (sh2 as CanvasItem).z_index, "base 7 dec: a tier-up from inside Details shows its moment above the sheet")
	if m2 != null:
		m2.free()
	if is_instance_valid(sh2):
		sh2.queue_free()
	await process_frame
	gp.queue_free()
	await process_frame
	BaseTab.sub = 0
	Progress.write(keep)
	print("base tab 7 dec: checked")
# ==== END BASE TAB 7 DEC ====

# FIGHT TOP (5 Dec, REVIEW-fight-top.md). A: the fight's announcements take turns (Luna's dev476 review: RUNNER! ran
# over the NEW ENEMY card). B: the enemies' planet as a dark crescent at the top of a Campaign fight's sky.
func _check_fight_top() -> void:
	var B = load("res://battle.gd")
	var bn = B.new()
	var src := FileAccess.get_file_as_string("res://battle.gd")
	bn._preview = false
	bn.time_alive = 20.0   # past the stage's star box
	bn._move_tip = 0.0
	bn._lesson = 0
	bn.enemies = []
	bn._lanes = [{"x": 200.0, "t": 1.0}]
	var ln := [[Vector2(240.0, 128.0), "RUNNER! Catch it in its lane", Color.WHITE]]
	# a banner on a free screen shows at once
	bn._announce("runner", ln, "")
	_expect(bn._ann_hold > 0.0 and bn.floaters.size() == 1 and bn._ann_q.is_empty(), "fight top: a banner on a free screen shows at once")
	# while it shows, a NEW ENEMY card and a SUPPLY DROP wait; the card goes first
	bn.enemies = [{"type": "crate", "pos": Vector2(200.0, 60.0)}]
	bn._announce("supply", [[Vector2(240.0, 200.0), "SUPPLY DROP!", Color.WHITE]])
	bn._ann_intro({"id": "scout", "t": 0.0})
	_expect(bn._intro.is_empty() and bn._ann_q.size() == 2 and String(bn._ann_q[0].kind) == "intro" and String(bn._ann_q[1].kind) == "supply", "fight top: while a banner shows, the NEW ENEMY card waits first in the queue, ahead of an earlier SUPPLY DROP")
	bn._announce("supply", [[Vector2(240.0, 200.0), "SUPPLY DROP!", Color.WHITE]])
	_expect(bn._ann_q.size() == 2, "fight top: one of a kind waits (a second SUPPLY DROP replaces the first)")
	bn._ann_tick(0.6)
	_expect(bn._intro.is_empty() and bn.floaters.size() == 1, "fight top: nothing new while the banner is still up")
	bn._ann_tick(0.6)
	_expect(not bn._intro.is_empty() and String(bn._intro.id) == "scout" and bn.floaters.size() == 1 and bn._ann_q.size() == 1, "fight top: the banner over, the NEW ENEMY card takes the screen alone")
	bn._ann_tick(0.5)
	_expect(bn.floaters.size() == 1 and bn._ann_q.size() == 1, "fight top: nothing shows over the NEW ENEMY card")
	# the card goes (the fight clears it after 4 s); the supply drop then shows
	bn._intro = {}
	bn._ann_tick(0.1)
	_expect(bn._ann_q.is_empty() and bn._ann_now == "supply", "fight top: the card gone, the waiting SUPPLY DROP shows")
	# a waiting warning that no longer matters is dropped; a once-ever lesson dropped is not marked as taught
	bn._ann_hold = 0.0
	bn._ann_now = ""
	bn._intro = {"id": "scout", "t": 0.0}
	bn._lanes = [{"x": 200.0, "t": 1.0}]
	bn.enemies = []
	bn._seen = []
	bn._announce("runner", ln, "smoke_runner_lesson")
	_expect(bn._ann_q.size() == 1, "fight top: a RUNNER! warning waits behind the card")
	bn._lanes = []   # its runner came and went
	bn._ann_tick(0.1)
	_expect(bn._ann_q.is_empty() and not bn._seen.has("smoke_runner_lesson"), "fight top: a RUNNER! whose runner is gone is dropped, and its lesson comes again next time")
	bn.enemies = [{"type": "crate", "pos": Vector2(200.0, 60.0)}]
	bn._announce("supply", [[Vector2(240.0, 200.0), "SUPPLY DROP!", Color.WHITE]])
	_expect(bn._ann_q.size() == 1, "fight top: a SUPPLY DROP whose crate is still up waits behind the card")
	bn.time_alive += B.ANN_WAIT + 0.5
	bn._ann_tick(0.1)
	_expect(bn._ann_q.is_empty(), "fight top: nothing waits longer than ANN_WAIT")
	# STAGE CLEAR: at once, over everything, once
	bn._intro = {"id": "scout", "t": 0.0}
	bn._ann_intro({"id": "dart", "t": 0.0})
	bn.floaters = []
	bn._announce("clear", [[Vector2(240.0, 280.0), "STAGE CLEAR", Color.WHITE]])
	bn._announce("clear", [[Vector2(240.0, 280.0), "STAGE CLEAR", Color.WHITE]])
	_expect(bn._intro.is_empty() and bn._ann_q.is_empty() and bn.floaters.size() == 1, "fight top: STAGE CLEAR clears the queue and the card and shows once")
	# a boss entrance holds the queue
	bn._ann_reset()
	bn.enemies = [{"type": "queen", "enter": true, "t": 0.5, "pos": Vector2(240.0, -100.0)}]
	bn._ann_intro({"id": "queen", "t": 0.0})
	_expect(bn._intro.is_empty() and bn._ann_q.size() == 1, "fight top: a boss's NEW ENEMY card waits for her entrance")
	bn.enemies[0].erase("enter")
	bn._ann_tick(0.1)
	_expect(not bn._intro.is_empty(), "fight top: her card shows once she is in")
	# a mini-boss's name stripe holds her card back too; she is on the field before she is met (review)
	bn._ann_reset()
	bn.enemies = [{"type": "mother", "intro": true, "t": 0.2, "pos": Vector2(240.0, 60.0)}]
	bn._ann_intro({"id": "mother", "t": 0.0})
	_expect(bn._intro.is_empty() and bn._ann_q.size() == 1, "fight top: a mini-boss's NEW ENEMY card waits for her name stripe")
	bn.enemies[0].t = B.BOSS_INTRO_T + 0.1
	bn._ann_tick(0.1)
	_expect(not bn._intro.is_empty(), "fight top: the stripe gone, her card shows")
	var sp := src.find("func _spawn(id: String")
	_expect(sp > 0 and src.find("enemies.append(e)\n\t_meet(id)", sp) > sp and src.find("enemies.append(e)\n\t_meet(id)", sp) < src.find("\nfunc ", sp + 10), "fight top: a bug is on the field before it is met (its entrance or stripe can hold its card)")
	# the twists' lines wait for the stage's star box, then hold the screen for TWIST_LIFE
	bn._ann_reset()
	bn.enemies = []
	bn.time_alive = 1.0
	bn._announce("twists", [])
	_expect(bn._ann_q.size() == 1 and bn._ann_now == "", "fight top: the twists wait while the stage's star box is up")
	bn.time_alive = 4.7
	bn._ann_tick(0.1)
	_expect(bn._ann_now == "twists" and is_equal_approx(bn._ann_hold, B.TWIST_LIFE), "fight top: the star box gone, the twists show")
	bn._ann_intro({"id": "mite", "t": 0.0})
	_expect(bn._intro.is_empty() and bn._ann_q.size() == 1, "fight top: a NEW ENEMY card does not show over the twists' lines")
	_expect(src.contains("_ann_now == \"twists\" and _ann_hold > 0.0") and not src.contains("time_alive > 3.5 and time_alive < 11.0"), "fight top: the twists' lines are drawn only in their turn")
	# every screen-wide banner goes through the queue (no direct big floater left for them)
	for t in ["\"RUNNER! Catch it in its lane\", Color(1.0, 0.85, 0.4), true)", "\"SUPPLY DROP!\", Color(0.4, 0.95, 0.7), true)", "\"STAGE CLEAR\", Color(0.75, 0.97, 1.0), true)", "Leave the circle\" % String(hz.name), Color(hz.col).lerp(Color.WHITE, 0.3), true)", "\"WAVE %d\" % (wave_index + 1), Color(0.75, 0.97, 1.0), true)"]:
		_expect(not src.contains(String(t)), "fight top: a banner still bypasses the queue: " + String(t))
	_expect(not src.contains("\n\t_intro = {\"id\""), "fight top: every NEW ENEMY card goes through the queue")
	bn.free()
	# B: the crescent. One picture a planet, the size the cutter makes; only in a Campaign fight; drawn under everything
	for p in ["hive", "scrap", "magma", "crystal", "plasma", "sentinel"]:
		var tx: Texture2D = Backdrop.crown(String(p))
		_expect(tx != null and tx.get_width() == 480 and tx.get_height() == int(Backdrop.CROWN_H), "fight top: the crescent picture for " + String(p))
	var b2 = B.new()
	b2._preview = false
	b2.stage = 25
	_expect(b2._crown_tex() == Backdrop.crown("magma"), "fight top: a Campaign fight on the third planet shows the Magma crescent")
	b2.stage = 1
	_expect(b2._crown_tex() == Backdrop.crown("hive_a"), "fight top: stage 1 shows the Hive crescent")
	b2.horde = true
	_expect(b2._crown_tex() == null, "fight top: no crescent in Horde")
	b2.horde = false
	b2.boss_rush = true
	_expect(b2._crown_tex() == null, "fight top: no crescent in Boss Rush")
	b2.free()
	var dr := src.find("func _draw() -> void:")
	var cr := src.find("Backdrop.draw_crown(self", dr)
	_expect(dr > 0 and cr > src.find("Backdrop.draw_world(self", dr) and cr < src.find("Backdrop.draw_base_shade(self", dr) and cr < src.find("for e in enemies", dr), "fight top: the crescent is drawn right after the sky, under the base, bugs and shots")
	_expect(B.CROWN_RIM <= B.HUD_H + 34.0 and B.CROWN_RIM < 110.0 and src.contains("soldier_pos.y = clampf(soldier_pos.y + d.y, 110.0,"), "fight top: the crescent stays in the top sliver, above the highest the hero can fly")
	var cut := FileAccess.get_file_as_string("res://tools/cut_planet_crowns.gd")
	_expect(cut.contains("const CROWN_R := %.1f" % Backdrop.CROWN_R) and cut.contains("const CROWN_H := %d" % int(Backdrop.CROWN_H)), "fight top: the cutter and Backdrop agree on the crescent's size")
	print("fight top: checked (%d failures in all so far)" % fails)
# EXPEDITION RECOMMENDED LEVEL (Rudy 2026-12-05): nothing scales to the player; from expedition 2 each shows the pilot
# level it is meant for, gold when his level meets it, soft red below, never a block (REVIEW-expedition-reclevel.md)
func _check_rec_level() -> void:
	_expect(Runs.rec_level(1) == 0 and Runs.rec_tag({}, 1) == null, "Expedition 1 is the intro: no recommended level")
	var prev := 0
	for n in range(2, Runs.REC_LV.size() + 4):
		var lv := Runs.rec_level(n)
		_expect(lv > prev and lv % 5 == 0, "expedition %d recommends Lv %d: above the one before (%d), a round number" % [n, lv, prev])
		prev = lv
	_expect(Runs.rec_level(Runs.REC_LV.size() + 2) == int(Runs.REC_LV[-1]) + 2 * Runs.REC_LV_STEP, "past the table it climbs REC_LV_STEP an expedition")
	_expect(Runs.REC_LV.size() == Runs.OPEN_AT.size(), "one recommended level for each expedition's campaign stage (OPEN_AT)")
	var lv2 := Runs.rec_level(2)
	var low := {"pilot_xp": Turrets.xp_for_level(lv2 - 1), "stage_unlocked": 40}
	var at := {"pilot_xp": Turrets.xp_for_level(lv2), "stage_unlocked": 40}
	_expect(Runs.player_level(at) == lv2 and not Runs.rec_met(low, 2) and Runs.rec_met(at, 2), "the player level is the pilot level Home shows; met at Lv %d, not at Lv %d" % [lv2, lv2 - 1])
	var t_low := Runs.rec_tag(low, 2)
	var t_at := Runs.rec_tag(at, 2)
	var l_low := t_low.get_node("Lv") as Label
	var l_at := t_at.get_node("Lv") as Label
	_expect(l_low.text == "Lv %d" % lv2 and (t_low.get_child(0) as Label).text == "Recommended", "the tag reads 'Recommended Lv %d'" % lv2)
	_expect(l_at.get_theme_color("font_color") == UIKit.GOLD and l_low.get_theme_color("font_color") == UIKit.RED, "gold when his level meets it, soft red below")
	var short := Runs.rec_tag(at, 3, 14, true)
	_expect(short.get_child_count() == 1 and (short.get_node("Lv") as Label).text == "Lv %d" % Runs.rec_level(3), "a ladder row shows the level alone")
	var quiet := Runs.rec_tag(low, 3, 14, true)
	_expect((quiet.get_node("Lv") as Label).get_theme_color("font_color") == UIKit.SOFT, "a locked row ahead stays quiet (soft, not red) below its level")
	for t in [t_low, t_at, short, quiet]:
		(t as Node).free()
	# the planet picker (was the ladder, 7 Dec): the open expedition wears it from expedition 2 (START still there below
	# his level), a locked one ahead shows it, a beaten one does not
	var rm = load("res://run_map.gd").new()
	var rd := low.duplicate()
	rd["exped"] = {"done": 1}
	rm.d = rd
	var card := VBoxContainer.new()
	rm._pk_fill(card, 2)
	_expect(card.find_child("RecPill", true, false) != null and card.find_child("RecLv", true, false) != null, "the open expedition's card shows its recommended level")
	var has_start := false
	for b in card.find_children("*", "Button", true, false):
		has_start = has_start or (b as Button).text == "START"
	_expect(has_start, "below the recommended level START is still there (no block)")
	card.free()
	var rd0 := low.duplicate()
	rd0["exped"] = {"done": 0}
	rm.d = rd0
	var c1 := VBoxContainer.new()
	rm._pk_fill(c1, 1)
	_expect(c1.find_child("RecPill", true, false) == null, "Expedition 1's card shows no recommendation")
	c1.free()
	rm.d = rd
	var row := VBoxContainer.new()
	rm._pk_fill(row, 4)
	_expect(row.find_child("RecLv", true, false) != null, "a locked expedition ahead shows the level to aim for")
	row.free()
	var brow := VBoxContainer.new()
	rm._pk_fill(brow, 1)
	_expect(brow.find_child("RecLv", true, false) == null, "a beaten one does not")
	brow.free()
	rm.free()
	_expect(FileAccess.get_file_as_string("res://run_map.gd").contains("rec_tag"), "the Expedition planet picker shows the recommended level (the Modes tile keeps one short line since 7 Dec)")
	print("expedition recommended level: checked")

# ---- HOMELOOK (Rudy's phone notes 7 Dec, Home items 1, 2, 9, 15, 16; SETTLED-2026-12-07.md; REVIEW-homelook.md) ----
# The planet at the top of Home (a quarter disc cut from Luna's Expedition bodies, dimmed), the code rocks gone, the
# Home pod still, the Recruit beacon glowing while beacons wait, What's New as a timeline of builds.
func _check_homelook() -> void:
	# 1. the Home planet: one picture a Campaign planet, its numbers equal to the cutter's, dimmer than the bugs
	var cut: GDScript = load("res://tools/cut_planet_crowns.gd")
	var cm: Dictionary = cut.get_script_constant_map()
	_expect(is_equal_approx(float(cm.HOME_R), Backdrop.HOME_R) and is_equal_approx(float(cm.HOME_SHOW), Backdrop.HOME_SHOW) and is_equal_approx(float(cm.HOME_HAZE), Backdrop.HOME_HAZE), "homelook: Backdrop's Home planet numbers match the cutter's")
	_expect(float(cm.HOME_LUMA_MAX) < Color((load("res://afk_wallpaper.gd") as GDScript).get_script_constant_map().FAR_SHADE).get_luminance(), "homelook: the Home planet is capped darker than the Home fight's shade")
	for p in (cm.BODY_FOR as Dictionary):
		var tex: Texture2D = Backdrop.crown_home(String(p))
		_expect(tex != null, "homelook: skies/crown_home_%s.webp is there" % p)
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://skies/crown_home_%s.webp" % p))
		if im == null or im.is_empty():
			continue
		var want := Vector2((Backdrop.HOME_R + Backdrop.HOME_HAZE) * 2.0, Backdrop.HOME_SHOW * Backdrop.HOME_R + Backdrop.HOME_HAZE) * float(cm.HOME_PX)
		_expect(absf(im.get_width() - want.x) <= 1.0 and absf(im.get_height() - want.y) <= 1.0, "homelook: crown_home_%s is %d x %d (want %d x %d)" % [p, im.get_width(), im.get_height(), int(want.x), int(want.y)])
		var top := 0.0
		for y in range(0, im.get_height(), 7):
			for x in range(0, im.get_width(), 7):
				var c := im.get_pixel(x, y)
				if c.a > 0.98:
					top = maxf(top, c.r * 0.3 + c.g * 0.59 + c.b * 0.11)
		_expect(top <= float(cm.HOME_LUMA_MAX) + 0.06, "homelook: crown_home_%s stays dim (brightest %.2f)" % [p, top])
	for st in [1, 15, 26, 35, 45, 55]:
		var key := String(StageData.sector(st).get("bg", ""))
		_expect(Backdrop.crown_home(key) != null, "homelook: stage %d has a Home planet (%s)" % [st, Backdrop.planet_of(key)])
	var wall_src := FileAccess.get_file_as_string("res://afk_wallpaper.gd")
	_expect(wall_src.contains("draw_home_planet()") and wall_src.contains("Backdrop.crown_home(_world)") and wall_src.contains("Backdrop.crown_home(_world_prev)"), "homelook: the wallpaper draws the stage's planet and cross-fades it")
	# 2. the code-drawn rocks are gone (Luna's floaters stay)
	var wall: Object = (load("res://afk_wallpaper.gd") as GDScript).new()   # (loaded, not named: it needs the Motion autoload)
	_expect(wall.get("_rocks") == null and not wall_src.contains("_draw_rocks") and not wall_src.contains("_rock_timer"), "homelook: no code-drawn rocks on Home")
	wall.free()
	# 9. the Home pod stands still, the Patrol drone keeps its float
	_expect(FileAccess.get_file_as_string("res://hub.gd").contains("prop.still = kind == \"chest\""), "homelook: the Home pod is made still, the drone is not")
	var pod := HomeProp.new()
	pod.kind = "chest"
	pod.still = true
	pod.size = Vector2(42, 42)
	root.add_child(pod)
	pod.t = 0.0
	var r0: Rect2 = pod._pod_rect()
	pod.t = 0.87
	var r1: Rect2 = pod._pod_rect()
	_expect(r0.is_equal_approx(r1), "homelook: a still pod does not bob (%s vs %s)" % [r0, r1])
	pod.free()
	# 16. the Recruit beacon glows while any beacon is held (any kind, any count), the luck hum stays on top
	var bp := BeaconProp.new()
	bp.size = Vector2(84, 108)
	root.add_child(bp)
	bp.set_state({})
	_expect(bp.ready_glow() == 0.0, "homelook: no beacon held, no ready glow")
	bp.set_state({"materials": {"beacon_l": 1}})
	_expect(bp.ready_glow() == 1.0 and bp.held == 1, "homelook: one Legendary beacon held lights the glow")
	bp.set_state({"materials": {"beacon": 10}})
	_expect(bp.ready_glow() == 1.0 and bp.hum() >= 0.0, "homelook: ten beacons, the same glow (the hum adds on its own)")
	bp.free()
	# 15. What's New: a timeline of builds
	var now := WhatsNew.build_number(BuildInfo.BUILD)
	var last := 1 << 30
	var sorted_ok := true
	var lines_ok := true
	var kinds_ok := true
	var words_ok := true
	for e in WhatsNewHistory.ENTRIES:
		if int(e.n) >= last:
			sorted_ok = false
		last = int(e.n)
		if (e.lines as Array).size() > 4 or (e.lines as Array).is_empty():
			lines_ok = false
		for ln in e.lines:
			if not WhatsNew.KINDS.has(String(ln[0])):
				kinds_ok = false
			var s := String(ln[1]) + " " + String(ln[2])
			if s.contains("REVIEW-") or s.contains(".gd") or s.contains("long check"):
				words_ok = false
	_expect(WhatsNewHistory.ENTRIES.size() > 0, "homelook: the What's New history has builds")
	_expect(sorted_ok, "homelook: the history is sorted newest first, no build twice")
	_expect(lines_ok, "homelook: every build has 1 to 4 lines")
	_expect(kinds_ok, "homelook: every line's kind is one of WhatsNew.KINDS")
	_expect(words_ok, "homelook: no developer words (REVIEW-, .gd, long check) in the history")
	_expect(WhatsNewHistory.ENTRIES.is_empty() or int(WhatsNewHistory.ENTRIES[0].n) <= now, "homelook: nothing in the history is newer than this build")
	_expect(WhatsNew.NOTES.size() <= 8, "homelook: this build's notes keep the eight-line rule")
	var readme := FileAccess.get_file_as_string("res://README-RUDY.md")
	if readme != "":
		var re := RegEx.create_from_string("(?m)^## dev(\\d+):")
		var blocks := 0
		for m in re.search_all(readme):
			if int(m.get_string(1)) >= WhatsNewHistory.FROM:
				blocks += 1
		_expect(blocks == WhatsNewHistory.ENTRIES.size(), "homelook: the history has every README block from dev%d (%d of %d: run tools/make_whats_new.gd)" % [WhatsNewHistory.FROM, WhatsNewHistory.ENTRIES.size(), blocks])
	_expect(WhatsNew.kind_of("Two leaks closed") == "fix" and WhatsNew.kind_of("Modes re-tuned") == "balance" and WhatsNew.kind_of("Six new heroes") == "hero" and WhatsNew.kind_of("Leaving a fight on purpose") == "world", "homelook: kinds guessed from words (at a word's start)")
	var keep := Progress.read()
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	WhatsNew.show(host)
	var top_card := host.find_child("ThisBuild", true, false)
	_expect(top_card != null and top_card.find_child("NewChip", true, false) != null, "homelook: this build's card is on top with a NEW chip")
	_expect(top_card != null and _homelook_lines(top_card) == WhatsNew.NOTES.size(), "homelook: this build's card shows every note")
	var list := host.find_child("Earlier", true, false)
	var old := WhatsNew.earlier()
	if WhatsNew.history_on() and not old.is_empty():
		_expect(list != null and list.get_child_count() == old.size(), "homelook: one Earlier row a build (%d)" % old.size())
		if list != null and list.get_child_count() > 0:
			var row: Node = list.get_child(0)
			_expect(row.find_child("Body", true, false) == null, "homelook: an earlier build's lines are built only when opened")
			(row.find_child("Head", true, false) as Button).pressed.emit()
			var body := row.find_child("Body", true, false)
			_expect(body != null and _homelook_lines(body) == (old[0].lines as Array).size(), "homelook: a tap opens the build's lines")
			(row.find_child("Head", true, false) as Button).pressed.emit()
			_expect(body != null and not (body as Control).visible, "homelook: a second tap folds it")
	else:
		_expect(list == null, "homelook: a store build shows this build's notes only")
	host.queue_free()
	Progress.write(keep)
	print("homelook: checked")

# the What's New lines under n (each line wears its kind as a meta; sibling names are made unique by Godot)
func _homelook_lines(n: Node) -> int:
	var k := 0
	for c in n.find_children("*", "HBoxContainer", true, false):
		if c.has_meta("kind"):
			k += 1
	return k
# ---- end HOMELOOK ----

# ==== ELEMENTS 7 DEC (Rudy's phone notes 4-5, SETTLED-2026-12-07.md, REVIEW-elements.md "7 Dec"): an element is a bonus
# or standard, never "weak here"; Home's pill opens one simple screen; the full table is the Field Guide in Home's menu ====
func _el7_texts(n: Node, out: Array) -> void:
	if n is Label:
		out.append((n as Label).text)
	elif n is Button:
		out.append((n as Button).text)
	for c in n.get_children():
		_el7_texts(c, out)

func _check_elements_7dec() -> void:
	# the rule: nothing is resisted, anywhere
	_expect(is_equal_approx(Heroes.RESIST_MULT, 1.0), "elements 7dec: RESIST_MULT is 1.0")
	var low := 0
	for p in Heroes.FAMILIES.size():
		for el in Heroes.ELEMENTS:
			if Heroes.element_mult(String(el), p * 10 + 3) < 1.0:
				low += 1
	_expect(low == 0, "elements 7dec: no element deals less than x1.0 on any planet (%d did)" % low)
	_expect(String(ElementsChart.verdict(0.9)[0]) == "NO BONUS" and String(ElementsChart.verdict(1.2)[0]) == "STRONG HERE", "elements 7dec: the verdict is STRONG HERE or NO BONUS, never WEAK HERE")
	# no red, no "weak" anywhere it used to show
	var csrc := FileAccess.get_file_as_string("res://elements_chart.gd")
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	_expect(not csrc.contains("\"WEAK HERE\"") and not csrc.contains("Weak vs") and not csrc.contains("Less damage") and not csrc.contains("More damage") and not csrc.contains("const RED"), "elements 7dec: the element sheets carry no WEAK HERE, Weak vs, More / Less damage or red")
	_expect(not gsrc.contains("\"Weak here\"") and not gsrc.contains("ElementsChart.RED"), "elements 7dec: the Weapon page shows Strong here only")
	_expect(not bsrc.substr(bsrc.find("func _dmg_col("), 200).contains("mult < 0.99"), "elements 7dec: no grey 'resisted' damage numbers")
	_expect(not hsrc.contains("ElementsChart.RED"), "elements 7dec: Home's element pill has no red edge")
	_expect(not String(Hints.TOURS["elements"][0].text).contains("less"), "elements 7dec: the elements guide no longer says 'less from another'")
	_expect(not Heroes.family_text(15).contains("Resists"), "elements 7dec: Home's info line drops 'Resists' (%s)" % Heroes.family_text(15))
	# Home's pill: ONE simple screen (no tabs, one green box, the hero on duty, a way into the Field Guide)
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	ElementsChart.show(host, 15)
	var sh := host.get_node_or_null("ElementsSheet")
	var txt: Array = []
	if sh != null:
		_el7_texts(sh, txt)
	var joined := " | ".join(txt)
	_expect(sh != null and sh.find_child("StrongBox", true, false) != null and sh.find_child("OnDuty", true, false) != null and sh.find_child("FieldGuideButton", true, false) != null, "elements 7dec: the simple sheet has the Strong here box, the hero on duty and the Field Guide button")
	_expect(sh != null and sh.find_children("*", "TabStrip", true, false).is_empty() and sh.find_child("ElementList", true, false) == null, "elements 7dec: the simple sheet has no tabs and no element list")
	_expect(not joined.to_lower().contains("weak") and not joined.contains("damage") and not joined.contains("All planets"), "elements 7dec: the simple sheet says nothing of weak, damage or all planets (%s)" % joined)
	_expect(joined.contains(String(StageData.AREAS[1].name)), "elements 7dec: the simple sheet names the planet")
	if sh != null:
		sh.free()
	# the Field Guide: six planet rows (each with its green element), and the six elements on the second tab
	FieldGuide.show(host)   # (on a save whose elements guide is still due it opens on the Elements tab: the planets are filled apart below)
	var fg := host.get_node_or_null("FieldGuide")
	_expect(fg != null and not fg.find_children("*", "TabStrip", true, false).is_empty(), "elements 7dec: the Field Guide opens with its two tabs")
	var pv := VBoxContainer.new()
	host.add_child(pv)
	FieldGuide._fill_planets(pv, Progress.read())
	var pl: Node = pv.find_child("PlanetList", true, false)
	var rows_ok := pl != null and pl.get_child_count() == Heroes.FAMILIES.size()
	if rows_ok:
		for r in pl.get_children():
			if r.find_child("Strong", true, false) == null or r.find_child("Faces", true, false) == null:
				rows_ok = false
	_expect(rows_ok, "elements 7dec: the Field Guide lists every planet with its strong element and its enemies")
	var pics := 0
	for p in Heroes.FAMILIES.size():
		if FieldGuide.planet_tex(p, Rect2(250, 110, 300, 300)) != null and FieldGuide.enemy_ids(p).size() >= 2:
			pics += 1
	_expect(pics == Heroes.FAMILIES.size(), "elements 7dec: every planet has its painting and its enemies' faces (%d of %d)" % [pics, Heroes.FAMILIES.size()])
	var ftxt: Array = []
	_el7_texts(pv, ftxt)
	if fg != null:
		_el7_texts(fg, ftxt)
	_expect(not " | ".join(ftxt).to_lower().contains("weak"), "elements 7dec: the Field Guide never says weak")
	if fg != null:
		fg.free()
	FieldGuide.show(host, FieldGuide.TAB_ELEMENTS)
	var fg2 := host.get_node_or_null("FieldGuide")
	var el_list: Node = fg2.find_child("ElementList", true, false) if fg2 != null else null
	_expect(el_list != null and el_list.get_child_count() == Heroes.ELEMENTS.size(), "elements 7dec: the Field Guide's Elements tab lists the six")
	host.queue_free()
	# it is in Home's menu, beside What's New and Settings; the hero page's All elements opens it
	_expect(hsrc.contains("[\"Field Guide\", func(): FieldGuide.show(self)]"), "elements 7dec: Home's menu has the Field Guide")
	_expect(csrc.contains("FieldGuide.show(host, FieldGuide.TAB_ELEMENTS))"), "elements 7dec: All elements opens the Field Guide")
	print("elements 7dec: checked (%d failures in all so far)" % fails)
# ==== END ELEMENTS 7 DEC ====

# ==== HOMEINFO (7 Dec phone notes 6, 7, 10-14, SETTLED-2026-12-07.md, REVIEW-homeinfo.md) ====
# 6 the Next line names a building / slot with its picture and "beat this stage"; 7 the enemy list is "Enemies" with no
# "Good against" and no element line; 10 the Patrol chips wrap; 11 "Claim again" and no crumb COLLECT after a fill;
# 12 the Fuel sheet: bar, one line, "Full in"; 13 the crystal top-up there and in Store > Supplies; 14 coins go to
# Supplies > Coin packs, the Crystals tab shows (packs "Coming soon" while nothing is sold).
func _check_homeinfo() -> void:
	var dev0: bool = DevTools.on
	DevTools.on = false
	var now := Time.get_unix_time_from_system()
	# 6. buildings and slots
	var rs := {"stage_unlocked": 20, "pilot_xp": Turrets.xp_for_level(60), "heroes": {"owned": ["rook", "sparks"]}}
	var radar: Dictionary = {}
	var later: Dictionary = {}
	for m in Unlocks.milestones(rs):
		if String(m.id) == "bld_radar":
			radar = m
		elif String(m.id) == "bld_refinery":
			later = m
	_expect(String(radar.get("lead", "")) == "New building:" and String(radar.get("name", "")) == "Radar" and String(radar.get("when", "")) == "after stage 20" and radar.get("pic", null) == Base.pic("radar") and bool(radar.get("art", false)),
		"homeinfo: on stage 20 the Radar reads New building: Radar, with its picture; the Base tab and Modes keep after stage 20 (%s)" % str(radar))
	# (review: "beat this stage" only where the stage is shown: Home on that very stage; a replay keeps after stage 20)
	var keep6 := Progress.read()
	for sel in [20, 19]:
		Progress.write({"stage_unlocked": 20, "selected_stage": sel, "coins": 0, "crystals": 0, "energy": 30, "energy_t": int(now), "hints_on": false, "boss_gift": 2,
			"last_seen": int(now), "seen_build": BuildInfo.BUILD, "pilot_xp": Turrets.xp_for_level(60), "heroes": {"owned": ["rook", "sparks"]}})
		var h6: Control = (load("res://hub.tscn") as PackedScene).instantiate()
		root.add_child(h6)
		for i in 3:
			await process_frame
		var ns: Node = h6.get("_next_slot")
		var nt := _texts_of(ns) if ns != null else ""
		var want6 := "beat this stage" if sel == 20 else "after stage 20"
		_expect(nt.contains("New building:") and nt.contains(want6), "homeinfo: Home on stage %d says %s (%s)" % [sel, want6, nt])
		h6.queue_free()
		await process_frame
	Progress.write(keep6)
	_expect(String(later.get("when", "")) == "after stage %d" % int(Base.BUILDINGS.refinery.from), "homeinfo: a building further on still says after stage N (%s)" % str(later.get("when", "")))
	var slot: Dictionary = {}
	for m in Unlocks.milestones({"stage_unlocked": 3, "heroes": {"owned": ["rook"]}}):
		if String(m.id) == "slot_1":
			slot = m
	_expect(String(slot.get("lead", "")) == "New base slot:" and String(slot.get("when", "")) == "after stage %d" % int(Base.SLOT_OPENS_AFTER[1]), "homeinfo: a base slot says what it is (%s)" % str(slot))
	var nl := UIKit.next_line(radar)
	_expect(nl != null and _texts_of(nl).contains("New building:") and not _texts_of(nl).contains("Next"), "homeinfo: the Home line leads with New building, not Next (%s)" % (_texts_of(nl) if nl != null else "none"))
	if nl != null:
		nl.free()
	# 11. a fill never lights COLLECT for a crumb: the store's whole amounts stay as they were
	var fs := {"stage_unlocked": 40, "coins": 0, "energy": 30, "energy_t": now,
		"patrol": {"stage": 39, "since": now, "stored_s": 0.0, "store": {"coins": 0.95, "alloy": 0.95, "cell": 0.95, "barrel": 0.95, "rotor": 0.95}, "day": Patrol.today(), "day_s": 0.0, "day_w": 0.0}}
	_expect(Patrol.ready(Patrol.read(fs)).is_empty(), "homeinfo: nothing whole stored before the fill")
	var fg := Patrol.fill(fs)
	_expect(not fg.is_empty() and Patrol.ready(Patrol.read(fs)).is_empty(), "homeinfo: after a fill COLLECT stays grey (stored %s)" % str(Patrol.read(fs).store))
	# 12. Fuel words
	_expect(Energy.full_text({"energy": Energy.MAX}) == "Full" and Energy.full_text({"energy": Energy.MAX + 20}) == "Full", "homeinfo: a full bar (or more) says Full")
	_expect(Energy.full_text({"energy": 37, "energy_t": now}) == "Full in 2h 18m", "homeinfo: 37 of 60 is full in 2h 18m (%s)" % Energy.full_text({"energy": 37, "energy_t": now}))
	var rich := {}
	Energy.refill_offer(rich, {"crystals": 100}, Callable())
	var poor := {}
	Energy.refill_offer(poor, {"crystals": 10}, Callable())
	_expect(rich.has("main") and not rich.has("chips") and not poor.has("main") and poor.has("chips") and Color((poor.chips as Array)[1][2]) == UIKit.RED, "homeinfo: the top-up is the gold button, or its price red when he cannot pay")
	# the Home sheets: Fuel, Patrol with a full store of every kind, Enemies
	var keep := Progress.read()
	var full_store := {}
	for k in Patrol.per_wave(49):
		full_store[k] = 12345.0
	var sv := {"stage_unlocked": 50, "selected_stage": 49, "coins": 0, "crystals": 100, "energy": 37, "energy_t": now, "hints_on": false,
		"last_seen": now, "seen_build": BuildInfo.BUILD, "patrol": {"stage": 49, "since": now, "stored_s": 6.0 * 3600.0, "store": full_store, "day": Patrol.today()}}
	Progress.write(sv)
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for i in 3:
		await process_frame
	var eb: Button = hub._find_button(hub, "EnergyButton")
	if eb != null:
		eb.pressed.emit()
	await process_frame
	var fl: Node = hub.get("_popup_layer")
	var ft := _texts_of(fl) if fl != null else ""
	_expect(fl != null and ft.contains("+1 every 6 minutes, up to 60.") and ft.contains("Full in") and not ft.contains("Elite") and not ft.contains("A stage"), "homeinfo: the Fuel sheet is the bar, one line and Full in (%s)" % ft)
	var topup: Button = null
	if fl != null:
		for b in fl.find_children("*", "Button", true, false):
			if (b as Button).text.begins_with("+%d" % Energy.REFILL):
				topup = b
	_expect(topup != null, "homeinfo: the Fuel sheet's gold button is the crystal top-up")
	if topup != null:
		topup.pressed.emit()
		await process_frame
		var after := Progress.read()
		_expect(int(after.energy) == 37 + Energy.REFILL and int(after.crystals) == 100 - Energy.REFILL_PRICE, "homeinfo: the top-up pays +%d Fuel for %d crystals" % [Energy.REFILL, Energy.REFILL_PRICE])
	await create_timer(0.5).timeout
	# (the Patrol sheet is a page since 2026-12-07: patrol_page.tscn, ten fixed loot slots instead of the wrapping chips)
	var ppg: Control = (load("res://patrol_page.tscn") as PackedScene).instantiate()
	root.add_child(ppg)
	await process_frame
	await process_frame
	var pb: Control = ppg.find_child("Body", true, false) as Control
	var have := ppg.find_child("Loot", true, false)
	var filled := 0
	if have != null:
		for sl in have.get_children():
			if not sl.has_meta("empty"):
				filled += 1
	_expect(have is GridContainer and have.get_child_count() == 10 and filled >= 9, "homeinfo: a full Patrol store of every kind fills the ten loot slots (%d filled)" % filled)
	_expect(pb != null and pb.get_combined_minimum_size().x <= 448.0, "homeinfo: a full store of every kind keeps the Patrol page inside a 480 screen (needs %.0f)" % (pb.get_combined_minimum_size().x if pb != null else -1.0))
	ppg.queue_free()
	await process_frame
	var hsrc := FileAccess.get_file_as_string("res://hub.gd")
	_expect(not hsrc.contains("\"Fill now"), "homeinfo: no Fill now left on Home")
	_expect(hsrc.contains("set_meta(\"supply_kind\", \"Coins\")"), "homeinfo: the coin counter opens Supplies at the coin packs")
	hub.call("_intel_sheet")
	await process_frame
	var isheet := hub.find_child("IntelSheet", true, false)
	var it := _texts_of(isheet) if isheet != null else ""
	_expect(it.contains("Enemies") and not it.contains("Good against") and not it.contains("Bring") and not it.contains("This stage"), "homeinfo: the enemy list is Enemies, no Good against, no element line (%s)" % it.left(120))
	hub.queue_free()
	await process_frame
	# 13 + 14. the Store: Coin packs, Fuel, the Crystals tab
	Progress.write({"stage_unlocked": 27, "selected_stage": 26, "coins": 0, "crystals": 100, "energy": 10, "energy_t": now, "hints_on": false})
	root.set_meta("store_tab", 2)
	root.set_meta("supply_kind", "Coins")
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	for i in 4:
		await process_frame
	var fuel_card := st.find_child("FuelRefill", true, false)
	_expect(int(st.get("tab")) == 1 and st.find_child("HeadCoins", true, false) != null and fuel_card != null, "homeinfo: coins open Store > Supplies, which sells Fuel too")
	await st.call("_buy_fuel")
	_expect(int(Progress.read().energy) == 10 + Energy.REFILL and int(Progress.read().crystals) == 100 - Energy.REFILL_PRICE, "homeinfo: the Store's Fuel card is the same top-up")
	st.queue_free()
	await process_frame
	root.set_meta("store_tab", 4)
	var st2: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st2)
	for i in 4:
		await process_frame
	var cp: Node = (st2.get("_tab_pages") as Array)[3]
	var ct := _texts_of(cp)
	_expect(int(st2.get("tab")) == 3 and (BuildInfo.REAL_PURCHASES or (ct.contains("Coming soon") and not ct.contains("$"))), "homeinfo: tapping crystals lands on the Crystals tab, its packs Coming soon while nothing is sold (%s)" % ct.left(100))
	st2.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = dev0
	print("homeinfo: checked")
# ==== END HOMEINFO ====

# ==== CAMPAIGN 7 DEC (Rudy's phone notes 7 Dec, Modes 6-10; SETTLED-2026-12-07.md Modes 7; REVIEW-campaign.md) ====
# Home's Map chip with its gold dot, the story opens by itself only when fresh (once), the replay button, no hero on the
# map, bosses centred, planet boxes without "weak to" (picture, tag, bigger faces, a sheet on tap), the bounty row
# above "Set as my stage on Home", the goal line and the one-step guide to the chip.
func _check_campaign_7dec() -> void:
	var was_dev := DevTools.on
	DevTools.on = false
	var keep := Progress.read()
	# 1. the story: only a fresh note opens by itself, once; older unread notes are marked read on the visit
	var s := {"stage_unlocked": 21, "campaign": {"read": []}}
	_expect(Campaign.fresh_note(s) == [2, 0], "campaign 7dec: never visited, the newest note is fresh (%s)" % str(Campaign.fresh_note(s)))
	var f1 := Campaign.visit(s)
	_expect(f1 == [2, 0] and Campaign.seen_upto(s) == 21 and Campaign.note_read(s, 1, 2) and Campaign.note_read(s, 0, 0) and not Campaign.note_read(s, 2, 0), "campaign 7dec: a visit opens the newest note once, the older ones are read, the visit is kept")
	_expect(Campaign.visit(s).is_empty() and not Campaign.note_read(s, 2, 0), "campaign 7dec: the next visit opens nothing; the unread note waits on the trail")
	Campaign.mark_read(s, 2, 0)
	_expect(Campaign.seen_upto(s) == 21, "campaign 7dec: reading a note keeps the visit mark")
	s["stage_unlocked"] = 26
	_expect(Campaign.visit(s) == [2, 1] and Campaign.seen_upto(s) == 26, "campaign 7dec: a note that opened since the last visit opens by itself")
	_expect(Campaign.latest_note(s) == [2, 1], "campaign 7dec: the replay button reopens the latest note")
	# 2. new bounties since the last visit: the Map chip's dot and, from BOUNTY_GOAL_AT, the goal line
	var b := {"stage_unlocked": 21, "campaign": {"read": [], "seen_upto": 16}}
	_expect(Campaign.new_bounties(b) == 5 and Campaign.map_dot(b), "campaign 7dec: five bounties cleared since the last visit (%d), the chip's dot is on" % Campaign.new_bounties(b))
	Campaign.visit(b)
	Campaign.mark_read(b, 2, 0)
	_expect(Campaign.new_bounties(b) == 0 and not Campaign.map_dot(b), "campaign 7dec: after a visit nothing new waits, no dot")
	var gs := FileAccess.get_file_as_string("res://goals.gd")
	_expect(gs.find("Campaign.new_bounties(save) >= BOUNTY_GOAL_AT") > gs.find("A star chest is waiting in the Campaign") and gs.find("Campaign.new_bounties(save)") < gs.find("var free_go := free_store_go(save)"), "campaign 7dec: 'New bounties are waiting' sits under the star chest in the goal chain")
	var gl := Goals.next({"coins": 0, "stage_unlocked": 21, "pilot_xp": 0, "campaign": {"seen_upto": 1}})
	_expect(String(gl.get("text", "")) == "New bounties are waiting" and String(gl.get("scene", "")) == "res://stage_map.tscn", "campaign 7dec: the bounty line opens the map (%s)" % str(gl))
	_expect(Hints.TOURS.has("map_bounty") and String(Hints.TOURS.map_bounty[0].at) == "map", "campaign 7dec: a one-step guide points at the Map chip")
	# 3. planet tags: a few words each
	_expect(StageData.AREA_TAGS.size() == StageData.AREAS.size(), "campaign 7dec: a tag per planet")
	for t in StageData.AREA_TAGS:
		_expect(String(t) != "" and String(t).split(" ").size() <= 5, "campaign 7dec: '%s' is a few words" % t)
	# 4. the map's code: no hero, no "weak to", bosses centred
	var ms := FileAccess.get_file_as_string("res://stage_map.gd")
	_expect(not ms.contains("PilotRigView") and not ms.contains("PilotRig.set_gear") and not ms.contains("_draw_jets"), "campaign 7dec: the hero is gone from the map")
	_expect(not ms.contains("weak_%d") and not ms.contains("\"Weak to") and not ms.contains("\"weak to\""), "campaign 7dec: no 'weak to' on the box, the header or the stage sheet")
	_expect(ms.contains("var bc := p + Vector2(0.0, -bh * 0.5 - 6.0 + bob)"), "campaign 7dec: the boss stands centred on its deck")
	# review 7 Dec: leaving the map by any way forgets Modes' Back (Home's Map chip then comes back Home); the chip's guide
	# waits for the visit's moments and gives way to them; a locked planet's picture is veiled on its sheet
	var lv := ms.substr(ms.find("func _leave(path: String)"), 400)
	_expect(lv.contains("remove_meta(\"campaign_back\")"), "campaign 7dec: leaving the map forgets the Modes Back")
	var hs := FileAccess.get_file_as_string("res://hub.gd")
	var mt := hs.substr(hs.find("func _map_tour()"), 700)
	_expect(mt.contains("create_timer(MAP_TOUR_WAIT)") and mt.contains("_modals_up().is_empty()"), "campaign 7dec: the Map chip's guide waits for the visit's moments")
	_expect(ms.contains("veil.name = \"LockedVeil\""), "campaign 7dec: a locked planet's picture is veiled on its sheet")
	# 5. the page: a save at stage 21 with every note unread
	Progress.write({"stage_unlocked": 21, "selected_stage": 20, "hints_on": false, "campaign": {"read": []}})
	var sm: Control = (load("res://stage_map.tscn") as PackedScene).instantiate()
	sm.set("_dbg_no_note", 1)
	root.add_child(sm)
	for k in 4:
		await process_frame
	var sv := Progress.read()
	_expect(Campaign.seen_upto(sv) == 21 and Campaign.note_read(sv, 0, 0) and not Campaign.note_read(sv, 2, 0), "campaign 7dec: opening the map keeps the visit and marks the older notes read")
	var rp := sm.find_child("StoryReplay", true, false) as Button
	_expect(rp != null, "campaign 7dec: the map has the story replay button")
	if rp != null:
		rp.pressed.emit()
		await process_frame
		_expect(bool(sm.call("_card_open")) and Campaign.note_read(Progress.read(), 2, 0), "campaign 7dec: the replay button opens the latest note")
	sm.call("_close_card")
	await process_frame
	sm.call("_open_card", 8)   # a cleared stage with a bounty
	await process_frame
	await process_frame
	var layer: Control = sm.get("_card_layer")
	var bounty_i := -1
	var sel_i := -1
	if layer != null:
		var i := 0
		for n in layer.find_children("*", "", true, false):
			if n is Button and (n as Button).text == "BOUNTY" and bounty_i < 0:
				bounty_i = i
			if n is Button and (n as Button).text == "Set as my stage on Home":
				sel_i = i
			i += 1
	_expect(bounty_i >= 0 and sel_i > bounty_i, "campaign 7dec: the bounty row sits above 'Set as my stage on Home' (%d, %d)" % [bounty_i, sel_i])
	var weak_left := false
	if layer != null:
		for l in layer.find_children("*", "Label", true, false):
			weak_left = weak_left or (l as Label).text.begins_with("Weak to")
	_expect(not weak_left, "campaign 7dec: no 'Weak to' chip in the stage sheet")
	sm.call("_open_planet", 1)
	await process_frame
	await process_frame
	layer = sm.get("_card_layer")
	_expect(layer != null and layer.find_child("PlanetPicture", true, false) != null and layer.find_child("StarChests", true, false) != null and _gold_buttons(layer).is_empty(), "campaign 7dec: the planet sheet shows the picture and the star chests, no gold button")
	var names := []
	if layer != null:
		for l in layer.find_children("*", "Label", true, false):
			names.append((l as Label).text)
	_expect(names.has(StageIntel.name_of(StageData.boss_id(11, false))) and names.has(String(StageData.AREA_TAGS[1])), "campaign 7dec: the planet sheet names its boss and says its tag (%s)" % str(names))
	sm.call("_close_card")
	await process_frame
	# a tap on the box (not on a pod or a stage) opens the planet sheet
	var br: Rect2 = sm.call("_banner_rect", 0)
	sm.call("_tap_at", br.position + Vector2(br.size.x * 0.5, 40.0))
	await process_frame
	layer = sm.get("_card_layer")
	_expect(layer != null and layer.find_child("PlanetPicture", true, false) != null, "campaign 7dec: a tap on a planet's box opens its sheet")
	sm.queue_free()
	await process_frame
	# 6. Home: the Map chip right of the stage name, its gold dot follows Campaign.map_dot
	Progress.write({"stage_unlocked": 21, "selected_stage": 20, "hints_on": false, "campaign": {"read": [], "seen_upto": 16}})
	var hub: Control = (load("res://hub.tscn") as PackedScene).instantiate()
	root.add_child(hub)
	for k in 4:
		await process_frame
	var chip := hub.find_child("MapChip", true, false) as Button
	_expect(chip != null and chip.get_parent() == (hub._stage_btn as Control).get_parent(), "campaign 7dec: the Map chip sits beside the stage name")
	hub._on_energy_changed()
	var dot: Control = chip.get_node_or_null("MapDot") as Control if chip != null else null
	_expect(dot != null and dot.visible, "campaign 7dec: new bounties light the chip's gold dot")
	var d2 := Progress.read()
	Campaign.visit(d2)
	Campaign.mark_read(d2, 2, 0)
	hub._paint_map_chip(d2)
	_expect(dot != null and not dot.visible, "campaign 7dec: nothing waiting, no dot")
	hub.queue_free()
	await process_frame
	Progress.write(keep)
	DevTools.on = was_dev
# ==== EXPED 7 DEC (REVIEW-exped.md; SETTLED-2026-12-07.md Modes points 4, 5, 8) ====
# Back from the Expedition page goes to the Modes tab, Leave from an Expedition fight goes back to its board, and with
# no attempt running the page is a PLANET PICKER: one big planet from Luna's twelve paintings, swiped or arrowed.
func _check_exped_picker() -> void:
	var rsrc := FileAccess.get_file_as_string("res://run_map.gd")
	_expect(not rsrc.contains("res://hub.tscn") and rsrc.count("UIKit.to_tab(self, \"NavModes\")") >= 3 and rsrc.contains("func app_back()"), "exped: both Back buttons and the phone's Back go to the Modes tab, never plain Home")
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("if run_mode:\n\t\t\tUIKit.go(self, \"res://run_map.tscn\")\n\t\telse:\n\t\t\t_leave_fight())"), "exped: Leave from an Expedition fight's pause menu goes back to the board")
	_expect(not rsrc.contains("func _ladder_open(") and not rsrc.contains("LADDER_BEHIND"), "exped: the ladder list is gone")
	# the pictures: Luna's twelve planets cut in three layers, the ring planets in two arcs, planet 10 without an extra
	var RM = load("res://run_map.gd")
	var look: Dictionary = RM.PLANET_LOOK
	var cut := FileAccess.get_file_as_string("res://tools/cut_exp_planets.gd")
	_expect(cut.contains("const BODY_PX := %d" % int(RM.PLANET_BODY_PX)), "exped: the cutter and the page agree on the globe's width")
	var bad := ""
	for n in range(1, 13):
		var kind := String(Dictionary(look.get(n, {})).get("x", ""))
		var p := "res://planets/exp_%d_" % n
		if kind == "" or not ResourceLoader.exists(p + "body.png") or not ResourceLoader.exists(p + "clouds.png"):
			bad += " %d(body/clouds/look)" % n
			continue
		if ResourceLoader.exists(p + "extra.png") != (kind != "none") or ResourceLoader.exists(p + "extra_back.png") != (kind == "ring"):
			bad += " %d(extra %s)" % [n, kind]
		var bt: Texture2D = load(p + "body.png")
		var ct: Texture2D = load(p + "clouds.png")
		if bt.get_width() < int(RM.PLANET_BODY_PX) or bt.get_size() != ct.get_size():
			bad += " %d(size)" % n
	_expect(bad == "" and look.size() == 12, "exped: twelve planets cut, layers the same size, the extras as the table says (%s)" % bad)
	# the page itself, with no attempt running
	var keep := Progress.read()
	var dev0 := DevTools.on
	DevTools.on = false
	Progress.write({"stage_unlocked": 30, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {"done": 2}})
	var rm: Control = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	for i in 3:
		await process_frame
	var info: Control = rm.get("_pk_info")
	var nm: Label = rm.find_child("PlanetName", true, false) as Label if info != null else null
	_expect(rm.get("_pk_view") != null and int(rm.get("_pk_i")) == 3 and nm != null and nm.text == Runs.exp_name(3), "exped: the picker opens on the open expedition (3)")
	_expect(info != null and info.find_child("StartButton", true, false) != null and info.find_child("PrizePic", true, false) != null, "exped: the open one has START and its prize as one picture")
	var tex: Dictionary = rm.get("_pk_tex")
	_expect(tex.size() <= 3 and tex.has(2) and tex.has(3) and tex.has(4), "exped: only the planet on show and its neighbours are loaded (%s)" % str(tex.keys()))
	(rm.find_child("PrevPlanet", true, false) as Button).pressed.emit()
	_expect(int(rm.get("_pk_i")) == 2 and info.find_child("BeatenTag", true, false) != null and info.find_child("StartButton", true, false) == null, "exped: the left arrow shows Expedition 2, beaten, no START")
	rm.call("_pk_go", 1)
	_expect(int(rm.get("_pk_i")) == 1 and (rm.find_child("PrevPlanet", true, false) as Button).disabled, "exped: the arrows go back to Expedition 1, and no further")
	rm.call("_pk_go", 99)
	_expect(int(rm.get("_pk_i")) == 12 and info.find_child("WaitBox", true, false) != null and info.find_child("StartButton", true, false) == null and (rm.find_child("NextPlanet", true, false) as Button).disabled, "exped: a locked one ahead: dimmed, a padlock box, no START; twelve to look at")
	_expect((rm.get("_pk_tex") as Dictionary).size() <= 3, "exped: pictures dropped once out of reach")
	# a sideways swipe to the left shows the next one
	rm.call("_dbg_planet", 3)
	var stage: Control = rm.get("_pk_view")
	var c := stage.get_global_rect().get_center()
	Gesture.touch_ended()
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = c
	rm.call("_input", ev)
	for dx in [-30.0, -120.0, -200.0]:
		var mm := InputEventMouseMotion.new()
		mm.position = c + Vector2(dx, 0.0)
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		rm.call("_input", mm)
	var up := ev.duplicate() as InputEventMouseButton
	up.pressed = false
	up.position = c + Vector2(-200.0, 0.0)
	rm.call("_input", up)
	_expect(int(rm.get("_pk_i")) == 4, "exped: a swipe to the left shows the next expedition (%d)" % int(rm.get("_pk_i")))
	Gesture.touch_ended()
	# review 7 Dec: the seal's tick is held by the page (drawn from a fresh load it showed as a white square), the
	# text under the planet fades in on a change, and the pictures go when the board replaces the picker
	_expect(rm.call("_pk_tick") != null and rm.call("_pk_tick") == rm.get("_pk_tick_tex"), "exped: the seal's tick picture is held by the page")
	rm.call("_pk_go", 5)
	_expect(info.modulate.a < 0.5, "exped: the text under the planet fades in when it changes (%.2f)" % info.modulate.a)
	Progress.write({"stage_unlocked": 30, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {"done": 2}, "run": Runs.new_run(3, 4242)})
	rm.call("_show_state", false)
	_expect(rm.get("_pk_view") == null and (rm.get("_pk_tex") as Dictionary).is_empty(), "exped: the planets' pictures are let go when the board replaces the picker")
	rm.queue_free()
	await process_frame
	# past twelve the paintings repeat; a running attempt still opens on its board
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {"done": 13}})
	rm = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	for i in 2:
		await process_frame
	_expect(int(rm.get("_pk_i")) == 14 and int(rm.get("_pk_total")) == 16 and int(rm.call("_pk_pic", 14)) == 2 and int(rm.call("_pk_pic", 24)) == 12, "exped: past twelve the twelve paintings repeat")
	rm.queue_free()
	await process_frame
	Progress.write({"stage_unlocked": 30, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {"done": 0}, "run": Runs.new_run(1, 4242)})
	rm = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	for i in 2:
		await process_frame
	_expect(rm.get("_pk_view") == null and rm.get("_map") != null, "exped: an attempt under way opens straight on its board")
	rm.queue_free()
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)
	print("exped picker: checked (%d failures in all so far)" % fails)
# ==== END EXPED 7 DEC ====

# ==== MODES OVERHAUL (Rudy's phone notes 7 Dec, SETTLED-2026-12-07.md Modes 1-6; REVIEW-modes.md) ====
# The unlock schedule (one mode every five stages, never two at once, saves keep what they have), Ranks by campaign
# stage, the Element Trials' picked hero, the one-picture prize (Rewards.token), the Modes page (Campaign banner +
# still tiles in unlock order, NEW after the name) and every mode's own page (one gold button, Back to Modes)
func _check_modes_overhaul() -> void:
	var dev0 := DevTools.on
	DevTools.on = false
	# 1. the schedule: each opens once its stage is cleared, not before (a settled save: "unlocks_kept" present)
	var sched := {"daily": 7, "trials": 12, "run": 15, "horde": 20, "ranks": 25, "event": 30, "bossrush": 35, "elite": 40}
	var stages_seen := {}
	for id in sched:
		var st := int(sched[id])
		_expect(Unlocks.stage_of(String(id)) == st, "modes: %s opens after stage %d (%d)" % [id, st, Unlocks.stage_of(String(id))])
		_expect(not Unlocks.open({"stage_unlocked": st, "unlocks_kept": []}, String(id)) and Unlocks.open({"stage_unlocked": st + 1, "unlocks_kept": []}, String(id)), "modes: %s closed at stage %d, open after it" % [id, st])
		_expect(not stages_seen.has(st), "modes: never two modes at once (stage %d)" % st)
		stages_seen[st] = true
	_expect(not Events.open({"stage_unlocked": 30}) and Events.open({"stage_unlocked": 31}) and not BossRush.open({"stage_unlocked": 35}) and BossRush.open({"stage_unlocked": 36}), "modes: the event's and Boss Rush's own gates follow the table")
	# 2. a save that had a mode keeps it
	var kept := {"stage_unlocked": 10, "unlocks_kept": ["promotion", "event", "bossrush", "horde"]}
	_expect(Unlocks.open(kept, "trials") and Unlocks.open(kept, "ranks") and Unlocks.open(kept, "horde") and Events.open(kept) and BossRush.open(kept), "modes: a save that had Promotion keeps Trials and Ranks; the event and Boss Rush stay open")
	_expect(Unlocks.open({"stage_unlocked": 22}, "event") and Unlocks.open({"stage_unlocked": 22}, "bossrush") and Unlocks.open({"stage_unlocked": 13}, "horde"), "modes: an old save not settled yet keeps the stages it was used to (MOVED_LATER)")
	_expect(Unlocks.open({"stage_unlocked": 13, "unlocks_kept": []}, "promotion") and not Unlocks.open({"stage_unlocked": 12, "unlocks_kept": []}, "promotion"), "modes: the old gate name still reads as the Element Trials")
	var told := {"stage_unlocked": 30, "unlocks_kept": ["promotion"], "seen_new": ["promotion"]}
	_expect(not Unlocks.fresh(told).has("trials") and not Unlocks.fresh(told).has("ranks"), "modes: a save told about Promotion is not told about Trials and Ranks again (%s)" % str(Unlocks.fresh(told)))
	var all46 := Unlocks.open_modes({"stage_unlocked": 46, "unlocks_kept": []})
	_expect(all46 == ["standard", "daily", "trials", "run", "horde", "promotion", "event", "bossrush", "elite"], "modes: the cards in unlock order (%s)" % str(all46))
	# 3. Ranks: by campaign stage, Ensign, the bonus printed per rank, an insignia for each
	_expect(String(Promotion.RANKS[1].name) == "Ensign" and Promotion.rank_gives_line().contains("+6% attack") and Promotion.rank_gives_line().contains("+6% base"), "ranks: Ensign; '+6% attack · +6% base' under every rank")
	var late := {"stage_unlocked": 61, "promotion": 4}
	_expect(Promotion.unlocked(late) and not Promotion.unlocked({"stage_unlocked": 60, "promotion": 4}) and not Promotion.rank_open(late, 6), "ranks: the late ones need stage 60 and the rank before")
	var ins_ok := true
	for i in Promotion.RANKS.size():
		ins_ok = ins_ok and Promotion.insignia(i) != null
	_expect(ins_ok, "ranks: every rank has an insignia (Luna's or the stand-in)")
	# 4. Element Trials: he PICKS who flies
	var es := {"stage_unlocked": 20, "hero": {"selected": "rook", "owned": ["rook", "orbit", "frost"]}}
	var el := Heroes.element_of("orbit")
	var mine := Promotion.etrial_owned_heroes(es, el)
	_expect(mine.size() >= 1 and mine.has("orbit"), "trials: the heroes of an element he owns are offered (%s)" % str(mine))
	if mine.size() >= 2:
		Promotion.start_etrial(es, el, 0, String(mine[1]))
		_expect(Heroes.selected(Heroes.read(es)) == String(mine[1]), "trials: the hero he picked flies (%s)" % String(mine[1]))
	var es2 := {"stage_unlocked": 20, "hero": {"selected": "rook", "owned": ["rook"]}}
	Promotion.start_etrial(es2, Heroes.element_of("rook"), 0, "nyx")
	_expect(Heroes.selected(Heroes.read(es2)) == "rook", "trials: a pick he does not own (or of another element) falls back to his own")
	# 5. one picture per prize
	_expect(String(Rewards.token_face({"crystals": 10})[1]) == "x10" and Rewards.token_tier(Rewards.items({"crystals": 10, "key_e": 1})) == "e" and Rewards.token_tier(Rewards.items({"coins": 5, "beacon_l": 1})) == "l" and Rewards.token_tier(Rewards.items({"coins": 5, "alloy": 3})) == "u", "rewards: one item = its picture and amount; more = the tier chest of the best inside")
	_expect(String(Rewards.token_face({"coins": 300, "shards": {"rook": 10}}, "shards")[1]) == "x10" and String(Rewards.token_face({"coins": 300, "alloy": 2})[1]) == "2", "rewards: a trial step shows that hero's shards; a chest counts what is inside")
	var tk := Rewards.token({"coins": 300, "alloy": 2}, 56.0, {"done": true})
	_expect(tk.get_node_or_null("Pic") != null and tk.get_node_or_null("Count") == null, "rewards: a taken prize is dimmed with a tick, no count")
	tk.free()
	# 6. the pages' source: no breathing tiles, no NEW TODAY / NEW WEEK, no Next pill, Back to Modes, a fight comes back
	var msrc := FileAccess.get_file_as_string("res://modes.gd")
	_expect(not msrc.contains("NEW TODAY") and not msrc.contains("NEW WEEK") and not msrc.contains("next_card") and not msrc.contains("set_loops") and not msrc.contains("create_tween") and not msrc.contains("sort_custom"), "modes page: still tiles, fixed order, no state texts, no Next pill")
	var psrc := FileAccess.get_file_as_string("res://mode_page.gd")
	_expect(psrc.contains("UIKit.to_tab(self, \"NavModes\")") and not psrc.contains("res://hub.tscn") and not psrc.contains("set_loops"), "mode pages: Back goes to Modes")
	var bsrc := FileAccess.get_file_as_string("res://battle.gd")
	_expect(bsrc.contains("func _leave_fight()") and bsrc.contains("UIKit.go(self, \"res://mode_page.tscn\")") and bsrc.contains("home.pressed.connect(_leave_fight)"), "modes: Home after a mode fight goes back to the mode's page")
	DevTools.on = dev0
	# 7. live: the Modes page and every mode page on a late test save
	var keep := Progress.read()
	Progress.write({"stage_unlocked": 46, "selected_stage": 45, "hints_on": false, "unlocks_kept": [], "promotion": 2,
		"hero": {"selected": "rook", "owned": ["rook", "orbit"]}, "new_seen": {"mode": ["standard", "daily", "trials", "run", "horde", "promotion", "event"]},
		"stars": {"1": 3, "2": 3, "3": 3, "4": 1}, "energy": 50})
	var mp: Control = (load("res://modes.tscn") as PackedScene).instantiate()
	root.add_child(mp)
	await process_frame
	await process_frame
	var grid := mp.find_child("ModeGrid", true, false)
	var names: Array = []
	if grid != null:
		for c in grid.get_children():
			names.append(String(c.name))
	_expect(names == ["Mode_daily", "Mode_trials", "Mode_run", "Mode_horde", "Mode_promotion", "Mode_event", "Mode_bossrush", "Mode_elite"], "modes page: the tiles in unlock order (%s)" % str(names))
	var banner := mp.find_child("Mode_standard", true, false)
	_expect(banner != null and banner.find_child("ChestLine", true, false) != null and banner.find_child("StageLine", true, false) != null, "modes page: the Campaign banner with its stage line and 'Star chest ready'")
	var bs := mp.find_child("Mode_bossrush", true, false)
	var bs_row: Node = bs.find_child("NameRow", true, false) if bs != null else null
	_expect(bs_row != null and bs_row.get_node_or_null("NewChip") != null, "modes page: NEW sits after the name of a mode just opened")
	var hd := mp.find_child("Mode_horde", true, false)
	_expect(hd != null and hd.find_child("NewChip", true, false) == null and _gold_buttons(mp).is_empty(), "modes page: a mode already opened wears no NEW; no gold button on the page")
	mp.queue_free()
	await process_frame
	for id in ["mission", "trials", "horde", "ranks", "event", "bossrush"]:   # (mode_page.gd IDS; not by its class: a test compiled before the autoloads must not pull the menu scripts in)
		root.set_meta("mode_page", String(id))
		var pg: Control = (load("res://mode_page.tscn") as PackedScene).instantiate()
		root.add_child(pg)
		await process_frame
		var golds := _gold_buttons(pg)
		_expect(String(pg.get("mode")) == String(id) and golds.size() <= 1 and pg.find_child("BackButton", true, false) != null and pg.find_child("Scene", true, false) != null, "mode page %s: its scene, Back, at most one gold button (%d)" % [id, golds.size()])
		if String(id) != "ranks":
			_expect(pg.find_child("RewardToken", true, false) != null, "mode page %s: its prize as one picture" % id)
		pg.queue_free()
		await process_frame
	Progress.write(keep)
	print("modes overhaul: checked (%d failures in all so far)" % fails)
# ==== END MODES OVERHAUL ====

# ==== STORE 7 DEC (SETTLED-2026-12-07.md "Store"; REVIEW-store.md) ====
# Five tabs (Pods | Supplies | Looks | Crystals | Event) and the old tab numbers mapped; free timers turn at 00:00 UTC
# and never wait longer than before; the Speed Pack in one place; the first-buy bonus pays once; "was" only where it is
# a real price; one name for the Void Core; the dead old code gone; Supplies as time-boxed sections of ONE tile; the "?"
# peek; Looks buy in place; a dot on each tab with something free.
func _check_store_7dec() -> void:
	var keep := Progress.read()
	var dev0: bool = DevTools.on
	DevTools.on = false
	var STORE = load("res://store.gd")
	var src := FileAccess.get_file_as_string("res://store.gd")
	# 1. the tabs, and every old link still landing where it meant
	_expect(Array(STORE.TAB_NAMES) == ["Pods", "Supplies", "Looks", "Crystals", "Event"], "store: five tabs (%s)" % str(STORE.TAB_NAMES))
	var mapped: Array = []
	for i in 6:
		mapped.append(int(STORE.tab_of(i)))
	_expect(mapped == [0, 1, 1, 2, 3, 4] and int(STORE.tab_of("Crystals")) == 3 and int(STORE.tab_of("Store")) == 0, "store: the old store_tab numbers map to the new tabs (%s)" % str(mapped))
	# 2. every free timer turns at 00:00 UTC; a claim never waits longer than the old rolling 24 h / week / 30 days
	var now := int(STORE.now_s())
	var day0 := now - now % 86400
	_expect(int(STORE.free_left_s({"store_free": {"chest_u": day0 - 60}}, "chest_u", STORE.DAY_S)) == 0, "store: the free pod claimed before midnight UTC is ready again after it")
	_expect(absi(int(STORE.free_left_s({"store_free": {"pack_daily": day0 + 5}}, "pack_daily", STORE.DAY_S)) - (86400 - (now - day0))) <= 1, "store: the Daily Pack turns at the next midnight UTC")
	var mid := now - 3600
	_expect(int(STORE.free_left_s({"store_free": {"chest_u": mid}}, "chest_u", STORE.DAY_S)) <= 86400 - 3600, "store: an old save mid-wait waits no longer than its rolling 24 h")
	var wk := int(STORE.WEEK_S)
	_expect(int(STORE.free_left_s({"stage_unlocked": 20, "store_free": {"pack_weekly": now - now % wk - 10}}, "pack_weekly", wk)) == 0 and int(STORE.WEEK_S) == Events.WEEK_S and int(STORE.MONTH_S) == Season.SEASON_S, "store: the Weekly Pack turns with the event week, the Monthly with the season")
	_expect(String(STORE.dur_text(6 * 3600 + 12 * 60)) == "6 h 12 m" and String(STORE.dur_text(3 * 86400 + 4 * 3600)) == "3 d 4 h", "store: section clocks are durations (%s)" % STORE.dur_text(6 * 3600 + 12 * 60))
	# 3. the Speed Pack: one place (Crystals, real money), never for crystals in Supplies
	var speed_cr := false
	for o in STORE.OFFERS:
		speed_cr = speed_cr or String(o.get("id", "")) == "speed" or o.has("flag")
	var speed_rm := false
	for p in STORE.PACKS:
		speed_rm = speed_rm or String(p[0]) == "Speed Pack"
	_expect(not speed_cr and speed_rm, "store: the Speed Pack is sold once, for real money only")
	# 4. the first-buy bonus pays once per pack
	var fb := {"crystals": 0}
	var shown_first: bool = STORE.first_bonus(fb, 330) == 330
	var r1: Dictionary = STORE.deliver_pack(fb, 330)
	var r2: Dictionary = STORE.deliver_pack(fb, 330)
	_expect(shown_first and int(r1.crystals) == 660 and int(r2.crystals) == 330 and int(fb.crystals) == 990 and int(STORE.first_bonus(fb, 330)) == 0 and int(STORE.first_bonus(fb, 60)) == 60, "store: the first buy of a crystal pack doubles it, once (%s, %s)" % [str(r1), str(r2)])
	# 5. honest prices: "was" only on a crystal deal of parts sold one by one here
	var hs := {"stage_unlocked": 40}
	var was_of := {}
	for p in Deals.POOL:
		was_of[String(p.id)] = int(STORE.honest_was(hs, p))
	_expect(int(was_of.get("cores", 0)) == 45 and int(was_of.get("cells_cr", 0)) == 48 and int(was_of.get("coins_big", -1)) == 0 and int(was_of.get("shards", -1)) == 0 and int(was_of.get("alloy", -1)) == 0 and int(was_of.get("season_xp", -1)) == 0, "store: 'was' only where it is a real price (%s)" % str(was_of))
	_expect(not src.contains("Deals.off_percent") and not src.contains("% bonus"), "store: no discount or bonus percent shouting")
	# 6. one name for the core
	var power := false
	for it in Events.SHOP:
		power = power or String(it.name).contains("Power Core")
	_expect(not power, "store: the event store calls it a Void Core, as everywhere else")
	# 7. the dead old code is gone
	var dead: Array = []
	for w in ["func _fill_offers2(", "func _item_square(", "KEY_DEALS", "const CHESTS", "_shop_tab", "func _tile(", "func _price_button(", "func _teaser(", "func _sub_tabs(", "func _fill_shop", "func _fill_exchange", "func _fill_chests", "T_OFFERS", "offers_shown"]:
		if src.contains(String(w)):
			dead.append(w)
	_expect(dead.is_empty(), "store: old code still there: %s" % str(dead))
	# 8. Supplies: time-boxed sections, one tile, the old Monthly link lands on This month
	Progress.write({"stage_unlocked": 40, "selected_stage": 39, "coins": 5000, "crystals": 800, "hints_on": false, "tips": ["calendar"],
		"attend": {"day": 4, "last": Progress.today()}, "month": {"n": 13, "owed": []}, "store_free": {"chest_u": now}})
	root.set_meta("store_tab", 1)
	root.set_meta("offers_tab", 2)
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	for i in 6:
		await process_frame
	var page: VBoxContainer = st.get("_page")
	_expect(int(st.get("tab")) == 1 and page.get_node_or_null("HeadMonth") != null and page.get_node_or_null("SeasonPass") != null, "store: the old Offers > Monthly link opens Supplies at This month with the Season Pass")
	var clocks_ok := true
	for k in ["SaleClock", "ClockWeek", "ClockMonth"]:
		var cl := page.find_child(String(k), true, false) as Label
		clocks_ok = clocks_ok and cl != null and cl.text.begins_with("Ends in ") and not cl.text.contains(":")
	_expect(clocks_ok, "store: Today, This week and This month each say how long is left")
	var tf := page.get_node_or_null("TodayFree")
	_expect(tf != null and String(tf.get_child(0).name) == "Pack_daily" and page.get_node_or_null("MonthGrid") != null and String(page.get_node("MonthGrid").get_child(0).name) == "Pack_monthly" and String(page.get_node("WeekGrid").get_child(0).name) == "Pack_weekly", "store: each section's free pack comes first")
	var tiles_ok := true
	var n_tiles := 0
	for g in page.get_children():
		if g is GridContainer:
			tiles_ok = tiles_ok and (g as GridContainer).columns == 3
			for t in g.get_children():
				n_tiles += 1
				tiles_ok = tiles_ok and absf((t as Control).custom_minimum_size.y - float(STORE.TILE_H)) < 0.5 and t.find_child("TileName", true, false) != null
	_expect(tiles_ok and n_tiles >= 12, "store: Supplies is one tile, 3 across, one height (%d tiles)" % n_tiles)
	var daily := page.find_child("Pack_daily", true, false)
	var peek: Button = null
	var limit_txt := ""
	if daily != null:
		peek = daily.find_child("Peek", true, false) as Button
		limit_txt = _texts_of(daily.find_child("TileLine", true, false))
	_expect(peek != null and limit_txt.contains("1/1 today"), "store: the Daily Pack has its limit and a '?' peek (%s)" % limit_txt)
	if peek != null:
		peek.pressed.emit()
		await process_frame
		var ts := root.find_child("TokenSheet", true, false)
		_expect(ts != null, "store: the '?' opens what is inside")
		if ts != null:
			UIKit.close_sheet(ts as Control)
	_expect(_gold_buttons(page).size() <= 1, "store: Supplies has at most one gold button")
	# 9. the dots: five, one per tab
	_expect(Array(STORE.tab_dot_list(Progress.read())).size() == 5 and bool(STORE.tab_dot_list(Progress.read())[1]), "store: the free Daily Pack lights the Supplies tab")
	# 10. Crystals: the first-buy line (with preview), the Speed Pack tile, "Owned" when he has it
	var fp0: bool = Fair.preview
	Fair.preview = true
	st.call("_prep_tab", 3, true)
	await process_frame
	var cp: Node = (st.get("_tab_pages") as Array)[3]
	var ctx := _texts_of(cp)
	_expect(ctx.contains("First time: +60, once") and cp.find_child("SpeedPack", true, false) != null and not ctx.contains("% bonus"), "store: crystal packs carry their first-buy line; the Speed Pack is a tile here (%s)" % ctx.left(120))
	var sv := Progress.read()
	sv["speed_pack"] = true
	sv["crystal_first"] = ["crystals_60"]
	Progress.write(sv)
	st.set("d", Progress.read())
	st.call("_prep_tab", 3, false)
	await process_frame
	var spt := cp.find_child("SpeedPack", true, false) as Button
	ctx = _texts_of(cp)
	_expect(spt != null and spt.disabled and _texts_of(spt).contains("Owned") and not ctx.contains("First time: +60,") and ctx.contains("First time: +330, once"), "store: an owned Speed Pack says Owned; a pack bought once shows no bonus")
	Fair.preview = fp0
	# 11. Looks buy in place: the preview sheet, no jump to Heroes
	var lsv := Progress.read()
	lsv["crystals"] = 2000
	Progress.write(lsv)
	st.set("d", Progress.read())
	st.call("_look_sheet", "rook", "neon")
	await process_frame
	var ls := st.find_child("LookSheet", true, false)
	_expect(ls != null and not _gold_buttons(ls).is_empty() and st.is_inside_tree(), "store: a look opens its preview sheet with BUY, in place")
	if ls != null:
		UIKit.close_sheet(ls as Control)
	st.call("_buy_look", "rook", "neon", "crystals")
	_expect(Skins.owned(Progress.read(), "rook", "neon") and int(Progress.read().crystals) == 2000 - int(Skins.info("rook", "neon").price), "store: the sheet's BUY buys the look in place")
	st.queue_free()
	await process_frame
	Fair.preview = fp0
	DevTools.on = dev0
	Progress.write(keep)
	print("store 7 dec: checked (%d failures in all so far)" % fails)
# ==== END STORE 7 DEC ====

# ==== HEROES PAGE 7 DEC (SETTLED-2026-12-07.md HEROES PAGE; REVIEW-heroes.md) ====
# The Hero tab: coins only in the title row; a stage of about 45% of the screen with the hero about 290 px tall, his
# name, element and stars above him; one rail style (Weapon / Loadout / Ability left, Talents / Stats / Cards right),
# Looks a hanger in the corner; the card: the level bar with milestone ticks, three tiles, one Next line, a LEVEL UP
# that levels at once; no Quests chip; the Loadout is his chips' home; a locked hero shows no rail and his own
# platform colour; the grid: four filters, four a row, a gold quest mark only when a step is ready
func _check_heroes_page_7dec() -> void:
	var keep := Progress.read()
	var dev0 := DevTools.on
	DevTools.on = false
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "crystals": 777, "pilot_xp": 0,
		"parts": {"alloy": 60, "cell": 12}, "hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 3, "sparks": 2}, "tiers": {"rook": 1}}}
	HeroQuests.add(s, "sparks", {"kills": 120, "won": true})   # (his first step ready: the gold mark on his face)
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	# 1. the title row: coins only
	var wb: HBoxContainer = gp.get("_wallet_box")
	var pl: Label = gp.get("_power_label")
	_expect(wb != null and wb.find_children("*", "Label", true, false).size() == 1 and pl != null and not pl.visible, "heroes 7dec: the title row shows coins only (no POWER, no crystals)")
	# 2. the stage
	var stage: Control = gp.get("_stage")
	var vh: float = gp.get_viewport_rect().size.y
	_expect(stage != null and stage.custom_minimum_size.y >= minf(380.0, vh * 0.4), "heroes 7dec: the stage is about 45%% of the screen (%.0f px)" % (stage.custom_minimum_size.y if stage != null else 0.0))
	var sc = gp.get("_showcase")
	# (review 7 Dec) about 290 px on the 960 screen's 432 px stage, in step with a shorter stage (a 480 x 800 phone)
	var hk: float = minf(stage.custom_minimum_size.y / 432.0, 1.0) if stage != null else 1.0
	_expect(sc != null and float(sc.view_h) * PilotRig.SIZE * PilotRig.HERO_SCALE * 0.95 >= 280.0 * hk and hk > 0.85, "heroes 7dec: the hero stands about 290 px tall (x%.2f on this stage)" % hk)
	var nb: Control = gp.get("_name_box")
	_expect(nb != null and nb.get_parent() == stage and nb.find_child("HeroElement", true, false) != null and nb.find_child("HeroStars", true, false) != null, "heroes 7dec: his name, element chip and stars sit on the stage above him")
	# 3. the rail (HEROES PAGE, CHANGE): six buttons of one size in ONE compact column on the right, COMBAT over
	# PROGRESSION with a visible gap between them; Looks the hanger in the top corner
	var left := ["WeaponRail", "LoadoutBtn", "AbilityRail"]
	var right := ["TalentsRail", "StatsRail", "CardsRail"]
	var sizes := {}
	var sides_ok := stage != null
	var combat_end := 0.0
	var prog_top := 99999.0
	await process_frame   # (the rail is placed when the stage has its height: the frame after it fits the screen)
	for nm in left + right:
		var b: Control = stage.find_child(nm, true, false) as Control if stage != null else null
		if b == null or not b.visible:
			sides_ok = false
			continue
		sizes[str(b.size)] = true
		sides_ok = sides_ok and b.position.x >= stage.size.x - 64.0 and b.size.x <= 64.0 and b.size.y >= 44.0
		if left.has(nm):
			combat_end = maxf(combat_end, b.position.y + b.size.y)
		else:
			prog_top = minf(prog_top, b.position.y)
	_expect(sides_ok and sizes.size() == 1 and prog_top - combat_end >= 12.0, "heroes 7dec: six rail buttons of one size in one right rail, a gap of %.0f between COMBAT and PROGRESSION (%s)" % [prog_top - combat_end, str(sizes.keys())])
	var lk: Control = stage.find_child("LooksBtn", true, false) as Control if stage != null else null
	_expect(lk != null and lk.visible and lk.position.y < 10.0 and lk.position.x > stage.size.x * 0.7, "heroes 7dec: Looks is the hanger in the stage's top corner")
	# 4. the card: no Quests chip, three tiles, one Next line with the next level's gain, the milestone bar
	_expect(gp.find_child("HeroQuestsChip", true, false) == null, "heroes 7dec: the Quests chip left the hero card")
	var tiles: Control = gp.get("_hero_chips")
	_expect(tiles != null and tiles.get_child_count() == 3 and tiles.find_child("StatTile2", false, false) != null, "heroes 7dec: three stat tiles (Attack, Health, Defence)")
	var nl: Label = gp.get("_next_l")
	_expect(nl != null and nl.visible and String(nl.text).begins_with("Next: ") and String(nl.text).ends_with("at Lv.4"), "heroes 7dec: one Next line with what Lv.4 gives (%s)" % (nl.text if nl != null else ""))
	_expect(gp.find_child("LevelBar", true, false) is Control, "heroes 7dec: the level bar with its milestone ticks")
	# 5. LEVEL UP levels him at once (no sheet)
	var lb: Button = gp.get("_level_btn")
	var c0 := int(Progress.read().coins)
	var n0: int = gp.get_child_count()
	# (review 7 Dec) a finger that lands on LEVEL UP and turns into a scroll pays nothing: no level on the landing,
	# and the hold never starts once the scroll has let the button go (Gesture.cancel_press: no pressed, not held)
	lb.button_down.emit()
	await create_timer(0.55).timeout
	_expect(Heroes.level(Heroes.read(Progress.read()), "rook") == 3 and int(Progress.read().coins) == c0, "heroes 7dec: a touch that becomes a scroll on LEVEL UP spends nothing")
	lb.button_up.emit()
	lb.button_down.emit()
	lb.button_up.emit()
	lb.pressed.emit()
	await create_timer(0.5).timeout   # (the hold loop's first wait ends while the page is still there)
	await process_frame
	var aft := Progress.read()
	_expect(Heroes.level(Heroes.read(aft), "rook") == 4 and int(aft.coins) < c0 and gp.get_child_count() == n0, "heroes 7dec: LEVEL UP levels him at once, no sheet (Lv.%d)" % Heroes.level(Heroes.read(aft), "rook"))
	# 6. the Loadout button opens his Hero Chips
	var kb: Button = stage.find_child("LoadoutBtn", true, false) as Button if stage != null else null
	if kb != null:
		kb.pressed.emit()
	await process_frame
	_expect(gp.find_child("HeroChipSheet", true, false) != null, "heroes 7dec: the Loadout button opens his Hero Chips")
	_drop_children(gp, n0)
	# 7. the grid (now the All heroes drawer: HEROES PAGE, CHANGE): four a row, all heroes, a gold quest mark only on
	# the hero with a step ready; the Owned filter
	gp._all_heroes()
	await process_frame
	var grid := gp.find_child("HeroGrid", true, false) as GridContainer
	var faces: Array = gp.get("_grid_faces")
	_expect(grid != null and grid.columns == 4 and faces.size() == Heroes.list().size(), "heroes 7dec: the grid shows every hero, four a row")
	var marks := {}
	for f in faces:
		if is_instance_valid(f) and (f as Node).get_node_or_null("QuestMark") != null:
			marks[String((f as Control).tooltip_text)] = true
	_expect(marks.keys() == [String(Heroes.ROSTER.sparks.name)], "heroes 7dec: a gold quest mark on Sparks only (his step is ready): %s" % str(marks.keys()))
	gp.call("_set_filter", "own", true)
	_expect((gp.get("_grid_faces") as Array).size() == 2 and gp.find_child("FilterOwned", true, false) != null, "heroes 7dec: the Owned filter shows his two heroes")
	gp.call("_set_filter", "own", false)
	_expect((gp.get("_grid_faces") as Array).size() == Heroes.list().size(), "heroes 7dec: the filter off, every hero again")
	(gp.get("_coll").close as Callable).call()
	for i in 30:
		await process_frame
	# 8. a locked hero: no rail, no hanger, his own platform colour, Recruit
	gp._tap_hero("frost")
	await process_frame
	var seen := 0
	for nm in left + right + ["LooksBtn"]:
		var b2: Control = stage.find_child(nm, true, false) as Control if stage != null else null
		if b2 != null and b2.visible:
			seen += 1
	_expect(seen == 0 and String((gp.get("_hero_name") as Label).text) == String(Heroes.ROSTER.frost.name), "heroes 7dec: a locked hero shows no side rail (nothing about the hero on duty)")
	_expect(gp.get("_plat").glow_col == Heroes.element_color("frost"), "heroes 7dec: a locked hero's platform glows in his element")
	var rb := gp.find_child("RecruitButton", true, false) as Button
	_expect(rb != null and rb.is_visible_in_tree(), "heroes 7dec: a locked hero's card offers Recruit")
	gp._tap_hero("rook")
	await process_frame
	var wr: Control = stage.find_child("WeaponRail", true, false) as Control if stage != null else null
	_expect(wr != null and wr.visible, "heroes 7dec: back on his own hero, the rail is back")
	# 9. idle life parks: the element effect and the duty face's pulse run through Motion.ambient (never in battery saver)
	var src := FileAccess.get_file_as_string("res://gear.gd")
	# (review 7 Dec) idle motion lives on the star only (GRAMMAR ADDENDUM): the grid's duty face glows, still
	_expect(src.contains("UIStates.idle(self, _run, _park)") and not src.contains("_grid_breath"), "heroes 7dec: the hero's element life is an ambient loop (it parks; through the shared kit's idle tier since the KIT pass); the grid does not breathe")
	gp.queue_free()
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)
	print("heroes 7dec: checked (%d failures in all so far)" % fails)
# ==== END HEROES PAGE 7 DEC ====

# ==== COLUMN (SETTLED-2026-12-07.md, HEROES PAGE, CHANGE; REVIEW-column.md) ====
# The Hero tab: a LEFT COLUMN of the heroes you own (about 76 wide; Lv on each face; SELECTED = the one you look at,
# IN USE = the one on duty, told apart), ONE compact rail on the right, the hero in the middle with his room, "All
# heroes" at the column's foot opening a drawer with the four filters and every hero (the ones you do not own with
# one requirement line); a tap in the drawer is a peek (the drawer goes, the stage shows him); the page fits the screen
func _check_heroes_column() -> void:
	var keep := Progress.read()
	var dev0 := DevTools.on
	DevTools.on = false
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 25, "coins": 50000, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": "rook", "owned": ["rook", "sparks", "frost"], "levels": {"rook": 7, "sparks": 4, "frost": 2}, "tiers": {"rook": 1}, "shards": {"nyx": 500}}}
	Progress.write(s)
	var gp: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp)
	await process_frame
	await process_frame
	await process_frame
	var stage: Control = gp.get("_stage")
	# 1. the column: his three heroes only, down the left edge, about 76 wide; "All heroes" at its foot with the red
	# dot (Nyx can join)
	var col := gp.find_child("HeroColumn", true, false) as Control
	var faces: Array = gp.get("_roster_faces")
	var all_b := gp.find_child("AllHeroes", true, false) as Control
	_expect(col != null and col.get_parent() == stage and col.position.x <= 1.0 and col.size.x <= 80.0 and col.size.x >= 70.0, "column: the left column stands at the stage's left edge, about 76 wide (%s)" % (str(col.size) if col != null else "none"))
	_expect(faces.size() == 3 and gp.find_child("HeroGrid", true, false) == null, "column: it holds the three heroes he owns, and no grid sits on the page (%d)" % faces.size())
	var ok_h := true
	for f in faces:
		ok_h = ok_h and (f as Control).size.y >= 44.0 and (f as Control).size.x >= 44.0
	_expect(ok_h and all_b != null and all_b.size.y >= 44.0 and all_b.position.y + all_b.size.y <= stage.size.y + 0.5 and all_b.get_node_or_null("Dot") != null, "column: faces and All heroes are finger-sized, All heroes ends the column and carries the can-join dot")
	# 2. the right rail is compact and the hero keeps his room between the column and the rail
	var rail_w := 0.0
	for nm in ["WeaponRail", "LoadoutBtn", "AbilityRail", "TalentsRail", "StatsRail", "CardsRail"]:
		var b: Control = stage.find_child(nm, true, false) as Control
		if b != null:
			rail_w = maxf(rail_w, b.size.x)
	var sc: Control = gp.get("_showcase")
	var mid_w: float = stage.size.x - sc.offset_left + sc.offset_right
	_expect(rail_w > 0.0 and rail_w <= 64.0 and mid_w >= 290.0 and absf(sc.size.x - mid_w) < 1.0, "column: the rail is at most 64 wide (%.0f), the hero has %.0f px between column and rail" % [rail_w, mid_w])
	# 3. SELECTED and IN USE: one hero both at first; a tap on Sparks moves both; a peek at a locked hero from the
	# drawer leaves Sparks IN USE only and no face of the column SELECTED
	var st0: Dictionary = gp._face_state("rook")
	_expect(bool(st0.selected) and bool(st0.in_use), "column: the hero on duty is the one you look at when the page opens")
	gp._tap_hero("sparks")
	await process_frame
	var st1: Dictionary = gp._face_state("sparks")
	var st2: Dictionary = gp._face_state("rook")
	_expect(bool(st1.selected) and bool(st1.in_use) and not bool(st2.selected) and not bool(st2.in_use), "column: a tap on a face selects him and puts him on duty")
	gp._all_heroes()
	await process_frame
	var lay := gp.find_child("HeroCollection", true, false) as Control
	var flt := gp.find_child("HeroFilters", true, false) as Control
	var gf: Array = gp.get("_grid_faces")
	_expect(lay != null and flt != null and flt.get_child_count() == 4 and gf.size() == Heroes.list().size(), "column: All heroes opens the drawer: four filter chips and every hero (%d)" % gf.size())
	_expect(String(gp._locked_line("nyx")) == "Unlock" and String(gp._locked_line("hollow")) == "Recruit", "column: a hero you do not own shows one requirement line (Unlock / Recruit)")
	var nyx_dot := false
	for f in gf:
		if is_instance_valid(f) and String((f as Control).tooltip_text) == String(Heroes.ROSTER.nyx.name):
			nyx_dot = (f as Node).get_node_or_null("Dot") != null
	_expect(nyx_dot, "column: the drawer's face of the hero who can join wears the red dot")
	gp._grid_tap("hollow")
	for i in 30:
		await process_frame
	var st3: Dictionary = gp._face_state("sparks")
	var sel_any := false
	for id in gp.get("_roster_ids"):
		sel_any = sel_any or bool(gp._face_state(String(id)).selected)
	_expect(String(gp.get("_view_id")) == "hollow" and bool(st3.in_use) and not bool(st3.selected) and not sel_any and gp.get("_coll").is_empty(), "column: a tap in the drawer is a peek: the drawer goes, the stage shows him, Sparks stays IN USE and nobody in the column is SELECTED")
	var colv := gp.find_child("HeroColumn", true, false) as Control
	_expect(colv != null and colv.is_visible_in_tree() and not (stage.find_child("WeaponRail", true, false) as Control).visible, "column: a hero you do not own: the rail goes, the column stays (the way back)")
	gp._tap_hero("frost")
	await process_frame
	_expect(bool(gp._face_state("frost").selected) and Heroes.selected(Heroes.read(Progress.read())) == "frost", "column: back in the column, a face puts its hero on duty again")
	# 4. the page fits the screen: nothing left to scroll on the Hero tab (this screen is 480 x 800 without the bar)
	var ps: KineticScroll = gp.get("_page_scroll")
	await process_frame
	_expect(ps != null and ps.max_scroll() <= 1.0, "column: the Hero tab fits the screen, nothing to scroll (%.0f px over)" % (ps.max_scroll() if ps != null else -1.0))
	gp.queue_free()
	await process_frame
	# 5. (review 7 Dec) a hero put on duty from elsewhere (a link from Home or Quests, the drawer) low in a long column
	# is scrolled into view, whole, so the column always shows who is on duty
	var own7: Array = []
	for hid in Heroes.list():
		if own7.size() < 9:
			own7.append(String(hid))
	var s7 := s.duplicate(true)
	s7.hero.owned = own7
	s7.hero.selected = own7[0]
	Progress.write(s7)
	var gp7: Control = load("res://gear.tscn").instantiate()
	root.add_child(gp7)
	for i in 4:
		await process_frame
	var last_id := String(own7[own7.size() - 1])
	gp7._tap_hero(last_id)
	for i in 4:
		await process_frame
	var cs: KineticScroll = gp7.get("_col_scroll")
	var lf: Control = null
	for f in gp7.get("_roster_faces"):
		if is_instance_valid(f) and String((f as Control).name) == "ColFace_%s" % last_id:
			lf = f
	var in_view := cs != null and lf != null and cs.max_scroll() > 1.0 and lf.get_global_rect().position.y >= cs.get_global_rect().position.y - 0.5 and lf.get_global_rect().end.y <= cs.get_global_rect().end.y + 0.5
	_expect(in_view, "column: a hero put on duty low in a long column is scrolled into view, whole (%s in %s)" % [str(lf.get_global_rect()) if lf != null else "none", str(cs.get_global_rect()) if cs != null else "none"])
	gp7.queue_free()
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)
	print("column: checked (%d failures in all so far)" % fails)
# ==== END COLUMN ====

# ==== FORGE 7 DEC (SETTLED-2026-12-07.md "FORGE", REVIEW-forge.md) ====
# One page: the needs as the headline, the short wide stage that answers the pick (in left, coins bottom right, out
# top right), READY NOW cards (refine steps included) with a count badge, the REFINE ladder (teal, the reserve kept),
# CRAFT groups (amber, what is missing in red, "Back tomorrow"), recipe words in the "i" sheet, the "Ready: ... · Go"
# chip when a craft completes a need, Materials.craft_max asked once per save read.
func _check_forge_7dec() -> void:
	var keep := Progress.read()
	var dev0: bool = DevTools.on
	DevTools.on = false
	var src := FileAccess.get_file_as_string("res://forge.gd")
	_expect(not src.contains("sub_tabs([\"Merge\", \"Craft\"]"), "forge 7dec: no Merge / Craft tabs (one page)")
	var cls := Arsenal.first("rook")
	var s := {"hints": ["forge_merge", "forge_craft", "elements", "hero_element"], "stage_unlocked": 30, "selected_stage": 25, "coins": 5000,
		"parts": {"alloy": 40, "cell": 9, "core": 0}, "materials": {"barrel": 1},
		"forge_daily": {"day": Progress.today(), "rotor": 10},
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 16}, "tiers": {"rook": 1}},
		"arsenal": {"rook": {"owned": [cls], "equipped": cls, "levels": {cls: 10}}},
		"base": {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 1}}}
	Progress.write(s)
	var host := Control.new()
	host.size = Vector2(480, 960)
	root.add_child(host)
	var fg: Control = load("res://forge.gd").new()
	fg.set("embedded", true)
	fg.set("host", host)
	fg.size = Vector2(448, 780)
	host.add_child(fg)
	await process_frame
	await process_frame
	# the short wide stage
	var box: Control = fg.get("_box")
	_expect(box.custom_minimum_size.y <= float(box.STAGE_H_MAX) + 0.5 and box.custom_minimum_size.y >= 120.0, "forge 7dec: the machine is a short stage (%.0f px)" % box.custom_minimum_size.y)
	# READY NOW: only what can be made this minute, a card each, the count on the header
	var rl: Array = fg._ready_list()
	var ok_rl := not rl.is_empty()
	for e in rl:
		if String(e.t) == "craft":
			ok_rl = ok_rl and Materials.craft_max(Progress.read(), Materials.recipe(String(e.id))) > 0
		elif String(e.t) == "refine":
			ok_rl = ok_rl and int(fg._spare_sets(String(e.k))) > 0
	_expect(ok_rl, "forge 7dec: READY NOW lists only what can be made now (%s)" % str(rl))
	var ids: Array = []
	for e in rl:
		ids.append(String(e.get("id", e.get("k", e.t))))
	_expect(ids.has("barrel") and ids.has("suitpatch") and not ids.has("rotor") and not ids.has("lens") and ids.has("alloy"), "forge 7dec: makeable recipes and the spare Alloy step are ready, a used daily limit and a short recipe are not (%s)" % str(ids))
	_expect(fg._rcards.size() == rl.size(), "forge 7dec: one READY NOW card each (%d / %d)" % [fg._rcards.size(), rl.size()])
	var badge: Node = (fg._ready_box as Node).find_child("ReadyCount", true, false)
	_expect(badge != null and (badge.get_child(0) as Label).text == str(rl.size()), "forge 7dec: the READY NOW header counts them")
	var load_n := 0
	for c in fg._ready_box.find_children("Load", "Button", true, false):
		load_n += 1
	_expect(load_n == rl.size() and _gold_buttons(fg).size() == 1, "forge 7dec: each ready card has its own Load, and the page one gold button (%d loads, %d gold)" % [load_n, _gold_buttons(fg).size()])
	# the needed recipe is ready, so the machine opens on it: what goes in on the left, the coins bottom right, what comes out top right
	_expect(int(fg._tab) == 1 and String(fg._recipe) == "barrel", "forge 7dec: it opens on the first ready card, the needed Scrap Barrel (%s)" % fg._recipe)
	var socks := {}
	for sl in box.slots:
		socks[String(sl.k)] = int(sl.sock)
	_expect(int(socks.get("alloy", -1)) == 0 and int(socks.get(fg.COIN, -1)) == int(box.COIN_SOCK) and String(Dictionary(box.out).get("k", "")) == "barrel" and not Array(box.ghosts).is_empty(), "forge 7dec: Alloy in the left socket, coins bottom right, the barrel in the output tray and ghosted in the chamber (%s)" % str(socks))
	# Load on a refine card: the machine answers with the Alloy step, spare sets only
	for e in rl:
		if String(e.t) == "refine" and String(e.k) == "alloy":
			fg._apply_entry(e, true)
	_expect(int(fg._tab) == 0 and fg._order == ["alloy"] and int(fg._in.alloy) == int(fg._spare_sets("alloy")) * 3 and String(fg._sel_key()) == "rf:alloy", "forge 7dec: Load on a refine step loads its spare sets (%s)" % str(fg._in))
	_expect(String(fg._go_title.text) == fg._go_words({"alloy": int(fg._spare_sets("alloy"))}), "forge 7dec: the gold button says what refining makes (%s)" % fg._go_title.text)
	# the REFINE ladder: three rungs, two steps, the reserve line
	_expect(fg._tiles.has("alloy") and fg._tiles.has("cell") and fg._tiles.has("core") and fg._steps.has("alloy") and fg._steps.has("cell") and not fg._steps.has("core"), "forge 7dec: the ladder Alloy -> Cells -> Cores")
	_expect(fg._keep_lbl.text == fg._keep_text(), "forge 7dec: the ladder says what refining keeps (%s)" % fg._keep_lbl.text)
	# CRAFT: what is missing in red, "Back tomorrow"
	var lens_st: Label = fg._tiles["lens"].status
	var rotor_st: Label = fg._tiles["rotor"].status
	_expect(lens_st.text.begins_with("Need 2 Scrap Barrel") and rotor_st.text == "Back tomorrow", "forge 7dec: a short recipe says what it lacks, a used one says Back tomorrow (%s / %s)" % [lens_st.text, rotor_st.text])
	# the recipe's words live in its "i" sheet, not on the page
	_expect(not src.contains("_note.text"), "forge 7dec: no recipe description line on the page")
	fg._where("barrel")
	await process_frame
	var sheet: Node = host.get_node_or_null("RecipeSheet")
	_expect(sheet != null, "forge 7dec: a recipe's i opens its sheet")
	if sheet != null:
		var found := false
		for l in sheet.find_children("*", "Label", true, false):
			if (l as Label).text == String(Materials.recipe("barrel").desc):
				found = true
		_expect(found, "forge 7dec: the sheet holds the recipe's description")
		sheet.free()
	# the goal line only until the guide has played (both seen here)
	_expect(not fg._goal.visible, "forge 7dec: no goal line once the guide has played")
	# craft_max is asked once per save read
	fg._select_recipe("barrel", true)
	fg._paint()
	_expect(fg._cmax_c.has("barrel"), "forge 7dec: craft_max kept for the save read")
	fg._read()
	_expect(fg._cmax_c.is_empty(), "forge 7dec: a new save read asks again")
	# a craft that completes a need: the "Ready: ... · Go" chip
	fg._read()
	fg._select_recipe("barrel", false)
	fg._qty = 1
	fg._paint()
	fg._go()
	_expect(bool(fg._busy) and not Array(fg._done_rows).is_empty() and String(fg._done_rows[0][1]) == "weapon", "forge 7dec: the second barrel completes his next weapon level (%s)" % str(fg._done_rows))
	box.skip()
	await process_frame
	var chip := fg.get_node_or_null("ReadyChip") as Button
	_expect(chip != null and chip.text.begins_with("Ready: ") and chip.text.ends_with("· Go") and int(Materials.read(Progress.read()).barrel) == 2, "forge 7dec: the chip links to what is ready (%s)" % (chip.text if chip != null else "none"))
	_expect(not fg._busy and fg._rcards.size() == fg._ready_list().size(), "forge 7dec: after the moment the list is built from the save again")
	fg.queue_free()
	# an old save without parts, materials or a base still opens
	Progress.write({"stage_unlocked": 12, "coins": 100})
	var fg2: Control = load("res://forge.gd").new()
	fg2.set("embedded", true)
	fg2.set("host", host)
	fg2.size = Vector2(448, 780)
	host.add_child(fg2)
	await process_frame
	_expect(fg2._ready_list().is_empty() and fg2._go_btn.disabled, "forge 7dec: an empty save opens with nothing ready and the button off")
	fg2.queue_free()
	host.queue_free()
	await process_frame
	# (review 7 Dec) the chip's Go, on the real Heroes page: a building need opens the Base tab, a hero need the Hero tab
	s["hints_on"] = false
	Progress.write(s)
	root.set_meta("gear_page", 3)
	var gear: Control = (load("res://gear.tscn") as PackedScene).instantiate()
	root.add_child(gear)
	for i in 6:
		await process_frame
	var gfg: Control = gear.get("_forge")
	var strip: Object = gear.get("_tabs_row")
	_expect(gfg != null and strip != null and int(strip.get("current")) == 3, "forge 7dec: the Heroes page opens on its Forge tab")
	if gfg != null and strip != null:
		gfg._go_to("base")
		await process_frame
		_expect(int(strip.get("current")) == 1, "forge 7dec: the chip's Go for a building opens the Base tab (%d)" % int(strip.get("current")))
		gfg._go_to("weapon")
		await process_frame
		_expect(int(strip.get("current")) == 0, "forge 7dec: the chip's Go for his weapon opens the Hero tab (%d)" % int(strip.get("current")))
	# (review 7 Dec) the machine's idle breathing is an ambient loop: Battery saver parks it (no step, nothing drawn)
	var amb := false
	var mo: Node = root.get_node_or_null("Motion")
	for a in (mo.get("_ambient") as Array if mo != null else []):
		if gfg != null and int(a["id"]) == (gfg.get("_box") as Object).get_instance_id():
			amb = true
	_expect(amb, "forge 7dec: the machine's idle motion is registered with Motion (it parks under Battery saver)")
	gear.queue_free()
	await process_frame
	DevTools.on = dev0
	Progress.write(keep)
	print("forge 7 dec: checked (%d failures in all so far)" % fails)
# ==== END FORGE 7 DEC ====

# ==== KIT: the shared kit pass (ui_states.gd; SETTLED-2026-12-07.md THE BIG OUTSIDE REVIEW "Order" 1; REVIEW-kit.md) ====
# One state language, one info card, one rail / socket, one glass, the motion tiers, the element medallion slot and the
# currency test, and the redesigned pages on them. These checks only build controls and read sources: nothing is saved.
func _check_kit() -> void:
	# 1 the state language: the old words map to the states; SELECTED is cool and never the warm IN USE
	_expect(UIStates.of("done") == UIStates.DONE and UIStates.of("live") == UIStates.IN_USE and UIStates.of("next") == UIStates.NEXT
		and UIStates.of("locked") == UIStates.LOCKED and UIStates.of("final") == UIStates.FINAL and UIStates.of("?") == UIStates.OPEN, "kit: the track words map to the six states")
	_expect(UIStates.to_go(3) == "3 to go" and UIStates.to_go(-2) == "0 to go", "kit: NEXT's progress text reads \"N to go\"")
	_expect(UIStates.SEL.b > UIStates.SEL.r and UIStates.USE.r > UIStates.USE.b, "kit: SELECTED is cool light, IN USE warm")
	var sel_sb := UIStates.frame_style(UIStates.glass(18.0), UIStates.SELECTED)
	var use_sb := UIStates.frame_style(UIStates.glass(18.0), UIStates.IN_USE)
	_expect(sel_sb.border_color.b > sel_sb.border_color.r and sel_sb.expand_margin_top > 0.0 and use_sb.border_color.r > use_sb.border_color.b,
		"kit: a SELECTED card has the lit cool frame and a lift; an IN USE one a warm edge")
	var ll := UIStates.lock_line("Stage 25")
	_expect(ll.get_child_count() == 2 and (ll.get_child(1) as Label).text == "Stage 25", "kit: LOCKED is never a bare padlock (one requirement line beside it)")
	ll.free()
	var pc := TabKit.pick_card({"tex": null, "name": "A", "on": true})
	_expect(pc.get_node_or_null("EquipMark") != null, "kit: a picked part that is in use wears the equipped mark (not colour alone)")
	pc.free()
	var pc2 := TabKit.pick_card({"tex": null, "name": "B", "badge": "2"})
	var pb := pc2.get_node_or_null("PodBadge") as PanelContainer
	_expect(pb != null and (pb.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.r > 0.9, "kit: a building on a pod wears a warm pod number (in use)")
	pc2.free()
	var cs := TabKit.card_style(Color(0.2, 0.9, 0.4), true)
	_expect(cs.border_color.b > cs.border_color.r, "kit: a picked card in a picker is SELECTED in cool light, not its own colour")
	# 2 the info card pieces
	var tile := UIStates.stat_tile(UIKit.ic("st_atk"), "12", "ATTACK")
	_expect(tile.get_meta("val") is Label and (tile.get_meta("val") as Label).text == "12", "kit: a stat tile keeps its number's label (a level-up counts it up)")
	tile.free()
	var gb := UIKit.gold_button("LEVEL UP", 20)
	var gl := UIStates.action_gets(gb, "ATK +10%", "+12%")
	_expect(gl.visible and gl.text.contains("ATK +10%") and gl.text.contains("+12%"), "kit: the gold action shows have -> get")
	UIStates.gold_corners(gb)
	UIStates.gold_corners(gb)
	var corners := 0
	for c in gb.get_children():
		if c.name == "GoldCorners":
			corners += 1
	_expect(corners == 1, "kit: the main action carries the small gold corners once")
	gb.free()
	var lr := UIStates.level_row(7, 20, {"every": 5})
	var lb: Variant = lr.get_node("LevelBar")
	_expect(lb is UIStates.LevelBar and (lb as UIStates.LevelBar).ticks() == [5, 10, 15, 20], "kit: the level bar has its milestone ticks")
	lr.free()
	# 4 glass: one thin cyan edge
	var g := UIStates.glass()
	_expect(g.border_color.b > 0.9 and g.border_color.a < 0.5 and g.border_width_left == 1, "kit: the glass has ONE thin cyan edge")
	# 6 the element medallion slot: today's icons until Luna's medallions are in
	for el in UIKit.ELEMENT_ICON:
		var want: Texture2D = UIKit.ic(String(UIKit.ELEMENT_ICON[el]))
		var medal: bool = ResourceLoader.exists("res://icons/el_medal_%s.png" % String(UIKit.ELEMENT_MEDAL[el])) or ResourceLoader.exists("res://icons/el_medal_%s.png" % String(el))
		_expect(UIKit.element_icon(String(el)) != null and (medal or UIKit.element_icon(String(el)) == want), "kit: %s's element icon (the medallion once painted, else today's)" % String(el))
	# 7 the currency test
	_expect(UIStates.is_currency("coins") and UIStates.is_currency("fuel") and not UIStates.is_currency("alloy") and not UIStates.is_currency("shards"),
		"kit: coins / Fuel are currencies, parts and shards materials")
	var gsrc := FileAccess.get_file_as_string("res://gear.gd")
	_expect(gsrc.contains("func _wallet_kinds(_page: int) -> Array:\n\treturn [\"coins\"]"), "kit: every Heroes tab's wallet shows its one spending currency (coins)")
	# the pages are on the kit (their sources reach it)
	for f in ["gear.gd", "base_tab.gd", "drone_tab.gd", "forge.gd", "tab_kit.gd", "base_deck.gd", "mode_page.gd", "modes.gd", "patrol_page.gd"]:
		_expect(FileAccess.get_file_as_string("res://" + f).contains("UIStates."), "kit: %s is on the shared kit" % f)
	_expect(not gsrc.contains("class MilestoneBar") and gsrc.contains("UIStates.node(self, p, r, st, col"), "kit: the hero bar and the weapon track draw their states through the kit")
	var dsrc := FileAccess.get_file_as_string("res://drone_tab.gd")
	_expect(dsrc.contains("UIStates.stat_tile(") and dsrc.contains("UIStates.node(c, p"), "kit: the drone card's tiles and track come from the kit")
	print("kit: checked (%d failures in all so far)" % fails)
# ==== END KIT ====
