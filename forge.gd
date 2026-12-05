extends Control
# THE FORGE (2026-11-25). Rudy: "The merge menu area, I hate how it merges right now. It kind of does
# like a quick thing where it merges and it tells you what you have. ... you can click certain items,
# or whatever you want to merge, you can add as many as you can. And then there's an animation on the
# top, like a big box where the animation happens."
#
# One page, top to bottom: Back / FORGE / coins; THE FORGE (class ForgeBox below: Luna's forge machine
# (forge/*.png, tools/cut_forge.gd) across the page: the parts sit in its four sockets, a ball of energy
# lives in its mouth, its blank screen says what will come out); two
# tabs, Merge and Craft; THE SHELF (big square tiles, four across; it scrolls); ONE gold button.
#   MERGE: tap a part = one more in the forge (hold = many), tap its slot = one back. Three of a kind
#     make one of the next (Parts.MERGE / MERGE_COST); what does not fill a set stays in its slot and
#     goes back to the shelf afterwards.
#   CRAFT: tap a recipe (Materials.RECIPES), tap it again or plus / minus = how many; the slots show
#     what it takes as have / need, red when short.
# THE MOMENT: the button changes the save FIRST (Parts.merge / Materials.craft_many, Progress.write,
# then Progress.bump("merges") once per merge or craft, as the Workshop did) and only then plays what
# happened inside the forge box: the pictures fly from their slots into the chamber one after another,
# it spins up, a white flash and a shock ring, rays, and each thing made rises out large with its name
# and a count that runs up, then flies down to its tile on the shelf. A tap skips it. Leaving the page
# in the middle loses nothing, because nothing is waiting on the animation.
# The rules live in parts.gd and materials.gd; this page only asks them.
# Root metas read on open: "forge_tab" (0 Merge, 1 Craft), "forge_back" (the scene Back returns to).
# Capture hooks: _dbg_tab(i), _dbg_fill(), _dbg_recipe(id, n), _dbg_go(hold_at_second, recipe, n).

#
# THE PLAIN FORGE (2026-12-02, Rudy: "all I click is 'all in' because I don't understand anything ... merging and
# crafting need a complete overhaul. They need an introduction into what they do and how they work, where you
# get them from"; REVIEW-crafting-elements.md):
#   - ONE GOAL LINE under the tabs ("3 of the same part make 1 better part" / "Turn spare parts into what your
#     upgrades need"), with a "?" that plays the first-time guide again (Hints.tour "forge_merge" / "forge_craft",
#     played by itself the first time each tab opens), and on Craft an "Elements" button (ElementsChart).
#   - WHAT YOU NEED: a strip of have / need (Merge: the next building level, since build step 3 of 2026-12-04,
#     when Alloy, Cells and Cores left weapon prices; Craft: his next weapon level, his next hero level and his
#     next star), red when short; a tap on any of them says where it drops (Sources).
#   - MERGE KEEPS A RESERVE: "All in" (now "All spare") and the gold button merge only what is beyond what the
#     next RESERVE_LEVELS levels of the building to level next ask for (it used to merge every Alloy and Cell, the
#     Alloy the next levels needed too). The gold button says what it will do: "MERGE 12 INTO 4"; with the
#     forge empty it merges every spare set in one tap.
#   - CRAFT PICKS WHAT YOU NEED: the Craft tab opens on the recipe that makes what the strip is short of (an
#     essence: in his element), with a gold NEED tag on its tile; the essence recipe starts on his element.
#   - every tile has a small "i": where that item comes from (Sources.show).

const COIN := "coins"                        # a recipe's price sits in a forge slot like any ingredient
const ALL := "*all"                          # the shelf's last Merge tile: every SPARE set
const WHERE := "Alloy: every fight. Cells: tough enemies, boss stages. Cores: bosses."
const TILE_H := 112.0
const RESERVE_LEVELS := 5                    # merging keeps the parts of this many next building levels
const GOALS := ["3 of the same part make 1 better part", "Turn spare parts into what upgrades need"]

var d := {}                 # the save as last read
var _have := {}             # what he owns (Parts.read: parts and materials)
var _disp := {}             # what the shelf shows: it runs behind the save while the moment plays
var _pend := {}             # tile key -> how many of a landing are still ticking in
var _coins_shown := 0
var _tab := 0               # 0 Merge, 1 Craft
var _in := {}               # MERGE: what is in the forge {kind: n} ...
var _order: Array = []      # ... and the slot each kind sits in (its index)
var _recipe := ""           # CRAFT: the recipe picked ("" = none) ...
var _qty := 1               # ... how many of it ...
var _el := "ion"            # ... and the element, for the essence recipe
var _busy := false          # the moment is playing
var _made: Array = []       # the moment: what was made [{k, n, tile}]
var _back_to := "res://hub.tscn"

var _box: ForgeBox
var _coin_lbl: Label
var _tabs_slot: VBoxContainer
var _scroll: KineticScroll
var _grid: GridContainer
var _note: Label
var _tiles := {}            # key -> {btn, pic, name, count, badge, col}
var _go_btn: Button
var _go_title: Label
var _go_cost: HBoxContainer
var _minus: Button
var _plus: Button
var _clear: Button
var _fly_layer: Control
var _catch: Control = null
var _goal: Label            # the page's one goal, under the tabs
var _help: Button           # "?": the first-time guide again
var _el_btn: Button         # Craft: the Elements explainer
var _need_box: PanelContainer   # WHAT YOU NEED: have / need for the hero on duty
var _need_ids: Array = []   # what the strip is short of (Craft opens on the recipe that makes one)

# THE FORGE AS A TAB OF THE HEROES PAGE (Rudy's phone, 2026-12-04; gear.gd _refresh_forge). Set before it enters the
# tree: no Back, title, coins or wallpaper of its own (the Heroes page has them), no entrance (the page slides in),
# its guide, its pop-ups and its notes go on the Heroes page (`host`: this page sits in the sliding pager, which
# clips), its guide starts when the tab is shown (shown()), and `saved` tells the page the save changed.
# forge.tscn still opens it alone (embedded false): the tests and the old way in.
signal saved
var embedded := false
var host: Control = null

