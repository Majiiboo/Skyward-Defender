class_name UIStates
extends RefCounted
# THE SHARED KIT (SETTLED-2026-12-07.md, "Order" step 1: after the five page builders merged, BEFORE any new page work).
# One set of pieces the redesigned pages are built from: Heroes (gear.gd), the Weapon screen (gear.gd), Base (base_tab.gd,
# tab_kit.gd), Drone (drone_tab.gd), Forge (forge.gd); the Modes tiles and Patrol where cheap. REVIEW-kit.md has the
# before / after pictures. Seven parts:
#   1 THE STATE LANGUAGE  done / in use / next / locked / final form / SELECTED, the same on every track, tile and card,
#                         never by colour alone: done = a TICK, in use = an EQUIPPED MARK, next = "N to go", locked = a
#                         silhouette + ONE requirement line, selected = a lit frame + a lift (cool, never warm)
#   2 THE INFO CARD       name + one chip, level + bar with milestone ticks (LevelBar), up to three stat tiles, one
#                         "Next:" line, one gold action with its price showing have -> get
#   3 RAIL / SOCKET       one button look for every side rail, socket and small square icon button
#   4 GLASS               dark glass, ONE thin cyan edge; small gold corners ONLY on a page's main action; no glow on a
#                         secondary control (the interface is the supporting actor)
#   5 MOTION TIERS        idle (the star only, 3-6 s, low contrast, parks), interaction (under 0.25 s), achievement
#                         (1-2 s, skippable, real milestones only)
#   6 MEDALLIONS          UIKit.element_icon: Luna's round medallion icons/el_medal_<element>.png once it exists
#   7 CURRENCY TEST       a page's wallet shows its ONE spending currency (coins, crystals, Fuel, Star Dust, Marks, event
#                         tokens); materials (parts, shards, Look Shards) only where they are consumed

# =============================================================================================== 1 THE STATE LANGUAGE
enum {OPEN, DONE, IN_USE, NEXT, LOCKED, FINAL, SELECTED}
const SEL := UIKit.T_SELECT                  # SELECTED: selection blue (the thing you are viewing; tokens)
const USE := UIKit.T_GOLD                    # IN USE: warm (the thing that is equipped / on duty) = UIKit.GOLD
const FINAL_COL := UIKit.T_GOLD              # the final form: a gold frame
const LOCK_FILL := Color(UIKit.T_BG, 0.95)
const LOCK_EDGE := UIKit.T_BORDER
const OPEN_EDGE := UIKit.T_BORDER * 0.4 + UIKit.T_TEXT2 * 0.6   # an open node's edge: border lifted toward the secondary text
const INK := UIKit.T_BG                      # a tick on a filled node
const LIFT := 3.0                            # SELECTED lifts this far
const PULSE_S := 3.0                         # NEXT's outline: one slow cycle (the idle tier: 3-6 s, low contrast)
const PARKED := 0.8                          # NEXT's outline when nothing runs (Battery saver, a still screen)
const NAMES := ["open", "done", "in_use", "next", "locked", "final", "selected"]
enum {CIRCLE, HEX, DIAMOND}

# the old words some tracks keep in their data ("done", "live", "next", "locked") -> a state
static func of(word: String) -> int:
	match word:
		"done": return DONE
		"live", "in_use": return IN_USE
		"next": return NEXT
		"locked": return LOCKED
		"final": return FINAL
		"selected": return SELECTED
	return OPEN

# NEXT's pulse, 0..1, from a clock in seconds (the page's idle loop); PARKED when no loop runs
static func pulse(t: float) -> float:
	return 0.5 + 0.5 * sin(t * TAU / PULSE_S)

# "N to go": the progress text of the NEXT state (one wording everywhere)
static func to_go(n: int) -> String:
	return "%d to go" % maxi(n, 0)

static func _shape_pts(p: Vector2, r: float, shape: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	match shape:
		HEX:
			for k in 6:
				out.append(p + Vector2.RIGHT.rotated(PI / 6.0 + TAU * k / 6.0) * r)
		DIAMOND:
			out = PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)])
	return out

