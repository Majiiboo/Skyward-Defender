extends Control
# THE FORGE (2026-11-25; rebuilt 2026-12-07 from Rudy's phone notes, SETTLED-2026-12-07.md "FORGE").
# Rudy, 7 Dec: "the crafting machine takes a lot of space without saying enough. Make the process visual ... Merge and
# Craft more visually distinct; clearly show what the player can craft NOW (no exploring each resource to find out)."
#
# SINCE 10 DEC (w1_prep, AUDIT-au_base.md finding 3; REVIEW-w1_prep.md) THE LIST HAS TWO SUB-TABS, Refine | Craft, the
# machine's two modes: the one long list (READY NOW with nine rows, the ladder a screen down, the recipes under that)
# was three sections in one scroll. Refine shows the ladder (and the base's plan card when it is short); Craft shows
# READY NOW (recipes only, two lines each, with what the part is for) and NOT YET (the recipes that lack something).
# A refine step has no READY NOW card any more: its rung of the ladder is its card. The needs card got a heading.
# The page, top to bottom (as built 7 Dec, with the changes above):
#   (1 and 2 trade places on screen since the review of 7 Dec: the machine, the page's star, stands at the top and the
#   needs right under it)
#   1. WHAT YOU NEED, the headline: have / need of the next upgrades of the hero on duty (weapon, hero level, star)
#      and of the building to level next; at most NEED_ROWS_MAX rows, the short ones first; a tap says where it drops.
#   2. THE MACHINE, a short wide stage (ForgeBox, at most STAGE_H_MAX tall): it reads left to right, in -> forge -> out:
#      what goes in sits in the two LEFT sockets, the coins in the bottom-right one, what comes out in the top-right
#      one (the output tray), joined by a lit pipe. It ANSWERS the selection: pick something and its ingredients
#      appear in the sockets with the product ghosted in the chamber. One line under it says what comes out.
#      ART SLOT: Luna's 3:1 forge (ForgeBox.WIDE_PIC); until it exists, a crop of her machine (ForgeBox.M_VIEW).
#   3. THE LIST (it scrolls):
#      READY NOW: everything makeable this minute, refine steps included, each a wide card with the recipe in
#        pictures ("10 Alloy + 200 coins -> 1 Scrap Barrel"), "Make up to 4" and its own small Load button that loads
#        the machine; a count badge on the header.
#      REFINE (teal; the old Merge): Alloy -> Cells -> Cores as one vertical ladder. Three of a kind make one of the
#        next (Parts.MERGE / MERGE_COST). MERGING KEEPS A RESERVE: the defaults merge only what is beyond what the
#        next RESERVE_LEVELS levels of the building to level next ask for (_reserve); "Keeps 30 Alloy ..." says so.
#      CRAFT (amber): the recipes (Materials.RECIPES) in groups (GROUPS), what is missing in red, "Back tomorrow"
#        when the daily limit is used; a recipe's "i" holds its description and where it drops.
#   4. ONE gold button (minus and plus beside it): "CRAFT x1 · 200" / "MAKE 3 CELLS".
# THE MOMENT: the button changes the save FIRST (Parts.merge / Materials.craft_many, Progress.write, then
# Progress.bump("merges") once per merge or craft, as the Workshop did) and only then plays it: the pictures leave
# their card for the sockets, fly down the pipes into the chamber with rising notes, it spins up, a white flash and
# a shock ring, rays; the thing made rises with its name and a count that runs up, slides out to the output tray and
# on to its card, whose count ticks. When a craft completes a need, a short gold chip "Ready: Rook's weapon Lv.16 ·
# Go" links to it. A tap skips. Leaving the page in the middle loses nothing: nothing waits on the animation.
# The rules live in parts.gd and materials.gd; this page only asks them.
# Root metas read on open: "forge_tab" (0 = open on Refine, 1 = on Craft), "forge_back" (the scene Back returns to).
# Capture hooks: _dbg_tab(i), _dbg_fill(), _dbg_recipe(id, n), _dbg_go(hold_at_second, recipe, n), _dbg_chip().
# `_tab` is the machine's mode (0 = a refine loaded, 1 = a recipe loaded) AND the sub-tab on show (_show_tab).

const COIN := "coins"                        # a recipe's price sits in a forge socket like any ingredient
const ALL := "*all"                          # (the old "All spare" tile's key: the refine plan)
const WHERE := "Alloy: every fight. Cells: tough enemies, boss stages. Cores: bosses."
const RESERVE_LEVELS := 5                    # merging keeps the parts of this many next building levels
const GOALS := ["3 of the same part make 1 better part", "Turn spare parts into what upgrades need"]
const TEAL := Color(0.27, 0.86, 0.78)        # REFINE
const AMBER := Color(1.0, 0.68, 0.28)        # CRAFT
const NEED_ROWS_MAX := 2                     # the headline: at most this many rows
const CARD_H := 78.0                         # the plan's card (three lines)
const CARD_H_CRAFT := 62.0                   # a READY NOW recipe card (two lines)
const RCARD_H := 64.0                        # a CRAFT card (two across)
# (w1_prep, audit finding 3c: each group is named by what its parts are FOR, in two words; a READY NOW card wears the
# same two words beside its name)
const GROUPS := [["Weapon levels", ["barrel", "lens", "coil"]], ["Drone levels", ["rotor", "gyro", "flightcore"]],
	["Hero levels", ["suitpatch", "servojoint", "herocore"]], ["Pods & stars", ["key_e", "essence"]]]
const TAB_NAMES := ["Refine", "Craft"]   # the page's two sub-tabs = the machine's two modes (_tab)

var d := {}                 # the save as last read
var _have := {}             # what he owns (Parts.read: parts and materials)
var _disp := {}             # what the cards show: it runs behind the save while the moment plays
var _pend := {}             # card key -> how many of a landing are still ticking in
var _coins_shown := 0
var _tab := 0               # the machine's mode: 0 Refine, 1 Craft
var _in := {}               # REFINE: what is in the forge {kind: n} ...
var _order: Array = []      # ... and the order the kinds went in (their sockets)
var _recipe := ""           # CRAFT: the recipe picked ("" = none) ...
var _qty := 1               # ... how many of it ...
var _el := "ion"            # ... and the element, for the essence recipe
var _busy := false          # the moment is playing
var _made: Array = []       # the moment: what was made [{k, n, tile, fly}]
var _back_to := "res://hub.tscn"
var _cmax_c := {}           # Materials.craft_max per recipe (and element), once per save read (it copies the save)
var _why_c := {}            # why a recipe cannot be made that many times, once per save read
var _go_from := ""          # the card the moment's pictures leave from
var _done_rows: Array = []  # needs the last craft completed: [label, go]

var _box: ForgeBox
var _coin_lbl: Label
var _scroll: KineticScroll
var _list: VBoxContainer    # READY NOW, REFINE, CRAFT
var _ready_box: Control     # the READY NOW section (the Craft guide points at it)
var _refine_box: Control    # the REFINE ladder (the Refine guide points at it)
var _keep_lbl: Label        # "Keeps 30 Alloy for ..." under the ladder ...
var _all_btn: Button        # ... and "All spare" beside it
var _tiles := {}            # recipe id or part kind -> {btn, pic, name, count, badge, need, status, col}
var _rcards := {}           # READY NOW: "c:<recipe>" / "rf:<part>" / "plan" -> {btn, col}
var _steps := {}            # REFINE: part kind -> {btn, spare}
var _go_btn: Button
var _go_title: Label
var _go_cost: HBoxContainer
var _minus: Button
var _plus: Button
var _fly_layer: Control
var _catch: Control = null
var _goal_row: HBoxContainer
var _goal: Label            # the page's one goal, until its first-time guide has played
var _help: Button           # "?": the first-time guide again
var _el_btn: Button         # the Elements explainer, while the essence recipe is picked
var _need_box: PanelContainer   # WHAT YOU NEED: have / need for the hero on duty and the base
var _need_ids: Array = []   # what the needs are short of (Craft opens on the recipe that makes one)
var _tabs_slot: HBoxContainer   # the sub-tab strip's place (Refine | Craft), under the needs
var _craft_box: Control     # the recipes not ready yet (the Craft tab's second group)
var _ready_head: Control    # "READY NOW (n)" (the Craft tab's first group)
var _ready_none: Control    # "Nothing to make yet" (the Craft tab, nothing ready)
var _group_rows: Array = [] # CRAFT: [[label, grid]] (a group whose recipes are all ready goes out of sight)
var _chip: Control = null   # "Ready: ... · Go"

# THE FORGE AS A TAB OF THE HEROES PAGE (Rudy's phone, 2026-12-04; gear.gd _refresh_forge). Set before it enters the
# tree: no Back, title, coins or wallpaper of its own (the Heroes page has them), no entrance (the page slides in),
# its guide, its pop-ups and its notes go on the Heroes page (`host`: this page sits in the sliding pager, which
# clips), its guide starts when the tab is shown (shown()), and `saved` tells the page the save changed.
# forge.tscn still opens it alone (embedded false): the tests and the old way in.
signal saved
var embedded := false
var host: Control = null

# hold a recipe card or plus / minus: it repeats, faster and faster, while the finger stays down
var _hold_btn: BaseButton = null
var _hold_step := Callable()
var _hold_t := 0.0
var _hold_wait := 0.0
var _held := false          # the hold repeated: the release that follows adds nothing more

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if not embedded:
		MenuBackdrop.add_to(self)
	var tr := get_tree().root
	var start := -1
	if tr.has_meta("forge_tab"):
		start = clampi(int(tr.get_meta("forge_tab")), 0, 1)
		tr.remove_meta("forge_tab")
	if tr.has_meta("forge_back"):
		_back_to = String(tr.get_meta("forge_back"))
		tr.remove_meta("forge_back")
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if not embedded:   # (embedded: the Heroes page's own margins hold it)
		for m in ["margin_left", "margin_right"]:
			root.add_theme_constant_override(m, UIKit.SIDE)
		root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
		root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	root.add_child(outer)
	# Back, the title, the coins (embedded: the Heroes page's; the coin label is kept, unseen)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.focus_mode = Control.FOCUS_NONE
	back.pressed.connect(func(): get_tree().change_scene_to_file(_back_to))
	top.add_child(back)
	var ttl := UIKit.screen_title("FORGE")
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(ttl)
	var coin_row := UIKit.iconed(UIKit.ic("ic_coin", "ui_coin"), "0", 13, UIKit.TEXT, 18.0)
	coin_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_coin_lbl = coin_row.get_child(coin_row.get_child_count() - 1)
	top.add_child(coin_row)
	outer.add_child(top)
	top.visible = not embedded
	# 1. WHAT YOU NEED: the headline
	_need_box = PanelContainer.new()
	_need_box.name = "ForgeNeed"
	var nsb := UIKit.box(Color(UIKit.CARD, 0.9), UIKit.T_BORDER, 14, 1)
	nsb.content_margin_left = 10
	nsb.content_margin_right = 10
	nsb.content_margin_top = 8
	nsb.content_margin_bottom = 8
	_need_box.add_theme_stylebox_override("panel", nsb)
	UIKit.surface(_need_box)
	# 2. the machine: the stage everything happens on. It is the page's star and stands at the top; the needs sit
	# right under it (the page grammar, rule 1: the top belongs to the star; review 7 Dec)
	_box = ForgeBox.new()
	_box.slot_down.connect(_on_slot_down)
	_box.result_out.connect(_on_result_out)
	_box.left_out.connect(_on_left_out)
	_box.finished.connect(_end_moment)
	outer.add_child(_box)
	outer.add_child(_need_box)
	_fit_box()
	resized.connect(_fit_box)
	_help = UIKit.ghost_button("?", 14)
	_help.name = "ForgeHelp"
	_help.focus_mode = Control.FOCUS_NONE
	_help.custom_minimum_size = Vector2(36, 36)
	_help.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_help.offset_left = -38.0
	_help.offset_right = -2.0
	_help.offset_top = 2.0
	_help.offset_bottom = 38.0
	_help.pressed.connect(func(): _guide(true))
	_box.add_child(_help)
	# 2b. the goal in one line (until its guide has played) and, for the essence, the Elements explainer
	_goal_row = HBoxContainer.new()
	_goal_row.add_theme_constant_override("separation", 6)
	_goal = UIKit.label("", 12, UIKit.SOFT)
	_goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_goal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIKit.fit(_goal, 10)
	_goal_row.add_child(_goal)
	_el_btn = UIKit.ghost_button("Elements", 12)
	_el_btn.focus_mode = Control.FOCUS_NONE
	_el_btn.custom_minimum_size = Vector2(0, 44)
	_el_btn.pressed.connect(func(): ElementsChart.show(_ui(), int(d.get("selected_stage", d.get("stage_unlocked", 1))), 1))
	_goal_row.add_child(_el_btn)
	outer.add_child(_goal_row)
	# 2c. THE TWO SUB-TABS (w1_prep, audit finding 3): the page was three sections in one long scroll (READY NOW with
	# nine rows, the Refine chain a full screen down, the recipes under that). The machine always had two modes;
	# they are now the same sub-tab strip the Base page has, and the list under it shows only that mode's things.
	_tabs_slot = HBoxContainer.new()
	_tabs_slot.name = "ForgeTabs"
	outer.add_child(_tabs_slot)
	# 3. the list: READY NOW, REFINE, CRAFT
	_scroll = KineticScroll.new()   # the house list: a drag scrolls from anywhere, a card still takes a tap
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(_scroll)
	_scroll.remember("forge/list")
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 14)
	_scroll.set_content(_list)
	# 4. the one gold button (minus and plus beside it)
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 8)
	_minus = _step_btn(false)
	_minus.button_down.connect(func():
		_qty_step(-1)
		_hold_start(_minus, func(): return _qty_step(-1)))
	bot.add_child(_minus)
	_go_btn = UIKit.gold_button("", 17)
	_go_btn.focus_mode = Control.FOCUS_NONE
	_go_btn.custom_minimum_size = Vector2(0, 54)
	_go_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStates.gold_corners(_go_btn)   # the page's ONE main action (the shared kit, ui_states.gd part 4)
	var gh := HBoxContainer.new()
	gh.set_anchors_preset(Control.PRESET_FULL_RECT)
	gh.alignment = BoxContainer.ALIGNMENT_CENTER
	gh.add_theme_constant_override("separation", 12)
	gh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_go_title = UIKit.title("MERGE", 18, UIKit.GOLD_INK)
	gh.add_child(_go_title)
	_go_cost = UIKit.iconed(UIKit.ic("ic_coin", "ui_coin"), "0", 15, UIKit.GOLD_INK, 20.0)
	_go_cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(_go_cost.get_child(_go_cost.get_child_count() - 1) as Label).add_theme_font_override("font", UIKit.title_font())
	UIKit.on_gold(_go_cost)   # a gold coin on a gold button: tinted dark so it shows
	gh.add_child(_go_cost)
	_go_btn.add_child(gh)
	_go_btn.pressed.connect(_go)
	_go_btn.gui_input.connect(_go_short_tap)   # (pgcard: while it is dark for want of a part, a tap says where to find it)
	bot.add_child(_go_btn)
	_plus = _step_btn(true)
	_plus.button_down.connect(func():
		_qty_step(1)
		_hold_start(_plus, func(): return _qty_step(1)))
	bot.add_child(_plus)
	outer.add_child(bot)
	# what flies between the forge and the cards rides above the page
	_fly_layer = Control.new()
	_fly_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fly_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fly_layer)
	_read()
	_el = Heroes.element_of(_duty())   # the essence recipe starts on the element of the hero on duty
	_auto_pick(start)
	_build_shelf()
	_list.modulate.a = 0.0
	create_tween().tween_property(_list, "modulate:a", 1.0, 0.2)
	_paint()
	if embedded:
		return   # (no entrance: the page slides in; the guide waits for tab_shown())
	UIKit.enter(self)
	get_tree().create_timer(0.6).timeout.connect(_guide.bind(false))   # the first time: the guide

# where the guide, the pop-ups and the notes go: the Heroes page when the Forge is its tab, else this page
func _ui() -> Control:
	return host if embedded and host != null and is_instance_valid(host) else self

# (embedded) the tab is now the page on show: its first-time guide, as the page of its own played it on opening
func tab_shown() -> void:
	if is_inside_tree():
		get_tree().create_timer(0.6).timeout.connect(_guide.bind(false))

# (embedded) the page went to another tab: a guide of the Forge goes with it (it points at the Forge)
func tab_hidden() -> void:
	var t := Hints.tour_on(_ui())
	if t != null and String(t.name).begins_with("Tour_forge"):
		t.queue_free()
		_ui().remove_meta("tour")

# (embedded) the save changed while the tab was away: the list, the needs and the button from the save again
func refresh() -> void:
	if _busy:
		return
	_read()
	if _tab == 1 and _recipe == "":
		_pick_needed()
	_build_shelf()
	_paint()

func _process(delta: float) -> void:
	if _hold_btn == null:
		return
	if not is_instance_valid(_hold_btn) or not _hold_btn.button_pressed or _busy:
		_hold_btn = null
		return
	_hold_t -= delta
	while _hold_t <= 0.0 and _hold_btn != null:   # a slow frame can owe more than one step
		_held = true
		if not bool(_hold_step.call()):
			_hold_btn = null
			break
		_hold_wait = maxf(_hold_wait * 0.86, 0.03)
		_hold_t += _hold_wait

# the machine's stage: as wide as the column, at most ForgeBox.STAGE_H_MAX tall (a short wide stage, Rudy 7 Dec)
func _fit_box() -> void:
	var vp := get_viewport_rect().size
	var w: float = size.x if size.x > 1.0 else vp.x - 2.0 * UIKit.SIDE
	if not embedded:
		w = maxf(size.x, vp.x) - 2.0 * UIKit.SIDE
	var hh: float = size.y if size.y > 1.0 else vp.y
	var bh: float = _box.height_for(w, maxf(hh, vp.y * 0.5))
	if absf(_box.custom_minimum_size.y - bh) > 0.5:
		_box.custom_minimum_size = Vector2(0, bh)