# hold a tile, a slot or plus / minus: it repeats, faster and faster, while the finger stays down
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
	if tr.has_meta("forge_tab"):
		_tab = clampi(int(tr.get_meta("forge_tab")), 0, 1)
		tr.remove_meta("forge_tab")
	if tr.has_meta("forge_back"):
		_back_to = String(tr.get_meta("forge_back"))
		tr.remove_meta("forge_back")
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if not embedded:   # (embedded: the Heroes page's own margins hold it)
		for m in ["margin_left", "margin_right"]:
			root.add_theme_constant_override(m, UIKit.SIDE)   # the house margins (size check 2026-12-03: was 12)
		root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
		root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	root.add_child(outer)
	# 1. Back, the title, the coins
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.custom_minimum_size = UIKit.BACK_SIZE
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
	top.visible = not embedded   # (embedded: Back and the wallet are the Heroes page's; the coin label is kept, unseen)
	# 2. the forge: everything happens in this box
	_box = ForgeBox.new()
	_box.slot_down.connect(_on_slot_down)
	_box.result_out.connect(_on_result_out)
	_box.left_out.connect(_on_left_out)
	_box.finished.connect(_end_moment)
	outer.add_child(_box)
	_fit_box()
	resized.connect(_fit_box)
	# "Clear": a small text button in the box's corner (plain words, no outline, so it stays out of the way)
	_clear = Button.new()
	_clear.text = "Clear"
	_clear.add_theme_font_size_override("font_size", 13)
	for stn in ["normal", "hover", "pressed", "disabled", "focus"]:
		_clear.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
	for cn in ["font_color", "font_hover_color"]:
		_clear.add_theme_color_override(cn, UIKit.SOFT)
	_clear.add_theme_color_override("font_pressed_color", UIKit.TEXT)
	_clear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_clear.offset_left = -68.0
	_clear.offset_right = -6.0
	_clear.offset_top = 4.0
	_clear.offset_bottom = 38.0
	_clear.pressed.connect(_clear_forge)
	UIKit.press_fx(_clear)
	_box.add_child(_clear)
	_box.resized.connect(_place_clear)
	# 3. Merge | Craft
	_tabs_slot = VBoxContainer.new()
	outer.add_child(_tabs_slot)
	# 3b. the goal of this tab in one line, "?" (the guide again), on Craft the Elements explainer
	var grow := HBoxContainer.new()
	grow.add_theme_constant_override("separation", 6)
	_goal = UIKit.label("", 13, UIKit.TEXT)
	_goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_goal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIKit.fit(_goal, 11)
	grow.add_child(_goal)
	_el_btn = UIKit.ghost_button("Elements", 12)
	_el_btn.custom_minimum_size = Vector2(0, 36)
	_el_btn.pressed.connect(func(): ElementsChart.show(_ui(), int(d.get("selected_stage", d.get("stage_unlocked", 1))), 1))
	grow.add_child(_el_btn)
	_help = UIKit.ghost_button("?", 15)
	_help.name = "ForgeHelp"
	_help.custom_minimum_size = Vector2(36, 36)
	_help.pressed.connect(func(): _guide(true))
	grow.add_child(_help)
	outer.add_child(grow)
	# 3c. what the hero on duty needs next: have / need
	_need_box = PanelContainer.new()
	_need_box.name = "ForgeNeed"
	var nsb := UIKit.box(Color(UIKit.CARD, 0.9), Color(1, 1, 1, 0.06), 14, 1)
	nsb.content_margin_left = 10
	nsb.content_margin_right = 10
	nsb.content_margin_top = 5
	nsb.content_margin_bottom = 5
	_need_box.add_theme_stylebox_override("panel", nsb)
	UIKit.surface(_need_box)
	outer.add_child(_need_box)
	# 4. the shelf
	_scroll = KineticScroll.new()   # the house list: a drag scrolls from anywhere, a tile still takes a tap
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(_scroll)
	_scroll.remember("forge/%d" % _tab)   # each tab comes back where it was, for the session
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 10)
	_scroll.set_content(sv)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	sv.add_child(_grid)
	_note = UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sv.add_child(_note)
	sv.move_child(_note, 0)   # above the shelf: the recipe's one line of what it is for is never cut off at the gold button
	# 5. the one gold button (Craft: minus and plus beside it)
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 8)
	_minus = _step_btn(false)
	_minus.button_down.connect(func():
		_qty_step(-1)
		_hold_start(_minus, func(): return _qty_step(-1)))
	bot.add_child(_minus)
	_go_btn = UIKit.gold_button("", 17)
	_go_btn.custom_minimum_size = Vector2(0, 54)
	_go_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	bot.add_child(_go_btn)
	_plus = _step_btn(true)
	_plus.button_down.connect(func():
		_qty_step(1)
		_hold_start(_plus, func(): return _qty_step(1)))
	bot.add_child(_plus)
	outer.add_child(bot)
	# what flies between the forge and the shelf rides above the page
	_fly_layer = Control.new()
	_fly_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fly_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fly_layer)
	_read()
	_el = Heroes.element_of(_duty())   # the essence recipe starts on the element of the hero on duty
	if _tab == 1:
		_pick_needed()
	_paint_tabs()
	_build_shelf()
	_paint()
	if embedded:
		return   # (no entrance: the page slides in; the guide waits for tab_shown())
	UIKit.enter(self)
	get_tree().create_timer(0.6).timeout.connect(_guide.bind(false))   # the first time: the guide of this tab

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

# (embedded) the save changed while the tab was away: the shelf, the strip and the button from the save again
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

# the forge box: Luna's machine across the page's width at its own shape (about 291 tall on a 480-wide
# phone, short or tall). Without her pictures: 300 tall, and some of the spare height of a tall screen.
func _fit_box() -> void:
	var vp := get_viewport_rect().size
	if embedded:   # (a tab: as wide as the Heroes page's column, out of the height its page is given)
		var w: float = size.x if size.x > 1.0 else vp.x - 2.0 * UIKit.SIDE
		var hh: float = size.y if size.y > 1.0 else vp.y
		var bh: float = _box.height_for(w, hh)
		if absf(_box.custom_minimum_size.y - bh) > 0.5:
			_box.custom_minimum_size = Vector2(0, bh)
		return
	_box.custom_minimum_size = Vector2(0, _box.height_for(maxf(size.x, vp.x) - 24.0, maxf(size.y, vp.y)))

# "Clear" sits in the plain corner Luna left at the machine's top right
func _place_clear() -> void:
	var r: Rect2 = _box.corner_rect()
	if r.size.x <= 0.0:
		return
	_clear.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_clear.position = r.position - Vector2(4.0, 2.0)
	_clear.size = r.size + Vector2(4.0, 8.0)   # a little more to touch than the corner itself

func _hold_start(b: BaseButton, step: Callable) -> void:
	_hold_btn = b
	_hold_step = step
	_hold_t = 0.38
	_hold_wait = 0.11
	_held = false

# ------------------------------------------------------------------ small helpers

# what he owns: the parts and materials, and the shards of the hero on duty (the "shards" recipe makes them)
func _holds() -> Dictionary:
	var have := Parts.read(d)
	var hh := Heroes.read(d)
	have[Materials.SHARDS] = Heroes.shards(hh, Heroes.selected(hh))
	return have

# ---- what the hero on duty needs next (the strip, the reserve merging keeps, the recipe Craft opens on)

# "Rook's", "Sparks'"
func _whose(hid: String) -> String:
	var n := String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) else "Your hero"
	return n + ("'" if n.ends_with("s") else "'s")

# (both read once per save read, _read: a hold on a tile repaints the page many times a second)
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

# MERGE WORKS FOR THE BASE (build step 3, 2026-12-04): Alloy, Cells and Cores left weapon prices, so Merge's
# strip, reserve and plan follow the building to level next: the lowest one on the base (not at max), else
# the lowest one built. {} when nothing is built. Read once per save read (_read).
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

