extends Control
# Home hub (v3 layout). Layers, bottom to top:
#   Background, AFK (live battle wallpaper, untouchable), Dim, ViewContainer
#   (menu screens, created in code), Safe/Home (the Home buttons, built in
#   _build_home), NavDock (the bar + notch drawing), NavBar (the tab buttons),
#   popup panels.
# The Home buttons are made in code from the tables below, so adding or
# changing a button means editing a table, not hunting through a scene.

const NAV_TABS := ["NavStore", "NavGear", "NavBattle", "NavModes", "NavQuests"]
const NAV_DIM := Color(0.38, 0.41, 0.5, 0.72)   # look of an inactive tab icon (painted icons: darker, greyer, see-through)
const NAV_LIFT := -5.0                           # how far the active icon rises (stays inside the bar)
const NAV_BUMP := 4.0                            # space above the nav bar (nav_dock.gd bump_h)

# THE ONE TOKEN SET (DESIGN-DECISIONS.md A8 row 1; REVIEW-tokens.md "not done": Home's own colours, done in Home V4). The
# old names point at the tokens. Elite's purple left the interface: Elite's hue lives in the WORLD (the EliteTint over
# the battle, world light), its segment and its tag are the interface's like Standard's.
const CYAN := UIKit.T_SELECT
const PURPLE := UIKit.T_SELECT
const GOLD := UIKit.T_GOLD
const MUTED := UIKit.T_TEXT2
const GLASS_FILL := Color(UIKit.T_PANEL, 0.85)
const GLASS_LINE := UIKit.T_BORDER

# HOME, 8 DEC (DESIGN-DECISIONS.md section 0, "A8"; REVIEW-home.md): the gold button says FIGHT (row 6); every Home
# control is at least TAP_MIN to the finger (row 4); the side column's places are fixed slots of SLOT_PX (row 5)
const MAIN_WORD := "FIGHT"
const TAP_MIN := 50.0
const SLOT_PX := 54.0

# Small text under these round buttons (the ones whose icon isn't obvious).
# Add or remove node names here to try different combinations.
const LABELED := ["ChestButton", "PatrolButton", "StarterButton", "GiftsButton", "DailyButton", "RanksButton", "EventButton", "PromoButton"]   # dev141: every side button, same look

# Rudy 2026-12-07: only the OPEN tab shows its name under the bottom bar (false = every tab named, "B, plus the names")
const NAV_NAME_OPEN_ONLY := true
const NAV_NAMES := {"NavStore": "Store", "NavGear": "Heroes", "NavBattle": "Battle", "NavModes": "Modes", "NavQuests": "Quests"}
const NAV_ICONS := {"NavStore": "nav_store", "NavGear": "nav_gear", "NavBattle": "nav_battle",
	"NavModes": "nav_modes", "NavQuests": "nav_quests"}

# Galactic stage names. Same places in both modes; Elite is the darker twist.
const STAGE_NAMES := {
	"Normal": ["Ember Reach", "Nova Drift", "Cinder Belt", "Halo Verge", "Ion Fields"],
	"Elite": ["Void Ember Reach", "Black Nova Drift", "Hollow Cinder Belt", "Eclipsed Halo Verge", "Storm Ion Fields"],
}

# Side buttons. "dot" = red notification dot. Events, offers and promos will go here later.
# "go" = [nav tab, meta key, tab index]: the button opens that page on that tab (dev140:
# Daily -> Quests, Gifts -> Store offers, Starter -> Store packs); the rest show a pop-up.
# "hidden": not built on Home until its feature exists (dev141, Rudy: no dead buttons).
const LEFT_RAIL := [
	{"id": "EventButton", "icon": "event", "label": "Event", "dot": true, "hidden": true,
		"title": "EVENT", "body": "Seasonal events with their own stage and rewards are coming in a later update."},
	{"id": "PromoButton", "icon": "promo", "label": "Promo", "dot": false, "hidden": true,
		"title": "PROMO", "body": "Special deals and bundles will show here once the Store opens for real-money packs."},
	{"id": "StarterButton", "icon": "starter", "label": "Starter", "dot": false,
		"go": ["NavStore", "store_tab", 4]},   # Store > Crystals, where the Starter Pack is sold (store.gd OLD_TAB: 4 = Crystals)
]
const RIGHT_RAIL := [
	{"id": "DailyButton", "icon": "daily", "label": "Daily", "dot": false, "hidden": true,   # ONE SIGNAL PER THING (first-hour fixes (a)): the Quests tab's dot says it
		"go": ["NavQuests", "quests_tab", 0]},
	{"id": "GiftsButton", "icon": "gifts", "label": "Gifts", "dot": false,
		"go": ["NavStore", "store_tab", 1]},
	{"id": "RanksButton", "icon": "ranks", "label": "Ranks", "dot": false, "hidden": true,   # no dead buttons (dev168): back with the online update
		"title": "RANKS", "body": "Rankings run in 30-day seasons with rewards by rank. They need the online update (2.0)."},
]
const NAV_PATHS := {"NavStore": "res://store.tscn", "NavGear": "res://gear.tscn", "NavModes": "res://modes.tscn", "NavQuests": "res://quests.tscn"}

var stage := 1
var mode := "Normal"
var _stage_of := {}   # the stage picked on each ladder ("Normal" / "Elite"): a peek at Elite no longer cuts the Standard stage (night round 4)
var _popup_layer: Control = null   # the open glass pop-up (_side_popup)
var _dot_btns := {}                # Home buttons that can carry a red dot (_refresh_dots)
var _info_text := ""               # the selected stage's facts (Chest tap)
var elite_unlocked := false
var level := 1
var pilot_xp := 0
var coins := 0
var crystals := 0
var best_score := 0
var best_kills := 0
var stage_unlocked := 1
var elite_stage_unlocked := 1   # the Elite ladder (save "elite_unlocked"): starts at Elite stage 1 (dev167)
var _elite_tint: ColorRect
var _tint_tw: Tween    # the Elite hue crossing the world
var _mode_tw: Tween    # the stage block's words dipping out and back when Standard / Elite is switched

var _transitioning := false
var _nav_queued: Array = []   # [tab, path]: a tap made while a page was changing (carried out after)
var _nav_modals: Dictionary = {}   # instance ids of the pop-ups already up when a tap was kept through a pod opening
var _nav_dock: NavDock = null
var _nav_inset := -1.0   # the gesture-bar inset, read once and again only when the window changes size (a phone call through JNI otherwise)
var _nav_empty: StyleBoxEmpty = null
var _nav_active := "NavBattle"
var _pulse_tween: Tween = null
var _view_container: Control = null
var _frost: ColorRect = null      # frosted glass behind menu screens (frost.gdshader)
var _current_view: Control = null
var _current_view_name := "NavBattle"

# Home widgets (built in _build_home)
var _stage_block: Control
var _action_row: Control
var _mode_tag: Label
var _twist_box: Container   # what matters for this fight: the threat and today's twists as chips (Home V4: an HFlowContainer)
var _goal_btn: Button           # the next goal, one line, one tap (Goals.next)
var _next_slot: VBoxContainer     # holds the one Next card (Unlocks.next_up, UIKit.next_card)
var _goal := {}
var _intel_btn: Button   # what the selected stage throws at you: a row of small enemy portraits (StageIntel)
var _weak_icon: TextureRect   # the element the stage is weak to, beside the tag
var _stage_btn: Button
var _map_chip: Button   # "Map" beside the stage name: the Campaign map (_make_map_chip)
var _std_btn: Button
var _elite_btn: Button
var _coin_btn: Button
var _crystal_btn: Button
var _energy_btn: Button     # power tokens (Energy)
var _tag_timer: SceneTreeTimer = null
var _frame: HomeFrame = null
var _nav_layers := {}   # tab name -> {layer name: TextureRect}
# Luna's animated nav icons (nav_icon.gd, icons/nav3) on the glass pill bar with the blue capsule:
# on in the clean look once her pictures are cut (tools/cut_nav3.gd)
const NAV_KIND := {"NavStore": "store", "NavGear": "heroes", "NavBattle": "battle", "NavModes": "modes", "NavQuests": "quests"}
var _nav3 := false
var _nav_icons := {}    # tab name -> NavIcon
var _nav_prev := ""     # the tab that was open before the last tap (its icon settles as the socket leaves)
var _nav_box: StyleBoxEmpty   # the bar's padding (its bottom grows by the phone's gesture bar)
const NAV_PAD_BOTTOM := 14
# the matte bar (navbar, 9 Dec): the names sit 4 units lower, clear of the icons (which no longer rise into a socket);
# the row gap grows by the same 4 (_setup_nav), so the bar keeps its exact height
static func _nav_pad_bottom() -> int:
	return NAV_PAD_BOTTOM - 4 if NavDock.matte() else NAV_PAD_BOTTOM

func _ready() -> void:
	get_viewport().size_changed.connect(func() -> void: _nav_inset = -1.0)
	var th := load("res://game_theme.tres")
	if th: theme = th
	# Patrol farms while the game is closed: count what it earned since last time
	var ps := Progress.read()
	Promotion.clear_ask(ps)   # a fight request whose fight never loaded is dropped (a mode page always goes straight to its fight)
	Promotion.etrial_restore(ps)   # the hero an element trial borrowed goes back on duty (written below)
	Arsenal.settle(ps)   # once per save: every hero gets his own weapons (arsenal.gd)
	Patrol.tick(ps)
	var ev_paid := Events.settle_week(ps)   # last week's event steps reached but not claimed are paid, not lost (night round 4)
	FM.touch(ps)   # THE FIRST MINUTES: a save's first meeting with this build marks it new or older, for good (first_minutes.gd)
	Unlocks.settle(ps)     # what is open is kept open for good, and an old save takes it as seen (Unlocks)
	Unlocks.baseline(ps)   # the NEW chips: what is open now counts as seen the first time (Unlocks.news)
	Progress.write(ps)
	Perf.apply_from(ps)   # performance mode and frame counter (Settings)
	var mo0 := UIKit.mo()
	if mo0 != null:
		mo0.apply_from(ps)   # REDUCE MOTION (Settings > General): with it, or Battery saver, the Home battle stands still
	Sfx.apply_from(ps)    # sound on/off
	Music.apply_from(ps)
	Music.play("menu")
	_load_save()
	# the Elite hue over the live world (hidden in Standard)
	_elite_tint = ColorRect.new()
	_elite_tint.name = "EliteTint"
	_elite_tint.color = Color(0.5, 0.15, 0.9, 0.0)
	_elite_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elite_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_elite_tint)
	move_child(_elite_tint, $AFK.get_index() + 1)
	_frame = HomeFrame.new()
	_frame.name = "HomeFrame"
	add_child(_frame)
	move_child(_frame, $Safe.get_index())
	if UIKit.CLEAN:
		_build_home_clean()
	else:
		_build_home()
	_setup_nav()
	_build_layered_nav_icons()
	UIKit.press_all($Safe)   # every Home button gets the house press (MenuAnim is gone, phase 2; Flow hooks the rest)
	_update_stage_label()
	_hide_panels()
	_fade_in_overlay()
	_setup_view_manager()
	call_deferred("_animate_nav_in")
	_on_energy_changed()   # the red dots, now that every button exists
	if not ev_paid.is_empty():
		get_tree().create_timer(1.4).timeout.connect(func():
			if is_inside_tree():
				UIKit.toast(self, "Last week's event rewards collected", UIKit.ic("event"), UIKit.GOLD, 2.4))
	# NO SHEET ON OPENING (Rudy's phone notes 2026-12-05, items 1-2): the Welcome back sheet is gone (what it listed
	# wears a red dot on Home, _refresh_dots) and What's New waits in the Home menu (a dot on the menu button while
	# unseen). A day or more away still pays its small gift (Welcome.check): granted here, flown to the counters.
	var ws := Progress.read()
	var back := Welcome.check(ws)
	WhatsNew.settle(ws)   # a new player's build is noted quietly: no dot for notes he never needed
	# NEVER TWO SHEETS IN A ROW (Rudy 2026-11-18): when a moment takes this visit,
	# a stage offer that was due is not saved up for the next one: it goes straight to
	# Store > Offers > Stage, with a red dot on the Store tab (Progress.attention)
	# (first-30-minutes review, 2026-11-30: the same when a NEW system is waiting to be announced. The
	# stage 5 offer took the visit on which the Base opens, so the Base was announced a visit late.)
	var new_waits: bool = ws.has("seen_new") and not Unlocks.fresh(ws).is_empty()
	# THE HERO THE FIRST BOSS GIVES (Heroes.boss_gift): a save already past that boss gets him here; his
	# moment takes this visit (before an offer or a new system)
	Heroes.boss_gift(ws)
	var hero_gift: bool = Heroes.boss_gift_moment(ws)
	if (new_waits or hero_gift) and StageOffers.news(ws) > 0:
		StageOffers.mark_seen(ws, StageOffers.news(ws))
		ws["stage_offer_dot"] = true
	var rz = ws.get("resume", {})   # RESUME AFTER A CRASH: a fight that never ended (battle.gd _checkpoint)
	# HOME OPENED STRAIGHT ONTO A TAB (UIKit.to_tab: a loss card's "Level up", the Forge, the Lab): the tab covers Home
	# before any moment below could show, so none is marked seen on this visit; the next plain visit shows it (night
	# round 2: the stage 10 "A NEW HERO JOINS YOU" moment was marked seen and never shown after a loss card's Level up)
	var tab_wait: bool = get_tree().root.has_meta("hub_tab") and NAV_PATHS.has(String(get_tree().root.get_meta("hub_tab")))
	# (10.l) brought here to choose the first building (FM.lead from a fight's end card or a page of its own): the
	# choice has this visit; the crash question keeps its note and asks on the next one
	var fm_forced: bool = get_tree().root.has_meta(FM.FORCE) and tab_wait
	if typeof(rz) == TYPE_DICTIONARY and not rz.is_empty() and not fm_forced:
		_moment_visit = true   # (ONE moment a visit, first-hour fixes (b): the question takes it)
		get_tree().create_timer(0.5).timeout.connect(func():
			if is_inside_tree():
				_resume_ask(rz))
		if FM.walk_due(ws):   # (review 1: "No, leave it" left this visit with no walk and nothing lit; it starts once the question is gone)
			# (10.l: dimmed from the first frame here too; the walk steps aside for the question and points once it is gone)
			_walk_start(true)
	elif FM.walk_due(ws):
		# THE FIRST MINUTES, A QUIET FIRST HOME (10.a): until the walk to the first building is done nothing else
		# competes. The walk takes this visit: no unlock moment, no stage offer, no gift or Patrol box, no guide
		# (they are not marked seen and nothing earned is lost: each comes on a later visit by its own rule).
		# (10.l) HOME IS DIMMED FROM ITS FIRST FRAME on this visit: the walk starts now and holds the page dark and
		# asleep for the 0.6 s Home takes to arrive, then points (reviewers: FIGHT could be tapped in that gap).
		_moment_visit = true
		if fm_forced:
			get_tree().create_timer(0.6).timeout.connect(_walk_start)   # (the Base page is opening over Home: nothing to dim)
		else:
			_walk_start(true)
	elif tab_wait:
		pass
	elif hero_gift:
		_moment_visit = true
		Heroes.boss_gift_seen(ws)
		get_tree().create_timer(0.6).timeout.connect(func():
			if is_inside_tree() and _current_view == null and not _popup_open():
				_hero_gift_moment())
	elif StageOffers.news(ws) > 0:   # (real money only: nothing while it is not on sale, StageOffers.on)
		# a STAGE OFFER opened by the stage just cleared (StageOffers): shown once; it then waits in
		# Store > Offers > Stage
		var so := StageOffers.news(ws)
		StageOffers.mark_seen(ws, so)
		_moment_visit = true   # (the offer takes the visit; what is new waits for the next one: never chained, first-hour fixes (b))
		get_tree().create_timer(0.6).timeout.connect(func():
			if is_inside_tree() and _current_view == null and not _popup_open():
				var off := StageOffers.offer(so)
				Moment.show(self, {"title": String(off.name), "text": "Worth %s crystals, yours for %s. It stays in the Store if you pass." % [UIKit.num(int(off.was)), String(off.price)],
					"tex": UIKit.ic("chest2_e_closed", "ic_pack"), "col": UIKit.GOLD, "chip": "STAGE %d CLEARED" % so, "go_text": "SHOW ME",
					"go": func():
						get_tree().root.set_meta("store_tab", 1)
						get_tree().root.set_meta("offers_tab", 3)
						_on_nav_tap("NavStore", "res://store.tscn")}))
	else:
		get_tree().create_timer(0.7).timeout.connect(_announce_new)   # NEW: a system opened since the last visit (Unlocks)
	# ONE WRITE for everything this visit changed above (the come-back gift, the hero gift, the stage
	# offer): it wrote the save up to five times in this frame; nothing in between reads it (night round 6)
	Progress.write(ws)
	if not back.is_empty():
		_gift_hold = Dictionary(back.gift)   # (the counters keep showing the wallet without it until it flies in)
		_back_gift(_gift_hold)
	call_deferred("_home_tips")   # the map guide on a quiet visit
	call_deferred("_fuel_pending")   # Fuel earned since the last visit (a pilot level up, a quest, the Daily pack) flies to its counter
	# a page left for another scene asked to come back to one of Home's tabs (UIKit.to_tab: the Forge, the Lab)
	var tr0 := get_tree().root
	if tr0.has_meta("hub_tab"):
		var want := String(tr0.get_meta("hub_tab"))
		tr0.remove_meta("hub_tab")
		if NAV_PATHS.has(want):
			get_tree().create_timer(0.05).timeout.connect(func():
				if is_inside_tree():
					_on_nav_tap(want, String(NAV_PATHS[want])))
	get_tree().create_timer(1.0).timeout.connect(_warm_pages)
	# THE TWO BOXES ON OPENING (pn_home, Rudy's notes 19-20: today's daily gift, a full Patrol store), on a quiet visit
	# only: after the moments above have had their turn, and never on a visit one of them took (_boxes_start)
	if not tab_wait:
		get_tree().create_timer(BOX_WAIT).timeout.connect(_boxes_start)

const FROST := preload("res://frost.gdshader")   # the frosted glass behind menu screens (kept for the run: compiled once, night round 6)

# PAGES LOADED AHEAD (2026-12-01, Rudy on dev408: "very janky and stuttery in the menus"). Measured
# (tools/dev/menu_probe.gd): the first tap on Heroes froze the screen 1.5 s on this PC while gear.tscn and
# everything it uses were read from disk, on a phone several seconds. Home now reads the pages its buttons
# open in the background, one after the other, a second after it shows; a tap then only builds the page.
# Kept in a static so they stay loaded when Home is rebuilt (coming back from a fight or a page).
const WARM := ["res://gear.tscn", "res://quests.tscn", "res://store.tscn", "res://modes.tscn", "res://stage_map.tscn",
	"res://research_page.tscn", "res://season_page.tscn", "res://settings.tscn",
	"res://run_map.tscn", "res://forge.tscn", "res://star_chart.tscn", "res://patrol_page.tscn"]   # (run_map, forge, star_chart: night round 6, their first open was 140-260 ms; patrol_page 2026-12-07)
static var _packed := {}   # path -> PackedScene

func _warm_pages() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# THE "merge_chamber.png" PARSE ERROR (2026-12-02, REVIEW-crafting-elements.md): a capture (--write-movie with
	# --quit-after) quits while this warm-up is still loading gear.tscn on a thread; the engine tears its resources
	# down under the load and the FIRST preload it meets fails to parse (merge_chamber.png in gear.gd; with that one
	# made a plain load the error moved on to the fonts). Nothing was broken in the files. The pictures of a capture
	# need no warm-up, so it is skipped while a movie is written.
	if Engine.get_write_movie_path() != "":
		return
	for path in WARM:
		await _load_page(path)
		if not is_inside_tree():
			return

# ONE PAGE READ FROM DISK ON A THREAD, picked up when it is there (the warm-up above, and a bar tap on a page that
# is not read yet: _on_nav_tap). 10 Dec, Rudy on dev485: "sometimes ... a short freeze". Measured (tools/dev/
# tap_storm.gd FIRST): Heroes tapped a third of a second after Home showed froze the screen 2.4 s on this PC (the
# tap read gear.tscn on the main thread, while the warm-up was still at it); now the tap waits for the thread, frame
# by frame, the screen alive and the tapped icon lit. Two callers may wait for the same page: the first to see it
# loaded picks it up, the other finds it in _packed.
static var _loading := {}   # path -> true: asked for on a thread, not picked up yet

func _load_page(path: String) -> void:
	if _packed.has(path):
		return
	if not _loading.has(path):
		if ResourceLoader.load_threaded_request(path) != OK:
			return
		_loading[path] = true
	while _loading.has(path) and not _packed.has(path):
		var st := ResourceLoader.load_threaded_get_status(path)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
			if not is_inside_tree():
				return   # (Home was replaced: the next Home goes on waiting for the same load)
			continue
		_loading.erase(path)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var p = ResourceLoader.load_threaded_get(path)
			if p is PackedScene:
				_packed[path] = p

# may a bar tap wait for its page on a thread? (not without a window, not while a capture writes a movie: see above)
static func _page_waits(path: String) -> bool:
	return path != "" and not _packed.has(path) and DisplayServer.get_name() != "headless" and Engine.get_write_movie_path() == ""

static func packed(path: String) -> PackedScene:
	if _packed.has(path):
		return _packed[path]
	var p = load(path)
	if p is PackedScene:
		_packed[path] = p
	return p

func _load_save() -> void:
	if SaveIO.exists():
		var data = SaveIO.read()
		if typeof(data) == TYPE_DICTIONARY:
			coins = int(data.get("coins", 0))
			crystals = int(data.get("crystals", 0))
			best_score = int(data.get("best_score", 0))
			best_kills = int(data.get("best_kills", 0))
			DevTools.on = bool(data.get("dev_mode", false))   # before the gates below (dev mode opens every stage)
			stage_unlocked = StageData.stage_top(data)
			elite_stage_unlocked = StageData.elite_top(data)   # the Elite ladder, never past your Standard progress (dev168)
			stage = clampi(int(data.get("selected_stage", 1)), 1, elite_stage_unlocked if bool(data.get("selected_elite", false)) else stage_unlocked)
			mode = "Elite" if bool(data.get("selected_elite", false)) else "Normal"
			for k in [["Normal", "stage_std"], ["Elite", "stage_elite"]]:
				if data.has(String(k[1])):
					_stage_of[String(k[0])] = int(data[String(k[1])])
			_stage_of[mode] = stage   # the live pick of this ladder (battle and the Campaign trail move selected_stage) beats an older stage_std / stage_elite
			pilot_xp = int(data.get("pilot_xp", 0))
			level = Turrets.pilot_level(pilot_xp)
			elite_unlocked = Unlocks.open(data, "elite")   # (was pilot Lv.10 while Modes said stage 25: one gate, Unlocks, 2026-12-02)
			if not elite_unlocked and mode == "Elite":   # (a save that picked Elite under the old pilot-level gate)
				mode = "Normal"
				stage = clampi(int(data.get("selected_stage", 1)), 1, stage_unlocked)
				data["selected_elite"] = false   # written back now: PLAY reads the save (battle.gd _load), not this page
				data["selected_stage"] = stage
				SaveIO.write(data)

# ---------------------------------------------------------------- styles