func _hold_start(b: BaseButton, step: Callable) -> void:
	_hold_btn = b
	_hold_step = step
	_hold_t = 0.38
	_hold_wait = 0.11
	_held = false

# ------------------------------------------------------------------ small helpers

# what he owns: the parts and materials, and the shards of the hero on duty (the "shards" recipe made them)
func _holds() -> Dictionary:
	var have := Parts.read(d)
	var hh := Heroes.read(d)
	have[Materials.SHARDS] = Heroes.shards(hh, Heroes.selected(hh))
	return have

# ---- what the hero on duty and the base need next (the headline, the reserve merging keeps, the recipe picked)

# "Rook's", "Sparks'"
func _whose(hid: String) -> String:
	var n := String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) else "Your hero"
	return n + ("'" if n.ends_with("s") else "'s")

# (both read once per save read, _read: a hold repaints the page many times a second)
var _duty_id := ""
var _wlv := 1

func _duty() -> String:
	if _duty_id == "":
		_duty_id = String(Heroes.selected(Heroes.read(d)))
	return _duty_id

# his weapon's level now
func _weapon_lv() -> int:
	return _wlv

func _weapon_lv_read() -> int:
	var a := Arsenal.read(d)
	var hid := _duty()
	if not a.has(hid):
		return 1
	return Arsenal.level(a, hid, Arsenal.equipped(a, hid))

# what his next `n` weapon levels ask for (Materials.weapon_need: its own line only since 2026-12-04)
func _weapon_need(n: int) -> Dictionary:
	var out := {}
	var lv := _weapon_lv()
	var el := Heroes.element_of(_duty())
	for l in range(lv, mini(lv + n, GearData.MAX_LEVEL)):
		var nd := Materials.weapon_need(l, el)
		for k in nd:
			out[k] = int(out.get(k, 0)) + int(nd[k])
	return out

# REFINE WORKS FOR THE BASE (build step 3, 2026-12-04): Alloy, Cells and Cores left weapon prices, so the refine
# needs, reserve and plan follow the building to level next: the lowest one on the base (not at max), else the
# lowest one built. {} when nothing is built. Read once per save read (_read).
var _bt := {}
func _base_target_read() -> Dictionary:
	var b := Base.read(d)
	var best := ""
	var pool: Array = []
	for id in b.slots:
		if String(id) != "":
			pool.append(String(id))
	if pool.is_empty():
		pool = Array(b.levels.keys())
	for id in pool:
		var lv := Base.level(b, String(id))
		if lv <= 0 or lv >= Base.MAX_LEVEL:
			continue
		if best == "" or lv < Base.level(b, best):
			best = String(id)
	if best == "":
		return {}
	return {"id": best, "lv": Base.level(b, best), "name": String(Base.BUILDINGS[best].name)}

# "Shield Lv.5" (the building's next level)
func _base_label() -> String:
	return "%s Lv.%d" % [String(_bt.name), int(_bt.lv) + 1] if not _bt.is_empty() else "Your base"

# "the Shield Generator's" (for "Keeps 40 Alloy for the Shield Generator's next levels")
func _bname() -> String:
	return ("the %s's" % String(_bt.name)) if not _bt.is_empty() else "your base's"

# what its next `n` levels ask for (Base.level_parts)
func _base_need(n: int) -> Dictionary:
	var out := {}
	if _bt.is_empty():
		return out
	for l in range(int(_bt.lv), mini(int(_bt.lv) + n, Base.MAX_LEVEL)):
		var nd := Base.level_parts(l)
		for k in nd:
			out[k] = int(out.get(k, 0)) + int(nd[k])
	return out

# what refining keeps back: the Alloy and Cells of that building's next RESERVE_LEVELS levels
func _reserve() -> Dictionary:
	var w := _base_need(RESERVE_LEVELS)
	return {"alloy": int(w.get("alloy", 0)), "cell": int(w.get("cell", 0))}

# full sets of `k` beyond the reserve (what the refine defaults may merge)
func _spare_sets(k: String) -> int:
	if not Parts.MERGE.has(k):
		return 0
	return maxi(0, int(_disp.get(k, 0)) - int(_reserve().get(k, 0))) / Parts.MERGE_COST

# the needs: [label, {id: need}, go] for his next weapon level, his next hero level, his next star and the building
# to level next (in that order: Craft opens on the first recipe that makes one). `go` = where "Go" leads.
func _need_rows() -> Array:
	var rows: Array = []
	var hid := _duty()
	var who := _whose(hid)
	var lv := _weapon_lv()
	var mats := _weapon_need(1)   # (its own line only: no Alloy, Cells or Cores since 2026-12-04)
	if lv < GearData.MAX_LEVEL and not mats.is_empty():
		rows.append(["%s weapon Lv.%d" % [who, lv + 1], mats, "weapon"])
	var hh := Heroes.read(d)
	var hl := Heroes.level(hh, hid)
	var hp := Heroes.level_parts(hl) if hl < Heroes.MAX_LEVEL else {}
	if not hp.is_empty():   # his next hero level (the hero line, step 2): the Suit Patch recipe opens on it
		rows.append(["%s Lv.%d" % [String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) else "Hero", hl + 1], hp, "hero"])
	if Heroes.tier(hh, hid) < Heroes.MAX_TIER:
		var sn: Dictionary = Heroes.star_need(hh, hid).get("mats", {})
		if not sn.is_empty():
			rows.append(["%s next star" % who, sn, "star"])
	if not _bt.is_empty():
		var bn := _base_need(1)
		if not bn.is_empty():
			rows.append([_base_label(), bn, "base"])
	return rows

func _row_short(row: Array, have: Dictionary) -> bool:
	var nd: Dictionary = row[1]
	for k in nd:
		if int(have.get(k, 0)) < int(nd[k]):
			return true
	return false

# the needs that are short right now, by what he holds (`have`): [[label, go]]
func _short_rows(have: Dictionary) -> Array:
	var out: Array = []
	for row in _need_rows():
		if _row_short(row, have):
			out.append([String(row[0]), String(row[2])])
	return out

# what the needs are short of (read once per save read)
func _find_needs() -> void:
	_need_ids = []
	for row in _need_rows():
		var nd: Dictionary = row[1]
		for k in nd:
			if int(_have.get(k, 0)) < int(nd[k]) and not _need_ids.has(String(k)):
				_need_ids.append(String(k))

# Craft: pick the recipe that makes something the needs are short of (an essence: in his element)
func _pick_needed() -> void:
	_find_needs()
	if _recipe != "":
		return
	for k in _need_ids:
		for r in Materials.RECIPES:
			var mk := Materials.makes(r, Heroes.element_of(_duty()))
			if r.get("pick", false) and String(k).begins_with("ess_"):
				_recipe = String(r.id)
				_el = String(Materials.KINDS[k].element)
				return
			if mk.has(k):
				_recipe = String(r.id)
				return

func _recipe_needed(r: Dictionary) -> bool:
	if r.get("pick", false):
		for k in _need_ids:
			if String(k).begins_with("ess_"):
				return true
		return false
	for k in r.makes:
		if _need_ids.has(String(k)):
			return true
	return false

# the needs line when there is nothing to show. Refine names the building and, when the machine keeps parts back
# for its later levels, says so (overnight UI review 2026-12-05: the old "next building level needs no parts" sat
# under "Keeps 30 Alloy for the Shield Generator's next levels" and the two read as opposite)
func _no_need_text() -> String:
	if _tab != 0:
		return "Nothing short right now. Recipes are for later levels."
	if _bt.is_empty():
		return "Refine spare parts for your base."
	return "%s needs no parts.%s" % [_base_label(), " Later levels do." if _keep_text() != "" else " Refine for later."]

func _need_empty() -> bool:
	return _need_rows().is_empty()

# the headline: the short rows first, at most NEED_ROWS_MAX
func _paint_need() -> void:
	for c in _need_box.get_children():
		_need_box.remove_child(c)
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_need_box.add_child(v)
	var rows := _need_rows()
	# THE CLEAR TOP CARD (w1_prep, audit finding 3b): it had no heading, grey text, a wide gap between its two rows and
	# "14/2" for a need that is met; the most useful thing on the page looked switched off. Now: a heading, white
	# words, tight rows, and each part as the shared price pill (a tick when met, red have/need only when short).
	var hd := UIKit.title("FOR YOUR NEXT UPGRADES", 11, UIKit.SOFT)
	hd.name = "NeedHead"
	v.add_child(hd)
	if rows.is_empty():
		var l := UIKit.label(_no_need_text(), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		l.name = "NoNeed"
		l.custom_minimum_size = Vector2(0, 36)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		return
	var shown: Array = []
	for row in rows:
		if _row_short(row, _disp):
			shown.append(row)
	for row in rows:
		if not shown.has(row):
			shown.append(row)
	for row in shown.slice(0, NEED_ROWS_MAX):
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var nl := UIKit.label(String(row[0]), 13, UIKit.TEXT)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		UIKit.fit(nl, 11)
		h.add_child(nl)
		var nd: Dictionary = row[1]
		for k in nd:
			var chip := TabKit.price_pill(String(k), int(_disp.get(k, 0)), int(nd[k]))   # (a tap says where it drops; 50 to the touch: TouchPad, inside the pill)
			chip.name = "Need_" + String(k)
			chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(chip)
		v.add_child(h)

# the first-time guide of the machine's mode (Hints.tour); `again` = the "?" button
func _tour_id() -> String:
	return "forge_merge" if _tab == 0 else "forge_craft"

func _guide(again: bool) -> void:
	if not is_inside_tree() or _busy or (embedded and not is_visible_in_tree()):   # (embedded: only while its tab is on show)
		return
	var shelf: Control = _refine_box if _tab == 0 else _ready_box
	if shelf == null or not is_instance_valid(shelf):
		shelf = _list
	var tgt := {"box": _box, "need": _need_box, "shelf": shelf, "go": _go_btn}
	Hints.tour(_ui(), _tour_id(), tgt, again)

func _tex(k: String) -> Texture2D:
	if k == COIN:
		return UIKit.ic("ic_coin", "ui_coin")
	return Materials.icon(k) if (Materials.is_material(k) or k == Materials.SHARDS) else Parts.icon(k)

func _col(k: String) -> Color:
	if k == COIN:
		return UIKit.GOLD
	if Materials.is_material(k):
		return Materials.color_of(k)
	return Parts.KINDS[k].color if Parts.KINDS.has(k) else UIKit.CYAN

func _name(k: String) -> String:
	if k == COIN:
		return "coins"
	if Materials.is_material(k) or k == Materials.SHARDS:
		return Materials.name_of(k)
	return String(Parts.kind(k).name)

# "9 Alloy", "3 Cells", "1 Core"
func _n_name(k: String, n: int) -> String:
	var s := Parts.text({k: n})
	if n != 1 and Parts.KINDS.has(k) and k != "alloy":
		s += "s"
	return s

# a point inside `node`, in this page's own coordinates
func _at(node: Control, local: Vector2) -> Vector2:
	return node.global_position + local - global_position

func _step_btn(plus: bool) -> Button:
	var b := UIKit.teal_button("", 14)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(54, 54)
	b.draw.connect(func():
		var c := b.size * 0.5
		var col := Color(UIKit.TEXT, 0.3 if b.disabled else 1.0)
		b.draw_line(c - Vector2(9, 0), c + Vector2(9, 0), col, 3.0, true)
		if plus:
			b.draw_line(c - Vector2(0, 9), c + Vector2(0, 9), col, 3.0, true))
	return b

func _toast(text: String) -> void:
	var at := _ui()   # (embedded: over the Heroes page, above its gold button; the sliding pager clips)
	var old := at.get_node_or_null("Toast")
	if old:
		old.name = "ToastOld"
		old.queue_free()
	var l := UIKit.label(text, 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var p := PanelContainer.new()
	p.name = "Toast"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(0.02, 0.04, 0.09, 0.95), 16, Vector2(16, 10)))
	p.add_child(l)
	p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -86.0   # clear of the gold button
	p.custom_minimum_size = Vector2(300, 0)
	at.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)

# ------------------------------------------------------------------ the save

func _read() -> void:
	d = Progress.read()
	_duty_id = ""
	_wlv = _weapon_lv_read()
	_bt = _base_target_read()
	_have = _holds()
	_disp = _have.duplicate()
	_coins_shown = int(d.get("coins", 0))
	_cmax_c = {}
	_why_c = {}
	# never more in the forge than he owns
	for k in _order.duplicate():
		_in[k] = mini(int(_in.get(k, 0)), int(_have.get(k, 0)))
		if int(_in[k]) <= 0:
			_in.erase(k)
			_order.erase(k)
	_find_needs()

# how many of `r` he can make now (Materials.craft_max copies the whole save: asked once per save read)
func _cmax(r: Dictionary) -> int:
	if r.is_empty():
		return 0
	var key := String(r.id) + ("|" + _el if r.get("pick", false) else "")
	if not _cmax_c.has(key):
		_cmax_c[key] = Materials.craft_max(d, r, _el)
	return int(_cmax_c[key])

func _can_merge_any() -> bool:
	for k in Parts.MERGE:
		if int(_have.get(k, 0)) >= Parts.MERGE_COST:
			return true
	return false

# how many sets the forge holds right now
func _sets_in() -> int:
	var n := 0
	for k in _order:
		n += int(_in.get(k, 0)) / Parts.MERGE_COST
	return n

# "" when the picked recipe can be made `_qty` times, else why not (asked of the rules, on a copy, once per read)
func _why_not_craft() -> String:
	if _recipe == "":
		return "Pick a recipe"
	var r := Materials.recipe(_recipe)
	if _qty <= _cmax(r):
		return ""
	var key := "%s|%s|%d" % [_recipe, _el, _qty]
	if not _why_c.has(key):
		_why_c[key] = Materials.craft_many(d.duplicate(true), r, _el, _qty)
	return String(_why_c[key])

# what a recipe is short of, in a few words ("" = nothing): "Back tomorrow", "Need 3 Scrap Barrels", "Need 400 coins"
func _missing(r: Dictionary) -> String:
	if Materials.daily_left(d, r) == 0:
		return "Back tomorrow"
	var nd: Dictionary = r.needs
	for k in nd:
		var short := int(nd[k]) - int(_disp.get(k, 0))
		if short > 0:
			return "Need %d %s" % [short, _name(String(k))]
	var cs := int(r.get("coins", 0)) - _coins_shown
	if cs > 0:
		return "Need %s coins" % UIKit.num(cs)
	return ""

# (pgcard) EXACTLY what the loaded recipe is short of for the count asked for: [[key, how many more], ...], the coins
# last (COIN); empty = nothing is missing (or it is the daily limit, which no material fixes)
func _missing_list(r: Dictionary, qty: int) -> Array:
	var out: Array = []
	if r.is_empty() or Materials.daily_left(d, r) == 0:
		return out
	var nd: Dictionary = r.needs
	for k in nd:
		var short := int(nd[k]) * maxi(qty, 1) - int(_disp.get(k, 0))
		if short > 0:
			out.append([String(k), short])
	var cs := int(r.get("coins", 0)) * maxi(qty, 1) - _coins_shown
	if cs > 0:
		out.append([COIN, cs])
	return out

# a small chip under the machine for one missing thing: its picture and "3 more" in warning red; a tap: where to find it
func _missing_chip(k: String, n: int) -> Control:
	var p := PanelContainer.new()
	p.name = "Missing_" + k
	p.add_theme_stylebox_override("panel", UIKit.pill(UIKit.T_INSET, 13, Vector2(9, 5)))   # (27 tall: with the 12 a side a touch area grows, a finger's 50)
	var row := UIKit.iconed(_tex(k), "%s more" % UIKit.num(n), 12, UIKit.T_WARN_TEXT, 17.0)
	for c in row.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(row)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	Sources.tap(p, "coins" if k == COIN else k)
	TouchPad.pad(p)
	return p

# the dark gold button names what is missing: a tap on it opens "Where to find it" for that thing
func _go_short_tap(ev: InputEvent) -> void:
	if not _go_btn.disabled or _busy or _tab != 1 or _recipe == "":
		return
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not (ev as InputEventMouseButton).pressed:
		var miss := _missing_list(Materials.recipe(_recipe), _qty)
		if not miss.is_empty():
			Sfx.play("tap", 0.9)
			Sources.show(_ui(), "coins" if String(miss[0][0]) == COIN else String(miss[0][0]))

# ------------------------------------------------------------------ what the machine is loaded with

# the card the machine answers: "c:<recipe>", "plan" (the refine plan), "rf:<part>"; "" = none
func _sel_key() -> String:
	if _tab == 1:
		return ("c:" + _recipe) if _recipe != "" else ""
	if _order.is_empty():
		return "plan"
	if _order.size() == 1:
		return "rf:" + String(_order[0])
	return ""

# the machine's mode: 0 Refine, 1 Craft (the first time a mode is used, its guide plays)
func _mode(i: int) -> void:
	if i == _tab:
		return
	_tab = i
	_hold_btn = null
	_show_tab()   # (the sub-tab strip and the list follow the machine's mode)
	if Hints.tour_on(_ui()) != null:   # a guide of the other mode gives way to this one's
		Hints.tour_on(_ui()).queue_free()
		_ui().remove_meta("tour")
	if is_inside_tree():
		get_tree().create_timer(0.4).timeout.connect(_guide.bind(false))

# (kept for the tests and the capture hooks) 0 = the refine plan, 1 = Craft on the recipe the needs ask for
func _set_tab(i: int) -> void:
	i = clampi(i, 0, 1)
	if _busy or i == _tab:
		return
	_mode(i)
	_read()
	if _tab == 1:
		_pick_needed()
	else:
		_in = {}
		_order = []
	_box.pulse()
	_paint()

