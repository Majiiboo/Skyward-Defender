class_name UIKit
extends RefCounted
# Shared look for every menu screen (Gear, Modes, Quests, Store), so they all match
# Home's Glass look (glass.gd): see-through dark glass over the frosted world (hub
# Frost), a thin light-cyan edge and a faint sheen, gold for the main action, teal for
# secondary actions, purple for premium, rarity colours on tiles.

const CYAN := Color(0.31, 0.88, 1.0)
const PURPLE := Color(0.71, 0.55, 1.0)
const GOLD := Color(1.0, 0.784, 0.27)
const MUTED := Color(0.62, 0.70, 0.84)
const INK := Color(0.04, 0.063, 0.172)

# ---- the CLEAN look (Rudy, 2026-11-09, mock-up "Round 2 · Clean"): flat cards, no gloss, no dark
# lip under buttons, pill tabs and chips, one gold button per screen, Oxanium for titles and
# numbers, Inter for everything else. CLEAN false = the older glass + Luna kit look.
const CLEAN := true
const CARD := Color(0.055, 0.09, 0.157)       # the card colour (#0e1728)
const CARD_HI := Color(0.094, 0.145, 0.239)   # a raised button on a card (#18253d)
const TEXT := Color(0.933, 0.957, 1.0)
const SOFT := Color(0.56, 0.635, 0.74)        # small grey text
const GOLD_INK := Color(0.14, 0.094, 0.0)     # text on gold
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
		var c := box(Color(CARD, 0.94), Color(1, 1, 1, 0.05), maxf(radius, 16.0))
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
const STAT_DIM := Color(0.6, 0.68, 0.8, 0.85)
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

static func _style_btn(b: Button, normal: StyleBoxFlat, pressed: StyleBoxFlat, text_col: Color) -> void:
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
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", box(Color(0.1, 0.1, 0.14, 0.6), Color(1, 1, 1, 0.08), 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.55, 0.65))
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
					l.add_theme_color_override("font_color", Color(0.62, 0.66, 0.76, col.a))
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

