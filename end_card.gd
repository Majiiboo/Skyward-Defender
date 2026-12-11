class_name EndCard
extends Node
# ONE RESULT MOMENT FOR EVERY MODE (PREMIUM-PLAN-2026-12-10.md B4; AUDIT-au_modes.md findings 1, 5, 6, 7, 9; w2_end).
# battle.gd _show_end BUILDS the card as before (every reward is already paid and saved by _end_run before a single
# row exists); this node only PRESENTS it: the rows arrive in a fixed order on ChatGPT's timings, numbers count up,
# the mode's own ladder moves, and the main button comes last. It never pays, never saves and never presses a button.
#
# A TAP FINISHES THE SHOW AT ONCE (everything lands where it ends) WITHOUT pressing what lies under the finger: while
# the show runs, a see-through catcher lies over the whole screen and takes the tap; it is gone when the show ends.
#
# Each row of the card carries a ROLE (meta "ec_role"; EndCard.role(node, "title")): bg, card, title, art, stars,
# prizes, results, ladder, advice, button. A role is a window of time, in ms, on the kind's table; a row fades in and
# rises RISE units inside its window. Inside a row: a Label with meta "ec_count" counts from 0 to it (its own text
# is put back exactly at the end); a node with meta "ec_ladder" (a Callable taking 0..1) is driven through its window;
# a node with meta "ec_star" pops (the one bounce: stars are an achievement; never on a loss).
#   WIN 1000 ms; a FIRST clear 1000-1100; a major BOSS win about 1125; a REPEAT farming win about 400; a LOSS 700,
#   no bounce; Reduce motion / Battery saver: everything in one 90 ms fade, numbers and ladders at their end.

const WIN := {"bg": [0, 180], "card": [40, 230], "title": [80, 300], "art": [120, 480], "stars": [220, 500],
	"prizes": [350, 700], "results": [450, 750], "ladder": [550, 900], "advice": [600, 820], "button": [750, 900]}
const LOSS := {"bg": [0, 180], "card": [40, 220], "title": [80, 280], "art": [120, 400], "stars": [220, 400],
	"prizes": [280, 530], "results": [280, 530], "ladder": [400, 600], "advice": [400, 600], "button": [550, 700]}
const SCALE := {"win": 1.0, "first": 1.1, "boss": 1.25, "repeat": 0.45, "loss": 1.0}
const RISE := 10.0        # (Motion.RISE: a menu entrance moves 8-12 units)
const CARD_RISE := 24.0   # the card itself comes up a little further
const FADE_MS := 150.0    # a row's fade, inside its window (Motion.T_SELECT)
const REDUCED_S := 0.09   # (Motion.T_REDUCED)
const COUNT_MIN := 10     # a handful does not count ("x0, x1, x3" reads as a glitch: Rewards.count_amount)

var kind := "win"
var t := -1.0             # seconds since the show began (-1: waiting for its gate)
var total := 0.0
var done := false
var reduced := false
var gate: Callable = Callable()   # the show waits while this says false (the base fall holds the card back: battle.gd c1b)
var _items: Array = []    # {node, a, b (seconds), fx: "row"|"card"|"bg"|"star"|"art", home, moved}
var _counts: Array = []   # {label, n, fmt, text, a, b}
var _ladders: Array = []  # {paint: Callable, a, b}
var _catcher: Control = null
var _finished_by_tap := 0

static func role(n: Node, r: String) -> Node:
	if n != null:
		n.set_meta("ec_role", r)
	return n

# a label that counts up to `n` while its row arrives (its text at the end is the text it has now)
static func counts(l: Label, n: int, fmt: String = "%s") -> Label:
	l.set_meta("ec_count", n)
	l.set_meta("ec_fmt", fmt)
	return l

