class_name ResearchBadge
extends Control
# THE LAB'S STATE ON ITS BUTTONS (2026-11-30, Rudy: "the lab was hidden somewhere"). Two ways in show what
# the lab is doing without opening it:
#   ResearchBadge.attach(btn)        the round Home button: a ring round it fills while a project runs
#                                    (gold and whole when it is done) and a small tag at its foot says
#                                    LAB, the time left, or DONE.
#   ResearchBadge.tile(on_press)     Heroes > Base: a wide tile with the lab picture in the same ring, its
#                                    name, one line of state and a red dot when there is something to do.
# It looks at the save once every REFRESH_S seconds and redraws only when something changed.

const REFRESH_S := 10.0

var round_btn := true
var idle_col: Color = UIKit.SOFT   # the tag's colour while it only says LAB (Home sets the primary text: its word has no plaque there, H4)
var _share := 0.0
var _mode := ""            # "" (nothing shown yet) | "free" | "run" | "done"
var _tag: Label = null
var _tag_box: PanelContainer = null
var _line: Label = null    # the tile's state line
var _pic_at := Rect2()     # the tile: where the picture sits (the ring goes round it)

static func attach(btn: Control) -> ResearchBadge:
	var b := ResearchBadge.new()
	b.name = "LabBadge"
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(b)
	b._tag_box = PanelContainer.new()
	b._tag_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b._tag_box.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.T_PANEL, 0.96), UIKit.T_BORDER, 7, 1))
	b._tag_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	b._tag_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	b._tag_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b._tag_box.offset_bottom = 5.0
	b._tag = UIKit.title("LAB", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	var sb: StyleBoxFlat = b._tag_box.get_theme_stylebox("panel")
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	b._tag_box.add_child(b._tag)
	b.add_child(b._tag_box)
	b._watch()
	return b

static func tile(on_press: Callable) -> Button:
	var t := Button.new()
	t.name = "LabTile"
	t.custom_minimum_size = Vector2(0, 68)
	var nb := UIKit.box(Color(UIKit.CARD, 0.9), Color(UIKit.CYAN, 0.18), 22, 1)
	for st in ["normal", "hover", "disabled"]:
		t.add_theme_stylebox_override(st, nb)
	t.add_theme_stylebox_override("pressed", UIKit.box(UIKit.CARD_HI, Color(UIKit.CYAN, 0.18), 22, 1))
	t.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	t.pressed.connect(on_press)
	UIKit.press_fx(t)
	var b := ResearchBadge.new()
	b.name = "LabBadge"
	b.round_btn = false
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b._pic_at = Rect2(14, 10, 48, 48)
	t.add_child(b)
	var pic := TextureRect.new()
	pic.texture = Research.lab_pic()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.position = b._pic_at.position + Vector2(9, 9)
	pic.size = b._pic_at.size - Vector2(18, 18)
	b.add_child(pic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 76.0
	v.offset_right = -40.0
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	v.add_child(UIKit.title("Research Lab", 15, UIKit.TEXT))
	b._line = UIKit.label("", 12, UIKit.SOFT)
	v.add_child(b._line)
	b.add_child(v)
	var chev := UIKit.title("›", 20, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	chev.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	chev.offset_left = -34.0
	chev.offset_right = -12.0
	chev.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chev.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(chev)
	b._watch()
	return t

func _watch() -> void:
	var tm := Timer.new()
	tm.wait_time = REFRESH_S
	tm.autostart = true
	tm.timeout.connect(_on_timer)
	add_child(tm)
	refresh()

# THE 10-SECOND LOOK (overnight review 2026-12-05): as hub.gd's power tick, never in the middle of a motion (a disk
# read and parse there is a missed frame on the phone; the next tick catches up), and the save is read again only
# when somebody wrote it (SaveIO's count of writes and the file's time and size); the clock still moves the ring.
var _save := {}
var _sig := ""
var _free_line := ""
var _wants := false

func _on_timer() -> void:
	if UIKit.mo() != null and UIKit.mo().count() > 0:
		return
	refresh(false)

# read the save and show what the lab is doing (also call it when the page knows the save changed: force)
func refresh(force: bool = true) -> void:
	var sig := "%d %s" % [SaveIO.writes, SaveIO._stat()]
	var fresh := force or _save.is_empty() or sig != _sig
	if fresh:
		_save = Progress.read()
		_sig = sig
	var s := _save
	var r := Research.read(s)
	var left := Research.left_s(r)
	var mode := "free" if left < 0 else ("done" if left == 0 else "run")
	var share := Research.share(r)
	var changed: bool = mode != _mode or absf(share - _share) > 0.004
	var again: bool = fresh or mode != _mode   # (the tree walk of can_start_any only when the save or the state moved)
	_mode = mode
	_share = share
	if _tag != null:
		_tag.text = "LAB" if left < 0 else ("READY" if left == 0 else Research.time_text(left))
		_tag.add_theme_color_override("font_color", UIKit.GOLD if left == 0 else (UIKit.CYAN if left > 0 else idle_col))
	if _line != null:
		if again:
			_wants = Research.wants(s)
			_free_line = "The bench is free" if _wants and left < 0 else "Slow, lasting upgrades"
		if left < 0:
			_line.text = _free_line
			_line.add_theme_color_override("font_color", UIKit.SOFT)
		elif left == 0:
			_line.text = "%s is ready: collect it" % Research.run_name(r)
			_line.add_theme_color_override("font_color", UIKit.GOLD)
		else:
			_line.text = "%s  ·  %s left" % [Research.run_name(r), Research.time_text(left)]
			_line.add_theme_color_override("font_color", UIKit.CYAN)
		UIKit.dot(get_parent(), _wants)
	if changed:
		queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	var rad := minf(size.x, size.y) * 0.5 - 1.5
	var w := 3.0
	if not round_btn:
		c = _pic_at.get_center()
		rad = _pic_at.size.x * 0.5
		draw_arc(c, rad, 0.0, TAU, 40, Color(1, 1, 1, 0.09), w, true)
	if _mode == "done":
		draw_arc(c, rad, 0.0, TAU, 48, UIKit.GOLD, w, true)
	elif _mode == "run":
		if round_btn:
			draw_arc(c, rad, 0.0, TAU, 48, Color(1, 1, 1, 0.1), w, true)
		draw_arc(c, rad, -PI * 0.5, -PI * 0.5 + TAU * maxf(_share, 0.02), 40, UIKit.CYAN, w, true)