# what can be made this minute: [{t: "craft", id, max, need} | {t: "plan"} | {t: "refine", k, max}]; needed recipes
# first, then the refine plan when a building is short, the refine steps, the other recipes
func _ready_list() -> Array:
	var need_c: Array = []
	var other_c: Array = []
	for r in Materials.RECIPES:
		var m := _cmax(r)
		if m <= 0:
			continue
		var e := {"t": "craft", "id": String(r.id), "max": m, "need": _recipe_needed(r)}
		if bool(e.need):
			need_c.append(e)
		else:
			other_c.append(e)
	var out: Array = need_c.duplicate()
	if _plan_sets(_plan_need()) > 0:
		out.append({"t": "plan", "need": true})
	for k in Parts.ORDER:
		var sets := _spare_sets(String(k))
		if sets > 0:
			out.append({"t": "refine", "k": String(k), "max": sets})
	out.append_array(other_c)
	return out

# open on: Refine (forge_tab 0), Craft on what the needs ask for (forge_tab 1), else the first thing ready now
func _auto_pick(start: int) -> void:
	if start == 0:
		_tab = 0
		return
	if start == 1:
		_tab = 1
		_pick_needed()
		if _recipe == "":
			for e in _ready_list():
				if String(e.t) == "craft":
					_recipe = String(e.id)
					break
		return
	var rl := _ready_list()
	if not rl.is_empty():
		_apply_entry(rl[0], false)
		return
	_tab = 1
	_pick_needed()   # nothing ready: the recipe the needs ask for, with what it is short of in red
	if _recipe == "":
		_tab = 0

# a READY NOW card's Load (or the card itself)
func _apply_entry(e: Dictionary, user: bool) -> void:
	match String(e.t):
		"craft":
			_select_recipe(String(e.id), user)
		"plan":
			_load_plan(user)
		"refine":
			_load_refine(String(e.k), user)

func _select_recipe(id: String, user: bool) -> void:
	if _busy or Materials.recipe(id).is_empty():
		return
	if user:
		_mode(1)
	else:
		_tab = 1
	_recipe = id
	_qty = 1
	if user:
		_loaded_fx()

# the refine plan: what the building to level next is short of, else every spare set (the machine shows it)
func _load_plan(user: bool) -> void:
	if _busy:
		return
	if user:
		_mode(0)
	else:
		_tab = 0
	_in = {}
	_order = []
	if user:
		_loaded_fx()

# one refine step: its spare sets (at least one set when he has three: he asked for it)
func _load_refine(k: String, user: bool) -> void:
	if _busy or not Parts.MERGE.has(k):
		return
	var have := int(_disp.get(k, 0))
	if have < Parts.MERGE_COST:
		if user:
			Sfx.play("locked")
			_toast("Refining takes %d %s." % [Parts.MERGE_COST, String(Parts.kind(k).name)])
		return
	if user:
		_mode(0)
	else:
		_tab = 0
	_in = {k: maxi(_spare_sets(k), 1) * Parts.MERGE_COST}
	_order = [k]
	if user:
		_loaded_fx()

# the machine answers a pick: a sound, the chamber kicks, the page repaints
func _loaded_fx() -> void:
	Sfx.play_rising("gem", 0.035, 600, 16)
	_box.pulse()
	for i in 4:
		_box.punch(i)
	_paint()
	var key := _sel_key()
	_pop_tile(key)
	if _fly_layer.get_child_count() <= 8:   # what goes in hops from its card into its socket
		var from := _tile_pos(key)
		for i in _box.slots.size():
			_fly(_box.slots[i].tex, from, _at(_box, _box.slot_pos(i)), 36.0, 30.0, 0.2)

# ------------------------------------------------------------------ the list: READY NOW, REFINE, CRAFT

func _build_shelf() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_tiles = {}
	_rcards = {}
	_steps = {}
	_pend = {}
	# READY NOW
	var rl := _ready_list()
	var rv := VBoxContainer.new()
	rv.name = "ReadyNow"
	rv.add_theme_constant_override("separation", 8)
	var n_craft := 0
	for e in rl:
		if String(e.t) == "craft":
			n_craft += 1
	_ready_head = _section_head("READY NOW", UIKit.TEXT, n_craft)   # (Craft tab: what a recipe can make this minute)
	rv.add_child(_ready_head)
	_ready_none = UIKit.label("Nothing to make yet. Fights drop parts.", 12, UIKit.SOFT)
	_ready_none.custom_minimum_size = Vector2(0, 28)
	_ready_none.set_meta("none", n_craft == 0)
	rv.add_child(_ready_none)
	for e in rl:
		if String(e.t) == "refine":
			continue   # (a refine step's card said what its own rung of the ladder says, with the same button: the ladder is the Refine tab now)
		rv.add_child(_ready_card(e))
	_list.add_child(rv)
	_ready_box = rv
	# REFINE
	var fv := VBoxContainer.new()
	fv.name = "Refine"
	fv.add_theme_constant_override("separation", 8)
	fv.add_child(_section_head("REFINE", TEAL, -1))
	fv.add_child(_ladder())
	_list.add_child(fv)
	_refine_box = fv
	# CRAFT
	var cv := VBoxContainer.new()
	cv.name = "Craft"
	cv.add_theme_constant_override("separation", 8)
	cv.add_child(_section_head("NOT YET", AMBER, -1))   # (Craft tab: the recipes that still lack something, what in red)
	var placed := {}
	_group_rows = []
	for g in GROUPS:
		var ids: Array = []
		for id in g[1]:
			if not Materials.recipe(String(id)).is_empty():
				ids.append(String(id))
		if String(g[0]) == String(GROUPS[-1][0]):   # a recipe no group names goes with the last
			for r in Materials.RECIPES:
				var known := false
				for g2 in GROUPS:
					if Array(g2[1]).has(String(r.id)):
						known = true
				if not known:
					ids.append(String(r.id))
		if ids.is_empty():
			continue
		var gl := UIKit.label(String(g[0]), 12, UIKit.SOFT)
		cv.add_child(gl)
		_group_rows.append([gl, null])
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		for id in ids:
			if placed.has(id):
				continue
			placed[id] = true
			grid.add_child(_recipe_card(String(id)))
		cv.add_child(grid)
		_group_rows[-1][1] = grid
	_list.add_child(cv)
	_craft_box = cv
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(0, 8)
	_list.add_child(pad)
	_show_tab()

# THE SUB-TAB STRIP (the same one the Base page has: UIKit.sub_tabs). No red dots on it: a dot is for something NEW or
# FREE, and "you can make something" is told by READY NOW's count and the lit gold button (audit finding 9).
func _paint_tabs() -> void:
	if not is_instance_valid(_tabs_slot):
		return
	if int(_tabs_slot.get_meta("tab", -1)) == _tab and _tabs_slot.get_child_count() > 0:
		return
	_tabs_slot.set_meta("tab", _tab)
	for c in _tabs_slot.get_children():
		_tabs_slot.remove_child(c)
		c.queue_free()
	var strip := UIKit.sub_tabs(TAB_NAMES, _tab, func(i: int) -> void:
		if i == _tab or _busy:
			_tabs_slot.set_meta("tab", -1)   # (a tap that changes nothing: the strip goes back to the mode it is in)
			_paint_tabs.call_deferred()
			return
		Sfx.play("tap")
		_set_tab(i))
	strip.name = "ForgeSubTabs"
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs_slot.add_child(strip)

# WHAT THE LIST SHOWS for the machine's mode, so each sub-tab fits about a screen:
#   Refine  the plan's card when the base is short of something refining can make, then the ladder Alloy -> Cells -> Cores
#   Craft   READY NOW (the recipes that can be made this minute), then NOT YET (the others, what they lack in red;
#           a recipe that is ready is not shown a second time there)
func _show_tab() -> void:
	_paint_tabs()
	if not is_instance_valid(_ready_box) or not is_instance_valid(_refine_box) or not is_instance_valid(_craft_box):
		return
	var craft := _tab == 1
	var any_ready := false
	for key in _rcards:
		var cb: Control = _rcards[key].btn
		cb.visible = String(key).begins_with("c:") == craft
		any_ready = any_ready or cb.visible
	_ready_head.visible = craft
	_ready_none.visible = craft and bool(_ready_none.get_meta("none", false))
	_ready_box.visible = any_ready or craft
	_refine_box.visible = not craft
	var any_left := false
	for gr in _group_rows:
		var grid := gr[1] as GridContainer
		if grid == null:
			continue
		var seen := false
		for card in grid.get_children():
			var rid := String((card as Control).name).trim_prefix("Recipe_")
			(card as Control).visible = not _rcards.has("c:" + rid)
			seen = seen or (card as Control).visible
		grid.visible = seen
		(gr[0] as Control).visible = seen
		any_left = any_left or seen
	_craft_box.visible = craft and any_left

# what a recipe's part is for, in two words (its group's name: "Weapon levels")
func _for_what(id: String) -> String:
	for g in GROUPS:
		if Array(g[1]).has(id):
			return String(g[0])
	return String(GROUPS[-1][0])

# "READY NOW (3)": a section's name in its colour, a count badge when `n` >= 0
func _section_head(text: String, col: Color, n: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var bar := ColorRect.new()
	bar.color = col
	bar.custom_minimum_size = Vector2(4, 16)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(bar)
	var t := UIKit.title(text, 14, col)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	if n >= 0:
		var b := PanelContainer.new()
		b.name = "ReadyCount"
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CYAN, 0.9) if n > 0 else Color(0.42, 0.47, 0.58, 0.9), 9, Vector2(7, 0)))
		b.add_child(UIKit.title(str(n), 12, Color(0.03, 0.06, 0.12)))
		h.add_child(b)
	return h

# a card's face: dark, its section's colour as a stripe on the left. The card the machine shows wears the house
# SELECTED state (SETTLED-2026-12-07 grammar addendum: a lit frame and a slight lift in cool light; cyan = selected,
# UIKit's colour rule), never the warm fill of IN USE, whatever its section's colour
func _card_style(b: Button, accent: Color, lit: bool) -> void:
	# (the shared kit, ui_states.gd: the glass, and SELECTED = its frame_style: the cool lit frame and the lift)
	var sb := UIStates.glass(16.0, Color(0, 0, 0, 0))
	sb.set_content_margin_all(0)
	if lit:
		sb = UIStates.frame_style(sb, UIStates.SELECTED)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, sb)
	b.set_meta("accent", accent)
	b.queue_redraw()

func _card_btn(h: float) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# the section's colour down the left edge (a stripe the border alone draws too thin to read)
	b.draw.connect(func():
		var ac: Color = b.get_meta("accent", UIKit.CYAN)
		b.draw_rect(Rect2(2, 10, 3, maxf(b.size.y - 20.0, 4.0)), Color(ac, 0.9)))
	UIKit.press_fx(b)
	UIKit.surface(b)   # lit like every card (DESIGN-BAR rule 7)
	return b

func _pic(px: float) -> TextureRect:
	var pic := TextureRect.new()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(px, px)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic

func _margin(c: Control, l: int, t: int, r: int, b: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_bottom", b)
	m.add_child(c)
	return m

# THE RECIPE IN PICTURES: "10 [alloy] + 200 [coin] -> 1 [barrel]"; `ins` / `outs` = [[id, n]]; short ones red
func _recipe_row(ins: Array, outs: Array, px: float = 20.0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in ins.size():
		var k := String(ins[i][0])
		var n := int(ins[i][1])
		if i > 0:
			h.add_child(UIKit.label("+", 12, UIKit.SOFT))
		var have := _coins_shown if k == COIN else int(_disp.get(k, 0))
		h.add_child(_amount(k, n, UIKit.RED if have < n else UIKit.TEXT, px))
	h.add_child(_arrow())
	for i in outs.size():
		if i > 0:
			h.add_child(UIKit.label("+", 12, UIKit.SOFT))
		h.add_child(_amount(String(outs[i][0]), int(outs[i][1]), _col(String(outs[i][0])).lightened(0.2), px))
	for c in h.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(c as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h

func _amount(k: String, n: int, col: Color, px: float) -> HBoxContainer:
	var a := UIKit.iconed(_tex(k), UIKit.num(n), 12, col, px)
	a.add_theme_constant_override("separation", 2)
	a.move_child(a.get_child(a.get_child_count() - 1), 0)   # the number first, then its picture: "10 [alloy]"
	(a.get_child(0) as Label).add_theme_font_override("font", UIKit.title_font())
	return a

# a READY NOW card: what it makes, the recipe in pictures, "Make up to 4", its own Load button
func _ready_card(e: Dictionary) -> Control:
	var key := ""
	var title := ""
	var pk := ""
	var ins: Array = []
	var outs: Array = []
	var sub := ""
	var accent := AMBER
	var need := bool(e.get("need", false))
	match String(e.t):
		"craft":
			var r := Materials.recipe(String(e.id))
			var mk := Materials.makes(r, _el)
			pk = String(mk.keys()[0])
			key = "c:" + String(e.id)
			title = "Essence" if bool(r.get("pick", false)) else Materials.name_of(pk)
			var nd: Dictionary = r.needs
			for k in nd:
				ins.append([String(k), int(nd[k])])
			if int(r.get("coins", 0)) > 0:
				ins.append([COIN, int(r.coins)])
			outs.append([pk, int(mk[pk])])
			sub = "Up to %d" % int(e.max)
			var left := Materials.daily_left(d, r)
			if left > 0:
				sub += " · %d today" % left
		"plan":
			var why: Array = []
			var p := _plan_need(why)
			key = "plan"
			accent = TEAL
			title = "For " + _base_label()
			for k in Parts.ORDER:
				if p.has(k):
					ins.append([String(k), int(p[k]) * Parts.MERGE_COST])
					outs.append([String(Parts.MERGE[k]), int(p[k])])
			pk = String(outs[-1][0]) if not outs.is_empty() else "core"
			sub = String(why[0]) if not why.is_empty() else ""
		"refine":
			var k := String(e.k)
			key = "rf:" + k
			accent = TEAL
			pk = String(Parts.MERGE[k])
			title = String(Parts.kind(pk).name)
			ins.append([k, Parts.MERGE_COST])
			outs.append([pk, 1])
			sub = "Make up to %d" % int(e.max)
	var b := _card_btn(CARD_H if String(e.t) != "craft" else CARD_H_CRAFT)
	b.name = "Ready_" + key.replace(":", "_")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := _pic(50.0)
	pic.texture = _tex(pk)
	h.add_child(pic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 6)
	nh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.title(title, 15, UIKit.TEXT)
	nm.clip_text = true
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nh.add_child(nm)
	if String(e.t) == "craft":   # what the part is FOR, in two words (audit finding 3c: the rows were pictures without a word on their use)
		nm.size_flags_horizontal = Control.SIZE_FILL
		nm.clip_text = false   # (the name keeps its width; the two words beside it give way)
		var fw := UIKit.label(_for_what(String(e.id)), 11, UIKit.SOFT)
		fw.name = "ForWhat"
		fw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fw.clip_text = true
		fw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nh.add_child(fw)
	if need:
		nh.add_child(_need_tag())
	v.add_child(nh)
	var sl := UIKit.label(sub, 11, UIKit.SOFT)
	sl.clip_text = true
	sl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if String(e.t) == "craft":   # a recipe: two lines (its "up to 4" rides beside the picture recipe), so more of them fit a screen
		var rr := HBoxContainer.new()
		rr.add_theme_constant_override("separation", 10)
		rr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rr.add_child(_recipe_row(ins, outs, 18.0))
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		rr.add_child(sl)
		v.add_child(rr)
	else:
		v.add_child(_recipe_row(ins, outs, 18.0))
		v.add_child(sl)
	h.add_child(v)
	var load_b := UIKit.teal_button("Load", 13)
	load_b.name = "Load"
	load_b.focus_mode = Control.FOCUS_NONE
	load_b.custom_minimum_size = Vector2(70, 44)
	load_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	load_b.pressed.connect(func(): _apply_entry(e, true))
	h.add_child(load_b)
	b.add_child(_margin(h, 12, 6, 10, 6))
	b.pressed.connect(func(): _apply_entry(e, true))
	_card_style(b, accent, false)
	_rcards[key] = {"btn": b, "col": accent}
	return b

func _need_tag() -> PanelContainer:
	var need := PanelContainer.new()
	need.mouse_filter = Control.MOUSE_FILTER_IGNORE
	need.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	need.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.GOLD, 0.95), 8, Vector2(5, 0)))
	need.add_child(UIKit.title("NEED", 10, UIKit.GOLD_INK))
	return need

# THE REFINE LADDER: Alloy -> Cells -> Cores, one rung a part, a step between two rungs with its own Refine button
func _ladder() -> Control:
	var p := PanelContainer.new()
	var sb := UIKit.box(Color(UIKit.CARD, 0.92), Color(TEAL, 0.35), 16, 1)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", sb)
	UIKit.surface(p, TEAL)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	for k in Parts.ORDER:
		v.add_child(_rung(String(k)))
		if Parts.MERGE.has(k):
			v.add_child(_step(String(k)))
	# what refining keeps for the base, and "All spare": every spare set in one go (the old shelf's last tile)
	var kh := HBoxContainer.new()
	kh.add_theme_constant_override("separation", 8)
	_keep_lbl = UIKit.label("", 11, UIKit.SOFT)
	_keep_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_keep_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keep_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kh.add_child(_keep_lbl)
	_all_btn = UIKit.teal_button("All spare", 13)
	_all_btn.name = "AllSpare"
	_all_btn.focus_mode = Control.FOCUS_NONE
	_all_btn.custom_minimum_size = Vector2(96, 50)   # (50: a fingertip: REVIEW-fuelcap.md)
	_all_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_all_btn.pressed.connect(func(): _load_plan(true))
	kh.add_child(_all_btn)
	v.add_child(kh)
	return p

