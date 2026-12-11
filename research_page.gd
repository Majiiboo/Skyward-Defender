extends Control
const MotionT := preload("res://motion.gd")   # the Motion autoload's script: its tokens

# The RESEARCH LAB page as ONE TREE (RESEARCH-TREE-PLAN.md section 6, 2026-12-04). A map the finger drags and pinches
# (pan_zoom.gd): the root at the bottom, three branches going up (Weapons & Hero, Base & Defence, Support & Economy),
# the keystones at the top. Over it:
#   - the top bar: Back, RESEARCH LAB, the timer chip while a node runs (a tap glides there), coins;
#   - a row of jump chips (Weapons / Base / Support glide to that branch), Next (glides to the suggestion), All bonuses;
#   - THE BENCH, a drawer at the bottom: collapsed, the selected node, its time and the ONE gold button (START or
#     COLLECT; while busy the running node and a dark RUSH, tap twice); pulled up, what it gives, the parts it takes
#     (red when short), what it needs, the keystone swap.
# Node states: locked (dark, padlock, the stat's picture), open (lit rim; breathes when it can be paid), running (a
# ring fills, time under it), ready (gold, breathes), done (green rim and a green check badge top-right, its links
# glow; Rudy 2026-12-04), and the keystone not picked
# (dark, "swap"). The page has no bottom bar (its own scene): the map gets the screen.
# LEVELS INSIDE NODES (Rudy 2026-12-04, plan section 13): a node of 2 or 3 levels shows them as small PIPS on the
# foot of its rim (filled = done; the running one fills with the timer; none on a locked or dark node). A node with
# some levels done stays "open" (a lit rim, a dark body): the green body, double ring and check badge come only
# when ALL its levels are done. The bench says "Level 2 of 3", that level's own gain, wait and price, and lists each
# level's gain when pulled up. START starts ONE level (paid then); nothing continues by itself.
# Pictures: Luna's tree art is not painted yet; the nodes use the lab's own pictures (Research.node_pic loads
# tree/*.png once they exist) in frames and links drawn here (rings and lines only, no painted art).
# Motion: springs only (Motion); the breathing and the running light are an ambient loop (they park when the screen
# is left alone; never in battery saver). A one-second Timer only while a node runs.

const UX := 86.0                  # world units a grid step across
const UY := 150.0                 # ... and up
const GX0 := -0.6                 # the grid's left edge and top
const GY1 := 8.9
const GY0 := -0.9
const PAD_X := 50.0
const PAD_TOP := 170.0            # room under the top bar and chips (world units: the overview fits whole)
const SHADE_SOLID := 114.0       # (104 before the chips grew to TOP_ROW_H 44) the top bar's solid dark shade, below the camera-cutout inset (screen px): a tap there is the bar's, never a node's
const PAD_BOT := 190.0            # room above the bench
const R_STEP := 32.0              # a step node is 64 world units across (48 px on screen at 0.75x)
const R_KEY := 42.0
const R_ROOT := 40.0
const TAP_ZOOM := 0.75            # under this a tap zooms in on that spot; from it a tap selects a node
const OPEN_ZOOM := 1.0
const TOP_ROW_H := 44.0           # the jump chips, Next and Bonuses: a finger's height (overnight UI review 2026-12-05: 34)
const SUB_MIN_FS := 10            # the small line under a node (its gain, its time): never smaller
const SHADE_A := 1.0              # the dark behind the top bar: solid (0.86, even 0.96, let node names show through behind Back
                                  # and the title: 2D blends in linear light, so 4% of a white word still reads as a grey one)
const SHADE_TOP := Color(0.045, 0.08, 0.15)   # the top edge of that solid band: a lifted navy (it runs down into the ink)
const RED := UIKit.RED
# DONE (Rudy 2026-12-04: finished nodes must be unmistakable): a solid green badge with a white check at the top-right
# of every done node (keystones too; the padlock keeps the bottom-right), a green body with a double green ring (an
# open node is one ring on a dark body, so an open Support node no longer reads as done), "Done" in green on the bench.
# A deep, saturated green, apart from the Support branch's pale green (ResearchTree.BRANCHES C).
const DONE_GREEN := Color(0.13, 0.86, 0.33)       # the rim, the words
const DONE_FILL := Color(0.07, 0.66, 0.25)        # the badge (a white check reads on it)
const DONE_BADGE := 12.0                          # the badge's radius in world units ...
const DONE_BADGE_MIN := 6.5                       # ... never under this on screen (the zoomed-out overview)
const PIP_R := 4.8                                # a level pip's radius in world units (7 px across at 0.75x) ...
const PIP_R_MIN := 3.0                            # ... never under this on screen: the 0.35x overview still shows part-way nodes
const BENCH_STRIP := 88.0         # the collapsed bench's height (above the safe area)

var d := {}
var _r := {}                      # Research.read(d), refreshed after every change
var _sel := ""
var _bench_sb: StyleBoxFlat = null
var _inset := -1.0                # the gesture-bar inset (_gesture)
var _top_in := -1.0               # the camera-cutout inset (_top_inset): read once, again on a resize (a JNI call on a phone)
var _pz: PanZoom
var _canvas: Control
var _font: Font
var _tfont: Font
var _amb_t := 0.0                 # the ambient loop's clock (breathing, the running light)
var _pop_id := ""
var _pop_k := 1.0
var _lit_id := ""
var _lit_u := 1.0
var _fresh: Array = []            # nodes that just opened (they fade in with _lit_u)
var _timer: Timer
var _back_to := "res://hub.tscn"
var _from_heroes := false   # (w2_polish 1) opened from Heroes > Base: Back returns to that tab where it was left

func _go_back() -> void:
	if _from_heroes:
		UIKit.mark_return(self, "heroes")
		if not get_tree().root.has_meta("hub_tab"):
			get_tree().root.set_meta("hub_tab", "NavGear")
			get_tree().root.set_meta("gear_page", 1)
	UIKit.go(self, _back_to)

# the phone's Back (app_guard.gd): a sheet first (AppGuard), then the same way as the Back button
func phone_back() -> void:
	_go_back()
# the top
var _coin_l: Label
var _chip: Button                 # the timer chip
var _chips := {}                  # branch -> its jump chip
# the bench
var _bench: PanelContainer
var _bench_more: VBoxContainer
var _bench_off := 0.0             # 0 = pulled up; _more_h() = collapsed
var _bench_open := false
var _place_queued := false        # a _place_bench waits for the end of this frame (_queue_place)
var _b_pic: TextureRect
var _b_name: Label
var _b_line: Label
var _b_slot: Control              # the button's place
var _b_req: HBoxContainer         # the requirement row under the strip (pgcard)
const REQ_H := 30.0
const LINE_FITS := 54             # a benefit this long (characters) fits the strip's two lines whole
var _rush: Button = null
var _rush_armed := false
var _b_drag := false
var _b_down := false
var _b_y0 := 0.0
var _b_off0 := 0.0
var _b_vt := VelocityTracker.new()
var _fx: Control

static func mo() -> MotionT:
	return UIKit.mo()

# ------------------------------------------------------------------------------------------------ the world
static func g2w(at: Vector2) -> Vector2:
	return Vector2(PAD_X + (at.x - GX0) * UX, PAD_TOP + (GY1 - at.y) * UY)

static func world_size() -> Vector2:
	return Vector2(PAD_X * 2.0 + (12.6 - GX0) * UX, PAD_TOP + (GY1 - GY0) * UY + PAD_BOT)

static func wpos(id: String) -> Vector2:
	return g2w(ResearchTree.NODES[id].at)

static func radius(id: String) -> float:
	if id == "R":
		return R_ROOT
	return R_KEY if ResearchTree.is_key(id) else R_STEP