# Touch feedback on every kit button (dev140): a small squeeze while held, a springy
# release. Connected once per button.
static func press_fx(b: Button) -> void:
	if b.has_meta("press_fx"):
		return
	b.set_meta("press_fx", true)
	b.button_down.connect(func():
		Sfx.play("tap")
		_tapped = b
		_tapped_ms = Time.get_ticks_msec()
		b.pivot_offset = b.size * 0.5
		var tw := _press_tween(b)
		tw.tween_property(b, "scale", Vector2(0.95, 0.95), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_method(_press_tint.bind(b), b.self_modulate.r, 0.9, 0.07))
	b.button_up.connect(func():
		var tw := _press_tween(b)
		tw.tween_property(b, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_method(_press_tint.bind(b), b.self_modulate.r, 1.0, 0.14))

# one press tween per button: a new press or release kills the last one, so fast taps never leave two
# tweens fighting over the scale (2026-12-02 motion pass)
static func _press_tween(b: Button) -> Tween:
	var old: Tween = b.get_meta("press_tw") as Tween if b.has_meta("press_tw") else null
	if old != null and old.is_valid():
		old.kill()
	var tw := b.create_tween().set_parallel(true)
	b.set_meta("press_tw", tw)
	return tw

# the press darkens the button a touch (its own alpha is left alone: some pages fade a button by it)
static func _press_tint(v: float, b: Button) -> void:
	if is_instance_valid(b):
		b.self_modulate = Color(v, v, v, b.self_modulate.a)

# ---- MOTION, one place (2026-12-02 motion pass, Rudy: "smoothness overall") ----
# The house timings and eases. New motion should use these so every page moves alike.
const T_QUICK := 0.15     # a small answer to a tap (a chip, a tint)
const T_MOVE := 0.24      # something moves to a new place (a tab's pill, a page sliding in)
const T_BAR := 0.5        # a bar or a number glides to its value
# ease with a small overshoot (the same curve as the bottom bar's notch, nav_dock.gd _back_out)
static func back_out(t: float) -> float:
	var c := 1.05   # one soft settle, no second wobble
	var u := t - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u
# a per-frame "chase": the share of the gap to close this frame, the same speed at 30, 60 or 120 fps
# (rate 13.4 = 0.2 a frame at 60 fps)
static func chase(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)

# A bar arrives at its value instead of being drawn there: it glides up from `from` (0 by default)
# when it enters the screen. Battery saver: drawn at its value. Works for ProgressBar and TextureProgressBar.
static func glide_bar(bar: Range, from: float = 0.0, secs: float = T_BAR) -> void:
	if bar == null or Perf.lite() or DisplayServer.get_name() == "headless":
		return
	var to: float = bar.value
	if is_equal_approx(to, from):
		return
	bar.step = 0.0   # (a whole-number step would make it tick instead of glide)
	bar.value = from
	var go := func():
		if not is_instance_valid(bar):
			return
		var tw := bar.create_tween()
		tw.tween_property(bar, "value", to, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.08)
	if bar.is_inside_tree():
		go.call()
	else:
		bar.tree_entered.connect(go, CONNECT_ONE_SHOT)

# Entrance (dev145): the children of a container rise and fade in one after another, so a
# page or a tab's content arrives instead of appearing. Call after filling the container.
# RULE (Rudy 2026-11-26, "the page feels like it refreshes every time you click something"): an entrance
# plays when you ARRIVE at a page or a tab, never after a tap inside it. A handler that changed something
# updates that thing; it does not call this. `from` = only the children from that index on (the part
# under a row of sub-tabs, when a sub-tab is switched: reveal_under).
static func reveal(box: Node, stagger: float = 0.035, rise: float = 14.0, from: int = 0) -> void:
	if box == null or not box.is_inside_tree():
		return   # (not on screen: nothing to animate, and nothing may be left see-through for ever)
	var items: Array = []
	for c in box.get_children():
		if c.get_index() < from:
			continue
		if c is Control and c.visible:
			c.modulate.a = 0.0
			items.append(c)
	if items.is_empty():
		return
	await box.get_tree().process_frame   # let the container lay them out first
	var i := 0
	for c in items:
		if not is_instance_valid(c) or c.is_queued_for_deletion():
			continue
		var ctl: Control = c
		var tw := ctl.create_tween().set_parallel(true)
		tw.tween_property(ctl, "modulate:a", 1.0, 0.22).set_delay(i * stagger)
		# a small rise, done through position so containers can still lay out
		var y0 := ctl.position.y
		ctl.position.y = y0 + rise
		tw.tween_property(ctl, "position:y", y0, 0.28).set_delay(i * stagger).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		i += 1

# A sub-tab was switched: only what sits UNDER the row of sub-tabs arrives (quickly); everything above it,
# and the row itself, stays where it is. With no sub-tab row in the box nothing is animated.
static func reveal_under(box: Node) -> void:
	var at := -1
	for c in box.get_children():
		if c.has_meta("sub_tabs"):
			at = c.get_index()
	if at >= 0:
		reveal(box, 0.02, 8.0, at + 1)

# ---- motion pass, part two (2026-11-28): what a TAP may move ----
# The rule above stands (no entrance after a tap). These are the small moves a tap may make: the thing that
# changed answers, in 0.15-0.2 s, and nothing else on the page stirs. Battery saver (Perf.lite) skips them all.

# A tab or sub-tab was switched: the children of `box` from index `from` on arrive TOGETHER (no stagger), a few
# px from the side the tab lies on (dir 1 = the new tab is to the right, -1 = to the left, 0 = fade only).
static func slide_in(box: Node, dir: int = 0, from: int = 0, px: float = 14.0) -> void:
	if Perf.lite() or not box.is_inside_tree():
		return
	var items: Array = []
	for c in box.get_children():
		if c.get_index() >= from and c is Control and c.visible:
			c.modulate.a = 0.0
			c.create_tween().tween_property(c, "modulate:a", 1.0, 0.17)   # the fade starts on the very next frame: no empty frame
			items.append(c)
	if items.is_empty() or dir == 0:
		return
	await box.get_tree().process_frame   # let the container lay them out first, then the slide
	for c in items:
		if not is_instance_valid(c) or c.is_queued_for_deletion():
			continue
		var ctl: Control = c
		var x0 := ctl.position.x
		ctl.position.x = x0 + px * signf(dir)
		ctl.create_tween().tween_property(ctl, "position:x", x0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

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
static func swap_in(ctl: Control, dir: int = 0, rise: float = 0.0, secs: float = 0.18) -> void:
	if Perf.lite() or ctl == null:
		return
	ctl.modulate.a = 0.0
	if not ctl.is_inside_tree():
		await ctl.tree_entered   # (not `ready`: it comes once in a node's life, so a control added again would stay see-through)
	ctl.create_tween().tween_property(ctl, "modulate:a", 1.0, secs * 0.9)   # the fade starts at once: no empty frame
	if dir == 0 and rise == 0.0:
		return
	await ctl.get_tree().process_frame   # the move waits for the container to place it
	if not is_instance_valid(ctl) or ctl.is_queued_for_deletion():
		return
	var p0 := ctl.position
	ctl.position = p0 + Vector2(12.0 * signf(dir), rise)
	ctl.create_tween().tween_property(ctl, "position", p0, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# The one tile / number that changed answers the tap: a quick swell that settles, a moment brighter.
static func pulse(ctl: Control, amount: float = 1.06) -> void:
	if Perf.lite() or ctl == null or not is_instance_valid(ctl):
		return
	if not ctl.is_inside_tree():
		await ctl.tree_entered
	await ctl.get_tree().process_frame   # after the container has given it its size
	if not is_instance_valid(ctl) or ctl.is_queued_for_deletion():
		return
	ctl.pivot_offset = ctl.size * 0.5
	ctl.scale = Vector2(amount, amount)
	var was := ctl.modulate
	ctl.modulate = Color(was.r * 1.35, was.g * 1.35, was.b * 1.35, was.a)
	var tw := ctl.create_tween().set_parallel(true)
	tw.tween_property(ctl, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctl, "modulate", was, 0.2)

# A whole layer was rebuilt (a full page that redraws itself after a tap): the new one fades in OVER the old
# one, which is freed when it is covered. What did not change does not flicker (same pixels under and over);
# what changed cross-fades. With no old layer the new one simply fades in.
static func cross_fade(old: Node, fresh: Control, secs: float = 0.16) -> void:
	var has_old := old != null and is_instance_valid(old) and not old.is_queued_for_deletion()
	if Perf.lite() or not fresh.is_inside_tree() or DisplayServer.get_name() == "headless":
		if has_old:
			old.queue_free()
		return
	fresh.modulate.a = 0.0
	var tw := fresh.create_tween()
	tw.tween_property(fresh, "modulate:a", 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if has_old:
		tw.tween_callback(old.queue_free)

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

# Keep a scrolling list where it is across a refill of its content: call before the refill.
static func hold_scroll(n: Node) -> void:
	var up := n
	while up != null and not (up is ScrollContainer):
		up = up.get_parent()
	if up == null or not up.is_inside_tree():
		return
	var sc: ScrollContainer = up
	var at := sc.scroll_vertical
	if at <= 0:
		return
	for i in 2:
		await sc.get_tree().process_frame
		if not is_instance_valid(sc):
			return
		sc.scroll_vertical = at

# A light sweep across a gold button every few seconds (dev145): a thin bright band
# slides over it, clipped to the button, so the main action catches the eye.
static func sheen(b: Button) -> void:
	if b.has_meta("sheen") or Perf.lite():
		return
	b.set_meta("sheen", true)
	b.clip_contents = true
	var band := Control.new()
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
	tw.tween_method(func(v: float): x[0] = v; band.queue_redraw(), -0.4, 1.4, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(2.6)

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
	h.add_child(label(num(n), font, col))
	return h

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
	return h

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
		var gn := box(Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.24), 14)
		_style_btn(b, gn, box(Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.4), 14), TEXT)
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
	s.bg_color = Color(1.0, 0.35, 0.42)
	s.set_corner_radius_all(5)
	s.set_border_width_all(1)
	s.border_color = Color(0.04, 0.06, 0.17)
	d.add_theme_stylebox_override("panel", s)
	d.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	d.offset_left = -19.0   # a little in from the corner: on a rounded pill the corner itself is cut away (Rudy, dev265)
	d.offset_right = -9.0
	d.offset_top = 5.0
	d.offset_bottom = 15.0
	d.visible = b.get_node_or_null("NewChip") == null   # under a NEW chip until it goes (pin_new / unpin_new)
	b.add_child(d)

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
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	if CLEAN:
		return _clean_tabs(row, names, on_pick, selected, dots, hidden, icons)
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

# The CLEAN tab strip (mock-up "Round 2 · Clean"): one dark pill, the open tab a white pill with
# dark text; with icons, the other tabs show only their icon (dimmed), so even five fit a phone.
static func _clean_tabs(row: HBoxContainer, names: Array, on_pick: Callable, selected: int, dots: Array, hidden: Array, icons: Array) -> HBoxContainer:
	row.add_theme_constant_override("separation", 2)
	var bg := pill(Color(CARD, 0.9), 22, Vector2.ZERO)
	row.draw.connect(func(): row.draw_style_box(bg, Rect2(Vector2.ZERO, row.size).grow(4.0)))
	surface(row)   # the strip is lit from its top edge like a card (rule 7)
	var buttons: Array = []
	var map: Array = []
	var has_icons := false
	for i in names.size():
		if hidden.has(i):
			continue
		var b := TapButton.new()
		b.text = names[i]
		b.set_meta("tab_name", names[i])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		b.add_theme_font_size_override("font_size", 14)
		b.clip_text = true
		if i < icons.size() and icons[i] != null:
			b.icon = icons[i]
			b.add_theme_constant_override("icon_max_width", 26)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.expand_icon = true
			has_icons = true
		row.add_child(b)
		buttons.append(b)
		map.append(i)
	row.set_meta("tab_map", map)
	var paint := func(sel: int, animate: bool):
		for j in buttons.size():
			var bj: Button = buttons[j]
			var on: bool = int(map[j]) == sel
			# THE OPEN TAB (Rudy 2026-12-02: "one big white bar across, I don't like that"): no longer a solid white
			# pill but a dark lit one with a thin cyan rim and a soft glow, white name and icon; closed tabs stay
			# dimmed icons on the dark strip. White is kept for nothing that large on a dark screen.
			var on_box := box(Color(0.075, 0.13, 0.235), Color(CYAN, 0.7), 19, 1)
			on_box.content_margin_left = 8
			on_box.content_margin_right = 8
			on_box.content_margin_top = 2
			on_box.content_margin_bottom = 2
			on_box.shadow_color = Color(CYAN, 0.22)
			on_box.shadow_size = 7
			var off_box := pill(Color(1, 1, 1, 0.0), 19, Vector2(4, 2))
			for st in ["normal", "hover", "disabled"]:
				bj.add_theme_stylebox_override(st, on_box if on else off_box)
			bj.add_theme_stylebox_override("pressed", on_box if on else pill(Color(1, 1, 1, 0.08), 19, Vector2(4, 2)))
			bj.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var ink: Color = TEXT if on else SOFT
			for c in ["font_color", "font_hover_color", "font_pressed_color"]:
				bj.add_theme_color_override(c, ink)
			bj.add_theme_color_override("icon_normal_color", Color.WHITE if on else Color(1, 1, 1, 0.45))
			bj.add_theme_color_override("icon_hover_color", Color.WHITE if on else Color(1, 1, 1, 0.7))
			if bj.icon != null:
				# icon-only when closed, icon + name when open (the open one takes more room)
				bj.text = String(bj.get_meta("tab_name")) if on else ""
				bj.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if on else HORIZONTAL_ALIGNMENT_CENTER
				# the open tab WIDENS and the old one narrows over T_MOVE instead of jumping (2026-12-02 motion pass)
				var want: float = 2.2 if on else 1.0
				if animate and not Perf.lite() and bj.is_inside_tree() and not is_equal_approx(bj.size_flags_stretch_ratio, want):
					bj.create_tween().tween_property(bj, "size_flags_stretch_ratio", want, T_MOVE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				else:
					bj.size_flags_stretch_ratio = want
			press_fx(bj)
	for j in buttons.size():
		var i: int = int(map[j])
		buttons[j].pressed.connect(func():
			paint.call(i, true)
			on_pick.call(i))
	paint.call(tab_shown(names, selected, hidden), false)
	tab_dots(row, dots)
	if buttons.size() <= 1:   # one tab only (the others not reached yet): nothing to switch, so no strip at all
		row.visible = false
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
static func enter(page: Control) -> void:
	if page.is_inside_tree():
		tap_fix(page.get_tree())
	page.modulate.a = 0.0
	var y0 := page.position.y
	var dir: int = nav_dir if not Perf.lite() else 0
	var x0 := page.position.x
	if dir != 0:
		page.position.x = x0 + 40.0 * float(dir)
	else:
		page.position.y = y0 + 28.0
	# The motion starts two frames after the page is built (2026-12-01): the frame that builds a page and its
	# first draw are the long ones, and a tween started before them jumped a third of the way at once (menu
	# stutter on dev408, tools/dev/menu_probe.gd). Hidden meanwhile, so nothing shows the wait.
	if page.is_inside_tree() and DisplayServer.get_name() != "headless":
		await page.get_tree().process_frame
		await page.get_tree().process_frame
		if not is_instance_valid(page) or not page.is_inside_tree():
			return
	var tw := page.create_tween().set_parallel(true)
	tw.tween_property(page, "modulate:a", 1.0, 0.22)
	if dir != 0:
		tw.tween_property(page, "position:x", x0, T_MOVE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(page, "position:y", y0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# A page leaves: it sinks and fades, then frees itself. Returns at once.
static func leave(page: Control) -> void:
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in page.get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := page.create_tween().set_parallel(true)
	tw.tween_property(page, "modulate:a", 0.0, 0.16)
	if nav_dir != 0 and not Perf.lite():   # a bottom-bar tab change: it leaves the other way, sideways
		tw.tween_property(page, "position:x", page.position.x - 30.0 * float(nav_dir), 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		tw.tween_property(page, "position:y", page.position.y + 18.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(page.queue_free)

# A floating panel (pause menu, pop-ups) pops into place: from slightly small and clear.
static func pop_in(panel: Control, from_scale: float = 0.92) -> void:
	panel.pivot_offset = panel.size * 0.5 if panel.size != Vector2.ZERO else panel.custom_minimum_size * 0.5
	panel.scale = Vector2(from_scale, from_scale)
	panel.modulate.a = 0.0
	var tw := panel.create_tween().set_parallel(true)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.16)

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
	b.add_theme_stylebox_override("normal", nine(face, 14.0, Vector2(6, 4)))
	b.add_theme_stylebox_override("hover", nine(face, 14.0, Vector2(6, 4)))
	b.add_theme_stylebox_override("pressed", nine(face + "_pressed" if kit_ready(face + "_pressed") else face, 14.0, Vector2(6, 5)))
	b.add_theme_stylebox_override("disabled", nine("btn_off", 14.0, Vector2(6, 4)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.55, 0.65))
	press_fx(b)

# the kit tile's button styles (Luna's panel_tile, tinted) and the tile's body
static func _kit_tile(b: Button, kt: StyleBoxTexture, col: Color) -> void:
	var pressed := nine("panel_tile", 22.0, Vector2(4, 4), Color.WHITE)
	b.add_theme_stylebox_override("normal", kt)
	b.add_theme_stylebox_override("hover", kt)
	b.add_theme_stylebox_override("pressed", pressed)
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
		s.border_color = Color(1, 1, 1, 0.08)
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
	if ResourceLoader.exists(p):
		return load(p)
	return load("res://icons/%s.png" % fallback) if fallback != "" and ResourceLoader.exists("res://icons/%s.png" % fallback) else null

# the six element badges by element id (Heroes.ELEMENTS keys = GearData.SETS keys)
const ELEMENT_ICON := {"ion": "el_energy", "scavenger": "el_electric", "frost": "el_ice", "void": "el_void", "nightmare": "el_dark", "solar": "el_fire"}
static func element_icon(el: String) -> Texture2D:
	return ic(ELEMENT_ICON.get(el, "el_any"))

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
	var l := label(text, 10, Color(0.05, 0.08, 0.14), HORIZONTAL_ALIGNMENT_CENTER)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	parent.add_child(b)

# ---- one look for every pop-up title and sub-tab row (consistency pass, 2026-11-10) ----
# A pop-up's title: Oxanium, white, centred, the same on every page (they were a mix of gold
# Inter capitals and gold Oxanium).
static func popup_title(text: String) -> Label:
	return title(text, 20, TEXT, HORIZONTAL_ALIGNMENT_CENTER)

# A row of SUB-TABS under a page's main tab strip: dark pills, the open one lighter. One style for
# the Workshop (Parts / Gear / Craft), the Shop sections and the Collection categories, so a
# second white strip never sits under the first. `dots` = red dots by index. tab_dots() works on it.
# The row is rebuilt on every pick, so the lit pill is drawn by the ROW and glides from the tab that was open
# to the new one (2026-12-02 motion pass); the open button itself is see-through.
# Only a row rebuilt for a PICK glides: a tap notes the tab it came from (and when), the next row of the same
# names within a moment takes it. A page built fresh (opened again later) starts still on its own tab.
static var _sub_from := {}   # key -> [from index, ticks msec of the tap]
static func sub_tabs(names: Array, selected: int, on_pick: Callable, dots: Array = []) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var map: Array = []
	var key := ",".join(names)
	var from_i: int = selected
	if _sub_from.has(key):
		var note: Array = _sub_from[key]
		_sub_from.erase(key)
		if Time.get_ticks_msec() - int(note[1]) < 600:
			from_i = clampi(int(note[0]), 0, maxi(names.size() - 1, 0))
	var lit := accented(pill(CARD_HI, 18, Vector2(8, 2)), SURF_NONE)
	var clear := pill(Color(0, 0, 0, 0), 18, Vector2(8, 2))
	var btns: Array = []
	for i in names.size():
		var b := TapButton.new()
		b.text = String(names[i])
		b.custom_minimum_size = Vector2(0, 36)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 13)
		var on: bool = i == selected
		var sb: StyleBox = clear if on else accented(pill(Color(CARD, 0.6), 18, Vector2(8, 2)), SURF_NONE)   # a pill with the card depth (rule 7)
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, TEXT if on else SOFT)
		var k: int = i
		b.pressed.connect(func():
			_sub_from[key] = [selected, Time.get_ticks_msec()]
			on_pick.call(k))
		press_fx(b)
		row.add_child(b)
		map.append(i)
		btns.append(b)
		b.resized.connect(row.queue_redraw)   # the lit pill is drawn from the buttons' rects: redraw once they are laid out (it sat small or missing on first build)
	row.set_meta("tab_map", map)
	row.set_meta("sub_tabs", true)   # (reveal_under looks for it)
	if selected >= 0 and selected < btns.size():
		row.set_meta("glide", 1.0 if (from_i == selected or Perf.lite()) else 0.0)
		row.draw.connect(func():
			var a: Control = btns[from_i] if from_i < btns.size() else btns[selected]
			var b2: Control = btns[selected]
			if b2.size.x <= 0.0:
				return
			var e: float = back_out(clampf(float(row.get_meta("glide", 1.0)), 0.0, 1.0))
			row.draw_style_box(lit, Rect2(a.position.lerp(b2.position, e), a.size.lerp(b2.size, e))))
		row.resized.connect(row.queue_redraw)
		if float(row.get_meta("glide")) < 1.0:
			row.ready.connect(func():
				row.create_tween().tween_method(func(v: float):
					row.set_meta("glide", v)
					row.queue_redraw(), 0.0, 1.0, T_MOVE + 0.06))
	tab_dots(row, dots)
	return row

# ---- scrolling that never sticks (Rudy, dev265: "it's hard to drag sometimes") ----
# A ScrollContainer only feels a finger-drag that reaches it. A card or a button in the list
# swallows the touch (mouse filter STOP), so a drag that starts on one does nothing. This watches
# a scroll list and sets everything inside it to PASS as it is built: taps still work (a Button
# drops its press when the list starts to move), drags scroll from anywhere.
# A control inside a Button keeps STOP, or its tap would press the Button under it as well.
static func smooth_scroll(sc: ScrollContainer) -> void:
	if sc == null or not is_instance_valid(sc) or not sc.is_inside_tree() or sc.has_meta("smooth"):
		return
	sc.set_meta("smooth", true)
	tap_fix(sc.get_tree())
	var fix := func(n: Node):
		if not is_instance_valid(sc) or not (n is Control) or n == sc or not sc.is_ancestor_of(n):
			return
		var c: Control = n
		if c.mouse_filter != Control.MOUSE_FILTER_STOP or c is ScrollContainer or c is ScrollBar or c is LineEdit or c is Slider:
			return
		var up := c.get_parent()
		while up != null and up != sc:
			if up is BaseButton and not (c is BaseButton):   # a button INSIDE a button (a card with its own FREE button) must pass the drag on too
				return
			up = up.get_parent()
		c.mouse_filter = Control.MOUSE_FILTER_PASS
	var tree := sc.get_tree()
	tree.node_added.connect(fix)
	sc.tree_exiting.connect(func():
		if tree.node_added.is_connected(fix):
			tree.node_added.disconnect(fix))
	var walk: Array = [sc]
	while not walk.is_empty():
		var n: Node = walk.pop_back()
		for ch in n.get_children():
			fix.call(ch)
			walk.append(ch)

# TAPS THAT NEED A SECOND TRY (Rudy 2026-11-26, on his phone: "on every page I have to click more than
# once to select something"). A finger never lands perfectly still: it slides a few pixels while it is
# down. A scrolling list took any such slide as the start of a scroll and cancelled the button under
# the finger (ScrollContainer.scroll_deadzone is 0 unless set). Every list now waits for TAP_SLOP pixels
# of travel before it scrolls, so a tap stays a tap. Hooked once on the tree: it reaches every list of
# every page from then on, however it is built. Called from UIKit.enter and smooth_scroll.
const TAP_SLOP := 14

static func tap_fix(tree: SceneTree) -> void:
	if tree == null or tree.root.has_meta("tap_fix"):
		return
	tree.root.set_meta("tap_fix", true)
	var fix := func(n: Node):
		if n is ScrollContainer:
			(n as ScrollContainer).scroll_deadzone = TAP_SLOP
			# ... and EVERY list scrolls from any spot (Rudy 2026-11-26: "the screen freezes while I am scrolling,
			# I have to lift my finger and put it down again"): a card or a row under the finger swallowed the drag
			# on every list that had not been given smooth_scroll by hand (the Campaign trail, lists on the Heroes
			# page, What is new). Deferred: the list must be in the tree first.
			if not n.has_meta("smooth"):
				UIKit.smooth_scroll.call_deferred(n)
	tree.node_added.connect(fix)
	var walk: Array = [tree.root]
	while not walk.is_empty():
		var n: Node = walk.pop_back()
		fix.call(n)
		for ch in n.get_children():
			walk.append(ch)

# ---- a reward that FLIES to your total (Rudy, dev265) ----
# `n` small pictures burst out of `from`, hang a beat and stream to `to` (both in `host`'s own
# coordinates), one after the other; on_land runs as the first one arrives (count the total up).
static func fly_reward(host: Control, icon: Texture2D, from: Vector2, to: Vector2, n: int = 8, on_land: Callable = Callable()) -> void:
	if host == null or icon == null or not host.is_inside_tree():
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
		var tw := tr.create_tween()
		tw.tween_property(tr, "position", out, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(tr, "scale", Vector2.ONE, 0.22)
		tw.tween_interval(0.08 + 0.045 * float(i))
		tw.tween_property(tr, "position", to - Vector2(11, 11), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(tr, "scale", Vector2(0.6, 0.6), 0.38)
		if i == 0:
			tw.tween_callback(func():
				Sfx.play("coin")
				if on_land.is_valid():
					on_land.call())
		elif i % 3 == 0:
			tw.tween_callback(func(): Sfx.play("coin", 1.0 + 0.04 * float(i)))
		tw.tween_callback(tr.queue_free)

# count a number label-maker up from `a` to `b` over `secs`: calls paint(value) each step.
# `host` = the label (or the box) that paint writes into: the count runs on a tween of host and dies with it. A
# page passed as host outlives a label it rebuilds, and every step then hits the freed label ("Lambda capture
# ... was freed" in the log, 2026-12-02 sweep).
static func count_up(host: Node, a: int, b: int, paint: Callable, secs: float = 0.6) -> void:
	if host == null or not host.is_inside_tree() or a == b:
		paint.call(b)
		return
	var tw := host.create_tween()
	tw.tween_method(func(v: float): paint.call(roundi(v)), float(a), float(b), secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): paint.call(b))

# ---- FLOW (2026-11-25): one way to change screens and one way to close a sheet ----
# Change to another screen through the Flow node (a veil closes, the screen swaps under it, the veil opens).
# GO TO ONE OF HOME'S TABS (Rudy 2026-12-02: after the Forge, Back left him on a Heroes page with no bottom bar):
# from a page inside Home the tab changes in place; from any other scene Home is opened on that tab.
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

# Close a sheet or pop-up the house way: its dim (the first child) fades, everything else sinks and fades,
# then it is freed. Safe to call twice.
static func close_sheet(layer: Node) -> void:
	if layer == null or not is_instance_valid(layer) or layer.is_queued_for_deletion() or layer.has_meta("closing"):
		return
	layer.set_meta("closing", true)
	still_inside(layer)
	if not layer.is_inside_tree() or DisplayServer.get_name() == "headless":
		layer.queue_free()
		return
	# a house sheet slides back down the way it came (from wherever a finger left it): sheet_drag.gd
	var sl: Control = layer.get_meta("slider") as Control if layer.has_meta("slider") else null
	var sp: Control = layer.get_meta("panel") as Control if layer.has_meta("panel") else null
	if sl != null and is_instance_valid(sl):
		SheetDrag.slide_out(layer as Control, sl, sp)
		return
	var tw := layer.create_tween().set_parallel(true)
	var i := 0
	for c in layer.get_children():
		if c is Control:
			var ctl: Control = c
			ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tw.tween_property(ctl, "modulate:a", 0.0, 0.16)
			if i > 0:
				tw.tween_property(ctl, "position:y", ctl.position.y + 46.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			i += 1   # (Controls only: a pop-up now starts with its screen copy, which is not the dim)
	tw.chain().tween_callback(layer.queue_free)

# A sheet on its way out: every control INSIDE it stops answering a finger at once (2026-12-02 sweep). Its buttons
# sit deep in the panel and stayed pressable while it slid out, so a quick second tap ran a purchase twice. The
# layer keeps its own filter (a full-screen layer still takes that tap) and the sheet's body still takes a tap on
# itself, so nothing behind a leaving sheet is pressed through it either.
static func still_inside(layer: Node) -> void:
	_deaf(layer)
	var p = layer.get_meta("panel") if layer.has_meta("panel") else null
	if is_instance_valid(p) and p is Control:
		(p as Control).mouse_filter = Control.MOUSE_FILTER_STOP

static func _deaf(n: Node) -> void:
	for c in n.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_deaf(c)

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

# the bare frame: dim + rising sheet + scrolling body + pinned foot. -> {layer, body, foot, close}
static func sheet_frame(host: Control, on_close: Callable = Callable(), accent: Color = SURF_NONE) -> Dictionary:
	var layer := Control.new()
	layer.name = "KitSheet"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 20
	host.add_child(layer)
	var closer := func():
		if on_close.is_valid() and is_instance_valid(layer) and not layer.has_meta("closing"):
			on_close.call()
		UIKit.close_sheet(layer)
	# a FRESH copy of the screen right before the dim (2026-12-02, Rudy on the phone: the blur behind a pop-up showed
	# Home, pixelated, while he was on the Base page): the dim's blur reads the screen copy, and without a copy of its
	# own it read whatever copy was made last, frames or pages ago
	var bbc := BackBufferCopy.new()
	bbc.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	layer.add_child(bbc)
	var dim := Button.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.01, 0.024, 0.055, 0.66)
	for st in ["normal", "hover", "pressed", "focus"]:
		dim.add_theme_stylebox_override(st, ds)
	dim.pressed.connect(closer)
	layer.add_child(dim)
	var slider := Control.new()   # the slider moves, so the sheet's own layout is never fought by the motion
	slider.set_anchors_preset(Control.PRESET_FULL_RECT)
	slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(slider)
	var panel := PanelContainer.new()
	var ss := box(CARD, Color(1, 1, 1, 0.07), SHEET_RADIUS)
	ss.corner_radius_bottom_left = 0
	ss.corner_radius_bottom_right = 0
	ss.shadow_color = Color(0, 0, 0, 0.5)
	ss.shadow_size = 22
	ss.content_margin_left = SHEET_PAD
	ss.content_margin_right = SHEET_PAD
	ss.content_margin_top = 8
	var gest := NavDock.gesture_inset(host.get_viewport()) if host.is_inside_tree() else 0.0   # (2026-12-02 audit: the pinned Close sat on the swipe-home strip)
	ss.content_margin_bottom = 22 + SheetDrag.LIP + gest   # (a lip below the screen: pulled up a little, no gap shows)
	panel.add_theme_stylebox_override("panel", ss)
	surface(dim, SURF_NONE, "dim")         # the page behind is pushed back, not blacked out (rule 7)
	surface(panel, accent, "sheet")        # the sheet is lit from its top edge, in the colour of what it holds
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_bottom = SheetDrag.LIP
	panel.set_meta("lip", true)
	slider.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	col.add_child(sheet_grip())   # the handle: "this slides" - and it does (drag it down: sheet_drag.gd)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	sc.add_child(body)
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
	smooth_scroll(sc)
	# a drawer (Rudy 2026-12-02): drag it down by its handle, its head or any still part to close it; its list
	# hands the drag over once it is scrolled to the top. Closing by drag runs `closer` (on_close once).
	layer.set_meta("slider", slider)
	layer.set_meta("panel", panel)
	var drag := SheetDrag.attach(layer, dim, slider, panel, sc, closer)
	if host.is_inside_tree() and DisplayServer.get_name() != "headless":
		drag.rise()   # rises from just below the screen edge, by its own height, ease-out 0.28 s; the dim fades in with it
	return {"layer": layer, "body": body, "foot": foot, "close": closer, "panel": panel, "drag": drag, "dim": dim}

# rows of a list arrive one after the other (a fade only, 30 ms apart: safe inside any container or
# scroller, where moving a row by hand can leave it out of place). Nothing runs once they are in.
static func fade_rows(box: Node, stagger: float = 0.03) -> void:
	if Perf.lite() or DisplayServer.get_name() == "headless":
		return
	var i := 0
	for c in box.get_children():
		if c is Control and c.visible:
			var ctl: Control = c
			ctl.modulate.a = 0.0
			ctl.create_tween().tween_property(ctl, "modulate:a", 1.0, 0.2).set_delay(0.06 + mini(i, 12) * stagger)
			i += 1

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
	bar.add_theme_stylebox_override("background", pill(Color(0.1, 0.153, 0.25), 4, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", pill(col, 4, Vector2.ZERO))
	v.add_child(bar)
	glide_bar(bar)   # it fills to its value as the sheet opens (2026-12-02 motion pass)
	if text != "":
		v.add_child(label(text, 12, SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	return v

# a list row in a sheet: picture, name, value at the right
static func sheet_row(icon: Texture2D, name: String, value: String = "", value_col: Color = TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pill(Color(0.075, 0.118, 0.2), 14, Vector2(12, 8)))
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
		if not Perf.lite() and DisplayServer.get_name() != "headless":   # the picture lands with a small bounce (once; nothing runs after it)
			holder.resized.connect(func(): tr.pivot_offset = holder.size * 0.5)
			tr.scale = Vector2(0.8, 0.8)
			tr.modulate.a = 0.0
			var tw := tr.create_tween().set_parallel(true)
			tw.tween_property(tr, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08)
			tw.tween_property(tr, "modulate:a", 1.0, 0.18).set_delay(0.08)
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
			var l := label(String(ln), 14, Color(0.82, 0.87, 0.95), HORIZONTAL_ALIGNMENT_CENTER)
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
			if not is_instance_valid(layer) or layer.has_meta("closing"):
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
static func confirm(host: Control, title_text: String, text: String, yes_text: String = "Yes", no_text: String = "Cancel", pic: Texture2D = null) -> bool:
	var answer := [false, false]   # [answered, yes]
	var o := {"title": title_text, "lines": [text] if text != "" else [], "close": "",
		"main": [yes_text, func(): answer[1] = true; answer[0] = true],
		"second": [no_text, func(): answer[0] = true],
		"on_close": func(): answer[0] = true}
	if pic != null:
		o["pic"] = pic
	sheet(host, o)
	while not answer[0] and is_instance_valid(host) and host.is_inside_tree():
		await host.get_tree().process_frame
	return answer[1]

# THE ONE TOAST: a dark pill with an optional picture, low on the screen; it rises in, waits, fades.
# A new toast sends the one before it away. col = the colour of the words (gold = something gained).
static func toast(host: Control, text: String, icon: Texture2D = null, col: Color = TEXT, secs: float = 1.7) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var old := host.get_node_or_null("KitToast")
	if old != null:
		old.name = "KitToastGone"
		old.queue_free()
	var wrap := CenterContainer.new()
	wrap.name = "KitToast"
	wrap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	wrap.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wrap.offset_bottom = -host.size.y * 0.2
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.z_index = 40
	var p := PanelContainer.new()
	var st := pill(Color(0.035, 0.06, 0.11, 0.96), 20, Vector2(18, 11))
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
	wrap.modulate.a = 0.0
	var tw := wrap.create_tween()
	tw.tween_property(wrap, "modulate:a", 1.0, 0.14)
	tw.parallel().tween_property(wrap, "offset_bottom", wrap.offset_bottom, 0.22).from(wrap.offset_bottom + 16.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(secs)
	tw.tween_property(wrap, "modulate:a", 0.0, 0.25)
	tw.tween_callback(wrap.queue_free)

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
const RED := Color(1.0, 0.5, 0.5)                 # "you cannot" (a price you cannot pay, a missing material)
const LOCKED_TINT := Color(0.32, 0.37, 0.48, 0.85)   # multiply a locked thing's picture by this: a dark shape, still readable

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
static func locked_chip(condition: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pill(Color(0.03, 0.05, 0.09, 0.85), 11, Vector2(9, 3)))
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
	p.add_child(title("NEW", 10, GOLD_INK))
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
	ctl.scale = Vector2(0.55, 0.55)
	ctl.modulate = Color(1, 1, 1, 0.0)
	var go := func():
		if not is_instance_valid(ctl):
			return
		ctl.pivot_offset = ctl.size * 0.5
		var tw := ctl.create_tween()
		tw.tween_interval(delay)
		tw.tween_property(ctl, "modulate", Color(1.6, 1.5, 1.1, 1.0), 0.18)
		tw.parallel().tween_property(ctl, "scale", Vector2(1.08, 1.08), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(ctl, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.parallel().tween_property(ctl, "modulate", Color.WHITE, 0.35)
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
		tr.modulate = Color(0.75, 0.82, 0.95, 0.9)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(tr)
	var nx := title("NEXT", 11, CYAN)
	nx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(nx)
	var l := label("%s  ·  %s" % [String(info.get("name", "")), String(info.get("when", ""))], 13, TEXT)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return p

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
static func breathe(ctl: Control, amount: float = 1.035) -> void:
	if Perf.lite() or ctl == null or not is_instance_valid(ctl) or ctl.has_meta("breathe") or DisplayServer.get_name() == "headless":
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
uniform vec4 accent : source_color = vec4(0.6, 0.78, 1.0, 0.0);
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
		vec3 light = mix(vec3(0.6, 0.78, 1.0), accent.rgb, accent.a);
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

const _SURF_DIM := "shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float px = 1.0;
void fragment() {
	float a = COLOR.a;
	// ten taps on a small disc (this renderer keeps no smaller copies of the screen to read a blur from)
	vec3 b = vec3(0.0);
	for (int i = 0; i < 10; i++) {
		float fi = float(i) + 0.5;
		float t = fi * 2.39996;
		b += texture(screen_tex, SCREEN_UV + vec2(cos(t), sin(t)) * sqrt(fi / 10.0) * 5.0 * px * SCREEN_PIXEL_SIZE).rgb;
	}
	b *= 0.1;
	b = mix(vec3(dot(b, vec3(0.3, 0.59, 0.11))), b, 0.8);
	vec2 v = SCREEN_UV - vec2(0.5, 0.36);
	float rim = clamp(dot(v, v) * 1.7, 0.0, 1.0);
	vec3 tint = mix(vec3(0.03, 0.062, 0.135), vec3(0.006, 0.014, 0.036), rim);
	COLOR = vec4(mix(b, tint, clamp(a * (0.9 + 0.22 * rim), 0.0, 1.0)), smoothstep(0.0, 0.25, a));
}"

const _SURF_DIM_LITE := "shader_type canvas_item;
void fragment() {
	vec2 v = SCREEN_UV - vec2(0.5, 0.36);
	float rim = clamp(dot(v, v) * 1.7, 0.0, 1.0);
	COLOR = vec4(mix(vec3(0.03, 0.062, 0.135), vec3(0.006, 0.014, 0.036), rim), clamp(COLOR.a * (0.9 + 0.22 * rim), 0.0, 1.0));
}"

const _SURF_DEEP := "shader_type canvas_item;
uniform vec4 accent : source_color = vec4(0.35, 0.55, 1.0, 0.0);
uniform vec2 at = vec2(0.5, 0.34);
uniform float drift = 0.0;
uniform float px = 1.0;
void fragment() {
	vec2 sz = 1.0 / max(fwidth(UV), vec2(0.000001)) / px;
	vec2 p = UV * sz;
	vec3 light = mix(vec3(0.35, 0.55, 1.0), accent.rgb, accent.a);
	vec3 c = mix(vec3(0.04, 0.072, 0.145), vec3(0.01, 0.018, 0.042), smoothstep(0.0, 1.0, UV.y));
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
		s.code = code
		_surf_shaders[code] = s
	return _surf_shaders[code]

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
			m.shader = _surf_shader(_SURF_DIM if DIM_BLUR and not lite and not OS.has_feature("mobile") else _SURF_DIM_LITE)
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
	n.material = surface_mat(kind, accent, at)
	if kind == "dim" and n is Control and (n.material as ShaderMaterial).shader == _surf_shader(_SURF_DIM):
		_copy_before.call_deferred(n)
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
	d.color = Color(0.01, 0.024, 0.055, strength)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	surface(d, SURF_NONE, "dim")
	return d

# the full-screen back of a reward or unlock moment, lit in `accent` at `at` (0..1 of the screen)
static func moment_bg(accent: Color = SURF_NONE, at: Vector2 = Vector2(0.5, 0.34), alpha: float = 0.96) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0.01, 0.02, 0.05, alpha)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface(d, accent, "moment", at)
	return d

# the body of a page that shows no wallpaper
static func page_bg(accent: Color = SURF_NONE, at: Vector2 = Vector2(0.5, 0.0)) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0.027, 0.047, 0.094)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface(d, accent, "page", at)
	return d

# the accent a flat box asks for: its tag, else its own coloured border
static func _surf_accent(f: StyleBoxFlat) -> Color:
	if f.has_meta("accent"):
		return f.get_meta("accent")
	var b := f.border_color
	if f.border_width_top > 0 and b.a >= 0.25 and b.s >= 0.25:
		return Color(b.r, b.g, b.b, clampf(b.a * 1.3, 0.45, 1.0))
	return SURF_NONE

# A BLURRED DIM GETS ITS OWN FRESH SCREEN COPY (2026-12-02): the blur reads the last copy of the screen, and
# without one just before it that copy could be frames or a whole page old (the phone showed Home behind a pop-up
# on the Base page, pixelated, then a frozen frame as it closed). A BackBufferCopy is put right before every node
# that wears the blurred dim, by hand or by the hook.
static func _copy_before(ctl: Control) -> void:
	if not is_instance_valid(ctl) or ctl.get_parent() == null or not ctl.is_inside_tree():
		return
	var par := ctl.get_parent()
	var at := ctl.get_index()
	if at > 0 and par.get_child(at - 1) is BackBufferCopy:
		return
	var bbc := BackBufferCopy.new()
	bbc.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	par.add_child(bbc)
	par.move_child(bbc, ctl.get_index())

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
		ctl.material = mat
		if mat.shader == _surf_shader(_SURF_DIM):
			_copy_before.call_deferred(ctl)
		ctl.set_meta("surf_auto", true)
	elif own:
		ctl.material = null
		ctl.remove_meta("surf_auto")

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
	grip.draw.connect(func(): grip.draw_style_box(pill(Color(1, 1, 1, 0.22), 2, Vector2.ZERO), Rect2(grip.size.x * 0.5 - 22.0, 3.0, 44.0, 5.0)))
	return grip