# a rung: the part, its name, how many he has; a tap says where it drops
func _rung(k: String) -> Control:
	var b := Button.new()
	b.name = "Rung_" + k
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	b.custom_minimum_size = Vector2(0, 48)
	TouchPad.pad(b)   # (touch area at least 50 tall: REVIEW-fuelcap.md)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := _pic(40.0)
	pic.texture = _tex(k)
	h.add_child(pic)
	var nm := UIKit.label(String(Parts.KINDS[k].name), 14, UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(nm)
	var cnt := UIKit.title("", 16, _col(k).lightened(0.2))
	cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(cnt)
	h.add_child(_info_dot())
	b.add_child(_margin(h, 0, 4, 0, 4))
	b.pressed.connect(func(): _where(k))
	UIKit.press_fx(b)
	_tiles[k] = {"btn": b, "pic": pic, "name": nm, "count": cnt, "badge": null, "need": null, "status": null, "col": _col(k)}
	return b

# a small round "i" (drawn): the card or rung it sits on says where a thing comes from
func _info_dot() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(22, 22)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var m := c.size * 0.5
		c.draw_circle(m, 10.0, Color(0.02, 0.04, 0.09, 0.7))
		c.draw_arc(m, 10.0, 0.0, TAU, 24, Color(1, 1, 1, 0.22), 1.0, true)
		c.draw_string(UIKit.title_font(), Vector2(m.x - 10.0, m.y + 4.5), "i", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, UIKit.SOFT))
	return c

# a step between two rungs: the arrow down, "3 -> 1", what is spare, its own Refine button
func _step(k: String) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.custom_minimum_size = Vector2(0, 44)
	var ar := Control.new()
	ar.custom_minimum_size = Vector2(40, 40)
	ar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ar.draw.connect(func():
		var x := ar.size.x * 0.5
		var col := Color(TEAL, 0.85)
		ar.draw_line(Vector2(x, 2), Vector2(x, ar.size.y - 4), col, 2.5, true)
		ar.draw_line(Vector2(x, ar.size.y - 4), Vector2(x - 6, ar.size.y - 11), col, 2.5, true)
		ar.draw_line(Vector2(x, ar.size.y - 4), Vector2(x + 6, ar.size.y - 11), col, 2.5, true))
	h.add_child(ar)
	var rate := UIKit.title("%d → 1" % Parts.MERGE_COST, 14, TEAL)
	rate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(rate)
	var sp := UIKit.label("", 11, UIKit.SOFT)
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIKit.fit(sp, 9)
	h.add_child(sp)
	var rb := UIKit.teal_button("Refine", 13)
	rb.name = "Refine_" + k
	rb.focus_mode = Control.FOCUS_NONE
	rb.custom_minimum_size = Vector2(84, 50)   # (50: a fingertip, 48 dp; the rungs above and below keep their own edges: REVIEW-fuelcap.md)
	rb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb.pressed.connect(func(): _load_refine(k, true))
	h.add_child(rb)
	_steps[k] = {"btn": rb, "spare": sp}
	return h

# a CRAFT card (two across): the product, its name, what is missing in red or how many it makes, how many he has
func _recipe_card(id: String) -> Control:
	var b := _card_btn(RCARD_H)
	b.name = "Recipe_" + id
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := _pic(40.0)
	h.add_child(pic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.label("", 13, UIKit.TEXT)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.fit(nm, 10)
	v.add_child(nm)
	var stl := UIKit.label("", 11, UIKit.SOFT)
	stl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.fit(stl, 9)
	v.add_child(stl)
	h.add_child(v)
	var info := Button.new()   # "i": what it is for and where it drops (a finger-sized button round the small dot)
	info.name = "Info"
	info.flat = true
	info.focus_mode = Control.FOCUS_NONE
	info.custom_minimum_size = Vector2(44, 44)
	TouchPad.pad(info)   # (touch area 50 x 50 inside the card: REVIEW-fuelcap.md)
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "focus"]:
		info.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var dot := _info_dot()
	dot.position = Vector2(11, 11)
	dot.size = Vector2(22, 22)
	info.add_child(dot)
	info.pressed.connect(func(): _where(id))
	h.add_child(info)
	b.add_child(_margin(h, 10, 4, 0, 4))
	# how many he has: a pill in the top corner; NEED: this recipe makes what the needs are short of
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.position = Vector2(30, 3)
	var cnt := UIKit.title("", 11, Color(0.04, 0.07, 0.13), HORIZONTAL_ALIGNMENT_CENTER)
	badge.add_child(cnt)
	b.add_child(badge)
	var need := _need_tag()
	need.position = Vector2(8, RCARD_H - 18.0)
	need.visible = false
	b.add_child(need)
	b.button_down.connect(func(): _hold_start(b, func(): return _tile_step(id)))
	b.pressed.connect(func():
		if _held:   # the hold already added: the release is not one more
			_held = false
			return
		_tile_step(id, true))
	_tiles[id] = {"btn": b, "pic": pic, "name": nm, "count": cnt, "badge": badge, "need": need, "status": stl, "col": AMBER}
	_card_style(b, AMBER, false)
	return b

# the "i" of a card: a part says where it drops (Sources); a recipe what it is for, in its own sheet
func _where(key: String) -> void:
	if _busy:
		return
	Sfx.play("tap", 0.9)
	var r := Materials.recipe(key)
	if r.is_empty():
		Sources.show(_ui(), key)
		return
	_recipe_info(r)

func _recipe_info(r: Dictionary) -> void:
	var at := _ui()
	if at == null or not at.is_inside_tree():
		return
	var mk := Materials.makes(r, _el)
	var pk := String(mk.keys()[0])
	var fr := UIKit.sheet_frame(at)
	var layer: Control = fr.layer
	layer.name = "RecipeSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 12)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var pic := _pic(76.0)   # (pgcard) the thing made is the star of its recipe: bigger, its ingredients under it
	pic.texture = _tex(pk)
	head.add_child(pic)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hv.add_theme_constant_override("separation", 0)
	var nm := UIKit.title(Materials.name_of(pk) + (" x%d" % int(mk[pk]) if int(mk[pk]) > 1 else ""), 22, UIKit.TEXT)
	nm.clip_text = true
	hv.add_child(nm)
	hv.add_child(UIKit.label("You have %s" % UIKit.num(int(_disp.get(pk, 0))), 13, UIKit.CYAN))
	head.add_child(hv)
	v.add_child(head)
	var ds := UIKit.label(String(r.get("desc", "")), 14, UIKit.TEXT)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	# (pgcard) THE INGREDIENTS, each a chip with owned / needed (the shared card's chips, tab_kit.gd): green when there
	# is enough, warning red when not; a tap on one says where to find it. (It was "3 + 1 + 800 -> 1" with no owned.)
	var ings := TabKit.need_chips(d, Dictionary(r.needs), int(r.get("coins", 0)), DevTools.on)
	ings.name = "Ingredients"
	v.add_child(TabKit.gives_row("", ings))
	var foot: VBoxContainer = fr.foot
	var wb := UIKit.ghost_button("Where to find it", 13)
	wb.focus_mode = Control.FOCUS_NONE
	wb.custom_minimum_size = Vector2(0, 44)
	wb.pressed.connect(func():
		UIKit.close_sheet(layer)
		Sources.show(at, pk))
	foot.add_child(wb)
	var x := UIKit.ghost_button("Close", 13)
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(0, 44)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	foot.add_child(x)

# a tap (or one beat of a hold) on a CRAFT card; false = it can do no more
func _tile_step(key: String, tap: bool = false) -> bool:
	return _pick(key, tap)

# what a card's count says: what he has, less what is still ticking in
func _tile_n(key: String, kind: String) -> int:
	return maxi(int(_disp.get(kind, 0)) - int(ceil(float(_pend.get(key, 0.0)))), 0)

func _paint_tiles() -> void:
	var sel := _sel_key()
	for k in Parts.ORDER:
		if _tiles.has(k):
			(_tiles[k].count as Label).text = "x%s" % UIKit.num(_tile_n(String(k), String(k)))
	for k in _steps:
		var st: Dictionary = _steps[k]
		var sets := _spare_sets(String(k))
		var lbl: Label = st.spare
		lbl.text = ("%s spare" % UIKit.num(sets * Parts.MERGE_COST)) if sets > 0 else "None spare"
		var rb: Button = st.btn
		rb.disabled = _busy or int(_disp.get(k, 0)) < Parts.MERGE_COST
		rb.modulate = Color(1.25, 1.25, 1.25) if sel == "rf:" + String(k) else Color.WHITE
	if _keep_lbl != null and is_instance_valid(_keep_lbl):
		_keep_lbl.text = _keep_text()
		_all_btn.visible = _plan_need().is_empty() and _plan_sets(_plan()) > 0   # (a shortage: the plan's own card stands over the ladder)
		_all_btn.disabled = _busy
		_all_btn.modulate = Color(1.25, 1.25, 1.25) if sel == "plan" else Color.WHITE
		(_keep_lbl.get_parent() as Control).visible = _keep_lbl.text != "" or _all_btn.visible
	for r in Materials.RECIPES:
		var id := String(r.id)
		if not _tiles.has(id):
			continue
		var mk := Materials.makes(r, _el)
		var pk := String(mk.keys()[0])
		var tl: Dictionary = _tiles[id]
		tl["col"] = _col(pk)
		(tl.pic as TextureRect).texture = _tex(pk)
		(tl.name as Label).text = "Essence" if pk.begins_with("ess_") else Materials.name_of(pk)   # (which essence: the line under the machine)
		var own := _tile_n(id, pk)
		(tl.count as Label).text = "x%s" % UIKit.num(own)
		(tl.badge as PanelContainer).add_theme_stylebox_override("panel", UIKit.pill(Color(0.42, 0.47, 0.58, 0.9) if own <= 0 else Color(_col(pk), 0.92), 8, Vector2(6, 0)))
		var m := _cmax(r)
		var miss := "" if m > 0 else _missing(r)
		var stl: Label = tl.status
		stl.text = ("Up to %d" % m) if m > 0 else (miss if miss != "" else "Not yet")
		stl.add_theme_color_override("font_color", TEAL if m > 0 else UIKit.RED)
		(tl.pic as TextureRect).modulate = Color.WHITE if m > 0 else Color(0.55, 0.58, 0.7, 0.8)
		(tl.name as Label).add_theme_color_override("font_color", UIKit.TEXT if m > 0 else UIKit.SOFT)
		(tl.need as Control).visible = _recipe_needed(r)
		_card_style(tl.btn, AMBER, sel == "c:" + id)
	for key in _rcards:
		var rc: Dictionary = _rcards[key]
		_card_style(rc.btn, rc.col, String(key) == sel)

# WHAT THE EMPTY FORGE'S GOLD BUTTON REFINES: {part: sets}. First what the NEXT building level is short of: Cores
# from the Cells that level does not need, then Cells from the Alloy it does not need ("MAKE 2 CORES"); else
# every spare set beyond the reserve; else nothing. `why` gets the words for the plan's card.
func _plan_need(why: Array = []) -> Dictionary:
	var nd := _base_need(1)   # (the base: build step 3)
	var h_alloy := int(_disp.get("alloy", 0))
	var h_cell := int(_disp.get("cell", 0))
	var h_core := int(_disp.get("core", 0))
	var out := {}
	var core_short := maxi(0, int(nd.get("core", 0)) - h_core)
	var cell_free := h_cell - int(nd.get("cell", 0))
	if core_short > 0 and cell_free >= Parts.MERGE_COST:
		out["cell"] = mini(core_short, cell_free / Parts.MERGE_COST)
	var cell_short := int(nd.get("cell", 0)) + core_short * Parts.MERGE_COST - h_cell   # (all the Cells the level and its missing Cores take: Alloy now, Cores on the next tap)
	var alloy_free := h_alloy - int(nd.get("alloy", 0))
	if cell_short > 0 and alloy_free >= Parts.MERGE_COST:
		out["alloy"] = mini(cell_short, alloy_free / Parts.MERGE_COST)   # (one set of Alloy makes one Cell)
	if not out.is_empty():
		var bits: Array = []
		if out.has("cell"):
			bits.append(_n_name("core", int(out.cell)))
		if out.has("alloy"):
			bits.append(_n_name("cell", int(out.alloy)))
		if core_short > int(out.get("cell", 0)):   # the Cores themselves come on the next tap, from these Cells
			why.append("Cells first: %s is short of %s." % [_base_label(), _n_name("core", core_short)])
		else:
			why.append("Makes the %s %s is short of." % [" and ".join(bits), _base_label()])
	return out

func _plan(why: Array = []) -> Dictionary:
	var out := _plan_need(why)
	if not out.is_empty():
		return out
	for k in Parts.MERGE:
		if _spare_sets(String(k)) > 0:
			out[k] = _spare_sets(String(k))
	if not out.is_empty():
		why.append(_keep_text() if _keep_text() != "" else "Every set here is spare.")
	return out

func _plan_sets(p: Dictionary) -> int:
	var n := 0
	for k in p:
		n += int(p[k])
	return n

# put the plan in the forge (then the button refines it)
func _fill_plan(p: Dictionary) -> void:
	for k in Parts.ORDER:
		if not p.has(k):
			continue
		if not _in.has(k):
			if _order.size() >= ForgeBox.IN_SOCKS.size():
				continue
			_order.append(k)
		_in[k] = int(p[k]) * Parts.MERGE_COST
		_box.punch(_order.find(k))

# ------------------------------------------------------------------ painting the page

func _paint() -> void:
	_paint_tiles()
	if not _busy:
		_paint_box()
	_paint_button()
	_coin_lbl.text = UIKit.num(_coins_shown)
	_goal.text = String(GOALS[_tab])
	_goal.visible = Hints.tour_due(d, _tour_id())   # the goal line: only until its first-time guide has played
	_el_btn.visible = _tab == 1 and _recipe != "" and bool(Materials.recipe(_recipe).get("pick", false))
	_goal_row.visible = _goal.visible or _el_btn.visible
	if not _busy:
		_paint_need()

# what the machine holds and promises, from the page's state: what goes in the left sockets, the coins bottom
# right, what comes out ghosted in the chamber and waiting in the output tray
func _paint_box() -> void:
	var slots: Array = []
	var ghosts: Array = []
	var units := 0
	if _tab == 0:
		var src_in := _in
		var ord := _order
		var preview := _order.is_empty()
		if preview:   # nothing loaded by hand: the plan, as the gold button would refine it
			src_in = {}
			ord = []
			var p := _plan()
			for k in Parts.ORDER:
				if p.has(k):
					src_in[k] = int(p[k]) * Parts.MERGE_COST
					ord.append(k)
		for i in ord.size():
			var k := String(ord[i])
			var n := int(src_in.get(k, 0))
			slots.append({"k": k, "tex": _tex(k), "n": n, "need": -1, "col": _col(k), "minus": not preview, "sock": ForgeBox.IN_SOCKS[mini(i, ForgeBox.IN_SOCKS.size() - 1)]})
			var sets := n / Parts.MERGE_COST
			if sets > 0:
				var to := String(Parts.MERGE[k])
				ghosts.append({"k": to, "tex": _tex(to), "n": sets, "col": _col(to)})
			units += sets
	elif _recipe != "":
		var r := Materials.recipe(_recipe)
		var i := 0
		for k in r.needs:
			slots.append({"k": k, "tex": _tex(String(k)), "n": int(_disp.get(k, 0)), "need": int(r.needs[k]) * _qty, "col": _col(String(k)), "minus": false, "sock": ForgeBox.IN_SOCKS[mini(i, ForgeBox.IN_SOCKS.size() - 1)]})
			i += 1
		var cost := int(r.get("coins", 0)) * _qty
		if cost > 0:
			slots.append({"k": COIN, "tex": _tex(COIN), "n": _coins_shown, "need": cost, "col": UIKit.GOLD, "minus": false, "sock": ForgeBox.COIN_SOCK})
		var mk := Materials.makes(r, _el)
		var pk := String(mk.keys()[0])
		ghosts.append({"k": pk, "tex": _tex(pk), "n": int(mk[pk]) * _qty, "col": _col(pk)})
		units = _qty if _why_not_craft() == "" else 0
	_box.slots = slots.slice(0, ForgeBox.SLOTS)
	_box.ghosts = ghosts
	_box.out = ghosts[0] if not ghosts.is_empty() else {}
	_box.tint = (ghosts[0].col if not ghosts.is_empty() else UIKit.CYAN).lerp(TEAL if _tab == 0 else AMBER, 0.35)
	_box.charge = 0.0 if units <= 0 else clampf(0.45 + 0.07 * units, 0.0, 1.0)
	_box.set_foot(_foot_merge() if _tab == 0 else _foot_craft())

func _paint_button() -> void:
	var title := ""
	var cost := 0
	var can := false
	if _tab == 0:   # the button says what it will make: "MAKE 3 CELLS"
		if _sets_in() > 0:
			var inn := {}
			for k in _order:
				if int(_in.get(k, 0)) >= Parts.MERGE_COST:
					inn[k] = int(_in.get(k, 0)) / Parts.MERGE_COST
			title = _go_words(inn)
			can = true
		elif _order.is_empty() and _plan_sets(_plan()) > 0:   # nothing loaded: what the next level is short of, else every spare set, in one tap
			title = _go_words(_plan())
			can = true
		elif _order.is_empty():
			title = "NOTHING SPARE" if _can_merge_any() else "NEED %d OF A KIND" % Parts.MERGE_COST
		elif _order.size() == 1:
			title = "ADD %d MORE" % (Parts.MERGE_COST - int(_in.get(_order[0], 0)))
		else:
			title = "NEED %d OF A KIND" % Parts.MERGE_COST
	elif _recipe == "":
		title = "PICK A RECIPE"
	else:
		var why := _why_not_craft()
		if why == "":
			title = "CRAFT x%d" % _qty
			cost = int(Materials.recipe(_recipe).get("coins", 0)) * _qty
			can = true
		else:
			# (pgcard) it says EXACTLY what is missing ("FOCUS LENS: 3 MORE", the words of the chip under the machine; no plural to get wrong), not "NOT ENOUGH PARTS"
			var miss := _missing_list(Materials.recipe(_recipe), _qty)
			if miss.is_empty():
				title = why.to_upper()
			elif String(miss[0][0]) == COIN:
				title = "COINS: %s MORE" % UIKit.num(int(miss[0][1]))
			else:
				title = "%s: %s MORE" % [Sources.name_of(String(miss[0][0])).to_upper(), UIKit.num(int(miss[0][1]))]
	if _busy:   # the moment is playing: a tap anywhere jumps to its end
		title = "TAP TO SKIP"
		can = false
	_go_title.text = title
	_go_cost.visible = can and cost > 0
	(_go_cost.get_child(_go_cost.get_child_count() - 1) as Label).text = UIKit.num(cost)
	_go_btn.disabled = not can or _busy
	if _tab == 1:
		_minus.disabled = _busy or _recipe == "" or _qty <= 1
		_plus.disabled = _busy or _recipe == "" or _qty >= _cmax(Materials.recipe(_recipe))
	else:   # one part loaded: a set less or more
		var one := _order.size() == 1
		var sets := (int(_in.get(_order[0], 0)) / Parts.MERGE_COST) if one else 0
		_minus.disabled = _busy or not one or sets <= 1
		_plus.disabled = _busy or not one or sets >= int(_disp.get(_order[0] if one else "", 0)) / Parts.MERGE_COST
	_minus.queue_redraw()
	_plus.queue_redraw()