# what merging keeps back: the Alloy and Cells of that building's next RESERVE_LEVELS levels
func _reserve() -> Dictionary:
	var w := _base_need(RESERVE_LEVELS)
	return {"alloy": int(w.get("alloy", 0)), "cell": int(w.get("cell", 0))}

# full sets of `k` beyond the reserve (what "All spare" and the gold button may merge)
func _spare_sets(k: String) -> int:
	if not Parts.MERGE.has(k):
		return 0
	return maxi(0, int(_disp.get(k, 0)) - int(_reserve().get(k, 0))) / Parts.MERGE_COST

# the strip's rows: [label, {id: need}]; Merge shows the parts of his next weapon level, Craft its materials
# and his next star's (essence, coils)
func _need_rows() -> Array:
	var rows: Array = []
	var hid := _duty()
	var who := _whose(hid)
	var lv := _weapon_lv()
	var mats := _weapon_need(1)   # (its own line only: no Alloy, Cells or Cores since 2026-12-04)
	if _tab == 0:
		if not _bt.is_empty():
			rows.append([_base_label(), _base_need(1)])
	elif lv >= GearData.MAX_LEVEL:
		pass
	elif not mats.is_empty():
		rows.append(["%s weapon Lv.%d" % [who, lv + 1], mats])
	if _tab == 1:
		var hh := Heroes.read(d)
		var hl := Heroes.level(hh, hid)
		var hp := Heroes.level_parts(hl) if hl < Heroes.MAX_LEVEL else {}
		if not hp.is_empty() and not Parts.has_all(_holds(), hp):   # his next hero level when it is short (the hero line, step 2): the Suit Patch recipe opens on it
			rows.append(["%s Lv.%d" % [String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) else "Hero", hl + 1], hp])
		if Heroes.tier(hh, hid) < Heroes.MAX_TIER:
			var sn: Dictionary = Heroes.star_need(hh, hid).get("mats", {})
			if not sn.is_empty():
				rows.append(["%s next star" % who, sn])
	return rows

# Craft: pick the recipe that makes something the strip is short of (an essence: in his element)
func _pick_needed() -> void:
	_need_ids = []
	for row in _need_rows():
		for k in row[1]:
			if int(_have.get(k, 0)) < int(row[1][k]):
				_need_ids.append(String(k))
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

# the need strip when nothing is short. Merge names the building and, when the machine keeps parts back for its
# later levels, says so (overnight UI review 2026-12-05: the old "next building level needs no parts" sat under "Keeps
# 30 Alloy for the Shield Generator's next levels" and the two read as opposite)
func _no_need_text() -> String:
	if _tab != 0:
		return "Nothing short right now. Recipes are for later levels."
	if _bt.is_empty():
		return "Merge spare parts for your base."
	return "%s needs no parts.%s" % [_base_label(), " Later levels do." if _keep_text() != "" else " Merge for later."]

# nothing short on Merge: the grey where-parts-drop line adds nothing (each part's "i" says where it drops)
func _need_empty() -> bool:
	var rows := _need_rows()
	return rows.is_empty() or (rows.size() == 1 and Dictionary(rows[0][1]).is_empty())

func _paint_need() -> void:
	for c in _need_box.get_children():
		_need_box.remove_child(c)
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	_need_box.add_child(v)
	var rows := _need_rows()
	if rows.is_empty() or (rows.size() == 1 and Dictionary(rows[0][1]).is_empty()):
		var l := UIKit.label(_no_need_text(), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		l.name = "NoNeed"
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		return
	for row in rows:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var nl := UIKit.label(String(row[0]), 12, UIKit.SOFT)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UIKit.fit(nl, 10)
		h.add_child(nl)
		for k in row[1]:
			var need := int(row[1][k])
			var have := int(_disp.get(k, 0))
			var short := have < need
			var chip := UIKit.iconed(_tex(String(k)), "%s/%s" % [UIKit.num(have), UIKit.num(need)], 12, Color(1.0, 0.45, 0.5) if short else UIKit.TEXT, 22.0)
			chip.name = "Need_" + String(k)
			chip.custom_minimum_size = Vector2(0, 44)   # (a finger's height: a tap says where it drops)
			Sources.tap(chip, String(k))
			h.add_child(chip)
		v.add_child(h)

# the first-time guide of this tab (Hints.tour); `again` = the "?" button
func _guide(again: bool) -> void:
	if not is_inside_tree() or _busy or (embedded and not is_visible_in_tree()):   # (embedded: only while its tab is on show)
		return
	var tgt := {"box": _box, "need": _need_box, "shelf": _grid, "go": _go_btn}
	Hints.tour(_ui(), "forge_merge" if _tab == 0 else "forge_craft", tgt, again)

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
	# never more in the forge than he owns
	for k in _order.duplicate():
		_in[k] = mini(int(_in.get(k, 0)), int(_have.get(k, 0)))
		if int(_in[k]) <= 0:
			_in.erase(k)
			_order.erase(k)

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

# "" when the picked recipe can be made `_qty` times, else why not (asked of the rules, on a copy)
func _why_not_craft() -> String:
	if _recipe == "":
		return "Pick a recipe"
	return Materials.craft_many(d.duplicate(true), Materials.recipe(_recipe), _el, _qty)

# ------------------------------------------------------------------ the tabs and the shelf

func _paint_tabs() -> void:
	for c in _tabs_slot.get_children():
		_tabs_slot.remove_child(c)
		c.queue_free()
	_tabs_slot.add_child(UIKit.sub_tabs(["Merge", "Craft"], _tab, func(i: int): _set_tab.call_deferred(i)))

func _set_tab(i: int) -> void:
	i = clampi(i, 0, 1)
	if _busy or i == _tab:
		return
	_tab = i
	_hold_btn = null
	_read()
	if _tab == 1:
		_pick_needed()
	_paint_tabs()
	_build_shelf()
	_scroll.remember("forge/%d" % _tab)
	_box.pulse()
	_paint()
	if Hints.tour_on(_ui()) != null:   # a guide of the other tab gives way to this one's
		Hints.tour_on(_ui()).queue_free()
		_ui().remove_meta("tour")
	get_tree().create_timer(0.4).timeout.connect(_guide.bind(false))

func _build_shelf() -> void:
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	_tiles = {}
	_pend = {}
	if _tab == 0:
		for k in Parts.ORDER:
			_tiles[k] = _tile(String(k))
			_tiles[k].pic.texture = _tex(String(k))
			_tiles[k].name.text = String(Parts.KINDS[k].name)
			_tiles[k]["col"] = _col(String(k))
		_tiles[ALL] = _tile(ALL)
		_tiles[ALL].name.text = "All spare"
		var ap: TextureRect = _tiles[ALL].pic
		ap.draw.connect(_draw_all_pic.bind(ap))
	else:
		for r in Materials.RECIPES:
			_tiles[String(r.id)] = _tile(String(r.id))   # its picture and name follow the element (_paint_tiles)
	# the new tiles fade in together (UIKit.reveal moves each child, and can read their places before
	# the grid has laid them out when the tab changes and the frame draws in the same breath)
	_grid.modulate.a = 0.0
	create_tween().tween_property(_grid, "modulate:a", 1.0, 0.2)

# one square of the shelf: a picture, a name, and how many he has on a pill in the corner
func _tile(key: String) -> Dictionary:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, TILE_H)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6.0
	v.offset_right = -6.0
	v.offset_top = 14.0
	v.offset_bottom = -7.0
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := TextureRect.new()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(pic)
	var nm := UIKit.label("", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	UIKit.fit(nm, 10)   # a long name steps its size down instead of touching the edge
	v.add_child(nm)
	b.add_child(v)
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.offset_right = -6.0
	badge.offset_top = 6.0
	var cnt := UIKit.title("", 12, Color(0.04, 0.07, 0.13), HORIZONTAL_ALIGNMENT_CENTER)
	badge.add_child(cnt)
	b.add_child(badge)
	# NEED (Craft): this recipe makes what the hero on duty is short of
	var need := PanelContainer.new()
	need.mouse_filter = Control.MOUSE_FILTER_IGNORE
	need.set_anchors_preset(Control.PRESET_TOP_LEFT)
	need.offset_left = 30.0
	need.offset_top = 7.0
	need.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.GOLD, 0.95), 8, Vector2(5, 0)))
	need.add_child(UIKit.title("NEED", 10, UIKit.GOLD_INK))
	need.visible = false
	b.add_child(need)
	# "i": where this comes from (Sources), a small round button in the corner; a tap on it is not a tap on the tile
	if key != ALL:
		var info := Button.new()
		info.name = "Info"
		info.text = "i"
		info.focus_mode = Control.FOCUS_NONE
		info.add_theme_font_override("font", UIKit.title_font())
		info.add_theme_font_size_override("font_size", 12)
		info.add_theme_color_override("font_color", UIKit.SOFT)
		var isb := UIKit.box(Color(0.02, 0.04, 0.09, 0.7), Color(1, 1, 1, 0.18), 11, 1)
		isb.set_content_margin_all(0)
		for stn in ["normal", "hover", "pressed"]:
			info.add_theme_stylebox_override(stn, isb)
		info.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		info.position = Vector2(4, 4)
		info.size = Vector2(22, 22)
		info.pressed.connect(func(): _where(key))
		# a finger needs more than 22 px: a clear button around it takes the tap too
		var pad := Button.new()
		pad.flat = true
		pad.focus_mode = Control.FOCUS_NONE
		pad.position = Vector2(-8, -8)   # 44 px for a finger, reaching out into the 8 px gutter: it covers no more of the tile (picture, NEED) than the old 36 px pad
		pad.size = Vector2(44, 44)
		for stn in ["normal", "hover", "pressed", "focus"]:
			pad.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
		pad.pressed.connect(func(): _where(key))
		b.add_child(pad)
		b.add_child(info)
	UIKit.press_fx(b)
	b.button_down.connect(func(): _hold_start(b, func(): return _tile_step(key)))
	b.pressed.connect(func():
		if _held:   # the hold already added: the release is not one more
			_held = false
			return
		_tile_step(key, true))
	_grid.add_child(b)
	return {"btn": b, "pic": pic, "name": nm, "count": cnt, "badge": badge, "col": UIKit.CYAN, "need": need}