func _glass(radius: float, line: Color = GLASS_LINE, fill: Color = GLASS_FILL, shrink: float = 0.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_border_width_all(1)
	s.border_color = line
	s.set_corner_radius_all(int(radius))
	s.anti_aliasing = true
	# Negative expand = the drawn shape is smaller than the tappable area.
	s.expand_margin_left = -shrink
	s.expand_margin_right = -shrink
	s.expand_margin_top = -shrink
	s.expand_margin_bottom = -shrink
	return s

func _style_button(b: Button, normal: StyleBoxFlat, pressed: StyleBoxFlat) -> void:
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _icon_button(node_name: String, icon_name: String, tap: float, drawn: float, icon_px: int, line: Color = GLASS_LINE) -> Button:
	# A round glass button: `tap` px to touch, `drawn` px to look at.
	var b := Button.new()
	b.name = node_name
	b.custom_minimum_size = Vector2(tap, tap)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var lic: Texture2D = UIKit.ic({"ui_coin": "ic_coin", "ui_crystal": "ic_crystal", "ui_energy": "ic_energy"}.get(icon_name, ""))
	b.icon = lic if lic != null else Icons.get_icon(icon_name)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", icon_px)
	var inset := (tap - drawn) / 2.0
	_style_button(b, _glass(drawn / 2.0, line, GLASS_FILL, inset),
		_glass(drawn / 2.0, CYAN, Color(CYAN, 0.25), inset))
	return b

func _add_dot(b: Control) -> void:
	UIKit.dot(b, true)

# "Pilot 7" with a thin XP bar under it (cyan to purple) toward the next level.
func _pilot_block() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hsave := Progress.read()
	var hid := Heroes.selected(Heroes.read(hsave))   # the hero on duty and his element (heroes, dev172)
	var name_l := _small_label("%s  ·  %s" % [Heroes.ROSTER[hid].name, Heroes.element_name(Heroes.element_of(hid))], 14, Color.WHITE)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(name_l)
	# XP into this level (the ring round the profile button shows the same)
	var lo := Turrets.xp_for_level(level)
	var hi := Turrets.xp_for_level(level + 1)
	var xp_l := _small_label("%d / %d XP" % [pilot_xp - lo, hi - lo], 10, MUTED)
	xp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(xp_l)
	return v

# The level ring (Rudy): a thin ring round the profile button fills as pilot XP grows,
# cyan to purple; a small badge in its corner shows the level. Full ring = next level.
func _xp_ring(b: Button) -> void:
	var lo := Turrets.xp_for_level(level)
	var hi := Turrets.xp_for_level(level + 1)
	var f := clampf(float(pilot_xp - lo) / maxf(float(hi - lo), 1.0), 0.0, 1.0)
	var ring := Control.new()
	ring.name = "XpRing"
	ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.draw.connect(func():
		var c := ring.size * 0.5
		var r := minf(minf(c.x, c.y), 22.0) - 1.5   # (round the drawn face: the button's finger area is bigger, TAP_MIN)
		# (Home V4, tokens: the empty ring is the bar track, the filled part selection blue as every level bar since the
		# token pass; it was cyan running to purple)
		ring.draw_arc(c, r, 0.0, TAU, 48, UIKit.T_TRACK, 2.5, true)
		if f > 0.0:
			# from the top, clockwise
			ring.draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * f, maxi(3, int(48 * f)), UIKit.T_SELECT, 2.5, true)
		# level badge, bottom-right
		var bc := c + Vector2(r * 0.72, r * 0.72)
		var txt := str(level)
		# (level 100+ since the cap at 60 went, REVIEW-smalls.md: three digits ran over the old 9.5 circle)
		var br := 8.0 if txt.length() < 2 else (9.5 if txt.length() < 3 else 11.0)
		ring.draw_circle(bc, br, UIKit.T_BG)
		ring.draw_arc(bc, br, 0.0, TAU, 24, UIKit.T_BORDER, 1.2, true)
		var font := ring.get_theme_default_font()
		var fs := 10 if txt.length() < 3 else 9
		var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		ring.draw_string(font, bc + Vector2(-w * 0.5, fs * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UIKit.T_TEXT))
	b.add_child(ring)

# THE RANK WON as a small badge on the profile's bottom-left (the level sits bottom-right): Ranks, SETTLED-2026-12-07.md
func _rank_badge(b: Button) -> void:
	var r := Promotion.rank(Progress.read())
	if r <= 0:
		return
	var tr := TextureRect.new()
	tr.name = "RankBadge"
	tr.texture = Promotion.insignia(r - 1)
	tr.modulate = Promotion.insignia_tint(r - 1)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	tr.offset_left = -4.0
	tr.offset_right = 14.0
	tr.offset_top = -16.0
	tr.offset_bottom = 2.0
	b.add_child(tr)

func _small_label(text: String, size_px: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _rail_item(def: Dictionary) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", -2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b := _icon_button(def.id, def.icon, 58.0, 50.0, 44, Color(0, 0, 0, 0))
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	box.add_child(b)
	_frame.add_dock(b, 2, Vector2(-5, -5))   # a glass tile behind it
	if def.dot:
		_add_dot(b)
	_dot_btns[def.id] = b   # red dots follow Progress.attention (_refresh_dots)
	if def.id in LABELED:
		box.add_child(_small_label(def.label, 12, MUTED))
	if def.has("go"):
		b.pressed.connect(_rail_go.bind(def))
	else:
		b.pressed.connect(func(): _side_popup(def.title, def.body))
	return box

# a rail button's page: its "go" (Gifts: the Store tab that holds what is waiting, gifts_go)
func _rail_go(def: Dictionary) -> void:
	var go: Array = gifts_go(Progress.read()) if String(def.id) == "GiftsButton" else Array(def.go)
	get_tree().root.set_meta(String(go[1]), int(go[2]))
	if go.size() >= 5:
		get_tree().root.set_meta(String(go[3]), int(go[4]))
	_on_nav_tap(String(go[0]), String(NAV_PATHS[String(go[0])]))

# THE CALENDAR ONLY WHILE IT HOLDS SOMETHING (2026-12-02 sweep): Daily (not built on Home) while a daily mission waits
# to be claimed. Gifts was the same until 8 Dec; it is a fixed shortcut now (A8 row 5), shown from its stage on, its red
# dot while the Store has a gift waiting (the daily gift, the 30-day track, the free spin, a new stage offer). `at` = Progress.attention
static func rail_claim(id: String, s: Dictionary, at: Dictionary = {}) -> bool:
	if at.is_empty():
		at = Progress.attention(s)
	match id:
		"DailyButton":
			var q: Array = at.get("quests_tabs", [])
			return not q.is_empty() and bool(q[0])
		"GiftsButton":   # (from its stage of the first-hour ladder, Unlocks "gifts"; never in the quiet first fights)
			# A FIXED SHORTCUT (DESIGN-DECISIONS.md A8 row 5, 8 Dec): once open it stays in its place, a gift waiting or
			# not; the red dot says when the Store holds one (home_marks). It used to come and go with the gift.
			return Unlocks.open(s, "gifts") and not quiet_home(s)
	return true

# where Gifts leads: [nav tab, meta, value (, meta, value)]. The daily gift and the 30-day track head the Store
# tab; the free spin is under Supplies > Today (LONGEVITY-MAP.md item 7; it was under Offers), a new stage offer
# under Offers > Stage. (It used to open Offers whatever was waiting, and the daily gift is not there.)
static func gifts_go(s: Dictionary) -> Array:
	if bool(Progress.attend(s).claimable) or Monthly.waiting(s):
		return ["NavStore", "store_tab", 0]
	if bool(s.get("stage_offer_dot", false)) and StageOffers.on() and not Spin.free_ready(s):
		return ["NavStore", "store_tab", 1, "offers_tab", 3]
	return ["NavStore", "store_tab", 2]

# the small word at the foot of a side-column button: the same tag as the Lab's (research_badge.gd)
func _foot_tag(b: Control, word: String) -> void:
	var tb := PanelContainer.new()
	tb.name = "FootTag"
	tb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UIKit.box(Color(UIKit.T_PANEL, 0.96), UIKit.T_BORDER, 7, 1)   # (tokens, as the Lab's own tag: research_badge.gd)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	tb.add_theme_stylebox_override("panel", sb)
	tb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	tb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tb.grow_vertical = Control.GROW_DIRECTION_BEGIN
	tb.offset_bottom = 5.0
	var wl := UIKit.title(word.to_upper(), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	wl.name = "Word"
	tb.add_child(wl)
	b.add_child(tb)
	if UIKit.CLEAN and not SHORTCUT_PLAQUE:
		plain_tag(tb, wl)

# H4 (DESIGN-DECISIONS.md 0.1, approved 8 Dec): THE SHORTCUT WORDS WITHOUT THEIR DARK PLAQUES. The word (RECRUIT, LAB or
# its time, GIFTS) stands just under its round button, in the primary text colour, with no box behind it.
# SHORTCUT_SHADOW = a soft text shadow under the word (the row's fallback where a planet is too bright behind it: never
# a plaque). SHORTCUT_PLAQUE = true brings the plaques back (one switch to revert).
const SHORTCUT_PLAQUE := false
const SHORTCUT_SHADOW := true   # (on: over the Hive planet's bright green rim and the pale Crystal one the bare words were weak, and bugs fly behind them: checked on all six planets, REVIEW-homefix.md)
const SHORTCUT_WORD_DROP := 13.0   # the word's foot under the button's foot (with its plaque it was 5: half over the button)
static func plain_tag(tb: PanelContainer, wl: Label) -> void:
	var e := StyleBoxEmpty.new()
	e.content_margin_left = 2
	e.content_margin_right = 2
	tb.add_theme_stylebox_override("panel", e)
	tb.offset_bottom = SHORTCUT_WORD_DROP
	wl.add_theme_color_override("font_color", UIKit.T_TEXT)
	if SHORTCUT_SHADOW:
		wl.add_theme_color_override("font_shadow_color", Color(UIKit.T_BG, 0.85))
		wl.add_theme_constant_override("shadow_offset_x", 0)
		wl.add_theme_constant_override("shadow_offset_y", 1)
		wl.add_theme_constant_override("shadow_outline_size", 5)

# ------------------------------------------------------------- Home build

func _build_home() -> void:
	var home: Control = $Safe/Home
	# ---- top bar: profile, currencies, menu ----
	var top := HBoxContainer.new()
	top.name = "TopBar"
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 10.0
	top.offset_right = -8.0
	top.offset_top = 4.0
	home.add_child(top)
	# Left dock group: profile + currencies sit in one tab attached to the left edge
	var dockL := HBoxContainer.new()
	dockL.name = "TopDock"
	dockL.add_theme_constant_override("separation", 6)
	dockL.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(dockL)
	var profile := _icon_button("ProfileButton", "profile", 44.0, 38.0, 30, Color(PURPLE, 0.0))   # the XP ring is its outline
	profile.pressed.connect(func():
		# a real profile card (dev140): level, XP, how far you are, lifetime numbers
		var sv := Progress.read()
		_side_popup("%s  ·  LEVEL %d" % [Promotion.rank_name(sv).to_upper(), level], "Rank %d of %d\n%s\n%d / %d XP to level %d\nHighest stage %d of %d  ·  %d stars\nBugs destroyed %d  ·  bosses %d\nStages cleared %d  ·  %.1f hours in battle" % [
			Promotion.rank(sv), Promotion.RANKS.size(), Promotion.bonus_text(Promotion.rank(sv)),
			pilot_xp - Turrets.xp_for_level(level), Turrets.xp_for_level(level + 1) - Turrets.xp_for_level(level), level + 1,
			clampi(int(sv.get("stage_unlocked", 1)) - 1, 0, StageData.MAX_STAGE), StageData.MAX_STAGE, int(Progress.stat(sv, "stars")),
			int(Progress.stat(sv, "kills")), int(Progress.stat(sv, "bosses")), int(Progress.stat(sv, "stages")), Progress.stat(sv, "hours")],
			[["Milestones", func():
				get_tree().root.set_meta("quests_tab", 2)
				_on_nav_tap("NavQuests", NAV_PATHS["NavQuests"])]]))
	_xp_ring(profile)   # the level ring and badge
	dockL.add_child(profile)
	dockL.add_child(_pilot_block())
	_coin_btn = _pill_button("CoinButton", "ui_coin", _fmt(coins))
	_coin_btn.pressed.connect(func(): _side_popup("COINS", "Coins: earned by defeating enemies.\nYou keep them between runs."))
	dockL.add_child(_coin_btn)
	_crystal_btn = _pill_button("CrystalButton", "ui_crystal", _fmt(crystals))
	_crystal_btn.pressed.connect(func(): _side_popup("CRYSTALS", "Premium currency. Earned from quests, milestones, the daily gift, bounties and supply pods.", [["Open the Store", func():
		get_tree().root.set_meta("store_tab", 4)   # Store > Crystals (an old number: store.gd OLD_TAB)
		_on_nav_tap("NavStore", NAV_PATHS["NavStore"])]]))
	dockL.add_child(_crystal_btn)
	# power tokens: playing a stage and a Patrol fill cost them (Energy)
	_energy_btn = _pill_button("EnergyButton", "ui_energy", "")
	_energy_btn.pressed.connect(func(): _side_popup(Energy.WORD.to_upper(), "A stage: %d  ·  stages 1-%d free  ·  Elite: %d\nPatrol fill: %d / %d\n+1 every 6 min, up to %d" % [Energy.STAGE_COST, Energy.FREE_STAGES, Energy.ELITE_COST, int(Energy.PATROL_FILL[0]), int(Energy.PATROL_FILL[1]), Energy.MAX]))
	dockL.add_child(_energy_btn)
	_on_energy_changed()
	var et := Timer.new()
	et.wait_time = 2.0
	et.autostart = true
	et.timeout.connect(_on_power_tick)
	add_child(et)
	var open := _icon_button("OpenCurrencyButton", "plus", 36.0, 26.0, 14, Color(CYAN, 0.4))
	open.pressed.connect(func(): _on_nav_tap("NavStore", "res://store.tscn"))   # + opens the Store (coins, crystals)
	dockL.add_child(open)
	_frame.add_dock(top, 0, Vector2(0, 4))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	var menu := _icon_button("MenuButton", "menu", 44.0, 32.0, 16)
	menu.pressed.connect(func(): _side_popup("MENU", "Build %s" % BuildInfo.BUILD, [["Settings", func(): _smooth_change_scene("res://settings.tscn")]]))
	top.add_child(menu)

	# ---- stage block: mode tag, stage name with arrows, Standard / Elite ----
	var sb := VBoxContainer.new()
	sb.name = "StageBlock"
	sb.add_theme_constant_override("separation", 0)
	sb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb.alignment = BoxContainer.ALIGNMENT_CENTER
	sb.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	sb.offset_top = 60.0
	home.add_child(sb)
	_stage_block = sb
	var tag_row := HBoxContainer.new()   # the mode tag with the weakness element icon after it (dev189)
	tag_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tag_row.add_theme_constant_override("separation", 4)
	tag_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_tag = _small_label("STANDARD 1", 13, CYAN)
	tag_row.add_child(_mode_tag)
	_weak_icon = TextureRect.new()
	_weak_icon.custom_minimum_size = Vector2(16, 16)
	_weak_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weak_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_weak_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_row.add_child(_weak_icon)
	sb.add_child(tag_row)
	var name_row := HBoxContainer.new()
	name_row.alignment = BoxContainer.ALIGNMENT_CENTER
	name_row.add_theme_constant_override("separation", 4)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb.add_child(name_row)
	var prev := _arrow_button("PrevButton", "chev_l")
	prev.pressed.connect(func(): _change_stage(-1))
	name_row.add_child(prev)
	_stage_btn = Button.new()
	_stage_btn.name = "StageNameButton"
	_stage_btn.flat = true
	_stage_btn.custom_minimum_size = Vector2(210, 42)
	_stage_btn.add_theme_font_size_override("font_size", 22)
	_stage_btn.add_theme_font_override("font", load("res://fonts/Orbitron-Variable.ttf"))
	_stage_btn.add_theme_color_override("font_color", Color.WHITE)
	_stage_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	_stage_btn.add_theme_color_override("font_pressed_color", CYAN)
	for st in ["normal", "hover", "pressed", "focus"]:
		_stage_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_stage_btn.pressed.connect(func(): _smooth_change_scene("res://stage_map.tscn"))   # the stage map trail
	name_row.add_child(_stage_btn)
	var next := _arrow_button("NextButton", "chev_r")
	next.pressed.connect(func(): _change_stage(1))
	name_row.add_child(next)
	var toggle := PanelContainer.new()
	toggle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	toggle.add_theme_stylebox_override("panel", _glass(15.0))
	var seg := HBoxContainer.new()
	seg.add_theme_constant_override("separation", 0)
	toggle.add_child(seg)
	_std_btn = _segment_button("NormalButton", "Standard")
	_std_btn.pressed.connect(func(): _set_mode("Normal"))
	seg.add_child(_std_btn)
	_elite_btn = _segment_button("EliteButton", "Elite")
	_elite_btn.pressed.connect(func(): _set_mode("Elite"))
	seg.add_child(_elite_btn)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb.add_child(gap)
	sb.add_child(toggle)

	# ---- side rails (events, offers, daily rewards) ----
	var left := VBoxContainer.new()
	left.name = "LeftRail"
	left.add_theme_constant_override("separation", 12)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.set_anchors_preset(Control.PRESET_TOP_LEFT)
	left.offset_top = 124.0
	left.offset_left = 8.0
	home.add_child(left)
	for d in LEFT_RAIL:
		if not d.get("hidden", false):
			left.add_child(_rail_item(d))
	var right := VBoxContainer.new()
	right.name = "RightRail"
	right.add_theme_constant_override("separation", 12)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.offset_top = 124.0
	right.offset_right = -8.0
	home.add_child(right)
	for d in RIGHT_RAIL:
		if not d.get("hidden", false):
			right.add_child(_rail_item(d))

	# ---- bottom row: START centred, Chest and Patrol docked to the screen edges ----
	var row := Control.new()
	row.name = "ActionRow"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	row.custom_minimum_size = Vector2(0, 8)
	row.offset_top = -8.0
	home.add_child(row)
	_action_row = row
	var chest := _action_item("ChestButton", "chest_closed", "Pod", func():
		_chest_popup())
	chest.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	chest.grow_horizontal = Control.GROW_DIRECTION_END
	chest.grow_vertical = Control.GROW_DIRECTION_BOTH
	chest.offset_left = 2.0
	chest.offset_top = -159.0
	chest.offset_bottom = -159.0
	row.add_child(chest)
	# (no START button here since dev107: on Home the gold Battle tab IS the Play button)
	if Unlocks.open(Progress.read(), "patrol"):   # Patrol appears after stage 6 (Unlocks)
		var patrol := _action_item("PatrolButton", "patrol", "Patrol", _patrol_open)   # offline farming (Patrol)
		patrol.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		patrol.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		patrol.grow_vertical = Control.GROW_DIRECTION_BOTH
		patrol.offset_right = -2.0
		patrol.offset_top = -159.0
		patrol.offset_bottom = -159.0
		row.add_child(patrol)

# ---- HOME V4 (PAGE-SPECS.md 1.12, ChatGPT's written specification; DESIGN-DECISIONS.md row 10, APPROVED by Rudy 8 Dec) ----
# Top to bottom, one column inside 16-unit margins (the spec's numbers are starting targets; content, scaling and
# accessibility win):
#   02 TOP BAR (about 76 from the top of the screen): the profile left (face, XP ring, level, rank badge), the three
#      currencies in FIXED slots with no box round each (Fuel, coins, crystals: a slot keeps its place while Fuel is not
#      in use yet), the menu top-right.
#   the EVENT SLOT: the slim live-event strip goes here (set_event_strip); empty, it takes no room. Its height is part
#      of the layout, so the world shrinks by it and nothing else moves.
#   01 THE WORLD: the planet at the top and the calm battle (afk_wallpaper.gd) in a zone of its own that takes ALL the
#      spare height (tall screens give it to the world, never to panels or gaps). The three shortcuts (Recruit Beacon,
#      Research Lab, Gifts: DESIGN-DECISIONS.md A8 row 5) stand in fixed slots at its top-right; a slot not open yet
#      stays empty and the world shows through it.
#   03 THE MISSION CARD (content-driven height): where am I going (the stage, its planet, the stage arrows, Map, the
#      next unlock), what am I facing (Enemies: the Strip / Portraits test switch still works; the element chip),
#      what matters for this fight (threat and today's twists as chips), what am I working toward (the goal line);
#      Standard / Elite inside it.
#   04 OPERATIONS: Patrol and the Supply Pod, two cards of one design, equal width and height, side by side: small
#      windows onto their activities with Luna's drone and pod pictures large on them. Dark second rank, never gold.
#   05 FIGHT: the one gold action, 64 high, its Fuel cost on it, in the same place in every state.
#   06 the existing bottom bar.
# A short screen cuts decoration first (smaller gaps, shorter operations cards: _fit_v4), then compacts the mission
# card (the threat and twist chips join the Enemies row when they fit); text and touch targets never shrink. If it
# still does not fit, the middle (world, mission, operations) scrolls; the top bar, FIGHT and the bottom bar stay.
# The same node names as before (TopBar, StageBlock, NameBlock, NameRow, MapChip, IntelButton, GoalButton, ChestButton,
# PatrolButton, GiftsButton, ResearchButton, BeaconButton, ActionRow, PlayButton, MainWord ...), so dots, tours, the
# chest's opening and every check still find them. REVIEW-homev4.md lists every item that moved.
const V4_MARGIN := 16.0          # the outer margins (Safe has 12 of them: the column adds the rest)
const V4_GAP := 12.0             # the standard spacing
const V4_GAP_SHORT := 8.0        # ... on a short screen (decoration is cut first)
const V4_TOP_H := 60.0           # the top bar's row (with Safe's own top margin and the spacer: about 76)
const V4_RADIUS := 12            # card corners (spec 10-12)
const V4_OPS_H := 96.0           # the two operations cards
const V4_OPS_H_SHORT := 80.0     # ... on a short screen
const V4_FIGHT_H := 64.0         # FIGHT (spec: 64 preferred)
const V4_WORLD_MIN := 140.0      # the world is never squeezed under this: below it the middle scrolls
const V4_SHORT_H := 880.0        # a screen shorter than this is "short" (480 x 800 is)
const V4_CUR_W := 100.0          # one currency's fixed slot
const V4_SLOT := Vector2(58, 64) # one shortcut's fixed slot (its button 54 round + the word at its foot)
const THREAT_MAX := 3            # threat chips on the mission card at most (H2; StageIntel.MAX_TAGS is 3 too)
const THREAT_WITH_TWISTS := 2    # ... and beside today's twists (as before H2), so the chips keep to one line
const V4_PAD := 4.0              # the column's own side margin (Safe 12 + this = V4_MARGIN)

var _world_zone: Control = null      # 01: the world's zone (the far fight stands in it: AfkWallpaper.set_world)
var _mid_scroll: KineticScroll = null
var _mid_col: VBoxContainer = null
var _event_slot: VBoxContainer = null
var _shortcuts: HBoxContainer = null
var _mission: PanelContainer = null
var _ops_row: HBoxContainer = null
var _face_row: HBoxContainer = null
var _goal_row: HFlowContainer = null   # (a flow: a goal too long to stand beside Standard / Elite drops to its own line, never past the card)
var _toggle: Control = null
var _arrows: Array[Button] = []
var _el_btn: Button = null           # the element chip (its icon, and "Strong here" when the hero on duty is strong here)
var _weak_word: Label = null
var _ops_status := {}                # card button name -> its status Label
var _gaps: Array[Control] = []       # the spacers that shrink on a short screen
var _fit_h := -1.0                   # the screen height _fit_v4 last laid out for
var _top_bar_node: Control = null
var _short := false

func _build_home_clean() -> void:
	var home: Control = $Safe/Home
	var hs := Progress.read()
	var colm := VBoxContainer.new()
	colm.name = "HomeColumn"
	colm.add_theme_constant_override("separation", 0)
	colm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colm.set_anchors_preset(Control.PRESET_FULL_RECT)
	home.add_child(colm)
	# 02 THE TOP BAR
	colm.add_child(_v4_space(6.0, false))
	var top := _top_bar_v4(hs)
	colm.add_child(_v4_pad(top))
	colm.add_child(_v4_space(6.0, false))
	_frame.add_dock(top, 0, Vector2(0, 4))   # the soft shade behind the top bar (no box round anything)
	var et := Timer.new()
	et.wait_time = 2.0
	et.autostart = true
	et.timeout.connect(_on_power_tick)
	add_child(et)
	# the EVENT SLOT (the slim live-event strip; empty = no room taken)
	_event_slot = VBoxContainer.new()
	_event_slot.name = "EventSlot"
	_event_slot.add_theme_constant_override("separation", 0)
	_event_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_slot.visible = false
	colm.add_child(_v4_pad(_event_slot))
	# THE MIDDLE: the world, the mission card, the operations; it scrolls only when it cannot fit
	_mid_scroll = KineticScroll.new()
	_mid_scroll.name = "HomeMiddle"
	_mid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colm.add_child(_mid_scroll)
	var mid_pad := MarginContainer.new()
	mid_pad.name = "MiddlePad"
	mid_pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_pad.add_theme_constant_override("margin_left", int(V4_PAD))
	mid_pad.add_theme_constant_override("margin_right", int(V4_PAD))
	_mid_col = VBoxContainer.new()
	_mid_col.name = "MiddleColumn"
	_mid_col.add_theme_constant_override("separation", 0)
	_mid_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mid_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_pad.add_child(_mid_col)
	_mid_scroll.set_content(mid_pad)
	# 01 THE WORLD (it takes every spare unit) and the three shortcuts at its top-right
	_world_zone = Control.new()
	_world_zone.name = "WorldZone"
	_world_zone.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_world_zone.custom_minimum_size = Vector2(0, V4_WORLD_MIN)
	_world_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mid_col.add_child(_world_zone)
	_world_zone.add_child(_shortcuts_v4(hs))
	# 03 THE MISSION CARD
	_mission = _mission_card_v4(hs)
	_mid_col.add_child(_mission)
	_mid_col.add_child(_v4_space(V4_GAP, true))
	# 04 THE OPERATIONS
	_ops_row = _ops_row_v4(hs)
	_mid_col.add_child(_ops_row)
	var ops_gap := _v4_space(V4_GAP, true)
	ops_gap.visible = _ops_row.visible   # (H1: no operations card open yet = no row and no second gap; the world takes the room)
	_mid_col.add_child(ops_gap)
	# 05 FIGHT (outside the scroll: it never moves)
	var row := VBoxContainer.new()
	row.name = "ActionRow"
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_row = row
	var play := _play_button()
	row.add_child(play)
	colm.add_child(_v4_pad(row))
	# A BUTTON THAT HAS JUST APPEARED (2026-12-02): it pops in once and wears NEW until it is tapped (Unlocks.news)
	# (the Season Pass's NEW is the Store's now: store.gd _new_here("season"))
	var fresh_home := Unlocks.news(hs, "home", Unlocks.open_home(hs))
	for pair in [["patrol", "PatrolButton"], ["research", "ResearchButton"]]:
		var hb := home.find_child(String(pair[1]), true, false) as Control
		if hb == null or not hb.visible or not fresh_home.has(String(pair[0])):
			continue
		UIKit.pin_new(hb, Vector2(-8, -4))
		if Unlocks.first_sight("home", String(pair[0])):
			UIKit.pop_new(hb, 0.6)
		var hid := String(pair[0])
		# NEW CHIPS EXPIRE AFTER ONE VISIT (FIRST-HOUR FIXES (a): PATROL NEW stood from stage 4 to 15): seen now, gone next visit
		Unlocks.opened(hs, "home", hid)
		(hb as BaseButton).pressed.connect(func(): UIKit.unpin_new(hb))
	_paint_ops(hs)
	_tap_pass(home)   # every Home control at least TAP_MIN to the finger (A8 row 4)
	_fit_v4(true)

# a spacer of `h` (shrinks to V4_GAP_SHORT on a short screen when `gap`)
func _v4_space(h: float, gap: bool) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if gap:
		c.name = "Gap"
		_gaps.append(c)
	return c

# the column's side margin round one row (the middle has its own: MiddlePad)
func _v4_pad(c: Control) -> MarginContainer:
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", int(V4_PAD))
	m.add_theme_constant_override("margin_right", int(V4_PAD))
	m.add_child(c)
	c.visibility_changed.connect(func(): m.visible = c.visible)
	m.visible = c.visible
	return m

# SHORT SCREENS (spec 1.12): decoration goes first (the gaps 12 -> 8, the operations cards 96 -> 80), then the mission
# card compacts (its threat and twist chips join the Enemies row when they fit). Text and touch targets never shrink.
# Called on a new screen height (and once at build).
func _fit_v4(force: bool = false) -> void:
	if _mission == null:
		return
	var h := get_viewport_rect().size.y
	if not force and absf(h - _fit_h) < 0.5:
		return
	_fit_h = h
	_short = h < V4_SHORT_H
	for g in _gaps:
		if is_instance_valid(g):
			g.custom_minimum_size.y = V4_GAP_SHORT if _short else V4_GAP
	if _ops_row != null:
		for c in _ops_row.get_children():
			(c as Control).custom_minimum_size.y = V4_OPS_H_SHORT if _short else V4_OPS_H
		for b in [_find_button(_ops_row, "PatrolButton"), _find_button(_ops_row, "ChestButton")]:
			if b != null:
				_ops_art(b)
	_paint_twist(0 if mode == "Elite" else Heat.for_fight(Progress.read(), stage))

# ---------------------------------------------------------------- 02 the top bar
func _top_bar_v4(hs: Dictionary) -> HBoxContainer:
	var top := HBoxContainer.new()
	top.name = "TopBar"
	top.add_theme_constant_override("separation", 6)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.custom_minimum_size = Vector2(0, V4_TOP_H)
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	var profile := _icon_button("ProfileButton", "profile", 44.0, 42.0, 34, Color(GLASS_LINE, 0.0))
	profile.icon = _hero_face()
	profile.pressed.connect(_profile_popup)
	_xp_ring(profile)
	_rank_badge(profile)
	top.add_child(profile)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	# the three currencies, each in its FIXED slot (Fuel's stays while Fuel is not in use: fuel_shown)
	_energy_btn = _chip_button("EnergyButton", load("res://icons/ic_bolt.svg"), "")
	_energy_btn.visible = fuel_shown(hs)
	_energy_btn.pressed.connect(_fuel_sheet)
	top.add_child(_cur_slot("FuelSlot", _energy_btn))
	_coin_btn = _chip_button("CoinButton", UIKit.ic("ic_coin", "ui_coin"), _cur(coins))
	_coin_btn.pressed.connect(func():   # (Rudy's 7 Dec note 14: coins go to the Store's coin packs, no info box)
		get_tree().root.set_meta("store_tab", 2)   # Store > Supplies (an old number: store.gd OLD_TAB) ...
		get_tree().root.set_meta("supply_kind", "Coins")   # ... opened at Coin packs
		_on_nav_tap("NavStore", NAV_PATHS["NavStore"]))
	top.add_child(_cur_slot("CoinSlot", _coin_btn))
	_crystal_btn = _chip_button("CrystalButton", UIKit.ic("ic_crystal", "ui_crystal"), _cur(crystals))
	_crystal_btn.pressed.connect(func():
		get_tree().root.set_meta("store_tab", 4)   # Store > Crystals (store.gd OLD_TAB: 4 = Crystals, always shown)
		_on_nav_tap("NavStore", NAV_PATHS["NavStore"]))
	top.add_child(_cur_slot("CrystalSlot", _crystal_btn))
	# the menu, top-right (What's New, Field Guide, Settings)
	var menu := _round_button("MenuButton", Icons.get_icon("menu"), 40.0, 18)
	menu.pressed.connect(_menu_popup)
	_dot_btns["MenuButton"] = menu   # a red dot while this build's What's New is unseen (home_marks)
	top.add_child(menu)
	return top

# a currency's fixed place: the button fills it; hidden, the place stays and nothing beside it moves
func _cur_slot(slot_name: String, b: Button) -> Control:
	var s := Control.new()
	s.name = slot_name
	s.custom_minimum_size = Vector2(V4_CUR_W, TAP_MIN)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	s.add_child(b)
	return s

# ---------------------------------------------------------------- 01 the three shortcuts
# Recruit Beacon (after stage 11), Research Lab (16), Gifts (2), at the world's top-right, always in this order.
# NO HOLE FOR A LOCKED ONE (Rudy's note 23, DESIGN-DECISIONS.md 10.f, 10 Dec; it replaces the FIXED slots of A8 row 5):
# the open shortcuts sit together, packed toward the right edge; a slot whose button is not open yet (or is hidden)
# takes no room (_home_slot), and when it opens it takes its place in the order.
func _shortcuts_v4(hs: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Shortcuts"
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	row.offset_top = 6.0
	row.offset_right = 0.0
	_shortcuts = row
	var beacon: Button = _beacon_button(hs) if BeaconPage.home_open(hs) else null
	row.add_child(_home_slot("RecruitSlot", beacon))
	var rbtn: Button = null
	if Research.open(hs):   # the Research Lab on Home (Rudy 2026-11-26: he never found it on the Base page)
		rbtn = _round_button("ResearchButton", Research.lab_pic(), 54.0, 34)
		var lab_b := ResearchBadge.attach(rbtn)   # a ring round it while a project runs + a small tag: LAB / time left / DONE
		if not SHORTCUT_PLAQUE:   # (H4: its word like the other two shortcuts', no plaque)
			lab_b.idle_col = UIKit.T_TEXT
			plain_tag(lab_b._tag_box, lab_b._tag)
			lab_b.refresh()
		_add_dot(rbtn)
		_dot_btns["ResearchButton"] = rbtn
		rbtn.pressed.connect(func(): _smooth_change_scene("res://research_page.tscn"))
	row.add_child(_home_slot("ResearchSlot", rbtn))
	# GIFTS: from its stage on, always in its place (A8 row 5); a red dot while the Store holds a gift (home_marks)
	var gifts: Button = null
	for d in RIGHT_RAIL:
		if String(d.id) == "GiftsButton":
			gifts = _round_rail(d)
	gifts.visible = rail_claim("GiftsButton", hs)   # (before its slot is made: a slot follows its button, _home_slot)
	row.add_child(_home_slot("GiftsSlot", gifts))
	return row

# A SHORTCUT'S SLOT: the size of a shortcut; its button sits at its top. A slot with no button (not open yet), or with
# a hidden one, takes NO room (10 Dec, note 23: it kept its room before, and Recruit and Gifts stood apart round the
# locked Lab's place). The slot follows its button: shown when the button is, in its place in the row's order.
func _home_slot(slot_name: String, b: Button) -> Control:
	var s := Control.new()
	s.name = slot_name
	s.custom_minimum_size = V4_SLOT
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.visible = b != null and b.visible
	if b != null:
		b.set_anchors_preset(Control.PRESET_CENTER_TOP)
		b.offset_left = -SLOT_PX * 0.5
		b.offset_right = SLOT_PX * 0.5
		b.offset_top = 0.0
		b.offset_bottom = SLOT_PX
		s.add_child(b)
		b.visibility_changed.connect(func() -> void:
			if is_instance_valid(s) and s.visible != b.visible:
				s.visible = b.visible)
	return s

# ---------------------------------------------------------------- 03 the mission card
func _mission_card_v4(hs: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "MissionCard"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cs := UIStates.glass(V4_RADIUS)   # the kit's matte card: the panel token, ONE structural border, a soft shadow
	cs.content_margin_left = 12
	cs.content_margin_right = 8
	cs.content_margin_top = 8
	cs.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", cs)
	var sb := VBoxContainer.new()
	sb.name = "StageBlock"
	sb.add_theme_constant_override("separation", 2)
	sb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(sb)
	_stage_block = sb
	# WHERE AM I GOING: "STAGE 25 · MAGMA WORLD", the name, the arrows, Map, then the next unlock
	var tag_row := HBoxContainer.new()
	tag_row.name = "TagRow"
	tag_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_tag = UIKit.label("STAGE 1", 12, UIKit.T_TEXT2)
	tag_row.add_child(_mode_tag)
	sb.add_child(tag_row)
	_stage_btn = Button.new()
	_stage_btn.name = "StageNameButton"
	_stage_btn.flat = true
	_stage_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_stage_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stage_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_btn.custom_minimum_size = Vector2(120, 0)
	_stage_btn.add_theme_font_override("font", UIKit.title_font())
	_stage_btn.add_theme_font_size_override("font_size", 28)
	_stage_btn.add_theme_constant_override("line_spacing", -6)
	for c in ["font_color", "font_hover_color", "font_focus_color"]:
		_stage_btn.add_theme_color_override(c, UIKit.T_TEXT)
	_stage_btn.add_theme_color_override("font_pressed_color", UIKit.T_SELECT)
	for st in ["normal", "hover", "pressed", "focus"]:
		var e := StyleBoxEmpty.new()
		e.content_margin_left = 0
		_stage_btn.add_theme_stylebox_override(st, e)
	_stage_btn.pressed.connect(func(): _smooth_change_scene("res://stage_map.tscn"))   # (the name opens the map too)
	# THE NAME BLOCK (Home tidy, 2026-12-05): the name row, then the NEXT unlock as a quiet line under it
	var name_box := VBoxContainer.new()
	name_box.name = "NameBlock"
	name_box.add_theme_constant_override("separation", -2)
	name_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_row := HBoxContainer.new()
	name_row.name = "NameRow"
	name_row.add_theme_constant_override("separation", 4)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_row.add_child(_stage_btn)
	# the stage arrows (only once there is a second stage to pick: before the first win there is one stage)
	var multi := DevTools.on or int(hs.get("stage_unlocked", 1)) > 1
	_arrows.clear()
	for spec in [["PrevButton", "chev_l", -1], ["NextButton", "chev_r", 1]]:
		var ab := _round_button(String(spec[0]), Icons.get_icon(String(spec[1])), 38.0, 16)
		var dd: int = int(spec[2])
		ab.pressed.connect(func(): _change_stage(dd))
		ab.visible = multi
		name_row.add_child(ab)
		_arrows.append(ab)
	# MAP, a small labelled button (Rudy's phone notes 7 Dec, Modes 6: he never knew the Campaign map existed)
	_map_chip = _make_map_chip()
	name_row.add_child(_map_chip)
	name_box.add_child(name_row)
	_next_slot = VBoxContainer.new()   # ONE quiet "Next" line: the very next unlock (Unlocks.next_up, UIKit.next_line), painted with the goal
	_next_slot.name = "NextSlot"
	_next_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_box.add_child(_next_slot)
	sb.add_child(name_box)
	# WHAT AM I FACING: the enemies (portraits or the strip, Settings > General > Enemy preview), the element chip
	_face_row = HBoxContainer.new()
	_face_row.name = "FaceRow"
	_face_row.add_theme_constant_override("separation", 8)
	_face_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intel_btn = Button.new()
	_intel_btn.name = "IntelButton"
	_intel_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_intel_btn.focus_mode = Control.FOCUS_NONE
	_intel_btn.pressed.connect(_intel_sheet)
	UIKit.press_fx(_intel_btn)
	_face_row.add_child(_intel_btn)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face_row.add_child(fsp)
	_el_btn = _element_chip()
	_face_row.add_child(_el_btn)
	sb.add_child(_face_row)
	# WHAT MATTERS FOR THIS FIGHT: the threat and today's twists as chips (_paint_twist)
	_twist_box = HFlowContainer.new()
	_twist_box.name = "TwistRow"
	_twist_box.add_theme_constant_override("h_separation", 6)
	_twist_box.add_theme_constant_override("v_separation", 4)
	_twist_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb.add_child(_twist_box)
	# WHAT AM I WORKING TOWARD: Standard / Elite (once Elite is open) and the goal line, one tap. A FLOW (review 8 Dec): a
	# long goal ("Clear stage 50: Sentinel World + base slot 4", ~310 wide) beside the 148-wide toggle widened the whole
	# page past the screen; now it drops under the toggle (the card grows one row: content-driven height)
	_goal_row = HFlowContainer.new()
	_goal_row.name = "GoalRow"
	_goal_row.add_theme_constant_override("h_separation", 8)
	_goal_row.add_theme_constant_override("v_separation", 4)
	_goal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var toggle := PanelContainer.new()
	toggle.name = "ModeToggle"
	var tgl := UIKit.pill(UIKit.T_INSET, 19, Vector2(3, 0))   # (a well sunk into the card: the segments fill it)
	tgl.expand_margin_top = -(TAP_MIN - 38.0) * 0.5   # (drawn 38; the segments are TAP_MIN to the finger)
	tgl.expand_margin_bottom = -(TAP_MIN - 38.0) * 0.5
	toggle.add_theme_stylebox_override("panel", tgl)
	toggle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var seg := HBoxContainer.new()
	seg.add_theme_constant_override("separation", 0)
	toggle.add_child(seg)
	_std_btn = _segment_button("NormalButton", "Standard")
	_std_btn.pressed.connect(func(): _set_mode("Normal"))
	seg.add_child(_std_btn)
	_elite_btn = _segment_button("EliteButton", "Elite")
	_elite_btn.pressed.connect(func(): _set_mode("Elite"))
	seg.add_child(_elite_btn)
	toggle.visible = elite_unlocked   # Standard / Elite only once Elite is open (hidden, not greyed: Rudy 2026-12-02)
	_toggle = toggle
	_goal_row.add_child(toggle)
	_goal_btn = Button.new()
	_goal_btn.name = "GoalButton"
	_goal_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_goal_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_goal_btn.focus_mode = Control.FOCUS_NONE
	_goal_btn.add_theme_font_size_override("font_size", 13)
	for st in ["normal", "hover", "focus"]:
		_goal_btn.add_theme_stylebox_override(st, UIKit.pill(UIKit.T_RAISED, 16, Vector2(14, 7)))
	_goal_btn.add_theme_stylebox_override("pressed", UIKit.pill(UIKit.T_RAISED.lightened(0.12), 16, Vector2(14, 7)))
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		_goal_btn.add_theme_color_override(c, UIKit.TEXT)
	_goal_btn.pressed.connect(_on_goal)
	UIKit.tap_tall(_goal_btn, TAP_MIN, 31.0)   # "Level up Rook": a finger-sized area, the pill drawn 31
	_goal_btn.custom_minimum_size.x = TAP_MIN   # (its words make it wider; this keeps tap_min from pulling the pill in at build, when it has none yet)
	UIKit.press_fx(_goal_btn)
	_goal_row.add_child(_goal_btn)
	sb.add_child(_goal_row)
	return card

# the element chip: the planet's element to bring (its icon: a tap opens the planet sheet, ElementsChart) and, when the
# hero on duty IS that element, the house "Strong here" words and green edge (ElementsChart.pill_button's look; words,
# not a colour alone). Hidden until Elements open (stage 8). Painted by _paint_weak.
func _element_chip() -> Button:
	var eb := Button.new()
	eb.name = "ElementsButton"
	eb.focus_mode = Control.FOCUS_NONE
	eb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := HBoxContainer.new()
	h.name = "ElementRow"
	h.add_theme_constant_override("separation", 5)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	_weak_icon = TextureRect.new()
	_weak_icon.custom_minimum_size = Vector2(18, 18)
	_weak_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weak_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_weak_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_weak_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_weak_icon)
	_weak_word = UIKit.label("Strong here", 12, UIKit.T_TEXT)
	_weak_word.name = "StrongWord"
	_weak_word.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_weak_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_weak_word)
	eb.add_child(h)
	eb.pressed.connect(func(): ElementsChart.show(self, stage))
	UIKit.press_fx(eb)
	return eb

# ---------------------------------------------------------------- 04 the operations
func _ops_row_v4(hs: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "OpsRow"
	row.add_theme_constant_override("separation", int(V4_GAP))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pat: Button = null
	if Unlocks.open(hs, "patrol"):   # Patrol appears after stage 6 (Unlocks)
		pat = _ops_card("PatrolButton", "drone", "PATROL", _patrol_open)
	row.add_child(_ops_slot("PatrolSlot", pat))
	# H1 (DESIGN-DECISIONS.md 0.1): the Supply Pod card shows after the FIRST WIN (Unlocks "pods"). Only the card waits: the
	# free pod itself is untouched. Its place is kept (fixed halves); while neither card is open the row takes no room
	# and the world has it (_build_home_clean hides the row's gap with it).
	var pods: Button = null
	if Unlocks.open(hs, "pods") and not FM.walk_due(hs):   # (THE FIRST MINUTES: the card waits one visit while the walk to the first building runs)
		pods = _ops_card("ChestButton", "chest", "SUPPLY POD", _chest_popup)
	row.add_child(_ops_slot("PodSlot", pods))
	row.visible = pat != null or pods != null
	# (sweep1, 9 Dec) A CARD STANDING ALONE TAKES THE WHOLE ROW: on stages 2 to 6 the Supply Pod stood in the right half
	# beside an empty left half (lopsided). The empty half steps aside (it is still there, hidden) and the one card
	# fills the row with its picture and words centred as a group (_ops_art), until its neighbour opens. Nothing
	# about WHEN a card opens changes.
	if (pat == null) != (pods == null):
		(row.get_node("PatrolSlot" if pat == null else "PodSlot") as Control).visible = false
		var only: Button = pods if pat == null else pat
		only.set_meta("ops_wide", true)
		only.resized.connect(_ops_art.bind(only))
		_ops_art(only)
	return row

# an operations card's fixed half of the row: equal width (and height) whether or not its card is open yet
func _ops_slot(slot_name: String, b: Button) -> Control:
	var s := Control.new()
	s.name = slot_name
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = 1.0
	s.custom_minimum_size = Vector2(0, V4_OPS_H)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if b != null:
		b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		s.add_child(b)
	return s

# A WINDOW ONTO AN ACTIVITY (spec 1.12): the card is one button; Luna's drone or pod stands large on its left (her
# pictures moved and sized only), the name and one status line on its right. Dark second rank: no gold on it.
func _ops_card(node_name: String, kind: String, title: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = false
	b.custom_minimum_size = Vector2(TAP_MIN * 2.0, V4_OPS_H_SHORT)   # (it fills its half of the row; this only keeps tap_min from shrinking its look)
	var n := UIStates.glass(V4_RADIUS)
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = Color(UIKit.T_RAISED, 0.96)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, n)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var prop := HomeProp.new()
	prop.name = "Prop"
	prop.kind = kind
	prop.still = kind == "chest"   # the pod stands still (Rudy's phone notes 7 Dec, item 9); the Patrol drone keeps its float
	prop.home = true   # (the house idle rules: the drone hovers only while idle motion may run; still props are drawn once)
	prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(prop)
	var txt := VBoxContainer.new()
	txt.name = "OpsText"
	txt.add_theme_constant_override("separation", 2)
	txt.alignment = BoxContainer.ALIGNMENT_CENTER
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.set_anchors_preset(Control.PRESET_FULL_RECT)
	var tl := UIKit.title(title, 15, UIKit.T_TEXT)
	tl.name = "OpsTitle"
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(tl)
	var st_l := UIKit.label("", 12, UIKit.T_TEXT2)
	st_l.name = "OpsStatus"
	st_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(st_l)
	b.add_child(txt)
	_ops_status[node_name] = st_l
	_dot_btns[node_name] = b
	UIKit.press_fx(b)
	b.pressed.connect(on_press)
	_ops_art(b)
	return b

const OPS_WIDE_TEXT := 150.0   # the words' room on a card that has the whole row (sweep1)
# the picture's box and the words' room, for the card's height (96, or 80 on a short screen)
func _ops_art(b: Button) -> void:
	var h := V4_OPS_H_SHORT if _short else V4_OPS_H
	var art := h - 8.0
	# a card alone in the row (sweep1, meta "ops_wide"): picture + words centred as one group; else from the left edge
	var x0 := 6.0
	var right := -8.0
	if bool(b.get_meta("ops_wide", false)) and b.size.x > art + 6.0 + OPS_WIDE_TEXT + 14.0:
		x0 = floorf((b.size.x - (art + 6.0 + OPS_WIDE_TEXT)) * 0.5)
		right = -(b.size.x - (x0 + art + 6.0 + OPS_WIDE_TEXT))
	var prop := b.get_node_or_null("Prop") as Control
	if prop != null:
		prop.position = Vector2(x0, 4.0)
		prop.size = Vector2(art, art)
	var txt := b.get_node_or_null("OpsText") as Control
	if txt != null:
		txt.offset_left = x0 + art + 6.0
		txt.offset_right = right

# H7 (8 Dec): THE PATROL CARD SAYS WHAT IS HAPPENING, from patrol.gd's own state (it said "Stage 25", which Home says
# already): the store is full (Patrol.CAP_S: nothing more comes until a collect) -> "Storage full"; coins in the store
# -> "374 coins waiting"; other loot only -> "Loot waiting"; the day's farming is used up (Patrol.day_done) ->
# "Resting till tomorrow"; else the drone is out -> "Gathering".
static func patrol_line(s: Dictionary) -> String:
	var p := Patrol.read(s)
	var got := Patrol.ready(p)
	var c := int(got.get("coins", 0))
	if float(p.stored_s) >= Patrol.CAP_S - 1.0:
		return "Storage full"
	if c > 0:
		return "%s coins waiting" % UIKit.num(c)
	if not got.is_empty():
		return "Loot waiting"
	return "Resting till tomorrow" if Patrol.day_done(p) else "Gathering"

# the two status lines (the 2-second tick and every repaint): what Patrol holds, when the next pod opens
func _paint_ops(s: Dictionary) -> void:
	var pl := _ops_status.get("PatrolButton", null) as Label
	if pl != null and is_instance_valid(pl):
		var t := patrol_line(s)
		if pl.text != t:
			pl.text = t
	var cl := _ops_status.get("ChestButton", null) as Label
	if cl != null and is_instance_valid(cl):
		var best := pod_main(s, Materials.read(s))
		var t2 := ""
		if not best.is_empty():
			t2 = "Free pod ready" if String(best[1]) == "free" else "Keycard ready"
		else:
			for tier in STORE.CHEST_ORDER:
				var ch: Dictionary = STORE.KEY_CHESTS[tier]
				if ch.free:
					var left := int(STORE.free_left_s(s, "chest_" + String(tier), STORE.DAY_S))
					t2 = "Free pod in %s" % STORE.left_text(left) if left > 0 and left < STORE.LOCKED_S else "Open pods"
					break
		if t2 == "":
			t2 = "Open pods"
		if cl.text != t2:
			cl.text = t2

# ---------------------------------------------------------------- the event slot
# THE SLIM LIVE-EVENT STRIP (PAGE-SPECS.md 1.3 "Event"; SETTLED-2026-12-07.md "LIVE EVENTS"): one strip under the top
# bar, name, time left as a duration, token count. The live-event framework is LATER (not built), so nothing fills the
# slot yet; whatever fills it later calls this. Its height comes out of the world, nothing else moves. null = empty.
func set_event_strip(c: Control) -> void:
	if _event_slot == null:
		return
	for k in _event_slot.get_children():
		_event_slot.remove_child(k)
		k.queue_free()
	if c != null:
		_event_slot.add_child(c)
		_event_slot.add_child(_v4_space(6.0, false))
	_event_slot.visible = c != null

# capture hook (CAP_CALL="_dbg_event_strip"): a stand-in strip, filled from the weekly event's own name, time and tokens,
# only to see the layout with its height (not a feature: no live event exists yet)
func _dbg_event_strip() -> void:
	var s := Progress.read()
	var p := PanelContainer.new()
	p.name = "EventStrip"
	var sb := UIKit.box(Color(UIKit.T_PANEL, 0.94), UIKit.T_BORDER, V4_RADIUS, 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.add_child(UIKit.iconed(UIKit.ic("event"), String(Events.theme().get("name", "Event")), 13, UIKit.T_TEXT, 18.0))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	h.add_child(UIKit.label(Events.left_text(), 12, UIKit.T_TEXT2))
	h.add_child(UIKit.label("%d tokens" % Events.tokens(s), 12, UIKit.T_TEXT2))
	p.add_child(h)
	set_event_strip(p)

# TOUCH TARGETS (A8 row 4, the device rule): every button on Home is at least TAP_MIN x TAP_MIN to the finger. A button
# drawn smaller keeps its look: its own pictures shrink back inside (expand margins), only the finger's area grows.
func _tap_pass(root: Node) -> void:
	for n in root.find_children("*", "BaseButton", true, false):
		tap_min(n as Control)

static func tap_min(b: Control) -> void:
	if b == null:
		return
	var ms := b.get_combined_minimum_size()
	var have := Vector2(maxf(b.custom_minimum_size.x, ms.x), maxf(b.custom_minimum_size.y, ms.y))
	var kx := maxf(TAP_MIN - have.x, 0.0) * 0.5
	var ky := maxf(TAP_MIN - have.y, 0.0) * 0.5
	if kx <= 0.0 and ky <= 0.0:
		return
	for st in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		if not b.has_theme_stylebox_override(st):
			continue
		var s := b.get_theme_stylebox(st)
		if not (s is StyleBoxFlat or s is StyleBoxTexture):
			continue
		var s2: StyleBox = s.duplicate()
		s2.set("expand_margin_left", float(s.get("expand_margin_left")) - kx)
		s2.set("expand_margin_right", float(s.get("expand_margin_right")) - kx)
		s2.set("expand_margin_top", float(s.get("expand_margin_top")) - ky)
		s2.set("expand_margin_bottom", float(s.get("expand_margin_bottom")) - ky)
		b.add_theme_stylebox_override(st, s2)
	b.custom_minimum_size = Vector2(have.x + kx * 2.0 if kx > 0.0 else b.custom_minimum_size.x, have.y + ky * 2.0 if ky > 0.0 else b.custom_minimum_size.y)

# the profile picture: a hero you own (save "profile_pic", chosen in the profile pop-up), else the
# hero on duty (Rook has no portrait.png: a crop of his turn frame)
func _hero_face() -> Texture2D:
	var sv := Progress.read()
	var h := Heroes.read(sv)
	var hid: String = String(sv.get("profile_pic", ""))
	if not Heroes.owned(h, hid):
		hid = Heroes.selected(h)
	Skins.sync(sv)
	var sk := Skins.portrait_path(hid)   # the look he wears (skins.gd)
	if sk != "":
		return load(sk)
	var p := "res://heroes/%s/portrait.png" % Heroes.art_id(hid)   # (a hero without art borrows: Heroes.ART_OF)
	if ResourceLoader.exists(p):
		return load(p)
	var t: Texture2D = load("res://pilot_turn/commander_3.png")
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(t.get_width() * 0.1, 0.0, t.get_width() * 0.8, t.get_width() * 0.8)
	return a

# the menu in the top-right corner: Settings, the stage map, and what comes with the online update
# THE MENU (Rudy 2026-12-02): a small drop-down that hangs from the button, not a sheet from the bottom; a
# tap anywhere else closes it (no Close button). What's New and Settings (2026-12-03); the build number sits under them.
func _menu_popup() -> void:
	# (phase 2) the drop-down is a UIKit.dialog without a dim, unfolding from the button's corner: the same open and
	# close springs as every pop-up; a second tap on the button closes it from where it is
	var old := get_node_or_null("MenuDrop")
	if old != null:
		if not old.has_meta("closing"):
			UIKit.dialog_close(old as Control)
			return
		old.name = "MenuDropGone"   # (closing: a new one opens over it)
	var btn := _find_button(self, "MenuButton")
	var held: Array = [null]   # (the layer, once made: a lambda keeps the value a local had when it was made)
	var shut := func() -> void: UIKit.dialog_close(held[0] as Control)
	var panel := PanelContainer.new()
	var sb := UIKit.box(UIKit.CARD, UIKit.T_BORDER, 14, 1)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 14
	sb.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", sb)
	UIKit.surface(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	panel.add_child(col)
	# the entries (Rudy 2026-12-03: What's New in the menu too; 2026-12-05: ONLY here and in Settings, never popped up
	# by itself. Its row wears the red dot while this build's notes are unseen; opening them clears both dots)
	var entries: Array = [
		[WhatsNew.TITLE, func():
			WhatsNew.show(self)
			_on_energy_changed()],
		["Field Guide", func(): FieldGuide.show(self)],   # planets and elements in full (2026-12-07, field_guide.gd)
		["Settings", func(): _smooth_change_scene("res://settings.tscn")],
	]
	var news_due := WhatsNew.due(Progress.read())
	for en in entries:
		var row := Button.new()
		row.text = String(en[0])
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.custom_minimum_size = Vector2(168, TAP_MIN)   # (Home V4: 50 to the finger, as every Home control)
		row.add_theme_font_override("font", UIKit.title_font())
		row.add_theme_font_size_override("font_size", 15)
		var rn := StyleBoxEmpty.new()
		rn.content_margin_left = 12
		for st in ["normal", "focus", "hover", "pressed"]:   # (the press look comes from the springs: no stylebox swap)
			row.add_theme_stylebox_override(st, rn)
		UIKit.press_fx(row)
		var act: Callable = en[1]
		row.pressed.connect(func():
			shut.call()
			act.call())
		if news_due and String(en[0]) == WhatsNew.TITLE:
			UIKit.dot(row, true)
		col.add_child(row)
	var ver := UIKit.label("Build %s" % BuildInfo.BUILD, 10, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	var vm := MarginContainer.new()
	vm.add_theme_constant_override("margin_right", 8)
	vm.add_theme_constant_override("margin_bottom", 2)
	vm.add_child(ver)
	col.add_child(vm)
	var w: float = panel.get_combined_minimum_size().x
	var r := btn.get_global_rect() if btn != null else Rect2(size.x - 50.0, 40.0, 34.0, 34.0)
	var d := UIKit.dialog(self, panel, {"name": "MenuDrop", "dim": false, "pivot": Vector2(1.0, 0.0),   # it unfolds from the button's corner
		"at": Vector2(clampf(r.end.x - w, 8.0, size.x - w - 8.0), r.end.y + 8.0)})
	held[0] = d.layer

# the next hero you own becomes the profile picture
func _next_profile_pic() -> void:
	var sv := Progress.read()
	var h := Heroes.read(sv)
	var own: Array = h.owned
	if own.is_empty():
		return
	var cur: String = String(sv.get("profile_pic", Heroes.selected(h)))
	sv["profile_pic"] = String(own[(own.find(cur) + 1) % own.size()])
	Progress.write(sv)
	var pb := _find_button(self, "ProfileButton")
	if pb != null:
		pb.icon = _hero_face()
	_profile_popup()   # back to the profile, so the next tap shows the next face

func _profile_popup() -> void:
	# the player: level, XP, lifetime numbers, the picture (account settings come with the online update)
	# (2026-11-30: the face on top, the XP as a bar, the lifetime numbers as rows with pictures, not six lines of text)
	var sv := Progress.read()
	var xp_in: int = pilot_xp - Turrets.xp_for_level(level)
	var xp_top: int = Turrets.xp_for_level(level + 1) - Turrets.xp_for_level(level)
	var bug: Texture2D = load("res://enemies/scout.png")
	var rows: Array = []
	if Promotion.rank(sv) > 0:   # THE RANK WON, as its badge (Ranks, SETTLED-2026-12-07.md Modes 4)
		rows.append([Promotion.insignia(Promotion.rank(sv) - 1), "Rank", "%d / %d" % [Promotion.rank(sv), Promotion.RANKS.size()]])   # (the name is the title: it was said three times, review)
	_side_popup("%s  ·  Level %d" % [Promotion.rank_name(sv), level], "",
		[["Change picture", _next_profile_pic],
		["Trophies", func():   # THE TROPHY WALL (trophy_wall.gd; the Quests tab keeps its medals)
			_smooth_change_scene("res://trophy_wall.tscn")]],
		{"pic": _hero_face(), "pic_px": 84, "pic_col": UIKit.CYAN,
		"sub": Promotion.bonus_text(Promotion.rank(sv)) if Promotion.rank(sv) > 0 else "Rank 0 of %d" % Promotion.RANKS.size(),
		"bar": [float(xp_in), float(xp_top), "%s / %s XP to level %d" % [UIKit.num(xp_in), UIKit.num(xp_top), level + 1]],
		"rows": rows + [
			[UIKit.ic("ic_trial"), "Highest stage", "%d / %d" % [clampi(int(sv.get("stage_unlocked", 1)) - 1, 0, StageData.MAX_STAGE), StageData.MAX_STAGE]],
			[UIKit.ic("tab_trophies"), "Stars", UIKit.num(int(Progress.stat(sv, "stars")))],
			[bug, "Enemies destroyed", UIKit.num(int(Progress.stat(sv, "kills")))],
			[UIKit.ic("ic_elite"), "Bosses beaten", UIKit.num(int(Progress.stat(sv, "bosses")))],
			[UIKit.ic("st_rate"), "Hours in battle", "%.1f" % Progress.stat(sv, "hours")]]})

# a top-bar currency: icon + number in Oxanium, NO box round it (Home V4, PAGE-SPECS.md 1.2 zone 02 and 1.11 check 4);
# it sits in a fixed slot (_cur_slot). A press answers with the house spring (press_fx), not a box.
func _chip_button(node_name: String, icon: Texture2D, text: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	b.icon = icon
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_constant_override("icon_max_width", 22)
	b.add_theme_constant_override("h_separation", 5)
	b.add_theme_font_override("font", UIKit.title_font())
	b.add_theme_font_size_override("font_size", 15)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, UIKit.TEXT)
	b.add_theme_color_override("font_outline_color", Color(UIKit.T_BG, 0.7))   # (over the planet: the number keeps its edge)
	b.add_theme_constant_override("outline_size", 3)
	b.custom_minimum_size = Vector2(0, TAP_MIN)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var e := StyleBoxEmpty.new()
	e.content_margin_left = 2
	e.content_margin_right = 2
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, e)
	UIKit.press_fx(b)
	return b

# a round dark button with an icon (arrows, side column)
func _round_button(node_name: String, icon: Texture2D, d: float, icon_px: int) -> Button:
	var b := Button.new()
	b.name = node_name
	b.custom_minimum_size = Vector2(d, d)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.icon = icon
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", icon_px)
	var r := int(d * 0.5)
	b.add_theme_stylebox_override("normal", UIKit.pill(Color(UIKit.CARD, 0.85), r, Vector2.ZERO))
	b.add_theme_stylebox_override("hover", UIKit.pill(Color(UIKit.CARD, 0.85), r, Vector2.ZERO))
	b.add_theme_stylebox_override("pressed", UIKit.pill(Color(UIKit.CARD_HI, 0.95), r, Vector2.ZERO))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UIKit.press_fx(b)
	return b

# Chest and Patrol in the side column: Luna's animated chest and drone (home_prop.gd) in a round button
func _prop_button(node_name: String, kind: String, on_press: Callable) -> Button:
	var b := _round_button(node_name, null, 54.0, 0)
	var prop := HomeProp.new()
	prop.name = "Prop"
	prop.kind = kind
	prop.still = kind == "chest"   # the pod stands still (Rudy's phone notes 7 Dec, item 9); the Patrol drone keeps its float
	prop.home = true   # (the house idle rules: the drone hovers only while idle motion may run; still props are drawn once)
	prop.size = Vector2(42, 42)
	prop.position = Vector2(6, 6)
	prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(prop)
	_dot_btns[node_name] = b
	b.pressed.connect(on_press)
	return b

# THE RECRUIT BEACON as a shortcut (Home V4: one of the three, in its fixed slot at the world's top-right; it stood
# bottom left beside FIGHT until Home V4): Luna's beacon (beacon_prop.gd: her picture placed and sized, its glow, its count
# badge) in the house round button, the house red dot while a beacon can be opened, the house foot tag
const BEACON_BOX := Vector2(54, 54)
func _beacon_button(s: Dictionary) -> Button:
	var b := _round_button("BeaconButton", null, SLOT_PX, 0)
	var prop := BeaconProp.new()
	prop.name = "Prop"
	prop.set_anchors_preset(Control.PRESET_FULL_RECT)
	prop.offset_left = 3.0
	prop.offset_right = -3.0
	prop.offset_top = 2.0
	prop.offset_bottom = -4.0
	prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(prop)
	prop.set_state(s)
	_foot_tag(b, "Recruit")
	_dot_btns["BeaconButton"] = b
	UIKit.dot(b, BeaconPage.can_open(s))
	UIKit.press_fx(b)
	b.pressed.connect(func():
		if _transitioning:
			return
		get_tree().root.set_meta("beacon_back", "")
		_smooth_change_scene("res://beacon_page.tscn"))
	return b

# a rail button (Starter, Daily, Gifts) as a round icon button, same wiring as _rail_item
func _round_rail(def: Dictionary) -> Button:
	var lic: Texture2D = UIKit.ic(String(def.icon))
	var b := _round_button(String(def.id), lic if lic != null else Icons.get_icon(String(def.icon)), 54.0, 36)
	if def.dot:
		_add_dot(b)
	_dot_btns[def.id] = b
	_foot_tag(b, String(def.label))
	if def.has("go"):
		b.pressed.connect(_rail_go.bind(def))
	else:
		b.pressed.connect(func(): _side_popup(def.title, def.body))
	return b

# the round gold PLAY: a gold disc, a dark play triangle, a halo ring that keeps breathing out
func _play_button() -> Button:
	if UIKit.CLEAN:   # FIGHT (play_reactor.gd, Home V4): the wide gold button, 64 high, its Fuel cost on it
		var r := PlayReactor.new()
		r.cost_fn = func() -> int: return Energy.cost(mode == "Elite", stage)
		r.set_word(MAIN_WORD)
		r.pressed.connect(func():
			# ONE LAUNCH, NEVER LOST (2026-12-02 sweep): while a page or a scene is changing, this tap starts nothing and
			# charges nothing. Once the fuel is paid the launch owns the screen (a bar tap waits, a page button does
			# nothing): a tap in the 0.3 s spin-up used to take the change first, and the fight never started, the fuel
			# stayed spent and PLAY stayed dead.
			if _transitioning:
				return
			if not Energy.try_play(self, mode == "Elite", stage):   # a stage costs fuel (the first stages are free)
				return
			_clear_ask()
			_transitioning = true
			r.disabled = true   # one launch per tap (no double charge while it spins up)
			r.launch()
			await get_tree().create_timer(0.3).timeout
			if is_inside_tree():
				UIKit.go(self, "res://battle.tscn"))   # (not _smooth_change_scene: it refuses while _transitioning)
		return r
	var b := Button.new()
	b.name = "PlayButton"
	b.custom_minimum_size = Vector2(104, 104)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var disc := UIKit.pill(GOLD, 52, Vector2.ZERO)
	disc.shadow_color = Color(0, 0, 0, 0.45)
	disc.shadow_size = 12
	disc.shadow_offset = Vector2(0, 6)
	b.add_theme_stylebox_override("normal", disc)
	b.add_theme_stylebox_override("hover", disc)
	b.add_theme_stylebox_override("pressed", UIKit.pill(GOLD.lightened(0.2), 52, Vector2.ZERO))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var halo := [0.0]
	b.draw.connect(func():
		var c := b.size * 0.5
		var k: float = halo[0]
		b.draw_arc(c, 52.0 + 18.0 * k, 0.0, TAU, 48, Color(GOLD, 0.55 * (1.0 - k)), 3.0, true)
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -18), c + Vector2(-12, 18), c + Vector2(20, 0)]), UIKit.GOLD_INK))
	var tw := b.create_tween().set_loops()
	tw.tween_method(func(v: float):
		halo[0] = v
		b.queue_redraw(), 0.0, 1.0, 2.4)
	UIKit.press_fx(b)
	b.pressed.connect(func():
		if _transitioning:   # a change already under way would refuse the fight after the fuel was paid
			return
		if not Energy.try_play(self, mode == "Elite", stage):   # a stage costs fuel (the first stages are free)
			return
		_clear_ask()
		_spawn_spark_burst(b)
		_smooth_change_scene("res://battle.tscn"))
	return b

func _action_item(node_name: String, icon_name: String, label: String, on_press: Callable) -> Control:
	# Round button + optional small label, same size for Chest and Patrol so they line up.
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", -6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var b := _icon_button(node_name, icon_name, 46.0, 40.0, 38, Color(0, 0, 0, 0))
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_dot_btns[node_name] = b
	# Chest and Patrol are Luna's 3D chest and drone, animated (home_prop.gd)
	if node_name == "ChestButton" or node_name == "PatrolButton":
		b.icon = null
		var prop := HomeProp.new()
		prop.name = "Prop"
		prop.kind = "chest" if node_name == "ChestButton" else "drone"
		prop.size = Vector2(44, 44)
		prop.position = Vector2(1, 1)
		b.add_child(prop)
	b.pressed.connect(on_press)
	box.add_child(b)
	if node_name in LABELED:
		box.add_child(_small_label(label, 11, MUTED))
	return box

func _pill_button(node_name: String, icon_name: String, text: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	var lic: Texture2D = UIKit.ic({"ui_coin": "ic_coin", "ui_crystal": "ic_crystal", "ui_energy": "ic_energy"}.get(icon_name, ""))
	b.icon = lic if lic != null else Icons.get_icon(icon_name)
	b.add_theme_constant_override("icon_max_width", 20)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color(0.87, 0.97, 1.0))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.custom_minimum_size = Vector2(0, 36)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# no oval: icon and number float free (Rudy, dev107); a faint glass shows only while pressed
	var n := StyleBoxEmpty.new()
	n.content_margin_left = 4.0
	n.content_margin_right = 6.0
	var p := _glass(13.0, Color(CYAN, 0.5), Color(CYAN, 0.18))
	p.expand_margin_top = -5.0
	p.expand_margin_bottom = -5.0
	p.content_margin_left = 4.0
	p.content_margin_right = 6.0
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", n)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_constant_override("h_separation", 5)
	return b

func _arrow_button(node_name: String, icon_name: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.flat = true
	var lic: Texture2D = UIKit.ic({"ui_coin": "ic_coin", "ui_crystal": "ic_crystal", "ui_energy": "ic_energy"}.get(icon_name, ""))
	b.icon = lic if lic != null else Icons.get_icon(icon_name)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 18)
	b.custom_minimum_size = Vector2(40, 42)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.modulate = Color(1, 1, 1, 0.75)
	return b

func _segment_button(node_name: String, text: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	b.custom_minimum_size = Vector2(100, 34)
	b.add_theme_font_size_override("font_size", 14)
	if UIKit.CLEAN:
		b.custom_minimum_size = Vector2(0, TAP_MIN)   # the whole toggle is the finger's (A8 row 4; the lit capsule is still drawn 38: _paint_segment)
		b.add_theme_font_size_override("font_size", 13)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	return b

# H7 (8 Dec): a wallet number in its FIXED slot (V4_CUR_W). Up to 999,999 it is written in full (it fits); a number in
# the millions ran past the slot ("12,500,000" by about 3 units, and "9,999,999" too: measured), so from one million
# on the game's own short form takes over (UIKit.num: "1.2M", "12.5M"). The Store and the Heroes page show the wallet too.
const CUR_FULL_MAX := 999999
func _cur(n: int) -> String:
	return _fmt(n) if absi(n) <= CUR_FULL_MAX else UIKit.num(n)

func _fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out

# ----------------------------------------------------------- nav setup

func _setup_nav() -> void:
	_nav3 = UIKit.CLEAN and NavIcon.pictures_ready()
	for tab in NAV_TABS:
		var nb := _nav_btn(tab)
		if not _nav3:   # (with Luna's icons it ended as null: no longer loaded for nothing, night round 6)
			nb.icon = Icons.get_icon(NAV_ICONS[tab])
		nb.modulate = Color.WHITE if tab == "NavBattle" else NAV_DIM
		if _nav3:   # Luna's parts, drawn and animated by NavIcon; it greys the closed tabs itself
			nb.icon = null
			nb.modulate = Color.WHITE
			var ic := NavIcon.new()
			ic.name = "NavIcon"
			ic.set_anchors_preset(Control.PRESET_FULL_RECT)
			if NavDock.is_floating():   # the floating crystal: icons 15% bigger (Battle a little more), closed ones
				ic.soft = true          # in soft full colour; the open one rises into the socket's bowl as it arrives
				ic.big = 1.22 if tab == "NavBattle" else 1.15
				ic.lift = NavDock.open_lift()   # (the matte bar: a touch higher only)
				ic.lift_closed = 0.0
				ic.seated = true
				ic.seat = 1.0 if tab == "NavBattle" else 0.0
			nb.add_child(ic)
			ic.setup(NAV_KIND[tab])
			ic.set_open(tab == "NavBattle")
			_nav_icons[tab] = ic
	# The bar's look is drawn by nav_dock.gd; the PanelContainer only keeps padding.
	var bar_box := StyleBoxEmpty.new()
	bar_box.content_margin_top = 10
	bar_box.content_margin_bottom = _nav_pad_bottom()   # + the phone's gesture bar (_process keeps it up to date)
	bar_box.content_margin_left = 20 if _nav3 else 14   # keeps the end tabs' capsule over the pill
	bar_box.content_margin_right = 20 if _nav3 else 14
	$NavBar.add_theme_stylebox_override("panel", bar_box)
	_nav_box = bar_box
	# the names sit under the icons (a little lower in the crystal bar: clear of the socket's ring)
	$NavBar/NavVBox.add_theme_constant_override("separation", (-2 if NavDock.matte() else -6) if NavDock.is_floating() else -8)
	_nav_empty = StyleBoxEmpty.new()
	for tab in NAV_TABS:
		var nb := _nav_btn(tab)
		for state in ["normal", "hover", "pressed", "focus"]:
			nb.add_theme_stylebox_override(state, _nav_empty)
		nb.expand_icon = true
		var nl := _nav_label(tab)
		nl.add_theme_font_size_override("font_size", 11)
		nl.custom_minimum_size.y = 16
		nl.text = NAV_NAMES[tab]
		if UIKit.CLEAN:   # the name shows only under the open tab, in Oxanium caps
			nl.text = String(NAV_NAMES[tab]).to_upper()
			nl.add_theme_font_override("font", UIKit.title_font())
			if NavDock.is_floating():   # every tab keeps its name (Rudy chose "B, plus the names"); a soft glow
				nl.add_theme_font_size_override("font_size", 12)   # under the open one (_paint_nav_label)
				nl.add_theme_constant_override("shadow_outline_size", 0 if NavDock.matte() else 5)   # (the matte bar: no glow under a name)
				nl.add_theme_constant_override("shadow_offset_x", 0)
				nl.add_theme_constant_override("shadow_offset_y", 0)
				nl.add_theme_constant_override("outline_size", 0)
		_paint_nav_label(tab, tab == "NavBattle")
		if UIKit.CLEAN and not NavDock.is_floating():   # start already faded (no flash of every name while the game opens)
			nl.modulate.a = 1.0 if tab == "NavBattle" else 0.0
	for tab in NAV_TABS:
		var btn := _nav_btn(tab)
		var path := ""
		match tab:
			"NavStore": path = "res://store.tscn"
			"NavGear": path = "res://gear.tscn"
			"NavModes": path = "res://modes.tscn"
			"NavQuests": path = "res://quests.tscn"
		btn.pressed.connect(func():
			if tab == _current_view_name and _current_view != null and not _transitioning:
				return   # the tab already open: nothing to rebuild (it used to build the page again)
			_on_nav_tap(tab, path))
	# THE WHOLE COLUMN OF A TAB IS ITS BUTTON (10 Dec, Rudy on dev485: "I'd have to click twice. Not all the time").
	# Measured (tools/dev/tap_storm.gd BAR): the button is the 56 x 56 square of the icon, but the bar draws a 68-wide
	# seat and the tab's NAME under it: a thumb on the name, or beside the icon, hit nothing (15 of 35 taps lost).
	# The slots let such a touch through to the bar, and the bar gives it to the tab of that column.
	for tab in NAV_TABS:
		(_nav_btn(tab).get_parent() as Control).mouse_filter = Control.MOUSE_FILTER_PASS
	$NavBar.gui_input.connect(_nav_bar_input)

var _nav_col_down := ""          # the tab whose column the finger came down in (beside its button)
var _nav_col_at := Vector2.ZERO

# the tab whose column holds this x (screen units); the bar's two ends belong to the first and the last tab
func _nav_col(x: float) -> String:
	var best := ""
	var best_d := 24.0
	for tab in NAV_TABS:
		var r := (_nav_btn(tab).get_parent() as Control).get_global_rect()
		var d := maxf(maxf(r.position.x - x, x - r.end.x), 0.0)
		if d < best_d:
			best_d = d
			best = tab
	return best

func _nav_bar_input(ev: InputEvent) -> void:
	var mb := ev as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed:
		_nav_col_down = _nav_col(mb.global_position.x)
		_nav_col_at = mb.global_position
		return
	var tab := _nav_col_down
	_nav_col_down = ""
	if tab == "" or tab != _nav_col(mb.global_position.x) or Gesture.past_slop(mb.global_position - _nav_col_at):
		return
	$NavBar.accept_event()
	if _nav_btn(tab).disabled or not _nav_btn(tab).is_visible_in_tree():
		return
	_nav_btn(tab).pressed.emit()   # exactly what a tap on the icon does (the same guard, the same queue)

func _setup_view_manager() -> void:
	# ViewContainer holds the Gear/Modes/Quests/Store screens. It sits above the
	# wallpaper and below the nav, so the nav + notch stay on every menu.
	_view_container = Control.new()
	_view_container.name = "ViewContainer"
	_view_container.clip_contents = true
	_view_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view_container)
	move_child(_view_container, $Safe.get_index())
	# frosted glass over the frozen Home battle, behind every menu screen
	_frost = ColorRect.new()
	_frost.name = "Frost"
	_frost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frost.set_anchors_preset(Control.PRESET_FULL_RECT)
	var fm := ShaderMaterial.new()
	fm.shader = FROST   # (kept for the run: compiled once, night round 6)
	_frost.material = fm
	_frost.visible = false
	add_child(_frost)
	move_child(_frost, _view_container.get_index())
	_nav_dock = NavDock.new()
	_nav_dock.name = "NavDock"
	if NavDock.is_floating():   # the floating crystal: room above for the socket's bump and its glow
		_nav_dock.bump_h = 22.0
		_nav_dock.bump_w = 70.0
		_nav_dock.battle_tab = _nav_btn("NavBattle")
	add_child(_nav_dock)
	move_child(_nav_dock, $NavBar.get_index())
	_nav_dock.setup($NavBar)
	_nav_dock.snap_to_tab(_nav_btn("NavBattle"), 0)

func _animate_nav_in() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_nav_active = "NavBattle"
	for tab in NAV_TABS:
		var b := _nav_btn(tab)
		var slot := b.get_parent() as Control
		b.position.x = (slot.size.x - b.size.x) / 2.0
		b.pivot_offset = b.size / 2.0
		var on: bool = tab == "NavBattle"
		b.position.y = NAV_LIFT if on else 0.0
		b.scale = Vector2.ONE * (1.08 if on else 1.0)
		if _nav3:   # NavIcon does the lift and the size; the Battle icon plays its move on arrival
			b.position.y = 0.0
			b.scale = Vector2.ONE
			(_nav_icons[tab] as NavIcon).set_open(on, on)
	_nav_dock.snap_to_tab(_nav_btn("NavBattle"), 0)
	_start_nav_pulse()

# ------------------------------------------------------------ per frame

const NAV_PAIRS := [["on", "off"], ["lit", "dim"]]

func _process(_delta: float) -> void:
	if get_tree().root.has_meta(FM.FORCE):   # (10.l: on his way to the choice of three; nothing on any other frame)
		_fm_force_tick(_delta)
	# Base picture of each layered nav icon fades out only once the top picture is
	# over half in, so a cross-fade never shows a see-through dip or both at once.
	for tab in _nav_layers:
		var L: Dictionary = _nav_layers[tab]
		for pair in NAV_PAIRS:
			if L.has(pair[0]):
				L[pair[1]].modulate.a = clampf((1.0 - L[pair[0]].modulate.a) * 2.0, 0.0, 1.0)
	# Home showing (the old look only): the Battle tile becomes the main button (label "Fight", A8 row 6)
	if _nav_dock != null and not UIKit.CLEAN:   # (the clean Home has its own round PLAY)
		var home := _current_view == null
		_nav_dock.play_mode = home
		_nav_label("NavBattle").text = "Fight" if home else NAV_NAMES["NavBattle"]   # (FIGHT, A8 row 6)
	# Follow the real screen size (tall phones settle after first frame).
	var vp := get_viewport_rect().size
	if size != vp:
		size = vp
	var nb: Control = $NavBar
	# The phone's gesture bar: the bar floats above it (the bar's padding and the dock's glass grow by it)
	if _nav_box != null and _nav_dock != null:
		if _nav_inset < 0.0:
			_nav_inset = NavDock.gesture_inset(get_viewport())
		var inset := _nav_inset
		if int(_nav_box.content_margin_bottom) != _nav_pad_bottom() + int(inset):
			_nav_box.content_margin_bottom = _nav_pad_bottom() + int(inset)
			nb.update_minimum_size()   # (the bar grows upward: anchored to the bottom)
		_nav_dock.bottom_pad = float(int(inset))
	# The crystal bar: each icon's size and lift follow the socket (the open one and the one it just left)
	if _nav3 and _nav_dock != null and NavDock.is_floating():
		for tab in NAV_TABS:
			var ic := _nav_icons.get(tab) as NavIcon
			if ic == null:
				continue
			var btn := _nav_btn(tab)
			ic.seat = _nav_dock.seat_of(btn) if (tab == _nav_active or tab == _nav_prev) else 0.0
			var d := btn.get_node_or_null("Dot") as Control
			if d != null:   # the red dot rides the icon's top-right shoulder
				var dp := ic.dot_point() - Vector2(5.0, 5.0)
				if d.position != dp or d.size != Vector2(10.0, 10.0) or d.anchor_right != 0.0 or d.anchor_bottom != 0.0:   # (only on a change: 2026-12-02 perf audit)
					d.set_anchors_preset(Control.PRESET_TOP_LEFT)
					d.position = dp
					d.size = Vector2(10.0, 10.0)
	# Keep the Home buttons above the nav bar and its notch.
	var pad := int(nb.size.y + NAV_BUMP + 10.0)
	if $Safe.get_theme_constant("margin_bottom") != pad:
		$Safe.add_theme_constant_override("margin_bottom", pad)
	# Menu screens fill the area above the nav bar.
	if _view_container != null:
		# the page fills the screen right to the top, behind the cutout (Rudy 2026-11-26: it was cut off in a
		# box under the camera); each page keeps its own buttons below the cutout (its top margin)
		_view_container.position = Vector2.ZERO
		_view_container.size = Vector2(size.x, nb.get_global_rect().position.y)
	if _frame != null:
		_frame.visible = $Safe.visible
		if _top_bar_node == null:
			_top_bar_node = $Safe/Home.find_child("TopBar", true, false) as Control   # (Home V4: inside the column; found once)
		var tb := _top_bar_node
		if tb != null and is_instance_valid(tb):
			_frame.line_top_y = tb.get_global_rect().end.y + 10.0
		_frame.line_bottom_y = nb.get_global_rect().position.y - NAV_BUMP + 2.0
	# Tell the wallpaper where the world's zone is (Home V4: between the top bar and the mission card; it takes the spare
	# height). The far fight stands in it: its horizon just above the card, the bugs fading in under the zone's top.
	if $Safe.visible and _world_zone != null:
		_fit_v4()
		var wz := _world_zone.get_global_rect()
		var wtop := wz.position.y
		if _mid_scroll != null:   # (while the middle scrolls, the zone's top may pass under the top bar: the world starts below the bar)
			wtop = maxf(wtop, _mid_scroll.get_global_rect().position.y)
		$AFK.set_world(wtop, wz.end.y)
		$AFK.play_top = wz.end.y   # the far hero's feet stay clear of the mission card
	elif $Safe.visible and _stage_block != null:   # (the old look)
		$AFK.fly_top = _stage_block.get_global_rect().end.y + 30.0
		$AFK.menu_floor = _stage_block.get_global_rect().end.y
		$AFK.fly_bottom = _action_row.get_global_rect().position.y - 24.0
	# Keep each nav button centred in its slot (x only; tweens own y and scale).
	for tab in NAV_TABS:
		var btn := _nav_btn(tab)
		var cx := ((btn.get_parent() as Control).size.x - btn.size.x) / 2.0
		if absf(btn.position.x - cx) > 1.0:
			btn.position.x = cx

# ----------------------------------------------------- stage / mode / panels

func _update_stage_label() -> void:
	var is_elite := mode == "Elite"
	var sec := StageData.sector(stage)
	_mode_tag.text = "%s %d  ·  %s  ·  WEAK TO %s" % ["ELITE" if is_elite else "STANDARD", stage, String(StageData.area(stage).name).to_upper(), Heroes.element_name(Heroes.family(stage).weak).to_upper()]   # the element to bring (heroes)
	_weak_icon.texture = UIKit.element_icon(String(Heroes.family(stage).weak))
	var psv := Progress.read()
	_paint_weak(psv)
	_mode_tag.add_theme_color_override("font_color", PURPLE if is_elite else CYAN)
	_stage_btn.text = StageData.stage_name(stage)
	_paint_map_chip(psv)   # (the gold "something waits" dot on Map)
	_stage_btn.modulate.a = 1.0 if stage <= _top_stage() else 0.5
	_paint_twist(0 if is_elite else Heat.for_fight(psv, stage))
	_paint_intel()
	if _action_row != null and _action_row.get_child_count() > 0:
		var fb := _action_row.get_child(0)
		if fb.has_method("refresh"):
			fb.call("refresh")   # FIGHT's Fuel cost follows the stage (it is drawn only on a change)
		else:
			(fb as CanvasItem).queue_redraw()
	if UIKit.CLEAN:
		# no "WEAK TO" words: the element chip says it (Rudy, dev209); Elite says so in words, the world wears its hue
		_mode_tag.text = "%s %d  ·  %s" % ["ELITE" if is_elite else "STAGE", stage, String(StageData.area(stage).name).to_upper()]
		_mode_tag.add_theme_color_override("font_color", UIKit.T_TEXT2)
		var hh := 0 if is_elite else Heat.for_fight(psv, stage)   # HEAT: PLAY fights at the planet's pick: say so here
		if hh > 0:
			_mode_tag.text = "STAGE %d  ·  HEAT %d" % [stage, hh]
			_mode_tag.add_theme_color_override("font_color", Heat.COL)
		_stage_btn.add_theme_color_override("font_color", UIKit.T_TEXT)
	# Elite look (Rudy, dev167): a purple hue over the world, and the stage name in a frame
	# coloured by the mode
	if _elite_tint:
		if _tint_tw != null and _tint_tw.is_valid():
			_tint_tw.kill()   # one tween owns the hue (every call used to stack another on top)
		_tint_tw = _elite_tint.create_tween()
		_tint_tw.tween_property(_elite_tint, "color:a", 0.18 if is_elite else 0.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var fc: Color = PURPLE if is_elite else CYAN
	if not UIKit.CLEAN:
		for st in ["normal", "hover", "pressed"]:
			_stage_btn.add_theme_stylebox_override(st, UIKit.box(Color(fc, 0.10), Color(fc, 0.75), 12))
	_paint_segment(_std_btn, not is_elite, true)
	_paint_segment(_elite_btn, is_elite, false)
	$AFK.set_elite(is_elite)
	$AFK.set_stage(stage)
	var w := StageData.waves(stage)
	var kinds := {}
	for wv in w:
		for entry in wv:
			kinds[entry[0]] = true
	_info_text = "%s %d: %s\nSector: %s\nWaves: %d\nEnemies: %s\nBest run: Score %d, Kills %d" % [
		"Elite" if is_elite else "Standard", stage, StageData.stage_name(stage), sec.name, w.size(), ", ".join(kinds.keys()).replace("_", " "), best_score, best_kills]
	_info_text += "\nFamily: %s  ·  %s" % [Heroes.family(stage).name, Heroes.family_text(stage)]   # the element to bring (heroes, dev172)

func _paint_segment(b: Button, selected: bool, left: bool) -> void:
	if UIKit.CLEAN:
		# (Home V4, tokens) the picked half is a light capsule with dark words, the other half quiet words on the well: the
		# same for Standard and Elite (Elite's purple lives in the world: the EliteTint over the battle). Selected is a fill
		# and an ink, never a border alone.
		# H7 (8 Dec): the picked half wears the kit's SELECTED mark, the same as an open tab (tab_strip.gd): the selection
		# FILL (T_SEL_FILL), its selection-blue edge and the bright name; it was a white pill with dark words.
		var cap := UIKit.box(UIKit.T_SEL_FILL if selected else Color(UIKit.T_SEL_FILL, 0.0), Color(UIKit.T_SELECT, 0.7 if selected else 0.0), 19, 1 if selected else 0)   # half of 38: a capsule
		cap.content_margin_left = 14
		cap.content_margin_right = 14
		cap.content_margin_top = 0
		cap.content_margin_bottom = 0
		cap.expand_margin_top = -(maxf(b.custom_minimum_size.y, 44.0) - 38.0) * 0.5   # drawn 38 inside the button (size check 2026-12-03; TAP_MIN 8 Dec)
		cap.expand_margin_bottom = cap.expand_margin_top
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, cap)
		var ink: Color = UIKit.T_TEXT if selected else UIKit.T_TEXT2
		b.add_theme_color_override("font_color", ink)
		b.add_theme_color_override("font_hover_color", ink if selected else UIKit.T_TEXT)
		b.add_theme_color_override("font_pressed_color", ink)
		return
	var s := StyleBoxFlat.new()
	s.bg_color = Color(PURPLE if not left else CYAN, 0.32) if selected else Color(0, 0, 0, 0)
	s.corner_radius_top_left = 14 if left else 0
	s.corner_radius_bottom_left = 14 if left else 0
	s.corner_radius_top_right = 0 if left else 14
	s.corner_radius_bottom_right = 0 if left else 14
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, s)
	b.add_theme_color_override("font_color", Color.WHITE if selected else MUTED)
	b.add_theme_color_override("font_hover_color", Color.WHITE)

func _set_mode(m: String) -> void:
	if m == "Elite" and not elite_unlocked:
		_mode_tag.text = "ELITE OPENS AFTER STAGE %d" % Unlocks.stage_of("elite")
		_mode_tag.add_theme_color_override("font_color", GOLD)
		_tag_timer = get_tree().create_timer(1.8)
		_tag_timer.timeout.connect(_update_stage_label)
		return
	var changed := m != mode
	_stage_of[mode] = stage
	mode = m
	stage = clampi(int(_stage_of.get(m, _top_stage())), 1, _top_stage())
	_write_selection()
	if not changed or Perf.lite() or not is_inside_tree():
		_update_stage_label()
		return
	# MOTION (2026-11-28): Standard <-> Elite was a hard cut. The switch itself answers at once; the words of the
	# stage block dip out (0.08 s), change while unseen and come back (0.16 s) as the purple hue crosses the world.
	_paint_segment(_std_btn, mode != "Elite", true)
	_paint_segment(_elite_btn, mode == "Elite", false)
	var parts: Array = [[_mode_tag, "self_modulate:a"], [_weak_icon, "self_modulate:a"], [_stage_btn, "self_modulate:a"], [_intel_btn, "modulate:a"], [_twist_box, "modulate:a"], [_goal_btn, "modulate:a"]]   # (the goal line moves up or down when the twist row comes or goes: unseen)
	if _mode_tw != null and _mode_tw.is_valid():
		_mode_tw.kill()
	_mode_tw = create_tween()
	for target in [0.0, 1.0]:
		var first := true
		for p in parts:
			if p[0] == null:
				continue
			var step: PropertyTweener = _mode_tw.tween_property(p[0], p[1], target, 0.08 if target == 0.0 else 0.16) if first else _mode_tw.parallel().tween_property(p[0], p[1], target, 0.08 if target == 0.0 else 0.16)
			step.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			first = false
		if target == 0.0:
			_mode_tw.tween_callback(_update_stage_label)

func _dbg_mode(m: String = "Elite") -> void:   # capture hook: CAP_CALL="_dbg_mode|Elite"
	_set_mode(m)

# the highest stage you may pick in this mode: Elite has its own ladder
func _top_stage() -> int:
	return elite_stage_unlocked if mode == "Elite" else stage_unlocked

# the next goal chip under the stage (Goals.next): what to do now, or the next stage that opens something
var _spot_goal_kept := false   # this visit shows the Spotlight line (once a day, Spotlight.goal_due): it stays until Home is left
func _paint_goal(s: Dictionary) -> void:
	if _goal_btn == null:
		return
	_goal = Goals.next(s, _spot_goal_kept)
	if bool(_goal.get("spot", false)) and not _spot_goal_kept:   # THE WEEKLY SPOTLIGHT: its line is shown on this visit, today's one
		_spot_goal_kept = true
		var sd := Progress.read()
		Spotlight.goal_shown(sd)
		Progress.write(sd)
	_goal_btn.text = String(_goal.get("text", "")) + "   ›"
	# ASCEND LEFT HOME (2026-12-05, Luna's dev478 review, Rudy "Yes, tidy it"): "Rook is ready to ASCEND" is no line
	# here any more; the Heroes button of the bar and his face in the roster wear the gold up-arrow badge (_refresh_dots,
	# UIKit.ascend_badge). No other goal takes the line meanwhile: the top stays four rows.
	_goal_btn.visible = not _goal.is_empty() and not bool(_goal.get("ascend", false))
	if _goal_row != null:   # (Home V4) the row of Standard / Elite and the goal: gone when it holds neither (the world takes the room)
		_goal_row.visible = _goal_btn.visible or (_toggle != null and _toggle.visible)
	# NEXT UP (2026-12-02): the very next unlock, unless the goal line already names that stage; since 2026-12-05 a
	# quiet sub-line under the stage name (UIKit.next_line), no banner. Painted again only when it changes (2-s tick).
	if _next_slot != null and is_instance_valid(_next_slot):
		var nu := Unlocks.next_up(s)
		if not nu.is_empty() and int(_goal.get("stage", -1)) == int(nu.stage) and _goal_btn.visible:
			nu = {}
		# (first-hour review 7 Dec, finding 16: two lines pointing forward) the goal pill is already a stage line: no Next
		if not nu.is_empty() and _goal_btn.visible and _goal.has("stage") and Array(_goal.get("go", [])).is_empty():
			nu = {}
		# (fresh review, 11 Dec) no word of slot 2 while slot 1 is still empty: "New base slot: Slot 2" stood beside the
		# walk's "Your base awaits" and "Choose your first building". Once a building stands the line comes back as before.
		if not nu.is_empty() and String(nu.get("id", "")).begins_with("slot_") and not FM.owns_any(s):
			nu = {}
		if not nu.is_empty() and String(nu.when).begins_with("after stage") and stage == int(nu.stage) and mode != "Elite":   # (Rudy's 7 Dec note 6: Home shows the very stage that opens it; a replay or Elite keeps "after stage N")
			nu["when"] = "beat this stage"
		var key := "" if nu.is_empty() else "%s|%s" % [String(nu.get("name", "")), String(nu.get("when", ""))]
		if key != String(_next_slot.get_meta("key", "-")):
			_next_slot.set_meta("key", key)
			for c in _next_slot.get_children():
				_next_slot.remove_child(c)
				c.queue_free()
			var line := UIKit.next_line(nu)
			if line != null:
				_next_slot.add_child(line)
		_next_slot.visible = _next_slot.get_child_count() > 0

# Campaign PLAY: the fight is this stage, never a mode request left in the save (Promotion.clear_ask)
func _clear_ask() -> void:
	var d := Progress.read()
	if Promotion.clear_ask(d):
		Progress.write(d)

func _on_goal() -> void:
	if _goal.has("scene"):   # a page of its own (Research, Season)
		_smooth_change_scene(String(_goal.scene))
		return
	var go: Array = _goal.get("go", [])
	if _goal.has("heat_planet"):   # HEAT: the boss stage selected, then the Campaign map on that planet's Heat sheet (its + opens the step the line names)
		if mode != "Normal":
			_set_mode("Normal")
		stage = clampi(int(_goal.get("stage", stage)), 1, _top_stage())
		_write_selection()
		get_tree().root.set_meta("campaign_heat", int(_goal.heat_planet))
		_smooth_change_scene("res://stage_map.tscn")
		return
	if go.is_empty():   # a stage to clear: select it (or the furthest one open)
		if mode != "Normal":
			_set_mode("Normal")
		stage = clampi(int(_goal.get("stage", stage)), 1, _top_stage())
		_write_selection()
		_update_stage_label()
		return
	if String(go[1]) != "":
		get_tree().root.set_meta(String(go[1]), int(go[2]))
	if _goal.has("hero"):   # a goal that names another hero: the Heroes page opens on him (gear.gd _ready), not on the one on duty
		get_tree().root.set_meta("gear_hero", String(_goal.hero))
	if _goal.has("offers"):   # a free pack: Store > Offers on its own section
		get_tree().root.set_meta("offers_tab", int(_goal.offers))
	if int(_goal.get("base_slot", -1)) >= 0:   # "A base slot is free": the Base tab opens on that empty pod (base_tab.gd)
		get_tree().root.set_meta("base_slot", int(_goal.base_slot))
	_on_nav_tap(String(go[0]), NAV_PATHS[String(go[0])])

func _paint_twist(hh: int = 0) -> void:
	if _twist_box == null:
		return
	for c in _twist_box.get_children():
		_twist_box.remove_child(c)
		c.queue_free()
	# HEAT (hh > 0): the fight has the step's own twists and pay, never today's pair (battle.gd _start_stage)
	var tw: Array = (Heat.mods(hh) if hh > 0 else Promotion.stage_twist(stage)) if mode == "Normal" else []
	var pay_k: float = Heat.pay(hh) if hh > 0 else Promotion.TWIST_COINS
	if not UIKit.CLEAN:
		_twist_box.visible = not tw.is_empty() or hh > 0
		if not _twist_box.visible:
			return
		if not tw.is_empty():
			_twist_box.add_child(Promotion.mods_row(tw, 11, 18.0))
		_twist_box.add_child(UIKit.iconed(UIKit.ic("ic_coin", "ui_coin"), "+%d%%" % roundi((pay_k - 1.0) * 100.0), 11, UIKit.GOLD, 16.0))
		return
	# HOME V4: WHAT MATTERS FOR THIS FIGHT, as chips: the threat first (the boss, then the stage's strongest trait:
	# StageIntel.tags, the same words as the Enemies sheet), then today's twists (a boost in green, a catch in red, each
	# with its icon and its name: never a colour alone) and the coins they add
	var chips: Array = []
	# (not in the first fights: the first Home is the first-fight goal and FIGHT, quiet_home; the Enemies sheet still says it)
	var tags: Array = [] if quiet_home(Progress.read()) else StageIntel.tags(stage)
	# (H2: small, neutral, still; "Mini-boss" / "Boss" from StageIntel.tags; three at most, two on a day with twists so
	# the chips keep to one line: a third threat pushed the coin chip onto a line of its own)
	for i in mini(tags.size(), THREAT_MAX if tw.is_empty() and hh <= 0 else THREAT_WITH_TWISTS):
		chips.append(_v4_chip(null, String(tags[i].name), UIKit.T_TEXT))
	for m in tw:
		if Promotion.MODS.has(m):
			chips.append(_v4_chip(Promotion.mod_icon(m), String(Promotion.MODS[m].name), UIKit.T_UPGRADE if bool(Promotion.MODS[m].good) else UIKit.T_WARN_TEXT))
	if not tw.is_empty() or hh > 0:
		chips.append(_v4_chip(UIKit.ic("ic_coin", "ui_coin"), "+%d%%" % roundi((pay_k - 1.0) * 100.0), UIKit.T_TEXT))
	for c in chips:
		_twist_box.add_child(c)
	_twist_box.visible = not chips.is_empty()
	_place_twists()

# SHORT SCREENS, THE MISSION CARD COMPACTS (spec 1.12, after the decoration): the chips join the Enemies row when they fit
# there (the row is one line shorter); else, and on a tall screen, they keep their own row under it
func _place_twists() -> void:
	if _twist_box == null or _face_row == null or _stage_block == null:
		return
	var inline := false
	# (fresh review, 11 Dec) on a tall screen too: a lone threat chip ("Swarm", no icon) on a line of its own under the
	# Enemies row read like stray text (through the Supply Pod moment's dim, like a caption under the Commander). On the
	# Enemies row it reads as what it is, a property of the enemies. Chips that do not fit keep their own row, as before.
	if _twist_box.visible:
		# (the row has no honest width before Home is laid out: 32 px on the first paint; then the card's inner width is used)
		var room := _face_row.size.x if _face_row.size.x > 120.0 else maxf((size.x if size.x > 0.0 else 480.0) - 64.0, 280.0)
		var need := _intel_btn.get_combined_minimum_size().x + 8.0 + 8.0
		if _el_btn != null and _el_btn.visible:
			need += _el_btn.get_combined_minimum_size().x + 8.0
		for c in _twist_box.get_children():
			need += (c as Control).get_combined_minimum_size().x + 6.0
		inline = need <= room
	var want: Node = _face_row if inline else _stage_block
	if _twist_box.get_parent() != want:
		_twist_box.get_parent().remove_child(_twist_box)
		want.add_child(_twist_box)
		if inline:
			want.move_child(_twist_box, 1)   # (after the Enemies button, before the spacer and the element chip)
		else:
			want.move_child(_twist_box, _face_row.get_index() + 1)
	_twist_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER

# one chip of the mission card: a small sunk pill, an icon (or none) and a word
func _v4_chip(icon: Texture2D, text: String, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UIKit.pill(UIKit.T_INSET, 12, Vector2(8, 3))
	p.add_theme_stylebox_override("panel", sb)
	if icon != null:
		var row := UIKit.iconed(icon, text, 11, col, 16.0)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(row)
	else:
		p.add_child(UIKit.label(text, 11, col))
	return p

func _change_stage(d: int) -> void:
	stage = clampi(stage + d, 1, _top_stage())
	_write_selection()
	_update_stage_label()

func _write_selection() -> void:
	var data := {}
	if SaveIO.exists():
		var f := FileAccess.open("user://skybound_save.json", FileAccess.READ)
		if f:
			var d = SaveIO.read()
			if typeof(d) == TYPE_DICTIONARY:
				data = d
				DevTools.on = bool(d.get("dev_mode", false))
	data["selected_stage"] = stage
	data["selected_elite"] = mode == "Elite"
	# each ladder keeps its own pick (_stage_of); BOTH are written every time (round 4 review: the one you left lived only in memory)
	_stage_of[mode] = stage
	for k in [["Normal", "stage_std"], ["Elite", "stage_elite"]]:
		if _stage_of.has(String(k[0])):   # (a ladder never picked keeps no key: switching to it starts at its top stage)
			data[String(k[1])] = int(_stage_of[String(k[0])])
	SaveIO.write(data)   # the safe write (save_io.gd)

func _set_home_visible(visible: bool) -> void:
	# Home content on/off. The nav stays. In menu views the wallpaper stays on screen,
	# frozen, under the frosted glass (_frost), so every menu sits in the game's world.
	$Safe.visible = visible
	$Dim.visible = visible
	# dev146: the frosted-glass blur (a 17-tap full-screen shader every frame) stays OFF now
	# that every menu page draws its own planet wallpaper over it (MenuBackdrop); the biggest
	# single GPU cost in the menus, for nothing visible. The node stays for pop-ups later.
	if _frost != null:
		_frost.visible = false
	if visible:
		$AFK.process_mode = Node.PROCESS_MODE_INHERIT
		$AFK.visible = true
	else:
		_hide_panels()
		$AFK.process_mode = Node.PROCESS_MODE_DISABLED
		$AFK.visible = false   # a page covers it with its own wallpaper: do not draw the battle underneath (heat, Rudy dev265)

# a pod opening (ChestReveal, it marks itself "sheet_cover") is on the screen and not already closing
func _pod_show_up() -> bool:
	return _pod_show() != null

func _pod_show() -> Node:
	for n in get_tree().get_nodes_in_group("sheet_cover"):
		var o := n as ChestReveal.Opening
		if o != null and not o.closing and not o.is_queued_for_deletion() and o.is_visible_in_tree():
			return o
	return null

func _on_nav_tap(tapped: String, path: String) -> void:
	# A TAP IS NEVER LOST (Rudy 2026-12-02: "sometimes I have to click 2 or 3 times"): a tap made while a page
	# is still changing is kept and carried out when the change ends (it used to be dropped). (A bar button of
	# the tab already open does nothing: _setup_nav.)
	var pod := _pod_show()
	if pod != null:   # (size check 2026-12-03) a pod opening is on: a bar tap would cut the show off, so it waits
		# (overnight review 2026-12-05: it used to be dropped here) kept, and carried out when the opening has gone
		# (an "open again" puts up the next one first: the tap then waits for that one)
		_nav_queued = [tapped, path]
		_nav_modals = _modal_ids()   # (second look 2026-12-05) the pop-ups already up now: only one put up AFTER this counts
		_nav_wait_pod(pod)
		return
	if _transitioning:
		_nav_queued = [tapped, path]
		return
	Sfx.play("tap")
	# on Home, the gold Battle tile is the Play button: tapping it starts the battle
	if tapped == "NavBattle" and _current_view == null:
		if UIKit.CLEAN:   # already Home: the round PLAY starts a fight, the tab just stays lit
			return
		if not Energy.try_play(self, mode == "Elite", stage):   # a stage costs power tokens (stages 1-5 free)
			return
		_spawn_spark_burst(_nav_btn("NavBattle"))
		_smooth_change_scene("res://battle.tscn")
		return
	_transitioning = true
	_stop_nav_pulse()
	# The finger is answered AT ONCE: the tapped icon lights and its name shows on this very frame, before
	# the page is built (on a phone the Heroes page takes about 0.3 s; with no sign the tap was felt, people
	# tapped again).
	if _nav3:
		for tab in NAV_TABS:
			(_nav_icons[tab] as NavIcon).set_open(tab == tapped, false)
			_paint_nav_label(tab, tab == tapped)
	await get_tree().process_frame
	if not is_inside_tree():
		return   # (review of pn_menus: Home was replaced in that frame, a page button's own scene change; the second wait raised a script error)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if tapped != "NavBattle" and _page_waits(path):   # not read from disk yet (tapped in Home's first seconds): no freeze, see _load_page
		var ups := _modal_ids()
		await _load_page(path)
		if not is_inside_tree():
			return
		# (review of pn_menus, 10 Dec) HOME PUT UP A POP-UP WHILE THE TAP WAITED (its arrival moments come at 0.5-0.7 s: a
		# new hero, a stage offer, what is new; measured: "A NEW HERO JOINS YOU" stood over Home and the Store page slid in
		# under it). The pop-up belongs to Home, so the tap gives way, as a bar tap kept through a pod opening does
		# (_nav_after_pod): the bar lights what is open again, and the player taps when the pop-up is done.
		var came := _popup_open()
		for n in _modals_up():
			if not ups.has(n.get_instance_id()):
				came = true
		if came:
			var open_tab: String = _current_view_name if (_current_view != null and _current_view_name != "") else "NavBattle"
			if _nav3:
				for tab in NAV_TABS:
					(_nav_icons[tab] as NavIcon).set_open(tab == open_tab, false)
					_paint_nav_label(tab, tab == open_tab)
			_nav_queued = []
			_transitioning = false
			_start_nav_pulse(open_tab)
			return
	# The page is built FIRST, at the tap, while nothing moves yet; the bar and the page then move together,
	# a frame later, so the build can never eat the start of an animation (a long frame makes a tween jump).
	# It used to wait 0.3 s for the icons and then build: the build hitched right in the middle of the motion.
	# the new page comes in from the side of the tab that was tapped, the old one leaves the other way, so the
	# page and the bar's gliding notch agree (2026-12-02 motion pass; UIKit.nav_dir, read by enter and leave)
	var was_i: int = NAV_TABS.find(_current_view_name if _current_view_name != "" else "NavBattle")
	var now_i: int = NAV_TABS.find(tapped)
	UIKit.nav_dir = signi(now_i - was_i) if (was_i >= 0 and now_i >= 0) else 0
	if tapped == "NavBattle":
		_show_home()
	else:
		_show_view(tapped, path)
	UIKit.nav_dir = 0
	await get_tree().process_frame
	var edge := -1 if tapped == "NavStore" else (1 if tapped == "NavQuests" else 0)
	var tapped_btn := _nav_btn(tapped)
	if not _nav3:
		_icon_fx(tapped, tapped_btn)
	# The notch glides along the bar; it is part of the bar's own outline.
	_nav_dock.slide_to_tab(tapped_btn, edge)
	if _nav_active != tapped:
		_nav_prev = _nav_active
	# Icons: the tapped one lights up and lifts (small bounce), the rest dim and settle.
	var tw := create_tween().set_parallel(true)
	if _nav3:   # Luna's icons: the tapped one turns to colour and plays its move, the rest go grey
		tw.tween_interval(0.15)
		for tab in NAV_TABS:
			(_nav_icons[tab] as NavIcon).set_open(tab == tapped, tab == tapped)
			_paint_nav_label(tab, tab == tapped)
	for tab in (NAV_TABS if not _nav3 else []):
		var b := _nav_btn(tab)
		var on: bool = tab == tapped
		b.pivot_offset = b.size / 2.0
		tw.tween_property(b, "modulate", Color.WHITE if on else NAV_DIM, 0.25)
		tw.tween_property(b, "position:y", NAV_LIFT if on else 0.0, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "scale", Vector2.ONE * (1.08 if on else 1.0), 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_paint_nav_label(tab, on)
	_nav_active = tapped
	_refresh_nav_layers(tapped)
	await tw.finished
	_transitioning = false
	_start_nav_pulse(tapped)
	_run_nav_queued()

func _nav_wait_pod(pod: Node) -> void:
	if not pod.tree_exited.is_connected(_nav_after_pod):
		pod.tree_exited.connect(_nav_after_pod, CONNECT_ONE_SHOT | CONNECT_DEFERRED)   # (deferred: a page torn down with the hub runs nothing)

# A BAR TAP KEPT THROUGH A POD OPENING, when the opening has gone (second look 2026-12-05). The opening's close puts up
# its follow-up first, in the same frame: the next opening ("Open another": the tap waits for that one too), or a
# moment / drawer / question (a hero joins, the reward cards, "Open 10 more · 900?"). Changing the page then would
# tear that follow-up down a frame after it came up (and with a question, the purchase the player just asked for),
# so the tap is dropped: the player sees what came up and taps again when it is done.
func _nav_after_pod() -> void:
	if _nav_queued.is_empty() or not is_inside_tree():
		return
	var next_pod: Node = null
	for n in _modal_new():
		if n is ChestReveal.Opening:
			next_pod = n
		else:
			_nav_queued = []
			return
	if next_pod != null:
		_nav_wait_pod(next_pod)
		return
	_run_nav_queued()

# every pop-up on the screen: a pod opening or a Moment ("sheet_cover"), a drawer or a question ("kit_modal", UIKit)
func _modal_ids() -> Dictionary:
	var ids := {}
	for n in _modals_up():
		ids[n.get_instance_id()] = true
	return ids

func _modals_up() -> Array[Node]:
	var out: Array[Node] = []
	for g in ["sheet_cover", "kit_modal"]:
		for n in get_tree().get_nodes_in_group(g):
			if not n.is_queued_for_deletion() and n.is_inside_tree() and not out.has(n):
				var o := n as ChestReveal.Opening
				if o != null and o.closing:
					continue
				out.append(n)
	return out

# the pop-ups put up since the bar tap was kept
func _modal_new() -> Array[Node]:
	var out: Array[Node] = []
	for n in _modals_up():
		if not _nav_modals.has(n.get_instance_id()):
			out.append(n)
	return out

# the tap made during a page change or a pod opening, carried out now
func _run_nav_queued() -> void:
	if _nav_queued.is_empty() or _transitioning or not is_inside_tree():
		return   # (still changing: the change's own end runs it)
	var q: Array = _nav_queued
	_nav_queued = []
	var same: bool = String(q[0]) == _current_view_name and (_current_view != null or String(q[0]) == "NavBattle")
	if not same:   # (a second tap on the tab just opened would build it again and lose its sub-page)
		_on_nav_tap(String(q[0]), String(q[1]))

# A GUIDE OR A HINT CARD BELONGS TO THE PAGE IT IS ABOUT (FIRST-HOUR FIXES (g)): a page change closes it (the stage-7 map
# guide followed him to Heroes and sat over LEVEL UP beside that page's own guide). Not marked seen: it plays again.
func _close_guides() -> void:
	var t := Hints.tour_on(self)
	if t != null:
		t.queue_free()
	Hints.close_card(self)

func _show_home() -> void:
	_close_guides()
	if _current_view != null:
		UIKit.leave(_current_view)   # sinks and fades out (dev157), then frees itself
		_current_view = null
	_current_view_name = "NavBattle"
	_set_home_visible(true)
	call_deferred("_home_tips")
	call_deferred("_fuel_pending")   # Fuel earned on a tab (a career quest, the Daily pack) flies in now
	# Home itself comes back with a short fade so the hand-off is seamless
	$Safe.modulate.a = 0.0
	$Safe.create_tween().tween_property($Safe, "modulate:a", 1.0, 0.22)

func _show_view(view_name: String, path: String) -> void:
	_close_guides()
	if _current_view != null:
		UIKit.leave(_current_view)
		_current_view = null
	var view = packed(path).instantiate()   # (loaded ahead by _warm_pages)
	_current_view = view
	_current_view_name = view_name
	get_tree().create_timer(0.45).timeout.connect(_announce_new.bind(view_name))   # what is new on this tab, told here (Unlocks)
	_view_container.add_child(view)
	# Back button: views were built standalone, so their Back handler
	# reloads Hub via change_scene_to_file. Inside View Manager that
	# would lose the persistent nav, so disconnect it here (views
	# themselves are NOT edited, standalone behaviour unchanged) and
	# route Back through the nav tap to Home, which also re-lights
	# Battle, moves the notch, and restarts the pulse.
	# Inside Home the Back button is hidden (Rudy, dev107): the Battle tab goes back. It
	# stays wired to Home in case a screen shows it again.
	var back = view.find_child("BackButton", true, false)
	if back != null:
		back.visible = false
		for conn in back.pressed.get_connections():
			back.pressed.disconnect(conn["callable"])
		back.pressed.connect(func(): _on_nav_tap("NavBattle", ""))
	_set_home_visible(false)

func _stop_nav_pulse() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = null

func _start_nav_pulse(tab: String = "NavBattle") -> void:
	# Gemini pulse batch, adapted: scale breathing only (1.08 -> 1.11
	# -> 1.08, 2.0s loop, dev42 slower/smaller for a smooth breath
	# instead of a bounce), NOT modulate, so it cannot fight the
	# unified dull inactive set. Dev43: pulse follows the active tab
	# (Battle on Home, Gear/Store/etc. in their views), not just
	# Battle; _on_nav_tap kills it first so it cannot fight the
	# tap tween's scale, and _show_home/_show_view restart it.
	_stop_nav_pulse()
	if _nav3:   # NavIcon floats the open icon itself
		return
	var _b := _nav_btn(tab)
	_b.scale = Vector2(1.08, 1.08)
	_pulse_tween = create_tween()
	_pulse_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.set_loops(1000)
	_pulse_tween.tween_property(_b, "scale", Vector2(1.11, 1.11), 1.0)
	_pulse_tween.tween_property(_b, "scale", Vector2(1.08, 1.08), 1.0)

func _spawn_spark_burst(btn: Button) -> void:
	# Gemini spark batch, adapted: code-only dot burst, not
	# GPUParticles2D (no spark texture in the project, and a particle
	# node would be cut off by the scene change anyway). Dev42:
	# bigger, faster, unmissable during the 0.35s lift — 12 dots at
	# 10px (was 6px), out 38-62px (was 26-40), fade 0.35s (was 0.45),
	# plus a central flash that expands and fades in 0.3s. Burst
	# z_index 20 sits above the fade overlay, so it stays visible
	# into the fade, until the scene change frees it.
	var _c = btn.get_global_rect().get_center()
	var burst = Control.new()
	burst.name = "SparkBurst"
	burst.position = _c
	burst.z_index = 20
	add_child(burst)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var flash = ColorRect.new()
	flash.size = Vector2(24, 24)
	flash.position = Vector2(-12, -12)
	flash.color = Color(1, 1, 1, 1)
	burst.add_child(flash)
	tw.parallel().tween_property(flash, "size", Vector2(48, 48), 0.3)
	tw.parallel().tween_property(flash, "position", Vector2(-24, -24), 0.3)
	tw.parallel().tween_property(flash, "modulate:a", 0.0, 0.3)
	for i in 12:
		var dot = ColorRect.new()
		dot.size = Vector2(10, 10)
		dot.position = Vector2(-5, -5)
		dot.color = Color(0, 0.898, 1.0) if i % 2 == 0 else Color(1, 0.8, 0.3)
		burst.add_child(dot)
		var _ang = float(i) * 0.524 + 0.3
		var _dist = 38.0 + float(i % 4) * 8.0
		var _target = Vector2(cos(_ang), sin(_ang)) * _dist
		tw.parallel().tween_property(dot, "position", _target - Vector2(5, 5), 0.35)
		tw.parallel().tween_property(dot, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func(): burst.queue_free())

# ---- THE MAP CHIP (Rudy's phone notes 7 Dec, Modes 6; SETTLED-2026-12-07.md Modes 7) ----
# A dark pill right of the stage name: Luna's trail icon (icons/map_chip.png; the stage icon until she paints it) and
# "Map". It opens the Campaign map (Back comes Home). A gold dot while a star chest, a fresh story note or new
# bounties wait there (Campaign.map_dot, painted with the red dots). Once the bounties open, a one-step guide points
# at it (Hints "map_bounty").
const MAP_CHIP_W := 74.0
const MAP_TOUR_WAIT := 1.3   # (after the visit's moments, which start at 0.5-0.7 s)

func _make_map_chip() -> Button:
	var b := Button.new()
	b.name = "MapChip"
	b.custom_minimum_size = Vector2(MAP_CHIP_W, TAP_MIN)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "focus", "disabled"]:   # (Home V4: a raised button on the mission card, the house second rank)
		b.add_theme_stylebox_override(st, UIKit.pill(UIKit.T_RAISED, 17, Vector2.ZERO))
	b.add_theme_stylebox_override("pressed", UIKit.pill(UIKit.T_RAISED.lightened(0.12), 17, Vector2.ZERO))
	var row := UIKit.iconed(UIKit.ic("map_chip", "q_stage"), "Map", 14, UIKit.TEXT, 20.0)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_top = (TAP_MIN - 34.0) * 0.5   # (TAP_MIN tall to the finger, the pill drawn 34)
	row.offset_bottom = -(TAP_MIN - 34.0) * 0.5
	b.add_child(row)
	UIKit.tap_tall(b, TAP_MIN, 34.0)
	UIKit.press_fx(b)
	var dot := Panel.new()   # the gold "something waits" dot (not the red claim dot: nothing is claimed on Home)
	dot.name = "MapDot"
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ds := StyleBoxFlat.new()
	ds.bg_color = UIKit.GOLD
	ds.set_corner_radius_all(6)
	ds.set_border_width_all(2)
	ds.border_color = UIKit.INK
	ds.anti_aliasing = true
	dot.add_theme_stylebox_override("panel", ds)
	dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	dot.offset_left = -14.0
	dot.offset_right = -2.0
	dot.offset_top = 3.0
	dot.offset_bottom = 15.0
	dot.visible = false
	b.add_child(dot)
	b.pressed.connect(func(): _smooth_change_scene("res://stage_map.tscn"))
	return b

func _paint_map_chip(s: Dictionary) -> void:
	if _map_chip == null or not is_instance_valid(_map_chip):
		return
	# (Home V4: the name fills the row up to the arrows and Map, which stand at the card's right edge; a long name wraps)
	var dot := _map_chip.get_node_or_null("MapDot") as Control
	if dot != null:
		dot.visible = Campaign.map_dot(s) and not quiet_home(s)   # (no dots at all in the first fights: first-hour fixes (a))

# the one-step guide to the chip, once the first bounty is open (stage 6 cleared); not over a page or a pop-up.
# It waits until the visit's own moments have had their turn (the new hero at 0.6 s, a stage offer, NEW at 0.7 s:
# review 7 Dec, it opened in the first frame and the hero's moment came up on top of it) and gives way to any of them.
func _map_tour() -> void:
	if _map_chip == null or not is_instance_valid(_map_chip) or _current_view != null or _popup_open():
		return
	await get_tree().create_timer(MAP_TOUR_WAIT).timeout
	if not is_inside_tree() or _moment_visit or _map_chip == null or not is_instance_valid(_map_chip) or _current_view != null or _popup_open() \
			or not _map_chip.is_visible_in_tree() or not _modals_up().is_empty() or _transitioning:
		return
	var s := Progress.read()
	if Bounties.waiting(s) > 0 and Hints.tour_due(s, "map_bounty"):
		Hints.tour(self, "map_bounty", {"map": _map_chip})

func _smooth_change_scene(path: String) -> void:
	if _transitioning: return
	_transitioning = true
	UIKit.go(self, path)   # the shared veil (Flow) covers the whole screen

func _hide_panels() -> void:
	if _popup_layer != null and is_instance_valid(_popup_layer):
		UIKit.close_sheet(_popup_layer)
	_popup_layer = null
	_settle_pod()

# A glass pop-up over Home in the menus' look (dev140; replaces the old grey scene panels):
# a title, a few lines, optional buttons [[label, callable], ...] and Close. A tap outside
# closes it too.
# (2026-11-30: every Home pop-up is the STANDARD SHEET, UIKit.sheet. `extra` = more of its keys:
# pic, sub, chips, bar, rows, main ...)
func _side_popup(title: String, body: String, actions: Array = [], extra: Dictionary = {}) -> void:
	_hide_panels()
	var more: Array = []
	for a in actions:
		var fn: Callable = a[1]
		more.append([String(a[0]), func():
			_settle_pod()
			fn.call()])
	var o := {"title": title, "lines": Array(body.split("\n", false)), "more": more, "on_close": _settle_pod}
	o.merge(extra, true)
	if o.has("main"):   # a gold button from the caller settles the pod first, like the others
		var mfn: Callable = o.main[1]
		o["main"] = [String(o.main[0]), func():
			_settle_pod()
			mfn.call()]
	_popup_layer = UIKit.sheet(self, o).layer

# a pop-up of Home is open right now (a sheet button frees the layer without calling on_close)
func _popup_open() -> bool:
	return _popup_layer != null and is_instance_valid(_popup_layer) and not _popup_layer.is_queued_for_deletion() and not _popup_layer.has_meta("closing")

func _settle_pod() -> void:
	_popup_layer = null   # (the sheet closes itself)
	var cb := _find_button(self, "ChestButton")
	if cb != null:
		var prop := cb.get_node_or_null("Prop") as HomeProp
		if prop:
			prop.close()   # the pod settles shut once its sheet is gone

func _fade_in_overlay() -> void:
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 1)
	overlay.size = size
	add_child(overlay)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(overlay, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func(): overlay.queue_free())

# Every tab keeps its name under it (Luna's mockup): the active one bright, the others muted. The BATTLE name is
# lit exactly like every other tab's on every bar (thorn3, DESIGN-DECISIONS 9.g: it used to be gold on the crystal
# and the flat bar; gold is the ONE main action of a screen, FIGHT).
func _paint_nav_label(tab: String, on: bool) -> void:
	var l := _nav_label(tab)
	if NavDock.is_floating():
		# the crystal bar: every name shows; the open one lit (cyan, Battle too) with a soft glow, the others
		# a calm blue-grey that still reads on the dark glass
		var lit_c := Color(0.45, 0.9, 1.0)
		if NavDock.matte():
			# the matte bar (navbar, 9 Dec): the open tab's name in the primary text token on its selected seat, as a
			# selected pill's words are everywhere else; no glow, no gold (gold is the page's ONE main action)
			l.add_theme_color_override("font_color", UIKit.T_TEXT if on else UIKit.T_TEXT2)
			l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.0))
		else:
			l.add_theme_color_override("font_color", lit_c if on else Color(0.62, 0.70, 0.82))
			l.add_theme_color_override("font_shadow_color", Color(lit_c, 0.35) if on else Color(0, 0, 0, 0.0))
		if NAV_NAME_OPEN_ONLY:   # only the open tab's name shows; it fades in as the bowl arrives, the old one fades out
			var want := 1.0 if on else 0.0
			if not is_equal_approx(l.modulate.a, want):
				Motion.to(l, "modulate:a", want, Motion.FADE_SLOW)
		else:
			l.modulate.a = 1.0
		return
	if UIKit.CLEAN:
		# icons only; the open tab's name fades in under it (cyan for every tab, Battle too;
		# white inside the blue capsule)
		l.add_theme_color_override("font_color", Color(0.86, 0.97, 1.0) if NavDock.is_floating() else (Color(0.95, 0.98, 1.0) if _nav3 else CYAN))
		l.create_tween().tween_property(l, "modulate:a", 1.0 if on else 0.0, 0.22)
		return
	l.add_theme_color_override("font_color", CYAN if on else MUTED)
	l.modulate.a = 1.0 if on else 0.7