# the refine button's words for {part going in: sets}: what COMES OUT, named ("MAKE 3 CELLS", "MAKE 65 CELLS + 9 CORES")
func _go_words(sets: Dictionary) -> String:
	var bits: Array = []
	for k in Parts.ORDER:
		if int(sets.get(k, 0)) > 0 and Parts.MERGE.has(k):
			bits.append(_n_name(String(Parts.MERGE[k]), int(sets[k])).to_upper())
	if bits.is_empty():
		return "MERGE"
	return "MAKE " + " + ".join(bits)

# ---- the one line under the machine: what comes out

func _foot_text(line: String, col: Color = UIKit.SOFT) -> Control:
	var l := UIKit.label(line, 12, col, HORIZONTAL_ALIGNMENT_CENTER)
	l.custom_minimum_size = Vector2(_box.foot_width(), 0)
	UIKit.fit(l, 10)
	return l

func _arrow() -> Control:
	var a := Control.new()
	a.custom_minimum_size = Vector2(16, 12)
	a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.draw.connect(func():
		var y := a.size.y * 0.5
		a.draw_line(Vector2(0, y), Vector2(15, y), UIKit.SOFT, 1.6, true)
		a.draw_line(Vector2(15, y), Vector2(10, y - 4), UIKit.SOFT, 1.6, true)
		a.draw_line(Vector2(15, y), Vector2(10, y + 4), UIKit.SOFT, 1.6, true))
	return a

# REFINE: "9 Alloy -> 3 Cells", one chip per kind in the forge (or in the plan)
func _foot_merge() -> Control:
	if _order.is_empty():
		var p := _plan()
		if _plan_sets(p) > 0:
			var n_in := {}
			var ord: Array = []
			for k in Parts.ORDER:
				if p.has(k):
					n_in[k] = int(p[k]) * Parts.MERGE_COST
					ord.append(k)
			return _merge_chips(n_in, ord)
		var short := _short_text()
		if short != "":   # a shortage refining cannot fill yet: what is missing and where it drops
			return _foot_text(short)
		if _can_merge_any():
			return _foot_text("Nothing spare. Refine a part below to use it anyway.")
		return _foot_text("Collect 3 of the same part. Fights drop them.")
	return _merge_chips(_in, _order)

# "9 Alloy -> 3 Cells" chips: one per kind of `n_in` ({part: how many go in}), in the order `ord`
func _merge_chips(n_in: Dictionary, ord: Array) -> Control:
	var flow := HBoxContainer.new()
	flow.alignment = BoxContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("separation", 8)
	for k in ord:
		var n := int(n_in.get(k, 0))
		var sets := n / Parts.MERGE_COST
		var over := n - sets * Parts.MERGE_COST
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.9), 12, Vector2(10, 3)))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		if sets > 0:
			h.add_child(UIKit.label(_n_name(String(k), sets * Parts.MERGE_COST), 12, UIKit.TEXT))
			h.add_child(_arrow())
			h.add_child(UIKit.label(_n_name(String(Parts.MERGE[k]), sets), 12, _col(String(Parts.MERGE[k]))))
			if over > 0:
				h.add_child(UIKit.label("· %d left over" % over, 12, UIKit.SOFT))
		else:
			h.add_child(UIKit.label(_n_name(String(k), n), 12, UIKit.TEXT))
			h.add_child(UIKit.label("· add %d more" % (Parts.MERGE_COST - n), 12, UIKit.SOFT))
		p.add_child(h)
		flow.add_child(p)
	return flow

# CRAFT: "x3 Focus Lens · 10 left today"; for the essence, the six elements to pick from beside it
func _foot_craft() -> Control:
	if _recipe == "":
		return _foot_text("Pick a recipe below.")
	var r := Materials.recipe(_recipe)
	var mk := Materials.makes(r, _el)
	var pk := String(mk.keys()[0])
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	h.add_child(UIKit.title("x%d" % (int(mk[pk]) * _qty), 15, UIKit.TEXT))
	var nm := UIKit.title(Materials.name_of(pk), 15, _col(pk))
	h.add_child(nm)
	var left := Materials.daily_left(d, r)
	if left >= 0:   # a tier-1 recipe from Alloy (build step 3): how many more today
		var dl := UIKit.label("· %d left today" % left if left > 0 else "· Back tomorrow", 11, UIKit.SOFT if left > 0 else UIKit.RED)
		dl.name = "DailyLeft"
		h.add_child(dl)
	if not bool(r.get("pick", false)):   # (pgcard) what is missing, each a chip: "3 more" with its picture; a tap: where to find it
		for m in _missing_list(r, _qty):   # (the Essence line is full of its element buttons: its gold button says it)
			h.add_child(_missing_chip(String(m[0]), int(m[1])))
	if bool(r.get("pick", false)):
		nm.text = Materials.name_of(pk).get_slice(" ", 0)   # "Laser": the pictures beside it say the rest
		for el in Heroes.ELEMENTS:
			# a finger-sized button (44: the device pass) round the small pill the line has room for
			var eb := Button.new()
			eb.focus_mode = Control.FOCUS_NONE
			eb.custom_minimum_size = Vector2(44, 44)
			TouchPad.pad(eb)   # (touch area 50 x 50: REVIEW-fuelcap.md)
			eb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				eb.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			var on: bool = String(el) == _el
			var pp := Panel.new()
			pp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pp.position = Vector2(5, 7)
			pp.size = Vector2(34, 30)
			pp.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI if on else Color(UIKit.CARD, 0.6), 14, Vector2(4, 3)))
			eb.add_child(pp)
			var ic := TextureRect.new()
			ic.texture = UIKit.element_icon(String(el))
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic.position = Vector2(4, 3)
			ic.size = Vector2(26, 24)
			pp.add_child(ic)
			eb.modulate = Color(1, 1, 1, 1.0 if on else 0.5)
			var elid := String(el)
			eb.pressed.connect(func(): _set_el(elid))
			UIKit.press_fx(eb)
			h.add_child(eb)
	return h

# ------------------------------------------------------------------ what a tap does

# REFINE: one more `k` into the forge. False when there is none left (or it cannot be refined).
func _add(k: String, tap: bool = true) -> bool:
	if _busy or _tab != 0:
		return false
	if not Parts.MERGE.has(k):
		if tap:
			Sfx.play("locked")
			_toast("%s is the top part. Recipes use it." % String(Parts.kind(k).name))
		return false
	if int(_disp.get(k, 0)) - int(_in.get(k, 0)) <= 0:
		if tap:
			Sfx.play("locked")
		return false
	if not _in.has(k):
		if _order.size() >= ForgeBox.IN_SOCKS.size():
			if tap:
				_toast("The forge is full. Refine or clear it first.")
			return false
		_order.append(k)
	_in[k] = int(_in.get(k, 0)) + 1
	Sfx.play_rising("gem", 0.035, 600, 16)
	_box.punch(_order.find(k))
	_hop(k, true)
	_paint()
	return true

# REFINE: every SPARE set in one tap (the Workshop's old "All"; since 2026-12-02 it keeps the reserve: _reserve)
func _add_all() -> bool:
	if _busy or _tab != 0:
		return false
	var any := false
	for k in Parts.ORDER:
		if not Parts.MERGE.has(k):
			continue
		var sets := _spare_sets(String(k))
		if sets <= 0 or int(_in.get(k, 0)) >= sets * Parts.MERGE_COST:
			continue
		if not _in.has(k):
			if _order.size() >= ForgeBox.IN_SOCKS.size():
				continue
			_order.append(k)
		_in[k] = sets * Parts.MERGE_COST
		_box.punch(_order.find(k))
		_hop(String(k), true)
		any = true
	if not any:
		Sfx.play("locked")
		_toast("Nothing spare. " + (_short_text() if _short_text() != "" else _keep_text()))
		return false
	Sfx.play("upgrade")
	_paint()
	return true

# sets the refine defaults would still put in: the spare sets of each part less what is in the forge already
func _spare_left() -> int:
	var n := 0
	for k in Parts.MERGE:
		n += maxi(0, _spare_sets(String(k)) - int(_in.get(k, 0)) / Parts.MERGE_COST)
	return n

# "Keeps 99 Alloy and 18 Cells for the Shield Generator's next levels."
func _keep_text() -> String:
	var r := _reserve()
	var bits: Array = []
	var all_kept := true
	var kinds: Array = []
	for k in ["alloy", "cell"]:
		var have := int(_disp.get(k, 0))
		var kept := mini(int(r.get(k, 0)), have)   # never "keeps" more than he holds
		if kept <= 0:
			continue
		bits.append(_n_name(k, kept))
		kinds.append("Alloy" if k == "alloy" else "Cells")
		if kept < have:
			all_kept = false
	if bits.is_empty():
		return ""
	if all_kept:
		return "Keeps all your %s for %s next levels." % [" and ".join(kinds), _bname()]
	return "Keeps %s for %s next levels." % [" and ".join(bits), _bname()]

# what the NEXT building level still lacks that refining cannot make yet, and where to get it ("" = nothing):
# "Lv.11 is short of 2 Cores: 4 more Cells make them. Cells: tough bugs and boss stages."
func _short_text() -> String:
	var nd := _base_need(1)
	var h_alloy := int(_disp.get("alloy", 0))
	var h_cell := int(_disp.get("cell", 0))
	var h_core := int(_disp.get("core", 0))
	var lv := _base_label()
	var core_short := maxi(0, int(nd.get("core", 0)) - h_core)
	var cell_short := maxi(0, int(nd.get("cell", 0)) + core_short * Parts.MERGE_COST - h_cell)
	var alloy_short := maxi(0, int(nd.get("alloy", 0)) + cell_short * Parts.MERGE_COST - h_alloy)
	if core_short > 0:
		if cell_short > 0:
			return "%s is short of %s: %d more Cells make them (tough enemies, boss stages)." % [lv, _n_name("core", core_short), cell_short]
		return "%s is short of %s. Cores: bosses." % [lv, _n_name("core", core_short)]
	if cell_short > 0:
		return "%s is short of %d Cells. Cells: tough enemies and boss stages, or 3 Alloy each." % [lv, cell_short]
	if alloy_short > 0:
		return "%s is short of %d Alloy. Alloy: every fight." % [lv, alloy_short]
	return ""

# REFINE: one `k` back out of the forge
func _take(k: String) -> bool:
	if _busy or _tab != 0 or not _in.has(k):
		return false
	_hop(k, false)
	_in[k] = int(_in[k]) - 1
	if int(_in[k]) <= 0:
		_in.erase(k)
		_order.erase(k)
	Sfx.play("tap", 0.8)
	_paint()
	return _in.has(k)

func _on_slot_down(i: int) -> void:
	if _busy or _tab != 0 or i >= _order.size():
		return
	var k := String(_order[i])
	_take(k)
	_hold_start(_box.slot_btn(i), func(): return _take(k))

func _clear_forge() -> void:
	if _busy:
		return
	if _tab == 0:
		_in = {}
		_order = []
	else:
		_recipe = ""
		_qty = 1
	_hold_btn = null
	_paint()

# CRAFT: pick a recipe; the one already in the machine = one more of it
func _pick(id: String, tap: bool = true) -> bool:
	if _busy or Materials.recipe(id).is_empty():
		return false
	if _tab != 1 or _recipe != id:
		_mode(1)
		_recipe = id
		_qty = 1
		Sfx.play_rising("gem", 0.035, 600, 16)
		_box.pulse()
		_paint()
		return true
	return _qty_step(1, tap)

# minus / plus: how many of the recipe, or how many sets of the one part loaded
func _qty_step(dir: int, tap: bool = false) -> bool:
	if _busy:
		return false
	if _tab == 0:
		if _order.size() != 1:
			return false
		var k := String(_order[0])
		var sets := int(_in.get(k, 0)) / Parts.MERGE_COST
		var s2 := clampi(sets + dir, 1, maxi(int(_disp.get(k, 0)) / Parts.MERGE_COST, 1))
		if s2 == sets:
			if tap:
				Sfx.play("locked")
			return false
		_in[k] = s2 * Parts.MERGE_COST
		Sfx.play_rising("gem", 0.035, 600, 16)
		_box.punch(0)
		_paint()
		return true
	if _recipe == "":
		return false
	var top := maxi(_cmax(Materials.recipe(_recipe)), 1)
	var q := clampi(_qty + dir, 1, top)
	if q == _qty:
		if tap:
			Sfx.play("locked")
		return false
	_qty = q
	Sfx.play_rising("gem", 0.035, 600, 16)
	_box.punch(0)
	_paint()
	return true

func _set_el(el: String) -> void:
	if _busy or not Heroes.ELEMENTS.has(el):
		return
	_el = el
	_qty = clampi(_qty, 1, maxi(_cmax(Materials.recipe(_recipe)), 1))
	_box.pulse()
	_paint()

# a picture hops between its rung and its socket (a flourish: the counts have already changed)
func _hop(k: String, up: bool) -> void:
	var i := _order.find(k)
	if i < 0 or not _tiles.has(k) or _fly_layer.get_child_count() > 8:
		return
	var a := _tile_pos(k)
	var b := _at(_box, _box.sock_pos(ForgeBox.IN_SOCKS[mini(i, ForgeBox.IN_SOCKS.size() - 1)]))
	if up:
		_fly(_tex(k), a, b, 46.0, 34.0, 0.16)
	else:
		_fly(_tex(k), b, a, 34.0, 46.0, 0.16)

# the card of `key` ("c:<recipe>", "rf:<part>", "plan", a recipe id or a part kind): a READY NOW card first
func _card_of(key: String) -> Control:
	if _rcards.has(key):
		return _rcards[key].btn
	var k2 := key.trim_prefix("c:").trim_prefix("rf:")
	if _tiles.has(k2):
		return _tiles[k2].btn
	return null

func _tile_pos(key: String) -> Vector2:
	var b := _card_of(key)
	if b == null or not is_instance_valid(b) or not b.is_visible_in_tree():
		return _at(_scroll, Vector2(_scroll.size.x * 0.5, 16.0))
	var p := _at(b, Vector2(minf(b.size.x * 0.5, 60.0), b.size.y * 0.5))
	var top := _at(_scroll, Vector2.ZERO).y
	p.y = clampf(p.y, top + 16.0, top + maxf(_scroll.size.y - 16.0, 16.0))   # a card scrolled out of sight: its edge of the list
	return p