static func _fill(ci: CanvasItem, p: Vector2, r: float, shape: int, c: Color) -> void:
	if shape == CIRCLE:
		ci.draw_circle(p, r, c)
	else:
		ci.draw_colored_polygon(_shape_pts(p, r, shape), c)

static func _ring(ci: CanvasItem, p: Vector2, r: float, shape: int, c: Color, w: float) -> void:
	if shape == CIRCLE:
		ci.draw_arc(p, r, 0.0, TAU, maxi(16, int(r * 3.0)), c, w, true)
	else:
		var pts := _shape_pts(p, r, shape)
		pts.append(pts[0])
		ci.draw_polyline(pts, c, w, true)

static func _halo(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void:
	for i in 5:
		ci.draw_circle(p, r * (1.0 - i * 0.16), Color(c, c.a * (0.18 + 0.06 * i)))

# A NODE on any track (the weapon track, the level bar's milestone ticks, the drone's level track; next: the Research
# tree, the Ranks climb, the Campaign route): its state drawn ONE way, with its sign, so colour is never alone.
#   DONE    lit and filled + a tick
#   IN_USE  filled, a warm ring + the equipped mark (a gold disc with a tick)
#   NEXT    a pulsing outline (k = pulse(t), PARKED when still); the caller writes "N to go" under it
#   LOCKED  dark, its edge faint, a small padlock (the caller adds the one requirement line)
#   FINAL   the gold frame
#   OPEN    a faint outline (reachable, not yet)
# Small nodes (r < 7) keep the state by fill and ring alone: no room for a sign (their card says it in words).
static func node(ci: CanvasItem, p: Vector2, r: float, state: int, col: Color, shape: int = CIRCLE, k: float = PARKED) -> void:
	var small := r < 7.0
	match state:
		DONE:
			_halo(ci, p, r * (1.9 if small else 1.6), Color(col, 0.22 if small else 0.16))   # lit (a small tick glows too)
			_fill(ci, p, r, shape, Color(col, 1.0 if small else 0.85))
			if not small:
				tick(ci, p, r, INK)
		IN_USE:
			_halo(ci, p, r * 2.0, Color(col, 0.42))
			_fill(ci, p, r, shape, Color(col, 0.95))
			_ring(ci, p, r + 4.0, shape, Color(USE, 0.95), 2.0)
			if not small:
				tick(ci, p, r, INK)
				equip_mark(ci, p + Vector2(r * 0.8, r * 0.8), 6.0)
		NEXT:
			_halo(ci, p, r * ((1.8 + 0.5 * k) if small else (1.6 + 0.3 * k)), Color(col, (0.16 + 0.16 * k) if small else (0.1 + 0.1 * k)))
			_fill(ci, p, r, shape, UIKit.T_INSET if small else Color(col, 0.12 + 0.08 * k))
			_ring(ci, p, r + 1.5 * k, shape, Color(col, 0.55 + 0.45 * k), 1.6 if small else 2.0)
		LOCKED:
			_fill(ci, p, r, shape, LOCK_FILL)
			_ring(ci, p, r, shape, LOCK_EDGE, 1.0)
			if not small:
				lock(ci, p, 12.0 if r > 13.0 else 10.0, Color(1, 1, 1, 0.5))
		FINAL:
			_halo(ci, p, r * 1.9, Color(FINAL_COL, 0.3))
			_fill(ci, p, r, shape, UIKit.T_BG.lerp(FINAL_COL, 0.1))
			_ring(ci, p, r, shape, FINAL_COL, 2.5 if not small else 1.6)
		_:
			_fill(ci, p, r, shape, UIKit.T_INSET)
			_ring(ci, p, r, shape, OPEN_EDGE, 1.2)

# SELECTED on a track (the node you tapped): a cool ring round it (it never looks like IN USE's warm ring)
static func node_selected(ci: CanvasItem, p: Vector2, r: float, shape: int = CIRCLE) -> void:
	# a soft FILLED band of the selection light round the node first (row A8-1: a ring alone would make the border the
	# only sign; tokens review 8 Dec), drawn outside the node so its own state stays readable, then the lit rings
	_ring(ci, p, r + 5.0, shape, Color(SEL, 0.22), 8.0)
	_ring(ci, p, r + 6.0, shape, Color(SEL, 0.75), 1.6)
	_ring(ci, p, r + 9.0, shape, Color(SEL, 0.2), 2.0)

# the TICK (done)
static func tick(ci: CanvasItem, p: Vector2, r: float, col: Color = INK) -> void:
	var s := r * 0.5
	ci.draw_polyline(PackedVector2Array([p + Vector2(-s * 0.9, 0.0), p + Vector2(-s * 0.25, s * 0.65), p + Vector2(s, -s * 0.7)]), col, 2.4 if r > 12.0 else 2.0, true)

# THE EQUIPPED MARK (in use): a gold disc with a tick, with a little shadow so it sits on anything
static func equip_mark(ci: CanvasItem, c: Vector2, r: float = 9.0) -> void:
	ci.draw_circle(c + Vector2(0, 1), r + 1.0, Color(0, 0, 0, 0.45))
	ci.draw_circle(c, r, USE)
	ci.draw_arc(c, r, 0.0, TAU, 24, Color(1, 1, 1, 0.55), 1.0, true)
	ci.draw_polyline(PackedVector2Array([c + Vector2(-0.45, 0.02) * r, c + Vector2(-0.13, 0.33) * r, c + Vector2(0.47, -0.36) * r]), UIKit.GOLD_INK, 2.0 if r >= 8.0 else 1.6, true)

static var _lock_tex: Texture2D = null
# the padlock (Luna's ui_padlock, else a code one)
static func lock(ci: CanvasItem, c: Vector2, px: float, col: Color = Color(1, 1, 1, 0.7)) -> void:
	if _lock_tex == null and ResourceLoader.exists("res://icons/ui_padlock.png"):
		_lock_tex = load("res://icons/ui_padlock.png")
	if _lock_tex != null:
		ci.draw_texture_rect(_lock_tex, Rect2(c - Vector2(px, px) * 0.5, Vector2(px, px)), false, col)
		return
	ci.draw_arc(c + Vector2(0, -px * 0.18), px * 0.25, PI, TAU, 8, col, 1.4, true)
	ci.draw_rect(Rect2(c + Vector2(-px * 0.36, -px * 0.08), Vector2(px * 0.72, px * 0.5)), col)

# ---- the same states on a RECT (a face, a card, a socket)
# SELECTED: the soft shadow the lift leaves, the cool light round the frame, the lit frame itself. The caller has
# already moved `r` up by LIFT (a drawn tile) or lets frame_style() lift a stylebox (a container card).
static func draw_selected(ci: CanvasItem, r: Rect2, radius: float = 8.0) -> void:
	ci.draw_style_box(UIKit.pill(Color(0, 0, 0, 0.4), int(radius), Vector2.ZERO), Rect2(r.position + Vector2(3, LIFT + 3), r.size - Vector2(6, 2)))
	for i in 3:
		ci.draw_rect(r.grow(2.0 + i * 2.2), Color(SEL, 0.26 - i * 0.075), false, 2.2)

static func draw_selected_edge(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r.grow(1.0), SEL, false, 2.0)

# SELECTED on a drawn SHAPE (a chip socket): the selection light as a soft FILLED halo round the shape. Draw it BEFORE
# the shape, then the lit ring after: a ring alone would make the border the only sign (row A8-1).
static func draw_selected_halo(ci: CanvasItem, outline: PackedVector2Array, c: Vector2, grow: float = 1.2) -> void:
	if outline.size() < 3:
		return
	var out := PackedVector2Array()
	for p in outline:
		out.append(c + (p - c) * grow)
	ci.draw_colored_polygon(out, Color(SEL, 0.24))

# IN USE: filled warm round the frame (draw it UNDER the picture), then the equipped mark at a corner
static func draw_in_use(ci: CanvasItem, r: Rect2, radius: float = 7.0) -> void:
	ci.draw_style_box(UIKit.pill(Color(USE, 0.34), int(radius), Vector2.ZERO), r.grow(2.5))

static func draw_in_use_edge(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r.grow(1.0), Color(USE, 0.85), false, 1.5)

# FINAL FORM: the gold frame round a rect
static func draw_final(ci: CanvasItem, r: Rect2, radius: float = 12.0) -> void:
	var sb := UIKit.box(Color(0, 0, 0, 0), FINAL_COL, radius, 2)
	ci.draw_style_box(sb, r)

# a container card's stylebox in a state: SELECTED = the lit cool frame + a lift (a deeper shadow), IN USE = a warm fill
# and edge (the caller adds equip_badge), FINAL = the gold frame; anything else = the base glass in its own colour
static func frame_style(base: StyleBoxFlat, state: int) -> StyleBoxFlat:
	var sb := base.duplicate() as StyleBoxFlat
	match state:
		SELECTED:
			sb.border_color = Color(SEL, 0.95)
			sb.set_border_width_all(2)
			sb.bg_color = Color(sb.bg_color.lerp(UIKit.T_SEL_FILL, 0.7), maxf(sb.bg_color.a, 0.94))   # the SELECTED fill: never the border alone
			sb.shadow_color = Color(0, 0, 0, 0.45)
			sb.shadow_size = 10
			sb.shadow_offset = Vector2(0, LIFT + 2.0)
			sb.expand_margin_top = LIFT   # the lift: the lit card stands a little above its row
		IN_USE:
			sb.border_color = Color(USE, 0.8)
			sb.set_border_width_all(2)
			sb.bg_color = Color(sb.bg_color.lerp(Color(USE, 1.0), 0.08), sb.bg_color.a)
		FINAL:
			sb.border_color = FINAL_COL
			sb.set_border_width_all(2)
			sb.bg_color = Color(sb.bg_color.lerp(Color(FINAL_COL, 1.0), 0.1), sb.bg_color.a)
	return sb

# the equipped mark as a small Control in a card's corner (top right unless `at` says otherwise)
static func equip_badge(parent: Control, px: float = 20.0, bottom: bool = false) -> Control:
	var old := parent.get_node_or_null("EquipMark")
	if old != null:
		return old
	var c := Control.new()
	c.name = "EquipMark"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if bottom else Control.PRESET_TOP_RIGHT)
	c.offset_left = -px - 6.0
	c.offset_right = -6.0
	c.offset_top = (-px - 6.0) if bottom else 6.0
	c.offset_bottom = -6.0 if bottom else px + 6.0
	c.draw.connect(func(): equip_mark(c, c.size * 0.5, c.size.x * 0.45))
	parent.add_child(c)
	return c

