class_name PlayReactor
extends Button
# Home's ONE gold action: FIGHT (it said PLAY until 8 Dec, A8 row 6).
# HOME V4 (PAGE-SPECS.md 1.12, DESIGN-DECISIONS.md row 10, approved 8 Dec): a wide matte gold button 64 high across the
# page's margins, the word FIGHT in the middle and what the stage costs at its right (a bolt + the Fuel, or FREE). It
# sits in the same place in every state (normal, boss, event, new player) and at every screen height. It was the round
# "Reactor" (a turning ring round a gold disc, Rudy's pick of 2026-11-10); the class keeps its name so every caller and
# check still finds it.
# THE INTERFACE STAYS STILL (A8 row 3: "never pulsing on FIGHT just to attract attention"): at rest nothing moves and
# nothing is drawn again. It moves only to ANSWER: a short squash on a press, and on launch() a band of light crosses
# it once while the fight loads.
# H3 (DESIGN-DECISIONS.md 0.1, approved 8 Dec): ONE flat matte gold (T_GOLD edge to edge: the lighter upper half is gone),
# no corner ornaments (the kit's small gold corners left it), dark text, and a subtle PRESSED state (the same gold a
# little deeper while the finger is down, with the small squash). Still never pulsing.

const H := 64.0
const RADIUS := 12.0
const COST_PX := 18
const WORD_PX := 26
const LAUNCH_S := 0.6
const PRESS_DEEPEN := 0.10   # pressed: the gold this far toward the background token (subtle; no new colour)

var cost_fn: Callable      # -> int, the stage's Fuel cost (0 = free)
var _press := -1.0         # seconds into the press squash
var _launch := -1.0        # seconds into the launch sweep
var _bolt: Texture2D
var _word: Label
var _cost_row: HBoxContainer
var _cost_icon: TextureRect
var _cost_l: Label
var _box: StyleBoxFlat
var _down: StyleBoxFlat

func _init() -> void:
	name = "PlayButton"
	custom_minimum_size = Vector2(0, H)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_bolt = Icons.get_icon("ic_bolt")
	_box = UIKit.box(UIKit.T_GOLD, Color(0, 0, 0, 0), RADIUS, 0)
	_box.shadow_color = Color(0, 0, 0, 0.35)
	_box.shadow_size = 8
	_box.shadow_offset = Vector2(0, 3)
	_down = _box.duplicate() as StyleBoxFlat   # PRESSED: the same matte gold, a little deeper, its shadow pulled in
	_down.bg_color = UIKit.T_GOLD.lerp(UIKit.T_BG, PRESS_DEEPEN)
	_down.shadow_size = 4
	_down.shadow_offset = Vector2(0, 1)
	# THE WORD (a real label, so checks and screen readers find it): FIGHT, dark ink on the gold (A8 row 1)
	_word = UIKit.title("FIGHT", WORD_PX, UIKit.GOLD_INK, HORIZONTAL_ALIGNMENT_CENTER)   # (hub.gd sets its MAIN_WORD: set_word)
	_word.name = "MainWord"
	_word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_word.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_word)
	# THE PRICE at the right: the bolt and the Fuel it takes (or FREE)
	_cost_row = HBoxContainer.new()
	_cost_row.name = "FightCost"
	_cost_row.add_theme_constant_override("separation", 3)
	_cost_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_row.alignment = BoxContainer.ALIGNMENT_END
	_cost_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cost_row.offset_right = -18.0
	_cost_icon = TextureRect.new()
	_cost_icon.texture = _bolt
	_cost_icon.custom_minimum_size = Vector2(20, 20)
	_cost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cost_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_cost_icon.self_modulate = UIKit.GOLD_INK   # (an icon on the gold: dark, like the word)
	_cost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_row.add_child(_cost_icon)
	_cost_l = UIKit.title("", COST_PX, UIKit.GOLD_INK)
	_cost_l.name = "FightCostText"
	_cost_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_cost_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_row.add_child(_cost_l)
	add_child(_cost_row)
	button_down.connect(func():
		Sfx.play("tap")
		_press = 0.0
		set_process(true))

func _ready() -> void:
	set_process(false)   # (Godot turns _process on at ready: at rest FIGHT is not stepped at all)
	refresh()

# the word and the price follow the stage (hub.gd _update_stage_label calls this on every change)
func refresh() -> void:
	var cost: int = cost_fn.call() if cost_fn.is_valid() else 0
	_cost_icon.visible = cost > 0 and _bolt != null
	_cost_l.text = "FREE" if cost <= 0 else str(cost)
	queue_redraw()

func set_word(w: String) -> void:
	_word.text = w

# a band of light crosses it once (the battle is starting)
func launch() -> void:
	_launch = 0.0
	set_process(true)

func _process(delta: float) -> void:
	if _press >= 0.0:
		_press += delta
		if _press > 0.3:
			_press = -1.0
	if _launch >= 0.0:
		_launch += delta
		if _launch > LAUNCH_S:
			_launch = -1.0
	queue_redraw()
	if _press < 0.0 and _launch < 0.0:
		set_process(false)   # (back at rest: drawn once more above, then still)
	var k := _squash()
	pivot_offset = size * 0.5
	_word.scale = Vector2.ONE
	scale = Vector2(k, k) if not is_equal_approx(k, 1.0) else Vector2.ONE

# true while the button moves by itself (it never does at rest: only a press or a launch moves it)
func idle_moving() -> bool:
	return is_processing() and _press < 0.0 and _launch < 0.0

func _squash() -> float:
	if _press < 0.0:
		return 1.0
	return NavIcon._k(_press, [[0.0, 1.0], [0.1, 0.97], [0.22, 1.01], [0.3, 1.0]])

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_style_box(_down if is_pressed() and not disabled else _box, r)   # (a Button redraws itself when its pressed state changes)
	# launch: one band of light crosses from left to right and is gone
	if _launch >= 0.0:
		var u := clampf(_launch / LAUNCH_S, 0.0, 1.0)
		var x := lerpf(0.0, 1.25, u) * r.size.x
		var w := r.size.x * 0.18
		var a := 0.45 * (1.0 - u)
		var xs: Array[float] = [x - w, x, x - w * 0.4, x - w * 1.4]
		for i in xs.size():
			xs[i] = clampf(xs[i], RADIUS, r.size.x - RADIUS)   # (inside the button's rounded ends)
		if xs[1] - xs[0] > 0.5 and xs[2] - xs[3] > 0.5:
			draw_colored_polygon(PackedVector2Array([Vector2(xs[0], 0), Vector2(xs[1], 0), Vector2(xs[2], r.size.y), Vector2(xs[3], r.size.y)]),
				Color(1, 1, 1, a))