func _fly(tex: Texture2D, from: Vector2, to: Vector2, px0: float, px1: float, secs: float, done: Callable = Callable()) -> void:
	if tex == null or not is_inside_tree():
		if done.is_valid():
			done.call()
		return
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.size = Vector2(px0, px0)
	tr.pivot_offset = tr.size * 0.5
	tr.position = from - tr.size * 0.5
	_fly_layer.add_child(tr)
	var tw := tr.create_tween()
	tw.tween_property(tr, "position", to - tr.size * 0.5, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(tr, "scale", Vector2.ONE * (px1 / px0), secs)
	tw.tween_callback(func():
		if done.is_valid():
			done.call()
		tr.queue_free())

func _pop_tile(key: String) -> void:
	var b := _card_of(key)
	if b == null or not is_instance_valid(b):
		return
	b.pivot_offset = b.size * 0.5
	b.scale = Vector2(1.06, 1.06)
	Motion.to(b, "scale", Vector2.ONE, Motion.POP)

# ------------------------------------------------------------------ the button: the save first, then the moment

func _go() -> void:
	if _busy:
		return
	_hold_btn = null
	_go_from = _sel_key()
	if _tab == 0:
		if _order.is_empty() and _plan_sets(_plan()) > 0:   # nothing loaded: the plan (_plan), then refine
			_fill_plan(_plan())
		_go_merge()
	else:
		_go_craft()

func _go_merge() -> void:
	_paint_box()   # (the sockets as the save is about to change: what goes in, in its order)
	d = Progress.read()
	var before := Parts.read(d)
	var short0 := _short_rows(_holds())
	var feeds: Array = []
	var lefts: Array = []
	var results: Array = []
	var plan: Array = []
	var total := 0
	for i in _order.size():
		var k := String(_order[i])
		var n := mini(int(_in.get(k, 0)), int(before.get(k, 0)))
		var made := Parts.merge(d, k, n / Parts.MERGE_COST)   # only what was put in, by that part's own rule
		var used := made * Parts.MERGE_COST
		total += made
		plan.append({"k": k, "used": used, "left": n - used})
		feeds.append({"slot": i, "n": used, "drop": used})
		if n - used > 0:
			lefts.append(i)
		if made > 0:
			var to := String(Parts.MERGE[k])
			results.append({"k": to, "n": made, "tile": to, "fly": to})
	if total <= 0:
		Sfx.play("locked")
		_read()
		_paint()
		return
	Progress.write(d)                  # the save is done before anything moves on screen
	Progress.bump("merges", total)     # one per merge, as the Workshop counted them
	saved.emit()                       # (embedded: the Heroes page reads its wallet and his shards again)
	d = Progress.read()
	_have = _holds()
	_done_rows = _completed(short0)
	# the cards run behind the save: a count moves when its picture lands on it
	for p in plan:
		_disp[p.k] = int(before.get(p.k, 0)) - int(p.used)
		_in[p.k] = int(p.left)
	_start_moment(feeds, results, lefts)

func _go_craft() -> void:
	if _recipe == "":
		return
	d = Progress.read()
	var r := Materials.recipe(_recipe)
	var before := _holds()   # (with the shards of the hero on duty: a shards count runs up from what he had, not from 0)
	var short0 := _short_rows(before)
	var coins0 := int(d.get("coins", 0))
	var why := Materials.craft_many(d, r, _el, _qty)   # all of them or none
	if why != "":
		Sfx.play("locked")
		_toast(why)
		_read()
		_paint()
		return
	Progress.write(d)                  # the save is done before anything moves on screen
	Progress.bump("merges", _qty)      # one per craft, as the Workshop counted them
	saved.emit()
	d = Progress.read()
	_have = _holds()
	_done_rows = _completed(short0)
	var coins1 := int(d.get("coins", 0))
	var mk := Materials.makes(r, _el)
	var pk := String(mk.keys()[0])
	# the forge sockets as they stand (what it takes, the coins last), and how far each one falls
	var feeds: Array = []
	for i in _box.slots.size():
		var k := String(_box.slots[i].k)
		var fell: int = coins0 - coins1 if k == COIN else int(before.get(k, 0)) - int(_have.get(k, 0))
		feeds.append({"slot": i, "n": int(_box.slots[i].need), "drop": fell})
	_disp = _have.duplicate()
	_disp[pk] = int(before.get(pk, 0))   # what was made waits for its landing
	var paint_coins := func(v: int):
		_coins_shown = v
		_coin_lbl.text = UIKit.num(v)
	UIKit.count_up(self, coins0, coins1, paint_coins, 0.5)
	_start_moment(feeds, [{"k": pk, "n": int(mk[pk]) * _qty, "tile": _recipe, "fly": "c:" + _recipe}], [])

# the needs that were short before (`short0`) and are not now: what this craft completed
func _completed(short0: Array) -> Array:
	var now: Array = []
	for s in _short_rows(_have):
		now.append(String(s[0]))
	var out: Array = []
	for s in short0:
		if not now.has(String(s[0])):
			out.append(s)
	return out

const LEAD := 0.3   # the pictures leave their card for the sockets before the machine starts

func _start_moment(feeds: Array, results: Array, lefts: Array) -> void:
	_busy = true
	_made = results
	for s in _box.slots:
		s["minus"] = false
	_paint_tiles()
	_paint_button()
	if is_instance_valid(_chip):
		_chip.queue_free()
	# a tap anywhere skips to the end
	_catch = Control.new()
	_catch.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catch.mouse_filter = Control.MOUSE_FILTER_STOP
	_catch.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			_box.skip())
	add_child(_catch)
	# what goes in leaves its card for its socket
	var from := _tile_pos(_go_from)
	for i in _box.slots.size():
		var s: Dictionary = _box.slots[i]
		_fly(s.tex, from + Vector2(-14.0 + 14.0 * i, 0.0), _at(_box, _box.slot_pos(i)), 40.0, 30.0, LEAD - 0.04)
	var show: Array = []
	for r in results:
		show.append({"tex": _tex(String(r.k)), "name": _name(String(r.k)), "n": int(r.n), "col": _col(String(r.k))})
	_box.play(feeds, show, lefts, LEAD)

# a thing that was made leaves the chamber: out along the pipe to the output tray, then on to its card, whose count
# runs up as it lands
func _on_result_out(i: int) -> void:
	if i >= _made.size():
		return
	var r: Dictionary = _made[i]
	var key := String(r.tile)
	var fkey := String(r.get("fly", key))
	var kind := String(r.k)
	var n := int(r.n)
	var tex := _tex(kind)
	var tick := func(v: float):
		_pend[key] = v
		_paint_tiles()
	var land := func():
		_disp[kind] = int(_disp.get(kind, 0)) + n
		_pend[key] = float(n)
		Sfx.play("claim")
		_pop_tile(fkey)
		create_tween().tween_method(tick, float(n), 0.0, 0.35)
	var tray := _at(_box, _box.out_pos())
	_fly(tex, _at(_box, _box.result_pos()), tray, 96.0, 40.0, 0.16, func():
		_fly(tex, tray, _tile_pos(fkey), 40.0, 44.0, 0.3, land))

# what did not fill a set goes back to its rung
func _on_left_out(slot: int) -> void:
	if slot >= _order.size():
		return
	var k := String(_order[slot])
	var land := func():
		_in[k] = 0
		Sfx.play("tap", 0.8)
		_pop_tile(k)
		_paint_tiles()
	_fly(_tex(k), _at(_box, _box.slot_pos(slot)), _tile_pos(k), 34.0, 46.0, 0.28, land)

func _end_moment() -> void:
	if is_instance_valid(_catch):
		_catch.queue_free()
	_catch = null
	for c in _fly_layer.get_children():
		c.queue_free()
	_busy = false
	_made = []
	_pend = {}
	if _tab == 0:
		_in = {}
		_order = []
	else:
		_qty = 1
	_read()
	_build_shelf()
	_paint()
	if not _done_rows.is_empty():
		_ready_chip(_done_rows[0])
	_done_rows = []

# "Ready: Rook's weapon Lv.16 · Go": a craft completed a need; Go opens where it is spent
func _ready_chip(row: Array) -> void:
	if is_instance_valid(_chip):
		_chip.queue_free()
	var b := Button.new()
	b.name = "ReadyChip"
	b.focus_mode = Control.FOCUS_NONE
	# dark, with a gold edge and gold words: the page keeps ONE gold button (the page grammar; review 7 Dec)
	var sb := UIKit.pill(Color(0.03, 0.05, 0.1, 0.97), 18, Vector2(16, 6))
	sb.set_border_width_all(2)
	sb.border_color = Color(UIKit.GOLD, 0.95)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_font_override("font", UIKit.title_font())
	b.add_theme_font_size_override("font_size", 14)
	for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(cn, UIKit.GOLD)
	b.text = "Ready: %s · Go" % String(row[0])
	b.custom_minimum_size = Vector2(0, 44)
	var go := String(row[1])
	b.pressed.connect(func():
		b.queue_free()
		_go_to(go))
	add_child(b)
	b.reset_size()
	var w := minf(b.get_combined_minimum_size().x, size.x - 16.0)
	b.size = Vector2(w, 44.0)
	b.position = Vector2((size.x - w) * 0.5, _at(_need_box, _need_box.size * 0.5).y - 22.0)   # over the needs it completed
	b.pivot_offset = b.size * 0.5
	b.scale = Vector2(0.6, 0.6)
	b.modulate.a = 0.0
	Motion.to(b, "scale", Vector2.ONE, Motion.POP)
	Motion.to(b, "modulate:a", 1.0, Motion.FADE)
	Sfx.play("upgrade")
	_chip = b
	var tw := b.create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(b, "modulate:a", 0.0, 0.4)
	tw.tween_callback(b.queue_free)

# where a need is spent: the Hero tab (weapon, hero level, star) or the Base tab of the Heroes page
func _go_to(go: String) -> void:
	var page := 1 if go == "base" else 0
	if embedded and host != null and is_instance_valid(host):
		var ts: Object = host.get("_tabs_row")
		if ts != null and ts.has_method("tap"):
			ts.call("tap", page)
			return
	get_tree().root.set_meta("gear_page", page)
	get_tree().change_scene_to_file("res://gear.tscn")

# ------------------------------------------------------------------ capture hooks (tools/dev/capture.gd CAP_CALL)

func _dbg_tab(i = 0) -> void:
	_set_tab(int(i))

# the first-time guide of mode `tab` at its step `step` (0 = the first)
func _dbg_guide(tab = 0, step = 0) -> void:
	if int(tab) != _tab:
		_set_tab(int(tab))
	if Hints.tour_on(_ui()) != null:
		Hints.tour_on(_ui()).free()
		_ui().remove_meta("tour")
	_guide(true)
	await Hints.dbg_advance(_ui(), int(step))

# Refine: 10 Alloy and 6 Cells (or what he has); Craft: the Prime Coil recipe
func _dbg_fill() -> void:
	if _tab == 0:
		for i in mini(10, int(_disp.get("alloy", 0))):
			_add("alloy", false)
		for i in mini(6, int(_disp.get("cell", 0))):
			_add("cell", false)
	else:
		_dbg_recipe("coil", 1)

func _dbg_recipe(id = "coil", n = 1) -> void:
	_set_tab(1)
	_pick(String(id), false)
	_qty = 1   # (a recipe already in the machine: the pick added one; the count below is the one asked for)
	for i in int(n) - 1:
		_qty += 1   # past what he can pay, on purpose: the red numbers are what a capture wants to see
	_paint()

# press the button (filling the forge first when it is empty). `at`: a number holds the moment at
# that second ("" = let it run); `id`, `n`: craft that recipe that many times instead of refining
func _dbg_go(at = "", id = "", n = 1) -> void:
	if String(id) != "":
		_dbg_recipe(id, n)
	elif (_tab == 0 and _order.is_empty() and _plan_sets(_plan()) <= 0) or (_tab == 1 and _recipe == ""):
		_dbg_fill()
	if String(at) != "":
		_box.freeze = float(String(at))
	_go()

# the "Ready: ... · Go" chip as a completed need shows it
func _dbg_chip() -> void:
	var rows := _need_rows()
	if not rows.is_empty():
		_ready_chip([String(rows[0][0]), String(rows[0][2])])