# LOCKED never shows a bare padlock: a small padlock and ONE requirement line ("Stage 25", "Hangar on your base")
static func lock_line(req: String, size_px: int = 11, col: Color = UIKit.SOFT) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "LockLine"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lk := Control.new()
	lk.custom_minimum_size = Vector2(size_px + 1, size_px + 1)
	lk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lk.draw.connect(func(): lock(lk, lk.size * 0.5, lk.size.x, Color(col, 0.95)))
	h.add_child(lk)
	var l := UIKit.label(req, size_px, col, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(l)
	return h

# =============================================================================================== 2 THE INFO CARD
const GOOD := UIKit.T_UPGRADE   # gains (tokens: upgrade green)
const CARD_R := 22.0
const TILE_H := 60.0
const TILE_H_SHORT := 52.0
const NEXT_PX := 14

# the card: the house glass, its one thin edge in `edge` (cyan; a hero's rarity colour on the Hero card)
static func card(edge: Color = UIKit.CYAN) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "InfoCard"
	p.add_theme_stylebox_override("panel", glass(CARD_R, edge))
	return p

# "Lv.N", the level bar with its milestone ticks, the cap; o: every (a tick every N levels) or marks (the milestone
# levels), col (the fill), from (the bar glides up from there), px (the Lv size), tick_col
static func level_row(lv: int, cap: int, o: Dictionary = {}) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "LevelRow"
	row.add_theme_constant_override("separation", int(o.get("sep", 10)))
	var ll := UIKit.title("Lv.%d" % lv, int(o.get("px", 20)), UIKit.TEXT)
	ll.name = "Lv"
	row.add_child(ll)
	var bar := LevelBar.new()
	bar.name = "LevelBar"
	bar.custom_minimum_size = Vector2(0, float(o.get("h", 22.0)))
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.cap = maxi(cap, 1)
	bar.lv = lv
	bar.every = int(o.get("every", 0))
	bar.marks = Array(o.get("marks", []))
	bar.col = o.get("col", UIKit.CYAN)
	bar.thick = float(o.get("thick", 8.0))
	row.add_child(bar)
	bar.glide(float(o.get("from", lv)), float(mini(lv, maxi(cap, 1))))
	# (the right number is where the bar ends: never below the level; an old save can hold a level over its cap)
	row.add_child(UIKit.title(str(maxi(cap, lv)), maxi(int(o.get("px", 20)) - 6, 12), UIKit.SOFT))
	return row

# one STAT TILE: its picture and big number, the word under it; meta "val" = the number's Label (a level-up counts it
# up). A Button so a tap can open the Stats sheet; `tap` empty = it still answers a press, nothing opens.
static func stat_tile(icon: Texture2D, value: String, word: String, h: float = TILE_H) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		var sb := UIKit.box(Color(UIKit.CARD_HI, 0.72), UIKit.T_BORDER, 14, 1)
		UIKit.flat(sb)
		b.draw_style_box(sb, Rect2(Vector2.ZERO, b.size))
		b.draw_line(Vector2(12, 1.0), Vector2(b.size.x - 12, 1.0), Color(1, 1, 1, 0.1), 1.0, true))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := UIKit.iconed(icon, value, 20, UIKit.TEXT, 22.0)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var val: Label = top.get_child(top.get_child_count() - 1)
	val.add_theme_font_override("font", UIKit.title_font())
	val.add_theme_font_size_override("font_size", 20 if h >= TILE_H else 18)
	v.add_child(top)
	if word != "":
		v.add_child(UIKit.label(word, 10, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	for c in v.get_children() + top.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	b.set_meta("val", val)
	UIKit.press_fx(b)
	return b

# a row of up to three tiles: [[icon, value, word], ...]
static func tile_row(specs: Array, h: float = TILE_H) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Tiles"
	row.add_theme_constant_override("separation", 8)
	for i in mini(specs.size(), 3):
		var s: Array = specs[i]
		row.add_child(stat_tile(s[0], String(s[1]), String(s[2]) if s.size() > 2 else "", h))
	return row

# the ONE "Next:" line
static func next_line(text: String, col: Color = GOOD, px: int = NEXT_PX) -> Label:
	var l := UIKit.label(text, px, col, HORIZONTAL_ALIGNMENT_CENTER)
	l.name = "NextLine"
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l

# HAVE -> GET (the grammar addendum: every upgrade shows its value before spending): a small line on the gold action,
# e.g. "ATK +132% → +138%". Put in the button under its word and price; the button keeps its height.
const ACTION_H := 56
const ACTION_PX := 20
const GETS_INK := UIKit.GOLD_INK   # (tokens: the dark text on gold, full strength for contrast)
static func action_gets(b: Button, have: String, gets: String) -> Label:
	var l := b.get_node_or_null("Gets") as Label
	var txt := ("%s  →  %s" % [have, gets]) if have != "" else gets
	if l == null:
		l = UIKit.label(txt, 11, GETS_INK, HORIZONTAL_ALIGNMENT_CENTER)
		l.name = "Gets"
		l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = -18.0
		l.offset_bottom = -4.0
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		var lw: WeakRef = weakref(l)
		b.draw.connect(func():   # a dark (off) gold button: the line pales like its other ink
			var gl := lw.get_ref() as Label
			if gl != null and bool(gl.get_meta("pale", false)) != b.disabled:
				gl.set_meta("pale", b.disabled)
				gl.add_theme_color_override("font_color", UIKit.SOFT if b.disabled else GETS_INK))
	l.text = txt
	l.visible = gets != ""
	# the word and the price ride up a little while the line shows under them
	for c in b.get_children():
		if c is BoxContainer and c.name == "LevelCost":
			(c as Control).offset_bottom = -12.0 if l.visible else 0.0
	return l

# =============================================================================================== 3 RAIL / SOCKET
const RAIL_SQ := 40.0
const RAIL_R := 12
# the rail square (and every socket and small square icon button): dark glass, a faint edge, a lit top edge, a small
# drop shadow (depth, not glow)
static func rail_style(radius: int = RAIL_R) -> StyleBoxFlat:
	var sb := UIKit.box(Color(UIKit.T_PANEL, 0.94), UIKit.T_BORDER, radius, 1)
	UIKit.flat(sb)
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	return sb

static func draw_rail(ci: CanvasItem, r: Rect2, radius: int = RAIL_R) -> void:
	ci.draw_style_box(rail_style(radius), r)
	ci.draw_line(Vector2(r.position.x + 9.0, r.position.y + 1.5), Vector2(r.end.x - 9.0, r.position.y + 1.5), Color(1, 1, 1, 0.16), 1.0, true)

# a round rail button (the Looks hanger)
static func draw_rail_round(ci: CanvasItem, c: Vector2, r: float) -> void:
	ci.draw_circle(c + Vector2(0, 2), r + 1.0, Color(0, 0, 0, 0.25))
	ci.draw_circle(c, r, Color(UIKit.T_PANEL, 0.94))
	ci.draw_arc(c, r, 0.0, TAU, 40, UIKit.T_BORDER, 1.0, true)
	ci.draw_arc(c, r - 1.0, PI * 1.2, PI * 1.8, 12, Color(1, 1, 1, 0.16), 1.0, true)

# the rail's name under its square
static func draw_rail_label(ci: CanvasItem, font: Font, y: float, w: float, text: String) -> void:
	ci.draw_string(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, w, 10, UIKit.SOFT)

# a Button wearing the rail look (a text button stays a text button: Preview, Mastery, the swap and i squares)
static func rail_skin(b: Button, radius: int = RAIL_R) -> void:
	var sb := rail_style(radius)
	var pr := sb.duplicate() as StyleBoxFlat
	pr.bg_color = Color(UIKit.T_RAISED, 0.96)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

# a small square icon button (a picture or one letter), 44 px for a finger, in the rail look
static func icon_button(tex: Texture2D, letter: String, nm: String, px: float = 44.0) -> Button:
	var bt := TapButton.new()   # (8 Dec, REVIEW-fuelcap.md / Home V4: the house touch area, 50 x 50 to the finger, for every caller)
	bt.name = nm
	bt.tooltip_text = nm
	bt.focus_mode = Control.FOCUS_NONE
	bt.custom_minimum_size = Vector2(px, px)
	bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rail_skin(bt, 14)
	for st in ["normal", "hover", "pressed", "disabled"]:
		(bt.get_theme_stylebox(st) as StyleBoxFlat).set_content_margin_all(0)
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.set_anchors_preset(Control.PRESET_CENTER)
		tr.offset_left = -11.0
		tr.offset_right = 11.0
		tr.offset_top = -11.0
		tr.offset_bottom = 11.0
		bt.add_child(tr)
	else:
		bt.text = letter
		bt.add_theme_font_override("font", UIKit.title_font())
		bt.add_theme_font_size_override("font_size", 18)
		bt.add_theme_color_override("font_color", UIKit.TEXT)
	UIKit.press_fx(bt)
	return bt

# a SOCKET card (the drone's three sockets, a pick card): the glass in the part's colour, SELECTED = the cool lit frame
static func socket_style(col: Color, state: int = OPEN) -> StyleBoxFlat:
	var sb := glass(18, Color(col, 0.0))
	sb.set_content_margin_all(0)
	sb.border_color = UIKit.T_BORDER
	return frame_style(sb, state) if state != OPEN else sb

# =============================================================================================== 4 GLASS
const EDGE := UIKit.T_BORDER   # ONE thin edge: the structural border (tokens; the hot cyan edge retired)
const GLASS_BG := Color(UIKit.T_PANEL, 0.93)
# dark glass with ONE thin edge (cyan unless `edge` says otherwise: a hero's rarity on his card), a soft shadow under it;
# no glow, no sheen (the interface is the supporting actor: the colour belongs to the heroes, weapons, planets, buildings)
static func glass(radius: float = 18.0, edge: Color = EDGE) -> StyleBoxFlat:
	var sb := UIKit.box(GLASS_BG, edge if edge.a > 0.0 else EDGE, radius, 1)
	if edge.a == 0.0:
		sb.border_color = UIKit.T_BORDER
	sb.shadow_color = Color(0, 0, 0, 0.28)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.set_meta("surf", true)   # a card: the house card recipe (UIKit.surface_hook) gives it its quiet depth (rule 7)
	return sb

# a panel in the glass
static func glass_panel(radius: float = 18.0, edge: Color = EDGE) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", glass(radius, edge))
	return p

# SMALL GOLD CORNER ACCENTS: only on a page's ONE main action (LEVEL UP, UPGRADE, CRAFT)
const CORNER_L := 9.0
const CORNER_R := 16.0   # the gold button's own corner radius (UIKit.gold_button)
static func gold_corners(b: Control) -> void:
	if b.get_node_or_null("GoldCorners") != null:
		return
	var c := Control.new()
	c.name = "GoldCorners"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(func():
		var p := b as Button
		if p != null and p.disabled:
			return   # a dark (off) main action loses its accents with its gold
		var s := c.size
		var g := Color(UIKit.T_GOLD.lerp(UIKit.T_TEXT, 0.45), 0.95)   # (tokens: gold lifted toward the primary text)
		var o := 3.0
		# (fresh review, 11 Dec) the accents FOLLOW THE BUTTON'S ROUNDED CORNERS: square brackets 3 px in stood outside the
		# 16 px rounding, over the dark behind the button, and read at phone size as torn or folded corner tabs. Each is
		# now the corner's own curve, just inside the gold edge.
		var r := minf(CORNER_R, minf(s.x, s.y) * 0.5)
		for corner in [[Vector2(r, r), PI], [Vector2(s.x - r, r), PI * 1.5], [Vector2(s.x - r, s.y - r), 0.0], [Vector2(r, s.y - r), PI * 0.5]]:
			c.draw_arc(corner[0] as Vector2, r - o, float(corner[1]) + 0.12, float(corner[1]) + PI * 0.5 - 0.12, 10, g, 2.0, true))
	b.add_child(c)
	if b is BaseButton:
		(b as BaseButton).draw.connect(c.queue_redraw)

# =============================================================================================== 5 MOTION TIERS
# IDLE: the star only (the hero, the weapon, the drone, the deck, the forge): a slow 3-6 s cycle, low contrast. It runs
# while the screen is in use, parks a few seconds after the last touch, never off screen, never in Battery saver or
# under "Remove animations" (Motion.ambient). Buttons, cards and rails are still until touched.
const IDLE_MIN_S := 3.0
const IDLE_MAX_S := 6.0
const IDLE_MAX_RUN := 8.0
# INTERACTION: quick feedback, under 0.25 s
const TAP_S := 0.25
# ACHIEVEMENT: 1-2 s, skippable, only for real milestones (a level-up burst is achievement-lite and stays short)
const ACHIEVE_MIN_S := 1.0
const ACHIEVE_MAX_S := 2.0

static func idle(node: Node, run: Callable, park: Callable = Callable(), max_secs: float = IDLE_MAX_RUN) -> void:
	var mo := UIKit.mo()
	if mo != null:
		mo.ambient(node, run, park, max_secs)

# a slow idle wave, 0..1, at a cycle inside the idle tier
static func idle_wave(t: float, cycle: float = 4.0) -> float:
	return 0.5 + 0.5 * sin(t * TAU / clampf(cycle, IDLE_MIN_S, IDLE_MAX_S))

# true while idle motion may run at all (false in Battery saver and under "Remove animations")
static func idle_allowed() -> bool:
	var mo := UIKit.mo()
	return mo != null and mo.ambient_allowed()

# INTERACTION: the one tile / number that changed answers: a quick swell that settles and a moment brighter (the house
# POP spring, about 0.25 s; nothing under Battery saver)
static func tap(ctl: Control, amount: float = 1.06) -> void:
	UIKit.pulse(ctl, amount)

# ACHIEVEMENT: the house moment (moment.gd: a tap anywhere skips it, GOT IT closes it), for real milestones only
static func achievement(host: Control, o: Dictionary) -> Control:
	return Moment.show(host, o)

# =============================================================================================== 7 THE CURRENCY TEST
# the currencies (quoted as a price AND shown in a wallet); everything else is a material, shown only where consumed
const CURRENCIES := ["coins", "crystals", "fuel", "star_dust", "marks", "event_tokens"]
static func is_currency(kind: String) -> bool:
	return CURRENCIES.has(kind)

# THE LEVEL BAR WITH MILESTONE TICKS (the info card, part 2): the bar to the cap, a diamond at every `every` levels or
# at each level in `marks`; passed = DONE, the next = NEXT (its outline pulses: an idle-tier loop that parks), later =
# OPEN, in the state language. The fill glides on a VALUE spring (Motion.drive). The Hero card, the Base card and the
# Drone strip use it.
class LevelBar extends Control:
	var lv := 1
	var cap := 10
	var every := 5
	var marks: Array = []
	var col := UIKit.CYAN
	var tick_col := UIKit.GOLD
	var thick := 8.0
	var shown := 0.0
	var t := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		UIStates.idle(self, _tick, _rest)
	func _tick(dt: float) -> void:
		t += dt
		queue_redraw()
	func _rest() -> void:
		t = 0.0
		queue_redraw()
	func glide(from: float, to: float) -> void:
		shown = to
		if DisplayServer.get_name() == "headless" or absf(to - from) < 0.01:
			queue_redraw()
			return
		shown = from
		var go := func() -> void:
			UIKit.mo().drive(self, &"fill", from, to, UIKit.MotionT.VALUE, func(x: float) -> void:
				shown = x
				queue_redraw())
		if is_inside_tree():
			go.call()
		else:
			tree_entered.connect(go, CONNECT_ONE_SHOT)
	func ticks() -> Array:
		if not marks.is_empty():
			return marks
		var out: Array = []
		if every <= 0:
			return out
		var m := every
		while m <= cap:
			out.append(m)
			m += every
		return out
	func _draw() -> void:
		var h := thick
		var y := size.y * 0.5
		var r := Rect2(0, y - h * 0.5, size.x, h)
		draw_style_box(UIKit.pill(UIKit.T_TRACK, int(h * 0.5), Vector2.ZERO), r)
		var fw: float = clampf(shown / float(maxi(cap, 1)), 0.0, 1.0) * size.x
		if fw > 1.0:
			draw_style_box(UIKit.pill(col, int(h * 0.5), Vector2.ZERO), Rect2(r.position, Vector2(maxf(fw, h), h)))
			if h >= 7.0:
				draw_line(Vector2(r.position.x + 4.0, y - 2.0), Vector2(r.position.x + maxf(fw, h) - 4.0, y - 2.0), Color(1, 1, 1, 0.28), 1.0, true)
		var tk := ticks()
		var nxt := -1
		for m in tk:
			if int(m) > lv:
				nxt = int(m)
				break
		var k: float = UIStates.pulse(t) if t > 0.0 else UIStates.PARKED
		for m in tk:
			var x: float = clampf(float(m) / float(maxi(cap, 1)) * size.x, 6.0, size.x - 6.0)
			var st := UIStates.DONE if int(m) <= lv else (UIStates.NEXT if int(m) == nxt else UIStates.OPEN)
			var dsz := 5.5 if int(m) == nxt else 4.5
			if st == UIStates.OPEN:   # a later milestone: faint, its colour on the edge
				draw_colored_polygon(UIStates._shape_pts(Vector2(x, y), dsz, UIStates.DIAMOND), UIKit.T_INSET)
				UIStates._ring(self, Vector2(x, y), dsz, UIStates.DIAMOND, Color(tick_col, 0.4), 1.2)
			else:
				UIStates.node(self, Vector2(x, y), dsz, st, tick_col, UIStates.DIAMOND, k)