# ------------------------------------------------------------------------------------------------ build
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var tr := get_tree().root
	if tr.has_meta("lab_back"):   # opened from another page (Heroes > Base): Back returns there
		_back_to = String(tr.get_meta("lab_back"))
		tr.remove_meta("lab_back")
	_from_heroes = tr.has_meta("hub_tab") and String(tr.get_meta("hub_tab")) == "NavGear"
	d = Progress.read()
	_r = Research.read(d)
	_font = get_theme_default_font()
	_tfont = UIKit.title_font()
	MenuBackdrop.add_to(self)
	# the map
	_pz = PanZoom.new()
	_pz.name = "Map"
	_pz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pz.world_size = world_size()
	add_child(_pz)
	_canvas = Control.new()
	_canvas.name = "Tree"
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_tree)
	_pz.add_child(_canvas)
	_pz.moved.connect(_canvas.queue_redraw)
	_pz.tapped.connect(_on_tap)
	# the top and the bench over it
	add_child(_top())
	add_child(_make_bench())
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.z_index = 30
	add_child(_fx)
	_timer = Timer.new()
	_timer.wait_time = 1.0
	_timer.timeout.connect(_on_tick)
	add_child(_timer)
	if mo() != null:
		mo().ambient(_canvas, func(dt: float) -> void:
			_amb_t += dt
			_canvas.queue_redraw(), func() -> void:
			_amb_t = 0.0
			_canvas.queue_redraw())
	# open on the running node, else the suggested one, else the root
	var at := String(_r.active)
	if at == "":
		at = Research.next_target(d, _r)
	if at == "":
		at = "R"
	_sel = at
	_paint_all()
	_open_on.call_deferred(at)
	UIKit.enter(self)
	Hints.show(self, ["research"])

func _open_on(id: String) -> void:
	_pz.show_at(_focus_of(id), OPEN_ZOOM)

# a node's world point to centre on: a little below it, so it sits above the bench
func _focus_of(id: String) -> Vector2:
	return wpos(id) + Vector2(0.0, 60.0)

# a soft dark fade behind the top bar and the chips (the map passes under it): drawn last on the tree's canvas
func _draw_shade() -> void:
	var w := _canvas.size.x
	var top := _top_inset()   # (cached: this runs every frame the map moves)
	var y1 := top + SHADE_SOLID   # (the row of chips is TOP_ROW_H tall)
	var y2 := top + 160.0
	var ink := Color(0.012, 0.024, 0.055)
	# the solid part is solid but not flat (DESIGN-BAR rule 7; second look 2026-12-05): a quiet top-down gradient, a
	# little lifted navy at the top edge into the ink the fade starts from, so the bar has depth and nothing shows through
	var lift := Color(SHADE_TOP, SHADE_A)
	var deep := Color(ink, SHADE_A)
	_canvas.draw_polygon(PackedVector2Array([Vector2(0.0, 0.0), Vector2(w, 0.0), Vector2(w, y1), Vector2(0.0, y1)]),
		PackedColorArray([lift, lift, deep, deep]))
	var steps := 12   # the fade under it, in thin bands
	for i in steps:
		var a := SHADE_A * (1.0 - float(i + 1) / float(steps + 1))
		_canvas.draw_rect(Rect2(0.0, y1 + (y2 - y1) * float(i) / float(steps), w, (y2 - y1) / float(steps) + 0.5), Color(ink, a))

func _top() -> Control:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_TOP_WIDE)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["margin_left", "margin_right"]:
		m.add_theme_constant_override(k, 16)
	m.add_theme_constant_override("margin_top", 10 + int(_top_inset()))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)
	var back := UIKit.ghost_button("Back")
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_go_back)
	top.add_child(back)
	var ttl := UIKit.title("RESEARCH LAB", 20, UIKit.TEXT)
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.clip_text = true
	ttl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(ttl)
	_chip = Button.new()   # the timer chip (a node runs): a tap glides there
	_chip.focus_mode = Control.FOCUS_NONE
	_chip.add_theme_font_override("font", _tfont)
	_chip.add_theme_font_size_override("font_size", 14)
	_chip.icon = Research.lab_pic()
	_chip.expand_icon = true
	_chip.add_theme_constant_override("icon_max_width", 20)
	_chip.custom_minimum_size = Vector2(0, 36)
	TouchPad.pad(_chip)   # (touch area 50 tall: REVIEW-fuelcap.md)
	_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "focus"]:
		_chip.add_theme_stylebox_override(st, UIKit.pill(Color(UIKit.CYAN, 0.16), 14, Vector2(10, 4)))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		_chip.add_theme_color_override(k, UIKit.CYAN)
	_chip.pressed.connect(func():
		var a := String(_r.active)
		if a != "":
			_select(a, true))
	top.add_child(_chip)
	var cp := PanelContainer.new()
	cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD, 0.85), 14, Vector2(9, 4)))
	cp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := UIKit.iconed(UIKit.ic("ic_coin"), UIKit.num(int(d.get("coins", 0))), 13, UIKit.TEXT, 17.0)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp.add_child(h)
	_coin_l = h.get_child(h.get_child_count() - 1)
	top.add_child(cp)
	# the jump chips, Next and All bonuses
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	v.add_child(row)
	for b in ResearchTree.BRANCH_ORDER:
		var def: Dictionary = ResearchTree.BRANCHES[b]
		var c := Button.new()
		c.focus_mode = Control.FOCUS_NONE
		c.text = String(def.name)
		c.add_theme_font_size_override("font_size", 13)
		c.custom_minimum_size = Vector2(0, TOP_ROW_H)
		TouchPad.pad(c)   # (touch area 50 x 50: REVIEW-fuelcap.md)
		var col: Color = def.col
		for st in ["normal", "hover", "pressed", "focus"]:
			c.add_theme_stylebox_override(st, UIKit.pill(Color(col, 0.13), 14, Vector2(11, 3)))
		for k in ["font_color", "font_hover_color", "font_pressed_color"]:
			c.add_theme_color_override(k, col.lerp(Color.WHITE, 0.35))
		c.pressed.connect(_jump.bind(String(b)))
		row.add_child(c)
		_chips[String(b)] = c
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	var nx := UIKit.teal_button("Next", 13)
	nx.custom_minimum_size = Vector2(62, TOP_ROW_H)
	nx.pressed.connect(_on_next)
	row.add_child(nx)
	var ab := UIKit.ghost_button("Bonuses", 13)
	ab.custom_minimum_size = Vector2(0, TOP_ROW_H)
	ab.pressed.connect(_bonus_sheet)
	row.add_child(ab)
	return m

# ------------------------------------------------------------------------------------------------ the bench
func _make_bench() -> Control:
	_bench = PanelContainer.new()
	_bench.name = "Bench"
	var sb := UIKit.box(Color(UIKit.CARD, 0.97), Color(UIKit.CYAN, 0.22), 22, 1)
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 6
	_bench_sb = sb
	sb.content_margin_bottom = 14 + _gesture()   # (tree review) above the phone's gesture bar, as nav_dock.gd and battle.gd do
	get_viewport().size_changed.connect(_on_vp_size)
	_bench.add_theme_stylebox_override("panel", sb)
	_bench.mouse_filter = Control.MOUSE_FILTER_STOP
	_bench.gui_input.connect(_bench_input)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 8)
	_bench.add_child(v)
	var handle := Panel.new()   # the drawer's grip
	handle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	handle.custom_minimum_size = Vector2(44, 5)
	handle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	handle.add_theme_stylebox_override("panel", UIKit.pill(Color(1, 1, 1, 0.22), 3, Vector2.ZERO))
	v.add_child(handle)
	var strip := HBoxContainer.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_theme_constant_override("separation", 12)
	strip.custom_minimum_size = Vector2(0, 58)
	v.add_child(strip)
	var ring := Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.custom_minimum_size = Vector2(56, 56)
	ring.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ring.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.04, 0.08, 0.9), Color(UIKit.CYAN, 0.5), 28, 2))
	strip.add_child(ring)
	_b_pic = TextureRect.new()
	_b_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_b_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_b_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_b_pic.position = Vector2(9, 9)
	_b_pic.size = Vector2(38, 38)
	_b_pic.pivot_offset = Vector2(19, 19)
	ring.add_child(_b_pic)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 2)
	strip.add_child(words)
	_b_name = UIKit.title("", 16, UIKit.TEXT)
	_b_name.clip_text = true
	words.add_child(_b_name)
	_b_line = UIKit.label("", 12, UIKit.SOFT)
	_b_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (pgcard: two lines at most, never cut in the middle of the benefit)
	_b_line.max_lines_visible = 2
	_b_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_b_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(_b_line)
	_b_slot = HBoxContainer.new()
	_b_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_b_slot.custom_minimum_size = Vector2(BENCH_BTN_W, 50)
	_b_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	strip.add_child(_b_slot)
	_b_req = HBoxContainer.new()   # (pgcard) the requirement row: on the strip, always the same height (_paint_bench)
	_b_req.name = "Requirement"
	_b_req.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_b_req.custom_minimum_size = Vector2(0, REQ_H)
	_b_req.add_theme_constant_override("separation", 10)
	v.add_child(_b_req)
	_bench_more = VBoxContainer.new()
	_bench_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_more.add_theme_constant_override("separation", 8)
	v.add_child(_bench_more)
	_bench.resized.connect(_place_bench)
	_bench.minimum_size_changed.connect(_queue_place)
	resized.connect(_place_bench)
	return _bench

