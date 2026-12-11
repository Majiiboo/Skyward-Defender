extends Control
# THE TROPHY WALL (TROPHY-WALL-PLAN.md, approved 4 Dec; built as a real screen 9 Dec, DESIGN-DECISIONS N1; REVIEW-trophy.md).
# A lit room, purely for show: NOTHING here pays, grants or unlocks anything. Opened from the Home profile sheet
# ("Trophies"); Back (and the phone's Back) return to Home.
# Since w1_store (10 Dec) the same wall is also what Quests > Milestones shows (`embed`, below): there the ten paying
# milestones of the Quests page wear their rewards on it; the paying itself stays in quests.gd and progress.gd.
# Top to bottom:
#   - the header: Back and the title (sweep1, 9 Dec: the "Wall 42%" share and its bar are gone: a museum does not grade);
#   - THE ROOM (the page's star): the spotlight plinth under a beam with the trophy you chose (else your highest),
#     flanked by the six planet-boss plaques (Luna's plaque, the boss in its round window once she is beaten);
#   - the shelf chips: Battle, Long Haul, Skill, Modes, Secrets (sub-tabs, never a long scroll);
#   - the shelf: rows of three plinths on a lit board. An earned trophy stands on its tier's metal plinth (bronze,
#     silver, gold); one not earned yet is the dark outline of its own shape on the unlit plinth; a secret is a
#     blank "?" until found. Under each: its name and three tier pips (filled = reached); the progress to the next tier is in its sheet only.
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
const FOOT := 44.0            # the front of a shelf board: a trophy's name and pips
const PLAQUE := Vector2(108, 60)

var _save: Dictionary = {}
var _st: Dictionary = {}
var _shelf := 0
var _shelf_box: VBoxContainer
var _room: PanelContainer
var _sheet: Control = null

# THE WALL INSIDE QUESTS > MILESTONES (w1_store, audit finding 3 and its "bigger idea 2"). The Milestones tab showed the
# same achievements a second time as a grid of medals (the locked ones nearly black discs), while this room, the
# good-looking one, hid three taps deep. The medal grid is retired: the tab IS the wall now (quests.gd _trophies adds
# this page with `embed` set: no backdrop, no header, a fixed height, its sheets on the Quests page).
# THE REWARDS DID NOT MOVE: the ten paying milestones are still Progress.TROPHIES, paid by the Quests page through Progress (its trophy claim),
# Bronze / Silver / Gold = Progress.TROPHY_REWARD, the save key "trophies_claimed". Nine of them stand on these shelves
# under the same id and the same three numbers (smoke checks it), so a trophy with crystals waiting wears a gold pill
# on its board and a tap claims it (anything else opens its sheet, as before); the tenth, Explorer, "became the six
# boss plaques" when the wall was built: it is one row under them in the room. Claims on a shelf that is not on show
# wait in `_claims` (a node each, carrying the "claim" the tab's Claim all looks for), and its sub-tab wears a red dot.
# Opened as its own page (Home > Profile > Trophies) nothing changed: for show only, nothing is paid there.
const EMBED_ROOM := 258.0     # (review: 262, 146 and gaps of 12 left the Quests list 13 px to scroll at 480 x 960; these fit it whole)
const EMBED_STAND := 142.0
const EMBED_GAP := 10.0
const EXPLORER := "t_explorer"
var embed := false
var sheet_host: Control = null     # where the embedded wall's sheets open (the Quests page)
var on_claim := Callable()         # (holder: Node, id: String): the Quests page pays (its wallet, its coins flying)
var on_go := Callable()            # (stat: String): "Go", the way to where a milestone is earned
var many := false                  # two or more waiting: "Claim all" is the gold thing, the pills are outlines
var _pay := {}                     # milestone id -> its Progress.trophies row
var _claims: Node = null
var _tabs: HBoxContainer = null

func _ready() -> void:
	if not embed:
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
	if embed:
		_read_pay()
		_build_embed()
		return
	_build()
	UIKit.enter(self)

# ---------------------------------------------------------------- embedded: what pays, and the claims
func _read_pay() -> void:
	_pay = {}
	for t in Progress.trophies(_save):
		_pay[String(t.def.id)] = t

# crystals waiting on a milestone (the tiers reached and not yet taken: what Progress pays at the claim)
func owed(id: String) -> int:
	if not embed or not _pay.has(id):
		return 0
	var n := 0
	for tier in range(int(_pay[id].claimed), int(_pay[id].reached)):
		n += int(Progress.TROPHY_REWARD[tier].crystals)
	return n