# THE SHOW. `card` = the end card's panel, `rows` = the box of its rows, `dim` = the dark layer, `host` = where the
# catcher goes (screen-sized, at `catch_pos`). Returns the presenter (a child of the card: it dies with it).
static func present(card: Control, rows: Node, dim: CanvasItem, host: Control, catch_pos: Vector2, catch_size: Vector2, k: String, gate_fn: Callable = Callable()) -> EndCard:
	var ec := EndCard.new()
	ec.name = "EndCardShow"
	ec.kind = k
	ec.gate = gate_fn
	ec.process_mode = Node.PROCESS_MODE_ALWAYS
	var mo := UIKit.mo()
	ec.reduced = Perf.lite() or (mo != null and mo.reduced)
	var tab: Dictionary = LOSS if k == "loss" else WIN
	var sc: float = float(SCALE.get(k, 1.0))
	var win := func(r: String) -> Vector2:
		var w: Array = tab.get(r, tab.results)
		return Vector2(float(w[0]) * sc / 1000.0, float(w[1]) * sc / 1000.0)
	ec._add(dim, win.call("bg"), "bg")
	ec._add(card, win.call("card"), "card")
	var stars: Array = []
	for c in rows.get_children():
		if c is KineticScroll and (c as KineticScroll).content != null:   # a card too tall for the phone scrolls: its rows are inside
			for cc in (c as KineticScroll).content.get_children():
				ec._row(cc, win, stars)
			continue
		ec._row(c, win, stars)
	var sw: Vector2 = win.call("stars")
	for i in stars.size():   # the stars one after the other inside their window
		var span: float = (sw.y - sw.x) / maxf(float(stars.size()), 1.0)
		ec._add(stars[i], Vector2(sw.x + span * i, sw.x + span * (i + 1)), "star" if k != "loss" else "row")
	for it in ec._items:
		ec.total = maxf(ec.total, float(it.b))
	for c in ec._counts:
		ec.total = maxf(ec.total, float(c.b))
	for l in ec._ladders:
		ec.total = maxf(ec.total, float(l.b))
	if ec.reduced:
		ec.total = REDUCED_S
	card.add_child(ec)
	# the catcher: a tap anywhere finishes the show and goes no further
	var cat := Control.new()
	cat.name = "EndCardCatcher"
	cat.position = catch_pos
	cat.size = catch_size
	cat.mouse_filter = Control.MOUSE_FILTER_STOP
	cat.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton or ev is InputEventScreenTouch) and ev.pressed:
			ec._finished_by_tap += 1
			ec.finish()
			cat.accept_event())
	host.add_child(cat)
	ec._catcher = cat
	ec._paint(0.0)   # nothing of it shows before its first step (no frame of the whole card first)
	return ec

func _row(c: Node, win: Callable, stars: Array) -> void:
	if not (c is Control) or not (c as Control).visible:
		return
	var r := String(c.get_meta("ec_role", ""))
	if r == "":
		r = "button" if (c is Button or (c is HBoxContainer and _has_button(c)) or (c is CenterContainer and _has_button(c))) else "results"
	var w: Vector2 = win.call(r)
	_add(c, w, "art" if r == "art" else "row")
	_scan(c, w, stars)

static func _has_button(n: Node) -> bool:
	for c in n.get_children():
		if c is Button:
			return true
	return false

func _scan(n: Node, w: Vector2, stars: Array) -> void:
	for c in n.get_children():
		if c.has_meta("ec_star"):
			stars.append(c)
		if c is Label and c.has_meta("ec_count") and int(c.get_meta("ec_count")) >= COUNT_MIN:
			_counts.append({"label": c, "n": int(c.get_meta("ec_count")), "fmt": String(c.get_meta("ec_fmt", "%s")), "text": (c as Label).text, "a": w.x + (w.y - w.x) * 0.15, "b": w.y})
		if c.has_meta("ec_ladder"):
			_ladders.append({"paint": c.get_meta("ec_ladder"), "a": w.x + (w.y - w.x) * 0.25, "b": w.y})
		_scan(c, w, stars)