# the gesture bar / navigation buttons under the bench (0 on a PC; SAFE_TEST_BOT pretends one). Read once and again
# only when the window changes size (a JNI call on a phone: hub.gd _nav_inset)
func _gesture() -> float:
	if _inset < 0.0:
		_inset = NavDock.gesture_inset(get_viewport())
	return _inset

func _top_inset() -> float:
	if _top_in < 0.0:
		_top_in = SafeAreaMargin.top_inset(get_viewport())
	return _top_in

func _on_vp_size() -> void:
	_inset = -1.0
	_top_in = -1.0
	if _bench_sb != null:
		_bench_sb.content_margin_bottom = 14 + _gesture()
		_bench.update_minimum_size()
	_place_bench.call_deferred()

# the pulled-up part's height, from what its content asks for (overnight UI review 2026-12-05: read from its size,
# which a Control never shrinks by itself, the drawer kept a wrapped line's first, too tall measure and stood as a
# big empty panel; the collapsed place then hid the wrong amount)
func _more_h() -> float:
	if _bench_more.get_child_count() == 0:
		return 0.0
	var mh := _bench_more.get_combined_minimum_size().y
	return mh + 8.0 if mh > 0.0 else 0.0

# its content asked for a new height (a wrapped line measured at its real width): placed again once this frame ends
func _queue_place() -> void:
	if _place_queued:
		return
	_place_queued = true
	(func() -> void:
		_place_queued = false
		_place_bench()).call_deferred()

func _place_bench() -> void:
	if not is_instance_valid(_bench):
		return
	# (its height is its content's, worked out at the page's width: a Control never shrinks by itself, and the
	# wrapped words measured at width 0 had made it as tall as the screen)
	_bench.size = Vector2(size.x, 0.0)
	var h := _bench.get_combined_minimum_size().y
	_bench.size = Vector2(size.x, h)
	var mh := _more_h()   # what only the pulled-up drawer shows fades in as it rises
	if not _bench_open and not _b_down and not (mo() != null and mo().moving(self, "@bench")):
		_bench_off = mh   # collapsed: it follows the part's height as that changes
	_bench.position = Vector2(0.0, size.y - h + _bench_off)
	_bench_more.modulate.a = clampf(1.0 - _bench_off / maxf(mh * 0.6, 1.0), 0.0, 1.0) if mh > 0.0 else 1.0

func _bench_to(open_it: bool, v0: float = 0.0) -> void:
	_bench_open = open_it
	var to := 0.0 if open_it else _more_h()
	if mo() == null or not is_inside_tree():
		_bench_off = to
		_place_bench()
		return
	var s := mo().drive(self, &"bench", _bench_off, to, MotionT.SETTLE if v0 != 0.0 else MotionT.SPATIAL, func(x: float) -> void:
		_bench_off = x
		_place_bench())
	if s != null and v0 != 0.0:
		s.v = v0

# the drawer under the finger: 1:1 after SLOP, settle with the finger's speed; a tap toggles it
func _bench_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if mb.pressed:
			_b_down = true
			_b_drag = false
			_b_y0 = mb.global_position.y
			if mo() != null:
				mo().stop(self, "@bench")
			_b_off0 = _bench_off
			_b_vt.reset()
			_b_vt.add(Time.get_ticks_usec(), mb.global_position)
		elif _b_down:
			_b_down = false
			if _b_drag:
				_b_vt.add(Time.get_ticks_usec(), mb.global_position)
				var vy := _b_vt.velocity().y
				var mh := _more_h()
				var open_it := _bench_off < mh * 0.5
				if vy < -400.0:
					open_it = true
				elif vy > 400.0:
					open_it = false
				_bench_to(open_it, vy)
			else:
				_bench_to(not _bench_open)
		_bench.accept_event()
	elif ev is InputEventMouseMotion and _b_down:
		var mm := ev as InputEventMouseMotion
		_b_vt.add(Time.get_ticks_usec(), mm.global_position)
		var dy := mm.global_position.y - _b_y0
		if not _b_drag and absf(dy) >= Gesture.SLOP:
			_b_drag = true
			Haptic.grab()
		if _b_drag:
			var mh := _more_h()
			var x := _b_off0 + dy
			if x < 0.0:   # above its top: a rubber band
				x = -SheetDrag._band(-x)
			elif x > mh:
				x = mh + SheetDrag._band(x - mh) * 0.5
			_bench_off = x
			_place_bench()
		_bench.accept_event()

