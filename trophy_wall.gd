extends Control
# THE TROPHY WALL (TROPHY-WALL-PLAN.md, approved 4 Dec; built as a real screen 9 Dec, DESIGN-DECISIONS N1; REVIEW-trophy.md).
# A lit room, purely for show: NOTHING here pays, grants or unlocks anything. Opened from the Home profile sheet
# ("Trophies"); Back (and the phone's Back) return to Home.
# Top to bottom:
#   - the header: Back, the title, "Wall 42%" with a small fill bar (tiers reached of the tiers that are open);
#   - THE ROOM (the page's star): the spotlight plinth under a beam with the trophy you chose (else your highest),
#     flanked by the six planet-boss plaques (Luna's plaque, the boss in its round window once she is beaten);
#   - the shelf chips: Battle, Long Haul, Skill, Modes, Secrets (sub-tabs, never a long scroll);
#   - the shelf: rows of three plinths on a lit board. An earned trophy stands on its tier's metal plinth (bronze,
#     silver, gold); one not earned yet is the dark outline of its own shape on the unlit plinth; a secret is a
#     blank "?" until found. Under each: its name, three tier pips (filled = reached) and a thin bar to the next tier.
#   - a tap on a trophy opens the house sheet: the trophy on its plinth, what it counts, each tier with its number
#     and the day it was reached (when the save knows), the bar to the next one, and "Put in the spotlight".
# Luna's art is only keyed, scaled, tinted and placed (tools/cut_trophies.gd -> trophies/). The room, the boards, the
# outlines and the light are menu work in code, as the plan says.
# What counts as earned, the table and the save's block: trophies.gd (Trophies).
class_name TrophyWall

const DIR := "res://trophies/"
const TIER_COLS := [Color(0.80, 0.53, 0.33), Color(0.78, 0.83, 0.89), UIKit.T_GOLD, Color(0.55, 0.75, 0.95)]

static func pic(id: String) -> Texture2D:
	var p := DIR + "trophy_%s.png" % id
	return load(p) as Texture2D if ResourceLoader.exists(p) else null

static func art(name: String) -> Texture2D:
	var p := DIR + name + ".png"
	return load(p) as Texture2D if ResourceLoader.exists(p) else null

# a number as the wall says it (hours keep one decimal under ten)
static func num_text(id: String, v: float) -> String:
	if id == "t_time" and v < 10.0:
		return "%.1f" % v
	return UIKit.num(int(v))

# a tier's number as its line says it: a round goal reads "30k", never "30.0k" (review rv_trophy)
static func goal_text(n: int) -> String:
	if n >= 10000 and n < 1000000 and n % 1000 == 0:
		return "%dk" % (n / 1000)
	return UIKit.num(n)

# what one tier asks, in words: a goal of one has its own line where the table gives it ("Beat a planet boss",
# never "Beat 1 planet bosses"; review rv_trophy)
static func want_text(t: Dictionary, n: int) -> String:
	if n == 1 and t.has("one"):
		return String(t.one)
	return String(t.text) % goal_text(n)

# the dark outline of a picture's own shape (the "not earned yet" trophy): Luna's alpha, one quiet tint
static var _shade := {}
static func outline(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var k := tex.resource_path
	if _shade.has(k):
		return _shade[k] as Texture2D
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	var c := UIKit.T_PANEL * 0.25 + UIKit.T_BORDER * 0.75   # a shade over the wall: there, never loud (review rv_trophy: a little firmer, it was lost on the sheet's own panel)
	for i in img.get_width() * img.get_height():
		d[i * 4] = int(c.r * 255.0)
		d[i * 4 + 1] = int(c.g * 255.0)
		d[i * 4 + 2] = int(c.b * 255.0)
	var out := ImageTexture.create_from_image(Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d))
	_shade[k] = out
	return out

# ================================================================================================== the page

