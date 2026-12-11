extends Control
# THE PATROL PAGE (SETTLED-2026-12-07.md "Patrol page"; it was the sheet in hub.gd _patrol_open / _patrol_fill).
# Opened from the Home Patrol drone; Back (and the phone's Back) return to Home. The look follows mode_page.gd.
# Top to bottom:
#   - a header: our Patrol drone (Luna's HomeProp drone pieces) flying over the planet of the best stage cleared
#     (Luna's skies/<planet>_stars and _planet), gently bobbing (an ambient loop: it parks with the screen);
#   - "Patrol", the WHY line "Stage 20 · rises with every stage you clear" and the nudge "Clear Stage 21 to raise
#     your rates" (at the top stage only the first line);
#   - the rate strip: coins an hour and one headline item an hour at full speed (Patrol.per_wave x WAVES_PER_HOUR,
#     with the Research Tree's Patrol bonus);
#   - the 12 h store bar in three parts (full speed 3 h, half 3 h, a quarter 6 h: Patrol.FULL_S / HALF_S / CAP_S),
#     filling left to right with the time stored; a gold "Storage full" at its end (the same words as Home's Patrol card), else "7h 20m of 12h";
#   - the loot as TEN fixed slots (dark metal tiles, the tier as light on the frame, the count in the corner), filled
#     as loot lands, plainest first (the house order, Rewards.items), empty ones the kit's quiet see-through alloy;
#     with nothing whole stored yet the grid gives way to one line, "First loot in 12 min" (w1_store, 10 Dec);
#   - the foot: gold COLLECT (free, any time; greyed while nothing whole is stored) and the dark "Claim again · 5 Fuel"
#     (then 10) with a small "2 left today" badge, "Back tomorrow" once both are used.
# Every rule stays in patrol.gd and energy.gd (collect free and not counted, two fills a day, no crumb COLLECT).
class_name PatrolPage

const SLOTS := 10
const COLS := 5
const KEY_ORDER := ["coins", "alloy", "cell", "core", "barrel", "rotor", "suitpatch"]   # a fixed order inside a tier (slots never swap places)
const HEAD_H := 232.0
const REFRESH_S := 30.0   # a wave lands every Patrol.WAVE_S: the page looks again as often

var _body: VBoxContainer
var _dyn: VBoxContainer
var _foot: VBoxContainer
var _fuel: Control
var _scroll: KineticScroll
var _bar: StoreBar

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)
	_build()
	UIKit.enter(self)
	var tm := Timer.new()
	tm.name = "Refresh"
	tm.wait_time = REFRESH_S
	tm.autostart = true
	tm.timeout.connect(_fill)
	add_child(tm)

func _back() -> void:
	UIKit.go(self, "res://hub.tscn")

# the phone's Back (AppGuard.go_back): a sheet first, then Home like the button
func phone_back() -> void:
	_back()

# Energy.show_short's top-up calls this (propagate_call): the Fuel counter and the Claim again button move
func _on_energy_changed() -> void:
	_fill()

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
	page.add_theme_constant_override("separation", 10)
	root.add_child(page)
	var top := HBoxContainer.new()
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_back)
	top.add_child(back)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	_fuel = HBoxContainer.new()   # the Fuel you hold (Claim again spends it)
	_fuel.name = "FuelChip"
	_fuel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_fuel)
	page.add_child(top)
	_scroll = KineticScroll.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.name = "Body"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 16)
	_scroll.set_content(_body)
	_foot = VBoxContainer.new()
	_foot.name = "Foot"
	_foot.add_theme_constant_override("separation", 10)
	page.add_child(_foot)
	var sv := Progress.read()
	var head := Header.new()
	head.name = "Scene"
	head.planet = _planet_key(sv)
	head.custom_minimum_size = Vector2(0, HEAD_H)
	_body.add_child(head)
	_dyn = VBoxContainer.new()
	_dyn.name = "Live"
	_dyn.add_theme_constant_override("separation", 16)
	_body.add_child(_dyn)
	_fill()
	UIKit.reveal(_body, 0.05)