# what the bench shows: the selected node (or the running one), the one gold button
const BENCH_BTN_W := 168.0   # the bench's one button: room for "START (coin) 12.5k" (the one price pattern)
func _paint_bench() -> void:
	var id := _sel
	var st := Research.state(_r, id)
	var act := String(_r.active)
	_b_pic.texture = Research.node_pic(id)
	_b_pic.modulate = Color(1, 1, 1, 0.45) if (st == "locked" or st == "dark") else Color.WHITE
	_b_name.text = Research.node_name(id)
	var n := Research.node_levels(id)
	var k := Research.next_level(_r, id)   # the level a START begins (or the one running)
	# THE ONE BENEFIT LINE (pgcard: the progression card's "this level gives", tab_kit.gd): what the node gives, or what
	# its NEXT level gives ("Lv.2 of 3 gives Hero damage +0.5%"), in upgrade green while it can be researched
	var line := Research.node_text(id)
	if st == "running":
		line = "%s left" % Research.time_text(Research.left_s(_r))
		if n > 1 and not bool(_r.get("whole", false)):   # (a node paid whole before the levels runs as one)
			line = "Level %d of %d  ·  %s" % [k, n, line]
	elif st == "ready":
		line = "Ready: collect it"
	elif st == "done":
		line = "Done  ·  " + Research.node_text(id)
	elif st == "open" and n > 1:   # the next level: its own gain, named
		line = "Lv.%d of %d gives %s" % [k, n, Research.level_text(id, k)]
	_b_line.text = line
	_b_line.add_theme_color_override("font_color", UIKit.GOLD if st == "ready" else (UIKit.CYAN if st == "running" else (TabKit.GOOD if st == "open" else UIKit.SOFT)))
	# the button
	UIKit.clear(_b_slot)
	_rush = null
	_rush_armed = false
	var b: Button
	if st == "ready":
		b = UIKit.gold_button("COLLECT", 17)
		b.pressed.connect(_on_collect)
	elif st == "running":
		_rush = UIKit.teal_button("", 13)
		_rush.pressed.connect(_on_rush)
		b = _rush
		_paint_rush()
	elif act != "" and id != act:   # busy elsewhere: a dark button that shows the running node
		b = UIKit.teal_button("Collect first" if Research.left_s(_r) == 0 else "Lab busy", 13)   # (a READY level is not busy)
		b.pressed.connect(func(): _select(act, true))
	elif st == "open":
		# THE ONE PRICE PATTERN (tab_kit.gd "price"; w1_prep, audit finding 1): the gain is the green line beside it, the
		# gold button reads START + the coin + the number (the price sat in a pill at the bottom left), the parts are
		# pills under it. Short of something: the button is dark and the short thing reads red (the number, or its pill).
		var why_s := Research.why_not_start(d, _r, id)
		var coins_short: bool = not DevTools.on and int(d.get("coins", 0)) < Research.level_cost(id, k)
		b = TabKit.price_btn("START", Research.level_cost(id, k), why_s != "", coins_short)
		b.name = "StartGo"
		b.pressed.connect(_on_start.bind(id))
	elif st == "dark":
		b = UIKit.teal_button("Swap", 13)
		b.pressed.connect(_bench_to.bind(true))
	elif st == "done" and Research.next_target(d, _r) != "":   # yours already: the way on to the next one
		b = UIKit.teal_button("Next", 14)
		b.pressed.connect(_on_next)
	else:
		var why := Research.why_not_start(d, _r, id)
		b = UIKit.teal_button(why if why != "" else "—", 12)
		b.disabled = true
		b.add_theme_color_override("font_disabled_color", RED if (why.ends_with("needed")) else UIKit.SOFT)
	b.custom_minimum_size = Vector2(BENCH_BTN_W, 50)
	b.clip_text = true
	_b_slot.add_child(b)
	# THE REQUIREMENT ROW (pgcard): always on the strip, always the same height, one thing by state:
	#   open     what START takes: the coins and parts as chips with owned / needed (a tap: where to find it), and the wait
	#   locked   the padlock and the nodes it needs first
	#   running  what is being researched;  ready: what you collect;  done: a tick, "Researched";  dark: what you picked
	UIKit.clear(_b_req)
	var lc := 0   # (asked only for a node that still has a level to start: a done node has no next level to price)
	var need := {}
	if st == "open" or st == "locked":
		lc = Research.level_cost(id, k)
		need = Research.level_parts(id, k)
	if st == "open":
		var chips := TabKit.price_pills(d, need, DevTools.on)   # (the coins are on the gold button; here only the parts it asks for)
		chips.alignment = BoxContainer.ALIGNMENT_BEGIN
		if chips.get_child_count() > 0:
			_b_req.add_child(chips)
		else:
			chips.free()
		var tl := UIKit.label("Takes %s" % Research.time_text(Research.level_time(id, k)), 12, UIKit.SOFT)
		tl.name = "Takes"
		tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_b_req.add_child(tl)
	elif st == "locked":
		var nt := _needs_text(id)
		var lk := UIStates.lock_line(("Needs " + nt) if nt != "" else Research.why_not_start(d, _r, id), 12)
		lk.name = "NeedsFirst"
		lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lk.alignment = BoxContainer.ALIGNMENT_BEGIN
		for c in lk.get_children():
			if c is Label:
				(c as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				(c as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
				(c as Label).autowrap_mode = TextServer.AUTOWRAP_OFF
				(c as Label).clip_text = true
		_b_req.add_child(lk)
	else:
		var words := ""
		var ink := UIKit.SOFT
		match st:
			"running":
				words = "Researching: " + (Research.level_text(id, k) if n > 1 else Research.node_text(id))
			"ready":
				words = Research.level_text(id, k) if n > 1 else Research.node_text(id)
				ink = TabKit.GOOD
			"done":
				words = "Researched" if n <= 1 else "All %d levels researched" % n
				var tk := TabKit.tick(DONE_GREEN, 14.0)
				tk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				_b_req.add_child(tk)
			"dark":
				var had0 := Research.pick_taken(_r, id)
				words = ("You picked %s" % Research.node_name(had0)) if had0 != "" else ""
		var wl := UIKit.label(words, 12, ink)
		wl.name = "State"
		wl.clip_text = true
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		wl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_b_req.add_child(wl)
	# pulled up: what it gives, its price, what it needs, the swap
	UIKit.clear(_bench_more)
	var desc := UIKit.label(Research.node_text(id) + ("  ·  %d levels" % n if n > 1 else ""), 14, UIKit.TEXT)
	desc.name = "Desc"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if desc.text == _b_line.text and desc.text.length() <= LINE_FITS:   # (the strip's own line says it already: not twice, overnight UI review 2026-12-05; a long one is cut after two lines on the strip, so the drawer keeps it whole: pgcard)
		desc.free()
	else:
		_bench_more.add_child(desc)
	if n > 1:   # each level's own gain: done green, the next (or running) bright, the rest soft
		_bench_more.add_child(_level_row(id, n, Research.levels_done(_r, id)))
	if st == "locked":   # (an open node's price is on the strip now, as chips) a locked one: what its first START will take
		var pr := HBoxContainer.new()
		pr.name = "Price"
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pr.add_theme_constant_override("separation", 12)
		var poor: bool = not DevTools.on and int(d.get("coins", 0)) < lc
		pr.add_child(UIKit.iconed(UIKit.ic("ic_coin"), UIKit.num(lc), 13, RED if poor else UIKit.TEXT, 17.0))
		var short := Research.node_short(d, _r, id) if not DevTools.on else {}
		for pk in ["alloy", "cell", "core"]:   # only the parts this level takes, red when short
			if need.has(pk):
				pr.add_child(UIKit.iconed(Parts.icon(pk), UIKit.num(int(need[pk])), 13, RED if short.has(pk) else UIKit.TEXT, 17.0))
		var tl2 := UIKit.label(Research.time_text(Research.level_time(id, k)), 13, UIKit.SOFT)
		pr.add_child(tl2)
		for c in pr.get_children():
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bench_more.add_child(pr)
	if st == "dark":
		var had := Research.pick_taken(_r, id)
		if not is_done_pick(had):   # (tree review) the other one is only running: nothing picked yet, nothing to swap
			var bl := UIKit.label("%s is being researched. This one goes dark while it runs." % Research.node_name(had), 12, UIKit.SOFT)
			bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_bench_more.add_child(bl)
		else:
			var sl := UIKit.label("You picked %s. Swap it for this one (step nodes are never refunded)." % Research.node_name(had), 12, UIKit.SOFT)
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_bench_more.add_child(sl)
			var why := Research.why_not_swap(d, _r, id)
			var sw := UIKit.teal_button("Swap  ·  %s coins" % UIKit.num(ResearchTree.SWAP_COINS), 14)
			sw.custom_minimum_size = Vector2(0, 44)
			sw.disabled = why != ""   # (a disabled button says why: the price in red, or the reason)
			if why != "" and not why.ends_with("needed"):
				sw.text = why
			sw.add_theme_color_override("font_disabled_color", RED if why.ends_with("needed") else UIKit.SOFT)
			sw.pressed.connect(_on_swap.bind(id))
			_bench_more.add_child(sw)
	elif ResearchTree.is_key(id) and String(ResearchTree.NODES[id].get("pick", "")) != "" and st != "done":
		var pl := UIKit.label("A pick of one of two: the other goes dark (a swap later costs %s coins)." % UIKit.num(ResearchTree.SWAP_COINS), 12, UIKit.SOFT)
		pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_bench_more.add_child(pl)
	await get_tree().process_frame   # (the drawer's new height: the collapsed place follows it)
	if not is_instance_valid(_bench):
		return
	if not _bench_open and not (mo() != null and mo().moving(self, "@bench")):
		_bench_off = _more_h()
	_place_bench()

# "Lv.1 +0.5%   Lv.2 +0.5%   Lv.3 +1%": each level's own gain (done green, the next or running one bright)
func _level_row(id: String, n: int, done_n: int) -> Control:
	var h := HBoxContainer.new()
	h.name = "Levels"
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 14)
	var running := String(_r.active) == id
	for i in n:
		var ink := Color(UIKit.SOFT, 0.7)
		if i < done_n:
			ink = DONE_GREEN
		elif i == done_n or (running and bool(_r.get("whole", false))):   # (a node paid whole before the levels runs them all)
			ink = UIKit.CYAN if running else UIKit.TEXT
		var l := UIKit.label("Lv.%d %s" % [i + 1, Research.gain_pct(Research.level_gain(id, i + 1))], 12, ink)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(l)
	return h

func is_done_pick(had: String) -> bool:
	return Research.is_done(_r, had)

static func node_needs(id: String) -> Array:
	return ResearchTree.NODES[id].needs

func _needs_text(id: String) -> String:
	var bits := PackedStringArray()
	for n in node_needs(id):
		if not Research.is_done(_r, String(n)):
			bits.append(Research.node_name(String(n)))
	return ", ".join(bits)

func _paint_rush() -> void:
	if not is_instance_valid(_rush):
		return
	var c := Research.rush_cost(_r)
	var short: bool = not DevTools.on and int(d.get("crystals", 0)) < c
	_rush.text = (("Tap again: %d" % c) if _rush_armed else ("Rush  ·  %d" % c)) + Fair.suffix(c)
	_rush.icon = UIKit.ic("ic_crystal")
	_rush.expand_icon = true
	_rush.add_theme_constant_override("icon_max_width", 18)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		_rush.add_theme_color_override(k, RED if short else (UIKit.GOLD if _rush_armed else UIKit.TEXT))

# ------------------------------------------------------------------------------------------------ the state
func _paint_all() -> void:
	_r = Research.read(d)
	if is_instance_valid(_coin_l):
		_coin_l.text = UIKit.num(int(d.get("coins", 0)))
	var left := Research.left_s(_r)
	_chip.visible = left >= 0
	_chip.text = ("READY" if left == 0 else Research.time_text(left)) if left >= 0 else ""
	var chip_ink := UIKit.GOLD if left == 0 else UIKit.CYAN   # ready is gold everywhere (the node, COLLECT, the Home badge)
	for st in ["normal", "hover", "pressed", "focus"]:
		_chip.add_theme_stylebox_override(st, UIKit.pill(Color(chip_ink, 0.16), 14, Vector2(10, 4)))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		_chip.add_theme_color_override(k, chip_ink)
	if left > 0:
		if _timer.is_stopped():
			_timer.start()
	else:
		_timer.stop()
	_paint_bench()
	_canvas.queue_redraw()

func _on_tick() -> void:
	_r = Research.read(d)
	var left := Research.left_s(_r)
	if left <= 0:
		Sfx.play("level")
		_paint_all()
		return
	_chip.text = Research.time_text(left)
	if _sel == String(_r.active):
		var n := Research.node_levels(_sel)
		_b_line.text = ("Level %d of %d  ·  " % [Research.next_level(_r, _sel), n] if n > 1 and not bool(_r.get("whole", false)) else "") + "%s left" % Research.time_text(left)
		if not _rush_armed:
			_paint_rush()
	_canvas.queue_redraw()

func _select(id: String, glide: bool) -> void:
	_sel = id
	_paint_bench()
	_canvas.queue_redraw()
	if glide:
		_pz.glide_to(_focus_of(id), maxf(_pz.zoom, OPEN_ZOOM) if _pz.zoom >= TAP_ZOOM else OPEN_ZOOM)

func _on_tap(w: Vector2) -> void:
	if _pz.to_screen(w).y < _top_inset() + SHADE_SOLID:   # under the top bar's dark shade (a missed chip, the gap): the bar's
		return
	if _pz.zoom < TAP_ZOOM:   # the overview: a tap zooms in on that spot
		_pz.glide_to(w, OPEN_ZOOM)
		return
	var best := ""
	var bd := 9999.0
	for id in ResearchTree.ORDER:
		var dd := wpos(String(id)).distance_to(w)
		if dd < radius(String(id)) + 10.0 and dd < bd:
			bd = dd
			best = String(id)
	if best == "":
		if _bench_open:
			_bench_to(false)
		return
	Sfx.play("tap")
	Haptic.tick()
	_select(best, false)
	_pop(best)

func _jump(b: String) -> void:
	var def: Dictionary = ResearchTree.BRANCHES[b]
	_pz.glide_to(g2w(Vector2(float(def.x), 3.2)), 0.9)

func _on_next() -> void:
	var id := Research.next_target(d, _r)
	if id == "":
		_toast("Everything is researched.")
		return
	_select(id, true)

func _pop(id: String) -> void:
	_pop_id = id
	if mo() == null or Perf.lite():
		return
	mo().drive(self, &"pop", 1.25, 1.0, MotionT.POP, func(x: float) -> void:
		_pop_k = x
		_canvas.queue_redraw())

# ------------------------------------------------------------------------------------------------ actions
func _on_start(id: String) -> void:
	d = Progress.read()
	var had := int(d.get("coins", 0))
	var why := Research.start(d, id)
	if why != "":
		Sfx.play("locked")
		Haptic.reject()
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("upgrade")
	Haptic.confirm()
	UIKit.count_up(_coin_l, had, int(d.get("coins", 0)), func(n: int): _coin_l.text = UIKit.num(n), 0.5)
	# the picture flies from the node into the bench's ring, then the bench takes it
	var from := _pz.to_screen(wpos(id))
	_paint_all()
	_select(id, false)
	if Perf.lite() or mo() == null:
		return
	var fly := TextureRect.new()
	fly.texture = Research.node_pic(id)
	fly.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fly.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly.size = Vector2(44, 44)
	fly.position = from - Vector2(22, 22)
	_fx.add_child(fly)
	var to := _b_pic.global_position + _b_pic.size * 0.5 - _fx.global_position - Vector2(22, 22)
	mo().to(fly, "position", to, MotionT.SPATIAL)
	mo().then(fly, "position", func() -> void:
		if is_instance_valid(fly):
			fly.queue_free()
		_b_pic.scale = Vector2(1.3, 1.3)
		mo().to(_b_pic, "scale", Vector2.ONE, MotionT.POP))

func _on_collect() -> void:
	d = Progress.read()
	var before := _open_now()
	var id := Research.collect(d)
	if id == "":
		return
	Progress.write(d)
	Sfx.play("claim")
	Haptic.confirm()
	_paint_all()
	_select(id, false)
	# (pgcard) the short completion effect on the bench: its name answers and the gain just collected rises off it in green
	var g_done := Research.node_gain(id)
	var lv_got := Research.node_levels(id) if Research.is_done(_r, id) else maxi(Research.levels_done(_r, id), 1)
	TabKit.upgrade_fx(_b_name, Research.gain_pct(Research.level_gain(id, lv_got)) if g_done.has("amt") else "")
	# the node pops; once ALL its levels are done its links light one after another, the nodes it opened fade in
	_pop(id)
	if not Research.is_done(_r, id):   # a level of it: the pop and the next pip are the news
		return
	var after := _open_now()
	_fresh = after.filter(func(x): return not before.has(x))
	_lit_id = id
	_lit_u = 0.0
	if mo() == null or Perf.lite():
		_lit_u = 1.0
		_fresh = []
		return
	mo().drive(self, &"lit", 0.0, 1.0, MotionT.VALUE, func(x: float) -> void:
		_lit_u = x
		_canvas.queue_redraw())

func _open_now() -> Array:
	var out: Array = []
	var r := Research.read(d)
	for nid in ResearchTree.ORDER:
		if Research.state(r, String(nid)) == "open":
			out.append(String(nid))
	return out

func _on_rush() -> void:
	d = Progress.read()
	_r = Research.read(d)
	if Research.left_s(_r) <= 0:
		return
	if not DevTools.on and int(d.get("crystals", 0)) < Research.rush_cost(_r):
		Sfx.play("locked")
		Haptic.reject()
		_toast("%d crystals needed" % Research.rush_cost(_r))
		return
	if not _rush_armed:   # crystals are precious: the first tap asks, the second spends
		_rush_armed = true
		_paint_rush()
		var rb := _rush
		get_tree().create_timer(3.0).timeout.connect(func():
			if is_instance_valid(rb) and rb == _rush and _rush_armed:
				_rush_armed = false
				_paint_rush())
		return
	var why := Research.rush(d)
	if why != "":
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("buy")
	_paint_all()

func _on_swap(id: String) -> void:
	d = Progress.read()
	var why := Research.swap(d, id)
	if why != "":
		Sfx.play("locked")
		Haptic.reject()
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("upgrade")
	Haptic.confirm()
	_paint_all()
	_pop(id)

func _toast(text: String) -> void:
	var l := UIKit.label(text, 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(0.02, 0.04, 0.09, 0.95), 16, Vector2(16, 10)))
	p.add_child(l)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.custom_minimum_size = Vector2(300, 0)
	_fx.add_child(p)
	get_tree().create_timer(2.2).timeout.connect(func() -> void:
		if not is_instance_valid(p):
			return
		if mo() == null:
			p.queue_free()
			return
		mo().to(p, "modulate:a", 0.0, MotionT.FADE_SLOW)
		mo().then(p, "modulate:a", func() -> void:
			if is_instance_valid(p):
				p.queue_free()))

