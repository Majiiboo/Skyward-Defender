class_name UIKit
extends RefCounted
# Shared look for every menu screen (Gear, Modes, Quests, Store), so they all match
# Home's Glass look (glass.gd): see-through dark glass over the frosted world (hub
# Frost), a thin light-cyan edge and a faint sheen, gold for the main action, teal for
# secondary actions, purple for premium, rarity colours on tiles.

# ---- THE ONE TOKEN SET (DESIGN-DECISIONS.md row A8-1, approved by Rudy 8 Dec; values from DESIGN-BIBLE.md
# section 3). Every interface colour comes from these nine. "If it is drawn on the interface it is palette; if it
# glows inside the world it is the world's light": fight and world colours, element colours, rarity colours and
# Luna's art are NOT tokens. A shade that a surface needs (a raised button, a track, a disabled fill) is MIXED from
# these nine below, never a new colour.
const T_BG := Color(0.0353, 0.0588, 0.098)       # #090F19 background: the ground behind everything
const T_PANEL := Color(0.0824, 0.1373, 0.2)      # #152333 panel: cards, panels, sheets
const T_BORDER := Color(0.1882, 0.2588, 0.3255)  # #304253 the ONE 1 px structural border
const T_TEXT := Color(0.9059, 0.9294, 0.9569)    # #E7EDF4 primary text: names, numbers, labels
const T_TEXT2 := Color(0.6078, 0.6824, 0.7529)   # #9BAEC0 secondary text: quiet text, icons that are not a state
const T_GOLD := Color(0.8941, 0.7412, 0.3961)    # #E4BD65 primary action gold: the one main button, milestones, prices
const T_SELECT := Color(0.4745, 0.7333, 0.851)   # #79BBD9 selection blue: selected, focus
const T_UPGRADE := Color(0.4392, 0.7882, 0.6078) # #70C99B upgrade green: gains
const T_WARN := Color(0.8392, 0.4588, 0.4588)    # #D67575 warning red: errors, unmet, "something waits"
# mixes of the tokens (no new colours)
const T_RAISED := T_PANEL * 0.55 + T_BORDER * 0.45     # a raised button / socket on a panel (panel lifted toward the border)
const T_TRACK := T_PANEL * 0.35 + T_BORDER * 0.65      # the empty part of a bar, a closed pill on a panel
const T_INSET := T_BG * 0.5 + T_PANEL * 0.5            # a well sunk into a panel (a strip behind tabs, a value box)
const T_OFF_TEXT := Color(0.6078, 0.6824, 0.7529, 0.62) # secondary text, faded: the words on a switched-off button
const T_SEL_FILL := T_PANEL * 0.78 + T_SELECT * 0.22   # the SELECTED fill: a selected thing is never a border alone
const T_WARN_TEXT := T_WARN * 0.85 + T_TEXT * 0.15     # warning red as WORDS ("you cannot pay"): lifted a little toward the primary
# (T_WARN_TEXT:) text so it passes 4.5:1 on a raised button too (pure #D67575 there is 4.2:1; this is 4.9:1; review 8 Dec). Dots stay T_WARN.

# the names the whole game already uses, now pointing at the tokens
const CYAN := T_SELECT     # (was the hot cyan #4FE0FF: it retires from the interface; selection blue takes its jobs)
const PURPLE := Color(0.71, 0.55, 1.0)   # premium / Epic: a rarity colour, not a token
const GOLD := T_GOLD
const MUTED := T_TEXT2
const INK := T_BG          # dark marks drawn on gold (a tick, an arrow)

# ---- the CLEAN look (Rudy, 2026-11-09, mock-up "Round 2 · Clean"): flat cards, no gloss, no dark
# lip under buttons, pill tabs and chips, one gold button per screen, Oxanium for titles and
# numbers, Inter for everything else. CLEAN false = the older glass + Luna kit look.
const CLEAN := true
const CARD := T_PANEL      # the card colour
const CARD_HI := T_RAISED  # a raised button on a card
const TEXT := T_TEXT
const SOFT := T_TEXT2      # small quiet text
const GOLD_INK := T_BG     # DARK text on gold (row A8-1): the background token, 10.8:1 on the gold
static var _title_font: Font = null

# Oxanium 800: titles, big numbers, the main buttons
static func title_font() -> Font:
	if _title_font == null:
		_title_font = load("res://fonts/oxanium_heavy.tres")
	return _title_font

static func title(text: String, size_px: int = 22, col: Color = TEXT, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	size_px = maxi(size_px, 11)   # (2026-12-02 audit: nothing under 11 on a phone)
	var l := label(text, size_px, col, align)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_font_override("font", title_font())
	return l

# a flat pill (chips, tab strips, top-bar currencies)
static func pill(fill: Color, radius: int = 18, pad: Vector2 = Vector2(10, 4)) -> StyleBoxFlat:
	var s := box(fill, Color(0, 0, 0, 0), radius, 0)
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s
const RARITY := {
	"common": Color(0.55, 0.62, 0.75), "uncommon": Color(0.45, 0.95, 0.5), "rare": Color(0.25, 0.75, 1.0),
	"epic": Color(0.71, 0.55, 1.0), "legendary": Color(1.0, 0.8, 0.3),
	# gear sets (GearData.SETS): colour shows the set, never strength
	"ion": Color(0.2, 0.85, 1.0), "scavenger": Color(0.45, 1.0, 0.35), "void": Color(0.71, 0.45, 1.0),
	"nightmare": Color(1.0, 0.3, 0.3), "solar": Color(1.0, 0.85, 0.45), "frost": Color(0.6, 0.9, 1.0),
}

static func box(fill: Color, line: Color, radius: float = 12.0, width: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_border_width_all(width)
	s.border_color = line
	s.set_corner_radius_all(int(radius))
	s.anti_aliasing = true
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

static func glass(radius: float = 12.0) -> StyleBoxFlat:
	if CLEAN:
		# a flat card: no sheen, no bright edge, a soft shadow under it
		var c := box(Color(CARD, 0.94), T_BORDER, maxf(radius, 16.0))   # (tokens: the ONE 1 px structural border)
		c.shadow_color = Color(0, 0, 0, 0.25)
		c.shadow_size = 6
		c.shadow_offset = Vector2(0, 3)
		c.set_meta("surf", true)   # a card: it gets the card recipe wherever it is used (surface_hook)
		return c
	var s := box(Color(0.035, 0.06, 0.14, 0.5), Color(0.55, 0.85, 1.0, 0.26), radius)
	# the sheen: a lighter top edge, like the Home glass
	s.border_width_top = 1
	s.border_color = Color(0.55, 0.85, 1.0, 0.26)
	# the same lift as the cards (dev151): a soft drop shadow under every glass panel
	s.shadow_color = Color(0, 0, 0, 0.36)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 4)
	return s

static func panel(radius: float = 14.0) -> PanelContainer:
	var p := PanelContainer.new()
	if CLEAN:
		p.add_theme_stylebox_override("panel", glass(maxf(radius, 20.0)))
		return p
	# Luna's panel (round 2: gloss only in the corner, so it stretches to any height); big
	# radius = a pop-up window, which uses her popup piece
	if kit_ready("panel_glass"):
		p.add_theme_stylebox_override("panel", nine("panel_glass", 22.0, Vector2(12, 9)))
	else:
		p.add_theme_stylebox_override("panel", glass(radius))
	return p

static func label(text: String, size_px: int = 14, col: Color = Color.WHITE, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(size_px + (1 if size_px <= 13 else 0), 12))   # small text one size up and never under 12 (Rudy: too small, too thin; again after dev265: bigger and thicker)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# FLAVOUR + NUMBERS (Rudy 2026-12-02): under a short flavour line, a small quiet list of what you
# actually get ("+20% damage", "Cooldown 70 s"). Small, dim, one line each, never a paragraph.
const STAT_DIM := T_TEXT2   # (tokens: secondary text at full strength, so it passes 4.5:1)
static func stat_list(lines: Array, align: int = HORIZONTAL_ALIGNMENT_CENTER, size_px: int = 12, col: Color = STAT_DIM) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "StatList"
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ln in lines:
		if String(ln) == "":
			continue
		var l := label(String(ln), size_px, col, align)
		l.add_theme_font_size_override("font_size", size_px)   # (label() lifts small text a size: this list stays small on purpose)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	return v

static func header(text: String) -> Control:
	# Section header bar with an angled tag on the left (the style from the reference).
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	if CLEAN:   # a plain bold title, no bar
		if text == text.to_upper() and text.length() > 1:   # one case everywhere: "YOUR PARTS" reads "Your parts"
			text = text.substr(0, 1) + text.substr(1).to_lower()
		var t := title(text, 17, TEXT)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		return row
	if kit_ready("header_bar"):   # Luna's header bar: the angled tag is painted in
		var hp := PanelContainer.new()
		var hs := nine("header_bar", 10.0, Vector2(26, 2))
		hs.texture_margin_left = 56.0   # the painted angled tag stays whole
		hp.add_theme_stylebox_override("panel", hs)
		hp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hp.add_child(label(text, 15, Color(0.75, 0.97, 1.0)))
		row.add_child(hp)
		return row
	var tag := Control.new()
	tag.custom_minimum_size = Vector2(10, 26)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.draw.connect(func():
		tag.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 26), Vector2(4, 26)]), Color(CYAN, 0.8)))
	row.add_child(tag)
	var p := PanelContainer.new()
	var s := box(Color(CYAN, 0.10), Color(CYAN, 0.0), 0)
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_child(label(text, 15, Color(0.75, 0.97, 1.0)))
	row.add_child(p)
	return row

# Depth on every kit button (Rudy, dev172: "buttons are flat"): a drop shadow under it, a
# gloss on its top half, a darker band at the bottom and a thin light line on its top edge.
static func draw_bevel(c: CanvasItem, s: Vector2) -> void:
	if CLEAN:   # flat buttons (Rudy: no gloss, no black bar)
		return
	var clear := Color(1, 1, 1, 0.0)
	c.draw_polygon(PackedVector2Array([Vector2(2, 1), Vector2(s.x - 2, 1), Vector2(s.x - 2, s.y * 0.48), Vector2(2, s.y * 0.48)]),
		PackedColorArray([Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.14), clear, clear]))
	c.draw_polygon(PackedVector2Array([Vector2(2, s.y * 0.62), Vector2(s.x - 2, s.y * 0.62), Vector2(s.x - 2, s.y - 1), Vector2(2, s.y - 1)]),
		PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.2), Color(0, 0, 0, 0.2)]))
	c.draw_line(Vector2(9, 1.5), Vector2(s.x - 9, 1.5), Color(1, 1, 1, 0.26), 1.0, true)