func _add(n: CanvasItem, w: Vector2, fx: String) -> void:
	if n == null:
		return
	_items.append({"node": n, "a": w.x, "b": w.y, "fx": fx, "home": Vector2.ZERO, "read": false, "last": Vector2.ZERO})

func _process(delta: float) -> void:
	if done:
		return
	if t < 0.0:
		if gate.is_valid() and not bool(gate.call()):
			return
		t = 0.0
	t += delta
	_paint(t)
	if t >= total:
		finish()

# the whole show at time `now` (seconds)
func _paint(now: float) -> void:
	for it in _items:
		var n: CanvasItem = it.node
		if not is_instance_valid(n):
			continue
		var a: float = float(it.a)
		var b: float = float(it.b)
		var fade_k: float
		var move_k: float
		if reduced:
			fade_k = clampf(now / REDUCED_S, 0.0, 1.0)
			move_k = 1.0
		else:
			fade_k = clampf((now - a) / minf(FADE_MS / 1000.0, maxf(b - a, 0.01)), 0.0, 1.0)
			move_k = _out(clampf((now - a) / maxf(b - a, 0.01), 0.0, 1.0))
		match String(it.fx):
			"bg":
				n.modulate.a = fade_k
			"star":   # an achievement lands: from nothing, a little past full size, back (the one bounce)
				(n as Control).pivot_offset = (n as Control).size * 0.5
				var u: float = clampf((now - a) / maxf(b - a, 0.01), 0.0, 1.0)
				var s: float = 0.0 if u <= 0.0 else (1.0 if u >= 1.0 else (_out(u / 0.6) * 1.14 if u < 0.6 else 1.14 - 0.14 * _out((u - 0.6) / 0.4)))
				(n as Control).scale = Vector2.ONE * (1.0 if reduced else s)
				n.modulate.a = fade_k if reduced else minf(u * 3.0, 1.0)
			"art":   # the boss: fades in and settles from a little larger (no bounce)
				n.modulate.a = fade_k
				(n as Control).pivot_offset = (n as Control).size * 0.5
				(n as Control).scale = Vector2.ONE * (1.0 + 0.05 * (1.0 - move_k))
			_:
				n.modulate.a = fade_k
				_ride(it, (CARD_RISE if String(it.fx) == "card" else RISE) * (1.0 - move_k))
	for c in _counts:
		var l: Label = c.label
		if not is_instance_valid(l):
			continue
		var u: float = 1.0 if reduced else clampf((now - float(c.a)) / maxf(float(c.b) - float(c.a), 0.01), 0.0, 1.0)
		l.text = String(c.text) if u >= 1.0 else String(c.fmt) % _fmt_n(roundi(float(c.n) * _out(u)), String(c.text))
	for ld in _ladders:
		var u: float = 1.0 if reduced else clampf((now - float(ld.a)) / maxf(float(ld.b) - float(ld.a), 0.01), 0.0, 1.0)
		(ld.paint as Callable).call(_out(u))

# a slide that rides on top of a control's own place (Motion._rider's rule: a container that put it back is respected)
func _ride(it: Dictionary, off: float) -> void:
	var n := it.node as Control
	if n == null:
		return
	if not bool(it.read) or (it.last as Vector2) != n.position:
		it.home = n.position
		it.read = true
	n.position = (it.home as Vector2) + Vector2(0.0, off)
	it.last = n.position

# a number on its way, written the way its final text is ("1,234" grouped, else the house UIKit.num)
static func _fmt_n(n: int, like: String) -> String:
	if not like.contains(","):
		return UIKit.num(n)
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out

static func _out(u: float) -> float:   # cubic ease-out (Motion.ENTER)
	var m := 1.0 - clampf(u, 0.0, 1.0)
	return 1.0 - m * m * m