# ------------------------------------------------------------------------------------------------ ALL BONUSES
# every total: the Lab's part, the Star Chart's part, and both together (the plan's section 5: six stats are shared)
const BONUS_ROWS := [
	["Hero damage", "damage", "damage", "lab_ammunition"],
	["Crit rate", "crit", "crit_rate", "lab_optics"],
	["Hero health", "hp", "hp_mult", "lab_field_medic"],
	["Base shield", "shield", "fortress", "lab_shield_cells"],
	["Base hull", "hull", "fortress", "lab_hull_alloy"],
	["Ability charge", "ability", "ability_haste", "lab_power_grid"],
	["Fight coins", "coins", "coins", "lab_salvage"],
	["Drone damage", "drone", "", "lab_drone_ai"],
	["Pierce chance", "pierce", "", "lab_ammunition"],
	["Building effect", "bld", "", "ic_base"],
	["Core Pulse charge", "pulse", "", "ic_energy"],
	["Drone fire rate", "drone_rate", "", "tab_drone"],
	["Patrol loot", "patrol", "", "patrol"],
	["Crit damage", "", "crit_dmg", "st_crit"],
	["Fire rate", "", "fire_rate", "st_rate"],
	["Gem XP", "", "gem_xp", "st_xp"],
]

func _bonus_sheet() -> void:
	var fr := UIKit.sheet_frame(self)
	var layer: Control = fr.layer
	layer.name = "BonusSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 6)
	UIKit.sheet_head(v, {"title": "All bonuses", "pic": Research.lab_pic(), "pic_px": 48, "pic_col": UIKit.CYAN, "sub": "Where %s's power comes from" % String(Heroes.ROSTER[Heroes.selected(Heroes.read(d))].name)})
	v.add_child(TabKit.ledger_view(d))   # (w2_polish 5: every source in one place, then the Lab and the Chart in detail)
	v.add_child(UIKit.title("LAB AND STAR CHART", 12, UIKit.SOFT))
	var lab := Research.bonus(d)
	var chart := Talents.totals(d)
	var head := _bonus_row("", "LAB", "CHART", "TOTAL", null, true)
	v.add_child(head)
	var n_before := v.get_child_count()
	for row in BONUS_ROWS:
		var lv: float = float(lab.get(String(row[1]), 0.0)) if String(row[1]) != "" else -1.0
		var cv: float = float(chart.get(String(row[2]), 0.0)) if String(row[2]) != "" else -1.0
		if lv <= 0.0 and cv <= 0.0:
			continue
		var tot := maxf(lv, 0.0) + maxf(cv, 0.0)
		v.add_child(_bonus_row(String(row[0]), _pc(lv), _pc(cv), _pc(tot), UIKit.ic(String(row[3]), "ic_lab"), false))
	var ks := Research.keys(d)
	if not ks.is_empty():
		v.add_child(UIKit.title("KEYSTONES", 12, UIKit.SOFT))
		for k in ks:
			var kl := UIKit.label("%s: %s" % [Research.node_name(String(k)), Research.node_text(String(k))], 12, UIKit.TEXT)
			kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(kl)
	if v.get_child_count() <= n_before:
		head.visible = false   # (no LAB / CHART / TOTAL heads over an empty table)
		v.add_child(UIKit.label("Nothing yet: research a node or chart a star.", 13, UIKit.SOFT))
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(x)