# the "i" of a tile: where it comes from (a recipe: what it makes)
func _where(key: String) -> void:
	if _busy:
		return
	var id := key
	if _tab == 1:
		var r := Materials.recipe(key)
		if r.is_empty():
			return
		id = String(Materials.makes(r, _el).keys()[0])
	Sfx.play("tap", 0.9)
	Sources.show(_ui(), id)

# a tap (or one beat of a hold) on a shelf tile; false = it can do no more
func _tile_step(key: String, tap: bool = false) -> bool:
	if _tab == 1:
		return _pick(key, tap)
	if key == ALL:
		return _add_all() if tap else false
	return _add(key, tap)

func _tile_look(tl: Dictionary, col: Color, lit: bool, dim: bool, n_text: String, n_zero: bool) -> void:
	var b: Button = tl.btn
	var sb := UIKit.box(Color(UIKit.CARD, 0.94), Color(col, 0.95) if lit else Color(1, 1, 1, 0.05), 18, 2 if lit else 1)
	if lit:
		sb.bg_color = Color(0.04 + col.r * 0.1, 0.07 + col.g * 0.1, 0.12 + col.b * 0.1, 0.96)
	sb.set_content_margin_all(0)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, sb)
	(tl.pic as TextureRect).modulate = Color(0.45, 0.48, 0.6, 0.75) if dim else Color.WHITE
	(tl.name as Label).add_theme_color_override("font_color", UIKit.SOFT if dim else UIKit.TEXT)
	(tl.count as Label).text = n_text
	(tl.badge as PanelContainer).visible = n_text != ""
	(tl.badge as PanelContainer).add_theme_stylebox_override("panel", UIKit.pill(Color(0.42, 0.47, 0.58, 0.9) if n_zero else Color(col, 0.92), 8, Vector2(6, 0)))

# what a tile's corner says: what is left on the shelf, less what is still ticking in
func _tile_n(key: String, kind: String) -> int:
	var n := int(_disp.get(kind, 0)) - int(ceil(float(_pend.get(key, 0.0))))
	if _tab == 0:
		n -= int(_in.get(kind, 0))
	return maxi(n, 0)

func _paint_tiles() -> void:
	if _tab == 0:
		var spare := _spare_left()   # what "All spare" would still add
		for k in Parts.ORDER:
			if not _tiles.has(k):
				continue
			var left := _tile_n(String(k), String(k))
			_tile_look(_tiles[k], _col(String(k)), int(_in.get(k, 0)) > 0, left <= 0, "x%s" % UIKit.num(left), left <= 0)
		if _tiles.has(ALL):
			_tile_look(_tiles[ALL], UIKit.CYAN, false, spare <= 0, "", true)
		return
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
		_tile_look(tl, _col(pk), id == _recipe, not Materials.can_craft(d, r), "x%s" % UIKit.num(own), own <= 0)
		(tl.need as Control).visible = _recipe_needed(r)

# sets "All spare" would still put in: the spare sets of each part less what is in the forge already
func _spare_left() -> int:
	var n := 0
	for k in Parts.MERGE:
		n += maxi(0, _spare_sets(String(k)) - int(_in.get(k, 0)) / Parts.MERGE_COST)
	return n

# WHAT THE EMPTY FORGE'S GOLD BUTTON MERGES: {part: sets}. First what the NEXT building level is short of: Cores
# from the Cells that level does not need, then Cells from the Alloy it does not need ("MAKE 2 CORES"); else
# every spare set beyond the reserve; else nothing. `why` gets the words for the line under the machine.
func _plan(why: Array = []) -> Dictionary:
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