# the planet of the best stage cleared (its sector's painted world)
static func _planet_key(save: Dictionary) -> String:
	var best := maxi(1, int(save.get("stage_unlocked", 1)) - 1)
	return Backdrop.planet_of(String(StageData.sector(best).get("bg", "hive_a")))

# what an hour at full speed brings of each kind (the Research Tree's Patrol nodes included)
static func per_hour(save: Dictionary, stage: int) -> Dictionary:
	var out := {}
	var more := 1.0 + float(Research.bonus(save).patrol)
	var pw := Patrol.per_wave(stage)
	for k in pw:
		out[k] = float(pw[k]) * Patrol.WAVES_PER_HOUR * more
	return out

# the one item the rate strip shows beside the coins: the rarest kind that comes at least every two hours
static func headline(rates: Dictionary) -> String:
	var best := "alloy"
	var best_r := -1
	for k in rates:
		var key := String(k)
		if key == "coins" or key == "gear" or float(rates[k]) < 0.5:
			continue
		var r := Rewards.rank(Rewards._kind_rarity(key))
		if r > best_r:
			best_r = r
			best = key
	return best

# the stored loot as slot items, plainest first, a fixed order inside a tier; "gear" is salvage coins at COLLECT
static func slot_items(got: Dictionary) -> Array:
	var plain := got.duplicate()
	var gear := plain.has("gear")
	plain.erase("gear")
	if gear and not plain.has("coins"):
		plain["coins"] = 0
	var list: Array = []
	for k in plain:
		var key := String(k)
		list.append({"k": key, "n": int(plain[k]), "rarity": Rewards._kind_rarity(key), "more": gear and key == "coins"})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := Rewards.rank(String(a.rarity))
		var rb := Rewards.rank(String(b.rarity))
		if ra != rb:
			return ra < rb
		var ia := KEY_ORDER.find(String(a.k))
		var ib := KEY_ORDER.find(String(b.k))
		ia = ia if ia >= 0 else 99
		ib = ib if ib >= 0 else 99
		if ia != ib:
			return ia < ib
		return String(a.k) < String(b.k))
	return list

static func time_text(stored_s: float) -> String:
	var m := int(stored_s / 60.0)
	return "%dh %02dm of %dh" % [m / 60, m % 60, roundi(Patrol.CAP_S / 3600.0)]

