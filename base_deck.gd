class_name BaseDeck
extends Control
# The base as it stands in the fight (Luna's core and four pods, drawn by Backdrop.draw_core_base),
# the one big thing on the Base tab's Loadout: tap a pod to pick it. Under every pod its level (or a
# padlock and the stage that opens it); a whole base theme (Base.THEMES) colours the core and the pod rims; pod 1 is joined to
# the core by a row of gold beads, because the building there shapes the Core Pulse (Base.PULSE).
# No words on it but the levels (2026-11-30: themes and the pulse are pictures, not sentences).
# It moves only while it is on screen, and not at all under battery saver.

signal pod_tapped(i: int)

const H := 196.0
const BASE_Y := 138.0

var pods: Array = []        # as Backdrop.draw_core_base wants them
var theme_tint := Color(0, 0, 0, 0)   # the colour of a theme fielded whole (alpha 0 = none)
var sel := 0                # the slot picked
var locked: Array = []      # per slot: "" or the words under a closed pod ("Stage 10")
var pulse := ""             # "" = no mark; "on" = slot 1 shapes the pulse; "off" = the pulse is not open yet
var _t := 0.0
var _lock_tex: Texture2D

func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_lock_tex = UIKit.ic("ui_padlock")   # loaded now: a picture first loaded inside a draw shows white

func _ready() -> void:
	set_process(not Perf.lite())

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		set_process(is_visible_in_tree() and not Perf.lite())

# new pod data from the page (the deck itself is kept, so its motion never restarts)
func show_pods(p: Array, theme_col: Color, lock_words: Array, picked: int, pulse_mark: String) -> void:
	pods = p
	theme_tint = theme_col
	locked = lock_words
	sel = picked
	pulse = pulse_mark
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	for pd in pods:   # a pod that just got a building or a level flashes once and settles (the page sets "flash")
		if float(pd.get("flash", 0.0)) > 0.0:
			pd["flash"] = maxf(0.0, float(pd.flash) - delta * 2.4)
	queue_redraw()

func _pod(i: int) -> Vector2:
	return Backdrop.pod_pos(i, size.x, BASE_Y)

# where pod i is on the screen (a building flies there when it is placed)
func pod_screen(i: int) -> Vector2:
	return get_global_rect().position + _pod(i)

# a pod is TAPPED: picked on the lift, where it was pressed (2026-12-04: on the press, a swipe that started on the
# base picked a pod, and a second one opened the picker over the page, so the swipe went nowhere). A drag the
# pager or a list takes sends this control a lift far away (Gesture.cancel_press): no tap.
var _press_pod := -1
var _press_at := Vector2.ZERO

func _pod_at(p: Vector2) -> int:
	var k := size.x / 480.0
	for i in pods.size():
		if p.distance_to(_pod(i)) < maxf(40.0 * k, 30.0):
			return i
	return -1

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if mb.pressed:
			_press_pod = _pod_at(mb.position)
			_press_at = mb.position
			if _press_pod >= 0:
				accept_event()
			return
		var i := _press_pod
		_press_pod = -1
		if i >= 0 and mb.position.distance_to(_press_at) < Gesture.SLOP * 2.0 and _pod_at(mb.position) == i:
			pod_tapped.emit(i)
			accept_event()

func _draw() -> void:
	var k := size.x / 480.0
	var font := UIKit.title_font()
	var eye := Backdrop.core_eye(size.x, BASE_Y)
	# slot 1's conduit to the core: a row of gold beads running pod -> core, behind everything
	if pulse != "" and pods.size() > 0:
		var a := _pod(0)
		var col := UIKit.GOLD if pulse == "on" else UIKit.SOFT
		var bow := (a + eye) * 0.5 + Vector2(0, 26.0 * k)
		for j in 9:
			var u := fposmod(j / 9.0 + (_t * 0.25 if pulse == "on" else 0.0), 1.0)
			var p := a.lerp(bow, u).lerp(bow.lerp(eye, u), u)
			draw_circle(p, 2.0 * k, Color(col, 0.25 + 0.55 * sin(u * PI)))
	Backdrop.draw_core_base(self, size.x, BASE_Y, size.y, _t, pods, 1.0, theme_tint)
	for i in pods.size():
		var p := _pod(i)
		var pd: Dictionary = pods[i]
		var open: bool = bool(pd.get("open", false))
		if i == sel:   # the slot picked: a thin white ring that breathes
			draw_arc(p, (39.0 + 1.5 * sin(_t * 3.0)) * k, 0.0, TAU, 48, Color(1, 1, 1, 0.9), 1.5, true)
		# its number, on a small dark disc at the top left of the pod
		var n := p + Vector2(-27.0, -27.0) * k
		draw_circle(n, 9.0, Color(0.04, 0.07, 0.13, 0.95))
		draw_arc(n, 9.0, 0.0, TAU, 20, Color(Color(pd.get("col", UIKit.CYAN)), 0.9) if open else UIKit.SOFT, 1.0, true)
		draw_string(font, n + Vector2(-9.0, 4.0), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 18.0, 11, UIKit.TEXT)
		# under the pod: its level on a small dark pill, or a padlock and the stage that opens it
		# (the two inner pods stand against the dome: theirs sits above them)
		var inner: bool = i == 1 or i == 2
		var under := p + (Vector2(0.0, -40.0 * k - 20.0) if inner else Vector2(0.0, 40.0 * k + 3.0))
		var words: String = String(locked[i]) if i < locked.size() else ""
		if words != "":
			var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 16.0
			draw_style_box(UIKit.pill(Color(0.03, 0.05, 0.09, 0.85), 8, Vector2.ZERO), Rect2(under + Vector2(-w * 0.5 - 4.0, 0.0), Vector2(w + 8.0, 17.0)))
			if _lock_tex != null:
				draw_texture_rect(_lock_tex, Rect2(under + Vector2(-w * 0.5, 2.5), Vector2(12.0, 12.0)), false, Color(UIKit.SOFT, 0.95))
			draw_string(font, under + Vector2(-w * 0.5 + 15.0, 13.0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UIKit.SOFT)
		elif open and int(pd.get("level", 0)) > 0:
			var lv_txt := "Lv.%d" % int(pd.level)
			var gold: bool = bool(pd.get("evo", false))
			draw_style_box(UIKit.pill(Color(0.03, 0.05, 0.09, 0.85), 8, Vector2.ZERO), Rect2(under + Vector2(-21.0, 0.0), Vector2(42.0, 17.0)))
			draw_string(font, under + Vector2(-21.0, 13.0), lv_txt, HORIZONTAL_ALIGNMENT_CENTER, 42.0, 11, UIKit.GOLD if gold else UIKit.TEXT)