func _pc(v: float) -> String:
	if v <= 0.0:   # (nothing from this side: a dash, not "+0%")
		return "-"
	var p := v * 100.0
	return ("+%d%%" % roundi(p)) if absf(p - roundf(p)) < 0.05 else ("+%.1f%%" % p)

func _bonus_row(what: String, a: String, b: String, c: String, pic: Texture2D, head: bool) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var t := TextureRect.new()
	t.custom_minimum_size = Vector2(22, 22)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture = pic
	h.add_child(t)
	var nl := UIKit.label(what, 13, UIKit.TEXT)
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nl.clip_text = true
	h.add_child(nl)
	var cols := [a, b, c]
	for i in 3:
		var s: String = cols[i]
		var l := UIKit.title(s, 11 if head else 13, UIKit.SOFT if head else (UIKit.GOLD if i == 2 else UIKit.TEXT), HORIZONTAL_ALIGNMENT_RIGHT)
		l.custom_minimum_size = Vector2(62, 0)
		h.add_child(l)
	return h

# ------------------------------------------------------------------------------------------------ drawing the tree
func _draw_tree() -> void:
	var z := _pz.zoom
	var view := Rect2(Vector2.ZERO, _canvas.size).grow(90.0 * z)
	var breathe := 0.5 + 0.5 * sin(_amb_t * 2.4)
	# three soft light pools up the branches, and the branch names under them
	for b in ResearchTree.BRANCH_ORDER:
		var def: Dictionary = ResearchTree.BRANCHES[b]
		var col: Color = def.col
		for i in 3:
			var c := _pz.to_screen(g2w(Vector2(float(def.x), 1.5 + i * 2.2)))
			for k in 4:
				_canvas.draw_circle(c, (260.0 - k * 55.0) * z, Color(col, 0.018))
		var tp := _pz.to_screen(g2w(Vector2(float(def.x), -0.55)))
		var fs := maxi(roundi(15.0 * z), 9)
		_canvas.draw_string(_tfont, tp + Vector2(-150.0, fs * 0.4), String(def.long).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 300.0, fs, Color(col, 0.75))
	# the links: behind the nodes
	for id in ResearchTree.ORDER:
		for n in node_needs(String(id)):
			_draw_link(String(n), String(id), z, view)
	# the nodes
	for id in ResearchTree.ORDER:
		var p := _pz.to_screen(wpos(String(id)))
		if not view.has_point(p):
			continue
		_draw_node(String(id), p, z, breathe)
	_draw_shade()

func _link_pts(a: Vector2, b: Vector2, from_id: String, to_id: String) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var ga: Vector2 = ResearchTree.NODES[from_id].at
	var gb: Vector2 = ResearchTree.NODES[to_id].at
	var dx := absf(ga.x - gb.x)
	if dx < 2.2 and to_id != "K3":
		pts.append(a)
		pts.append(b)
		return pts
	# a long link between branches curves (K3's go up and over the top)
	var mid := (a + b) * 0.5
	var bend := Vector2(0.0, -absf(b.x - a.x) * (0.35 if to_id == "K3" else 0.12))
	var ctrl := mid + bend
	for i in 17:
		var t := float(i) / 16.0
		pts.append(a.lerp(ctrl, t).lerp(ctrl.lerp(b, t), t))
	return pts