# put the plan in the forge (then the button merges it)
func _fill_plan(p: Dictionary) -> void:
	for k in Parts.ORDER:
		if not p.has(k):
			continue
		if not _in.has(k):
			if _order.size() >= ForgeBox.SLOTS:
				continue
			_order.append(k)
		_in[k] = int(p[k]) * Parts.MERGE_COST
		_box.punch(_order.find(k))
		_hop(String(k), true)

# the "All in" tile has no picture of its own: three small rings closing on one (drawn, not painted)
func _draw_all_pic(pic: TextureRect) -> void:
	var c := pic.size * 0.5
	var col := Color(UIKit.CYAN, 0.9)
	for i in 3:
		var a := -PI * 0.5 + TAU * i / 3.0
		var p := c + Vector2(cos(a), sin(a)) * 19.0
		pic.draw_arc(p, 7.0, 0.0, TAU, 20, col, 2.0, true)
		pic.draw_line(p - Vector2(cos(a), sin(a)) * 9.0, c + Vector2(cos(a), sin(a)) * 7.0, Color(col, 0.6), 1.5, true)
	pic.draw_circle(c, 6.0, col)

# ------------------------------------------------------------------ painting the page

func _paint() -> void:
	_paint_tiles()
	if not _busy:
		_paint_box()
	_paint_button()
	_coin_lbl.text = UIKit.num(_coins_shown)
	_goal.text = String(GOALS[_tab])
	_el_btn.visible = _tab == 1
	if not _busy:
		_paint_need()
	if _tab == 0:
		_note.text = " " if _need_empty() else WHERE   # (nothing short: no third grey line, the tiles' "i" say where)
	elif _recipe != "":
		_note.text = String(Materials.recipe(_recipe).get("desc", ""))
	else:
		_note.text = " "   # (the goal line above and the machine's screen already say it: no third telling)

# what the forge box holds and promises, from the page's state
func _paint_box() -> void:
	var slots: Array = []
	var ghosts: Array = []
	var units := 0
	if _tab == 0:
		for k in _order:
			var n := int(_in.get(k, 0))
			slots.append({"k": k, "tex": _tex(String(k)), "n": n, "need": -1, "col": _col(String(k)), "minus": true})
			var sets := n / Parts.MERGE_COST
			if sets > 0:
				var to := String(Parts.MERGE[k])
				ghosts.append({"k": to, "tex": _tex(to), "n": sets, "col": _col(to)})
			units += sets
	elif _recipe != "":
		var r := Materials.recipe(_recipe)
		for k in r.needs:
			slots.append({"k": k, "tex": _tex(String(k)), "n": int(_disp.get(k, 0)), "need": int(r.needs[k]) * _qty, "col": _col(String(k)), "minus": false})
		var cost := int(r.get("coins", 0)) * _qty
		if cost > 0:
			slots.append({"k": COIN, "tex": _tex(COIN), "n": _coins_shown, "need": cost, "col": UIKit.GOLD, "minus": false})
		var mk := Materials.makes(r, _el)
		var pk := String(mk.keys()[0])
		ghosts.append({"k": pk, "tex": _tex(pk), "n": int(mk[pk]) * _qty, "col": _col(pk)})
		units = _qty if _why_not_craft() == "" else 0
	_box.slots = slots.slice(0, ForgeBox.SLOTS)
	_box.ghosts = ghosts
	_box.tint = ghosts[0].col if not ghosts.is_empty() else UIKit.CYAN
	_box.charge = 0.0 if units <= 0 else clampf(0.45 + 0.07 * units, 0.0, 1.0)
	_box.set_foot(_foot_merge() if _tab == 0 else _foot_craft())
	_clear.visible = (not _order.is_empty()) if _tab == 0 else _recipe != ""

func _paint_button() -> void:
	var title := ""
	var cost := 0
	var can := false
	if _tab == 0:   # the button says what it will do: "MERGE 12 INTO 4"
		if _sets_in() > 0:
			var inn := {}
			for k in _order:
				if int(_in.get(k, 0)) >= Parts.MERGE_COST:
					inn[k] = int(_in.get(k, 0)) / Parts.MERGE_COST
			title = _go_words(inn)
			can = true
		elif _order.is_empty() and _plan_sets(_plan()) > 0:   # the forge is empty: what the next level is short of, else every spare set, in one tap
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
			title = why.to_upper()
	if _busy:   # the moment is playing: a tap anywhere jumps to its end
		title = "TAP TO SKIP"
		can = false
	_go_title.text = title
	_go_cost.visible = can and cost > 0
	(_go_cost.get_child(_go_cost.get_child_count() - 1) as Label).text = UIKit.num(cost)
	_go_btn.disabled = not can or _busy
	_minus.visible = _tab == 1
	_plus.visible = _tab == 1
	if _tab == 1:
		_minus.disabled = _busy or _recipe == "" or _qty <= 1
		_plus.disabled = _busy or _recipe == "" or _qty >= Materials.craft_max(d, Materials.recipe(_recipe), _el)
		_minus.queue_redraw()
		_plus.queue_redraw()
	if _busy:
		_clear.visible = false

# the Merge button's words for {part going in: sets}: what COMES OUT, named ("MAKE 3 CELLS", "MAKE 65 CELLS + 9 CORES");
# what goes in is named under the machine (_foot_merge chips)
func _go_words(sets: Dictionary) -> String:
	var bits: Array = []
	for k in Parts.ORDER:
		if int(sets.get(k, 0)) > 0 and Parts.MERGE.has(k):
			bits.append(_n_name(String(Parts.MERGE[k]), int(sets[k])).to_upper())
	if bits.is_empty():
		return "MERGE"
	return "MAKE " + " + ".join(bits)

# ---- the line under the chamber

func _foot_text(head: String, line: String) -> Control:
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 3)
	if head != "":
		v.add_child(UIKit.title(head, 15, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var l := UIKit.label(line, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(_box.foot_width(), 0)
	v.add_child(l)
	return v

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

# MERGE: "9 Alloy -> 3 Cells", one chip per kind in the forge
func _foot_merge() -> Control:
	if _order.is_empty():
		var keep := _keep_text()
		var short := _short_text()
		var why: Array = []
		var p := _plan(why)
		if _plan_sets(p) > 0:   # what the gold button will merge, named part by part, and why
			var n_in := {}
			var ord: Array = []
			for k in Parts.ORDER:
				if p.has(k):
					n_in[k] = int(p[k]) * Parts.MERGE_COST
					ord.append(k)
			var v := VBoxContainer.new()
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			v.add_theme_constant_override("separation", 4)
			v.add_child(_merge_chips(n_in, ord))
			var l := UIKit.label(String(why[0]), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(_box.foot_width(), 0)
			v.add_child(l)
			return v
		if short != "":   # a shortage merging cannot fill yet: what is missing and where it drops
			return _foot_text("", short)
		if _can_merge_any():
			return _foot_text("Nothing spare", keep + " Tap a part to merge it anyway.")
		return _foot_text("Nothing to merge yet", "Collect 3 of the same part. Fights drop them.")
	return _merge_chips(_in, _order)

# "9 Alloy -> 3 Cells" chips: one per kind of `n_in` ({part: how many go in}), in the order `ord`
func _merge_chips(n_in: Dictionary, ord: Array) -> Control:
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 6)
	flow.custom_minimum_size = Vector2(_box.foot_width(), 0)
	for k in ord:
		var n := int(n_in.get(k, 0))
		var sets := n / Parts.MERGE_COST
		var over := n - sets * Parts.MERGE_COST
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.9), 13, Vector2(10, 4)))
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