const ROOM_MIN := 230.0
const ROOM_MAX := 350.0
const FOOT := 44.0            # the front of a shelf board: a trophy's name, pips and bar
const PLAQUE := Vector2(108, 60)

var _save: Dictionary = {}
var _st: Dictionary = {}
var _shelf := 0
var _shelf_box: VBoxContainer
var _room: PanelContainer
var _wall: HBoxContainer
var _sheet: Control = null

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)
	_save = Progress.read()
	var first := not _save.has(Trophies.KEY) or Dictionary(Trophies.block(_save).seen).is_empty()
	var changed := Trophies.sync(_save)
	_st = Trophies.states(_save)
	if first:   # "Your wall so far": an old save's tiers arrive in one sweep, then all count as seen
		var tw := Trophies.block(_save)
		for id in _st:
			tw.seen[id] = int(_st[id].tier)
		tw.seen["_open"] = 1
		_save[Trophies.KEY] = tw
		changed = true
		_st = Trophies.states(_save)
	if changed:
		Progress.write(_save)
	if get_tree().root.has_meta("trophy_shelf"):   # (a test or a caller may open on a shelf)
		_shelf = clampi(int(get_tree().root.get_meta("trophy_shelf")), 0, Trophies.SHELVES.size() - 1)
		get_tree().root.remove_meta("trophy_shelf")
	_build()
	UIKit.enter(self)

func _back() -> void:
	UIKit.go(self, "res://hub.tscn")

# the phone's Back (AppGuard.go_back): the open sheet first, then Home
func phone_back() -> void:
	if _sheet != null and is_instance_valid(_sheet) and not _sheet.has_meta("closing"):
		UIKit.close_sheet(_sheet)
		_sheet = null
		return
	_back()

func _build() -> void:
	var root := MarginContainer.new()
	root.name = "Page"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	root.add_child(page)
	_wall = HBoxContainer.new()
	_wall.name = "WallMeter"
	_wall.add_theme_constant_override("separation", 8)
	_wall.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	page.add_child(UIKit.page_header("Trophies", _back, _wall))
	_room = PanelContainer.new()
	_room.name = "Room"
	_room.add_theme_stylebox_override("panel", UIStates.glass(18.0))
	var vh := get_viewport_rect().size.y
	_room.custom_minimum_size = Vector2(0, clampf(ROOM_MIN + (vh - 800.0) * 0.4, ROOM_MIN, ROOM_MAX))   # a tall phone gives the spotlight more room
	page.add_child(_room)
	var tabs := UIKit.sub_tabs(Trophies.SHELVES, _shelf, _pick_shelf)
	tabs.name = "Shelves"
	page.add_child(tabs)
	_shelf_box = VBoxContainer.new()
	_shelf_box.name = "Shelf"
	_shelf_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shelf_box.add_theme_constant_override("separation", 8)
	var wall := PanelContainer.new()   # the back wall the shelves hang on (calm matte glass, as the room above)
	wall.name = "ShelfWall"
	wall.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var wsb := UIStates.glass(18.0)
	wsb.content_margin_left = 8
	wsb.content_margin_right = 8
	wsb.content_margin_top = 6
	wsb.content_margin_bottom = 10
	wall.add_theme_stylebox_override("panel", wsb)
	wall.add_child(_shelf_box)
	page.add_child(wall)
	_fill_meter()
	_fill_room()
	_fill_shelf()
	UIKit.reveal(_shelf_box, 0.05)

func _fill_meter() -> void:
	UIKit.clear(_wall)
	var pc := Trophies.percent(_save)
	var share := float(pc[0]) / maxf(float(pc[1]), 1.0)
	var bar := ProgressBar.new()
	bar.name = "WallBar"
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = share
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(72, 6)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", UIKit.pill(UIKit.T_TRACK, 3, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.T_TEXT2, 3, Vector2.ZERO))
	_wall.add_child(bar)
	UIKit.glide_bar(bar)
	var l := UIKit.title("Wall %d%%" % roundi(share * 100.0), 15, UIKit.TEXT)
	l.name = "WallText"
	_wall.add_child(l)