# EVERYTHING WHERE IT ENDS, now (a tap, or the show's own end). Safe to call twice.
func finish() -> void:
	if done:
		return
	done = true
	t = total
	_paint(1000.0)
	for it in _items:   # a card's own place, exactly (no rest of a slide left)
		if String(it.fx) != "bg" and String(it.fx) != "star" and is_instance_valid(it.node):
			_ride(it, 0.0)
			(it.node as CanvasItem).modulate.a = 1.0
	if _catcher != null and is_instance_valid(_catcher):
		_catcher.queue_free()
	_catcher = null
	set_process(false)

# ================================================================================================ the pictures
# A BOSS'S BUST (Luna's twelve, cut by tools/cut_boss_busts.gd to icons/boss_bust_<id>.png); a boss with no bust yet
# falls back to his fight picture (StageIntel.tex)
static func bust_tex(id: String) -> Texture2D:
	var p := "res://icons/boss_bust_%s.png" % id
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	return StageIntel.tex(id)

static func has_bust(id: String) -> bool:
	return ResourceLoader.exists("res://icons/boss_bust_%s.png" % id)

# the boss large, on a soft glow of `glow` (a loss: a cold dark light, never heavy red), `px` tall; `dark` = beaten
# down (the loss card shows the boss that WON, so it is lit; a defeated boss on a win is lit too)
static func boss_art(id: String, px: float, glow: Color) -> Control:
	var box := Control.new()
	box.name = "BossArt"
	box.custom_minimum_size = Vector2(0, px)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.draw.connect(func() -> void:
		var c := Vector2(box.size.x * 0.5, box.size.y * 0.56)
		for i in 6:   # a soft round light behind him (rule 7: no flat surface), brightest in the middle
			var r: float = px * (0.62 - 0.08 * i)
			box.draw_circle(c, r, Color(glow.r, glow.g, glow.b, glow.a * (0.10 + 0.05 * i))))
	var tr := TextureRect.new()
	tr.texture = bust_tex(id)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(tr)
	return box

# A ROW OF PIPS that fill from `was` to `now` (of `n`): the mode's own ladder moving (a planet's ten stages, the
# Mission's three steps, a Trial's five, an Expedition's stops). `col` = the lit colour.
static func pips(n: int, was: int, now: int, col: Color, ring_next: bool = true) -> Control:
	var c := Control.new()
	c.name = "LadderPips"
	n = maxi(n, 1)
	# (ectrim: VISUALLY QUIET, ChatGPT 11 Dec: small dots, a faint track, the lit ones a soft tone of `col`, one thin ring
	# on the one just won; the card's news is the title and the prizes, the ladder only says where you are)
	var gap := 7.0
	var d: float = clampf((220.0 - gap * (n - 1)) / n, 7.0, 11.0)
	col = Color(col.lerp(Color(0.7, 0.72, 0.78), 0.3), 1.0)
	c.custom_minimum_size = Vector2(0, d + 8.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := {"k": 1.0}
	c.set_meta("ec_ladder", func(k: float) -> void:
		st.k = k
		if is_instance_valid(c):
			c.queue_redraw())
	c.draw.connect(func() -> void:
		var w: float = n * d + (n - 1) * gap
		var x0: float = (c.size.x - w) * 0.5
		var y: float = c.size.y * 0.5
		var lit: float = float(was) + float(now - was) * float(st.k)
		for i in n:
			var p := Vector2(x0 + i * (d + gap) + d * 0.5, y)
			c.draw_circle(p, d * 0.5, Color(1, 1, 1, 0.07))
			var f: float = clampf(lit - i, 0.0, 1.0)
			if f > 0.0:
				var newly: bool = i >= was and i < now
				c.draw_circle(p, d * 0.5 * (0.55 + 0.45 * f), Color(col, (0.3 + 0.4 * f) if not newly else (0.3 + 0.6 * f)))
				if newly and f >= 1.0:
					c.draw_arc(p, d * 0.5 + 2.0, 0.0, TAU, 20, Color(col, 0.45), 1.0, true)
			elif ring_next and i == now:
				c.draw_arc(p, d * 0.5 - 0.5, 0.0, TAU, 20, Color(col, 0.3), 1.0, true))
	return c

# A BAR that fills from share `a` to share `b`, with a small line under it (Horde: toward the next prize; the Event:
# its points toward the next step)
static func bar(a: float, b: float, col: Color, left: String, right: String) -> Control:
	var v := VBoxContainer.new()
	v.name = "LadderBar"
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 12)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := {"k": 1.0}
	v.set_meta("ec_ladder", func(k: float) -> void:
		st.k = k
		if is_instance_valid(c):
			c.queue_redraw())
	c.draw.connect(func() -> void:
		var r := Rect2(Vector2(14, 2), Vector2(c.size.x - 28, 8))
		c.draw_style_box(UIKit.box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 4, 0), r)
		var f: float = clampf(lerpf(a, b, float(st.k)), 0.0, 1.0)
		if f > 0.0:
			c.draw_style_box(UIKit.box(Color(col, 0.9), Color(0, 0, 0, 0), 4, 0), Rect2(r.position, Vector2(maxf(r.size.x * f, 8.0), r.size.y))))
	v.add_child(c)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UIKit.label(left, 11, UIKit.SOFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_pad_x(l, 14.0))
	h.add_child(_pad_x(UIKit.label(right, 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT), 14.0))
	v.add_child(h)
	return v