func _shelf_dots() -> Array:
	var dots: Array = []
	for i in Trophies.SHELVES.size():
		var any := false
		for t in Trophies.shelf_list(i):
			any = any or owed(String(t.id)) > 0
		dots.append(any)
	return dots

func _build_embed() -> void:
	_claims = Node.new()
	_claims.name = "Claims"
	add_child(_claims)
	for id in _pay:
		if owed(String(id)) > 0:
			var holder := Node.new()
			holder.name = "Claim_" + String(id)
			if on_claim.is_valid():
				holder.set_meta("claim", on_claim.bind(holder, String(id)))
			_claims.add_child(holder)
	var page := VBoxContainer.new()
	page.name = "Page"
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", int(EMBED_GAP))
	add_child(page)
	_build_wall(page)
	# a fixed height inside the Quests list: the room, the shelf chips, two boards
	var wall_h := 6.0 + 10.0 + 2.0 * EMBED_STAND + 8.0
	custom_minimum_size = Vector2(0, EMBED_ROOM + EMBED_GAP + 44.0 + EMBED_GAP + wall_h)

# a tap on a trophy (or on the Explorer row): its crystals when some wait, else its sheet
func _stand_tap(id: String) -> void:
	if owed(id) > 0 and _claims != null:
		var holder := _claims.get_node_or_null("Claim_" + id)
		if holder != null and holder.has_meta("claim") and on_claim.is_valid():
			on_claim.call(holder, id)
			return
	if id == EXPLORER:
		_explorer_sheet()
	else:
		_trophy_sheet(id)

# where a claim's crystals fly from: its trophy when it is on show, else its shelf's chip (or the wall)
func claim_from(id: String) -> Control:
	if id == EXPLORER:
		var er: Control = null
		if _room != null:
			er = _room.find_child("Explorer", true, false) as Control
		return er if er != null else self
	var stand: Control = null
	if _shelf_box != null:
		stand = _shelf_box.find_child("Trophy_" + id, true, false) as Control
	if stand != null:
		return stand
	var t := Trophies.def_of(id)
	if _tabs != null and not t.is_empty():
		var tb := UIKit.tab_button(_tabs, int(t.shelf))
		if tb != null:
			return tb
	return self

# a milestone was paid (by the Quests page, through Progress): its pill goes, the dots catch up
func paid(id: String) -> void:
	_save = Progress.read()
	_read_pay()
	if _claims != null:
		var holder := _claims.get_node_or_null("Claim_" + id)
		if holder != null:
			holder.name = "Paid_" + id
			holder.queue_free()
	var stand: Stand = null
	if _shelf_box != null:
		stand = _shelf_box.find_child("Trophy_" + id, true, false) as Stand
	if stand != null:
		stand.set_owed(0)
		UIStates.tap(stand, 1.04)
	if id == EXPLORER:
		_fill_room()
	if _tabs != null:
		UIKit.tab_dots(_tabs, _shelf_dots())

func _host() -> Control:
	return sheet_host if embed and sheet_host != null and is_instance_valid(sheet_host) else self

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
	page.add_child(UIKit.page_header("Trophies", _back))   # (sweep1: no "Wall NN%" and no bar: a museum does not grade)
	_build_wall(page)
	UIKit.reveal(_shelf_box, 0.05)

# the room, the shelf chips and the shelves, into `page` (the page itself, or the Quests tab that embeds the wall)
func _build_wall(page: VBoxContainer) -> void:
	_room = PanelContainer.new()
	_room.name = "Room"
	_room.add_theme_stylebox_override("panel", UIStates.glass(18.0))
	var vh := get_viewport_rect().size.y
	_room.custom_minimum_size = Vector2(0, EMBED_ROOM if embed else clampf(ROOM_MIN + (vh - 800.0) * 0.4, ROOM_MIN, ROOM_MAX))   # a tall phone gives the spotlight more room
	page.add_child(_room)
	var tabs := UIKit.sub_tabs(Trophies.SHELVES, _shelf, _pick_shelf, _shelf_dots() if embed else [])
	tabs.name = "Shelves"
	_tabs = tabs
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
	_fill_room()
	_fill_shelf()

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
	if embed and _pay.has(EXPLORER):   # (Quests > Milestones: the Explorer milestone is one row under its plaques)
		var col0 := VBoxContainer.new()
		col0.add_theme_constant_override("separation", 6)
		m.add_child(col0)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		col0.add_child(row)
		col0.add_child(_explorer_row())
	else:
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
		# (marks2) the trophy in the spotlight stands on the SAME tier plinth as on its shelf (gold on gold): it stood
		# on the tall dark spotlight plinth, so one trophy showed two different pedestals on one screen. The dark
		# plinth stays for the empty spotlight ("Earn a trophy to light it").
		var tier_pl := art(Trophies.plinth_of(s.def, int(s.tier)))
		if tier_pl != null:   # (review: a missing plinth picture keeps the dark spotlight plinth, never no plinth)
			stand.plinth = tier_pl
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
			else:   # (marks2) nothing stands here and nothing is announced (the Secrets shelf with one row): no shelf line
				# either; the board keeps its place, so the row above does not move
				board.blank = true
	# (sweep1: the Secrets shelf no longer counts what is left: an unfound secret is a blank "?" and says no more)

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
	st.owed = owed(id)
	st.owed_soft = many
	st.custom_minimum_size = Vector2(0, EMBED_STAND if embed else 150.0)   # (no width of its own: three share a board equally, and a short row keeps the same thirds)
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
		st.caption = String(t.name)   # (sweep1: no bar to the next tier on the shelf; the progress is in the tapped trophy's sheet)
	st.fresh = tier > int(s.seen)
	st.pressed.connect(_stand_tap.bind(id) if embed else _trophy_sheet.bind(id))
	return st