# ---------------------------------------------------------------- the room: plaques, the spotlight, plaques
func _fill_room() -> void:
	UIKit.clear(_room)
	var m := MarginContainer.new()
	for side in ["margin_left", "margin_right"]:
		m.add_theme_constant_override(side, 10)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 8)
	_room.add_child(m)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	m.add_child(row)
	var bs := Trophies.bosses(_save)
	var cols: Array = [VBoxContainer.new(), VBoxContainer.new()]
	for i in 2:
		var col: VBoxContainer = cols[i]
		col.name = "Plaques%d" % i
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 4)
	for i in bs.size():
		var pl := Plaque.new()
		pl.name = "Plaque%d" % i
		pl.boss = bs[i]
		pl.custom_minimum_size = PLAQUE
		pl.pressed.connect(_plaque_sheet.bind(bs[i]))
		(cols[0 if i < 3 else 1] as VBoxContainer).add_child(pl)
	var spot_id := Trophies.spotlight(_save, _st)
	var stage := SpotStage.new()
	stage.name = "Spotlight"
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.lit = spot_id != ""
	var stand := Stand.new()
	stand.name = "SpotStand"
	stand.spot = true
	stand.plinth = art("plinth_spotlight")
	if spot_id != "":
		var s: Dictionary = _st[spot_id]
		stand.tex = pic(spot_id)
		stand.lit = true
		stand.caption = String(s.def.name)
		stand.sub = "Secret" if Trophies.is_secret(s.def) else String(Trophies.TIER_NAMES[int(s.tier) - 1])
		stand.pressed.connect(_trophy_sheet.bind(spot_id))
	else:
		stand.caption = "Spotlight"
		stand.sub = "Earn a trophy to light it"
		stand.disabled = true
	stand.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.add_child(stand)
	row.add_child(cols[0])
	row.add_child(stage)
	row.add_child(cols[1])

# ---------------------------------------------------------------- one shelf: rows of three on a lit board
func _pick_shelf(i: int) -> void:
	if i == _shelf:
		return
	var dir := 1 if i > _shelf else -1
	_shelf = i
	_fill_shelf()
	UIKit.slide_in(_shelf_box, dir)