# ------------------------------------------------------------------ the forge box
# Luna's merge layers (fx/merge_*.png; the drawing follows gear.gd's MergeFX): her chamber (solid) under
# the light, her swirl / ring / flash / shock / rays as white light tinted to the colour of what is being
# made. The slots, the feed lines, the counts and the glow behind are lines and light drawn in code.
# At rest the chamber breathes and shows a see-through picture of what would come out; play() runs
# the moment on its own clock (st), so a capture can hold it at any second (freeze).
#
# LUNA'S FORGE MACHINE (2026-11-26, forge/*.png cut by tools/cut_forge.gd; `_new` when every file is
# there, else everything above still stands as the fallback): ONE solid picture of the machine across
# the box at its own shape replaces the old chamber and the code-drawn slots, feed lines and foot strip.
# Everything is placed by her picture's own pixels (M_* below, _mp): the parts sit in the four sockets,
# fly along the pipes into the mouth, the ghost and the thing made stand in the mouth, the words sit in
# the blank screen, the page's "Clear" in the plain corner top right. Over it, as light tinted to the
# colour of what is being made: the machine's lights (breathing, brighter with the charge), the ball of
# energy in the mouth (eight frames, cross-faded), her sparks as each part lands and at the flash, her
# new rays. The old swirl, flash and shock ring still play inside the mouth.
class ForgeBox extends Control:
	signal slot_down(i: int)        # a filled Merge slot was pressed: one back
	signal result_out(i: int)       # result i leaves the chamber for the shelf
	signal left_out(slot: int)      # the leftover in this slot goes back to the shelf
	signal finished

	const FX_CHAMBER := preload("res://fx/merge_chamber.png")
	const FX_SWIRL := preload("res://fx/merge_swirl.png")
	const FX_RING := preload("res://fx/merge_ring.png")
	const FX_FLASH := preload("res://fx/merge_flash.png")
	const FX_SHOCK := preload("res://fx/merge_shock.png")
	const FX_RAYS := preload("res://fx/merge_rays.png")
	# her machine, in the pixels of forge_machine.webp (1536 x 1024; measured by tools/cut_forge.gd)
	const M_DIR := "res://forge/"
	const M_CROP := Rect2(28, 44, 1480, 944)          # what machine.png holds of it (cut_forge CROP)
	const M_MOUTH := Vector2(767.0, 410.5)            # the mouth's centre ...
	const M_MOUTH_D := 400.0                          # ... and how far across its dark is
	const M_RING_R := 300.0                           # where a pipe meets the ring, from the mouth's centre
	const M_SOCKETS: Array[Vector2] = [Vector2(210, 256), Vector2(1326, 256), Vector2(210, 566), Vector2(1326, 566)]
	const M_SOCKET_D := 117.0                         # a socket's dark hole (its rim: 190)
	const M_SCREEN := Rect2(52, 796, 1432, 176)       # the blank screen, inside its frame
	const M_CORNER := Rect2(1306, 44, 202, 82)        # the plain corner, top right
	# THE SHORT WIDE STAGE (Rudy's phone notes, 7 Dec: "the machine takes a lot of space without saying enough"): at
	# most STAGE_H_MAX tall, read left to right: what goes in sits in the two LEFT sockets (IN_SOCKS), the coins in the
	# bottom-right one (COIN_SOCK), what comes out in the top-right one, the output tray (OUT_SOCK); one line of words
	# under the machine (FOOT_H2). Of her machine only its middle band shows (M_VIEW: the sockets and the round
	# chamber; no top vents, no screen).
	# ART SLOT (Luna's queue, last: "the 3:1 forge"): WIDE_PIC, a short wide forge (two input sockets left, the
	# chamber in the middle, an output tray right, no screen). When the file exists it is drawn instead of the crop,
	# its sockets and chamber at the W_* fractions of the picture (to be measured against her picture when it comes).
	const M_VIEW := Rect2(28, 96, 1480, 640)
	const WIDE_PIC := "res://forge/forge_wide.png"
	const W_SOCKS: Array[Vector2] = [Vector2(0.11, 0.32), Vector2(0.89, 0.32), Vector2(0.11, 0.72), Vector2(0.89, 0.72)]
	const W_MOUTH := Vector2(0.5, 0.5)
	const W_MOUTH_D := 0.62      # the chamber's dark, across, as a share of the picture's height
	const W_SOCK_D := 0.2        # a socket's hole, as a share of the picture's height
	const IN_SOCKS: Array[int] = [0, 2]
	const OUT_SOCK := 1
	const COIN_SOCK := 3
	const STAGE_H_MAX := 200.0
	const FOOT_H2 := 32.0
	const CORE_N := 8
	const SPARK_N := 6
	const BOX_H := 300.0         # the box at its smallest (a short screen) ...
	const BOX_H_MAX := 380.0     # ... and at its tallest; chamber and slots grow with it (_k)
	const SLOTS := 4
	const SLOT_OFF: Array[Vector2] = [Vector2(-166, -46), Vector2(166, -46), Vector2(-166, 46), Vector2(166, 46)]   # from the chamber's centre, in a 300-tall box
	const SLOT_BOX := Vector2(88, 88)     # a slot's touch box ...
	const SLOT_AT := Vector2(44, 36)      # ... and where its ring sits in it
	const FOOT_H := 60.0         # the strip under the chamber: what will come out, in words
	const FOOT_PAD := 8.0
	const RED := UIKit.RED
	const FLY_T := 0.26          # a picture's flight from its slot into the chamber
	const FLY_MAX := 8           # 99 Alloy do not fly one by one: at most this many pictures a slot
	const FLASH_AT := 1.2        # the flash comes no sooner than this
	const SHOW_T := 0.62         # a result stands this long before it leaves for the shelf
	const NEXT_T := 0.66         # ... and the next one rises this long after it
	const END_T := 0.4           # the last flight down

	var slots: Array = []        # [{k, tex, n, need (-1 = a plain count), col, minus, sock}], at most SLOTS
	var ghosts: Array = []       # what would come out now: [{tex, n, col}]
	var out: Dictionary = {}     # what waits in the output tray (the first ghost): {tex, n, col}
	var _wide := false           # Luna's 3:1 forge (WIDE_PIC) is there
	var _w_tex: Texture2D
	var tint: Color = UIKit.CYAN
	var charge := 0.0            # 0..1: how awake the chamber is at rest
	var playing := false
	var t := 0.0                 # the idle clock
	var st := 0.0                # the moment's clock
	var freeze := -1.0           # captures: hold the moment at this second

	var foot: CenterContainer    # the line under the chamber (the page fills it)
	var _res: CenterContainer    # ... and, in the moment, the count and name of what was made
	var _res_n: Label
	var _res_name: Label
	var _stage: Control
	var _back: Control
	var _glow: Control
	var _front: Control
	var _wash: Control
	var _btns: Array = []
	var _card: StyleBoxFlat
	var _pill: StyleBoxFlat
	var _wash_sb: StyleBoxFlat
	var _punch: Array = [0.0, 0.0, 0.0, 0.0]
	var _kick := 0.0
	var _heat := 0.0
	var _heat0 := 0.0
	var _idle_a := 1.0
	var _ghost_a := 1.0
	var _spin_ring := 0.0
	var _spin_swirl := 0.0
	var _fly: Array = []         # [{slot, drop, tex, t0, done}]
	var _results: Array = []     # [{tex, name, n, col, t0, t1, up, out}]
	var _lefts: Array = []
	var _sparks: Array = []      # when a picture reached the chamber
	var _t_flash := FLASH_AT
	var _t_left := 0.0
	var _t_end := 0.0
	var _snd := false
	var _flashed := false
	var _lefts_done := false
	var _cur := -1
	var _shown_n := 0
	var _ray_col: Color = UIKit.CYAN
	var _new := false            # Luna's machine pictures are all there
	var _m_tex: Texture2D
	var _m_light: Texture2D
	var _m_mask: Texture2D
	var _m_rays: Texture2D
	var _m_core: Array = []
	var _m_sparks: Array = []
	var _core_f := 0.0           # which frame of the ball of energy is showing (it runs on)

	# every picture of the machine, or none of it (then the old chamber is drawn)
	func _load_machine() -> void:
		if ResourceLoader.exists(WIDE_PIC):
			_w_tex = load(WIDE_PIC)
			_wide = _w_tex != null
		var names: Array = ["machine", "machine_light", "machine_mask", "rays"]
		for i in CORE_N:
			names.append("core_%d" % i)
		for i in SPARK_N:
			names.append("sparks_%d" % i)
		for n in names:
			if not ResourceLoader.exists(M_DIR + String(n) + ".png"):
				return
		_m_tex = load(M_DIR + "machine.png")
		_m_light = load(M_DIR + "machine_light.png")
		_m_mask = load(M_DIR + "machine_mask.png")
		_m_rays = load(M_DIR + "rays.png")
		for i in CORE_N:
			_m_core.append(load(M_DIR + "core_%d.png" % i))
		for i in SPARK_N:
			_m_sparks.append(load(M_DIR + "sparks_%d.png" % i))
		_new = true

	# how tall the box wants to be on a page `w` wide and `h` tall
	func height_for(w: float, h: float) -> float:
		if _staged():   # the short wide stage: the picture across the width, at most STAGE_H_MAX with its line of words
			return clampf(w / _asp() + FOOT_H2, 140.0, STAGE_H_MAX)
		return clampf(h * 0.36, BOX_H, BOX_H_MAX)

	# her machine (or her wide forge) is there: the short wide stage
	func _staged() -> bool:
		return _new or _wide

	# the shape of what the stage shows: her 3:1 forge, or the middle band of her machine
	func _asp() -> float:
		if _wide:
			return float(_w_tex.get_width()) / maxf(float(_w_tex.get_height()), 1.0)
		return M_VIEW.size.x / M_VIEW.size.y

	# where the picture lies in the box (above the line of words, as wide or as tall as it fits, at its own shape) ...
	func _mrect() -> Rect2:
		var asp := _asp()
		var ah := maxf(size.y - FOOT_H2, 1.0)
		var w := minf(size.x, ah * asp)
		return Rect2((size.x - w) * 0.5, (ah - w / asp) * 0.5, w, w / asp)

	func _ms() -> float:   # ... screen pixels for one of her pixels (her wide forge: as if it were the band's height) ...
		if _wide:
			return _mrect().size.y / M_VIEW.size.y
		return _mrect().size.x / M_VIEW.size.x

	func _mp(p: Vector2) -> Vector2:   # ... and a point of her machine picture, in the box
		return _mrect().position + (p - M_VIEW.position) * _ms()

	func _mr(r: Rect2) -> Rect2:
		return Rect2(_mp(r.position), r.size * _ms())

	# the part of a machine texture (cut to M_CROP) the stage shows: M_VIEW, in that texture's own pixels
	func _src(tex: Texture2D) -> Rect2:
		var k := float(tex.get_width()) / M_CROP.size.x
		return Rect2((M_VIEW.position - M_CROP.position) * k, M_VIEW.size * k)

	# a machine layer drawn as the stage shows it
	func _draw_view(layer: CanvasItem, tex: Texture2D, mod: Color = Color.WHITE) -> void:
		if tex != null:
			layer.draw_texture_rect_region(tex, _mrect(), _src(tex), mod)

	# (the old plain corner for "Clear": the short stage has none, and "Clear" went with the tabs)
	func corner_rect() -> Rect2:
		return Rect2()

	func _init() -> void:
		_load_machine()
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_card = UIStates.glass(22.0)   # the shared kit's glass (ui_states.gd part 4)
		_card.bg_color = Color(0.035, 0.06, 0.11, 0.96)
		_pill = UIKit.pill(Color(0.07, 0.11, 0.19, 0.98), 10, Vector2.ZERO)
		_wash_sb = UIKit.pill(Color.WHITE, 22, Vector2.ZERO)
		var clip := Control.new()
		clip.set_anchors_preset(Control.PRESET_FULL_RECT)
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(clip)
		_stage = Control.new()
		_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.add_child(_stage)
		_back = _layer(false)
		_back.draw.connect(_draw_back)
		_glow = _layer(true)
		_glow.draw.connect(_draw_glow)
		_front = _layer(false)
		_front.draw.connect(_draw_front)
		for i in SLOTS:   # one button a SOCKET (j); what sits in it is the slot whose "sock" is j
			var b := Button.new()
			b.size = SLOT_BOX
			b.focus_mode = Control.FOCUS_NONE
			for stn in ["normal", "hover", "pressed", "disabled", "focus"]:
				b.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
			b.draw.connect(_draw_slot.bind(b, i))
			b.button_down.connect(func():
				var si := _slot_in(i)
				if si >= 0:
					slot_down.emit(si))
			UIKit.press_fx(b)
			_stage.add_child(b)
			_btns.append(b)
		_wash = _layer(true)
		_wash.draw.connect(_draw_wash)
		foot = CenterContainer.new()
		foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(foot)
		_res = CenterContainer.new()
		_res.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_res.visible = false
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 10)
		rh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_res_n = UIKit.title("x1", 30, UIKit.TEXT)
		_res_name = UIKit.title("", 19, UIKit.TEXT)
		_res_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		rh.add_child(_res_n)
		rh.add_child(_res_name)
		_res.add_child(rh)
		add_child(_res)
		resized.connect(_layout)

	func _layer(additive: bool) -> Control:
		var c := Control.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if additive:
			var m := CanvasItemMaterial.new()
			m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			c.material = m
		_stage.add_child(c)
		return c

	func _ready() -> void:
		_layout()
		UIStates.idle(self, _idle_step, _redraw_all)   # (parked: one last still picture)

	func _layout() -> void:
		_stage.size = size
		for c in [_back, _glow, _front, _wash]:
			(c as Control).size = size
		for j in _btns.size():   # a button on each socket
			(_btns[j] as Button).position = sock_pos(j) - SLOT_AT
			(_btns[j] as Button).pivot_offset = SLOT_AT
		var fr := Rect2(12.0, size.y - FOOT_H - FOOT_PAD, maxf(size.x - 24.0, 10.0), FOOT_H)
		if _staged():   # the one line of words sits under the machine
			fr = Rect2(8.0, size.y - FOOT_H2, maxf(size.x - 16.0, 10.0), FOOT_H2)
		for f in [foot, _res]:
			(f as Control).position = fr.position
			(f as Control).size = fr.size

	# 1.0 in a 300-tall box, up to 1.3 in a taller one: the chamber and the slots grow with the box
	# (the machine: 1.0 when its mouth is as wide on screen as the old chamber's was, 128 px)
	func _k() -> float:
		if _wide:
			return maxf(_mrect().size.y * W_MOUTH_D / 128.0, 0.3)
		if _new:
			return maxf(M_MOUTH_D * _ms() / 128.0, 0.3)
		return clampf((size.y - FOOT_H - FOOT_PAD) / 232.0, 1.0, 1.3)

	func chamber_px() -> float:
		return 232.0 * _k()

	func slot_r() -> float:
		if _wide:
			return _mrect().size.y * W_SOCK_D * 0.5
		if _new:
			return M_SOCKET_D * 0.5 * _ms()
		return 28.0 * minf(_k(), 1.15)

	func centre() -> Vector2:
		if _wide:
			return _mrect().position + _mrect().size * W_MOUTH
		if _new:
			return _mp(M_MOUTH)
		return Vector2(size.x * 0.5, (size.y - FOOT_H - FOOT_PAD) * 0.5 + 6.0)

	# socket j (0 top left, 1 top right = the output tray, 2 bottom left, 3 bottom right = the coins), in the box
	func sock_pos(j: int) -> Vector2:
		j = clampi(j, 0, SLOTS - 1)
		if _wide:
			return _mrect().position + _mrect().size * W_SOCKS[j]
		if _new:
			return _mp(M_SOCKETS[j])
		var o: Vector2 = SLOT_OFF[j]
		return centre() + Vector2(o.x, o.y * _k())

	# the socket slot i (of `slots`) sits in
	func sock_of(i: int) -> int:
		if i >= 0 and i < slots.size():
			return int((slots[i] as Dictionary).get("sock", i))
		return clampi(i, 0, SLOTS - 1)

	# the slot that sits in socket j (-1 = none)
	func _slot_in(j: int) -> int:
		for i in slots.size():
			if sock_of(i) == j:
				return i
		return -1

	func slot_pos(i: int) -> Vector2:
		return sock_pos(sock_of(i))

	func slot_btn(i: int) -> Button:
		return _btns[sock_of(i)]

	# the output tray: where the thing made waits before it goes to its card
	func out_pos() -> Vector2:
		return sock_pos(OUT_SOCK)

	func result_pos() -> Vector2:
		return centre() + Vector2(0, 0 if _staged() else -6)

	func foot_width() -> float:
		return maxf(size.x - 24.0, 200.0) if size.x > 0.0 else 432.0

	# the page's line under the chamber (one Control; the last one is let go)
	func set_foot(c: Control) -> void:
		for old in foot.get_children():
			foot.remove_child(old)
			old.queue_free()
		if c != null:
			foot.add_child(c)
		_redraw_all()   # (the page repainted the machine's state: a parked machine draws it once)

	func punch(i: int) -> void:   # one more went into slot i
		if i >= 0 and i < SLOTS:
			_punch[i] = 1.0
		_kick = maxf(_kick, 0.5)

	func pulse() -> void:
		_kick = 1.0

	# ---- the moment
	# feeds: [{slot, n = how many go in (their pictures fly), drop = how far the slot's number falls}]
	# results: [{tex, name, n, col}], shown one after another; lefts: slots whose leftovers go back
	func play(feeds: Array, results: Array, lefts: Array, lead: float = 0.0) -> void:   # lead: the pictures reach the sockets first
		_reset()
		playing = true
		st = 0.0
		_heat0 = _heat
		var lines: Array = []
		for f in feeds:
			var slot := int(f.slot)
			var n := int(f.get("n", 0))
			var drop := int(f.get("drop", n))
			var v := clampi(n, 0, FLY_MAX)
			var line: Array = []
			for j in v:
				line.append({"slot": slot, "drop": drop / v + (drop % v if j == v - 1 else 0),
					"tex": slots[slot].tex if slot < slots.size() else null, "done": false})
			lines.append(line)
		var j := 0   # the slots take turns: one picture from each, then the next from each
		var more := true
		while more:
			more = false
			for line in lines:
				if j < (line as Array).size():
					_fly.append(line[j])
					more = true
			j += 1
		var gap := clampf(0.62 / maxf(float(_fly.size()), 1.0), 0.045, 0.17)
		for i in _fly.size():
			_fly[i]["t0"] = lead + 0.06 + gap * i
		_t_flash = lead + maxf(FLASH_AT, 0.06 + gap * maxi(_fly.size() - 1, 0) + FLY_T + 0.22)
		for i in results.size():
			var r: Dictionary = (results[i] as Dictionary).duplicate()
			r["t0"] = _t_flash + NEXT_T * i
			r["t1"] = _t_flash + NEXT_T * i + SHOW_T
			r["up"] = false
			r["out"] = false
			_results.append(r)
		_lefts = lefts.duplicate()
		var t_last: float = _t_flash + 0.3 if _results.is_empty() else float(_results[-1].t1)
		_t_left = t_last
		_t_end = t_last + END_T
		_ray_col = results[0].col if not results.is_empty() else tint
		foot.visible = false

	func skip() -> void:
		if not playing:
			return
		playing = false
		_reset()
		finished.emit()

	func _reset() -> void:
		_fly = []
		_results = []
		_lefts = []
		_sparks = []
		_snd = false
		_flashed = false
		_lefts_done = false
		_cur = -1
		_shown_n = 0
		_res.visible = false
		foot.visible = true
		_stage.position = Vector2.ZERO

	# (the Forge as a Heroes tab, 2026-12-04) while its tab is not on show the machine stops breathing: no redraw
	# a frame for a hidden page (a moment already playing still runs to its end); shown again, it goes on
	func _notification(what: int) -> void:
		if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
			set_process(true)

	# AT REST THE MACHINE'S BREATHING IS AN AMBIENT LOOP (review 7 Dec, the grammar addendum: idle motion lives on the
	# star only and parks under Battery saver): Motion runs it while the screen is in use and parks it after, and
	# never in Battery saver or reduced motion. What answers a tap (a kick, a part landing in a socket, the heat
	# settling to a new charge) and the moment itself still draw from _process; a still machine draws nothing.
	func _idle_step(delta: float) -> void:
		if playing:
			return   # (the moment runs its own clock in _process)
		t += delta
		_spin(delta)
		_redraw_all()

	func _spin(delta: float) -> void:
		_spin_ring += delta * (0.3 + 5.0 * _heat)
		_spin_swirl -= delta * (0.45 + 13.0 * _heat * _heat)
		_core_f = fposmod(_core_f + delta * (9.0 + 14.0 * _heat), float(CORE_N))

	func _process(delta: float) -> void:
		if not playing and not is_visible_in_tree():
			set_process(false)
			return
		var settling := _kick > 0.0 or _idle_a < 1.0 or _ghost_a < 1.0 or absf(_heat - charge * 0.42) > 0.003
		for i in SLOTS:
			settling = settling or float(_punch[i]) > 0.0
			_punch[i] = maxf(0.0, float(_punch[i]) - delta * 5.0)
		_kick = maxf(0.0, _kick - delta * 3.5)
		if playing:
			t += delta
			_advance(delta)
			_spin(delta)
		else:
			_heat = lerpf(_heat, charge * 0.42, minf(1.0, delta * 5.0))
			_idle_a = minf(1.0, _idle_a + delta * 2.5)
			_ghost_a = minf(1.0, _ghost_a + delta * 4.0)
			if not settling:
				return   # still: nothing to draw (the ambient loop draws the breathing while it runs)
		_redraw_all()

	func _redraw_all() -> void:
		_back.queue_redraw()
		_glow.queue_redraw()
		_front.queue_redraw()
		_wash.queue_redraw()
		for b in _btns:
			(b as Button).queue_redraw()
		queue_redraw()

	func _advance(delta: float) -> void:
		st += delta
		if freeze >= 0.0:
			st = minf(st, freeze)
		_ghost_a = maxf(0.0, _ghost_a - delta * 6.0)
		# a picture reaches the chamber: its slot counts down, a spark, a note one step higher
		for f in _fly:
			if not bool(f.done) and st >= float(f.t0) + FLY_T:
				f["done"] = true
				var slot := int(f.slot)
				if slot < slots.size():
					slots[slot]["n"] = int(slots[slot].n) - int(f.drop)
				_sparks.append(float(f.t0) + FLY_T)
				_kick = 1.0
				Sfx.play_rising("gem", 0.06, 500, 14)
		if not _snd and st >= _t_flash - 0.4:   # the merge sound's last note lands on the flash
			_snd = true
			Sfx.play("merge")
		if not _flashed and st >= _t_flash:
			_flashed = true
			Sfx.play("boom", 1.35, -9.0)
		_cur = -1
		for i in _results.size():
			var r: Dictionary = _results[i]
			if not bool(r.up) and st >= float(r.t0):
				r["up"] = true
				_shown_n = 0
				_ray_col = r.col
				if i > 0:
					Sfx.play("upgrade")
			if not bool(r.out) and st >= float(r.t1):
				r["out"] = true
				result_out.emit(i)
			if bool(r.up) and not bool(r.out):
				_cur = i
		if _cur >= 0:   # its name, and the count running up
			var r: Dictionary = _results[_cur]
			var u := clampf((st - float(r.t0) - 0.08) / 0.3, 0.0, 1.0)
			var n := clampi(roundi(lerpf(1.0, float(int(r.n)), u)), 1, maxi(int(r.n), 1))
			if n != _shown_n:
				_shown_n = n
				Sfx.play("coin", 1.0 + 0.5 * u)
			_res_n.text = "x%s" % UIKit.num(n)
			_res_name.text = String(r.name)
			_res_name.add_theme_color_override("font_color", (r.col as Color).lightened(0.15))
			_res.modulate.a = clampf((st - float(r.t0)) / 0.12, 0.0, 1.0)
		_res.visible = _cur >= 0
		if not _lefts_done and st >= _t_left:
			_lefts_done = true
			for s in _lefts:
				if int(s) < slots.size():
					slots[int(s)]["n"] = 0
				left_out.emit(int(s))
		# the heat: up to the flash, gone right after it (the rays take over)
		if st < _t_flash:
			var k := clampf((st - 0.1) / (_t_flash - 0.1), 0.0, 1.0)
			_heat = lerpf(_heat0, 1.0, k * k * (3.0 - 2.0 * k))
			_idle_a = 1.0
		else:
			_heat = maxf(0.0, 1.0 - (st - _t_flash) / 0.3)
			_idle_a = 0.0
		# the box shakes very slightly as it spins up, and jolts once at the flash
		var amp := 1.7 * _heat * _heat if st < _t_flash else 3.5 * maxf(0.0, 1.0 - (st - _t_flash) / 0.16)
		_stage.position = Vector2(sin(st * 71.0), cos(st * 93.0)) * amp
		if st >= _t_end and freeze < 0.0:
			playing = false
			_reset()
			finished.emit()

	# ---- drawing

	func _put(layer: CanvasItem, tex: Texture2D, c: Vector2, px: float, mod: Color, rot: float = 0.0) -> void:
		if tex == null or px <= 0.5 or mod.a <= 0.004:
			return
		var s := px / maxf(tex.get_width(), tex.get_height())
		layer.draw_set_transform(c, rot, Vector2(s, s))
		layer.draw_texture(tex, -tex.get_size() * 0.5, mod)
		layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# the card itself: its edge takes the colour of what is being made, brighter as it heats
	func _draw() -> void:
		_card.border_color = Color(tint, 0.14 + 0.5 * _heat)
		draw_style_box(_card, Rect2(Vector2.ZERO, size))

	# under the light: a pool of colour, the feed lines, the chamber (solid), breathing
	func _draw_back() -> void:
		if _staged():
			if _wide:   # her 3:1 forge (the art slot)
				_back.draw_texture_rect(_w_tex, _mrect(), false)
			else:
				_draw_view(_back, _m_tex)   # her machine, as she painted it (its middle band)
			return
		var c := centre()
		var px := chamber_px()
		var k := _k()
		for i in 4:
			_back.draw_circle(c, (168.0 - 30.0 * i) * k, Color(tint, 0.022 + 0.014 * i + 0.03 * _heat))
		# two thin broken rings turning round the machine, one each way: brighter as it heats
		var reach: float = (slot_pos(0) - c).length() - slot_r() - 7.0
		for j in 2:
			var rad: float = minf(px * (0.458 + 0.05 * j), reach - 9.0 * (1 - j))
			var turn: float = t * (0.16 + 0.9 * _heat) * (1.0 if j == 0 else -1.0)
			for s in 3:
				var a0: float = turn + TAU * s / 3.0 + j * 0.5
				_back.draw_arc(c, rad, a0, a0 + TAU * (0.2 if j == 0 else 0.12), 24, Color(tint, 0.13 + 0.07 * j + 0.45 * _heat), 1.2, true)
		for i in SLOTS:
			var sp := slot_pos(i)
			var dir := (c - sp).normalized()
			var a := sp + dir * (slot_r() + 3.0)
			var b := c - dir * (px * 0.405)
			var on: bool = i < slots.size() and (int(slots[i].get("n", 0)) > 0 or int(slots[i].get("need", -1)) >= 0)
			var lc: Color = slots[i].get("col", tint) if on else Color(1, 1, 1, 0.1)
			_back.draw_line(a, b, Color(lc, 0.55 if on else 0.1), 2.0 if on else 1.0, true)
			_back.draw_circle(b, 3.0, Color(lc, 0.8 if on else 0.18))
			if on:   # a bead of light running down the line into the chamber
				var u := fposmod(t * (0.9 + 1.6 * _heat) + i * 0.27, 1.0)
				_back.draw_circle(a.lerp(b, u), 2.4, Color(lc.lightened(0.5), sin(u * PI)))
		var br := 1.0 + 0.012 * sin(t * 1.7) + 0.02 * _kick + 0.03 * _heat
		_back.draw_circle(c, px * 0.275 * br, Color(0.008, 0.016, 0.04, 0.92))   # the dark of its mouth
		_put(_back, FX_CHAMBER, c, px * br, Color.WHITE)

	# the light (additive): ring and swirl, the sparks, the flash, the shock ring, the rays
	func _draw_glow() -> void:
		var c := centre()
		var px := chamber_px()
		var k := _k()
		var h := _heat
		if _new:
			_draw_glow_machine(c, px, k, h)
			return
		var ring_a := (0.2 + 0.07 * sin(t * 2.1)) * _idle_a + 0.85 * h + 0.25 * _kick * _idle_a
		_put(_glow, FX_RING, c, px * lerpf(0.9, 0.66, h * h), Color(tint, minf(ring_a, 1.0)), _spin_ring)   # it tightens as it charges
		var swirl_a := (0.1 + 0.04 * sin(t * 1.3)) * _idle_a + 0.85 * minf(h * 1.5, 1.0)
		_put(_glow, FX_SWIRL, c, px * lerpf(0.5, 0.8, h), Color(tint, minf(swirl_a, 1.0)), _spin_swirl)
		if not playing:
			return
		for s0 in _sparks:
			var u := (st - float(s0)) / 0.18
			if u >= 0.0 and u < 1.0:
				_put(_glow, FX_FLASH, c, (50.0 + 70.0 * u) * k, Color(1, 1, 1, 0.9 * (1.0 - u)), float(s0) * 3.0)
		if st >= _t_flash:
			var f := (st - _t_flash) / 0.45
			if f < 1.0:
				_put(_glow, FX_FLASH, c, (120.0 + 380.0 * f) * k, Color(1, 1, 1, 1.0 - f * f), f * 0.3)
			var n := (st - _t_flash) / 0.7
			if n < 1.0:
				_put(_glow, FX_SHOCK, c, (90.0 + 430.0 * n) * k, Color(_ray_col, 1.0 - n))
			# a smaller flash and ring as each further result rises
			for i in range(1, _results.size()):
				var u2 := (st - float(_results[i].t0)) / 0.4
				if u2 >= 0.0 and u2 < 1.0:
					var rc: Color = _results[i].col
					_put(_glow, FX_FLASH, c, (100.0 + 240.0 * u2) * k, Color(1, 1, 1, 0.8 * (1.0 - u2 * u2)), 0.4)
					_put(_glow, FX_SHOCK, c, (80.0 + 300.0 * u2) * k, Color(rc, 0.8 * (1.0 - u2)))
			var t_gone: float = _t_end - END_T if not _results.is_empty() else _t_end
			var rays_a := clampf((st - _t_flash - 0.05) / 0.25, 0.0, 1.0) * clampf(1.0 - (st - t_gone) / 0.25, 0.0, 1.0)
			_put(_glow, FX_RAYS, c, (292.0 + sin(t * 3.0) * 12.0) * k, Color(_ray_col, 0.62 * rays_a), t * 0.35)

	# two neighbouring frames of a sheet, one fading into the next, so the light never jumps
	func _put_frames(frames: Array, f: float, loop: bool, c: Vector2, px: float, mod: Color, rot: float = 0.0) -> void:
		var n := frames.size()
		var i0 := int(floor(f))
		var fr := f - float(i0)
		var i1 := i0 + 1
		if loop:
			i0 = posmod(i0, n)
			i1 = posmod(i1, n)
		if i0 >= 0 and i0 < n:
			_put(_glow, frames[i0], c, px, Color(mod, mod.a * (1.0 - fr)), rot)
		if i1 >= 0 and i1 < n:
			_put(_glow, frames[i1], c, px, Color(mod, mod.a * fr), rot)

	# the machine's light (additive): its own lights, the beads in the pipes, the ball of energy in the
	# mouth, the sparks, the flash, the shock ring, the rays
	func _draw_glow_machine(c: Vector2, px: float, k: float, h: float) -> void:
		var ms := _ms()
		var after: bool = playing and st >= _t_flash
		var col: Color = _ray_col if after else tint
		# her lights: breathing at rest, brighter with the charge, blazing as it spins up
		var work := 1.0 if playing else 0.4  # at rest the charge only wakes it; the moment drives it hard
		var la := (0.2 + 0.07 * sin(t * 1.7)) * _idle_a + 1.3 * h * work + 0.25 * _kick * _idle_a
		if after:
			la += 0.55 + 0.45 * maxf(0.0, 1.0 - (st - _t_flash) / 0.5)
		if not _wide:   # (her wide forge has no light layer yet: the beads, the ball and the rays still play)
			_draw_view(_glow, _m_light, Color(col, minf(la, 1.0)))
		if la > 1.0 and not _wide:
			_draw_view(_glow, _m_light, Color(col, minf(la - 1.0, 1.0)))
		# beads of light running down the pipes of the sockets in use, into the mouth
		for i in SLOTS:
			if i >= slots.size() or (int(slots[i].get("n", 0)) <= 0 and int(slots[i].get("need", -1)) < 0):
				continue
			var sp := slot_pos(i)
			var dir := (c - sp).normalized()
			var a := sp + dir * (98.0 * ms)
			var b := c - dir * (M_RING_R * ms)
			var lc: Color = slots[i].get("col", tint)
			for j in 2:
				var u := fposmod(t * (0.8 + 1.8 * h) + i * 0.27 + j * 0.5, 1.0)
				_glow.draw_circle(a.lerp(b, u), 2.6, Color(lc.lightened(0.4), sin(u * PI)))
		# THE LIT PIPE OUT: beads run from the chamber to the output tray while something is loaded (in -> forge -> out)
		if not out.is_empty() and (not playing or st < _t_flash):
			var op := out_pos()
			var od := (op - c).normalized()
			var oa := c + od * (M_RING_R * ms)
			var ob := op - od * (98.0 * ms)
			var oc: Color = out.get("col", tint)
			for j in 3:
				var u := fposmod(t * (0.6 + 1.6 * h) + j / 3.0, 1.0)
				_glow.draw_circle(oa.lerp(ob, u), 2.8, Color(oc.lightened(0.45), sin(u * PI) * (0.7 + 0.3 * h)))
		# the ball of energy: small and dim at rest, growing with the charge, filling the mouth before the flash
		var mouth := M_MOUTH_D * ms
		var core_a := (0.26 + 0.06 * sin(t * 2.3)) * _idle_a + 1.6 * h * work + 0.25 * _kick * _idle_a
		var core_px := mouth * (0.5 + 0.95 * h + 0.05 * _kick)
		_put_frames(_m_core, _core_f, true, c, core_px, Color(tint.lightened(0.25 * h), minf(core_a, 1.0)), _spin_ring * 0.4)
		var swirl_a := 0.8 * minf(h * 1.5, 1.0)
		_put(_glow, FX_SWIRL, c, mouth * lerpf(0.7, 1.05, h), Color(tint, minf(swirl_a, 1.0)), _spin_swirl)
		if not playing:
			return
		for s0 in _sparks:   # a part dropped into the mouth
			var u := (st - float(s0)) / 0.24
			if u >= 0.0 and u < 1.0:
				_put_frames(_m_sparks, u * (SPARK_N - 1), false, c, mouth * 1.1, Color(1, 1, 1, 0.95), float(s0) * 3.0)
		if not after:
			return
		var f := (st - _t_flash) / 0.45
		if f < 1.0:
			_put(_glow, FX_FLASH, c, (120.0 + 380.0 * f) * k, Color(1, 1, 1, 1.0 - f * f), f * 0.3)
		var sb := (st - _t_flash) / 0.5
		if sb < 1.0:   # her sparks, once, wide
			_put_frames(_m_sparks, sb * (SPARK_N - 1), false, c, mouth * 2.6, Color(1, 1, 1, 1.0), 0.5)
		var n := (st - _t_flash) / 0.7
		if n < 1.0:
			_put(_glow, FX_SHOCK, c, (90.0 + 430.0 * n) * k, Color(_ray_col, 1.0 - n))
		for i in range(1, _results.size()):   # a smaller flash, burst and ring as each further result rises
			var u2 := (st - float(_results[i].t0)) / 0.4
			if u2 >= 0.0 and u2 < 1.0:
				var rc: Color = _results[i].col
				_put(_glow, FX_FLASH, c, (100.0 + 240.0 * u2) * k, Color(1, 1, 1, 0.8 * (1.0 - u2 * u2)), 0.4)
				_put_frames(_m_sparks, u2 * (SPARK_N - 1), false, c, mouth * 1.8, Color(1, 1, 1, 0.9), 1.3)
				_put(_glow, FX_SHOCK, c, (80.0 + 300.0 * u2) * k, Color(rc, 0.8 * (1.0 - u2)))
		var t_gone: float = _t_end - END_T if not _results.is_empty() else _t_end
		var rays_a := clampf((st - _t_flash - 0.05) / 0.25, 0.0, 1.0) * clampf(1.0 - (st - t_gone) / 0.25, 0.0, 1.0)
		_put(_glow, _m_rays, c, (320.0 + sin(t * 3.0) * 12.0) * k, Color(_ray_col, 0.8 * rays_a), t * 0.35)

	# over the light: what would come out (at rest), the pictures in flight, the thing made
	func _draw_front() -> void:
		var c := centre()
		var k := _k()
		if _ghost_a > 0.01 and not ghosts.is_empty():
			# a see-through picture of what would come out, floating in the chamber's mouth
			var n := mini(ghosts.size(), 4)
			var px := (62.0 if n == 1 else (46.0 if n == 2 else 34.0)) * k
			var f := UIKit.title_font()
			for i in n:
				var g: Dictionary = ghosts[i]
				var off := Vector2.ZERO
				if n == 2:
					off = Vector2(-27.0 + 54.0 * i, 0.0) * k
				elif n >= 3:
					off = Vector2(-22.0 + 44.0 * (i % 2), -22.0 + 44.0 * (i / 2)) * k
				var p := c + off + Vector2(0.0, -9.0 * k + sin(t * 2.0 + i * 1.3) * 2.0)
				_put(_front, g.tex, p, px, Color(1, 1, 1, (0.72 + 0.1 * sin(t * 2.6 + i)) * _ghost_a))
				if n <= 2:
					_front.draw_string(f, Vector2(p.x - 40.0, p.y + px * 0.5 + 15.0), "x%s" % UIKit.num(int(g.n)), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 15, Color((g.col as Color).lightened(0.25), _ghost_a))
		if not playing:
			return
		var rs := slot_r() / 28.0
		for fl in _fly:
			var u := (st - float(fl.t0)) / FLY_T
			if u < 0.0 or u >= 1.0:
				continue
			var e := u * u   # slow off the slot, fast into the chamber
			var a := slot_pos(int(fl.slot))
			var mid := (a + c) * 0.5 + Vector2(0.0, -30.0 if int(fl.slot) < 2 else 30.0)
			var p := a.lerp(mid, e).lerp(mid.lerp(c, e), e)
			if _staged():   # straight down its pipe into the mouth
				_put(_front, fl.tex, a.lerp(c, e), lerpf(2.2, 1.2, e) * slot_r(), Color(1, 1, 1, 1.0 - 0.6 * maxf(0.0, (u - 0.75) / 0.25)), e * 1.6)
				continue
			_put(_front, fl.tex, p, lerpf(44.0, 20.0, e) * rs, Color(1, 1, 1, 1.0 - 0.6 * maxf(0.0, (u - 0.75) / 0.25)), e * 2.4)
		if _cur >= 0:
			var r: Dictionary = _results[_cur]
			var p := clampf((st - float(r.t0)) / 0.24, 0.0, 1.0)
			var pop := 1.0 + 2.7 * pow(p - 1.0, 3) + 1.7 * pow(p - 1.0, 2)   # overshoot, then settle
			var at := c + Vector2(0.0, 18.0 * (1.0 - p) - 6.0 + sin(t * 2.4) * 3.0 * p)   # it rises out of the chamber
			var rc: Color = r.col
			for i in 3:
				_front.draw_circle(at, (66.0 - 15.0 * i) * k, Color(rc, (0.06 + 0.05 * i) * p))
			_put(_front, r.tex, at, 116.0 * k * pop, Color.WHITE)

	# the white flash over the whole machine
	func _draw_wash() -> void:
		if not playing or st < _t_flash:
			return
		var f := (st - _t_flash) / 0.26
		if f < 1.0:
			if _new and not _wide:   # the machine's own shape, white
				_draw_view(_wash, _m_mask, Color(1, 1, 1, 0.8 * (1.0 - f) * (1.0 - f)))
				return
			_wash_sb.bg_color = Color(1, 1, 1, 0.85 * (1.0 - f) * (1.0 - f))
			_wash.draw_style_box(_wash_sb, _mrect() if _staged() else Rect2(Vector2.ZERO, size))   # the card's own rounded shape

	# socket j: a dim ring when empty; filled, the picture in a ring of its colour and its count on a pill. The output
	# tray (OUT_SOCK) shows, see-through, what would come out.
	func _draw_slot(b: Button, j: int) -> void:
		var c := SLOT_AT
		var r := slot_r()
		var si := _slot_in(j)
		var s: Dictionary = slots[si] if si >= 0 else {}
		var n := int(s.get("n", 0))
		var need := int(s.get("need", -1))
		var filled: bool = not s.is_empty() and (n > 0 or need >= 0)
		b.mouse_filter = Control.MOUSE_FILTER_STOP if (filled and bool(s.get("minus", false)) and not playing) else Control.MOUSE_FILTER_IGNORE
		var f := UIKit.title_font()
		if not filled:
			if j == OUT_SOCK and not out.is_empty() and not playing:   # the output tray: what comes out, waiting
				var oc: Color = out.get("col", tint)
				b.draw_arc(c, r + 1.0, 0.0, TAU, 48, Color(oc, 0.45 + 0.2 * sin(t * 2.2)), 1.5, true)
				_put(b, out.get("tex"), c, r * 2.3, Color(1, 1, 1, 0.5 * _ghost_a))
				var ot := "x%s" % UIKit.num(int(out.get("n", 0)))
				var ow := maxf(f.get_string_size(ot, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0, 36.0)
				var orr := Rect2(c.x - ow * 0.5, c.y + r + (3.0 if _staged() else -8.0), ow, 20.0)
				b.draw_style_box(_pill, orr)
				b.draw_string(f, Vector2(orr.position.x, orr.position.y + 14.5), ot, HORIZONTAL_ALIGNMENT_CENTER, ow, 12, oc.lightened(0.3))
				return
			if not _staged():   # the machine's socket is its own empty ring
				b.draw_circle(c, r, Color(0.0, 0.0, 0.0, 0.22))
				b.draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.14), 1.5, true)
			return
		var col: Color = s.get("col", tint)
		var short: bool = need >= 0 and n < need and not playing
		var pu := float(_punch[clampi(si, 0, SLOTS - 1)])
		if _staged():   # the part lies in her socket; a thin ring of its colour (red when short) round the hole
			b.draw_arc(c, r + 1.0, 0.0, TAU, 48, RED if short else Color(col, 0.85), 1.5, true)
			_put(b, s.get("tex"), c, r * 2.3 * (1.0 + 0.25 * pu), Color.WHITE)
		else:
			b.draw_circle(c, r, Color(0.025, 0.045, 0.09, 0.96))
			b.draw_arc(c, r, 0.0, TAU, 48, RED if short else Color(col, 0.9), 2.0, true)
			_put(b, s.get("tex"), c, r * 1.4 * (1.0 + 0.25 * pu), Color.WHITE)
		var txt := ("x%s" % UIKit.num(n)) if need < 0 else "%s/%s" % [UIKit.num(n), UIKit.num(need)]
		var pw := maxf(f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0, 36.0)
		var pr := Rect2(c.x - pw * 0.5, c.y + r + (3.0 if _staged() else -8.0), pw, 20.0)
		b.draw_style_box(_pill, pr)
		b.draw_string(f, Vector2(pr.position.x, pr.position.y + 14.5), txt, HORIZONTAL_ALIGNMENT_CENTER, pw, 12, RED if short else UIKit.TEXT)
		if bool(s.get("minus", false)) and not playing:   # the small minus: a tap takes one back
			var m := c + Vector2(r * 0.75, -r * 0.75)
			if _staged():
				m = c + Vector2(r + 6.0, -r - 6.0)
			b.draw_circle(m, 10.0, Color(0.14, 0.2, 0.31))
			b.draw_arc(m, 10.0, 0.0, TAU, 24, Color(1, 1, 1, 0.3), 1.0, true)
			b.draw_line(m - Vector2(4.5, 0), m + Vector2(4.5, 0), UIKit.TEXT, 2.0, true)