# THE EXPLORER MILESTONE (embedded only): "Reach planets", Bronze / Silver / Gold at 2 / 4 / 6 (Progress.TROPHIES). It
# has no statue: the six boss plaques above it are its picture. One row: its name, three pips, how far, or its crystals.
func _explorer_row() -> Button:
	var t: Dictionary = _pay[EXPLORER]
	var reached := int(t.reached)
	var due := owed(EXPLORER)
	var b := Button.new()
	b.name = "Explorer"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 50)
	var sb := UIKit.box(Color(UIKit.T_INSET, 0.85), Color(UIKit.T_GOLD, 0.85) if due > 0 else Color(UIKit.T_BORDER, 0.8), 14, 1)
	for stn in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(stn, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 14.0
	h.offset_right = -12.0
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.title(String(t.def.name), 14, UIKit.TEXT)
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(nm)
	var pips := Control.new()   # filled = a tier reached, hollow = still open (as on the shelves)
	pips.name = "Pips"
	pips.custom_minimum_size = Vector2(34, 10)
	pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pips.draw.connect(func() -> void:
		for i in 3:
			var p := Vector2(5.0 + 12.0 * i, pips.size.y * 0.5)
			var pts := PackedVector2Array([p + Vector2(0, -4), p + Vector2(4, 0), p + Vector2(0, 4), p + Vector2(-4, 0)])
			if i < reached:
				pips.draw_colored_polygon(pts, TrophyWall.TIER_COLS[i])
			else:
				pts.append(pts[0])
				pips.draw_polyline(pts, UIKit.T_BORDER.lightened(0.25), 1.0, true))
	h.add_child(pips)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(gap)
	if due > 0:
		var pill := Stand.owed_pill(due, many)
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(pill)
	else:
		var next := mini(reached, 2)
		var far := UIKit.label("All six reached" if reached >= 3 else "%d / %d planets" % [int(t.value), int(t.def.tiers[next])], 12, UIKit.SOFT)
		far.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(far)
	b.add_child(h)
	b.pressed.connect(_stand_tap.bind(EXPLORER))
	UIKit.press_fx(b)
	return b

func _explorer_sheet() -> void:
	if not _pay.has(EXPLORER):
		return
	var t: Dictionary = _pay[EXPLORER]
	var reached := int(t.reached)
	var o := {"on_close": func() -> void: _sheet = null, "kicker": String(Trophies.TIER_NAMES[reached - 1]) if reached > 0 else "Not earned yet",
		"title": String(t.def.name), "pic": art("boss_plaque"), "pic_px": 72}
	var rows: Array = []
	for i in 3:
		var right := ""
		if i == reached:
			right = "%d / %d" % [int(t.value), int(t.def.tiers[i])]
		rows.append([art(String(Trophies.PLINTHS[i + 1])), "%s  ·  Reach %d planets" % [String(Trophies.TIER_NAMES[i]), int(t.def.tiers[i])], right])
	o["rows"] = rows
	o["chips"] = _pay_chips(EXPLORER)
	if reached < 3:
		var lo := 0.0 if reached == 0 else float(t.def.tiers[reached - 1])
		o["bar"] = [float(t.value) - lo, float(t.def.tiers[reached]) - lo, UIStates.to_go(ceili(float(t.def.tiers[reached]) - float(t.value)))]
		if on_go.is_valid():
			o["second"] = ["Go", on_go.bind(String(t.def.stat))]
	_sheet = UIKit.sheet(_host(), o).layer

# what each tier of a paying milestone gives, as chips: taken (green tick), ready (gold), still ahead (plain)
func _pay_chips(id: String) -> Array:
	var out: Array = []
	if not _pay.has(id):
		return out
	var t: Dictionary = _pay[id]
	var gem: Texture2D = UIKit.ic("ic_crystal", "ui_crystal")
	for i in 3:
		var n := int(Progress.TROPHY_REWARD[i].crystals)
		if i < int(t.claimed):
			out.append([gem, "%s  ✓" % String(Trophies.TIER_NAMES[i]), UIKit.T_UPGRADE])
		else:
			out.append([gem, "%s  %d" % [String(Trophies.TIER_NAMES[i]), n], UIKit.T_GOLD if i < int(t.reached) else UIKit.T_TEXT])
	return out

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
			o["title"] = "Secret"
			o["sub"] = "Found by playing, not by looking."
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
	if embed and _pay.has(id):   # a paying milestone (Quests > Milestones): what each tier gives, and the way there
		o["chips"] = _pay_chips(id)
		if int(_pay[id].reached) < 3 and on_go.is_valid():
			o["second"] = ["Go", on_go.bind(String(_pay[id].def.stat))]
	var r := UIKit.sheet(_host(), o)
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
	_sheet = UIKit.sheet(_host(), o).layer

func _dbg_trophy(id: String) -> void:
	_trophy_sheet(id)

func _dbg_shelf(i: String) -> void:
	_pick_shelf(int(i))

func _dbg_plaque(i: String) -> void:
	_plaque_sheet(Trophies.bosses(_save)[int(i)])

# ================================================================================================== the pieces

# ONE TROPHY ON ITS PLINTH: Luna's plinth, her trophy standing on its top face (or its dark outline, or a secret's
# "?"), then on the board's front the name and the tier pips.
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
	var fresh := false
	var owed := 0            # crystals waiting on it (the wall inside Quests > Milestones): a gold pill in the pips' place
	var owed_soft := false   # ... as an outline (two or more wait: "Claim all" is the page's gold thing)
	var _t := 0.0
	var _name: Label
	var _sub: Label
	var _pill: PanelContainer

	# "+20" crystals to take: the page's gold, or a gold outline when Claim all holds the gold
	static func owed_pill(n: int, soft: bool) -> PanelContainer:
		var pill := PanelContainer.new()
		pill.name = "Owed"
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := UIKit.pill(Color(UIKit.GOLD, 0.14) if soft else UIKit.GOLD, 11, Vector2(10, 2))
		if soft:
			sb.border_color = Color(UIKit.GOLD, 0.7)
			sb.set_border_width_all(1)
		pill.add_theme_stylebox_override("panel", sb)
		pill.add_child(UIKit.amount(UIKit.ic("ic_crystal", "ui_crystal"), n, UIKit.GOLD if soft else UIKit.GOLD_INK, 15.0, 12))
		return pill

	func set_owed(n: int) -> void:
		owed = n
		if _pill != null and is_instance_valid(_pill):
			_pill.queue_free()
			_pill = null
		if owed > 0 and not display and not spot:
			_pill = owed_pill(owed, owed_soft)
			add_child(_pill)
		_lay()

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
		if owed > 0:
			set_owed(owed)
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
		if _pill != null and is_instance_valid(_pill):
			var ps := _pill.get_combined_minimum_size()
			_pill.size = ps
			_pill.position = Vector2((size.x - ps.x) * 0.5, y + 24.0).round()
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
		if tier_n > 0 and owed <= 0:   # (crystals waiting: their pill stands in the pips' place until taken)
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

# THE SHELF BOARD a row of plinths stands on: a lit top edge, a matte front, a soft shadow under it
class Board extends Control:
	var bare := false
	var blank := false   # (marks2) an empty row with nothing to say: no line, no front, no shadow
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	func _draw() -> void:
		if blank:
			return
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
	const EMPTY_TINT := Color(0.38, 0.35, 0.37, 1.0)   # an empty holder: dark, and its cyan (green + blue) dimmed a little more than its red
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
		# (sweep1: an EMPTY holder is far quieter than a lit one: Luna's plaque tinted to about 36% brightness, its cyan
		# frame held back most, so the trophy in the spotlight leads; a lit plaque is her picture untouched)
		draw_texture_rect(_plaque, r, false, Color.WHITE if _face != null else EMPTY_TINT)