func _nav_btn(tab: String) -> Button:
	return $NavBar/NavVBox/NavRow.get_node("Slot%s/%s" % [tab.substr(3), tab]) as Button

func _nav_label(tab: String) -> Label:
	return $NavBar/NavVBox/NavLabelRow.get_node("Label%s" % tab.substr(3)) as Label



# Per-tab activation animation on the painted icon: a transform on the button
# plus a small drawn effect at the icon's "live" spot.
func _icon_fx(tab: String, b: Button) -> void:
	b.pivot_offset = b.size / 2.0
	var c := b.size * 0.5
	var L: Dictionary = _nav_layers.get(tab, {})
	var tw := create_tween()
	match tab:
		"NavGear":    # visor warms up: fades in, dips once, then full on with a flash
			if L.has("on"):
				L.on.modulate.a = 0.0
				tw.tween_property(L.on, "modulate:a", 0.6, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				tw.tween_property(L.on, "modulate:a", 0.4, 0.12).set_trans(Tween.TRANS_SINE)
				tw.tween_property(L.on, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
				tw.tween_callback(func(): IconFx.play(b, "flash", c + Vector2(0, -4), 0.5))
			tw.tween_property(b, "scale", Vector2(1.08, 1.08), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"NavBattle":  # the two rifles pull apart, swing, and clash with a spark
			if L.has("a"):
				for key in ["a", "b"]:
					L[key].pivot_offset = L[key].size / 2.0
				tw.tween_property(L.a, "rotation", -0.9, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(L.b, "rotation", 0.9, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(L.a, "position", L.a.position + Vector2(-6, 0), 0.22)
				tw.parallel().tween_property(L.b, "position", L.b.position + Vector2(6, 0), 0.22)
				tw.tween_property(L.a, "rotation", 0.12, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(L.b, "rotation", -0.12, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(L.a, "position", L.a.position, 0.16)
				tw.parallel().tween_property(L.b, "position", L.b.position, 0.16)
				tw.tween_callback(func(): IconFx.play(b, "spark", c, 0.45))
				tw.tween_property(L.a, "rotation", 0.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(L.b, "rotation", 0.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(b, "scale", Vector2(1.08, 1.08), 0.2)
		"NavStore":   # crate: closed, hops, opens with a beam of light
			if L.has("on"):
				L.on.modulate.a = 0.0
			tw.tween_property(b, "scale", Vector2(1.12, 0.92), 0.10)
			tw.tween_callback(func(): IconFx.play(b, "beam", c + Vector2(0, -6), 0.55))
			tw.tween_property(b, "scale", Vector2(1.02, 1.16), 0.12)
			if L.has("on"):   # the lid opens as a quick cross-fade during the hop
				tw.parallel().tween_property(L.on, "modulate:a", 1.0, 0.12)
			tw.tween_property(b, "scale", Vector2(1.08, 1.08), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"NavModes":   # the rings spin around the planet
			if L.has("rings"):
				L.rings.pivot_offset = L.rings.size / 2.0
				tw.tween_property(L.rings, "rotation", TAU, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tw.tween_callback(func(): L.rings.rotation = 0.0)
				tw.parallel().tween_property(L.rings, "scale", Vector2(1.18, 1.18), 0.4)
				tw.tween_property(L.rings, "scale", Vector2(1.0, 1.0), 0.4)
			tw.parallel().tween_property(b, "scale", Vector2(1.08, 1.08), 0.2)
		"NavQuests":  # the screen lights up and the check stamps in
			if L.has("lit"):
				L.lit.modulate.a = 0.0
				tw.tween_property(b, "scale", Vector2(0.94, 0.94), 0.06)
				tw.tween_callback(func(): IconFx.play(b, "ring", c + Vector2(4, -2), 0.4))
				tw.tween_property(L.lit, "modulate:a", 1.0, 0.15)
			tw.tween_property(b, "scale", Vector2(1.08, 1.08), 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ---- layered nav icons (Luna's state images) ----
const NAV_LAYERS := {
	"NavGear":   {"off": "gear_off", "on": "gear_on"},
	"NavStore":  {"off": "chest_closed", "on": "chest_open"},
	"NavModes":  {"planet": "modes_planet", "rings": "modes_rings"},
	"NavQuests": {"dim": "quests_dim", "lit": "quests_lit"},
	"NavBattle": {"a": "nav_battle_a", "b": "nav_battle_b"},
}

func _build_layered_nav_icons() -> void:
	if _nav3:   # Luna's round 2 icons replace the layered ones
		return
	for tab in NAV_LAYERS:
		var b := _nav_btn(tab)
		if b == null:
			continue
		b.icon = null
		var layers := {}
		for key in NAV_LAYERS[tab]:
			var tr := TextureRect.new()
			tr.texture = Icons.get_icon(NAV_LAYERS[tab][key])
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			tr.offset_left = 6; tr.offset_right = -6; tr.offset_top = 4; tr.offset_bottom = -4
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(tr)
			layers[key] = tr
			if key == "rings":
				tr.offset_left = -6; tr.offset_right = 6; tr.offset_top = -4; tr.offset_bottom = 4
			if key == "planet":
				tr.offset_left = 12; tr.offset_right = -12; tr.offset_top = 10; tr.offset_bottom = -10
			if key == "lit":
				# a gold check drawn over the lit screen so it stands out
				var chk := Control.new()
				chk.set_anchors_preset(Control.PRESET_FULL_RECT)
				chk.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chk.draw.connect(func():
					var c := chk.size * 0.5 + Vector2(2, -2)
					var pts := PackedVector2Array([c + Vector2(-9, 0), c + Vector2(-3, 6), c + Vector2(10, -7)])
					chk.draw_polyline(pts, Color(1.0, 0.8, 0.3, 0.35), 7.0, true)
					chk.draw_polyline(pts, Color(1.0, 0.85, 0.3), 3.2, true))
				tr.add_child(chk)
		_nav_layers[tab] = layers
	_refresh_nav_layers(_nav_active, false)

# The "on" picture (visor lit, crate open, screen lit) sits over the "off" one and
# fades; the off picture stays underneath, so switching tabs never cuts between
# images. The tab being opened is faded in by _icon_fx.
func _refresh_nav_layers(active: String, animate: bool = true) -> void:
	for tab in _nav_layers:
		var on: bool = active == tab
		var L: Dictionary = _nav_layers[tab]
		for key in ["on", "lit"]:
			if not L.has(key):
				continue
			var top: TextureRect = L[key]
			top.visible = true
			if not animate:
				top.modulate.a = 1.0 if on else 0.0
			elif not on and top.modulate.a > 0.0:
				create_tween().tween_property(top, "modulate:a", 0.0, 0.25)

func _chest_open_fx(hold: bool = false) -> void:
	var b := _find_button(self, "ChestButton")
	if b == null:
		return
	# Luna's chest lifts its lid and lets the light out (HomeProp.open), with a beam
	# and a little hop. hold = stays open until _hide_panels closes it.
	var prop := b.get_node_or_null("Prop") as HomeProp
	if prop:
		prop.open(hold)
	# (Home V4: the pod is a card now: the beam rises from Luna's pod, and the card answers with a small bump through
	# Motion, the house springs, instead of a tween's 8 % hop)
	IconFx.play(b, "beam", (prop.position + prop.size * 0.5 + Vector2(0, -8)) if prop else b.size * 0.5 + Vector2(0, -8), 0.5)
	var mo := UIKit.mo()
	if mo != null and not Perf.lite():
		b.pivot_offset = b.size * 0.5
		mo.to(b, "scale", Vector2(1.03, 1.03), UIKit.MotionT.POP)
		mo.then(b, "scale", func() -> void:
			if is_instance_valid(b):
				mo.to(b, "scale", Vector2.ONE, UIKit.MotionT.SETTLE))

func _find_button(n: Node, nm: String) -> Button:
	if n.name == nm and n is Button:
		return n
	# (phase 4) the engine's own search, the same order (depth first): the script walk over all of Home cost about 1 ms
	# of every Home sheet's opening (_side_popup -> _settle_pod looks for the pod button twice)
	for m in n.find_children(nm, "Button", true, false):
		return m as Button
	return null

# THE COME-BACK GIFT, NO SHEET (Rudy's phone notes 2026-12-05, item 1): a day or more away pays a small gift
# (Welcome.check grants it); Home flies it from the middle of the screen to the coin and crystal counters, which
# count up from what they showed (Rewards.small: the house SMALL reward, never blocks). A moment taking this visit
# (a new hero, an unlock, a stage offer: they open at 0.6-0.7 s) goes first: the gift flies once it has closed. Under
# a tab or a sheet it is simply in the wallet.
# THE COUNTERS NEVER RUN BACKWARDS (review of items 1-2): the gift is in the save before it flies, and the 2-second
# tick repainted the full totals behind a moment; the fly then started from the save less the gift, so the wallet fell
# by the gift and counted back up. Now, while the gift waits (_gift_hold), every repaint shows the wallet WITHOUT it,
# and while it counts in (_gift_flying) nothing else repaints the two counters.
var _gift_hold := {}
var _gift_flying := false

func _back_gift(gift: Dictionary, wait: float = 0.8) -> void:
	get_tree().create_timer(wait).timeout.connect(func():
		if not is_inside_tree():
			return
		if _current_view != null or _popup_open() or (int(gift.get("coins", 0)) <= 0 and int(gift.get("crystals", 0)) <= 0):
			_gift_hold = {}   # (under a tab or a sheet: simply in the wallet, shown at once)
			_on_energy_changed()
			return
		var mom := get_node_or_null("Moment")
		if mom != null:
			mom.tree_exited.connect(func():
				if is_inside_tree():
					_back_gift(gift, 0.5))
			return
		# (the wallet now, less the gift: what the counters show while it waits; they count up to the real totals)
		var sv := Progress.read()
		var before := {"coins": maxi(int(sv.get("coins", 0)) - int(gift.get("coins", 0)), 0), "crystals": maxi(int(sv.get("crystals", 0)) - int(gift.get("crystals", 0)), 0)}
		var c_end: int = int(before.coins) + int(gift.get("coins", 0))
		var x_end: int = int(before.crystals) + int(gift.get("crystals", 0))
		_gift_flying = true
		Rewards.small(self, Vector2(size.x * 0.5, size.y * 0.42), gift, {"before": before, "paint": func(c: int, x: int) -> void:
			if _coin_btn != null and is_instance_valid(_coin_btn):
				_coin_btn.text = _cur(c)
			if _crystal_btn != null and is_instance_valid(_crystal_btn):
				_crystal_btn.text = _cur(x)
			if c == c_end and x == x_end:   # landed: the counters follow the save again
				_gift_hold = {}
				_gift_flying = false}))

# EARNED FUEL FLIES IN (SETTLED-2026-12-07.md FIRST-HOUR FIXES (e)): a pilot level up, a first-hour career quest or the
# free Daily pack noted their Fuel in save "fuel_fly" (Energy.gain); on Home the bolts fly to the counter and "+30" shows
# on it as they land. It waits until nothing covers Home (a moment, a sheet, a tab); while it waits the counter shows the
# Fuel without it. Before Fuel is in use (no counter) it is simply in the bar.
var _fuel_hold := 0       # the Fuel still on its way (the counter leaves it out)
var _fuel_tries := 0

func _fuel_pending() -> void:
	var s := Progress.read()
	var n := int(s.get("fuel_fly", 0))
	if n <= 0 or _fuel_hold > 0:
		return
	if _energy_btn == null or not fuel_shown(s):
		s.erase("fuel_fly")
		Progress.write(s)
		return
	_fuel_hold = n
	_fuel_tries = 0
	_on_energy_changed()
	get_tree().create_timer(0.9).timeout.connect(_fly_fuel)

func _fly_fuel() -> void:
	if not is_inside_tree() or _fuel_hold <= 0:
		return
	if _current_view != null or _popup_open() or not _modals_up().is_empty() or _transitioning or not _energy_btn.is_visible_in_tree():
		_fuel_tries += 1
		if _fuel_tries > 40:   # (half a minute under a sheet: it is simply in the bar)
			_fuel_land(_fuel_hold, false)
			return
		get_tree().create_timer(0.7).timeout.connect(_fly_fuel)
		return
	var n := _fuel_hold
	var to := _energy_btn.get_global_rect().get_center() - global_position
	var from := Vector2(size.x * 0.5, size.y * 0.42)
	UIKit.fly_reward(self, Energy.bolt(), from, to, clampi(4 + n / 10, 4, 10), func() -> void: _fuel_land(n, true))

func _fuel_land(n: int, show: bool) -> void:
	var s := Progress.read()
	s.erase("fuel_fly")
	Progress.write(s)
	_fuel_hold = 0
	_on_energy_changed()
	if not show or _energy_btn == null or not is_instance_valid(_energy_btn):
		return
	# "+30" on the counter as it lands, rising a little and fading (the counter itself already shows the new total)
	var plus := UIKit.title("+%d" % n, 18, Energy.COL, HORIZONTAL_ALIGNMENT_CENTER)
	plus.name = "FuelPlus"
	plus.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	plus.add_theme_constant_override("outline_size", 5)
	plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plus.z_index = 60
	add_child(plus)
	var r := _energy_btn.get_global_rect()
	plus.size = Vector2(r.size.x, 24)
	plus.position = Vector2(r.position.x, r.end.y + 2.0) - global_position
	UIKit.pop_in(plus, 0.7)
	var wp: WeakRef = weakref(plus)
	get_tree().create_timer(1.1 if not Perf.lite() else 0.6).timeout.connect(func() -> void:   # (it rests on the counter, then fades: Motion)
		var pl := wp.get_ref() as Control
		if pl == null:
			return
		var mo := UIKit.mo()
		if mo == null:
			pl.queue_free()
			return
		mo.to(pl, "modulate:a", 0.0, UIKit.MotionT.FADE_SLOW)
		mo.then(pl, "modulate:a", pl.queue_free))
	var mo2 := UIKit.mo()
	if mo2 != null and not Perf.lite():   # the counter answers: a small bump (Motion's POP, then back)
		var eb := _energy_btn
		eb.pivot_offset = eb.size * 0.5
		mo2.to(eb, "scale", Vector2(1.12, 1.12), UIKit.MotionT.POP)
		mo2.then(eb, "scale", func() -> void:
			if is_instance_valid(eb):
				mo2.to(eb, "scale", Vector2.ONE, UIKit.MotionT.SETTLE))

func _dbg_fuel_fly(n = 30) -> void:   # capture hook: CAP_CALL="_dbg_fuel_fly|30" (the bolts fly to the counter)
	var s := Progress.read()
	Energy.gain(s, int(n))
	Progress.write(s)
	_fuel_pending()

# the fuel counter (Energy.WORD): tokens / max; and the top bar's coins and crystals with it
func _on_energy_changed() -> void:
	if _energy_btn == null:
		return
	var s := Progress.read()
	var e := Energy.update(s)
	_energy_btn.text = "%d/%d" % [maxi(e - _fuel_hold, 0), Energy.MAX]
	_load_save()
	# (2026-12-02 sweep: the coin pill kept the number it was built with: coins spent on a tab, claimed on Quests or
	# given by Welcome back never showed on Home until the next scene change, while the crystals did)
	if not _gift_flying:   # (a come-back gift counting in paints them itself; one still waiting is left out)
		if _coin_btn != null:
			_coin_btn.text = _cur(maxi(coins - int(_gift_hold.get("coins", 0)), 0))
		_crystal_btn.text = _cur(maxi(crystals - int(_gift_hold.get("crystals", 0)), 0))
	_energy_btn.visible = fuel_shown(s)
	_refresh_dots(s)
	_tick_save = s
	_tick_sig = "%d %s" % [SaveIO.writes, SaveIO._stat()]

# FUEL ONLY ONCE IT COSTS (2026-12-02 sweep): the counter stays off the top bar while every stage the player can
# pick is free (Energy.FREE_STAGES) and Patrol (which costs fuel) is not open, so a new player sees coins and
# crystals only. It comes with stage 5, the first stage that costs.
static func fuel_shown(s: Dictionary) -> bool:
	return Energy.in_use(s)

# The 2-second tick of the power counter and the red dots (performance pass 2026-11-30). It used to open
# and read the whole save twice every 2 seconds for as long as Home was on screen. Now it only LOOKS at
# the file's size and time: while nobody has written the save, the copy read last time is used again
# (the counter and the dots still move with the clock); a changed file is read as before.
var _tick_save := {}
var _tick_sig := ""

func _on_power_tick() -> void:
	if UIKit.mo() != null and UIKit.mo().count() > 0:
		return   # (phase 2: 1.5-3.5 ms of reading on this PC, a missed frame on the phone: never in the middle of a motion; the next tick catches up)
	if _energy_btn == null:
		return
	if _tick_save.is_empty() or ("%d %s" % [SaveIO.writes, SaveIO._stat()]) != _tick_sig:   # (every write made by the game is counted, so none is missed)
		_on_energy_changed()
		return
	_energy_btn.text = "%d/%d" % [maxi(Energy.update(_tick_save) - _fuel_hold, 0), Energy.MAX]
	_refresh_dots(_tick_save)

# Red dots (dev142): one rule, Progress.attention, feeds the nav tabs (Store, Gear, Quests)
# and the Home buttons (Daily = Quests, Gifts = today's gift, Patrol = something to collect).
# Called every 2 s with the energy counter and whenever Home comes back.
# the weakness pill tells how the hero ON DUTY fares on this planet, with no words: a green edge = his
# element is the one to bring, no edge = no bonus (ElementsChart.verdict; no red "weak here" since 2026-12-07)
var _weak_painted := 0   # the pill and the edge it was painted with last (the 2-second tick repaints only a change:
var _weak_edge := Color(-1, -1, -1, -1)   # five new boxes every tick re-ran its theme and surface, 2026-12-02 perf audit)

func _paint_weak(s: Dictionary) -> void:
	if _el_btn == null or not is_instance_valid(_el_btn) or _weak_icon == null or not is_instance_valid(_weak_icon):
		return
	# (first-hour review 7 Dec, finding 2: the element chip showed a system nobody had met yet) only once Elements open
	_el_btn.visible = Unlocks.open(s, "elements")
	var m :=Heroes.element_mult(Heroes.element_of(Heroes.selected(Heroes.read(s))), stage)
	var strong := m > 1.0
	var edge: Color = ElementsChart.GREEN if strong else Color(0, 0, 0, 0)
	var eb: Button = _el_btn
	if eb.get_instance_id() == _weak_painted and edge == _weak_edge:
		return
	_weak_painted = eb.get_instance_id()
	_weak_edge = edge
	# HOME V4: the element advantage in WORDS too ("Strong here", the house pill's look: ElementsChart.pill_button),
	# not a green edge alone; with no advantage the chip is the element's icon (a tap still explains the planet)
	if _weak_word != null:
		_weak_word.visible = strong
	var w := 44.0
	if strong and _weak_word != null:
		w = 18.0 + 5.0 + _weak_word.get_combined_minimum_size().x + 22.0
	for st in ["normal", "hover", "focus", "disabled", "pressed"]:
		var fill: Color = UIKit.T_RAISED.lightened(0.12) if st == "pressed" else (Color(ElementsChart.GREEN, 0.16) if strong else UIKit.T_RAISED)
		var sb := UIKit.box(fill, Color(edge, 0.7), 15, 0 if edge.a <= 0.0 else 1)
		eb.add_theme_stylebox_override(st, sb)
	eb.custom_minimum_size = Vector2(w, 30.0)
	UIKit.tap_tall(eb, TAP_MIN, 30.0)   # drawn 30 tall inside the TAP_MIN finger area
	tap_min(eb)   # (the icon alone is drawn 44 wide: TAP_MIN wide to the finger)

# EVERY RED DOT ON HOME, by button name (Rudy's phone notes 2026-12-05, item 1: the Welcome back sheet that listed
# what was waiting is gone; each thing it listed lights its own Home entry instead, in the house dot):
#   Patrol loot -> PatrolButton; Research ready / the lab free -> ResearchButton; a free pod -> ChestButton (the Home
#   pods sheet opens it) and the Store tab; the free spin, the day's free pack, the gift -> GiftsButton / NavStore
#   (NavStore follows the Store's own tab dots, Store.tab_dot_list); Today's Mission with no step WON yet today (a
#   lost Mission fight records no step, Promotion.daily_finish, so the dot stays until a step is won, like the card's
#   NEW TODAY) / an event week with no points yet (any event fight clears it: a loss pays points too) -> NavModes
#   (the Modes cards say NEW TODAY / NEW WEEK; a weekly event reward too, night round 4); season
#   rewards -> SeasonButton; quests -> NavQuests / DailyButton. What's New unseen -> MenuButton (item 2: it never
#   pops up by itself now).
#
# THE FIRST-HOUR RULES (SETTLED-2026-12-07.md FIRST-HOUR FIXES (a)): ONE SIGNAL PER THING, one dot in one place, and
# DOTS FOR ARRIVALS, NOT AVAILABILITY:
#   - no dots at all while stage_unlocked <= 2 (quiet_home: the first Home is "Win your first fight" and PLAY, nothing else);
#   - the daily gift, the 30-day track, the free spin and a stage offer: the Gifts button only (not the Store tab too);
#   - a free pod or a free pack: the Store tab only (the Pods button no longer doubles it);
#   - the Daily button is gone (the Quests tab says it); Today's Mission lights no Modes dot (its card says NEW TODAY);
#   - the Lab lights only when a research has FINISHED (Research.ready), not while the bench is free;
#   - Season rewards on the Store tab (8 Dec: the Season button left Home, A8 row 5); finished research not on the Heroes tab.
static func home_marks(s: Dictionary, at: Dictionary = {}) -> Dictionary:
	var out := {"NavQuests": false, "NavStore": false, "NavGear": false, "NavModes": false, "DailyButton": false, "GiftsButton": false,
		"PatrolButton": false, "SeasonButton": false, "ResearchButton": false, "ChestButton": false, "MenuButton": false, "BeaconButton": false}
	if quiet_home(s):
		return out
	if at.is_empty():
		at = Progress.attention(s)
	var mode_new: bool = Unlocks.open(s, "event") and int(Events.state(s).points) == 0
	out["NavQuests"] = bool(at.quests)
	# (+ Season rewards to claim, 8 Dec: the Season Pass left Home for Store > Supplies > This month, A8 row 5, so its
	# signal is the Store tab's now; the SeasonButton key stays for the old checks, no Home button wears it)
	out["NavStore"] = STORE.free_waiting(s) or Season.claimable(s)
	out["NavGear"] = bool(at.gear)
	out["NavModes"] = bool(at.get("modes", false)) or mode_new
	out["GiftsButton"] = Unlocks.open(s, "gifts") and bool(at.store)
	out["PatrolButton"] = bool(at.patrol)
	out["SeasonButton"] = Season.claimable(s)
	out["ResearchButton"] = Research.ready(s)
	out["MenuButton"] = WhatsNew.due(s)
	out["BeaconButton"] = BeaconPage.home_open(s) and BeaconPage.can_open(s)   # (a beacon held, once the Recruit Beacon stands on Home)
	return out

# THE FIRST FIGHTS ARE QUIET (first-hour fixes (a)): until stage 2 is cleared Home shows no dot anywhere
static func quiet_home(s: Dictionary) -> bool:
	return not DevTools.on and int(s.get("stage_unlocked", 1)) <= 2

# READY TO ASCEND (Home tidy, 2026-12-05): an owned hero can go up a star now. The Heroes button of the bar wears the
# gold up-arrow badge (UIKit.ascend_badge) in place of its red dot; the Heroes page opens on the hero on duty, and the
# roster face of whoever is ready wears the same badge (gear.gd _paint_roster_clean).
static func ascend_mark(s: Dictionary) -> bool:
	return Heroes.ascend_hero(s) != ""

func _refresh_dots(s: Dictionary) -> void:
	_paint_weak(s)
	_paint_goal(s)
	_paint_map_chip(s)   # the gold dot on the Map chip (Campaign.map_dot)
	_paint_ops(s)   # (Home V4) the Patrol and Supply Pod cards' status lines
	var at := Progress.attention(s)
	var want := home_marks(s, at)
	var asc := ascend_mark(s)
	for nav in ["NavQuests", "NavStore", "NavGear", "NavModes"]:
		UIKit.dot(_nav_btn(nav), bool(want[nav]) and not (nav == "NavGear" and asc))
	UIKit.ascend_badge(_nav_btn("NavGear"), asc, 18.0, Vector2(3, 3))   # a hero can ascend: the gold up-arrow on Heroes (Home tidy 2026-12-05)
	for id in want:
		if _dot_btns.has(id) and is_instance_valid(_dot_btns[id]):
			UIKit.dot(_dot_btns[id], want[id])
	if _dot_btns.has("BeaconButton") and is_instance_valid(_dot_btns["BeaconButton"]):   # its count badge and its hum
		var bp := (_dot_btns["BeaconButton"] as Node).get_node_or_null("Prop") as BeaconProp
		if bp != null:
			bp.set_state(s)
	# the calendar only while it holds something, Gifts from its stage on (rail_claim); the old look hides the button's box.
	# (Gifts sits in its own slot of the side column: hidden, it leaves its place empty and nothing moves, A8 row 5)
	for id in ["DailyButton", "GiftsButton"]:
		if _dot_btns.has(id) and is_instance_valid(_dot_btns[id]):
			var rb: Control = _dot_btns[id]
			var shown_on := rail_claim(String(id), s, at)
			var tgt: Control = rb if UIKit.CLEAN else rb.get_parent() as Control
			if tgt != null and tgt.visible != shown_on:
				tgt.visible = shown_on
			var slot_c := rb.get_parent() as Control   # (10 Dec, note 23: its shortcut slot takes room only while it shows)
			if UIKit.CLEAN and slot_c != null and String(slot_c.name) == "GiftsSlot" and slot_c.visible != shown_on:
				slot_c.visible = shown_on

# ------------------------------------------------------------- Patrol (offline farming)
# Patrol farms a cleared stage wave by wave while you're away (Patrol class). Its own PAGE since 2026-12-07
# (SETTLED-2026-12-07.md "Patrol page", patrol_page.gd: the drone over your planet, the rates, the 12 h store bar,
# ten loot slots, COLLECT and Claim again). It was a sheet here (_patrol_fill); Back on the page returns to Home.
func _patrol_open() -> void:
	_smooth_change_scene("res://patrol_page.tscn")

# Guided first-time tips on Home (Tips, dev163): one per visit, the first unseen of these
# (the old spotlight tips, Tips.first, are off for good: their call is gone, first-hour review finding 17)
func _home_tips() -> void:
	if _current_view != null or _popup_open():
		return
	_map_tour()   # the Map chip's one-step guide, once the bounties open (on a visit no moment has taken)

# The Home chest (dev167): Luna's chest opens and STAYS open while this overlay shows the
# Store's chests, opened right here with crystals; it closes when the overlay goes.
const STORE := preload("res://store.gd")

func _chest_popup() -> void:
	var sv := Progress.read()
	var mats := Materials.read(sv)
	var rows: Array = []
	var actions: Array = []
	var extra := {}
	# the pods as rows (picture, name, when it is free / its price); what you hold as chips.
	# MENU PASS 2026-12-02 (DESIGN-BAR rules 1-2; REVIEW-menus-polish 7.2): the sheet had five buttons. Now ONE
	# gold button, the best open you can do right now (the free pod, else a keycard, the Epic one first), one
	# dark "All pods" to the Store (every other open, the crystal prices and the odds live there), and Close.
	# Nothing to open = the gold button IS "All pods".
	for tier in STORE.CHEST_ORDER:
		var c: Dictionary = STORE.KEY_CHESTS[tier]
		var t2 := String(tier)
		var when := ("%d crystals%s" % [int(c.crystals), Fair.suffix(int(c.crystals))]) if int(c.crystals) > 0 and not Fair.paid_random_blocked(sv) else "Keycard only"   # (the Epic Pod is earned only, 2026-12-02; the Belgium rule and the real-money price: fair.gd)
		if c.free:
			var left_s: int = STORE.free_left_s(sv, "chest_" + t2, STORE.DAY_S)
			when = "FREE" if left_s == 0 else "free in " + STORE.left_text(left_s)
		rows.append([HomeProp.pic_crop(t2, UIKit.ic("chest2_%s_closed" % t2, String(c.icon))), String(c.name), when])   # (cut to the painted pod, so it sits centred: 2026-12-03)
	var to_store := func():
		get_tree().root.set_meta("store_tab", 0)
		get_tree().root.set_meta("store_point_free", true)   # (fresh review) the Store points at a ready pod FREE as it arrives (store.gd _point_free)
		UIKit.to_tab(self, "NavStore")
	var best := pod_main(sv, mats)
	if not best.is_empty():
		var bt := String(best[0])
		var how := String(best[1])
		extra["main"] = ["OPEN %s  ·  %s" % [String(STORE.KEY_CHESTS[bt].name).to_upper(), "FREE" if how == "free" else "KEYCARD"], func(): _open_home_chest(bt, how)]
	if extra.has("main"):
		actions.append(["All pods", to_store])
	else:
		extra["main"] = ["ALL PODS", to_store]
	extra["rows"] = rows
	extra["chips"] = [[UIKit.ic("ic_crystal", "ui_crystal"), UIKit.num(int(sv.get("crystals", 0)))],
		[Materials.icon("key_u"), str(int(mats.get("key_u", 0)))], [Materials.icon("key_e"), str(int(mats.get("key_e", 0)))]]
	_side_popup("Supply pods", "", actions, extra)
	# the pod opens AFTER the sheet is up (2026-12-02 sweep): _side_popup first settles any pod still open, and it used
	# to shut this one in the same breath, so the pod snapped open and closed again 0.4 s later under its own sheet.
	# It now stays open until the sheet goes (on_close and the sheet's buttons settle it).
	_chest_open_fx(true)

# the ONE open the Home pods sheet offers as its gold button: [tier, "free" | "key"], [] = nothing to open
# here (then the gold button is "All pods"). The free pod first, else the grandest keycard you hold.
static func pod_main(sv: Dictionary, mats: Dictionary) -> Array:
	for tier in STORE.CHEST_ORDER:
		var c: Dictionary = STORE.KEY_CHESTS[tier]
		if c.free and STORE.free_left_s(sv, "chest_" + String(tier), STORE.DAY_S) == 0:
			return [String(tier), "free"]
	var best: Array = []
	for tier in STORE.CHEST_ORDER:
		var c: Dictionary = STORE.KEY_CHESTS[tier]
		if String(c.key) != "" and int(mats.get(c.key, 0)) > 0:
			best = [String(tier), "key"]   # the last held in CHEST_ORDER = the grandest
	return best

func _open_home_chest(tier: String, how: String) -> void:
	var sv := Progress.read()
	var reward: Dictionary = STORE.chest_open_in(sv, tier, how)
	if reward.has("why"):
		_side_popup("Supply pods", String(reward.why))
		return
	Progress.write(sv)
	_load_save()
	_coin_btn.text = _cur(coins)
	_crystal_btn.text = _cur(crystals)
	# BIG: the same pod opening as the Store (ChestReveal); the overlay comes back after it for another go
	ChestReveal.show(self, tier, reward, func(): _chest_popup(), {"save": sv, "paid": how})

# THE SECOND HERO'S MOMENT (Heroes.boss_gift; capture hook: CAP_CALL="_hero_gift_moment"): the first boss
# is down and Sparks joins. His picture, his name, what he is for in one line, one gold button to him.
func _hero_gift_moment() -> void:
	var id: String = Heroes.GIFT_HERO
	var hd: Dictionary = Heroes.ROSTER[id]
	var pp := "res://heroes/%s/portrait.png" % Heroes.art_id(id)
	var next_planet := String(StageData.AREAS[1].name) if StageData.AREAS.size() > 1 else "the next planet"
	Moment.show(self, {"title": String(hd.name), "chip": "A NEW HERO JOINS YOU", "col": Heroes.element_color(String(hd.element)), "big": true,
		"tex": load(pp) if ResourceLoader.exists(pp) else null,
		"text": "Strong on %s. Yours, free." % next_planet,   # (one sentence: his mechanic lives in his Stats, first-hour review finding 13)
		"go_text": "FLY WITH HIM", "go": func():
			get_tree().root.set_meta("gear_page", 0)
			get_tree().root.set_meta("gear_hero", id)
			get_tree().root.set_meta("gear_equip", true)   # (R1) "FLY WITH HIM" is his Equip: the Heroes page only VIEWS a linked hero otherwise
			_on_nav_tap("NavGear", NAV_PATHS["NavGear"])})

# ------------------------------------------------------------- NEW (Unlocks)
# Systems appear one at a time (Unlocks). The first one opened since the last visit gets
# one glass pop-up with a Show me button that opens it; an old save takes what it already
# has as seen (Unlocks.settle), so a veteran is not greeted with a queue of pop-ups.
# ONE UNLOCK MOMENT A HOME VISIT, NEVER CHAINED (SETTLED-2026-12-07.md FIRST-HOUR FIXES (b); Rudy's rule "never two sheets in
# a row"): the earliest new thing of the ladder (Unlocks.fresh is in ladder order), each with its one-sentence hello. A
# visit = this Home (one hub, tabs included): a moment of any kind this visit (the new hero, a stage offer, a crash resume,
# an unlock) takes it, and the map guide and the tips wait for a quiet visit too (_moment_visit). Opening a tab first
# still tells what is new on that tab, there, when nothing else has taken the visit.
var _moment_visit := false

func _announce_new(for_tab: String = "") -> void:
	var on_tab := for_tab != ""
	if not is_inside_tree() or _popup_open() or (_current_view != null and not on_tab) or (on_tab and (_current_view == null or _current_view_name != for_tab)):
		return
	if _moment_visit:
		return
	var s := Progress.read()
	Unlocks.settle(s)
	var fresh := Unlocks.fresh(s)
	if on_tab:
		var mine: Array = []
		for f in fresh:
			var g0: Array = Unlocks.UNLOCKS[f].get("go", [])
			if not g0.is_empty() and String(g0[0]) == for_tab:
				mine.append(f)
		fresh = mine
	if fresh.is_empty():
		Progress.write(s)
		return
	var id: String = fresh[0]
	Unlocks.mark_seen(s, id)
	Progress.write(s)
	_moment_visit = true
	var u: Dictionary = Unlocks.UNLOCKS[id]
	var actions: Array = []
	var go: Array = u.get("go", [])
	if not go.is_empty():
		actions.append(["Show me", func():
			if String(go[1]) != "":
				get_tree().root.set_meta(go[1], go[2])
			_on_nav_tap(go[0], NAV_PATHS[go[0]])])
	elif HELLO_GO.has(id):   # the Home things with a page of their own (Patrol, the Lab, the Season Pass, the beacon) or a sheet (Fuel)
		actions.append(["Show me", Callable(self, String(HELLO_GO[id]))])
	if UIKit.CLEAN:   # the full-screen unlock moment (moment.gd): the picture, the name, one line, one gold button
		var act: Callable = actions[0][1] if not actions.is_empty() else Callable()
		Moment.show(self, {"title": String(u.name), "text": hello_text(s, id), "tex": Unlocks.pic(id), "go": act, "say": true})
		return
	_side_popup("NEW: %s" % String(u.name).to_upper(), hello_text(s, id), actions)

# an unlock moment's one line. The Supply Pod's (H1) says "Your free pod is ready" only when one IS: the Store's pods are
# open from the first minute, so the free pod can be gone already when the card arrives (full review, 8 Dec).
const POD_HELLO_LATER := "Pods hold gear. A free one comes every day."
static func hello_text(s: Dictionary, id: String) -> String:
	if id == "pods":
		var best := pod_main(s, Materials.read(s))
		if best.is_empty() or String(best[1]) != "free":
			return POD_HELLO_LATER
	return String(Unlocks.UNLOCKS[id].text)

# where an unlock moment's Show me goes when its entry has no tab to open ("go" empty)
const HELLO_GO := {"pods": "_chest_popup", "patrol": "_patrol_open", "research": "_lab_open", "season": "_season_open", "beacon": "_beacon_open", "fuel": "_fuel_sheet"}
func _lab_open() -> void:
	_smooth_change_scene("res://research_page.tscn")
func _season_open() -> void:
	_smooth_change_scene("res://season_page.tscn")
func _beacon_open() -> void:
	var b := _dot_btns.get("BeaconButton", null) as BaseButton
	if b != null and is_instance_valid(b):
		b.pressed.emit()   # (the beacon's own tap: it opens the Beacon Platform)

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_moment|daily"): the unlock moment for one id
func _dbg_whats_new(open = 0) -> void:   # CAP_CALL="_dbg_whats_new|2": the first two earlier builds opened
	WhatsNew.show(self)
	var list := find_child("Earlier", true, false)
	if list != null:
		for i in mini(int(str(open)), list.get_child_count()):
			(list.get_child(i).find_child("Head", true, false) as Button).pressed.emit()

func _dbg_moment(id: String) -> void:
	var u: Dictionary = Unlocks.UNLOCKS[id]
	Moment.show(self, {"title": String(u.name), "text": String(u.text), "tex": Unlocks.pic(id), "say": true, "go": (func(): pass) if not Array(u.get("go", [])).is_empty() else Callable()})

# capture hook: the Elements chart
func _dbg_elements(tab = 0) -> void:
	ElementsChart.show(self, stage, int(tab))

# capture hook: the Field Guide on a tab (0 Planets, 1 Elements)
func _dbg_field_guide(tab = 0) -> void:
	FieldGuide.show(self, int(tab))

# capture hook: the Field Guide's first-time elements guide at step `step` (0 = the first)
func _dbg_elements_guide(step = 0) -> void:
	FieldGuide.show(self, FieldGuide.TAB_ELEMENTS)
	var lay := get_node_or_null("FieldGuide") as Control
	if lay == null:
		return
	await get_tree().create_timer(0.4).timeout   # the sheet slides up first
	Hints.tour(lay, "elements", ElementsChart._tour_targets(lay), true)
	await Hints.dbg_advance(lay, int(step))
# ----------------------------------------------------- what the stage throws at you (StageIntel)

# one round enemy portrait: a dark circle, the picture inside, a gold edge on a boss; an enemy the
# player has never met is a dark shape with a question mark
func _intel_face(e: Dictionary, px: float, seen: bool) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(px, px)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.T_BG, 0.92), UIKit.GOLD if e.boss else UIKit.T_BORDER, px * 0.5, 2 if e.boss else 1))
	var tr := TextureRect.new()
	tr.texture = StageIntel.tex(String(e.id))
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	var inset := px * 0.13
	tr.offset_left = inset
	tr.offset_top = inset
	tr.offset_right = -inset
	tr.offset_bottom = -inset
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	if not seen:
		tr.modulate = Color(0.16, 0.2, 0.28, 1.0)   # a dark shape: something to meet
		var q := UIKit.title("?", int(px * 0.5), Color(UIKit.T_TEXT, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.set_anchors_preset(Control.PRESET_FULL_RECT)
		p.add_child(q)
	return p

func _intel_seen() -> Array:
	return Array(Progress.read().get("seen_enemies", []))

func _paint_intel() -> void:
	if _intel_btn == null:
		return
	for c in _intel_btn.get_children():
		c.queue_free()
	if enemy_strip(Progress.read()):
		_paint_intel_strip()
		return
	_paint_intel_pill(true)
	var list := StageIntel.short(stage, 5)
	_intel_btn.visible = not list.is_empty()
	var seen := _intel_seen()
	var row := HBoxContainer.new()
	row.name = "IntelRow"
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(14, (TAP_MIN - 30.0) * 0.5)   # (centred in the finger's area; the pill is drawn 38 tall)
	# a word first (2026-12-02 sweep): to a new player, who has met none of them, the chip was a row of "?" faces
	var word := UIKit.label("Enemies", 12, UIKit.SOFT)
	word.name = "IntelWord"
	word.custom_minimum_size = Vector2(0, 30)
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(word)
	for e in list:
		row.add_child(_intel_face(e, 30.0, seen.has(e.id)))
	var more := UIKit.label("›", 15, UIKit.SOFT)
	more.custom_minimum_size = Vector2(12, 30)
	more.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(more)
	_intel_btn.add_child(row)
	_intel_btn.custom_minimum_size = Vector2(row.position.x + row.get_combined_minimum_size().x + 10.0, TAP_MIN)

# ENEMY PREVIEW, A/B (DESIGN-DECISIONS.md A8 row 9; a TEMPORARY test switch, Settings > General > Enemy preview):
# "portraits" (today, the default) or "strip": a slim row of small bare enemy pictures in the stage block, the same tap
# opens the same "Enemies" sheet. No final choice before Rudy has tried both on his phone.
static func enemy_strip(s: Dictionary) -> bool:
	return String(s.get("enemy_preview", "portraits")) == "strip"

const STRIP_PX := 22.0      # one enemy picture in the strip
const STRIP_DRAWN := 30.0   # the strip's pill as drawn (the finger's area is TAP_MIN)

# the intel button's pill: drawn 38 tall (portraits) or STRIP_DRAWN (the strip), always TAP_MIN to the finger
func _paint_intel_pill(portraits: bool) -> void:
	var drawn := 38.0 if portraits else STRIP_DRAWN
	var k := -(TAP_MIN - drawn) * 0.5
	for st in ["normal", "hover", "focus", "pressed"]:
		var sb := UIKit.pill(UIKit.CARD_HI if st == "pressed" else UIKit.T_INSET, 20 if portraits else 15, Vector2.ZERO)   # (Home V4: a well sunk into the mission card)
		sb.expand_margin_top = k
		sb.expand_margin_bottom = k
		_intel_btn.add_theme_stylebox_override(st, sb)

func _paint_intel_strip() -> void:
	_paint_intel_pill(false)
	var list := StageIntel.short(stage, 6)
	_intel_btn.visible = not list.is_empty()
	var seen := _intel_seen()
	var row := HBoxContainer.new()
	row.name = "IntelStrip"
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(12, (TAP_MIN - STRIP_PX) * 0.5)
	for e in list:
		var tr := TextureRect.new()
		tr.name = "StripFace"
		tr.texture = StageIntel.tex(String(e.id))
		tr.custom_minimum_size = Vector2(STRIP_PX, STRIP_PX)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not seen.has(e.id):
			tr.self_modulate = Color(0.4, 0.47, 0.6, 0.9)   # not met yet: a plain shape (lighter than the portraits' dark one: the strip has no disc to set it off)
			# ... and a small "?" at its lower right (review: "not met" must not be told by a tint alone; small, so the
			# shape still reads as an enemy, which the strip has no word for)
			var q := UIKit.title("?", 10, Color(UIKit.T_TEXT, 0.9), HORIZONTAL_ALIGNMENT_CENTER)
			q.name = "StripUnmet"
			q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			q.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
			q.add_theme_constant_override("outline_size", 3)
			q.position = Vector2(STRIP_PX - 8.0, STRIP_PX - 12.0)
			q.size = Vector2(10, 13)
			q.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.add_child(q)
		if bool(e.boss):   # the boss: a short gold line under him (a shape, not only a colour: the line itself)
			var ln := ColorRect.new()
			ln.color = UIKit.GOLD
			ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ln.position = Vector2(3.0, STRIP_PX + 2.0)
			ln.size = Vector2(STRIP_PX - 6.0, 2.0)
			tr.add_child(ln)
		row.add_child(tr)
	var more := UIKit.label("›", 15, UIKit.SOFT)
	more.custom_minimum_size = Vector2(10, STRIP_PX)
	more.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(more)
	_intel_btn.add_child(row)
	_intel_btn.custom_minimum_size = Vector2(maxf(row.position.x + row.get_combined_minimum_size().x + 10.0, TAP_MIN), TAP_MIN)

# the bottom sheet "This stage": every enemy with its share, the threat tags, the buildings that answer them
func _intel_sheet() -> void:
	# (menu pass 2026-12-02: the house sheet frame, UIKit.sheet_frame, as every pop-up: the lit surface, the
	# handle, the dim with its own screen copy; it now scrolls on a short phone and its Close stays pinned)
	var fr := UIKit.sheet_frame(self)
	var layer: Control = fr.layer
	layer.name = "IntelSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 8)
	v.add_child(UIKit.popup_title("Enemies"))   # (Rudy's 7 Dec note 7: "Enemies"; no "Good against it", no element line: both said elsewhere)
	v.add_child(UIKit.label("%s %d  ·  %s" % ["Elite" if mode == "Elite" else "Stage", stage, StageData.stage_name(stage)], 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var tags := StageIntel.tags(stage)
	if not tags.is_empty():
		var tr := HBoxContainer.new()
		tr.alignment = BoxContainer.ALIGNMENT_CENTER
		tr.add_theme_constant_override("separation", 8)
		for t in tags:
			tr.add_child(UIKit.chip(String(t.name), UIKit.GOLD if String(t.id) == "boss" else UIKit.CYAN))
		v.add_child(tr)
	var seen := _intel_seen()
	var all := StageIntel.enemies(stage)
	var top := 0.0
	for e in all:
		top = maxf(top, float(e.share))
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 5)
	for e in all:
		var known: bool = seen.has(e.id)
		var row := PanelContainer.new()
		var rs := UIKit.box(Color(UIKit.CARD_HI, 0.45), Color(UIKit.GOLD, 0.5) if e.boss else Color(UIKit.T_BORDER, 0.6), 16, 1)
		rs.content_margin_left = 10
		rs.content_margin_right = 12
		rs.content_margin_top = 6
		rs.content_margin_bottom = 6
		row.add_theme_stylebox_override("panel", rs)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var face := _intel_face(e, 40.0, known)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(face)
		var nv := VBoxContainer.new()
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nv.add_theme_constant_override("separation", 0)
		nv.add_child(UIKit.title(String(e.name) if known else "? ? ?", 14, UIKit.TEXT if known else UIKit.SOFT))
		var line := (String(e.line) if known else "Not met yet")
		if e.boss and known:
			line = "Boss. " + line
		if line != "":
			var ll := UIKit.label(line, 11, UIKit.SOFT)
			ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ll.custom_minimum_size = Vector2(120, 0)
			nv.add_child(ll)
		h.add_child(nv)
		if e.boss:
			var bc := UIKit.chip("x%d" % int(e.count), UIKit.GOLD)
			bc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(bc)
		else:   # how much of the stage it is: a bar measured against the most numerous bug, and the share
			var bar := ProgressBar.new()
			bar.show_percentage = false
			bar.max_value = maxf(top, 0.01)
			bar.value = float(e.share)
			bar.custom_minimum_size = Vector2(64, 8)
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bar.add_theme_stylebox_override("background", UIKit.pill(UIKit.T_TRACK, 4, Vector2.ZERO))
			bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.CYAN, 4, Vector2.ZERO))
			h.add_child(bar)
			UIKit.glide_bar(bar)
			var pc := UIKit.label("%d%%" % maxi(roundi(float(e.share) * 100.0), 1), 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
			pc.custom_minimum_size = Vector2(34, 0)
			h.add_child(pc)
		row.add_child(h)
		rows.add_child(row)
	var sc := KineticScroll.new()
	sc.custom_minimum_size = Vector2(0, minf(all.size() * 59.0, 400.0))
	sc.set_content(rows)
	v.add_child(sc)
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 38)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(close)

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_intel"): the "Enemies" sheet
func _dbg_intel() -> void:
	_intel_sheet()

# RESUME AFTER A CRASH (Rudy 2026-11-30): the game closed in the middle of a campaign fight (battle.gd
# _checkpoint left save "resume"). Ask once: Continue = back into that fight at the start of the wave
# it had reached, with its cards and damage; No = the note is wiped, as if he had left the stage.
func _resume_ask(rz: Dictionary) -> void:
	var st := clampi(int(rz.get("stage", 1)), 1, StageData.MAX_STAGE)
	var wv := int(rz.get("wave", 0)) + 1
	var total: int = StageData.waves(st).size()
	# (menu pass 2026-12-02: the house sheet, as every pop-up; it was a centred box with no dim to tap, so the
	# phone's Back did nothing. Closing it without an answer keeps the note: it asks again next time.)
	_hide_panels()
	var r := UIKit.sheet(self, {"title": "Continue your fight?",
		"sub": "%sStage %d  ·  wave %d of %d" % ["Elite  ·  " if bool(rz.get("elite", false)) else "", st, mini(wv, total), total],
		"lines": ["Pick up right where you left off."],
		"close": "",
		"on_close": func(): _popup_layer = null,   # Back or a tap outside; a button frees it too, which _popup_open() sees
		"main": ["CONTINUE", func():
			var d := Progress.read()
			if FM.must_build(d):   # (10.l) no fight without a first building: the note is kept, he is taken to the choice
				_fm_lead_soon()
				return
			d["selected_stage"] = st
			d["selected_elite"] = bool(rz.get("elite", false))
			d["selected_mode"] = "normal"
			d["resume_go"] = true
			var rh := Heroes.read(d)   # the hero who flew it goes back on duty: the note's cards are his (night round 2)
			var rid := String(rz.get("hero", ""))
			if Heroes.ROSTER.has(rid) and Heroes.owned(rh, rid) and Heroes.selected(rh) != rid:
				rh.selected = rid
				d["hero"] = Heroes.write(rh)
			Progress.write(d)
			_smooth_change_scene("res://battle.tscn")],
		"second": ["No, leave it", func():
			var d := Progress.read()
			d["resume"] = {}
			d["resume_go"] = false
			Progress.write(d)]})
	_popup_layer = r.layer

func _dbg_power() -> void:   # capture hook: the "not enough fuel" sheet
	Energy.show_short(self, 99)

# THE FUEL COUNTER'S SHEET (Rudy's 7 Dec notes 12-13): the bar, how it builds, when it is full; no per-stage rows.
# The crystal top-up (Energy.refill) is its gold button, its price red as a chip when he cannot pay (Energy.refill_offer).
func _fuel_sheet() -> void:
	var bolt: Texture2D = load("res://icons/ic_bolt.svg")
	var es := Progress.read()
	var e := Energy.update(es)
	var o := {"pic": bolt, "pic_px": 56, "pic_col": UIKit.T_UPGRADE,
		"bar": [float(mini(e, Energy.MAX)), float(Energy.MAX), "%d / %d  ·  %s" % [e, Energy.MAX, Energy.full_text(es)]]}
	Energy.refill_offer(o, es, func():
		_on_energy_changed()
		UIKit.toast(self, "+%d %s" % [Energy.REFILL, Energy.WORD], bolt, UIKit.T_UPGRADE))
	_side_popup(Energy.WORD, "+1 every %d minutes, up to %d." % [int(Energy.REGEN_S / 60.0), Energy.MAX], [], o)

func _dbg_fuel() -> void:   # capture hook: the fuel counter's own sheet (a tap on it)
	if _energy_btn != null:
		_energy_btn.pressed.emit()

func _dbg_resume() -> void:
	_resume_ask({"stage": 12, "elite": false, "wave": 4})

func _dbg_back_gift() -> void:   # capture hook: the come-back gift of two days away flying to the counters (no sheet)
	_back_gift({"coins": 600, "crystals": 4})

# ==== PN_HOME: THE TWO BOXES ON OPENING (10 Dec 2026; Rudy's play notes 19 and 20) ====
# "On a new day, a box pops up with the 7 gifts and you tap the day you are on" and "Patrol full when you open the
# game: a small box pops up and tells you to collect, and offers collecting more with Fuel."
#   - THE DAILY GIFT BOX: the seven days of the gift track round today (DailyGifts.week_first), drawn by the Store's
#     own cell (DailyGifts.day_cell); today's cell or the gold CLAIM takes it (DailyGifts.claim_today: the Store's
#     claim and its reveal). Shown when today's gift can be claimed.
#   - THE PATROL BOX: only when the store is FULL (Patrol.CAP_S, as "Storage full"). Gold COLLECT (Patrol.claim,
#     free); second, while a fill is left today and the Fuel is there, collect AND the day's next fill in one go
#     (Patrol.claim + Patrol.fill at Patrol.fill_cost: the Patrol page's "Claim again", its price, its daily limit).
# MANNERS: never before stage 1 is won, and each from the stage its Home button shows (Unlocks "gifts" 2, "patrol"
# 6); never on a visit a moment took (the crash-resume question, the new hero, a stage offer, an unlock moment:
# _moment_visit), never over another pop-up, a pod opening, a guide or a tab (_boxes_quiet); at most these two, the gift
# first, Patrol once the gift's reward has gone; a tap outside closes each; once shown, not again that day (save
# "box_gift_day" / "box_patrol_day" = the day number: new keys, absent on an old save = not shown yet). (This takes back
# "NO SHEET ON OPENING" of 5 Dec for these two only, at Rudy's word.) Reduce motion: the house sheet's own rule.
const BOX_GIFT_KEY := "box_gift_day"
const BOX_PATROL_KEY := "box_patrol_day"
const BOX_WAIT := 1.5     # after Home opens: the unlock moment (0.7 s) and the guides have had their turn
const BOX_CELL_H := 86.0

static func boxes_open(s: Dictionary) -> bool:
	return int(s.get("stage_unlocked", 1)) > 1 and not FM.walk_due(s)   # (THE FIRST MINUTES: never while the first-building walk is due)

# ==== THE WALK TO THE FIRST BUILDING (guide_walk.gd "base1"; DESIGN-DECISIONS.md 0.10 rows 10.a-10.c) ====
# Home is the walk's host: it answers "what to tap next" and "is it done" for each step, on Home and on the Heroes
# page it opens (gear.gd walk_*). Steps: base (the bar's Heroes button, then the Base tab) -> pad (the empty pad with
# its socket ring) -> pick (the choice of three: its own screen) -> home (the bar's Home button) -> fight (FIGHT lit).
# Skipped or finished, it never comes back; the pad keeps its ring and the Base page stays open either way.
const WALK_LEAD := 0.6   # (10.l) Home's first frame: the walk holds the page dark this long before it points
func _walk_start(first: bool = false) -> void:
	if not is_inside_tree() or GuideWalk.on(self) != null:
		return
	if not first and (_transitioning or _popup_open() or not _modals_up().is_empty()):   # (Home is still arriving: a moment later)
		get_tree().create_timer(0.4).timeout.connect(_walk_start)
		return
	if not FM.walk_due(Progress.read()):
		return
	get_tree().root.set_meta("gear_page", 1)   # the Heroes button opens on its Base tab
	GuideWalk.begin(self, FM.WALK, WALK_LEAD if first else 0.0)

# ---- (10.l) EVERY NEW PLAYER ENDS UP WITH A FIRST BUILDING: the forced way to the choice of three (FM.gate / FM.lead)
# FM.lead set root meta FM.FORCE and asked for the Heroes page on its Base tab. Once that page stands, the choice of
# three is opened on it (base_tab.gd first_build, forced: no tap outside closes it, Back goes Home). The meta is let go
# when the choice is up, when a building stands, when he turns to another page, or after 8 s of nothing.
var _fm_force_t := 0.0
func _fm_force_tick(delta: float) -> void:
	var root := get_tree().root
	# (review of fmb) the 8 s are seconds of NOTHING: not the time the Heroes page takes to be read from disk on a slow
	# phone (a tap in Home's first seconds; _transitioning), nor a pod opening or a pop-up the bar tap waits behind
	# (_nav_queued). Counted through those, the page arrived after the meta had gone: the Base page with no cards up.
	var waiting: bool = _transitioning or not _nav_queued.is_empty()
	if not waiting:
		_fm_force_t += delta
	var g := _walk_gear()
	var drop: bool = _fm_force_t > 8.0
	if not drop and not waiting and _current_view != null and g == null:
		drop = true   # (another page is on show: he chose to go there)
	if not drop and g != null and not _transitioning and int(g.call("walk_page")) == 1:
		var bt = g.get("_base_tab")
		if bt is BaseTab and is_instance_valid(bt):
			(bt as BaseTab).first_build(true, _fm_home)
			drop = true   # (up now, or there is nothing left to choose)
	if drop:
		root.remove_meta(FM.FORCE)
		_fm_force_t = 0.0

func _fm_home() -> void:   # Back on the forced choice: Home (FIGHT there leads to the choice again)
	if _current_view != null:
		_on_nav_tap("NavBattle", "")

# FM.lead once whatever pop-up asked for the fight has gone (the crash question's CONTINUE)
func _fm_lead_soon() -> void:
	await get_tree().create_timer(0.3).timeout
	if not is_inside_tree():
		return
	if _popup_open() or not _modals_up().is_empty() or _transitioning:
		_fm_lead_soon()
		return
	if FM.must_build(Progress.read()):
		FM.lead(self)

func _walk_gear() -> Node:   # the Heroes page, when it is the page on show
	return _current_view if _current_view != null and is_instance_valid(_current_view) and _current_view_name == "NavGear" and _current_view.has_method("walk_page") else null

func _walk_play() -> Control:
	return (_action_row.get_child(0) as Control) if _action_row != null and is_instance_valid(_action_row) and _action_row.get_child_count() > 0 else null

# the Control (or a Rect2 on the screen) to light for this step now; null = nothing yet
func walk_target(_id: String, step: String) -> Variant:
	if _transitioning:
		return null
	var g := _walk_gear()
	match step:
		"base", "pad":
			if g == null:
				get_tree().root.set_meta("gear_page", 1)   # (the Heroes button opens on its Base tab, also after a detour)
				return _nav_btn("NavGear")
			if int(g.call("walk_page")) != 1:
				return g.call("walk_tab", 1)
			if step == "base":
				return null
			var r: Rect2 = g.call("walk_socket")
			return r if r.size != Vector2.ZERO else null
		"home":
			return _nav_btn("NavBattle") if _current_view != null else null
		"fight":
			return _walk_play() if _current_view == null else null
	return null

# (fresh review, 11 Dec) the rect to light for a control walk_target named (Rect2() = the control's own). A bottom-bar
# button is lit WITH its word under it: the ring ran through "HEROES" (later "BATTLE"), cutting the word in half.
func walk_lit_rect(_id: String, _step: String, ctl: Control) -> Rect2:
	for tab in ["NavGear", "NavBattle", "NavStore", "NavModes", "NavQuests"]:
		var b := _nav_btn(tab) if has_node("NavBar/NavVBox/NavRow") else null
		if b == null or b != ctl:
			continue
		var r := b.get_global_rect()
		var l := _nav_label(tab)
		if l != null and is_instance_valid(l) and l.is_visible_in_tree():
			var lr := l.get_global_rect()
			# the word's line, as wide as the button (the label's own box may be the whole slot)
			r = r.merge(Rect2(r.position.x, lr.position.y, r.size.x, lr.size.y))
		return r.grow_individual(3.0, 0.0, 3.0, 2.0)
	return Rect2()

# a building stands (asked of the save at most three times a second; once true it stays true)
var _walk_built := false
var _walk_built_ms := -100000
func _walk_has_building() -> bool:
	var now := Time.get_ticks_msec()
	if not _walk_built and now - _walk_built_ms >= 300:
		_walk_built_ms = now
		_walk_built = FM.owns_any(Progress.read())
	return _walk_built

func walk_done(_id: String, step: String) -> bool:
	var g := _walk_gear()
	var built: bool = _walk_has_building()
	match step:
		"base":
			return built or (g != null and not _transitioning and int(g.call("walk_page")) == 1)
		"pad":
			return built or (g != null and bool(g.call("walk_choice_open")))
		"pick":
			if built:
				return true
			if g == null or not bool(g.call("walk_choice_open")):
				# (review 1: the choice has just closed. Was it BUILD? The save is asked now, not up to 0.3 s later: with
				# Reduce motion the walk fell back to "tap the pad" and dimmed the whole page for a blink, right over
				# the base waking)
				_walk_built_ms = -100000
				if _walk_has_building():
					return true
				var w := GuideWalk.on(self)   # the choice was closed without a pick: back to the pad
				if w != null and not _transitioning:
					w.back_to(1)
			return false
		"home":
			return _current_view == null and not _transitioning
		"fight":
			return _current_view != null   # (he went somewhere else: the walk is over, FIGHT stays where it is)
	return false

# the words when what is lit is only the WAY to the step's own control ("" = the step's own line). Review 1: a walk
# picked up on Home at its pad step said "Tap the empty pad" of the bar's Heroes button.
func walk_line(_id: String, step: String) -> String:
	if step == "pad":
		var g := _walk_gear()
		if g == null or int(g.call("walk_page")) != 1:
			return String(Dictionary(GuideWalk.steps_of(FM.WALK)[0]).line)   # "Your base awaits", as on the first step
	return ""

# what the step's words must not lie across (review 2): on the last step, Home's stage card (its Enemies row was under them)
func walk_clear(_id: String, step: String) -> Rect2:
	# (fresh review, 11 Dec) also while the bar's buttons are lit on Home ("Your base awaits" sat on the card's
	# "Choose your first building" chip at 480 x 854)
	if step in ["fight", "base", "pad", "home"] and _mission != null and is_instance_valid(_mission) and _mission.is_visible_in_tree():
		return _mission.get_global_rect()
	return Rect2()

func walk_shown(_id: String, step: String) -> void:
	if step == "base" or step == "pad":
		get_tree().root.set_meta("gear_page", 1)

func walk_ended(_id: String, _skipped: bool) -> void:
	# (review of fmb) SKIP pressed in the blink after BUILD: the building stands (the save is asked now, not the 0.3 s
	# memory of _walk_has_building), so the step the engine has just written down as owed is settled at once
	if _skipped and FM.owns_any(Progress.read()):
		GuideWalk.settle(FM.WALK)
	if get_tree().root.has_meta("gear_page") and _current_view == null:
		get_tree().root.remove_meta("gear_page")   # (the Heroes button opens where it always does again)
# ==== END THE WALK ====

static func box_gift_due(s: Dictionary) -> bool:
	return boxes_open(s) and Unlocks.open(s, "gifts") and bool(Progress.attend(s).claimable) and int(s.get(BOX_GIFT_KEY, -1)) < Progress.today()

# (`s` already counted: Patrol.tick)
static func box_patrol_due(s: Dictionary) -> bool:
	return boxes_open(s) and Unlocks.open(s, "patrol") and float(Patrol.read(s).stored_s) >= Patrol.CAP_S - 1.0 and int(s.get(BOX_PATROL_KEY, -1)) < Patrol.today()

# Home itself, with nothing over it
func _boxes_quiet() -> bool:
	return is_inside_tree() and not _transitioning and _current_view == null and not _popup_open() and _modals_up().is_empty() and Hints.tour_on(self) == null

func _boxes_start() -> void:
	if _moment_visit or not is_inside_tree():
		return
	if not _boxes_quiet():   # (a guide is up, or a pop-up he opened himself: the boxes wait for Home to be clear)
		_boxes_when_quiet(_boxes_start)
		return
	var s := Progress.read()
	if box_gift_due(s):
		_gift_box(s)
	else:
		_patrol_box_try()

# `then`, once Home is clear again (looked at twice a second, for two minutes); a tab opened or a moment shown
# meanwhile: not on this visit
func _boxes_when_quiet(then: Callable) -> void:
	for i in 240:
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree() or _current_view != null or _transitioning or _moment_visit:
			return
		if _boxes_quiet():
			then.call()
			return

func _gift_box(s: Dictionary) -> void:
	s[BOX_GIFT_KEY] = Progress.today()
	Progress.write(s)
	_hide_panels()
	var view := Monthly.round_view(s)
	var today: int = maxi(int(view.today), 1)
	var r := UIKit.sheet(self, {"title": "Daily gift", "sub": "Day %d of %d" % [mini(today, Monthly.DAYS), Monthly.DAYS], "accent": UIKit.GOLD, "close": "Later",
		"on_close": func():
			_popup_layer = null
			_patrol_box_soon(),
		"main": ["CLAIM", _gift_box_claim]})
	var layer: Control = r.layer
	layer.name = "GiftBox"
	UIKit.deafen(layer)   # (w2_polish 4) a bar tap landing in the instant it appears neither closes it nor claims
	_popup_layer = layer
	var row := HBoxContainer.new()
	row.name = "Week"
	row.add_theme_constant_override("separation", 5)
	var first := DailyGifts.week_first(today)
	for k in range(first, first + DailyGifts.WEEK):
		var cell := DailyGifts.day_cell(view, k, BOX_CELL_H)
		if bool(cell.get_meta("ready", false)):
			cell.pressed.connect(func():
				if not is_instance_valid(layer) or layer.has_meta("closing") or UIKit.deaf(layer):
					return
				UIKit.close_sheet(layer)
				_gift_box_claim())
		row.add_child(cell)
	(r.body as VBoxContainer).add_child(row)

func _gift_box_claim() -> void:
	_popup_layer = null
	var s := Progress.read()
	# (days 14 and 30: the choice waits in the Store, heading its gift row; after the pod Home goes there)
	var to_store := func(_k: int, _opts: Array):
		get_tree().root.set_meta("store_tab", 0)
		_on_nav_tap("NavStore", String(NAV_PATHS["NavStore"]))
	if DailyGifts.claim_today(self, s, to_store):
		_on_energy_changed()   # the counters and the red dots
	_patrol_box_soon()

# Patrol's turn, once the gift's reward card or pod has gone (a tab opened meanwhile: not this visit)
func _patrol_box_soon() -> void:
	_boxes_when_quiet(_patrol_box_try)

func _patrol_box_try() -> void:
	if not _boxes_quiet():
		return
	var s := Progress.read()
	Patrol.tick(s)
	if box_patrol_due(s):
		_patrol_box(s)

func _patrol_box(s: Dictionary) -> void:
	s[BOX_PATROL_KEY] = Patrol.today()
	Progress.write(s)
	_hide_panels()
	var p := Patrol.read(s)
	var coins := int(Patrol.ready(p).get("coins", 0))
	var o := {"title": "Patrol is full", "sub": ("%s coins waiting" % UIKit.num(coins)) if coins > 0 else "Loot waiting",
		"pic": load("res://icons/patrol.png"), "pic_px": 64, "close": "Later",
		"on_close": func(): _popup_layer = null,
		"main": ["COLLECT", _patrol_box_collect.bind(false)]}
	var cost := Patrol.fill_cost(p)
	if cost > 0 and Energy.update(s) >= cost:   # (a fill left today and the Fuel for it: else COLLECT alone)
		o["second"] = ["Collect x2  ·  %d %s" % [cost, Energy.WORD], _patrol_box_collect.bind(true)]
	var layer: Control = UIKit.sheet(self, o).layer
	layer.name = "PatrolBox"
	_popup_layer = layer

# COLLECT (free); `twice` = and the day's next fill for its Fuel (the Patrol page's Claim again), shown as one haul
func _patrol_box_collect(twice: bool) -> void:
	_popup_layer = null
	var s := Progress.read()
	var g := Patrol.claim(s)
	if twice:
		var c := Patrol.fill_cost(Patrol.read(s))
		if c > 0 and Energy.update(s) >= c:
			var g2 := Patrol.fill(s)
			if not g2.is_empty():
				g = Rewards.sum([g, g2])
	if g.is_empty():
		return
	Progress.write(s)
	_on_energy_changed()
	Rewards.card(self, "Patrol", g, {"save": s, "pic": load("res://icons/patrol.png")})

# capture hooks (CAP_CALL="_dbg_gift_box" / "_dbg_patrol_box"): the box whatever the day's note says
func _dbg_gift_box() -> void:
	_gift_box(Progress.read())

func _dbg_patrol_box() -> void:
	var s := Progress.read()
	Patrol.tick(s)
	_patrol_box(s)

func _dbg_patrol_x2() -> void:   # its second button: the collect and one fill, on one Rewards card
	_patrol_box_collect(true)
# ==== END PN_HOME ====