# CRAFT: "x3 Focus Lens", and for the essence the six elements to pick from
func _foot_craft() -> Control:
	if _recipe == "":
		return _foot_text("", "Pick a recipe below.")
	var r := Materials.recipe(_recipe)
	var mk := Materials.makes(r, _el)
	var pk := String(mk.keys()[0])
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1 if _box.corner_rect().size.x > 0.0 else 5)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	h.add_child(UIKit.title("x%d" % (int(mk[pk]) * _qty), 17, UIKit.TEXT))
	h.add_child(UIKit.title(Materials.name_of(pk), 17, _col(pk)))
	v.add_child(h)
	var left := Materials.daily_left(d, r)
	if left >= 0:   # a tier-1 recipe from Alloy (build step 3): how many more today
		var dl := UIKit.label("%d of %d left today" % [left, int(r.daily)] if left > 0 else "Back tomorrow", 11, UIKit.SOFT if left > 0 else Color(1.0, 0.45, 0.5), HORIZONTAL_ALIGNMENT_CENTER)
		dl.name = "DailyLeft"
		v.add_child(dl)
	if bool(r.get("pick", false)):
		var erow := HBoxContainer.new()
		erow.alignment = BoxContainer.ALIGNMENT_CENTER
		erow.add_theme_constant_override("separation", 6)
		for el in Heroes.ELEMENTS:
			var eb := Button.new()
			eb.custom_minimum_size = Vector2(46, 28 if _box.corner_rect().size.x > 0.0 else 32)   # the machine's screen is a little lower than the old strip
			eb.icon = UIKit.element_icon(String(el))
			eb.expand_icon = true
			eb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var on: bool = String(el) == _el
			var es := UIKit.pill(UIKit.CARD_HI if on else Color(UIKit.CARD, 0.6), 14, Vector2(6, 3))
			for st in ["normal", "hover", "pressed"]:
				eb.add_theme_stylebox_override(st, es)
			eb.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			eb.modulate = Color(1, 1, 1, 1.0 if on else 0.5)
			var elid := String(el)
			eb.pressed.connect(func(): _set_el(elid))
			UIKit.press_fx(eb)
			erow.add_child(eb)
		v.add_child(erow)
	return v

# ------------------------------------------------------------------ what a tap does

# MERGE: one more `k` into the forge. False when there is none left (or it cannot be merged).
func _add(k: String, tap: bool = true) -> bool:
	if _busy or _tab != 0:
		return false
	if not Parts.MERGE.has(k):
		if tap:
			Sfx.play("locked")
			_toast("%s is the top part. The Craft tab uses it." % String(Parts.kind(k).name))
		return false
	if int(_disp.get(k, 0)) - int(_in.get(k, 0)) <= 0:
		if tap:
			Sfx.play("locked")
		return false
	if not _in.has(k):
		if _order.size() >= ForgeBox.SLOTS:
			if tap:
				_toast("The forge is full. Merge or clear it first.")
			return false
		_order.append(k)
	_in[k] = int(_in.get(k, 0)) + 1
	Sfx.play_rising("gem", 0.035, 600, 16)
	_box.punch(_order.find(k))
	_hop(k, true)
	_paint()
	return true

# MERGE: every SPARE set in one tap (the Workshop's old "All"; since 2026-12-02 it keeps the reserve: _reserve)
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
			if _order.size() >= ForgeBox.SLOTS:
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

# "Keeps 99 Alloy and 18 Cells for Sparks's weapon."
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

# what the NEXT building level still lacks that merging cannot make yet, and where to get it ("" = nothing):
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

# MERGE: one `k` back to the shelf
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

# CRAFT: pick a recipe; the one already picked = one more of it
func _pick(id: String, tap: bool = true) -> bool:
	if _busy or _tab != 1 or Materials.recipe(id).is_empty():
		return false
	if _recipe != id:
		_recipe = id
		_qty = 1
		Sfx.play_rising("gem", 0.035, 600, 16)
		_box.pulse()
		_paint()
		return true
	return _qty_step(1, tap)

func _qty_step(dir: int, tap: bool = false) -> bool:
	if _busy or _tab != 1 or _recipe == "":
		return false
	var top := maxi(Materials.craft_max(d, Materials.recipe(_recipe), _el), 1)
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
	_qty = clampi(_qty, 1, maxi(Materials.craft_max(d, Materials.recipe(_recipe), _el), 1))
	_box.pulse()
	_paint()

# a picture hops between its shelf tile and its slot (a flourish: the counts have already changed)
func _hop(k: String, up: bool) -> void:
	var i := _order.find(k)
	if i < 0 or not _tiles.has(k) or _fly_layer.get_child_count() > 8:
		return
	var a := _tile_pos(k)
	var b := _at(_box, _box.slot_pos(i))
	if up:
		_fly(_tex(k), a, b, 46.0, 34.0, 0.16)
	else:
		_fly(_tex(k), b, a, 34.0, 46.0, 0.16)

func _tile_pos(key: String) -> Vector2:
	if not _tiles.has(key):
		return _at(_scroll, _scroll.size * 0.5)
	var b: Button = _tiles[key].btn
	var p := _at(b, Vector2(b.size.x * 0.5, b.size.y * 0.5 - 6.0))
	var top := _at(_scroll, Vector2.ZERO).y
	p.y = clampf(p.y, top + 16.0, top + maxf(_scroll.size.y - 16.0, 16.0))   # a tile scrolled out of sight: its edge of the shelf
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
	if not _tiles.has(key):
		return
	var b: Button = _tiles[key].btn
	b.pivot_offset = b.size * 0.5
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2(1.12, 1.12), 0.08)
	tw.tween_property(b, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ the button: the save first, then the moment

func _go() -> void:
	if _busy:
		return
	_hold_btn = null
	if _tab == 0:
		if _order.is_empty() and _plan_sets(_plan()) > 0:   # the empty forge's gold button: the plan (_plan), then merge
			_fill_plan(_plan())
		_go_merge()
	else:
		_go_craft()

func _go_merge() -> void:
	d = Progress.read()
	var before := Parts.read(d)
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
			results.append({"k": to, "n": made, "tile": to})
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
	# the shelf runs behind the save: a tile's number moves when its picture lands on it
	for p in plan:
		_disp[p.k] = int(before.get(p.k, 0)) - int(p.used)
		_in[p.k] = int(p.left)
	_start_moment(feeds, results, lefts)

func _go_craft() -> void:
	if _recipe == "":
		return
	d = Progress.read()
	var r := Materials.recipe(_recipe)
	var before := _holds()   # (with the shards of the hero on duty: the Hero Shards tile counts up from what he had, not from 0)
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
	var coins1 := int(d.get("coins", 0))
	var mk := Materials.makes(r, _el)
	var pk := String(mk.keys()[0])
	# the forge slots as they stand (what it takes, the coins last), and how far each one falls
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
	_start_moment(feeds, [{"k": pk, "n": int(mk[pk]) * _qty, "tile": _recipe}], [])

func _start_moment(feeds: Array, results: Array, lefts: Array) -> void:
	_busy = true
	_made = results
	for s in _box.slots:
		s["minus"] = false
	_paint_tiles()
	_paint_button()
	# a tap anywhere skips to the end
	_catch = Control.new()
	_catch.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catch.mouse_filter = Control.MOUSE_FILTER_STOP
	_catch.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			_box.skip())
	add_child(_catch)
	var show: Array = []
	for r in results:
		show.append({"tex": _tex(String(r.k)), "name": String(Parts.kind(String(r.k)).name), "n": int(r.n), "col": _col(String(r.k))})
	_box.play(feeds, show, lefts)