func _draw_link(from_id: String, to_id: String, z: float, view: Rect2) -> void:
	var a := _pz.to_screen(wpos(from_id))
	var b := _pz.to_screen(wpos(to_id))
	if not view.intersects(Rect2(a, Vector2.ZERO).expand(b)):
		return
	var a_done := Research.is_done(_r, from_id)
	var b_st := Research.state(_r, to_id)
	var col := ResearchTree.col(to_id)
	var ink := Color(0.5, 0.56, 0.66, 0.16)
	var w := 2.0 * z
	if a_done and b_st == "done":
		ink = Color(col, 0.8)
		w = 3.5 * z
	elif a_done:
		ink = Color(col, 0.32)
		w = 2.5 * z
	if b_st == "dark":
		ink = Color(0.5, 0.56, 0.66, 0.1)
	# a node just collected: its links light one after another
	if from_id == _lit_id and _lit_u < 1.0:
		var kids := ResearchTree.children(from_id)
		var k := kids.find(to_id)
		var u := clampf(_lit_u * float(kids.size() + 1) - float(k), 0.0, 1.0)
		ink = ink.lerp(Color(col.lerp(Color.WHITE, 0.4), 1.0), (1.0 - u) * u * 4.0)
	var pts := _link_pts(a, b, from_id, to_id)
	if a_done and b_st == "done":
		_canvas.draw_polyline(pts, Color(col, 0.12), w * 3.0, true)
	_canvas.draw_polyline(pts, ink, maxf(w, 1.0), true)
	# a slow light runs into the running node
	if String(_r.active) == to_id and _amb_t > 0.0:
		var t := fmod(_amb_t * 0.45, 1.0)
		var i := int(t * float(pts.size() - 1))
		var f := t * float(pts.size() - 1) - float(i)
		var at := pts[i].lerp(pts[mini(i + 1, pts.size() - 1)], f)
		_canvas.draw_circle(at, 4.5 * z, Color(col, 0.35))
		_canvas.draw_circle(at, 2.2 * z, Color(1, 1, 1, 0.9))

func _hex(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 7:
		var a := -PI * 0.5 + TAU * float(i) / 6.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts

func _draw_node(id: String, p: Vector2, z: float, breathe: float) -> void:
	var st := Research.state(_r, id)
	var key := ResearchTree.is_key(id)
	var col := ResearchTree.col(id)
	var col2 := ResearchTree.col2(id)
	var r := radius(id) * z
	if id == _pop_id and _pop_k != 1.0:
		r *= _pop_k
	var fade := 1.0
	if _fresh.has(id) and _lit_u < 1.0:
		fade = 0.35 + 0.65 * _lit_u
	var can_pay := st == "open" and Research.why_not_start(d, _r, id) == ""
	# the glow behind it
	if st == "ready":
		for i in 3:
			_canvas.draw_circle(p, r * (1.5 - i * 0.15) + 4.0 * z * breathe, Color(UIKit.GOLD, 0.07 + 0.05 * breathe))
	elif can_pay:   # (pgcard: a DONE node has no glow any more; the glow belongs to what can be collected or started)
		_canvas.draw_circle(p, r * 1.3 + 3.0 * z * breathe, Color(col, 0.05 + 0.07 * breathe))
	# the body
	var fill := Color(0.03, 0.05, 0.10, 0.96)
	if st == "done":   # a green body on every branch (review: on Support an open node's pale green rim read as done)
		fill = Color(DONE_FILL.darkened(0.62), 0.97)
	elif st == "dark":
		fill = Color(0.02, 0.03, 0.06, 0.95)
	# (pgcard) THE STATE LANGUAGE ON A NODE (ui_states.gd part 1), never by colour alone:
	#   DONE    quiet: one calm green rim on its green body, no glow, no second ring; its sign is the badge with the tick
	#   NEXT    what you can start NOW: the branch colour as a strong outline, breathing softly (the glow above)
	#   OPEN    reachable but not payable yet (short of something, or the lab is busy): the same outline, fainter
	#   LOCKED  dark but readable: its picture and name lifted, the padlock its sign
	#   SELECTED the selection blue (a soft band and a ring), never white, never warm
	var rim := Color(0.5, 0.56, 0.66, 0.5)
	var rw := 2.0 * z
	match st:
		"open":
			rim = Color(col, 0.95 if can_pay else 0.55)
			rw = (3.0 if can_pay else 2.0) * z
		"running":
			rim = Color(1, 1, 1, 0.12)
			rw = 5.0 * z
		"ready":
			rim = UIKit.GOLD
			rw = 4.0 * z
		"done":
			rim = Color(DONE_GREEN, 0.7)
			rw = 2.5 * z
		"dark":
			rim = Color(0.4, 0.45, 0.55, 0.22)
	rim.a *= fade
	if key:
		var hx := _hex(p, r)
		_canvas.draw_colored_polygon(hx, fill)
		if String(ResearchTree.NODES[id].b).length() == 2 and st != "dark" and st != "locked" and st != "done":   # a cross keystone: two colours down the middle (done: all green)
			var left := PackedVector2Array([hx[3], hx[4], hx[5], hx[0]])
			var right := PackedVector2Array([hx[0], hx[1], hx[2], hx[3]])
			_canvas.draw_polyline(left, Color(col, rim.a), rw, true)
			_canvas.draw_polyline(right, Color(col2, rim.a), rw, true)
		else:
			_canvas.draw_polyline(hx, rim, rw, true)
		if st == "ready":   # a crown of light (a done keystone wears none: done is quiet)
			_canvas.draw_polyline(_hex(p, r + 5.0 * z), Color(rim, 0.35), 1.5 * z, true)
	else:
		_canvas.draw_circle(p, r, fill)
		_canvas.draw_arc(p, r, 0.0, TAU, 48, rim, rw, true)
	if st == "running":
		var s := Research.share(_r)
		_canvas.draw_arc(p, r, -PI * 0.5, -PI * 0.5 + TAU * s, maxi(int(48.0 * s), 3), col, 4.0 * z, true)
	# the picture
	var tex := Research.node_pic(id)
	if tex != null:
		var ps := r * (1.15 if key else 1.2)
		var mod := Color.WHITE
		match st:
			"locked":
				mod = Color(UIKit.LOCKED_TINT, 0.9) if key else Color(UIKit.LOCKED_TINT, 0.75)
			"dark":
				mod = Color(1, 1, 1, 0.16)
			"open":
				mod = Color(1, 1, 1, 0.9)
		mod.a *= fade
		_canvas.draw_texture_rect(tex, Rect2(p - Vector2(ps, ps) * 0.5, Vector2(ps, ps)), false, mod)
	if st == "locked":
		_lock(p + Vector2(r * 0.62, r * 0.62), z)
	if st == "done":
		_done_badge(p + Vector2(r * 0.7, -r * 0.7), z, fade)
	var pips := Research.node_levels(id) > 1 and st != "locked" and st != "dark"   # at every zoom (review: hidden on the overview, a part-way node looked untouched)
	if pips:
		_pips(id, st, p + Vector2(0.0, r), z, col, fade)
	# SELECTED: the selection blue, a soft band and a ring outside the node (its own state stays readable)
	if id == _sel:
		if key:
			_canvas.draw_polyline(_hex(p, r + 6.0 * z), Color(UIStates.SEL, 0.22), 7.0 * z, true)
			_canvas.draw_polyline(_hex(p, r + 7.0 * z), Color(UIStates.SEL, 0.95), 2.0 * z, true)
		else:
			_canvas.draw_arc(p, r + 6.0 * z, 0.0, TAU, 48, Color(UIStates.SEL, 0.22), 7.0 * z, true)
			_canvas.draw_arc(p, r + 7.0 * z, 0.0, TAU, 48, Color(UIStates.SEL, 0.95), 2.0 * z, true)
	# the words under it (readable from 0.75x; keystones' names always when big enough to read)
	var fs := roundi((12.0 if key else 11.0) * z)
	if fs >= 8:
		var name_ink := Color(UIKit.TEXT, 0.9 if st != "locked" else 0.72)
		if st == "dark":
			name_ink = Color(UIKit.SOFT, 0.5)
		var ty := p.y + r + (8.0 if key else (9.0 if pips else 6.0)) * z + fs   # (under the pips)
		var nw := (120.0 if key else 84.0) * z   # (a long name takes two lines, never runs into the next node's)
		var nm := Research.node_name(id)
		var name_w := (_tfont if key else _font).get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var two := _font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > nw
		var sub := ""
		var sub_ink := UIKit.SOFT
		match st:
			"running":
				sub = Research.time_text(Research.left_s(_r))
				sub_ink = UIKit.CYAN
			"ready":
				sub = "READY"
				sub_ink = UIKit.GOLD
			"dark":
				sub = "swap" if is_done_pick(Research.pick_taken(_r, id)) else ""   # (the other still running: nothing to swap yet)
			"open", "done":
				if not key:
					sub = _gain_short(id)
					sub_ink = DONE_GREEN if st == "done" else UIKit.SOFT
					# "+3%" OF WHAT (w1_prep, audit finding 13): the node he can research now, and the one he has
					# picked, say their stat in a word ("Hull +3%"); the rest keep the bare number, so the map stays calm
					if sub != "" and (st == "open" or id == _sel):
						var word := ResearchTree.stat_word(id)
						if word != "":
							sub = "%s %s" % [word, sub]
		var sub_on: bool = sub != "" and fs >= 9
		var sub_fs := maxi(fs, SUB_MIN_FS)
		# A SMALL DARK PLATE BEHIND THE WORDS (w1_prep, audit finding 13): the link lines ran through the labels ("Denser
		# Cells +3%" had a bright line through it); as the map's chips have one, so the words always read
		var plate_w: float = minf(name_w, nw)
		if two:
			plate_w = nw
		if sub_on:
			plate_w = maxf(plate_w, _tfont.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs).x)
		var plate_h: float = float(fs) * (2.0 if two else 1.0) + (1.0 if two else 0.0) + ((float(sub_fs) + 2.0 * z) if sub_on else 0.0) + 5.0 * z
		_canvas.draw_style_box(_label_plate(z), Rect2(p.x - plate_w * 0.5 - 5.0 * z, ty - float(fs) + 1.0 * z, plate_w + 10.0 * z, plate_h))
		_canvas.draw_multiline_string(_tfont if key else _font, Vector2(p.x - nw * 0.5, ty), nm, HORIZONTAL_ALIGNMENT_CENTER, nw, fs, 2, name_ink)
		if two:
			ty += fs + 1.0
		if sub_on:
			# (as big as the name, never under 10: "+3%" was 9 px, overnight UI review 2026-12-05)
			_canvas.draw_string(_tfont, Vector2(p.x - 90.0 * z, ty + fs + 2.0 * z), sub, HORIZONTAL_ALIGNMENT_CENTER, 180.0 * z, maxi(fs, SUB_MIN_FS), sub_ink)