static func _pad_x(c: Control, px: float) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", int(px))
	m.add_theme_constant_override("margin_right", int(px))
	m.size_flags_horizontal = c.size_flags_horizontal
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m

# A ROW OF BUSTS (Boss Rush: the bosses this run beat, lit; the one that stopped it ringed): ids in order, `beaten`
# how many of them went down
static func bust_row(ids: Array, beaten: int, px: float = 44.0) -> Control:
	var h := HBoxContainer.new()
	h.name = "LadderBusts"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var trs: Array = []
	for i in ids.size():
		var tr := TextureRect.new()
		tr.texture = bust_tex(String(ids[i]))
		tr.custom_minimum_size = Vector2(px, px)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.modulate = Color(0.35, 0.38, 0.45, 0.8)
		h.add_child(tr)
		trs.append(tr)
	h.set_meta("ec_ladder", func(k: float) -> void:
		var lit: float = float(beaten) * k
		for i in trs.size():
			if is_instance_valid(trs[i]):
				(trs[i] as TextureRect).modulate = Color(0.35, 0.38, 0.45, 0.8).lerp(Color.WHITE, clampf(lit - i, 0.0, 1.0)) if i < beaten else Color(0.55, 0.5, 0.5, 0.9))
	return h

# THE MODE'S PRIZE AS PICTURES (AUDIT-au_modes.md finding 1): every item as the house reward tile, its amount counting
# up as the row arrives (a tap on the card's empty space is the show's; the tiles are pictures, no tap needed)
static func prize_row(reward: Dictionary, save: Dictionary, px: float = 64.0) -> Control:
	# (one row, the tiles smaller when there are many: a flow's height is not known before it is laid out, and the end
	# card must know its height to fit a short phone; _end_place)
	var list := Rewards.items(reward)
	px = minf(px, floorf((318.0 - 6.0 * maxf(list.size() - 1, 0)) / maxf(list.size(), 1)))
	var flow := HBoxContainer.new()
	flow.name = "PrizeRow"
	flow.alignment = BoxContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("separation", 6)
	for it in list:
		var tile := Rewards.tile(it, Vector2(px, px * 1.18), save)
		var al := tile.find_child("Amount", true, false) as Label
		var nn := int(Dictionary(it).get("n", 0))
		if al != null and al.text == "x%s" % UIKit.num(nn):
			counts(al, nn, "x%s")
		flow.add_child(tile)
	return flow

# the line over a prize row, small ("TODAY'S REWARD", "MILESTONE", "FIRST CLEAR")
static func caption(text: String, col: Color = UIKit.SOFT) -> Label:
	return UIKit.label(text, 11, col, HORIZONTAL_ALIGNMENT_CENTER)