# a thing that was made leaves the chamber for its tile; the tile's number runs up as it lands
func _on_result_out(i: int) -> void:
	if i >= _made.size():
		return
	var r: Dictionary = _made[i]
	var key := String(r.tile)
	var kind := String(r.k)
	var n := int(r.n)
	var tick := func(v: float):
		_pend[key] = v
		_paint_tiles()
	var land := func():
		_disp[kind] = int(_disp.get(kind, 0)) + n
		_pend[key] = float(n)
		Sfx.play("claim")
		_pop_tile(key)
		create_tween().tween_method(tick, float(n), 0.0, 0.35)
	_fly(_tex(kind), _at(_box, _box.result_pos()), _tile_pos(key), 108.0, 46.0, 0.34, land)

# what did not fill a set goes back to the shelf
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
	_paint()

# ------------------------------------------------------------------ capture hooks (tools/dev/capture.gd CAP_CALL)

func _dbg_tab(i = 0) -> void:
	_set_tab(int(i))

# the first-time guide of tab `tab` at its step `step` (0 = the first)
func _dbg_guide(tab = 0, step = 0) -> void:
	if int(tab) != _tab:
		_set_tab(int(tab))
	if Hints.tour_on(_ui()) != null:
		Hints.tour_on(_ui()).free()
		_ui().remove_meta("tour")
	_guide(true)
	await Hints.dbg_advance(_ui(), int(step))

# Merge: 10 Alloy and 6 Cells (or what he has); Craft: the Prime Coil recipe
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
	for i in int(n) - 1:
		_qty += 1   # past what he can pay, on purpose: the red numbers are what a capture wants to see
	_paint()