# ------------------------------------------------------------------ the live part (built again after every change)
func _fill() -> void:
	if _dyn == null or not is_instance_valid(_dyn):
		return
	var save := Progress.read()
	var p := Patrol.tick(save)
	var best := maxi(1, int(save.get("stage_unlocked", 1)) - 1)
	if int(p.stage) != best:   # no stage arrows (Rudy, dev209): the patrol always works your furthest stage
		Patrol.set_stage(save, best)
		p = Patrol.tick(save)
	Progress.write(save)
	for c in _dyn.get_children() + _foot.get_children() + _fuel.get_children():
		c.get_parent().remove_child(c)
		c.queue_free()
	var fuel_now := Energy.update(save)
	_fuel.add_child(UIKit.iconed(load("res://icons/ic_bolt.svg"), "%d/%d" % [fuel_now, Energy.MAX], 15, UIKit.TEXT, 20.0))
	var cleared := int(save.get("stage_unlocked", 1)) > 1
	var st := int(p.stage)
	# name, WHY line, nudge
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 2)
	var nm := UIKit.title("Patrol", 30, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "ModeName"
	head.add_child(nm)
	if not cleared:
		var l0 := UIKit.label("Clear stage 1 and your drone gathers loot while you are away.", 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		l0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		head.add_child(l0)
		_dyn.add_child(head)
		return
	# (review 2026-12-07: at the top stage there is no stage left to clear, so "rises with every stage" was untrue there)
	var why := UIKit.label(("Stage %d  ·  rises with every stage you clear" if st < StageData.MAX_STAGE else "Stage %d  ·  the top stage") % st, 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	why.name = "WhyLine"
	head.add_child(why)
	if st < StageData.MAX_STAGE:
		var nudge := UIKit.label("Clear Stage %d to raise your rates" % (st + 1), 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER)
		nudge.name = "Nudge"
		head.add_child(nudge)
	_dyn.add_child(head)
	# the rate strip: coins and one headline item an hour
	var rates := per_hour(save, st)
	var hl := headline(rates)
	var rp := PanelContainer.new()
	rp.name = "Rates"
	var rs := UIStates.glass(18.0)   # (the shared kit's glass: one thin cyan edge)
	rs.content_margin_left = 14
	rs.content_margin_right = 14
	rs.content_margin_top = 10
	rs.content_margin_bottom = 10
	rp.add_theme_stylebox_override("panel", rs)
	var rh := HBoxContainer.new()
	rh.alignment = BoxContainer.ALIGNMENT_CENTER
	rh.add_theme_constant_override("separation", 22)
	rh.add_child(_rate(Rewards.icon_of({"k": "coins"}), UIKit.num(roundi(float(rates.get("coins", 0.0))))))
	var dv := ColorRect.new()
	dv.color = Color(1, 1, 1, 0.1)
	dv.custom_minimum_size = Vector2(1, 26)
	dv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIKit.flat(dv)
	rh.add_child(dv)
	var hr := float(rates.get(hl, 0.0))
	rh.add_child(_rate(Rewards.icon_of({"k": hl}), UIKit.num(roundi(hr)) if hr >= 10.0 else "%.1f" % hr))
	rp.add_child(rh)
	_dyn.add_child(rp)
	# the store bar: three parts, the time stored, Storage full in gold
	var full := float(p.stored_s) >= Patrol.CAP_S - 1.0
	var brow := HBoxContainer.new()
	brow.name = "StoreRow"
	brow.add_theme_constant_override("separation", 10)
	var was := _bar.shown if _bar != null and is_instance_valid(_bar) else 0.0
	_bar = StoreBar.new()
	_bar.name = "StoreBar"
	_bar.stored = float(p.stored_s)
	_bar.shown = was
	_bar.custom_minimum_size = Vector2(0, 18)
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(_bar)
	var tl := UIKit.title("Storage full" if full else time_text(float(p.stored_s)), 14, UIKit.GOLD if full else UIKit.SOFT)
	tl.name = "StoreTime"
	brow.add_child(tl)
	_dyn.add_child(brow)
	var mo := UIKit.mo()
	if mo != null and DisplayServer.get_name() != "headless":
		mo.to(_bar, "shown", float(p.stored_s), Motion.VALUE)
	else:
		_bar.shown = float(p.stored_s)
	var cost := Patrol.fill_cost(p)
	if Patrol.day_done(p) and not full:   # the drone farmed all today allows: it rests until the day changes
		var rest := UIKit.label("The drone rests until tomorrow.", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		rest.name = "RestLine"
		_dyn.add_child(rest)
	# the loot: ten fixed slots
	var got := Patrol.ready(p)
	var items := slot_items(got)
	var grid := GridContainer.new()
	grid.name = "Loot"
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	# (review 2026-12-07: an old save can hold more kinds than ten, e.g. a second planet's essence after the best stage
	# moved on; the grid then grows by a row so nothing COLLECT pays is ever hidden)
	var n_slots := maxi(SLOTS, ceili(float(items.size()) / float(COLS)) * COLS)
	for i in n_slots:
		var it: Dictionary = {}
		if i < items.size():
			it = items[i]
		grid.add_child(_slot(it))
	if items.is_empty():   # (w1_store, audit finding 12) nothing whole stored yet: one line says when, never a dead grid of ten boxes
		grid.free()
		_dyn.add_child(_first_loot(save, p))
	else:
		_dyn.add_child(grid)
	# the foot: gold COLLECT (free), dark Claim again (Fuel) with its badge
	var claim := UIKit.gold_button("COLLECT", 20)
	claim.name = "PatrolCollect"
	claim.custom_minimum_size = Vector2(0, 56)
	UIStates.gold_corners(claim)   # the page's ONE main action (the shared kit)
	claim.disabled = got.is_empty()
	claim.pressed.connect(_collect)
	_foot.add_child(claim)
	var fill := UIKit.teal_button("", 15)
	fill.name = "PatrolFill"
	fill.custom_minimum_size = Vector2(0, 48)
	fill.disabled = cost <= 0
	var fb := HBoxContainer.new()
	fb.set_anchors_preset(Control.PRESET_FULL_RECT)
	fb.alignment = BoxContainer.ALIGNMENT_CENTER
	fb.add_theme_constant_override("separation", 6)
	fb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if cost > 0:
		fb.add_child(UIKit.title("Claim again  ·", 16, UIKit.TEXT))
		fb.add_child(UIKit.iconed(load("res://icons/ic_bolt.svg"), "%d %s" % [cost, Energy.WORD], 16, UIKit.TEXT, 20.0))
	else:
		fb.add_child(UIKit.title("Back tomorrow", 16, UIKit.SOFT))
	fill.add_child(fb)
	fill.pressed.connect(_claim_again)
	if cost > 0:   # the fills left today, a small badge on the button's corner
		var left := Patrol.fills_left(p)
		var bd := PanelContainer.new()
		bd.name = "FillsLeft"
		bd.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bs := UIKit.pill(Color(0.04, 0.06, 0.11, 0.96), 9, Vector2(8, 1))
		bs.border_color = Color(UIKit.CYAN, 0.5)
		bs.set_border_width_all(1)
		bd.add_theme_stylebox_override("panel", bs)
		bd.add_child(UIKit.label("%d left today" % left, 11, UIKit.CYAN))
		bd.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		bd.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		bd.offset_right = -10.0
		bd.offset_top = -9.0
		fill.add_child(bd)
	_foot.add_child(fill)

func _rate(icon: Texture2D, amount: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var tr := TextureRect.new()
	tr.texture = icon
	tr.custom_minimum_size = Vector2(28, 28)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(tr)
	var n := UIKit.title(amount, 20, UIKit.TEXT)
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(n)
	var per := UIKit.label("/h", 12, UIKit.SOFT)
	per.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(per)
	return h

# NOTHING STORED YET (w1_store, audit finding 12): one calm panel in the loot's place, "First loot in 12 min" (how long
# until the first whole thing lands at the drone's speed now: Patrol.per_wave, the Research bonus, the store's speed),
# or that the drone rests when today's farming is done. Reads only; no rule of patrol.gd is touched.
static func first_loot_s(save: Dictionary, p: Dictionary) -> float:
	var pw := Patrol.per_wave(int(p.stage))
	var more := Patrol._more(save)
	var speed := 1.0 if float(p.stored_s) < Patrol.FULL_S else (0.5 if float(p.stored_s) < Patrol.HALF_S else 0.25)
	var best := -1.0
	for k in pw:
		var rate := float(pw[k]) * more * speed / Patrol.WAVE_S   # of this thing, a second
		if rate <= 0.0:
			continue
		var t := maxf(1.0 - float(Dictionary(p.store).get(k, 0.0)), 0.0) / rate
		if best < 0.0 or t < best:
			best = t
	return best

func _first_loot(save: Dictionary, p: Dictionary) -> Control:
	var box := PanelContainer.new()
	box.name = "FirstLoot"
	var sb := UIStates.glass(18.0)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	box.add_theme_stylebox_override("panel", sb)
	var t := first_loot_s(save, p)
	var text := "The drone is out. Loot lands here."
	if Patrol.day_done(p):
		text = "Nothing stored. Back tomorrow."
	elif t >= 0.0:
		var mins := maxi(1, ceili(t / 60.0))
		text = "First loot in %s" % ("%d min" % mins if mins < 90 else "%d h" % roundi(mins / 60.0))
	var row := UIKit.iconed(Rewards.icon_of({"k": "coins"}), text, 15, UIKit.T_TEXT2, 22.0)
	row.name = "FirstLootLine"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	return box

# one slot: a dark metal tile; filled = the tier's light on its frame, the item's own picture, the count in the corner
func _slot(it: Dictionary) -> Control:
	var b := Button.new()
	b.name = "Slot"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(72, 88)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var filled := not it.is_empty()
	var col: Color = Rewards.rarity_col(String(it.get("rarity", "common"))) if filled else Color(1, 1, 1, 0.05)
	var sb := UIKit.box(Color(0.05, 0.068, 0.105) if filled else Color(0.03, 0.042, 0.068), Color(col, 0.8) if filled else col, 14, 2 if filled else 1)
	if not filled:
		# (w1_store, audit finding 12; DESIGN-BAR rule 7) an empty slot was the page's one flat black box: it is the
		# kit's quiet alloy now, see-through, with the 1 px light catch on its top edge (the one-material rule)
		sb = UIKit.box(Color(UIKit.T_PANEL, 0.34), Color(UIKit.T_BORDER, 0.55), 14, 1)
		UIKit.accented(sb, UIKit.SURF_NONE)
	if filled:
		sb.shadow_color = Color(col, 0.32)
		sb.shadow_size = 6
		UIKit.accented(sb, col)
	for s in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(s, sb)
	if not filled:
		b.disabled = true
		b.set_meta("empty", true)
		return b
	b.set_meta("item", it)
	var tr := TextureRect.new()
	tr.name = "Pic"
	tr.texture = Rewards.icon_of(it)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 12.0
	tr.offset_top = 10.0
	tr.offset_right = -12.0
	tr.offset_bottom = -16.0
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tr)
	var amt := (UIKit.num(int(it.n)) if int(it.n) > 0 else "") + ("+" if bool(it.get("more", false)) else "")   # (+ = salvage coins rolled at COLLECT)
	var c := PanelContainer.new()
	c.name = "Count"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel", UIKit.pill(Color(0.02, 0.03, 0.06, 0.88), 8, Vector2(5, 0)))
	c.add_child(UIKit.title(amt, 13, UIKit.TEXT))
	c.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN
	c.offset_right = -4.0
	c.offset_bottom = -4.0
	b.add_child(c)
	var say := Rewards.name_of(it)
	b.pressed.connect(func() -> void: UIKit.toast(self, say, Rewards.icon_of(it), col.lerp(Color.WHITE, 0.4)))
	UIKit.press_fx(b)
	return b

# ------------------------------------------------------------------ the two buttons
func _collect() -> void:
	var s := Progress.read()
	var g := Patrol.claim(s)
	if g.is_empty():
		_fill()
		return
	Progress.write(s)
	_paid(s, g)

func _claim_again() -> void:
	var s := Progress.read()
	var c := Patrol.fill_cost(Patrol.read(s))
	if c <= 0:
		_fill()
		return
	if Energy.update(s) < c:
		Energy.show_short(self, c)
		return
	var g := Patrol.fill(s)
	if g.is_empty():
		_fill()
		return
	Progress.write(s)
	_paid(s, g)

# after a collect or a fill: the page moves, then the Rewards card (the Rewards family)
func _paid(s: Dictionary, g: Dictionary) -> void:
	_fill()
	Rewards.card(self, "Patrol", g, {"save": s, "pic": load("res://icons/patrol.png")})

# ------------------------------------------------------------------ the header: the drone over the planet
class Header extends Control:
	var planet := "hive"
	var t := 0.0
	var _stars: Texture2D
	var _ground: Texture2D
	var _glow: Texture2D
	const HORIZON := 0.30     # where the ground starts on Luna's planet picture (share of its height)
	const GROUND_AT := 0.56   # where the horizon sits in the header (share of its height)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		HomeProp.load_drone()
		for pair in [["_stars", "res://skies/%s_stars.webp" % planet], ["_ground", "res://skies/%s_planet.webp" % planet]]:
			if ResourceLoader.exists(String(pair[1])):
				set(String(pair[0]), load(String(pair[1])))
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 64
		gt.height = 64
		_glow = gt
		var mo := UIKit.mo()
		if mo != null:
			UIStates.idle(self, func(dt: float) -> void:
				t += dt
				queue_redraw(), func() -> void: queue_redraw())

	static func _round(r: Rect2, rad: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var corners := [[r.position + Vector2(rad, rad), PI], [Vector2(r.end.x - rad, r.position.y + rad), PI * 1.5],
			[r.end - Vector2(rad, rad), 0.0], [Vector2(r.position.x + rad, r.end.y - rad), PI * 0.5]]
		for c in corners:
			for i in 7:
				var a: float = float(c[1]) + PI * 0.5 * float(i) / 6.0
				pts.append(Vector2(c[0]) + Vector2(cos(a), sin(a)) * rad)
		return pts

	# a picture laid over `dst`, cut to the rounded header (its own UVs: what falls outside the picture is clamped)
	func _paint(pts: PackedVector2Array, tex: Texture2D, dst: Rect2, col: Color = Color.WHITE) -> void:
		var uvs := PackedVector2Array()
		for p in pts:
			uvs.append((p - dst.position) / dst.size)
		draw_colored_polygon(pts, col, uvs, tex)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var pts := _round(r, 22.0)
		draw_colored_polygon(pts, Color(0.02, 0.03, 0.07))
		if _stars != null:   # the sky, covering the header
			var ss := _stars.get_size()
			var k := maxf(size.x / ss.x, size.y / ss.y)
			var sd := Rect2((size - ss * k) * 0.5 + Vector2(sin(t * 0.05) * 6.0, 0.0), ss * k)
			_paint(pts, _stars, sd)
		if _ground != null:   # the planet's ground below the drone, sliding very slowly (it flies over it)
			var gs := _ground.get_size()
			var w := size.x * 1.12
			var h := w * gs.y / gs.x
			var gd := Rect2(Vector2((size.x - w) * 0.5 + sin(t * 0.12) * size.x * 0.03, size.y * GROUND_AT - h * HORIZON), Vector2(w, h))
			_paint(pts, _ground, gd)
		# the drone: a soft light under it, bobbing gently
		var dw := minf(size.x * 0.3, 132.0)
		var c := Vector2(size.x * 0.5, size.y * 0.36 + sin(t * 1.6) * 5.0)
		var gl := dw * 1.5
		draw_texture_rect(_glow, Rect2(c - Vector2(gl, gl * 0.7) * 0.5, Vector2(gl, gl * 0.7)), false, Color(0.4, 0.9, 1.0, 0.22))
		HomeProp.draw_drone(self, c, dw, t)
		pts.append(pts[0])
		draw_polyline(pts, Color(1, 1, 1, 0.08), 1.0, true)

# ------------------------------------------------------------------ the store bar: 3 h full speed, 3 h half, 6 h a quarter
class StoreBar extends Control:
	var stored := 0.0
	var shown := 0.0:
		set(v):
			shown = v
			queue_redraw()
	const GAP := 4.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	# [start, end, speed] of each part
	static func parts() -> Array:
		return [[0.0, Patrol.FULL_S, 1.0], [Patrol.FULL_S, Patrol.HALF_S, 0.5], [Patrol.HALF_S, Patrol.CAP_S, 0.25]]

	func _draw() -> void:
		var full := stored >= Patrol.CAP_S - 1.0
		var room := size.x - GAP * 2.0
		var x := 0.0
		var h := size.y
		var i := 0
		for seg in parts():
			var a := float(seg[0])
			var b := float(seg[1])
			var w := room * (b - a) / Patrol.CAP_S
			var rr := Rect2(x, 0.0, w, h)
			draw_style_box(UIKit.pill(Color(0.075, 0.115, 0.19), 6, Vector2.ZERO), rr)
			var f := clampf((shown - a) / (b - a), 0.0, 1.0)
			if f > 0.0:
				var col: Color = UIKit.GOLD if full else UIKit.CYAN.lerp(Color(0.16, 0.42, 0.62), float(i) * 0.4)
				draw_style_box(UIKit.pill(col, 6, Vector2.ZERO), Rect2(x, 0.0, maxf(w * f, minf(12.0, w)), h))
			# the speed as chevrons (3, 2, 1): why the loot slows, without words
			var n := 3 - i
			var cy := h * 0.5
			var cx := x + w * 0.5 - (n - 1) * 3.5
			var ink := Color(0.02, 0.05, 0.1, 0.55) if f >= 0.5 else Color(1, 1, 1, 0.22)
			for j in n:
				var px := cx + j * 7.0
				draw_polyline(PackedVector2Array([Vector2(px - 2.0, cy - 4.0), Vector2(px + 2.0, cy), Vector2(px - 2.0, cy + 4.0)]), ink, 1.6, true)
			x += w + GAP
			i += 1