# the plate behind a node's words: the page's dark, most of the way opaque, softly rounded (one box, re-used)
var _plate_sb: StyleBoxFlat
func _label_plate(z: float) -> StyleBoxFlat:
	if _plate_sb == null:
		_plate_sb = StyleBoxFlat.new()
		_plate_sb.bg_color = Color(UIKit.T_BG, 0.74)
		_plate_sb.anti_aliasing = true
	_plate_sb.set_corner_radius_all(maxi(roundi(6.0 * z), 2))
	return _plate_sb

# under a step node (only once it is open): its WHOLE gain ("+5%"), the same number open, part-way and done (review:
# a next-level number in the same spot read as the node's total); how far along it is shows in the pips, and each
# level's own gain on the bench
func _gain_short(id: String) -> String:
	var g := Research.node_gain(id)
	if not g.has("amt"):
		return ""
	return Research.gain_pct(float(g.amt))

# A NODE'S LEVELS as pips on the foot of its rim (plan section 13): done ones filled (the branch colour; all green
# once the node is done), the running one fills round with its timer (gold when ready), the rest dark with a rim
func _pips(id: String, st: String, c: Vector2, z: float, col: Color, fade: float) -> void:
	var n := Research.node_levels(id)
	var dn := Research.levels_done(_r, id)
	var pr := maxf(PIP_R * z, PIP_R_MIN)
	var gap := pr * 2.0 + maxf(3.5 * z, 2.0)
	var x0 := c.x - gap * float(n - 1) * 0.5
	for i in n:
		var pc := Vector2(x0 + gap * float(i), c.y)
		_canvas.draw_circle(pc, pr + maxf(1.6 * z, 1.0), Color(0.01, 0.02, 0.05, 0.95 * fade))   # a dark collar: it reads on the rim
		var ink := Color(0.62, 0.68, 0.78, 0.45)
		if st == "done":
			ink = DONE_GREEN
		elif i < dn:
			ink = col.lerp(Color.WHITE, 0.15)
		elif i == dn and st == "ready":
			ink = UIKit.GOLD
		if i == dn and st == "running":   # the running level fills round, clockwise, with its timer
			_canvas.draw_circle(pc, pr, Color(0.06, 0.09, 0.15, fade))
			var s := Research.share(_r)
			_canvas.draw_arc(pc, pr * 0.5, -PI * 0.5, -PI * 0.5 + TAU * maxf(s, 0.05), 16, Color(UIKit.CYAN, fade), pr, true)
			continue
		if ink.a < 0.5:   # still to do: a dark pip with a faint rim
			_canvas.draw_circle(pc, pr, Color(0.06, 0.09, 0.15, fade))
			_canvas.draw_arc(pc, pr, 0.0, TAU, 16, Color(ink, ink.a * fade), maxf(1.0 * z, 1.0), true)
		else:
			_canvas.draw_circle(pc, pr, Color(ink, fade))

# a done node's badge: a solid green disc with a dark edge (it stands off the node) and a thick white check
func _done_badge(c: Vector2, z: float, fade: float) -> void:
	var br := maxf(DONE_BADGE * z, DONE_BADGE_MIN)
	_canvas.draw_circle(c, br + maxf(2.0 * z, 1.2), Color(0.01, 0.03, 0.05, 0.92 * fade))
	_canvas.draw_circle(c, br, Color(DONE_FILL, fade))
	_canvas.draw_arc(c, br, 0.0, TAU, 32, Color(DONE_GREEN.lightened(0.25), 0.9 * fade), maxf(1.2 * z, 1.0), true)
	var pts := PackedVector2Array([c + Vector2(-0.48, 0.02) * br, c + Vector2(-0.13, 0.38) * br, c + Vector2(0.50, -0.36) * br])
	_canvas.draw_polyline(pts, Color(1, 1, 1, fade), maxf(0.26 * br, 1.6), true)

func _lock(c: Vector2, z: float) -> void:
	var ink := Color(0.75, 0.8, 0.9, 0.9)
	_canvas.draw_circle(c, 8.5 * z, Color(0.02, 0.03, 0.06, 0.95))
	_canvas.draw_arc(c + Vector2(0, -1.5) * z, 3.2 * z, PI, TAU, 10, ink, 1.6 * z, true)
	_canvas.draw_rect(Rect2(c + Vector2(-4.2, -1.2) * z, Vector2(8.4, 6.0) * z), ink)

# ------------------------------------------------------------------------------------------------ capture hooks
# CAP_CALL="_dbg_at|B-a|1.0|1": select a node, show the map there at that zoom, the bench pulled up (1) or not
func _dbg_at(id: String = "R", zs: String = "1.0", open_it: String = "0") -> void:
	if not ResearchTree.NODES.has(id):
		id = "R"
	_select(id, false)
	_pz.show_at(_focus_of(id), float(zs))
	if open_it == "1":
		await get_tree().process_frame
		await get_tree().process_frame
		_bench_to(true)

func _dbg_overview() -> void:
	_pz.show_at(_pz.world_size * 0.5, _pz.min_zoom)

func _dbg_bonuses() -> void:
	_bonus_sheet()

func _dbg_collect() -> void:
	_on_collect()