func _fill_shelf() -> void:
	UIKit.clear(_shelf_box)
	var list := Trophies.shelf_list(_shelf)
	var left := 0
	for t in list:
		if Trophies.is_secret(t) and int(_st[String(t.id)].tier) == 0:
			left += 1
	var n_rows := 2
	for r in n_rows:
		var board := Board.new()
		board.name = "Board%d" % r
		board.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var h := HBoxContainer.new()
		h.set_anchors_preset(Control.PRESET_FULL_RECT)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 6)
		board.add_child(h)
		var n := clampi(list.size() - r * 3, 0, 3)
		# every plinth keeps a third of the board: a short row stands centred between two spacers
		if n > 0 and n < 3:
			h.add_child(_gap(float(3 - n)))
		for c in n:
			var stand := _stand_for(list[r * 3 + c])
			stand.size_flags_stretch_ratio = 2.0
			h.add_child(stand)
		if n > 0 and n < 3:
			h.add_child(_gap(float(3 - n)))
		_shelf_box.add_child(board)
		if n == 0:   # a shelf with one row of trophies keeps its second board, bare, with what is still to come
			board.bare = true
			var later := 0
			for t in Trophies.TROPHIES:
				if int(t.shelf) == _shelf and bool((t as Dictionary).get("wait", false)) and not Trophies.is_secret(t):
					later += 1
			if later > 0:
				var note := UIKit.label("%d more arrive in a later update" % later, 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
				note.name = "Later"
				note.set_anchors_preset(Control.PRESET_FULL_RECT)
				note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				board.add_child(note)
	if _shelf == 4:
		var txt := "Every secret found" if left == 0 else ("1 secret left" if left == 1 else "%d secrets left" % left)
		var l := UIKit.label(txt, 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		l.name = "SecretsLeft"
		_shelf_box.add_child(l)

func _gap(ratio: float) -> Control:
	var sp := Control.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.size_flags_stretch_ratio = ratio
	return sp

func _stand_for(t: Dictionary) -> Stand:
	var id := String(t.id)
	var s: Dictionary = _st[id]
	var tier := int(s.tier)
	var st := Stand.new()
	st.name = "Trophy_" + id
	st.custom_minimum_size = Vector2(0, 150)   # (no width of its own: three share a board equally, and a short row keeps the same thirds)
	st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st.size_flags_vertical = Control.SIZE_EXPAND_FILL
	st.plinth = art(Trophies.plinth_of(t, tier))
	st.lit = tier > 0
	st.tier = tier
	st.tier_n = 0 if Trophies.is_secret(t) else Array(s.tiers).size()
	if Trophies.is_secret(t) and tier == 0:
		st.hidden_secret = true
		st.caption = "Secret"
	else:
		st.tex = pic(id) if tier > 0 else outline(pic(id))
		st.caption = String(t.name)
		var ts: Array = s.tiers
		if tier < ts.size():
			var lo := 0.0 if tier == 0 else float(ts[tier - 1])
			st.frac = clampf((float(s.value) - lo) / maxf(float(ts[tier]) - lo, 1.0), 0.0, 1.0)
	st.fresh = tier > int(s.seen)
	st.pressed.connect(_trophy_sheet.bind(id))
	return st

# ---------------------------------------------------------------- the sheets
func _mark_seen(id: String) -> void:
	if not _st.has(id) or int(_st[id].tier) <= int(_st[id].seen):
		return
	_save = Progress.read()
	var tw := Trophies.block(_save)
	tw.seen[id] = int(_st[id].tier)
	_save[Trophies.KEY] = tw
	Progress.write(_save)
	_st[id]["seen"] = int(_st[id].tier)
	var stand := _shelf_box.find_child("Trophy_" + id, true, false) as Stand
	if stand != null:
		stand.fresh = false
		stand.refresh()

func _trophy_sheet(id: String) -> void:
	if not _st.has(id):
		return
	var s: Dictionary = _st[id]
	var t: Dictionary = s.def
	var tier := int(s.tier)
	var ts: Array = s.tiers
	var o := {"on_close": func() -> void: _sheet = null}
	if Trophies.is_secret(t):
		if tier > 0:
			o["kicker"] = "Secret"
			o["title"] = String(t.name)
			o["sub"] = String(t.did)
			var ds: Array = s.dates
			o["rows"] = [[null, "Found", Trophies.date_text(int(ds[0]) if not ds.is_empty() else 0)]]
		else:
			var left := 0
			for q in Trophies.shelf_list(4):
				left += 1 if int(_st[String(q.id)].tier) == 0 else 0
			o["title"] = "Secret"
			o["sub"] = "Found by playing, not by looking."
			o["lines"] = ["1 secret left" if left == 1 else "%d secrets left" % left]
	else:
		o["kicker"] = String(Trophies.TIER_NAMES[tier - 1]) if tier > 0 else "Not earned yet"
		o["title"] = String(t.name)
		var rows: Array = []
		var ds2: Array = s.dates
		for i in ts.size():
			var want := want_text(t, int(ts[i]))
			var right := ""
			if i < tier:
				right = Trophies.date_text(int(ds2[i]) if i < ds2.size() else 0)
			elif i == tier:
				right = "%s / %s" % [num_text(id, float(s.value)), goal_text(int(ts[i]))]
			rows.append([art(String(Trophies.PLINTHS[i + 1])), "%s  ·  %s" % [String(Trophies.TIER_NAMES[i]), want], right])
		o["rows"] = rows
		if tier < ts.size():
			var lo := 0.0 if tier == 0 else float(ts[tier - 1])
			o["bar"] = [float(s.value) - lo, float(ts[tier]) - lo, UIStates.to_go(ceili(float(ts[tier]) - float(s.value))) if id != "t_time" else ""]
		else:
			o["sub"] = "Every tier reached"
	if tier > 0 and Trophies.spotlight(_save, _st) != id:
		o["more"] = [["Put in the spotlight", _spot.bind(id)]]
	var r := UIKit.sheet(self, o)
	_sheet = r.layer
	var head := Stand.new()   # the trophy on its plinth, large, at the head of the sheet
	head.name = "SheetStand"
	head.display = true
	head.custom_minimum_size = Vector2(0, 168)
	head.plinth = art(Trophies.plinth_of(t, tier))
	head.lit = tier > 0
	if Trophies.is_secret(t) and tier == 0:
		head.hidden_secret = true
	else:
		head.tex = pic(id) if tier > 0 else outline(pic(id))
	var body: VBoxContainer = r.body
	body.add_child(head)
	body.move_child(head, 0)
	_mark_seen(id)

func _spot(id: String) -> void:
	_save = Progress.read()
	var tw := Trophies.block(_save)
	tw.spot = id
	_save[Trophies.KEY] = tw
	Progress.write(_save)
	_fill_room()
	var stand := _room.find_child("SpotStand", true, false) as Control
	if stand != null:
		UIStates.tap(stand, 1.04)

func _plaque_sheet(b: Dictionary) -> void:
	var beaten := bool(b.beaten)
	var o := {"on_close": func() -> void: _sheet = null,
		"kicker": "Planet boss", "title": String(b.name) if beaten else "Not beaten yet",
		"sub": ("Beaten on %s" % String(b.planet)) if beaten else "Beat the boss of stage %d" % int(b.stage)}
	if beaten:
		o["pic"] = Codex.enemy_tex(String(b.id))
		o["pic_px"] = 120
	_sheet = UIKit.sheet(self, o).layer

func _dbg_trophy(id: String) -> void:
	_trophy_sheet(id)

func _dbg_shelf(i: String) -> void:
	_pick_shelf(int(i))

func _dbg_plaque(i: String) -> void:
	_plaque_sheet(Trophies.bosses(_save)[int(i)])

# ================================================================================================== the pieces

# ONE TROPHY ON ITS PLINTH: Luna's plinth, her trophy standing on its top face (or its dark outline, or a secret's
# "?"), then on the board's front the name, the tier pips and the thin bar to the next tier.
# spot = the spotlight (her tall plinth, name and tier under it); display = a picture only (the sheet's head).
class Stand extends Button:

	const TOP_FACE := 0.17      # where a trophy's foot stands on the plinth (share of the plinth's height)
	var tex: Texture2D
	var plinth: Texture2D
	var lit := false
	var hidden_secret := false
	var spot := false
	var display := false
	var caption := ""
	var sub := ""
	var tier := 0
	var tier_n := 0
	var frac := -1.0
	var fresh := false
	var _t := 0.0
	var _name: Label
	var _sub: Label

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		clip_contents = false
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		if display:
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			set_meta("no_press", true)
		if caption != "":
			_name = UIKit.label(caption, 12 if not spot else 14, UIKit.TEXT if lit or spot else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			_name.name = "Name"
			_name.clip_text = true
			add_child(_name)
		if sub != "":
			_sub = UIKit.label(sub, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			_sub.name = "Sub"
			_sub.clip_text = true
			add_child(_sub)
		resized.connect(_lay)
		_lay()
		refresh()

	func foot() -> float:
		return 0.0 if display else TrophyWall.FOOT

	func _lay() -> void:
		var y := size.y - foot()
		if _name != null:
			_name.position = Vector2(0, y + (8 if not spot else 6))
			_name.size = Vector2(size.x, 18)
		if _sub != null:
			_sub.position = Vector2(0, y + 24)
			_sub.size = Vector2(size.x, 16)
		_place_new()
		queue_redraw()

	# the NEW chip sits by the trophy's own top corner (review rv_trophy: on a tall phone it hung in the empty wall
	# far above the trophy, pinned to the top of the stand's box)
	func _place_new() -> void:
		var chip := get_node_or_null("NewChip") as Control
		if chip == null or plinth == null or display or spot:
			return
		var avail := size.y - foot()
		var pa := float(plinth.get_height()) / float(plinth.get_width())
		var pw := minf(size.x * 0.84, (avail + 5.0 - 4.0) / (0.95 + pa * (1.0 - TOP_FACE)))
		var top := avail + 5.0 - pw * pa + pw * pa * TOP_FACE - pw * 0.95   # the top of the trophy's box (as _draw)
		chip.offset_top = maxf(top - 2.0, 6.0)

	# a tier not looked at yet glows softly (the idle tier: it parks with the screen and in Battery saver) and wears NEW
	func refresh() -> void:
		if fresh:
			UIKit.pin_new(self, Vector2(-14, 6))
			_place_new()
			UIStates.idle(self, _run, _park)
		else:
			UIKit.unpin_new(self)
			_t = 0.0
		queue_redraw()

	func _run(dt: float) -> void:
		if not fresh:
			return
		_t += dt
		queue_redraw()

	func _park() -> void:
		_t = 0.0
		queue_redraw()

	func _draw() -> void:
		if plinth == null:
			return
		var avail := size.y - foot()
		var pa := float(plinth.get_height()) / float(plinth.get_width())
		var sink := 0.0 if display else 5.0   # the plinth stands ON the board (its front corner a little over the edge)
		var tall := 0.95                      # a trophy's box, in plinth widths
		var pw := minf(size.x * (0.84 if not spot else 0.62), (avail + sink - 4.0) / (tall + pa * (1.0 - TOP_FACE)))
		var ph := pw * pa
		var pr := Rect2((size.x - pw) * 0.5, avail + sink - ph, pw, ph)
		var foot_y := pr.position.y + ph * TOP_FACE
		var th := pw * tall
		var c := Vector2(size.x * 0.5, foot_y - th * 0.5)
		if lit:   # a quiet pool of light behind an earned trophy (brighter while it is new)
			var k := 1.0 + (0.6 * UIStates.idle_wave(_t, 3.0) if fresh else 0.0)
			for i in 12:
				draw_circle(c, th * (0.76 - i * 0.05), Color(UIKit.T_TEXT2, 0.011 * k))
		draw_texture_rect(plinth, pr, false)
		if hidden_secret:
			var f := UIKit.title_font()
			var px := maxi(int(th * 0.5), 8)   # (never a zero-size font while the sheet is still laying out)
			var w := f.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, px).x
			draw_string(f, Vector2(size.x * 0.5 - w * 0.5, foot_y - th * 0.25), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(UIKit.T_TEXT2, 0.55))
		elif tex != null:
			var ts := Vector2(tex.get_size())
			var k2 := minf(th / ts.y, pw * 1.06 / ts.x)
			var tr := Rect2(size.x * 0.5 - ts.x * k2 * 0.5, foot_y - ts.y * k2, ts.x * k2, ts.y * k2)
			draw_texture_rect(tex, tr, false, Color.WHITE if lit else Color(1, 1, 1, 0.9))
		if display or spot:
			return
		# the tier pips: a filled diamond = a tier reached, a hollow one = still open (never colour alone)
		var py := avail + 31.0
		if tier_n > 0:
			var gap := 12.0
			var x0 := size.x * 0.5 - gap * float(tier_n - 1) * 0.5
			for i in tier_n:
				var p := Vector2(x0 + gap * i, py)
				var pts := PackedVector2Array([p + Vector2(0, -4), p + Vector2(4, 0), p + Vector2(0, 4), p + Vector2(-4, 0)])
				if i < tier:
					draw_colored_polygon(pts, TrophyWall.TIER_COLS[i])
				else:
					pts.append(pts[0])
					draw_polyline(pts, UIKit.T_BORDER.lightened(0.25), 1.0, true)
		if frac >= 0.0:
			var bw := minf(size.x * 0.5, 72.0)
			var br := Rect2(size.x * 0.5 - bw * 0.5, avail + 38.0, bw, 3.0)
			draw_rect(br, UIKit.T_TRACK)
			draw_rect(Rect2(br.position, Vector2(bw * frac, 3.0)), UIKit.T_TEXT2)

# THE SHELF BOARD a row of plinths stands on: a lit top edge, a matte front, a soft shadow under it
class Board extends Control:
	var bare := false
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	func _draw() -> void:
		var y := size.y - TrophyWall.FOOT
		draw_rect(Rect2(0, y, size.x, size.y - y), Color(UIKit.T_PANEL, 0.82 if not bare else 0.5))
		draw_rect(Rect2(0, y, size.x, 1.0), Color(UIKit.T_TEXT2, 0.45 if not bare else 0.25))
		draw_rect(Rect2(0, y + 1.0, size.x, 2.0), Color(UIKit.T_BORDER, 0.9))
		for i in 4:
			draw_rect(Rect2(0, size.y + i * 2.0, size.x, 2.0), Color(0, 0, 0, 0.16 - 0.04 * i))

# THE SPOTLIGHT: a beam from above onto the tall plinth (drawn behind the Stand that fills it)
class SpotStage extends Control:
	var lit := false
	func _ready() -> void:
		resized.connect(queue_redraw)
	func _draw() -> void:
		var cx := size.x * 0.5
		var bottom := size.y - TrophyWall.FOOT - size.y * 0.2
		var a := 0.17 if lit else 0.06
		var top_w := size.x * 0.07
		var bot_w := minf(size.x * 0.36, 86.0)
		var col := Color(UIKit.T_TEXT, a)
		var clear := Color(UIKit.T_TEXT, 0.0)
		draw_polygon(PackedVector2Array([Vector2(cx - top_w, 0), Vector2(cx + top_w, 0), Vector2(cx + bot_w, bottom), Vector2(cx - bot_w, bottom)]),
			PackedColorArray([col, col, clear, clear]))

# A BOSS PLAQUE: Luna's plaque; once the boss is beaten her picture shows in its round window and the plaque is lit.
# Not beaten: the plaque is dark and its window empty (the tap says what lights it).
class Plaque extends Button:
	const HOLE := 0.215   # the window's diameter, as a share of the plaque's width
	var boss: Dictionary = {}
	var _plaque: Texture2D
	var _face: Texture2D
	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		_plaque = TrophyWall.art("boss_plaque")
		if bool(boss.get("beaten", false)):
			_face = Codex.enemy_tex(String(boss.get("id", "")))
		resized.connect(queue_redraw)
	func _draw() -> void:
		if _plaque == null:
			return
		var pa := float(_plaque.get_height()) / float(_plaque.get_width())
		var w := minf(size.x, size.y / pa)
		var r := Rect2((size.x - w) * 0.5, (size.y - w * pa) * 0.5, w, w * pa)
		var c := r.get_center()
		var d := w * HOLE
		draw_circle(c, d * 0.56, Color(UIKit.T_BG, 1.0))
		if _face != null:
			var fs := Vector2(_face.get_size())
			var k := d * 1.02 / maxf(fs.x, fs.y)
			draw_texture_rect(_face, Rect2(c - fs * k * 0.5, fs * k), false)
		draw_texture_rect(_plaque, r, false, Color.WHITE if _face != null else Color(0.42, 0.46, 0.52, 1.0))