# press the button (filling the forge first when it is empty). `at`: a number holds the moment at
# that second ("" = let it run); `id`, `n`: craft that recipe that many times instead of merging
func _dbg_go(at = "", id = "", n = 1) -> void:
	if String(id) != "":
		_dbg_recipe(id, n)
	elif (_tab == 0 and _order.is_empty()) or (_tab == 1 and _recipe == ""):
		_dbg_fill()
	if String(at) != "":
		_box.freeze = float(String(at))
	_go()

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
	const RED := Color(1.0, 0.55, 0.55)
	const FLY_T := 0.26          # a picture's flight from its slot into the chamber
	const FLY_MAX := 8           # 99 Alloy do not fly one by one: at most this many pictures a slot
	const FLASH_AT := 1.2        # the flash comes no sooner than this
	const SHOW_T := 0.62         # a result stands this long before it leaves for the shelf
	const NEXT_T := 0.66         # ... and the next one rises this long after it
	const END_T := 0.4           # the last flight down

	var slots: Array = []        # [{k, tex, n, need (-1 = a plain count), col, minus}], at most SLOTS
	var ghosts: Array = []       # what would come out now: [{tex, n, col}]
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
		if _new:
			return clampf(w * M_CROP.size.y / M_CROP.size.x, 200.0, maxf(h * 0.42, 200.0))
		return clampf(h * 0.36, BOX_H, BOX_H_MAX)

	# where the machine's picture lies in the box (as wide as the box, or as tall, at its own shape) ...
	func _mrect() -> Rect2:
		var asp := M_CROP.size.x / M_CROP.size.y
		var w := minf(size.x, size.y * asp)
		return Rect2((size.x - w) * 0.5, (size.y - w / asp) * 0.5, w, w / asp)

	func _ms() -> float:   # ... screen pixels for one of her pixels ...
		return _mrect().size.x / M_CROP.size.x

	func _mp(p: Vector2) -> Vector2:   # ... and a point of her picture, in the box
		return _mrect().position + (p - M_CROP.position) * _ms()

	func _mr(r: Rect2) -> Rect2:
		return Rect2(_mp(r.position), r.size * _ms())

	# the plain corner of the machine for a small word of the page (no size without the machine)
	func corner_rect() -> Rect2:
		return _mr(M_CORNER) if _new else Rect2()

	func _init() -> void:
		_load_machine()
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_card = UIKit.glass(22.0)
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
		for i in SLOTS:
			var b := Button.new()
			b.size = SLOT_BOX
			for stn in ["normal", "hover", "pressed", "disabled", "focus"]:
				b.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
			b.draw.connect(_draw_slot.bind(b, i))
			b.button_down.connect(func(): slot_down.emit(i))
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

	func _layout() -> void:
		_stage.size = size
		for c in [_back, _glow, _front, _wash]:
			(c as Control).size = size
		for i in _btns.size():
			(_btns[i] as Button).position = slot_pos(i) - SLOT_AT
			(_btns[i] as Button).pivot_offset = SLOT_AT
		var fr := Rect2(12.0, size.y - FOOT_H - FOOT_PAD, maxf(size.x - 24.0, 10.0), FOOT_H)
		if _new:   # the words sit inside the machine's blank screen
			fr = _mr(M_SCREEN)
		for f in [foot, _res]:
			(f as Control).position = fr.position
			(f as Control).size = fr.size

	# 1.0 in a 300-tall box, up to 1.3 in a taller one: the chamber and the slots grow with the box
	# (the machine: 1.0 when its mouth is as wide on screen as the old chamber's was, 128 px)
	func _k() -> float:
		if _new:
			return maxf(M_MOUTH_D * _ms() / 128.0, 0.3)
		return clampf((size.y - FOOT_H - FOOT_PAD) / 232.0, 1.0, 1.3)

	func chamber_px() -> float:
		return 232.0 * _k()

	func slot_r() -> float:
		if _new:
			return M_SOCKET_D * 0.5 * _ms()
		return 28.0 * minf(_k(), 1.15)

	func centre() -> Vector2:
		if _new:
			return _mp(M_MOUTH)
		return Vector2(size.x * 0.5, (size.y - FOOT_H - FOOT_PAD) * 0.5 + 6.0)

	func slot_pos(i: int) -> Vector2:
		if _new:
			return _mp(M_SOCKETS[clampi(i, 0, SLOTS - 1)])
		var o: Vector2 = SLOT_OFF[clampi(i, 0, SLOTS - 1)]
		return centre() + Vector2(o.x, o.y * _k())

	func slot_btn(i: int) -> Button:
		return _btns[clampi(i, 0, SLOTS - 1)]

	func result_pos() -> Vector2:
		return centre() + Vector2(0, 0 if _new else -6)

	func foot_width() -> float:
		if _new:
			return maxf(M_SCREEN.size.x * _ms() - 10.0, 200.0) if size.x > 0.0 else 430.0
		return maxf(size.x - 24.0, 200.0) if size.x > 0.0 else 432.0

	# the page's line under the chamber (one Control; the last one is let go)
	func set_foot(c: Control) -> void:
		for old in foot.get_children():
			foot.remove_child(old)
			old.queue_free()
		if c != null:
			foot.add_child(c)

	func punch(i: int) -> void:   # one more went into slot i
		if i >= 0 and i < SLOTS:
			_punch[i] = 1.0
		_kick = maxf(_kick, 0.5)

	func pulse() -> void:
		_kick = 1.0

	# ---- the moment
	# feeds: [{slot, n = how many go in (their pictures fly), drop = how far the slot's number falls}]
	# results: [{tex, name, n, col}], shown one after another; lefts: slots whose leftovers go back
	func play(feeds: Array, results: Array, lefts: Array) -> void:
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
			_fly[i]["t0"] = 0.06 + gap * i
		_t_flash = maxf(FLASH_AT, 0.06 + gap * maxi(_fly.size() - 1, 0) + FLY_T + 0.22)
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

	func _process(delta: float) -> void:
		if not playing and not is_visible_in_tree():
			set_process(false)
			return
		t += delta
		for i in SLOTS:
			_punch[i] = maxf(0.0, float(_punch[i]) - delta * 5.0)
		_kick = maxf(0.0, _kick - delta * 3.5)
		if playing:
			_advance(delta)
		else:
			_heat = lerpf(_heat, charge * 0.42, minf(1.0, delta * 5.0))
			_idle_a = minf(1.0, _idle_a + delta * 2.5)
			_ghost_a = minf(1.0, _ghost_a + delta * 4.0)
			if Perf.lite() and Engine.get_process_frames() % 3 != 0:
				return   # battery saver: at rest the forge redraws a few times a second less
		_spin_ring += delta * (0.3 + 5.0 * _heat)
		_spin_swirl -= delta * (0.45 + 13.0 * _heat * _heat)
		_core_f = fposmod(_core_f + delta * (9.0 + 14.0 * _heat), float(CORE_N))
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
		if _new:
			return   # the machine is the box
		_card.border_color = Color(tint, 0.14 + 0.5 * _heat)
		draw_style_box(_card, Rect2(Vector2.ZERO, size))

	# under the light: a pool of colour, the feed lines, the chamber (solid), breathing
	func _draw_back() -> void:
		if _new:
			_back.draw_texture_rect(_m_tex, _mrect(), false)   # her machine, as she painted it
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
		_glow.draw_texture_rect(_m_light, _mrect(), false, Color(col, minf(la, 1.0)))
		if la > 1.0:
			_glow.draw_texture_rect(_m_light, _mrect(), false, Color(col, minf(la - 1.0, 1.0)))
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
			if _new:   # straight down its pipe into the mouth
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

	# the white flash over the whole box
	func _draw_wash() -> void:
		if not playing or st < _t_flash:
			return
		var f := (st - _t_flash) / 0.26
		if f < 1.0:
			if _new:   # the machine's own shape, white
				_wash.draw_texture_rect(_m_mask, _mrect(), false, Color(1, 1, 1, 0.8 * (1.0 - f) * (1.0 - f)))
				return
			_wash_sb.bg_color = Color(1, 1, 1, 0.85 * (1.0 - f) * (1.0 - f))
			_wash.draw_style_box(_wash_sb, Rect2(Vector2.ZERO, size))   # the card's own rounded shape

	# a slot: a dim ring when empty; filled, the picture in a ring of its colour and its count on a pill
	func _draw_slot(b: Button, i: int) -> void:
		var c := SLOT_AT
		var r := slot_r()
		var s: Dictionary = slots[i] if i < slots.size() else {}
		var n := int(s.get("n", 0))
		var need := int(s.get("need", -1))
		var filled: bool = not s.is_empty() and (n > 0 or need >= 0)
		b.mouse_filter = Control.MOUSE_FILTER_STOP if (filled and bool(s.get("minus", false)) and not playing) else Control.MOUSE_FILTER_IGNORE
		if not filled:
			if not _new:   # the machine's socket is its own empty ring
				b.draw_circle(c, r, Color(0.0, 0.0, 0.0, 0.22))
				b.draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.14), 1.5, true)
			return
		var col: Color = s.get("col", tint)
		var short: bool = need >= 0 and n < need and not playing
		if _new:   # the part lies in her socket; a thin ring of its colour (red when short) round the hole
			b.draw_arc(c, r + 1.0, 0.0, TAU, 48, RED if short else Color(col, 0.85), 1.5, true)
			_put(b, s.get("tex"), c, r * 2.1 * (1.0 + 0.25 * float(_punch[i])), Color.WHITE)
		else:
			b.draw_circle(c, r, Color(0.025, 0.045, 0.09, 0.96))
			b.draw_arc(c, r, 0.0, TAU, 48, RED if short else Color(col, 0.9), 2.0, true)
			_put(b, s.get("tex"), c, r * 1.4 * (1.0 + 0.25 * float(_punch[i])), Color.WHITE)
		var txt := ("x%s" % UIKit.num(n)) if need < 0 else "%s/%s" % [UIKit.num(n), UIKit.num(need)]
		var f := UIKit.title_font()
		var pw := maxf(f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0, 36.0)
		var pr := Rect2(c.x - pw * 0.5, c.y + r + (4.0 if _new else -8.0), pw, 20.0)
		b.draw_style_box(_pill, pr)
		b.draw_string(f, Vector2(pr.position.x, pr.position.y + 14.5), txt, HORIZONTAL_ALIGNMENT_CENTER, pw, 12, RED if short else UIKit.TEXT)
		if bool(s.get("minus", false)) and not playing:   # the small minus: a tap takes one back
			var m := c + Vector2(r * 0.75, -r * 0.75)
			if _new:
				m = c + Vector2(r + 6.0, -r - 6.0)
			b.draw_circle(m, 10.0, Color(0.14, 0.2, 0.31))
			b.draw_arc(m, 10.0, 0.0, TAU, 24, Color(1, 1, 1, 0.3), 1.0, true)
			b.draw_line(m - Vector2(4.5, 0), m + Vector2(4.5, 0), UIKit.TEXT, 2.0, true)