static func _style_btn(b: Button, normal: StyleBoxFlat, _pressed: StyleBoxFlat, text_col: Color) -> void:
	lift(normal)   # the drop shadow
	normal.shadow_size = 6
	normal.shadow_offset = Vector2(0, 3)
	if CLEAN:   # a soft shadow only, so a button sits on the card without a dark band
		normal.shadow_color = Color(0, 0, 0, 0.22)
		normal.shadow_size = 4
		normal.shadow_offset = Vector2(0, 2)
	if not b.has_meta("bevel"):
		b.set_meta("bevel", true)
		b.draw.connect(func():
			if not b.disabled:
				draw_bevel(b, b.size)
			if bool(b.get_meta("ink_off", false)) != b.disabled:
				b.set_meta("ink_off", b.disabled)
				_ink.call_deferred(b, b.disabled))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", normal)   # (phase 2: no pressed swap; the press is the springs. _pressed is kept for the callers)
	b.add_theme_stylebox_override("disabled", box(Color(T_PANEL, 0.6), Color(T_BORDER, 0.6), 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_disabled_color", T_OFF_TEXT)
	press_fx(b)

# Labels laid over a kit button (a title with a cost row under it) are written in the
# button's dark ink; a disabled button turns dark, so they went dark on dark. While the
# button is disabled every dark label inside it is pale, and it gets its ink back after.
static func _ink(n: Node, off: bool) -> void:
	if not is_instance_valid(n):
		return
	for c in n.get_children():
		if c is Label:
			var l: Label = c
			if off:
				var col := l.get_theme_color("font_color")
				if col.get_luminance() < 0.35:
					l.set_meta("ink0", col)
					l.add_theme_color_override("font_color", Color(T_TEXT2, col.a))
			elif l.has_meta("ink0"):
				l.add_theme_color_override("font_color", l.get_meta("ink0"))
				l.remove_meta("ink0")
		elif c is TextureRect and c.has_meta("on_gold"):   # a coin tinted for gold: its own colours on the dark fill
			c.modulate = Color.WHITE if off else COIN_ON_GOLD
		_ink(c, off)

# A gold coin picture on a gold button or pill disappears into it: there it is drawn in a
# dark amber (the picture itself is untouched, only tinted). Pass an iconed() row.
const COIN_ON_GOLD := Color(0.5, 0.33, 0.04)
static func on_gold(row: Control) -> void:
	for c in row.get_children():
		if c is TextureRect:
			c.modulate = COIN_ON_GOLD
			c.set_meta("on_gold", true)

# A one-line label that must stay inside its box: the font steps down (to min_px) until the
# text fits the width it was given; what still does not fit is cut with an ellipsis.
static func fit(l: Label, min_px: int = 11) -> void:
	min_px = maxi(min_px, 11)   # (2026-12-02 audit: shrink no further than 11, then cut)
	var base := l.get_theme_font_size("font_size")
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.resized.connect(func():
		var f := l.get_theme_font("font")
		var px := base
		while px > min_px and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > l.size.x:
			px -= 1
		if px != l.get_theme_font_size("font_size"):
			l.add_theme_font_size_override("font_size", px))

# THE PRESS (MOTION-STANDARD.md 2.3 "Button press", phase 2): every kit button, and through press_hook every menu
# Button, answers a finger the same way, on springs (Motion):
#  - it squeezes to s = 1 - clamp(6 / max(w, h), 0.02, 0.05) with PRESS_IN (a 104 px tile 0.95, a full-width gold
#    button 0.98: the same felt depth on every size) and darkens to 0.9 with FADE;
#  - outside a scrolling list on touch-down; inside one PRESS_DELAY_MS later (Android's tap timeout), or at the
#    release if the tap was quicker, so a scroll never dents the card it starts on;
#  - it comes back with PRESS_OUT from where it is (one soft overshoot), the pressed look held PRESS_HOLD_MS at least;
#  - a scroll taking the touch cancels it: it comes back, no sound, no haptic, the button never fires;
#  - the sound and the haptic come with the confirmed tap (the release), never on touch-down;
#  - a DISABLED button tapped gives the "no": a POP dip to 0.97 and back, the soft "no" sound, Haptic.reject().
# The press look comes only from the springs: press_fx makes the hover and pressed styleboxes the normal one
# (Godot swapped those in one frame: a hard cut, and hover stuck after a tap on a touch screen). Toggle buttons
# keep their pressed box (it means "on" there).
# The Motion autoload, reachable from static code and from scripts compiled before the autoloads exist (a test run
# with --script): its tokens are MotionT.SPATIAL ..., the running node is mo().
const MotionT := preload("res://motion.gd")
static var _mo: MotionT = null
static func mo() -> MotionT:
	if _mo == null or not is_instance_valid(_mo):
		var tree := Engine.get_main_loop() as SceneTree
		_mo = tree.root.get_node_or_null("Motion") as MotionT if tree != null else null
	return _mo

const PRESS_DELAY_MS := 90
const PRESS_HOLD_MS := 70
const PRESS_NO := 0.97

static func press_fx(b: Button) -> void:
	if b == null or b.has_meta("press_fx"):
		return
	b.set_meta("press_fx", true)
	b.pivot_offset = b.size * 0.5
	b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
	b.button_down.connect(func() -> void: _press_down(b))
	b.button_up.connect(func() -> void: _press_up(b))
	b.pressed.connect(func() -> void: _press_fired(b))
	b.gui_input.connect(func(ev: InputEvent) -> void: _press_no(b, ev))
	_unswap(b)

# hover / pressed = normal (non-toggle buttons): read once now and again at the first touch (a page may style
# its button after press_fx ran)
static func _unswap(b: Button) -> void:
	if b.toggle_mode or not b.has_theme_stylebox_override("normal"):
		return
	var n: StyleBox = b.get_theme_stylebox("normal")
	for st in ["hover", "pressed", "hover_pressed"]:
		if b.get_theme_stylebox(st) != n:
			b.add_theme_stylebox_override(st, n)
	if b.has_theme_color_override("font_color"):
		var fc: Color = b.get_theme_color("font_color")
		for c in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			if b.get_theme_color(c) != fc:
				b.add_theme_color_override(c, fc)

# (w1_motion, 10 Dec: ONE press size for every button, MotionT.PRESS_SCALE = 0.97, down in 0.06 s and back in 0.10 s
# with no bounce. It used to run from 0.95 for a small tile to 0.98 for a full-width button, and spring back with an
# overshoot. `_b` is kept so nothing that calls it changes.)
static func press_depth(_b: Control) -> float:
	return MotionT.PRESS_SCALE

# is the button inside something that scrolls (its squeeze waits for the tap timeout there)?
static func _in_scroller(b: Node) -> bool:
	var n := b.get_parent()
	while n != null:
		if n is KineticScroll or n is TabPager:
			return true
		n = n.get_parent()
	return false

static func _press_down(b: Button) -> void:
	_unswap(b)
	_tapped = b
	_tapped_ms = Time.get_ticks_msec()
	b.set_meta("press_held", true)
	b.set_meta("press_in", -1)
	if not _in_scroller(b) or not b.is_inside_tree():
		_squeeze(b)
		return
	b.get_tree().create_timer(float(PRESS_DELAY_MS) / 1000.0).timeout.connect(_press_late.bind(weakref(b)))

# (timers hold the button weakly: a page freed meanwhile takes its buttons with it, and nothing is left to call)
static func _press_late(w: WeakRef) -> void:
	var b := w.get_ref() as Button
	if b != null and bool(b.get_meta("press_held", false)) and int(b.get_meta("press_in", -1)) < 0:
		_squeeze(b)

static func _unsqueeze_late(w: WeakRef) -> void:
	var b := w.get_ref() as Button
	if b != null and not bool(b.get_meta("press_held", false)):
		_unsqueeze_now(b)

static func _squeeze(b: Button) -> void:
	if not is_instance_valid(b):
		return
	b.pivot_offset = b.size * 0.5
	b.set_meta("press_in", Time.get_ticks_msec())
	var s := press_depth(b)
	mo().to(b, "scale", Vector2(s, s), MotionT.PRESS_IN)
	mo().to(b, "self_modulate", Color(0.9, 0.9, 0.9, b.self_modulate.a), MotionT.FADE)

static func _press_up(b: Button) -> void:
	b.set_meta("press_held", false)
	if int(b.get_meta("press_in", -1)) >= 0:
		_unsqueeze(b)

# back to rest with PRESS_OUT from the current scale and speed; never before the press look was shown PRESS_HOLD_MS
static func _unsqueeze(b: Button) -> void:
	if not is_instance_valid(b):
		return
	var left := PRESS_HOLD_MS - (Time.get_ticks_msec() - int(b.get_meta("press_in", 0)))
	if left > 4 and b.is_inside_tree():
		b.get_tree().create_timer(float(left) / 1000.0).timeout.connect(_unsqueeze_late.bind(weakref(b)))
		return
	_unsqueeze_now(b)

static func _unsqueeze_now(b: Button) -> void:
	b.set_meta("press_in", -1)
	mo().to(b, "scale", Vector2.ONE, MotionT.PRESS_OUT)
	mo().to(b, "self_modulate", Color(1, 1, 1, b.self_modulate.a), MotionT.FADE)

# the confirmed tap: sound and haptic here; a tap too quick for the scroller's delay still shows a whole press
static func _press_fired(b: Button) -> void:
	Sfx.play("tap")
	if maxf(b.size.x, b.size.y) < 48.0:
		Haptic.tick()
	else:
		Haptic.tap()
	if int(b.get_meta("press_in", -1)) < 0:
		_squeeze(b)
		_unsqueeze(b)

# the "no" of a disabled button: a POP dip to PRESS_NO and back (an impulse, the spring brings it home)
# Only for a TAP: armed on the press, disarmed once the finger travels past Gesture.SLOP (a scroll that began on
# the greyed tile; review 2026-12-03: a flick of the Store list played the "locked" sound).
static func _press_no(b: Button, ev: InputEvent) -> void:
	if not b.disabled:
		return
	if ev is InputEventMouseMotion:
		if b.has_meta("no_at") and Gesture.past_slop((ev as InputEventMouseMotion).global_position - (b.get_meta("no_at") as Vector2)):
			b.remove_meta("no_at")
		return
	if not (ev is InputEventMouseButton):
		return
	var mb := ev as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed:
		b.set_meta("no_at", mb.global_position)
		return
	var armed := b.has_meta("no_at") and not Gesture.past_slop(mb.global_position - (b.get_meta("no_at") as Vector2))
	if b.has_meta("no_at"):
		b.remove_meta("no_at")
	if not armed or not Rect2(Vector2.ZERO, b.size).has_point(mb.position):
		return
	b.pivot_offset = b.size * 0.5
	mo().kick(b, "scale", (PRESS_NO - 1.0) / POP_PEAK, MotionT.POP)
	Sfx.play("locked")
	Haptic.reject()

# a POP spring (k 800, z 0.6) kicked from rest with speed v peaks at v * POP_PEAK: pulse and the "no" dip size
# their kick from it (worked out from the spring's exact solution)
const POP_PEAK := MotionT.POP_PEAK

# A DRAWN TAP TARGET PRESSES TOO (w1_motion, AUDIT-au_motion.md finding 10). A Campaign node, an Expedition platform,
# a Trophy Wall item, a bottom-bar icon are drawn by their page, not Buttons, so the press hook never reached them.
#   UIKit.press_drawn(who, key, true)    the finger went down on the item called `key`
#   UIKit.press_drawn(who, key, false)   it came up or left (always send this, tap or not)
#   UIKit.pressed_k(who, key)            0..1 while it is held and as it springs back: the page's _draw scales the
#                                        item by UIKit.pressed_scale(who, key) and may darken it a little
#   UIKit.tap_drawn()                    the tap counted: the house tap sound and the phone's tick
# `who` is the CanvasItem that draws it (it is asked to redraw each step); `key` any name or number of the item.
# The same times as a button: down in T_PRESS, back in T_RELEASE, held at least PRESS_HOLD_MS, no bounce.
static func press_drawn(who: CanvasItem, key: Variant, down: bool) -> void:
	if who == null or not is_instance_valid(who) or mo() == null:
		return
	var id := "press_%s" % str(key)
	if not who.has_meta("press_drawn"):
		who.set_meta("press_drawn", {})
	var book: Dictionary = who.get_meta("press_drawn")
	var paint := func(x: float) -> void:
		if is_instance_valid(who):
			book[id] = clampf(x, 0.0, 1.0)
			who.queue_redraw()
	if down:
		book[id + "_ms"] = Time.get_ticks_msec()
		var s := mo().drive(who, StringName(id), float(book.get(id, 0.0)), 1.0, MotionT.PRESS_IN, paint)
		if s != null:
			s.eps = 0.002
		return
	var left := PRESS_HOLD_MS - (Time.get_ticks_msec() - int(book.get(id + "_ms", 0)))
	var up := func() -> void:
		if is_instance_valid(who):
			var s2 := mo().drive(who, StringName(id), float(book.get(id, 0.0)), 0.0, MotionT.PRESS_OUT, paint)
			if s2 != null:
				s2.eps = 0.002
	if left > 4 and who.is_inside_tree():
		who.get_tree().create_timer(float(left) / 1000.0).timeout.connect(up)
	else:
		up.call()

static func pressed_k(who: CanvasItem, key: Variant) -> float:
	if who == null or not is_instance_valid(who) or not who.has_meta("press_drawn"):
		return 0.0
	return float((who.get_meta("press_drawn") as Dictionary).get("press_%s" % str(key), 0.0))

# the size to draw a pressed item at (1 at rest, MotionT.PRESS_SCALE held down)
static func pressed_scale(who: CanvasItem, key: Variant) -> float:
	return lerpf(1.0, MotionT.PRESS_SCALE, pressed_k(who, key))

# the tap on a drawn target counted: the same sound and tick a button gives
static func tap_drawn(small: bool = true) -> void:
	Sfx.play("tap")
	if small:
		Haptic.tick()
	else:
		Haptic.tap()

# a switch or a check box answers in the hand (its knob is its press look; it had the tap sound and no tick)
static func _toggle_tick(n: Node) -> void:
	if n is BaseButton and not n.has_meta("toggle_tick"):
		n.set_meta("toggle_tick", true)
		(n as BaseButton).toggled.connect(func(_on: bool) -> void:
			Sfx.play("toggle")   # (a named hook: silent until the sound pass makes it)
			Haptic.tick())

# EVERY MENU BUTTON gets the press (it replaces MenuAnim, which only reached Home): hooked once on the tree like
# surface_hook. Not: the bottom bar (Nav*: the dock animates its own), check boxes and switches (their knob is
# the answer), a button marked "no_press", anything inside a fight (the fight keeps its own feel).
static func press_hook(tree: SceneTree) -> void:
	if tree == null or tree.root.has_meta("press_hook"):
		return
	tree.root.set_meta("press_hook", true)
	tree.node_added.connect(func(n: Node) -> void:
		if n is Button and not n.has_meta("press_fx"):
			_press_auto_late.call_deferred(weakref(n)))

# every button already under `root` (a page built before the hook was in place)
static func press_all(root: Node) -> void:
	if root == null:
		return
	for n in root.find_children("*", "Button", true, false):
		_press_auto(n)

static func _press_auto_late(w: WeakRef) -> void:
	var n := w.get_ref() as Node
	if n != null:
		_press_auto(n)

static func _press_auto(n: Node) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree() or n.has_meta("press_fx") or n.has_meta("no_press"):
		return
	if n is CheckBox or n is CheckButton:
		_toggle_tick(n)   # (w1_motion: no squeeze, its knob is the answer; it ticks in the hand)
		return
	if String(n.name).begins_with("Nav"):
		return
	if _is_dim(n as Button):
		return
	var up := n.get_parent()
	while up != null:
		if up.scene_file_path.ends_with("battle.tscn") or up.has_meta("no_press"):
			return
		up = up.get_parent()
	press_fx(n as Button)

# a full-screen dim (the tap-outside-to-close of a sheet, a pop-up, a reward, the pod opening): anchored to the
# whole of a layer that is itself full-screen. It is an overlay, not a button: no press, no tap sound (review
# 2026-12-03: the dim shrank on touch and showed undimmed bands at its edges). The same shape AppGuard.close_top_sheet
# knows a dim by.
static func _is_dim(b: Button) -> bool:
	if b == null:
		return false
	if not _full_rect(b):
		return false
	var up := b.get_parent()
	return not (up is Control) or _full_rect(up as Control) or up.get_parent() is Viewport

static func _full_rect(c: Control) -> bool:
	return c.anchor_left < 0.01 and c.anchor_top < 0.01 and c.anchor_right > 0.99 and c.anchor_bottom > 0.99

# ---- MOTION, one place (2026-12-02 motion pass, Rudy: "smoothness overall") ----
# The house timings and eases. New motion should use these so every page moves alike.
# (w1_motion, 10 Dec: these three now only NAME tokens of motion.gd; the numbers live there and nowhere else)
const T_QUICK := MotionT.T_SELECT   # a small answer to a tap (a chip, a tint)
const T_MOVE := MotionT.T_PAGE      # something moves to a new place (a page sliding in)
const T_BAR := MotionT.T_UPGRADE    # a bar or a number glides to its value
# ease with a small overshoot (the same curve as the bottom bar's notch, nav_dock.gd _back_out)
static func back_out(t: float) -> float:
	var c := 1.05   # one soft settle, no second wobble
	var u := t - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u
# a per-frame "chase": the share of the gap to close this frame, the same speed at 30, 60 or 120 fps
# (rate 13.4 = 0.2 a frame at 60 fps)
static func chase(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)

# A bar arrives at its value instead of being drawn there: it glides up from `from` (0 by default) on a VALUE
# spring (phase 2). A second glide while it still moves keeps rolling from where it is (no restart). Battery
# saver: drawn at its value. Works for ProgressBar and TextureProgressBar. (`_secs` is no longer used: the
# spring's own time, 0.38 s, is the house time for every value.)
static func glide_bar(bar: Range, from: float = 0.0, _secs: float = T_BAR) -> void:
	if bar == null or Perf.lite() or DisplayServer.get_name() == "headless":
		return
	var to: float = bar.value
	var rolling := mo().moving(bar, "@glide")
	if is_equal_approx(to, from) and not rolling:
		return
	bar.step = 0.0   # (a whole-number step would make it tick instead of glide)
	var go := func() -> void:
		if not is_instance_valid(bar):
			return
		var s := mo().drive(bar, &"glide", from, to, MotionT.VALUE, func(x: float) -> void:
			if is_instance_valid(bar):
				bar.value = x)
		if s != null:
			s.eps = maxf((bar.max_value - bar.min_value) * 0.001, 0.0001)
			bar.value = s.x   # (rolling on: it shows where the spring is, never a frame of the end value)
	if bar.is_inside_tree():
		go.call()
	else:
		bar.value = from
		bar.tree_entered.connect(go, CONNECT_ONE_SHOT)

# Entrance (dev145): the children of a container rise and fade in one after another, so a
# page or a tab's content arrives instead of appearing. Call after filling the container.
# RULE (Rudy 2026-11-26, "the page feels like it refreshes every time you click something"): an entrance
# plays when you ARRIVE at a page or a tab, never after a tap inside it. A handler that changed something
# updates that thing; it does not call this. `from` = only the children from that index on (the part
# under a row of sub-tabs, when a sub-tab is switched: reveal_under).
# SUB-TAB SWIPE (tab_strip.gd, 2026-12-04): while a swipe opens a sub-tab its body slides in whole under the finger's
# motion, so the page's own entrance (reveal, slide_in, swap_in, fade_rows) stays out: a body still see-through while
# it slides in reads as a page popping in late
static var swipe_in := false

# (w1_motion, 10 Dec; AUDIT-au_motion.md finding 6: "lists arrive in a slow trickle, and each page has its own speed".)
# THE ONE LIST ENTRANCE: Motion.list_in. Each row fades in and rises MotionT.RISE units, MotionT.STAGGER (25 ms) after
# the row before, and the LAST row starts no later than MotionT.STAGGER_MAX (0.12 s) after the first, so a list of
# twelve is in as quickly as a list of four (it was 35 ms a row with no limit: the twelfth row began at 0.39 s).
# `_stagger` and `_rise` are kept so no page's call changes; the numbers are motion.gd's.
static func reveal(box: Node, _stagger: float = 0.035, _rise: float = 14.0, from: int = 0) -> void:
	if box == null or not box.is_inside_tree() or swipe_in or mo() == null or mo().still():
		return   # (not on screen: nothing to animate, and nothing may be left see-through for ever)
	var items: Array = []
	for c in box.get_children():
		if c.get_index() < from:
			continue
		if c is Control and c.visible:
			items.append(c)
	mo().list_in(items)   # (each row is see-through from now, and its place is read as its own move begins)

# A sub-tab was switched: only what sits UNDER the row of sub-tabs arrives; everything above it, and the row
# itself, stays where it is. With no sub-tab row in the box nothing is animated.
static func reveal_under(box: Node) -> void:
	var at := -1
	for c in box.get_children():
		if c.has_meta("sub_tabs"):
			at = c.get_index()
	if at >= 0:
		reveal(box, 0.0, 0.0, at + 1)

# ---- motion pass, part two (2026-11-28): what a TAP may move ----
# The rule above stands (no entrance after a tap). These are the small moves a tap may make: the thing that
# changed answers, in 0.15-0.2 s, and nothing else on the page stirs. Battery saver (Perf.lite) skips them all.

# A tab or sub-tab was switched: the children of `box` from index `from` on arrive TOGETHER (no stagger), a few
# px from the side the tab lies on (dir 1 = the new tab is to the right, -1 = to the left, 0 = fade only).
static func slide_in(box: Node, dir: int = 0, from: int = 0, px: float = 14.0) -> void:
	if Perf.lite() or not box.is_inside_tree() or swipe_in or mo() == null or mo().still():
		return
	var items: Array = []
	for c in box.get_children():
		if c.get_index() >= from and c is Control and c.visible:
			c.modulate.a = 0.0
			mo().fade_to(c, 1.0, MotionT.T_SELECT)   # the fade starts on the very next frame: no empty frame
			items.append(c)
	if items.is_empty() or dir == 0 or px == 0.0:
		return
	await box.get_tree().process_frame   # let the container lay them out first, then the slide
	for c in items:
		if not is_instance_valid(c) or c.is_queued_for_deletion() or c.has_meta("sub_slide"):   # (a sub-tab swipe slides it itself)
			continue
		mo().slide_from(c as Control, Vector2(MotionT.RISE * signf(dir), 0.0), MotionT.T_TAB)   # (a tab's time, the one entrance distance)

# slide_in for what sits under a row of sub-tabs (the row and everything above it stay put)
static func slide_under(box: Node, dir: int = 0) -> void:
	var at := -1
	for c in box.get_children():
		if c.has_meta("sub_tabs"):
			at = c.get_index()
	if at >= 0:
		slide_in(box, dir, at + 1)

# ONE control was rebuilt with new content (a card after a choice, a line of words): it fades up, optionally
# a few px from a side or from below (rise).
static func swap_in(ctl: Control, dir: int = 0, rise: float = 0.0, _secs: float = 0.18) -> void:
	if Perf.lite() or ctl == null or swipe_in or mo() == null or mo().still():
		return
	ctl.modulate.a = 0.0
	if not ctl.is_inside_tree():
		await ctl.tree_entered   # (not `ready`: it comes once in a node's life, so a control added again would stay see-through)
	mo().fade_to(ctl, 1.0, MotionT.T_SELECT)   # the fade starts at once: no empty frame
	if dir == 0 and rise == 0.0:
		return
	await ctl.get_tree().process_frame   # the move waits for the container to place it
	if not is_instance_valid(ctl) or ctl.is_queued_for_deletion() or ctl.has_meta("sub_slide"):   # (a sub-tab swipe slides it itself)
		return
	mo().slide_from(ctl, Vector2(MotionT.RISE * signf(dir), MotionT.RISE * signf(rise)), MotionT.T_TAB)

# The one tile / number that changed answers the tap: a quick swell that settles, a moment brighter.
static func pulse(ctl: Control, amount: float = 1.06) -> void:
	if Perf.lite() or ctl == null or not is_instance_valid(ctl):
		return
	if not ctl.is_inside_tree():
		await ctl.tree_entered
	await ctl.get_tree().process_frame   # after the container has given it its size
	if not is_instance_valid(ctl) or ctl.is_queued_for_deletion():
		return
	# (w1_motion) Motion.answer: it swells to about `amount` and comes back with NO bounce (an ordinary answer to a
	# tap; the bounce is kept for real rewards: Motion.bump, Motion.pop), from wherever it is (a second pulse adds to
	# the first, never restarts it); the brightness comes back with FADE
	mo().answer(ctl, amount)
	var was: Color = ctl.get_meta("pulse_base") if mo().moving(ctl, "modulate") and ctl.has_meta("pulse_base") else ctl.modulate
	ctl.set_meta("pulse_base", was)
	ctl.modulate = Color(was.r * 1.35, was.g * 1.35, was.b * 1.35, was.a)
	mo().to(ctl, "modulate", was, MotionT.FADE)

# A whole layer was rebuilt (a full page that redraws itself after a tap): the new one fades in OVER the old
# one, which is freed when it is covered. What did not change does not flicker (same pixels under and over);
# what changed cross-fades. With no old layer the new one simply fades in.
static func cross_fade(old: Node, fresh: Control, _secs: float = 0.16) -> void:
	var has_old := old != null and is_instance_valid(old) and not old.is_queued_for_deletion()
	if Perf.lite() or not fresh.is_inside_tree() or DisplayServer.get_name() == "headless":
		if has_old:
			old.queue_free()
		return
	fresh.modulate.a = 0.0
	var tw: Tween = mo().fade_to(fresh, 1.0, MotionT.T_SELECT)
	if has_old:
		if tw != null:
			tw.tween_callback(old.queue_free)
		else:
			old.queue_free()

# The place of a control inside `box` as child numbers ("2/0/1"), and the control at such a place: how a page
# that refills itself finds the tile that was tapped again (pulse it). "" / null when there is none.
static var _tapped: Button = null   # the kit button last pressed (press_fx), and when
static var _tapped_ms := 0

# where in `box` the button just tapped sits ("" when the tap was elsewhere or over a second ago): call BEFORE
# the refill, then pulse(at_place(box, place), 0.95) after it, and the new tile springs back as the old one would
static func tapped_place(box: Node) -> String:
	if _tapped == null or not is_instance_valid(_tapped) or Time.get_ticks_msec() - _tapped_ms > 1000:
		return ""
	return place_of(box, _tapped)

static func place_of(box: Node, n: Node) -> String:
	var parts: Array = []
	var at := n
	while at != null and at != box:
		parts.push_front(str(at.get_index()))
		at = at.get_parent()
	return "/".join(parts) if at == box and not parts.is_empty() else ""

static func at_place(box: Node, place: String) -> Control:
	if place == "":
		return null
	var at: Node = box
	for p in place.split("/"):
		var i := int(p)
		if i >= at.get_child_count():
			return null
		at = at.get_child(i)
	return at as Control

# Empty a container for refilling WITHOUT the old and the new children sharing it for a frame (queue_free
# alone leaves the old ones in the layout until the end of the frame).
static func clear(box: Node) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()

# A light sweep across a gold button every few seconds (dev145): a thin bright band
# slides over it, clipped to the button, so the main action catches the eye.
static func sheen(b: Button) -> void:
	if b.has_meta("sheen") or Perf.lite() or (mo() != null and mo().reduced):   # (review of w1_motion: no sweeping band under Reduce motion either)
		return
	b.set_meta("sheen", true)
	b.clip_contents = true
	var band := Control.new()
	band.name = "Sheen"
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.set_anchors_preset(Control.PRESET_FULL_RECT)
	var x := [-0.4]
	band.draw.connect(func():
		var w := band.size.x
		var h := band.size.y
		var cx: float = x[0] * w
		var pts := PackedVector2Array([Vector2(cx - 18, 0), Vector2(cx + 10, 0), Vector2(cx - 10, h), Vector2(cx - 38, h)])
		band.draw_colored_polygon(pts, Color(1, 1, 1, 0.22)))
	b.add_child(band)
	var tw := b.create_tween().set_loops()
	MotionT.eased_m(tw.tween_method(func(v: float): x[0] = v; band.queue_redraw(), -0.4, 1.4, MotionT.T_MOMENT), MotionT.CONT)
	tw.tween_interval(2.6)

# A gold button that WAITS (ASCEND while its needs are being collected: DESIGN-DECISIONS.md 0.1, R6) stands still: its
# sweep is hidden, and shown again when the button is a plain repeatable action (LEVEL UP).
static func sheen_show(b: Button, on: bool) -> void:
	if b == null:
		return
	var band := b.get_node_or_null("Sheen") as Control
	if band != null:
		band.visible = on

# an icon with a number beside it (coins, crystals, parts)
static func amount(icon: Texture2D, n: int, col: Color, px: float = 18.0, font: int = 13) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var tr := TextureRect.new()
	tr.texture = icon
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(tr)
	var nl := label(num(n), font, col)
	h.add_child(nl)
	h.set_meta("amount_n", n)
	if icon != null and px == 18.0 and font == 13 and (col == GOLD or col == CYAN):   # a page's TOTAL (the wallet's two rows, Heroes' coins)
		steady_num(nl)   # (w2_polish 2: a total keeps its width as it counts and after: nothing beside it moves)
		_total_replace(h, icon, n)
	return h

# A TOTAL COUNTS EVEN WHEN ITS PAGE REBUILDS IT (w1_motion, 10 Dec; AUDIT-au_motion.md finding 2: "coins ... jump
# instead of counting"). Heroes, Base, Drone and Forge throw their coin counter away and build a new one on every
# spend, so the number jumped (900 to 810 in one frame). A total (the standard coin or crystal amount at the top of a
# page) that takes the place of one still standing with ANOTHER number starts at that number and COUNTS to its own
# (Motion.roll, the one count-up) with one small answer of the row. Not when the one before was built a blink ago: a
# page that repaints its total every frame is counting by itself (Quests), and a second count on top would only lag
# it. `total_plain` = true while a total must simply show its number (Rewards.small puts the old total back first).
static var total_plain := false
static var _total_last := {}       # the icon's id -> [WeakRef of the row built last with it, when (msec)]
const WALLET_OWN_MS := 120         # a total rebuilt sooner than this after the last one is being counted by its page

static func _total_replace(h: HBoxContainer, icon: Texture2D, n: int) -> void:
	var id := icon.get_instance_id()
	var rec: Array = _total_last.get(id, [])
	var now := Time.get_ticks_msec()
	var old: Node = (rec[0] as WeakRef).get_ref() as Node if rec.size() == 2 else null
	if old != null and is_instance_valid(old) and not total_plain and now - int(rec[1]) > WALLET_OWN_MS and mo() != null and not mo().still():
		var was := int(old.get_meta("amount_n", n))
		if was != n:
			(h.get_child(1) as Label).text = num(was)
			h.ready.connect(func() -> void: _total_roll(h, was, n), CONNECT_ONE_SHOT)
	_total_last[id] = [weakref(h), now]

static func _total_roll(h: HBoxContainer, was: int, n: int) -> void:
	var l := h.get_child(1) as Label
	if l == null:
		return
	var f := l.get_theme_font("font")
	var px := l.get_theme_font_size("font_size")
	l.custom_minimum_size.x = maxf(l.custom_minimum_size.x, ceilf(maxf(f.get_string_size(num(was), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x, f.get_string_size(num(n), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + (0.0 if l.has_meta("steady") else 4.0)))
	count_up(l, was, n, func(v: int) -> void: l.text = num(v))
	pulse(h, MotionT.BUMP)

# (w2_polish 2) STEADY NUMBERS. A number that changes (a wallet, a price on a button) must not push what stands beside
# it. Two parts: TABULAR FIGURES (every digit as wide as an 8: Inter has them as its "tnum" feature, measured: "1111"
# 28 -> 42 units at 16 px, as wide as "8888"; Oxanium's digits are tabular already), and a SLOT: the label is never
# narrower than `slot` in that font, so 900 -> 810, and 90 -> 120 inside "8888", keep one width.
const STEADY_SLOT := "8888"
static var _tnum := {}   # a font's instance id -> its tabular FontVariation
static func tabular_font(f: Font) -> Font:
	if f == null:
		return f
	var id := f.get_instance_id()
	if not _tnum.has(id):
		# (a FontVariation is copied with the feature added: wrapped in a second variation it lost its own weight axis,
		# and Oxanium 800 printed the price thin)
		var fv: FontVariation = (f as FontVariation).duplicate() if f is FontVariation else FontVariation.new()
		if not (f is FontVariation):
			fv.base_font = f
		var feats: Dictionary = fv.opentype_features.duplicate()
		feats[TextServerManager.get_primary_interface().name_to_tag("tnum")] = 1
		fv.opentype_features = feats
		_tnum[id] = fv
	return _tnum[id]

static func steady_num(l: Label, slot: String = STEADY_SLOT) -> Label:
	if l == null:
		return l
	var tf := tabular_font(l.get_theme_font("font"))
	if tf == null:
		return l
	l.add_theme_font_override("font", tf)
	l.set_meta("steady", true)
	var px := l.get_theme_font_size("font_size")
	l.custom_minimum_size.x = maxf(l.custom_minimum_size.x, ceilf(tf.get_string_size(slot, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x))
	return l

static func num(n: int) -> String:
	if n >= 999950:   # (not 1000000: 999,950+ rounded to "1000.0k", night round 4)
		return "%.1fM" % (n / 1000000.0)
	return str(n) if n < 10000 else "%.1fk" % (n / 1000.0)

# the same coins + crystals wallet at the top of every menu page (Store, Quests, Gear)
static func wallet(coins: int, crystals: int) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.add_child(amount(ic("ic_coin", "ui_coin"), coins, GOLD))
	h.add_child(amount(ic("ic_crystal", "ui_crystal"), crystals, CYAN))
	h.set_meta("n", [coins, crystals])   # (each of its two rows is a total: it counts by itself when a page rebuilds the wallet, see amount)
	return h

# THE WALLET ROLLS (phase 2): a wallet() row counts to new totals on a VALUE spring per number (count_up), from the
# number on show; a second change while it still rolls keeps rolling to the newest total. The row that changed
# answers with a POP pulse. Returns false when `w` is not a wallet() row (then build a new one).
static func wallet_roll(w: Node, coins: int, crystals: int) -> bool:
	if w == null or not is_instance_valid(w) or not w.has_meta("n") or w.get_child_count() < 2:
		return false
	var was: Array = w.get_meta("n")
	var now := [coins, crystals]
	w.set_meta("n", now)
	for k in 2:
		var row := w.get_child(k)
		row.set_meta("amount_n", int(now[k]))   # (what this total stands at, for the total that may replace it)
		var l := row.get_child(row.get_child_count() - 1) as Label
		if l == null or int(was[k]) == int(now[k]):
			continue
		# the number keeps one width while it rolls (the widest of the two ends), so the row is not laid out again
		# every frame (a container's new layout would also cut the pulse short)
		var f := l.get_theme_font("font")
		var px := l.get_theme_font_size("font_size")
		l.custom_minimum_size.x = maxf(l.custom_minimum_size.x, ceilf(maxf(f.get_string_size(num(int(was[k])), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x,
			f.get_string_size(num(int(now[k])), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + (0.0 if l.has_meta("steady") else 4.0)))   # (+4: a number on the way may be a little wider; not in tabular figures, w2_polish)
		count_up(l, int(was[k]), int(now[k]), func(n: int) -> void: l.text = num(n))
		pulse(row as Control, 1.08)
	return true

static func gold_button(text: String, size_px: int = 16) -> Button:
	# The main action (Claim, Upgrade, Go).
	var b := TapButton.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size_px)
	b.custom_minimum_size = Vector2(0, 40)
	if CLEAN:   # flat gold, dark text in Oxanium: the one main action on a screen
		b.custom_minimum_size = Vector2(0, 46)
		b.add_theme_font_override("font", title_font())
		_style_btn(b, box(GOLD, Color(0, 0, 0, 0), 16, 0), box(GOLD.lightened(0.2), Color(0, 0, 0, 0), 16, 0), GOLD_INK)
		sheen(b)
		return b
	if kit_ready("btn_gold"):
		_kit_btn(b, "btn_gold", Color(0.12, 0.08, 0.0))
		return b
	_style_btn(b, box(Color(0.92, 0.72, 0.22), Color(1.0, 0.9, 0.5), 10), box(Color(1.0, 0.85, 0.4), Color(1, 1, 0.8), 10), Color(0.12, 0.08, 0.0))
	sheen(b)
	return b

static func teal_button(text: String, size_px: int = 14) -> Button:
	# Secondary action (Enter, Open, Equip).
	var b := TapButton.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size_px)
	b.custom_minimum_size = Vector2(0, 36)
	if CLEAN:   # a raised dark button, white text
		b.custom_minimum_size = Vector2(0, 40)
		_style_btn(b, accented(box(CARD_HI, Color(0, 0, 0, 0), 14, 0), SURF_NONE), box(CARD_HI.lightened(0.15), Color(0, 0, 0, 0), 14, 0), TEXT)
		return b
	if kit_ready("btn_teal"):
		_kit_btn(b, "btn_teal", Color(0.02, 0.1, 0.1))
		return b
	_style_btn(b, box(Color(0.16, 0.6, 0.62), Color(0.5, 0.95, 0.95), 10), box(Color(0.25, 0.8, 0.8), Color(0.8, 1, 1), 10), Color(0.02, 0.1, 0.1))
	return b

static func ghost_button(text: String, size_px: int = 13) -> Button:
	var b := TapButton.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size_px)
	b.custom_minimum_size = Vector2(0, 32)
	if CLEAN:   # an outline only
		b.custom_minimum_size = Vector2(0, 38)
		var gn := box(Color(T_PANEL, 0.0), T_BORDER.lerp(T_TEXT2, 0.35), 14)   # (tokens: the outline is the border lifted toward the secondary text, so the third rank still reads on a panel)
		_style_btn(b, gn, box(Color(T_TEXT, 0.08), T_TEXT2, 14), TEXT)
		gn.shadow_size = 0
		return b
	if kit_ready("btn_glass"):
		_kit_btn(b, "btn_glass", Color.WHITE)
		return b
	_style_btn(b, glass(10), box(Color(CYAN, 0.25), CYAN, 10), Color.WHITE)
	return b

static func tile(title: String, subtitle: String, rarity: String = "common", badge: String = "", icon: Texture2D = null, size: Vector2 = Vector2(104, 92)) -> Button:
	# Item tile: rarity-coloured border and tint, name, a small line under it,
	# optional badge in the top-left corner (tier, count). Icon optional.
	var col: Color = RARITY.get(rarity, RARITY["common"])
	var b := Button.new()
	b.custom_minimum_size = size
	b.clip_text = true
	if CLEAN:
		# a flat card, the item's colour as a faint tint and a thin edge (rarity still reads)
		var cn := accented(box(Color(CARD.lerp(col, 0.12), 0.96), Color(col, 0.38), 18), Color(col, 0.7))
		_style_btn(b, cn, box(Color(CARD.lerp(col, 0.3), 1.0), Color(col, 0.8), 18), TEXT)
		var cv := VBoxContainer.new()
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.name = "Body"
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(cv)
		_fill_tile(cv, title, subtitle, badge, icon, size, col)
		return b
	if kit_ready("panel_tile"):   # Luna's tile frame (corner brackets), tinted by the item colour
		var kt := nine("panel_tile", 22.0, Vector2(4, 4), Color(col.lerp(Color.WHITE, 0.3), 1.0))
		_kit_tile(b, kt, col)
		depth(b, col, icon != null)
		var kv := VBoxContainer.new()
		kv.set_anchors_preset(Control.PRESET_FULL_RECT)
		kv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kv.name = "Body"
		b.add_child(kv)
		_fill_tile(kv, title, subtitle, badge, icon, size, col)
		return b
	var normal := box(Color(col.r * 0.2, col.g * 0.2, col.b * 0.28, 0.78), Color(col, 0.7), 12)
	# depth (dev149, Rudy: the cards looked flat): a soft drop shadow under the card
	normal.shadow_color = Color(0, 0, 0, 0.42)
	normal.shadow_size = 9
	normal.shadow_offset = Vector2(0, 4)
	_style_btn(b, normal, box(Color(col, 0.35), Color.WHITE, 12), Color.WHITE)
	# ...a sheen across the top, a shade along the bottom, a light rim on the top edge, and
	# a glow in the card's colour behind the picture, so the piece looks lit and lifted
	depth(b, col, icon != null)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.name = "Body"   # callers reach the picture through this, never by child index (dev167)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	if icon != null:
		var tr := TextureRect.new()
		tr.texture = icon
		tr.custom_minimum_size = Vector2(0, 34)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	v.add_child(label(title, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	if subtitle != "":
		v.add_child(label(subtitle, 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	b.add_child(v)
	if badge != "":
		var bl := label(badge, 10, col)
		bl.position = Vector2(6, 3)
		b.add_child(bl)
	return b

# The red "something to claim" dot (dev142), the same on every page: on = add it, off =
# remove it. Any Control can carry one; Progress.attention decides where they show.
static func dot(b: Control, on: bool) -> void:
	var old := b.get_node_or_null("Dot")
	if not on:
		if old:
			old.queue_free()
		return
	if old:
		return
	var d := Panel.new()
	d.name = "Dot"
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.bg_color = T_WARN   # (tokens: the red dot is warning red)
	s.set_corner_radius_all(5)
	s.set_border_width_all(1)
	s.border_color = T_BG
	d.add_theme_stylebox_override("panel", s)
	d.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	d.offset_left = -19.0   # a little in from the corner: on a rounded pill the corner itself is cut away (Rudy, dev265)
	d.offset_right = -9.0
	d.offset_top = 5.0
	d.offset_bottom = 15.0
	d.visible = b.get_node_or_null("NewChip") == null   # under a NEW chip until it goes (pin_new / unpin_new)
	b.add_child(d)

# READY TO ASCEND (Home tidy, 2026-12-05; Luna's dev478 review): a gold disc with a dark up-arrow and a soft gold
# glow that breathes, in the corner of a button. Not the red dot (that says "something to claim"): this one says "a
# hero can go up a star". It sits where the red dot would, a little bigger; a red dot on the same button is hidden
# while it shows (the badge is the stronger call; dot() keeps working underneath). `px` = the disc's diameter.
# `quiet` (DESIGN-DECISIONS R8, the Heroes column and the All heroes drawer): the same mark in the shelf's language:
# a gold up-arrow on a DARK disc with a thin gold outline (never a solid gold disc beside a gold rarity light), and
# still: no breathing (the column has no idle motion).
static func ascend_badge(b: Control, on: bool, px: float = 18.0, inset: Vector2 = Vector2(3, 1), quiet: bool = false) -> void:
	if b == null or not is_instance_valid(b):
		return
	var old := b.get_node_or_null("AscendBadge")
	var red := b.get_node_or_null("Dot") as CanvasItem
	if not on:
		if old:
			b.remove_child(old)
			old.queue_free()
		if red != null:
			red.visible = b.get_node_or_null("NewChip") == null
		return
	if red != null:
		red.visible = false
	if old:
		return
	var d := Control.new()
	d.name = "AscendBadge"
	d.set_meta("quiet", quiet)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var full := px + 10.0   # room for the glow round the disc
	d.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	d.offset_left = -full - inset.x + 5.0
	d.offset_right = -inset.x + 5.0
	d.offset_top = inset.y - 5.0
	d.offset_bottom = inset.y - 5.0 + full
	d.draw.connect(func():
		var c := d.size * 0.5
		var r := px * 0.5
		if quiet:
			d.draw_circle(c, r + 3.0, Color(T_GOLD, 0.07), true, -1.0, true)                   # a breath of gold round it
			d.draw_circle(c + Vector2(0, 0.6), r + 1.0, Color(0.01, 0.02, 0.04, 0.7), true, -1.0, true)
			d.draw_circle(c, r, Color(0.035, 0.05, 0.08), true, -1.0, true)                    # the dark disc
			d.draw_arc(c, r - 0.5, 0.0, TAU, 48, T_GOLD, 1.0, true)                            # its thin gold outline
			var qw := r * 0.5
			var bright := T_GOLD.lerp(Color(1, 0.95, 0.75), 0.3)
			var lw := maxf(px * 0.113, 1.7)
			d.draw_polyline(PackedVector2Array([c + Vector2(-qw, qw * 0.1), c + Vector2(0, -qw * 0.9), c + Vector2(qw, qw * 0.1)]), bright, lw, true)
			d.draw_line(c + Vector2(0, -qw * 0.7), c + Vector2(0, qw * 1.0), bright, lw, true)
			return
		var g := 0.6
		d.draw_circle(c, r + 5.0, Color(GOLD, 0.10 + 0.16 * g))   # the glow: two soft rings
		d.draw_circle(c, r + 2.5, Color(GOLD, 0.22 + 0.22 * g))
		d.draw_circle(c, r, GOLD)
		d.draw_arc(c, r - 0.5, 0.0, TAU, 32, Color(INK, 0.9), 1.2, true)   # a dark rim so it reads on gold art too
		var w := r * 0.52
		var arrow := PackedVector2Array([c + Vector2(-w, w * 0.25), c + Vector2(0, -w * 0.75), c + Vector2(w, w * 0.25)])
		d.draw_polyline(arrow, INK, maxf(px * 0.13, 2.0), true)
		d.draw_line(c + Vector2(0, -w * 0.55), c + Vector2(0, w * 0.95), INK, maxf(px * 0.13, 2.0), true))
	b.add_child(d)
	# it breathes: the house "this is ready, tap it" swell (breathe: one looping tween on the badge, so it dies with
	# it; none in battery saver or headless). No new tween here: the motion lint holds UIKit to the Motion helpers.
	if not quiet:
		breathe(d, 1.14)

# dots on a tabs() row: flags[i] true = the i-th tab has something to claim
static func tab_dots(row: HBoxContainer, flags: Array) -> void:
	# flags are indexed like `names` in tabs(); hidden tabs (Unlocks) are skipped by the map
	var map: Array = row.get_meta("tab_map", [])
	for j in row.get_child_count():
		var i: int = int(map[j]) if j < map.size() else j
		if i < flags.size():
			dot(row.get_child(j), bool(flags[i]))

# the button of tab `i` (indexed like `names` in tabs(); null when that tab is hidden)
static func tab_button(row: HBoxContainer, i: int) -> Control:
	var map: Array = row.get_meta("tab_map", [])
	var j := map.find(i) if not map.is_empty() else i
	return row.get_child(j) as Control if j >= 0 and j < row.get_child_count() else null

# the index a hidden `selected` tab falls back to (the first shown one)
static func tab_shown(names: Array, selected: int, hidden: Array) -> int:
	if not hidden.has(selected):
		return selected
	for i in names.size():
		if not hidden.has(i):
			return i
	return 0

static func tabs(names: Array, on_pick: Callable, selected: int = 0, dots: Array = [], hidden: Array = [], icons: Array = []) -> HBoxContainer:
	# A row of sub-tabs (Daily / Weekly / Monthly). Calls on_pick(index). dots: see tab_dots.
	# hidden: indices not built at all (a system the player has not reached yet, Unlocks);
	# on_pick and dots keep using the full `names` index.
	# CLEAN (phase 2): the one tab strip, TabStrip (tab_strip.gd): one dark strip, the open tab's lit pill gliding
	# along it; with icons and too little room the closed tabs show only their icon. Pair it with
	# UIKit.tab_pager(...) for pages that slide and stay built.
	if CLEAN:
		var ts := TabStrip.make(names, on_pick, selected, hidden, icons, TabStrip.MAIN)
		tab_dots(ts, dots)
		return ts
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var buttons: Array = []
	var map: Array = []
	# five tabs or more: no icons, a size smaller, and every tab may shrink (clip_text), so the row
	# never grows wider than the phone (Rudy, dev209: the Store tabs ran off the screen)
	var crowded: bool = names.size() - hidden.size() >= 5
	if crowded:
		row.add_theme_constant_override("separation", 4)
	for i in names.size():
		if hidden.has(i):
			continue
		var b := TapButton.new()
		b.text = names[i]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 34)
		b.add_theme_font_size_override("font_size", 12 if crowded else 13)
		b.clip_text = true
		if not crowded and i < icons.size() and icons[i] != null:   # Luna's tab icons (dev182)
			b.icon = icons[i]
			b.add_theme_constant_override("icon_max_width", 18)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.expand_icon = true
		row.add_child(b)
		buttons.append(b)
		map.append(i)
	row.set_meta("tab_map", map)
	var paint := func(sel: int):
		for j in buttons.size():
			var on: bool = int(map[j]) == sel
			if kit_ready("btn_tab"):
				_kit_btn(buttons[j], "btn_tab" if on else "btn_glass", Color.WHITE if on else MUTED)
				continue
			_style_btn(buttons[j], box(Color(CYAN, 0.2) if on else Color(0.035, 0.06, 0.14, 0.45), Color(CYAN, 0.9) if on else Color(0.55, 0.85, 1.0, 0.22), 12), box(Color(CYAN, 0.3), CYAN, 12), Color.WHITE if on else MUTED)
	for j in buttons.size():
		var i: int = int(map[j])
		buttons[j].pressed.connect(func():
			paint.call(i)
			on_pick.call(i))
	paint.call(tab_shown(names, selected, hidden))
	tab_dots(row, dots)
	return row

static func chip(text: String, col: Color = CYAN) -> PanelContainer:
	var p := PanelContainer.new()
	if CLEAN:
		p.add_theme_stylebox_override("panel", pill(Color(col, 0.16), 11, Vector2(9, 2)))
		p.add_child(label(text, 11, TEXT))
		return p
	if kit_ready("chip"):
		var ks := nine("chip", 11.0, Vector2(9, 2), Color(col.lerp(Color.WHITE, 0.35), 1.0))
		p.add_theme_stylebox_override("panel", ks)
		p.add_child(label(text, 11, Color.WHITE))
		return p
	var s := box(Color(col, 0.16), Color(col, 0.6), 8)
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	s.content_margin_left = 7
	s.content_margin_right = 7
	p.add_theme_stylebox_override("panel", s)
	p.add_child(label(text, 11, Color.WHITE))
	return p

static func screen_title(text: String) -> Label:
	if CLEAN:
		return title(text.to_upper(), 26, TEXT)   # every page title in capitals ("Settings" was the odd one out)
	var l := label(text, 22, Color.WHITE)
	return l

# ---- page transitions (dev157): one style everywhere, no black cuts ----
# A page arrives: it rises a little and fades in over the world behind it (the Home
# wallpaper or its own MenuBackdrop). Replaces the old fade-from-black overlays.
# Home's bottom bar sets nav_dir while it changes tabs (1 = the new tab lies to the right, -1 = left): the page
# then slides in sideways from that side instead of rising (2026-12-02 motion pass). 0 = the usual rise.
static var nav_dir := 0
# FORWARD AND BACK DIFFER (w1_motion, AUDIT-au_motion.md finding 9). Flow sets page_dir while it changes the screen:
# 1 = a page opened from Home (it comes in from the RIGHT), -1 = Back (the page comes in from the LEFT), 0 = neither.
static var page_dir := 0
# All on motion.gd's tokens: the page fades in over T_PAGE (0.22 s) and comes MotionT.PAGE_SHIFT units sideways when
# there is a direction (the bottom bar's nav_dir first, then Flow's page_dir), else it rises MotionT.RISE units;
# cubic ease-out. It was 0.22 / 0.24 / 0.30 s over 40 or 28 units. Reduce motion: the 0.09 s fade only. Battery
# saver: it is simply there.
static func enter(page: Control) -> void:
	var m := mo()
	if m == null or m.still() or not page.is_inside_tree():
		return
	page.modulate.a = 0.0
	var dir: int = nav_dir if nav_dir != 0 else page_dir
	# The motion starts two frames after the page is built (2026-12-01): the frame that builds a page and its
	# first draw are the long ones, and a tween started before them jumped a third of the way at once (menu
	# stutter on dev408, tools/dev/menu_probe.gd). Hidden meanwhile, so nothing shows the wait.
	await page.get_tree().process_frame
	await page.get_tree().process_frame
	if not is_instance_valid(page) or not page.is_inside_tree():
		return
	m.fade_to(page, 1.0, MotionT.T_PAGE)
	m.slide_from(page, Vector2(MotionT.PAGE_SHIFT * float(dir), 0.0) if dir != 0 else Vector2(0.0, MotionT.RISE), MotionT.T_PAGE)

# A page leaves: it fades and steps away (T_CLOSE, quadratic ease-in: an exit is quicker than an entrance), then
# frees itself. Returns at once. A bottom-bar change: it leaves sideways, away from the page coming in.
static func leave(page: Control) -> void:
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in page.get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shift := Vector2(-MotionT.PAGE_SHIFT * float(nav_dir), 0.0) if nav_dir != 0 else Vector2(0.0, MotionT.RISE)
	if mo() == null:
		page.queue_free()
		return
	mo().depart(page, shift, MotionT.T_CLOSE, page.queue_free)

# A floating panel (pause menu, pop-ups) pops into place (MOTION-STANDARD.md 2.3 "Dialog", phase 2): from
# `from_scale` to 1 with SPATIAL, its opacity with FADE as ONE picture (Motion.group_fade), the pivot read from
# its size AFTER layout (`pivot` = a point of the panel, 0..1; the centre by default), so it can never grow from
# a corner because it had no size yet. A close running on it is retargeted (it opens again from where it is).
static func pop_in(panel: Control, from_scale: float = 0.92, pivot: Vector2 = Vector2(0.5, 0.5)) -> void:
	if panel == null or not is_instance_valid(panel):
		return
	if not mo().moving(panel, "scale"):
		panel.scale = Vector2(from_scale, from_scale)
	if not mo().moving(panel, "modulate:a"):
		panel.modulate.a = 0.0
	panel.set_meta("pop_pivot", pivot)
	if not panel.has_meta("pop_pivot_hook"):
		panel.set_meta("pop_pivot_hook", true)
		panel.resized.connect(func() -> void:
			var pv: Vector2 = panel.get_meta("pop_pivot", Vector2(0.5, 0.5))
			panel.pivot_offset = panel.size * pv)
	var sz := panel.size if panel.size != Vector2.ZERO else panel.get_combined_minimum_size()
	panel.pivot_offset = sz * pivot
	mo().to(panel, "scale", Vector2.ONE, MotionT.SPATIAL)
	mo().group_fade(panel, 1.0)

# THE DIALOG (MOTION-STANDARD.md 2.3 "Dialog / pop-up", phases 2 and 4): one card over a dim, the same open and close
# for confirm, Home's menu drop-down, the rewards card, the rarity moment and every centred pop-up.
#   var d := UIKit.dialog(host, card, {"at": Vector2(x, y) (top-left; centred when not given), "pivot": Vector2(1, 0)
#       (the point it grows from, 0..1 of the card), "dim": true, "name": "KitDialog", "z": 40, "on_close": callable,
#       "bg": Control (a backdrop of its own in place of the dim, e.g. UIKit.moment_bg: it fades the same way),
#       "tap": Callable -> bool (a tap anywhere: true = it was used, the dialog stays), "hold": seconds (taps and Back
#       do nothing before; the first beat of a moment), "shadow": true (Luna's soft shadow round the card)})
#   -> {"layer", "card", "holder", "close": Callable}
# The card rides in a plain holder (not a container, so the springs own its scale) together with its soft shadow
# (ui/shadow_card.png, tinted dark): they scale and fade as one. Anything to show BEHIND the card (rays) goes into
# the holder before the shadow (move_child to 0).
# Opens: scale 0.92 -> 1 with SPATIAL, opacity and dim with FADE. Closes (a tap outside, Back, close.call()): scale to
# 0.96 with SNAP, opacity to 0 with FADE (exits quicker than entrances), then the layer is freed; on_close runs once.
# A close while it still opens retargets the same springs (no jump).
const DIALOG_FROM := 0.92
const DIALOG_TO := 0.96

static func dialog(host: Control, card: Control, o: Dictionary = {}) -> Dictionary:
	var layer := Control.new()
	layer.name = String(o.get("name", "KitDialog"))
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = int(o.get("z", 40))
	layer.mouse_filter = Control.MOUSE_FILTER_STOP   # a tap outside the card closes it
	host.add_child(layer)
	layer.add_to_group("kit_modal")   # a pop-up is up (hub.gd: a bar tap kept through a pod opening is dropped, not run under it)
	var bg: Variant = o.get("bg", null)
	if bg is Control:
		var b := bg as Control
		b.name = "Dim"
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.modulate.a = 0.0
		layer.add_child(b)
		mo().to(b, "modulate:a", 1.0, MotionT.FADE)
	elif bool(o.get("dim", true)):
		var dim := dim_rect()
		dim.name = "Dim"
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dim.modulate.a = 0.0
		layer.add_child(dim)
		mo().to(dim, "modulate:a", 1.0, MotionT.FADE)
	var holder := Control.new()
	holder.name = "Holder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_preset(Control.PRESET_TOP_LEFT)
	layer.add_child(holder)
	var pad := Vector4.ZERO
	if bool(o.get("shadow", true)):
		pad = CARD_SHADOW_PAD
		var sh := NinePatchRect.new()
		sh.name = "Shadow"
		sh.texture = CARD_SHADOW
		sh.patch_margin_left = 64
		sh.patch_margin_top = 64
		sh.patch_margin_right = 64
		sh.patch_margin_bottom = 64
		sh.self_modulate = Color(0, 0, 0, CARD_SHADOW_A)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.add_child(sh)
		var cs: Variant = card.get_theme_stylebox("panel") if card.has_theme_stylebox_override("panel") else null
		if cs is StyleBoxFlat:
			(cs as StyleBoxFlat).shadow_size = 0   # (Luna's shadow in place of the box's own)
	card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	holder.add_child(card)
	layer.set_meta("dialog_card", holder)
	if o.has("on_close"):
		layer.set_meta("on_close", o.on_close)
	var born := Time.get_ticks_msec()
	var hold_ms := int(float(o.get("hold", 0.0)) * 1000.0)
	var tap: Callable = o.get("tap", Callable())
	var close := func() -> void:
		if Time.get_ticks_msec() - born >= hold_ms:
			dialog_close(layer)
	layer.set_meta("back", close)   # the phone's Back closes it (AppGuard.close_top_sheet)
	layer.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			if Time.get_ticks_msec() - born < hold_ms or layer.has_meta("closing"):
				return
			if tap.is_valid() and bool(tap.call()):
				return
			dialog_close(layer))
	var at: Variant = o.get("at", null)
	var pv: Vector2 = o.get("pivot", Vector2(0.5, 0.5))
	var place := func() -> void:   # (placed by hand: a Container would reset the scale the springs drive)
		if not is_instance_valid(card) or not is_instance_valid(layer):
			return
		card.size = card.get_combined_minimum_size()
		card.position = Vector2(pad.x, pad.y)
		var cpos: Vector2 = at if at is Vector2 else ((layer.size - card.size) * 0.5).round()
		holder.size = card.size + Vector2(pad.x + pad.z, pad.y + pad.w)
		holder.position = cpos - Vector2(pad.x, pad.y)
		holder.pivot_offset = card.position + card.size * pv   # (the card's own point, not the holder's)
		holder.set_meta("pop_pivot", holder.pivot_offset / holder.size if holder.size.x > 0.0 and holder.size.y > 0.0 else pv)
	card.minimum_size_changed.connect(place)
	layer.resized.connect(place)
	place.call()
	pop_in(holder, DIALOG_FROM, holder.get_meta("pop_pivot", pv))
	mo().tag("dialog")
	return {"layer": layer, "card": card, "holder": holder, "close": close}

static func dialog_close(layer: Control) -> void:
	if layer == null or not is_instance_valid(layer) or layer.has_meta("closing"):
		return
	layer.set_meta("closing", true)
	layer.set_meta("closing_frame", Engine.get_process_frames())   # (frost.gd: a dim shown in this same frame shares its picture)
	still_inside(layer)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cb: Variant = layer.get_meta("on_close") if layer.has_meta("on_close") else null
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()
	if not layer.is_inside_tree() or DisplayServer.get_name() == "headless":
		layer.queue_free()
		return
	var card: Control = layer.get_meta("dialog_card") as Control
	var dim := layer.get_node_or_null("Dim") as Control
	if dim != null:
		mo().to(dim, "modulate:a", 0.0, MotionT.FADE)
	if card == null or not is_instance_valid(card):
		layer.queue_free()
		return
	mo().to(card, "scale", Vector2(DIALOG_TO, DIALOG_TO), MotionT.CLOSE)   # (w1_motion: a pop-up closes in 0.15 s, no bounce)
	mo().group_fade(card, 0.0)
	mo().tag("dialog")
	mo().then(card, "modulate:a", func() -> void:
		if is_instance_valid(layer):
			layer.queue_free())

# ---- depth (dev149-150): every card in the game lifts the same way ----
# A sheen across the top, a shade along the bottom, a light rim on the top edge and, when
# asked, a glow in the card's colour behind its picture. draw_depth paints it into any
# CanvasItem (slot squares); depth() adds it as a layer behind a container's children.
static func draw_depth(c: CanvasItem, s: Vector2, col: Color, glow: bool, glow_y: float = 0.36) -> void:
	if CLEAN:
		# flat cards: only a soft glow of the item's colour behind its picture, no gloss
		if glow:
			var cc := Vector2(s.x * 0.5, s.y * glow_y)
			for k in 3:
				c.draw_circle(cc, s.y * (0.3 - 0.07 * k), Color(col, 0.05 + 0.03 * k))
		return
	var clear := Color(1, 1, 1, 0.0)
	c.draw_polygon(PackedVector2Array([Vector2(1, 1), Vector2(s.x - 1, 1), Vector2(s.x - 1, s.y * 0.45), Vector2(1, s.y * 0.45)]),
		PackedColorArray([Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.16), clear, clear]))
	c.draw_polygon(PackedVector2Array([Vector2(1, s.y * 0.6), Vector2(s.x - 1, s.y * 0.6), Vector2(s.x - 1, s.y - 1), Vector2(1, s.y - 1)]),
		PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.28), Color(0, 0, 0, 0.28)]))
	c.draw_line(Vector2(10, 1.5), Vector2(s.x - 10, 1.5), Color(1, 1, 1, 0.22), 1.0, true)
	if glow:
		var centre := Vector2(s.x * 0.5, s.y * glow_y)
		for k in 4:
			c.draw_circle(centre, s.y * (0.34 - 0.07 * k), Color(col, 0.07 + 0.04 * k))

static func depth(parent: Control, col: Color, glow: bool, glow_y: float = 0.36) -> void:
	var d := Control.new()
	d.name = "Depth"
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.draw.connect(func(): draw_depth(d, d.size, col, glow, glow_y))
	parent.add_child(d)
	parent.move_child(d, 0)

# the drop shadow that goes with it, on an existing flat style
static func lift(sb: StyleBoxFlat) -> StyleBoxFlat:
	sb.shadow_color = Color(0, 0, 0, 0.42)
	sb.shadow_size = 9
	sb.shadow_offset = Vector2(0, 4)
	return sb

# ---- Luna's UI kit (dev172, LUNA-BRIEF-ui-kit.md): ui/<name>.png stretched as 9-slice boxes ----
# The corners stay as painted, the edges and the middle stretch, so one picture is every
# button of any width. KIT_ON false = the code-drawn glass again.
const KIT_ON := true
static var _kit_cache := {}

static func kit_ready(name: String) -> bool:
	return KIT_ON and ResourceLoader.exists("res://ui/%s.png" % name)

# a 9-slice box from a kit piece; `edge` = the corner size kept as painted (px of the
# picture); `pad` = the content margins; `col` tints it (chips and bars)
const BTN_LIP := 10.0
static func nine(name: String, edge: float = 40.0, pad: Vector2 = Vector2(12, 8), col: Color = Color.WHITE) -> StyleBoxTexture:
	var key := "%s|%.0f|%s|%s" % [name, edge, str(pad), str(col)]
	if _kit_cache.has(key):
		return _kit_cache[key]
	var s := StyleBoxTexture.new()
	s.texture = load("res://ui/%s.png" % name)
	s.texture_margin_left = edge
	s.texture_margin_right = edge
	s.texture_margin_top = edge
	s.texture_margin_bottom = edge
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	# Luna's buttons are a face on a dark lip (the bottom ~11 px of the drawn button): centre the
	# text on the face, so it is never low and a second line never runs into the lip (dev209 playtest)
	if name.begins_with("btn_"):
		s.content_margin_bottom = pad.y + BTN_LIP
	s.modulate_color = col
	_kit_cache[key] = s
	return s

# a kit button: Luna's face, pressed face and the grey disabled face
static func _kit_btn(b: Button, face: String, text_col: Color) -> void:
	var face_box := nine(face, 14.0, Vector2(6, 4))
	for st in ["normal", "hover", "pressed"]:   # (phase 2: one face for every state but disabled; the press is the springs)
		b.add_theme_stylebox_override(st, face_box)
	b.add_theme_stylebox_override("disabled", nine("btn_off", 14.0, Vector2(6, 4)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_disabled_color", T_OFF_TEXT)
	press_fx(b)

# the kit tile's button styles (Luna's panel_tile, tinted) and the tile's body
static func _kit_tile(b: Button, kt: StyleBoxTexture, col: Color) -> void:
	b.add_theme_stylebox_override("normal", kt)
	b.add_theme_stylebox_override("hover", kt)
	b.add_theme_stylebox_override("pressed", kt)   # (phase 2: no pressed swap; the press is the springs)
	b.add_theme_stylebox_override("disabled", kt)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color.WHITE)
	press_fx(b)

static func _fill_tile(v: VBoxContainer, title: String, subtitle: String, badge: String, icon: Texture2D, size: Vector2, col: Color) -> void:
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	if icon != null:
		var tr := TextureRect.new()
		tr.texture = icon
		tr.custom_minimum_size = Vector2(0, 34)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	v.add_child(label(title, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	if subtitle != "":
		v.add_child(label(subtitle, 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	if badge != "":
		var bl := label(badge, 10, col)
		bl.position = Vector2(14, 8)   # clear of the painted corner bracket
		v.get_parent().add_child(bl)

# a pop-up window (NEW, confirm, the ladders, stats): Luna's popup piece with its notch
static func popup_panel() -> PanelContainer:
	var p := PanelContainer.new()
	if CLEAN:
		var s := glass(24.0)
		s.bg_color = Color(CARD, 0.98)
		s.border_color = T_BORDER
		s.shadow_color = Color(0, 0, 0, 0.45)
		s.shadow_size = 18
		s.content_margin_left = 16
		s.content_margin_right = 16
		s.content_margin_top = 16
		s.content_margin_bottom = 16
		p.add_theme_stylebox_override("panel", s)
		return p
	p.add_theme_stylebox_override("panel", nine("popup", 30.0, Vector2(14, 14)) if kit_ready("popup") else glass(16.0))
	return p

# ---- Luna's icons (dev182, LUNA-BRIEF-icons.md): icons/<name>.png, 48 of them ----
# ic(name, fallback): her icon when it exists, else the old picture by name
# (a picture stays loaded once asked for: one first loaded in the middle of a draw shows as a white square)
static var _ic_keep := {}
static func ic(name: String, fallback: String = "") -> Texture2D:
	var key := name + "|" + fallback
	if not _ic_keep.has(key):
		_ic_keep[key] = _ic_load(name, fallback)
	return _ic_keep[key]

static func _ic_load(name: String, fallback: String = "") -> Texture2D:
	var p := "res://icons/%s.png" % name
	if ResourceLoader.has_cached(p) or ResourceLoader.exists(p):   # (phase 4: a picture already loaded skips the look on disk)
		return load(p)
	return load("res://icons/%s.png" % fallback) if fallback != "" and ResourceLoader.exists("res://icons/%s.png" % fallback) else null

# the six element badges by element id (Heroes.ELEMENTS keys = GearData.SETS keys)
const ELEMENT_ICON := {"ion": "el_energy", "scavenger": "el_electric", "frost": "el_ice", "void": "el_void", "nightmare": "el_dark", "solar": "el_fire"}
# THE ELEMENT MEDALLION (the shared kit, part 6; SETTLED 7 Dec "THE BIG OUTSIDE REVIEW"): Luna is painting six round
# medallions (dark sci-fi metal, the element as light inside, our six sigils). The first of these that exists is used,
# else today's element icon: icons/el_medal_<word>.png (laser, electric, ice, void, dark, fire), then
# icons/el_medal_<element id>.png (ion, scavenger, frost, void, nightmare, solar). Every element icon on the kit's pages
# comes through here.
const ELEMENT_MEDAL := {"ion": "laser", "scavenger": "electric", "frost": "ice", "void": "void", "nightmare": "dark", "solar": "fire"}
static var _medal_keep := {}
static func element_icon(el: String) -> Texture2D:
	if not _medal_keep.has(el):
		var got: Texture2D = null
		for nm in ["el_medal_%s" % String(ELEMENT_MEDAL.get(el, el)), "el_medal_%s" % el]:
			var p := "res://icons/%s.png" % nm
			if ResourceLoader.exists(p):
				got = load(p)
				break
		_medal_keep[el] = got
	var m: Texture2D = _medal_keep[el]
	return m if m != null else ic(ELEMENT_ICON.get(el, "el_any"))

const ROLE_ICON := {"Striker": "role_striker", "Breaker": "role_breaker", "Chain": "role_chain", "Control": "role_control", "Swarm": "role_swarm", "Support": "role_support"}
static func role_icon(role: String) -> Texture2D:
	return ic(ROLE_ICON.get(role, "role_striker"))

# a small icon + text row (stats, costs)
static func iconed(icon: Texture2D, text: String, size_px: int = 13, col: Color = Color.WHITE, px: float = 18.0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	if icon != null:
		var tr := TextureRect.new()
		tr.texture = icon
		tr.custom_minimum_size = Vector2(px, px)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(tr)
	h.add_child(label(text, size_px, col))
	return h

# a small badge stuck in a tile's top-right corner (an element, a role)
static func corner_icon(parent: Control, icon: Texture2D, px: float = 22.0, left: bool = false) -> void:
	if icon == null:
		return
	var tr := TextureRect.new()
	tr.texture = icon
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_TOP_LEFT if left else Control.PRESET_TOP_RIGHT)
	tr.offset_left = 5.0 if left else -px - 5.0
	tr.offset_right = px + 5.0 if left else -5.0
	tr.offset_top = 5.0
	tr.offset_bottom = px + 5.0
	parent.add_child(tr)

# The E badge (Rudy, dev186): a small "E" in a tile's corner marks what is equipped, instead of
# "Equipped" / "Wearing" / "On mount" words. It sits in the item's colour, low-key, bottom right.
static func equipped_badge(parent: Control, col: Color = CYAN, text: String = "E") -> void:
	var b := Panel.new()
	b.name = "EBadge"
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.bg_color = Color(col, 0.85)
	s.set_corner_radius_all(4)
	s.border_color = Color(1, 1, 1, 0.35)
	s.set_border_width_all(1)
	b.add_theme_stylebox_override("panel", s)
	b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	b.offset_left = -22.0
	b.offset_right = -4.0
	b.offset_top = -22.0
	b.offset_bottom = -4.0
	var l := label(text, 10, T_BG, HORIZONTAL_ALIGNMENT_CENTER)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	parent.add_child(b)

# ---- one look for every pop-up title and sub-tab row (consistency pass, 2026-11-10) ----
# A pop-up's title: Oxanium, white, centred, the same on every page (they were a mix of gold
# Inter capitals and gold Oxanium).
static func popup_title(text: String) -> Label:
	return title(text, 20, TEXT, HORIZONTAL_ALIGNMENT_CENTER)

# A row of SUB-TABS under a page's main tab strip: dark pills, the open one lighter. One style for the Workshop,
# the Shop sections and the Collection categories, so a second white strip never sits under the first. `dots` = red
# dots by index; tab_dots() works on it. Phase 2: it is a TabStrip (style SUB, tab_strip.gd): laid out once, ONE
# lit pill drawn by the strip that glides on a SNAP spring. A page that still rebuilds the row on a pick gets a
# row that starts its pill where the old row's pill was (a tap notes it; the next row of the same names within
# 600 ms takes it) and glides on from there; a page built fresh later starts still on its own tab.
static var _sub_from := {}   # key -> [pill place in cells, ticks msec of the tap]
static func sub_tabs(names: Array, selected: int, on_pick: Callable, dots: Array = []) -> HBoxContainer:
	var key := ",".join(names)
	var t := TabStrip.make(names, Callable(), selected, [], [], TabStrip.SUB)
	t.on_pick = func(i: int) -> void:
		_sub_from[key] = [t.tap_from, Time.get_ticks_msec()]
		on_pick.call(i)
	if _sub_from.has(key):
		var note: Array = _sub_from[key]
		_sub_from.erase(key)
		var from: float = clampf(float(note[0]), 0.0, float(maxi(t.cells.size() - 1, 0)))
		var to := float(t.cell_of(t.current))
		if Time.get_ticks_msec() - int(note[1]) < 600 and not is_equal_approx(from, to) and not Perf.lite():
			t.start_at(from)
			t.ready.connect(func() -> void: t.glide_to(to), CONNECT_ONE_SHOT)
	tab_dots(t, dots)
	return t

# THE PAGES UNDER A TAB STRIP (MOTION-STANDARD.md 2.3, phase 2; tab_pager.gd): `pages` = {names index: Control};
# prepare(i, first) fills page i the first time it is seen (first = true) and refreshes it in place when the save
# changed while it was away (first = false). fit_height: see TabPager. The strip's taps slide the pager, a sideways
# swipe moves it, and the strip's pill follows it. Opens on the strip's open tab.
static func tab_pager(strip: HBoxContainer, pages: Dictionary, prepare: Callable, fit_height: bool = true) -> TabPager:
	var pg := TabPager.new()
	pg.fit_height = fit_height
	pg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not fit_height:
		pg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pg.prepare = prepare
	var ts := strip as TabStrip
	var keys: Array = pages.keys()
	keys.sort()
	for i in keys:
		if ts == null or ts.cell_of(int(i)) >= 0:
			pg.add_page(int(i), pages[i] as Control)
	if ts != null:
		pg.strip = ts
		ts.pager = pg
		if pg.has_tab(ts.current):
			pg.show_now(ts.current)
	return pg


# ---- a reward that FLIES to your total (Rudy, dev265) ----
# `n` small pictures burst out of `from`, hang a beat and stream to `to` (both in `host`'s own
# coordinates), one after the other; on_land runs as the first one arrives (count the total up).
static func fly_reward(host: Control, icon: Texture2D, from: Vector2, to: Vector2, n: int = 8, on_land: Callable = Callable(), counter: Control = null) -> void:
	if host == null or icon == null or not host.is_inside_tree():
		if on_land.is_valid():
			on_land.call()
		return
	if mo() != null and mo().reduced:   # (w1_motion) Reduce motion: nothing flies; the total simply answers
		land(counter, true)
		if on_land.is_valid():
			on_land.call()
		return
	n = clampi(n, 3, 14)
	for i in n:
		var tr := TextureRect.new()
		tr.texture = icon
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size = Vector2(22, 22)
		tr.pivot_offset = Vector2(11, 11)
		tr.position = from - Vector2(11, 11)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.z_index = 50
		tr.scale = Vector2(0.2, 0.2)
		host.add_child(tr)
		var ang: float = TAU * float(i) / float(n) + 0.4
		var out: Vector2 = from + Vector2(cos(ang), sin(ang)) * (26.0 + 14.0 * float(i % 3)) - Vector2(11, 11)
		# (w1_motion: on the tokens. Out in T_SELECT on the entrance ease, a short hang, home in T_UPGRADE on the exit
		# ease; the hang's stagger is the list stagger. It was 0.22 out, 0.38 home, 45 ms a coin.)
		var tw := tr.create_tween()
		MotionT.eased(tw.tween_property(tr, "position", out, MotionT.T_SELECT), MotionT.ENTER)
		tw.parallel().tween_property(tr, "scale", Vector2.ONE, MotionT.T_SELECT)
		tw.tween_interval(MotionT.T_PRESS + MotionT.STAGGER * float(i))
		MotionT.eased(tw.tween_property(tr, "position", to - Vector2(11, 11), MotionT.T_UPGRADE), MotionT.EXIT)
		tw.parallel().tween_property(tr, "scale", Vector2(0.6, 0.6), MotionT.T_UPGRADE)
		if i == 0:
			tw.tween_callback(func():
				Sfx.play("coin")
				land(counter, true)
				if on_land.is_valid():
					on_land.call())
		elif i % 3 == 0:
			tw.tween_callback(func():
				Sfx.play("coin", 1.0 + 0.04 * float(i))
				land(counter, false))
		tw.tween_callback(tr.queue_free)

# THE COUNTER ANSWERS (w1_motion, AUDIT-au_motion.md finding 8): what flew to a counter has landed in it. The counter
# swells (Motion.bump, the reward bounce, MotionT.BUMP) and, for the first coin of a stream, the phone ticks once.
# null = no counter on this page: nothing.
static func land(counter: Control, first: bool = true) -> void:
	if counter == null or not is_instance_valid(counter) or mo() == null:
		return
	mo().bump(counter)
	if first:
		Sfx.play("coin_land")   # (a named hook: silent until the sound pass makes it)
		Haptic.tick()

# count a number label-maker up from `a` to `b`: calls paint(value) each step.
# `host` = the label (or the box) that paint writes into: the count dies with it. A page passed as host outlives a
# label it rebuilds, and every step then hits the freed label ("Lambda capture ... was freed" in the log, 2026-12-02).
# (w1_motion) THE ONE COUNT-UP IS Motion.roll (T_UPGRADE on the VALUE spring): this is its old name. A second count on
# the same host while it still rolls keeps rolling from the number on show (a second buy mid-roll never restarts it).
static func count_up(host: Node, a: int, b: int, paint: Callable, _secs: float = 0.6) -> void:
	if mo() == null:
		paint.call(b)
		return
	mo().roll(host, a, b, paint)

# A LABEL COUNTS TO ITS NEW NUMBER (a level, a price, a total): UIKit.count_to(label, 120) or
# UIKit.count_to(label, 7, "Lv.%s"). It rolls from the number it showed last through this helper (or from `from`,
# for a label that was just rebuilt), and the text is fmt % UIKit.num(n) ("%s" when fmt is ""). The label keeps the
# width of its widest end while it rolls, so nothing beside it shifts.
static func count_to(l: Label, to: int, fmt: String = "", from: int = -1) -> void:
	if l == null or not is_instance_valid(l):
		return
	var f := fmt if fmt != "" else "%s"
	var a: int = from if from >= 0 else int(l.get_meta("count_n", to))
	l.set_meta("count_n", to)
	if a == to or mo() == null:
		l.text = f % num(to)
		return
	var font := l.get_theme_font("font")
	var px := l.get_theme_font_size("font_size")
	l.custom_minimum_size.x = maxf(l.custom_minimum_size.x, ceilf(maxf(font.get_string_size(f % num(a), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x,
		font.get_string_size(f % num(to), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + 4.0))
	mo().roll(l, a, to, func(n: int) -> void: l.text = f % num(n))

# ---- FLOW (2026-11-25): one way to change screens and one way to close a sheet ----
# Change to another screen through the Flow node (a veil closes, the screen swaps under it, the veil opens).
# GO TO ONE OF HOME'S TABS (Rudy 2026-12-02: after the Forge, Back left him on a Heroes page with no bottom bar):
# from a page inside Home the tab changes in place; from any other scene Home is opened on that tab.
# (w2_polish 1) BACK KEEPS YOUR PLACE. A page that sends the player to a sub-page it expects him back from (Heroes >
# Base > the Lab, Heroes > the Star Chart, Store > the Season Pass or the Recruit platform) marks the return for
# itself: `page` = "heroes" / "store" / ... When it is built again and the mark is its own, it is a RETURN, not a
# link: its lists come back where they were (KineticScroll.remember) instead of opening at the top of the tab the
# link asks for. The mark is taken (removed) by the first page that asks, whoever it is, so it never lingers.
const RETURN_META := "page_return"
static func mark_return(from: Node, page: String) -> void:
	var tree: SceneTree = from.get_tree() if from != null and from.is_inside_tree() else (Engine.get_main_loop() as SceneTree)
	if tree != null:
		tree.root.set_meta(RETURN_META, page)

static func take_return(from: Node, page: String) -> bool:
	var tree: SceneTree = from.get_tree() if from != null and from.is_inside_tree() else (Engine.get_main_loop() as SceneTree)
	if tree == null or not tree.root.has_meta(RETURN_META):
		return false
	var mine := String(tree.root.get_meta(RETURN_META)) == page
	tree.root.remove_meta(RETURN_META)
	return mine

static func to_tab(from: Node, tab: String) -> void:
	var n: Node = from
	while n != null:
		if n.has_method("_on_nav_tap"):
			n.call("_on_nav_tap", tab, String({"NavStore": "res://store.tscn", "NavGear": "res://gear.tscn", "NavModes": "res://modes.tscn", "NavQuests": "res://quests.tscn"}.get(tab, "")))
			return
		n = n.get_parent()
	from.get_tree().root.set_meta("hub_tab", tab)
	go(from, "res://hub.tscn")

static func go(from: Node, path: String) -> void:
	var tree: SceneTree = from.get_tree() if from != null and from.is_inside_tree() else (Engine.get_main_loop() as SceneTree)
	if tree == null:
		return
	var flow := tree.root.get_node_or_null("Flow")
	if flow != null:
		flow.call("go", path)
	else:
		tree.change_scene_to_file(path)

# Close a sheet or pop-up the house way. A house drawer (it has a SheetDrag) goes back down the way it came, from
# wherever it is, with SETTLE (sheet_drag.gd leave); any other layer: its dim (the first child) fades, everything
# else sinks and fades, then it is freed. Safe to call twice. A dismissal's on_close (set by sheet_frame as
# "dismiss_cb") runs once the layer has gone.
static func close_sheet(layer: Node) -> void:
	if layer == null or not is_instance_valid(layer) or layer.is_queued_for_deletion() or layer.has_meta("closing"):
		return
	layer.set_meta("closing", true)
	layer.set_meta("closing_frame", Engine.get_process_frames())   # (frost.gd: a dim shown in this same frame shares its picture)
	still_inside(layer)
	var drag: Variant = layer.get_meta("sheet_drag") if layer.has_meta("sheet_drag") else null
	if drag is SheetDrag and is_instance_valid(drag):
		(drag as SheetDrag).leave()   # (headless or out of the tree: it goes at once, on_close with it)
		return
	if not layer.is_inside_tree() or DisplayServer.get_name() == "headless":
		_dismissed(layer)
		layer.queue_free()
		return
	# (w1_motion: Motion.depart on the tokens: T_CLOSE, the exit ease, the one entrance distance. It was 0.16 / 0.18 s
	# over 46 units on a sine.)
	var gone := func() -> void:
		if is_instance_valid(layer):
			_dismissed(layer)
			layer.queue_free()
	var i := 0
	var last: Control = null
	for c in layer.get_children():
		if c is Control:
			last = c
	for c in layer.get_children():
		if c is Control:
			var ctl: Control = c
			ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mo().depart(ctl, Vector2(0.0, MotionT.RISE) if i > 0 else Vector2.ZERO, MotionT.T_CLOSE, gone if ctl == last else Callable())
			i += 1
	if last == null:
		gone.call()

static func _dismissed(layer: Node) -> void:
	var cb: Variant = layer.get_meta("dismiss_cb") if layer.has_meta("dismiss_cb") else null
	layer.remove_meta("dismiss_cb")
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()

# A sheet on its way out: every control INSIDE it stops answering a finger at once (2026-12-02 sweep). Its buttons
# sit deep in the panel and stayed pressable while it slid out, so a quick second tap ran a purchase twice. The
# layer keeps its own filter (a full-screen layer still takes that tap) and the sheet's body still takes a tap on
# itself, so nothing behind a leaving sheet is pressed through it either. What each control had is kept, so a
# drawer caught on its way out (sheet_drag.gd) answers again: hear_again.
static func still_inside(layer: Node) -> void:
	var saved: Array = []
	_deaf(layer, saved)
	if not layer.has_meta("deaf"):
		layer.set_meta("deaf", saved)
	var p = layer.get_meta("panel") if layer.has_meta("panel") else null
	if is_instance_valid(p) and p is Control:
		(p as Control).mouse_filter = Control.MOUSE_FILTER_STOP

static func hear_again(layer: Node) -> void:
	var saved: Array = layer.get_meta("deaf", [])
	layer.remove_meta("deaf")
	for pair in saved:
		var a: Array = pair
		if is_instance_valid(a[0]):
			(a[0] as Control).mouse_filter = int(a[1]) as Control.MouseFilter

static func _deaf(n: Node, saved: Array = []) -> void:
	for c in n.get_children():
		if c is Control:
			saved.append([c, (c as Control).mouse_filter])
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_deaf(c, saved)

# =====================================================================================
# THE ONE STANDARD FOR POP-UPS, SHEETS AND TOASTS (2026-11-30, Rudy: "consistency all over")
# Every pop-up, bottom sheet, confirm box and information sheet is the SAME thing: a sheet that
# rises from the bottom edge (rounded top, a small handle), a dim behind it that closes it on a
# tap, a picture on top when one exists, the title in UIKit.popup_title, short centred lines,
# numbers as icon + number chips, ONE gold button, then dark ones, then Close. It scrolls by
# itself when it is taller than the phone. Closing is always UIKit.close_sheet.
#
#   UIKit.sheet(host, {                      # -> {"layer", "body", "foot", "close"}
#       "title": "Supply pods",              # the only key you must give
#       "kicker": "COMMANDER",               # small cyan capitals over the title
#       "sub": "Stage 45  ·  Eye of Ion",    # one soft line under the title
#       "pic": texture, "pic_px": 96,        # a picture on top (pic_px = its height)
#       "pic_col": colour,                   # a soft glow in that colour behind the picture
#       "lines": ["Short line.", "Another"], # at most ~5 short lines
#       "chips": [[icon, "1,240"], [icon, "3", colour]],   # icon + number chips, centred, they wrap
#       "bar": [value, max, "2300 / 5150 XP"],             # one progress bar with its words
#       "rows": [[icon, "Name", "value"]],                 # a list: picture, name, value at the right
#       "main": ["OPEN", callable],          # the ONE gold button
#       "second": ["Later", callable],       # a dark button
#       "more": [["Text", callable], ...],   # further dark buttons
#       "close": "Close",                    # the outline button's word ("" = none; tap outside still closes)
#       "keep": true,                        # buttons do NOT close the sheet (you close it: r.close.call())
#       "on_close": callable })
# Need something the keys do not cover? Take r.body (a VBoxContainer inside the scroller) and
# r.foot (the VBoxContainer of buttons, never scrolled) and add your own controls, or call
# UIKit.sheet_frame(host) for the bare frame. UIKit.confirm(host, title, text, yes, no) awaits a
# yes / no. UIKit.toast(host, text, icon) is the one toast.
# =====================================================================================
# every Back button (2026-12-02 touch audit: 70x32 was under a finger; 44 is the floor for a tap)
const BACK_SIZE := Vector2(76, 44)
const SHEET_RADIUS := 28
const SHEET_PAD := 18
# Luna's soft shadows (phase 4; white on clear, tinted dark here): over a sheet's top edge, and round a dialog card
const SHEET_SHADOW := preload("res://ui/shadow_sheet_top.png")
const SHEET_SHADOW_H := 60.0
const SHEET_SHADOW_A := 0.62
const CARD_SHADOW := preload("res://ui/shadow_card.png")
const CARD_SHADOW_A := 0.6
const CARD_SHADOW_PAD := Vector4(38, 34, 38, 46)   # left, top, right, bottom: how far the picture reaches out of the card

# (w2_polish item 4) a sheet that came up BY ITSELF (Home's daily gift box) can be made deaf for its first moment:
# a tap that was already on its way (a bar tap in the very instant the box appears) neither closes it nor presses its
# buttons. Set with deafen(layer); sheet_frame's tap outside / Back and sheet's buttons ask deaf().
const DEAF_MS := 250
static func deafen(layer: Control, ms: int = DEAF_MS) -> void:
	layer.set_meta("deaf_until", Time.get_ticks_msec() + ms)

static func deaf(layer: Control) -> bool:
	return is_instance_valid(layer) and int(layer.get_meta("deaf_until", 0)) > Time.get_ticks_msec()

# the bare frame: dim + rising sheet + scrolling body + pinned foot. -> {layer, body, foot, close}
static func sheet_frame(host: Control, on_close: Callable = Callable(), accent: Color = SURF_NONE, o: Dictionary = {}) -> Dictionary:
	# o (phase 4: every drawer of the game on this one frame): "name" (default "KitSheet"), "z" (20), "dim" (the dim's
	# strength, 0.66), "lock" (true: it stays until its own buttons close it: no tap outside, the finger only
	# stretches it; the Expedition station sheet), "rise" (false: shown in place, no opening: a drawer replacing
	# another), "replaces" (the drawer it replaces: its frozen blur is kept), "pad" (side margins, SHEET_PAD),
	# "top" (top margin, 8)
	var locked: bool = bool(o.get("lock", false))
	var layer := Control.new()
	layer.name = String(o.get("name", "KitSheet"))
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = int(o.get("z", 20))
	host.add_child(layer)
	layer.add_to_group("kit_modal")   # (as UIKit.dialog: hub.gd _modal_new)
	# a dismissal (a tap outside, Back, a pull down): on_close runs once, when the drawer has gone (sheet_drag.gd: a
	# drawer sent away can be caught again on its way out, and then on_close does not run)
	var closer := func():
		if not is_instance_valid(layer) or layer.has_meta("closing") or locked or UIKit.deaf(layer):
			return
		layer.set_meta("dismissed", true)
		if on_close.is_valid():
			layer.set_meta("dismiss_cb", on_close)
		UIKit.close_sheet(layer)
	var dim := Button.new()
	dim.name = "Dim"
	dim.set_meta("no_press", true)   # an overlay, not a button (no press, no tap sound)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(T_BG * 0.4, float(o.get("dim", 0.66)))
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		dim.add_theme_stylebox_override(st, ds)
	if not locked:   # (a locked drawer's dim only holds the page still: Back passes it to the page, as before)
		dim.pressed.connect(func() -> void:
			var sd: Variant = layer.get_meta("sheet_drag") if layer.has_meta("sheet_drag") else null
			if sd is SheetDrag and (sd as SheetDrag).born_down:
				return   # the lift of the touch that opened it is not a tap outside (sheet_drag.gd born_down)
			closer.call())
	dim.modulate.a = 0.0   # (it follows the sheet: sheet_drag.gd _paint)
	layer.add_child(dim)
	var slider := Control.new()   # the slider moves, so the sheet's own layout is never fought by the motion
	slider.name = "Slider"
	slider.set_anchors_preset(Control.PRESET_FULL_RECT)
	slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(slider)
	# Luna's soft shadow over the sheet's top edge (ui/shadow_sheet_top.png, white on clear, tinted dark here): the
	# sheet lifts off the page. It fades with the dim.
	var shade := TextureRect.new()
	shade.name = "TopShadow"
	shade.texture = SHEET_SHADOW
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.self_modulate = Color(0, 0, 0, SHEET_SHADOW_A)
	shade.modulate.a = 0.0
	slider.add_child(shade)
	var panel := PanelContainer.new()
	var pad: int = int(o.get("pad", SHEET_PAD))
	var ss := box(CARD, T_BORDER, SHEET_RADIUS)
	ss.corner_radius_bottom_left = 0
	ss.corner_radius_bottom_right = 0
	ss.shadow_size = 0   # (the soft shadow is Luna's picture above)
	ss.content_margin_left = pad
	ss.content_margin_right = pad
	ss.content_margin_top = int(o.get("top", 8))
	var gest := NavDock.gesture_inset(host.get_viewport()) if host.is_inside_tree() else 0.0   # (2026-12-02 audit: the pinned Close sat on the swipe-home strip)
	ss.content_margin_bottom = 22 + SheetDrag.LIP + gest   # (a lip below the screen: pulled up a little, no gap shows)
	panel.add_theme_stylebox_override("panel", ss)
	surface(dim, SURF_NONE, "dim")         # the page behind is pushed back and frosted, not blacked out (rule 7, frost.gd)
	surface(panel, accent, "sheet")        # the sheet is lit from its top edge, in the colour of what it holds
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_bottom = SheetDrag.LIP
	panel.set_meta("lip", true)
	slider.add_child(panel)
	var place_shade := func() -> void:
		if not is_instance_valid(shade) or not is_instance_valid(panel):
			return
		var wide: float = panel.size.x * 0.06
		shade.position = Vector2(panel.position.x - wide, panel.position.y - SHEET_SHADOW_H + 8.0)
		shade.size = Vector2(panel.size.x + wide * 2.0, SHEET_SHADOW_H)
	panel.item_rect_changed.connect(place_shade)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	col.add_child(sheet_grip())   # the handle: "this slides" - and it does (drag it down: sheet_drag.gd)
	var sc := KineticScroll.new()   # the house list (phase 3); at its top a pull down is the sheet's (hand_top, SheetDrag)
	col.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	sc.set_content(body)
	var foot := VBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	col.add_child(foot)
	# as tall as what is in it, never taller than the phone allows (then the body scrolls)
	var fit_h := func():
		if not is_instance_valid(sc) or not is_instance_valid(host):
			return
		var room: float = maxf(host.size.y - 96.0 - foot.get_combined_minimum_size().y, 120.0)
		sc.custom_minimum_size.y = minf(body.get_combined_minimum_size().y, room)
	body.minimum_size_changed.connect(fit_h)
	foot.minimum_size_changed.connect(fit_h)
	body.resized.connect(fit_h)
	fit_h.call_deferred()
	# a drawer (Rudy 2026-12-02): drag it down by its handle, its head or any still part to close it; its list
	# hands the drag over once it is scrolled to the top. Closing by drag runs `closer` (on_close once).
	layer.set_meta("slider", slider)
	layer.set_meta("panel", panel)
	var drag := SheetDrag.attach(layer, dim, slider, panel, sc, closer)
	drag.locked = locked
	drag.shadow = shade
	var old: Variant = o.get("replaces", null)
	if old is Control and is_instance_valid(old):
		var od: Variant = (old as Control).get_node_or_null("Dim")
		if od is CanvasItem and (od as CanvasItem).has_meta("frost") and dim.has_meta("frost"):
			(dim.get_meta("frost") as Frost).adopt((od as CanvasItem).get_meta("frost") as Frost)
	if host.is_inside_tree() and DisplayServer.get_name() != "headless" and bool(o.get("rise", true)):
		drag.rise()   # rises by its own height with SPATIAL from the frame after it is built; the dim and frost follow it
	else:
		drag.open_now()
	return {"layer": layer, "body": body, "foot": foot, "close": closer, "panel": panel, "drag": drag, "dim": dim}

# rows of a list arrive one after the other (a fade only: inside a scroller a row is not moved). Nothing runs once
# they are in. (w1_motion: the one stagger, Motion.list_in: 25 ms a row and the last row no later than 0.12 s after
# the first. It was 60 ms, then 30 ms a row up to twelve rows: the last row of a sheet was in at 0.62 s.)
static func fade_rows(box: Node, _stagger: float = 0.03) -> void:
	if Perf.lite() or swipe_in or mo() == null or mo().still():
		return
	var rows: Array = []
	for c in box.get_children():
		if c is Control and c.visible and c.is_inside_tree():
			rows.append(c)
	mo().list_in(rows, 0.0, MotionT.T_SELECT)

# an icon + number chip (the standard way to show an amount in a sheet)
static func num_chip(icon: Texture2D, text: String, col: Color = TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pill(CARD_HI, 14, Vector2(11, 5)))
	var row := iconed(icon, text, 14, col, 20.0)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(row)
	return p

# a centred row of chips that wraps: [[icon, "text"], [icon, "text", colour], ...]
static func chip_row(chips: Array) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("h_separation", 8)
	f.add_theme_constant_override("v_separation", 8)
	for c in chips:
		var a: Array = c
		if a.size() >= 2:
			f.add_child(num_chip(a[0], String(a[1]), a[2] if a.size() > 2 else TEXT))
	return f

# a slim progress bar with its words under it
static func sheet_bar(value: float, top: float, text: String = "", col: Color = CYAN) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = maxf(top, 1.0)
	bar.value = clampf(value, 0.0, bar.max_value)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	bar.add_theme_stylebox_override("background", pill(T_TRACK, 4, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", pill(col, 4, Vector2.ZERO))
	v.add_child(bar)
	glide_bar(bar)   # it fills to its value as the sheet opens (2026-12-02 motion pass)
	if text != "":
		v.add_child(label(text, 12, SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	return v

# a list row in a sheet: picture, name, value at the right
static func sheet_row(icon: Texture2D, name: String, value: String = "", value_col: Color = TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pill(T_INSET, 14, Vector2(12, 8)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	if icon != null:
		var tr := TextureRect.new()
		tr.texture = icon
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(26, 26)
		h.add_child(tr)
	var nl := label(name, 14, TEXT)
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(nl)
	if value != "":
		h.add_child(title(value, 15, value_col))
	p.add_child(h)
	return p

# the head of a sheet: picture (with a soft glow), kicker, title, sub. Added to `body`.
static func sheet_head(body: Container, o: Dictionary) -> void:
	var pic: Texture2D = o.get("pic", null)
	if pic != null:
		var px: float = float(o.get("pic_px", 96.0))
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(0, px)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var glow: Color = o.get("pic_col", Color(0, 0, 0, 0))
		var tr := TextureRect.new()
		tr.texture = pic
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if glow.a > 0.0:
			holder.draw.connect(func():
				var c := holder.size * 0.5
				for i in 5:
					holder.draw_circle(c, px * (0.62 - i * 0.09), Color(glow, 0.035 + 0.02 * i)))
		holder.add_child(tr)
		body.add_child(holder)
		if mo() != null and not mo().still():   # the picture grows in with its sheet (once; nothing runs after it)
			# (w1_motion: Motion.grow_in, no bounce: a drawer opening is not an achievement. It was a 0.34 s back-ease.)
			holder.resized.connect(func(): tr.pivot_offset = holder.size * 0.5)
			mo().grow_in(tr, MotionT.POP_FROM, MotionT.T_PRESS)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 3)
	if String(o.get("kicker", "")) != "":
		head.add_child(title(String(o.kicker).to_upper(), 11, CYAN, HORIZONTAL_ALIGNMENT_CENTER))
	var tl := popup_title(String(o.get("title", "")))
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(tl)
	if String(o.get("sub", "")) != "":
		var sl := label(String(o.sub), 13, SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		head.add_child(sl)
	body.add_child(head)

static func sheet(host: Control, o: Dictionary) -> Dictionary:
	var acc: Color = o.get("accent", o.get("pic_col", SURF_NONE))   # "accent": colour = the sheet's light (default: the picture's glow)
	var r := sheet_frame(host, o.get("on_close", Callable()), Color(acc.r, acc.g, acc.b, 0.8) if acc.a > 0.0 else SURF_NONE)
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	sheet_head(body, o)
	var lines: Array = o.get("lines", [])
	if not lines.is_empty():
		var lv := VBoxContainer.new()
		lv.add_theme_constant_override("separation", 6)
		for ln in lines:
			var l := label(String(ln), 14, T_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lv.add_child(l)
		body.add_child(lv)
	if o.has("bar"):
		var b: Array = o.bar
		body.add_child(sheet_bar(float(b[0]), float(b[1]), String(b[2]) if b.size() > 2 else ""))
	var chips: Array = o.get("chips", [])
	if not chips.is_empty():
		body.add_child(chip_row(chips))
	var rows: Array = o.get("rows", [])
	if not rows.is_empty():
		var rv := VBoxContainer.new()
		rv.add_theme_constant_override("separation", 6)
		for rw in rows:
			var a: Array = rw
			rv.add_child(sheet_row(a[0], String(a[1]), String(a[2]) if a.size() > 2 else ""))
		body.add_child(rv)
	var keep: bool = bool(o.get("keep", false))
	var layer: Control = r.layer
	var add_btn := func(spec: Array, gold: bool):
		if spec.size() < 2:
			return
		var b: Button = gold_button(String(spec[0]), 17) if gold else teal_button(String(spec[0]), 14)
		b.custom_minimum_size = Vector2(0, 54 if gold else 44)
		var fn: Callable = spec[1]
		b.pressed.connect(func():
			if not is_instance_valid(layer) or layer.has_meta("closing") or UIKit.deaf(layer):
				return   # the sheet is already leaving: a second tap does not run it again (a double tap paid a refill twice)
			if not keep:
				UIKit.close_sheet(layer)
			if fn.is_valid():
				fn.call())
		foot.add_child(b)
	if o.has("main"):
		add_btn.call(o.main, true)
	if o.has("second"):
		add_btn.call(o.second, false)
	for m in o.get("more", []):
		add_btn.call(m, false)
	var close_text: String = String(o.get("close", "Close"))
	if close_text != "":
		var cb := ghost_button(close_text, 13)
		cb.custom_minimum_size = Vector2(0, 40)
		cb.pressed.connect(r.close)
		foot.add_child(cb)
	return r

# a yes / no question on the standard sheet:
#   if await UIKit.confirm(self, "Reset?", "Every coin comes back.", "Reset"): ...
# (phase 2: a centred dialog card, UIKit.dialog, no longer a drawer: a question waits in the middle of the screen)
static func confirm(host: Control, title_text: String, text: String, yes_text: String = "Yes", no_text: String = "Cancel", pic: Texture2D = null) -> bool:
	var answer := [false, false]   # [answered, yes]
	var card := popup_panel()
	card.name = "ConfirmCard"
	card.custom_minimum_size = Vector2(minf(host.size.x - 2.0 * SIDE - 24.0, 360.0) if host.size.x > 0.0 else 320.0, 0)
	surface(card, SURF_NONE, "sheet")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)
	if pic != null:
		var tr := TextureRect.new()
		tr.texture = pic
		tr.custom_minimum_size = Vector2(0, 56)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	v.add_child(popup_title(title_text))
	if text != "":
		var l := label(text, 14, T_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	var d := dialog(host, card, {"name": "KitConfirm", "on_close": func() -> void: answer[0] = true})
	var yes := gold_button(yes_text, 17)
	yes.custom_minimum_size = Vector2(0, 52)
	yes.pressed.connect(func() -> void:
		if answer[0]:
			return
		answer[1] = true
		answer[0] = true
		dialog_close(d.layer))
	v.add_child(yes)
	var no := teal_button(no_text, 14)
	no.custom_minimum_size = Vector2(0, 44)
	no.pressed.connect(func() -> void: dialog_close(d.layer))
	v.add_child(no)
	while not answer[0] and is_instance_valid(host) and host.is_inside_tree():
		await host.get_tree().process_frame
	return answer[1]

# THE ONE TOAST: a dark pill with an optional picture, low on the screen; it rises in, waits, fades.
# A new toast sends the one before it away. col = the colour of the words (gold = something gained).
# (phase 2, MOTION-STANDARD.md 2.3 "Toast") The pill sits on a plain wrapper Control, not a container, so the springs
# own its place: in = it rises TOAST_RISE with SPATIAL while it fades in (FADE); out = it fades and sinks TOAST_SINK;
# a new toast pushes the old one up and out while it comes in (no cut). One visible at a time.
const TOAST_RISE := 16.0
const TOAST_SINK := 8.0
const TOAST_PUSH := 40.0
static func toast(host: Control, text: String, icon: Texture2D = null, col: Color = TEXT, secs: float = 1.7) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var old := host.get_node_or_null("KitToast") as Control
	if old != null:
		old.name = "KitToastGone"
		_toast_out(old, -TOAST_PUSH)
	var wrap := Control.new()
	wrap.name = "KitToast"
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.z_index = 40
	var p := PanelContainer.new()
	var st := pill(Color(T_PANEL, 0.96), 20, Vector2(18, 11))
	st.border_color = Color(col, 0.35)
	st.set_border_width_all(1)
	st.shadow_color = Color(0, 0, 0, 0.45)
	st.shadow_size = 10
	p.add_theme_stylebox_override("panel", st)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := iconed(icon, text, 14, col, 22.0)
	var tl := row.get_child(row.get_child_count() - 1) as Label
	if tl != null and text.length() > 40:   # a long one wraps inside the screen
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.custom_minimum_size.x = host.size.x - 120.0
	p.add_child(row)
	wrap.add_child(p)
	host.add_child(wrap)
	# the pill is placed by hand inside the wrapper (centred, 20 % up from the bottom); only its y is sprung
	var rest_y := func() -> float: return host.size.y * 0.8 - p.size.y
	var place := func() -> void:
		if not is_instance_valid(p):
			return
		p.size = p.get_combined_minimum_size()
		p.position.x = roundf((host.size.x - p.size.x) * 0.5)
		if not mo().moving(p, "position:y") and not wrap.has_meta("leaving"):
			p.position.y = rest_y.call()
	p.minimum_size_changed.connect(place)
	wrap.resized.connect(place)
	place.call()
	p.position.y = rest_y.call() + TOAST_RISE
	p.modulate.a = 0.0
	mo().to(p, "position:y", rest_y.call(), MotionT.SPATIAL)
	mo().to(p, "modulate:a", 1.0, MotionT.FADE)
	mo().tag("toast")
	Sfx.play("toast")   # (w1_motion: a named hook, silent until the sound pass makes it)
	host.get_tree().create_timer(secs + 0.2).timeout.connect(_toast_late.bind(weakref(wrap)))

static func _toast_late(w: WeakRef) -> void:
	var wrap := w.get_ref() as Control
	if wrap != null and not wrap.has_meta("leaving"):
		_toast_out(wrap, TOAST_SINK)

# a toast leaves: it fades out while it moves by `dy` (down = it sinks, up = a new one pushes it away), then goes
static func _toast_out(wrap: Control, dy: float) -> void:
	if wrap == null or not is_instance_valid(wrap) or wrap.get_child_count() == 0:
		return
	wrap.set_meta("leaving", true)
	var p := wrap.get_child(0) as Control
	mo().to(p, "position:y", p.position.y + dy, MotionT.SPATIAL)
	mo().to(p, "modulate:a", 0.0, MotionT.FADE)
	mo().then(p, "modulate:a", func() -> void:
		if is_instance_valid(wrap):
			wrap.queue_free())

# =====================================================================================
# ONE FAMILY (DESIGN-BAR.md, 2026-11-30): the standard pieces every page builds from.
#   margins      UIKit.SIDE (16 px) at both sides of every page
#   header       UIKit.page_header("STORE", on_back, right_control)   Back + title in capitals + (wallet)
#   tab strip    UIKit.tabs(...) for a page's main tabs, UIKit.sub_tabs(...) under it (never two white strips)
#   card         UIKit.panel(22) (a list card), radius 22, the kit's own padding; no second border style
#   chip         UIKit.chip("Epic", colour) for a word, UIKit.num_chip(icon, "1,240") for an amount
#   price        UIKit.price(icon, 300, can_pay): white when you can pay, RED when you cannot (never gold)
#   buttons      gold_button = the ONE thing to do on the screen, teal_button = second, ghost_button = third
#   sheet        UIKit.sheet(host, {...}), UIKit.confirm(...), UIKit.toast(...)   (see above)
#   locked       NOT SHOWN (Rudy 2026-12-02): a system, mode, tab, building or Store section that a stage
#                opens later is not drawn at all; ONE UIKit.next_card(Unlocks.next_up(save, page)) names the
#                next one. UIKit.locked_chip("Hero Lv.20") stays for things inside an open system (a card,
#                a weapon step) that a level opens
#   new          UIKit.pin_new(tile) when Unlocks.news(...) says so: the gold NEW chip at the tile's top-right
#                corner, until the thing was opened once (Unlocks.opened); UIKit.pop_new(tile) the first sight
#   empty        UIKit.empty_state("One short line.", pic): the commander (or pic) and one line, nothing else
#   red dot      UIKit.dot(control, on), UIKit.tab_dots(row, flags)
#   colour       gold = act now, cyan = info / selected, red = cannot, rarity colours only for rarity
#   text sizes   three a screen: title_font 20-26 (titles, big numbers), 14-15 (names), 11-12 (small print)
#   motion       UIKit.enter / close_sheet / fade_rows / pulse / count_up / fly_reward; 0.15-0.25 s; idle
#                motion only on what is ready to tap (UIKit.breathe); all of it off under Perf.lite()
# =====================================================================================
const SIDE := 16
const RED := T_WARN_TEXT            # "you cannot" (a price you cannot pay, a missing material)
const LOCKED_TINT := Color(0.32, 0.37, 0.48, 0.85)   # multiply a locked thing's picture by this: a dark shape, still readable

# A FINGER-SIZED TAP AREA, THE SAME LOOK (size check 2026-12-03): a short button grows to `h` px tall and its
# drawn shape stays the height it was (each state's box is pulled in by a negative expand margin, as hub.gd's
# glass buttons do). Call it once the button's look and size are set. Its row grows by the difference.
static func tap_tall(b: Control, h: float = 44.0, drawn: float = -1.0) -> void:
	if b == null:
		return
	if drawn < 0.0:
		drawn = maxf(b.custom_minimum_size.y, b.get_combined_minimum_size().y)
	if drawn >= h:
		return
	var k := (h - drawn) * 0.5
	for st in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed", "panel"]:
		if not b.has_theme_stylebox(st):
			continue
		var s := b.get_theme_stylebox(st)
		if not (s is StyleBoxFlat or s is StyleBoxTexture):
			continue
		var s2: StyleBox = s.duplicate()
		s2.set("expand_margin_top", float(s.get("expand_margin_top")) - k)
		s2.set("expand_margin_bottom", float(s.get("expand_margin_bottom")) - k)
		b.add_theme_stylebox_override(st, s2)
	b.custom_minimum_size.y = h

static func page_header(text: String, on_back: Callable, right: Control = null) -> HBoxContainer:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = Vector2(76, 44)   # a finger-sized target (was 70 x 32)
	back.pressed.connect(on_back)
	top.add_child(back)
	top.add_child(screen_title(text))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	if right != null:
		top.add_child(right)
	return top

# an amount to pay: its icon and the number, red when it cannot be paid
static func price(icon: Texture2D, n: int, can_pay: bool = true, size_px: int = 15) -> HBoxContainer:
	var row := iconed(icon, num(n), size_px, TEXT if can_pay else RED, float(size_px) + 5.0)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	return row

# the locked state: a padlock and the one condition ("Stage 12", "Hero Lv.20")
# (w2_polish 3) ONE LOCKED STATE: what is shut says how to open it in one short line, in the same words everywhere,
# on the same padlock chip (locked_chip). A stage gate (Unlocks: open once stage N is CLEARED, stage_unlocked > N)
# reads "Clear stage N" (it read "Stage N", "stage N", "after stage N", "Opens at ..." by page); a pilot level gate
# "Reach pilot Lv.N"; a star gate "Reach N stars".
static func need_stage(n: int) -> String:
	return "Clear stage %d" % n

static func need_pilot(lv: int) -> String:
	return "Reach pilot Lv.%d" % lv

static func need_stars(n: int) -> String:
	return "Reach %d star%s" % [n, "" if n == 1 else "s"]

static func locked_chip(condition: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pill(Color(T_BG, 0.85), 11, Vector2(9, 3)))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(iconed(ic("ui_padlock"), condition, 11, SOFT, 13.0))
	return p

# the same, centred on a line of its own, with what it is in front when given ("Three deals a day  [padlock Stage 6]")
static func locked_chip_row(condition: String, what: String = "") -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	if what != "":
		h.add_child(label(what, 12, SOFT))
	h.add_child(locked_chip(condition))
	return h

# the small NEW chip (gold, capitals): on a thing that opened and was not looked at yet
static func new_chip() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pill(GOLD, 9, Vector2(7, 1)))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(title("NEW", 12, GOLD_INK))
	return p

# THE NEW CHIP IN ITS ONE PLACE (2026-12-02): pinned to the top-right corner of a tile, card, tab or round
# button, a little over its edge, above everything in it. Returns the chip (named "NewChip"; one a host).
static func pin_new(host: Control, inset: Vector2 = Vector2(-4, -6)) -> PanelContainer:
	if host == null or not is_instance_valid(host):
		return null
	var old := host.get_node_or_null("NewChip")
	if old != null:
		return old as PanelContainer
	var p := new_chip()
	p.name = "NewChip"   # (no z_index: it lifted the chip over pop-ups opened later; the last child draws over its host anyway)
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.offset_left = -inset.x
	p.offset_right = -inset.x
	p.offset_top = inset.y
	host.add_child(p)
	_corner_others(host, false)   # the corner is the chip's while it shows: the red dot and a state tag wait under it
	return p

static func unpin_new(host: Control) -> void:
	if host != null and is_instance_valid(host):
		var old := host.get_node_or_null("NewChip")
		if old != null:
			host.remove_child(old)
			old.queue_free()
		_corner_others(host, true)

# the other things that live in a host's top-right corner (UIKit.dot "Dot", the Modes card's "State" tag)
static func _corner_others(host: Control, on: bool) -> void:
	for n in ["Dot", "State"]:
		var c := host.get_node_or_null(n)
		if c is CanvasItem:
			(c as CanvasItem).visible = on

# THE SHORT REVEAL of something that has just opened (2026-12-02): it grows in from small with a soft
# flash, once (Unlocks.first_sight decides "once"); nothing under battery saver.
static func pop_new(ctl: Control, delay: float = 0.25) -> void:
	if ctl == null or not is_instance_valid(ctl) or Perf.lite() or DisplayServer.get_name() == "headless":
		return
	# (w1_motion: something NEW opening is an achievement, so it gets the one bounce: Motion.pop, from POP_FROM on
	# the POP spring, then a warm flash that cools over T_UPGRADE. It was four hand-timed steps on a back-ease from 55 %.)
	ctl.modulate = Color(1, 1, 1, 0.0)
	var go := func():
		if not is_instance_valid(ctl) or not ctl.is_inside_tree() or mo() == null:
			if is_instance_valid(ctl):
				ctl.modulate = Color.WHITE
			return
		var flash := func() -> void:
			if is_instance_valid(ctl) and not mo().reduced:
				var cool := ctl.create_tween()
				cool.tween_interval(MotionT.T_PRESS)   # (the pop's own fade-in is over by then)
				cool.tween_callback(func() -> void: ctl.modulate = Color(1.6, 1.5, 1.1, 1.0))
				MotionT.eased(cool.tween_property(ctl, "modulate", Color.WHITE, MotionT.T_UPGRADE), MotionT.ENTER)
		mo().pop(ctl, MotionT.POP_FROM, delay, flash)
	go.call_deferred()

# ONE "NEXT UP" CARD (2026-12-02): the very next unlock (Unlocks.next_up), small and quiet: its picture,
# "Next" and "<thing> · stage N". Nothing to tap. null when there is nothing left.
static func next_card(info: Dictionary) -> Control:
	if info.is_empty():
		return null
	var p := PanelContainer.new()
	p.name = "NextUp"
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", pill(Color(CARD, 0.82), 16, Vector2(10, 5)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	var tex: Texture2D = info.get("pic", null)
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.custom_minimum_size = Vector2(22, 22)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if not bool(info.get("art", false)):   # (a building's own picture shows as painted)
			tr.modulate = Color(0.75, 0.82, 0.95, 0.9)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(tr)
	var nx := title(String(info.get("lead", "Next")).to_upper(), 12, CYAN)   # ("lead": "New building:" for a building, Unlocks.milestones)
	nx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(nx)
	var l := label("%s  ·  %s" % [String(info.get("name", "")), String(info.get("when", ""))], 13, TEXT)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return p

# the same "next unlock" as a QUIET sub-line, no pill (Home tidy, 2026-12-05: it sits under Home's big stage name, in
# the same block, instead of a banner row of its own): a small picture, "Next" in cyan, the rest in soft grey
static func next_line(info: Dictionary) -> Control:
	if info.is_empty():
		return null
	var h := HBoxContainer.new()
	h.name = "NextUp"
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex: Texture2D = info.get("pic", null)
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.custom_minimum_size = Vector2(22, 22) if bool(info.get("art", false)) else Vector2(16, 16)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not bool(info.get("art", false)):
			tr.modulate = Color(0.75, 0.82, 0.95, 0.85)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(tr)
	var nx := title(String(info.get("lead", "Next")), 12, CYAN)
	nx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(nx)
	var l := label("%s  ·  %s" % [String(info.get("name", "")), String(info.get("when", ""))], 12, SOFT)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return h

# the empty state: a picture (the commander when none is given) and ONE short line
static func empty_state(text: String, pic: Texture2D = null) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 18)
	v.add_child(sp)
	var tex: Texture2D = pic
	if tex == null and ResourceLoader.exists("res://ui/commander_calm.png"):
		tex = load("res://ui/commander_calm.png")
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(0, 84)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	var l := label(text, 14, SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	return v

# "this is ready, tap it": a slow, small swell (one tween that loops; none under battery saver).
# Call it only on the ONE thing that is ready; breathe_stop() when it no longer is.
# (review of pn_home, 10 Dec: none under "Reduce motion" either. motion.gd's rule is that every ambient loop stops with
# it; this one did not, so today's gift cell kept swelling in the Store and in Home's new-day box. Its gold edge stays.)
static func breathe(ctl: Control, amount: float = 1.035) -> void:
	if Perf.lite() or (mo() != null and mo().reduced) or ctl == null or not is_instance_valid(ctl) or ctl.has_meta("breathe") or DisplayServer.get_name() == "headless":
		return
	ctl.resized.connect(func(): ctl.pivot_offset = ctl.size * 0.5)
	ctl.pivot_offset = ctl.size * 0.5
	var tw := ctl.create_tween().set_loops()
	tw.tween_property(ctl, "scale", Vector2(amount, amount), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(ctl, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ctl.set_meta("breathe", tw)

static func breathe_stop(ctl: Control) -> void:
	if ctl != null and is_instance_valid(ctl) and ctl.has_meta("breathe"):
		var tw: Tween = ctl.get_meta("breathe")
		if tw != null and tw.is_valid():
			tw.kill()
		ctl.remove_meta("breathe")
		ctl.scale = Vector2.ONE

# =====================================================================================
# NO PLAIN SURFACES (DESIGN-BAR.md rule 7, Rudy 2026-11-30: "I don't like plain backgrounds... give it some
# bounce... simple stuff, but enough to not make it look plain"). REVIEW-surfaces.md has the pictures.
# No card, sheet, pop-up, chip or dim sits on ONE flat colour: each gets quiet depth from a tiny shader laid
# over the flat box it already is (the box keeps its crisp rounded edge, border and shadow):
#   card / tile / chip   lighter toward the top, deeper toward the foot, a pool of light under the top edge,
#                        a hairline of light on the top edge. A chip (under ~40 px tall) gets gradient + edge only.
#   sheet / pop-up       the same, plus very faint diagonal lines that fade out down the sheet.
#   dim                  the page behind a pop-up is pushed BACK (softened, a little colour drained, a blue-lit
#                        middle and a dark rim), not hidden behind a flat black sheet.
#   moment / page        a full surface with no wallpaper: navy top to near-black foot, one pool of light in
#                        the accent colour, the same faint lines; on a moment the light breathes slowly.
# The light takes an ACCENT: the colour of what the surface holds (rarity, element, planet, gold = act now).
# No accent = a cool neutral light. Colour still only means something.
#
# YOU RARELY CALL ANYTHING: surface_hook (installed by Flow at start) gives the recipe to every PanelContainer /
# Panel whose box is a flat kit box, to card-sized dark Buttons, and to every dark see-through full-screen
# ColorRect / Button (a dim). The accent is read from the box's own coloured border (Color(col, 0.4) edge =
# a card that glows faintly in col). By hand:
#   UIKit.surface(node, accent, kind)        kind "card" (default) | "sheet" | "dim" | "moment" | "page"
#   UIKit.accented(stylebox, accent)         tag a StyleBoxFlat with an accent other than its border (-> the box)
#   UIKit.dim_rect()                         the dim behind a pop-up, ready made (a ColorRect, full screen)
#   UIKit.moment_bg(accent, at)              the full-screen back of a reward / unlock moment (light at `at`, 0..1)
#   UIKit.page_bg(accent)                    the body of a page that shows no wallpaper
#   UIKit.flat(node_or_stylebox)             leave this one alone
# Cost: no extra draw call, no texture, no per-frame script; materials are shared (one per recipe and accent).
# Battery saver (Perf.lite): the dim does not soften the page and nothing breathes.
# =====================================================================================
const SURFACES := true     # false = every surface flat again
const DIM_BLUR := true     # false = the dim tints the page without softening it
const SURF_NONE := Color(0, 0, 0, 0)

const _SURF_CARD := "shader_type canvas_item;
uniform vec4 accent : source_color = vec4($LIGHT, 0.0);
uniform float px = 1.0;
uniform float big = 0.0;
void fragment() {
	vec2 fw = fwidth(UV);
	// only the flat box itself: text and pictures drawn by the same control carry a texture and are left alone
	if (TEXTURE_PIXEL_SIZE.x > 0.2 && fw.x > 0.0 && fw.y > 0.0 && UV.x > 0.0 && UV.x < 1.0 && UV.y > 0.0 && UV.y < 1.0) {
		vec2 sz = 1.0 / fw / px;
		vec2 p = UV * sz;
		vec3 c = COLOR.rgb;
		float dark = 1.0 - smoothstep(0.3, 0.75, dot(c, vec3(0.3, 0.59, 0.11)));
		float roomy = smoothstep(34.0, 72.0, sz.y);
		vec3 light = mix($LIGHT, accent.rgb, accent.a);
		float g = 1.0 - UV.y;
		c += light * (0.045 + 0.05 * accent.a) * g * g * dark;
		c *= 1.0 - (0.12 + 0.10 * roomy) * UV.y * UV.y * mix(0.2, 1.0, dark);
		vec2 q = (p - vec2(sz.x * 0.5, 0.0)) / vec2(sz.x * 0.6, min(sz.y, 240.0) * 0.85);
		float pool = max(0.0, 1.0 - dot(q, q));
		c += light * pool * pool * (0.055 + 0.11 * accent.a) * dark * roomy;
		c += light * (1.0 - smoothstep(1.0, 2.4, p.y * px)) * 0.12 * dark;
		if (big > 0.5) {
			float ln = smoothstep(0.8, 1.0, abs(fract((p.x - p.y) / 11.0) * 2.0 - 1.0));
			c += light * ln * 0.022 * g * dark;
		}
		COLOR.rgb = c;
	}
}"

const _SURF_DIM_LITE := "shader_type canvas_item;
void fragment() {
	vec2 v = SCREEN_UV - vec2(0.5, 0.36);
	float rim = clamp(dot(v, v) * 1.7, 0.0, 1.0);
	COLOR = vec4(mix($DIM_MID, $DIM_RIM, rim), clamp(COLOR.a * (0.9 + 0.22 * rim), 0.0, 1.0));
}"

const _SURF_DEEP := "shader_type canvas_item;
uniform vec4 accent : source_color = vec4($DEEP_LIGHT, 0.0);
uniform vec2 at = vec2(0.5, 0.34);
uniform float drift = 0.0;
uniform float px = 1.0;
void fragment() {
	vec2 sz = 1.0 / max(fwidth(UV), vec2(0.000001)) / px;
	vec2 p = UV * sz;
	vec3 light = mix($DEEP_LIGHT, accent.rgb, accent.a);
	vec3 c = mix($DEEP_TOP, $DEEP_FOOT, smoothstep(0.0, 1.0, UV.y));
	vec2 o = at + drift * vec2(sin(TIME * 0.21), cos(TIME * 0.17)) * 0.025;
	vec2 q = (UV - o) * sz / (sz.x * 0.95);
	float pool = max(0.0, 1.0 - dot(q, q));
	c += light * pool * pool * 0.2 * (1.0 + drift * 0.12 * sin(TIME * 0.6));
	float ln = smoothstep(0.8, 1.0, abs(fract((p.x - p.y) / 12.0) * 2.0 - 1.0));
	c += light * ln * 0.014 * (1.0 - UV.y);
	COLOR = vec4(c, COLOR.a);
}"

static var _surf_shaders := {}
static var _surf_mats := {}

static func _surf_shader(code: String) -> Shader:
	if not _surf_shaders.has(code):
		var s := Shader.new()
		s.code = surf_code(code)
		_surf_shaders[code] = s
	return _surf_shaders[code]

# THE TOKENS IN THE SURFACES: the recipes' light and their deep gradients are mixed from the token set (rule 7 "no
# plain surfaces" still holds: quiet depth from the tokens, never a new colour)
const SURF_TOKENS := {
	"$LIGHT": T_TEXT2,                       # the neutral light on a card / sheet (no accent)
	"$DEEP_LIGHT": T_TEXT2,                  # the neutral pool of light on a page / moment
	"$DEEP_TOP": T_PANEL * 0.45 + T_BG * 0.55,   # a page / moment: between panel and background at the top...
	"$DEEP_FOOT": T_BG * 0.4,                # ...to a deeper background at the foot
	"$DIM_MID": T_BG * 0.7 + T_PANEL * 0.3,  # the dim behind a pop-up: background lifted a little in the middle...
	"$DIM_RIM": T_BG * 0.2,                  # ...and deeper at the rim
}
static func surf_code(code: String) -> String:
	for k in SURF_TOKENS:
		var c: Color = SURF_TOKENS[k]
		code = code.replace(String(k), "vec3(%.4f, %.4f, %.4f)" % [c.r, c.g, c.b])
	return code

# the shared material of a recipe in an accent colour (accent.a = how much of the colour: 0 = the neutral light)
static func surface_mat(kind: String = "card", accent: Color = SURF_NONE, at: Vector2 = Vector2(0.5, 0.34)) -> ShaderMaterial:
	var lite := Perf.lite()
	var acc := Color(snappedf(accent.r, 0.04), snappedf(accent.g, 0.04), snappedf(accent.b, 0.04), snappedf(accent.a, 0.1))
	var key := "%s|%s|%s|%d" % [kind, acc.to_html(true), str(at), int(lite)]
	if _surf_mats.has(key):
		return _surf_mats[key]
	var m := ShaderMaterial.new()
	var px := 1.0
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		px = maxf(tree.root.get_final_transform().get_scale().x, 0.25)
	match kind:
		"dim":
			m.shader = _surf_shader(_SURF_DIM_LITE)   # (the blurred dim wears its own frozen blur: frost.gd, phase 4)
			m.set_shader_parameter("px", px)
		"moment", "page":
			m.shader = _surf_shader(_SURF_DEEP)
			m.set_shader_parameter("accent", acc)
			m.set_shader_parameter("at", at)
			m.set_shader_parameter("drift", 1.0 if kind == "moment" and not lite else 0.0)
			m.set_shader_parameter("px", px)
		_:
			m.shader = _surf_shader(_SURF_CARD)
			m.set_shader_parameter("accent", acc)
			m.set_shader_parameter("px", px)
			m.set_shader_parameter("big", 1.0 if kind == "sheet" else 0.0)
	_surf_mats[key] = m
	return m

# give `n` (a panel, a ColorRect, a card-like button) the recipe by hand
static func surface(n: CanvasItem, accent: Color = SURF_NONE, kind: String = "card", at: Vector2 = Vector2(0.5, 0.34)) -> void:
	if not SURFACES or n == null or DisplayServer.get_name() == "headless":
		return
	if kind == "dim" and Frost.enabled():
		Frost.attach(n)   # (phase 4) the page behind, frozen and blurred once when it shows: frost.gd
	else:
		n.material = surface_mat(kind, accent, at)
	n.remove_meta("surf_auto")

# a StyleBoxFlat whose surface glows in `accent` (when the border is not that colour already)
static func accented(sb: StyleBoxFlat, accent: Color) -> StyleBoxFlat:
	sb.set_meta("surf", true)
	sb.set_meta("accent", accent)
	return sb

# leave this node or stylebox as it is
static func flat(what: Object) -> void:
	if what != null:
		what.set_meta("flat", true)

# the dim behind a pop-up: the page stays visible, pushed back. `strength` as the old flat dims (0.6-0.7).
static func dim_rect(strength: float = 0.66) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(T_BG * 0.4, strength)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	surface(d, SURF_NONE, "dim")
	return d

# the full-screen back of a reward or unlock moment, lit in `accent` at `at` (0..1 of the screen)
static func moment_bg(accent: Color = SURF_NONE, at: Vector2 = Vector2(0.5, 0.34), alpha: float = 0.96) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(T_BG * 0.4, alpha)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface(d, accent, "moment", at)
	return d

# the body of a page that shows no wallpaper
static func page_bg(accent: Color = SURF_NONE, at: Vector2 = Vector2(0.5, 0.0)) -> ColorRect:
	var d := ColorRect.new()
	d.color = T_BG
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface(d, accent, "page", at)
	return d

# the accent a flat box asks for: its tag, else its own coloured border
static func _surf_accent(f: StyleBoxFlat) -> Color:
	if f.has_meta("accent"):
		return f.get_meta("accent")
	var b := f.border_color
	if Color(b, 1.0).is_equal_approx(T_BORDER) or Color(b, 1.0).is_equal_approx(T_BORDER.lerp(T_TEXT2, 0.35)):
		return SURF_NONE   # the structural border (tokens) is not an accent: the card keeps the neutral light
	if f.border_width_top > 0 and b.a >= 0.25 and b.s >= 0.25:
		return Color(b.r, b.g, b.b, clampf(b.a * 1.3, 0.45, 1.0))
	return SURF_NONE

static func _surf_is_dim(c: Color, ctl: Control) -> bool:
	if c.a < 0.35 or c.a > 0.97 or c.get_luminance() > 0.08:
		return false
	var vp := ctl.get_viewport_rect().size
	return ctl.size.x >= vp.x * 0.8 and ctl.size.y >= vp.y * 0.6

# what the hook does to one node (deferred, so the box it was given is known)
static func _surf_auto(n, first: bool = false) -> void:
	if not is_instance_valid(n) or not (n is Control) or not n.is_inside_tree() or n.has_meta("flat"):
		return
	var ctl: Control = n
	var own: bool = ctl.has_meta("surf_auto")
	if ctl.material != null and not own:
		return   # set by hand
	var mat: ShaderMaterial = null
	if ctl is ColorRect:
		if _surf_is_dim((ctl as ColorRect).color, ctl):
			mat = surface_mat("dim")
	else:
		var sb: StyleBox = null
		if ctl is Button:
			if ctl.has_theme_stylebox_override("normal"):
				sb = ctl.get_theme_stylebox("normal")
		elif ctl.has_theme_stylebox_override("panel"):
			sb = ctl.get_theme_stylebox("panel")
		var f := sb as StyleBoxFlat
		if f != null and f.draw_center and not f.has_meta("flat"):
			var bg := f.bg_color
			if ctl is Button:
				if (ctl as Button).text == "" and _surf_is_dim(bg, ctl):
					mat = surface_mat("dim")
				elif f.has_meta("surf") or (bg.a >= 0.85 and bg.get_luminance() < 0.2 and ctl.size.y >= 48.0):
					mat = surface_mat("card", _surf_accent(f))
			elif bg.a >= 0.1 or f.has_meta("surf"):
				var is_sheet: bool = f.corner_radius_top_left >= 24 and (f.corner_radius_bottom_left == 0 or f.shadow_size >= 16)
				mat = surface_mat("sheet" if is_sheet else "card", _surf_accent(f))
	# its box may change later (selected / not, another rarity): look again then (panels always, a button once it is a card)
	if (mat != null or (first and (ctl is PanelContainer or ctl is Panel))) and not (ctl is ColorRect) and not ctl.has_meta("surf_watch"):
		ctl.set_meta("surf_watch", true)
		ctl.theme_changed.connect(func(): UIKit._surf_auto.call_deferred(ctl))
	if mat != null:
		if mat.shader == _surf_shader(_SURF_DIM_LITE) and Frost.enabled() and (_fading_in(ctl) or ctl.has_meta("frost")):
			# (phase 4) a dim found by the hook gets the frozen blur too (frost.gd), when it is fading IN over a page that
			# then holds still (a pop-up, the fight's pause and pick screens). A wash that is already up and only fades
			# away while the page behind moves again (battle.gd _undim after a pick) keeps the plain tint: a frozen
			# picture would hide the fight coming back to life under it.
			Frost.attach(ctl)
		else:
			ctl.material = mat
		ctl.set_meta("surf_auto", true)
	elif own:
		ctl.material = null
		ctl.remove_meta("surf_auto")

# is this control (with its parents) still nearly invisible: about to fade in?
static func _fading_in(ctl: CanvasItem) -> bool:
	var a := ctl.self_modulate.a
	var n: Node = ctl
	while n is CanvasItem:
		a *= (n as CanvasItem).modulate.a
		n = n.get_parent()
	return a < 0.5

# installed once on the tree (Flow._ready): every surface of every page gets its recipe as it is built
static func surface_hook(tree: SceneTree) -> void:
	if not SURFACES or tree == null or tree.root.has_meta("surf_hook") or DisplayServer.get_name() == "headless":
		return
	tree.root.set_meta("surf_hook", true)
	var seen := func(n: Node):
		if n is PanelContainer or n is Panel or n is ColorRect or n is Button:
			UIKit._surf_auto.call_deferred(n, true)
	tree.node_added.connect(seen)
	var walk: Array = [tree.root]
	while not walk.is_empty():
		var n: Node = walk.pop_back()
		seen.call(n)
		for ch in n.get_children():
			walk.append(ch)

# the handle at the top of every drawer (sheet_frame, and the hand-built sheets that use SheetDrag)
static func sheet_grip() -> Control:
	var grip := Control.new()
	grip.custom_minimum_size = Vector2(0, 10)
	grip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grip.draw.connect(func(): grip.draw_style_box(pill(T_TEXT2.lerp(T_BORDER, 0.4), 2, Vector2.ZERO), Rect2(grip.size.x * 0.5 - 22.0, 3.0, 44.0, 5.0)))
	return grip
