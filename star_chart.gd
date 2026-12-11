extends Control
# THE STAR CHART page (Talents; 2026-11-25, Rudy: "the constellation upgrades need a major
# overhaul"). One constellation at a time fills the screen: the artist's sky picture, its ten
# stars on the figure, joined in order by lines of light. Top to bottom:
#   1. Back  ·  STAR CHART  ·  your coins and n / 40
#   2. one slim line: the next power card and how many stars to go (a tap opens All bonuses)
#   3. four tabs, one a constellation: its name, n/10, a red dot when its next star can be charted
#   4. THE FIGURE: tap a star to read it; no words on the stars, a small stat icon under each
#   5. the detail card of the star picked (the next one when the page opens)
#   6. ONE gold button: it charts the next star of the constellation shown; "All bonuses" under it
# The rules live in talents.gd; this file only shows them. Opened as its own scene:
#   get_tree().change_scene_to_file("res://star_chart.tscn")
# Root meta "star_tab" (0..3) opens it on that constellation; the page keeps it up to date.
# ART it picks up by name once it is delivered (LUNA-BRIEF-star-chart.md, art_src/starchart/
# starchart_*.webp; a cutter only has to resize and rename, nothing needs keying):
#   starchart_sky_<id>.webp  -> talents/sky_<id>.png   (id rifle / dome / watcher / hive; else the old nebula_<n>.png)
#   starchart_star_dim|lit|next.webp -> talents/star_dim|lit|next.png   (else the old node_*)
#   starchart_cap_dim|lit|next.webp  -> talents/cap_dim|lit|next.png    (else the old system_*)
#   starchart_glint.webp     -> talents/glint.png      (else a streak of light drawn in code)
# The new star pictures are white light on black: they are drawn on the additive layer and tinted.

const SHORT := UIKit.RED   # a price you cannot pay reads red, everywhere
const TAB_NAMES := {"rifle": "Rifle", "dome": "Dome", "watcher": "Watcher", "hive": "Hive Mother"}

var d := {}
var _tab := 0             # the constellation shown: an index into Talents.ORDER
var _sel := 1             # the star picked, 1..10
var _col: VBoxContainer
var _coins_l: Label
var _count_l: Label
var _card_pic: TextureRect
var _card_box: HBoxContainer
var _tabs_at: MarginContainer
var _view: ChartView
var _d_head: Label
var _d_tag: Label
var _d_icon: TextureRect
var _d_big: Label
var _d_state: HBoxContainer
var _d_sofar: Label
var _buy: Button
var _buy_at: VBoxContainer   # the slot the gold button sits in (rebuilt with its price: _paint_buy)
var _pending := {}        # a star was charted and its light is still on the way: {track, i, total}
var _moments: Array = []  # full-screen moments waiting their turn (a constellation complete, a new card)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)
	d = Progress.read()
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)   # the house margins (size check 2026-12-03: was 12)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	# clear of the phone's swipe-home strip ("All bonuses" sat on it)
	root.add_theme_constant_override("margin_bottom", 16 + int(NavDock.gesture_inset(get_viewport())))
	add_child(root)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 8)
	root.add_child(_col)
	_build_top()
	_build_card_line()
	_tabs_at = MarginContainer.new()
	_col.add_child(_tabs_at)
	_view = ChartView.new()
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_view.custom_minimum_size = Vector2(0, 280)
	_view.picked.connect(_on_pick)
	_view.landed.connect(_land)
	_col.add_child(_view)
	_build_detail()
	_build_foot()
	_tab = clampi(int(get_tree().root.get_meta("star_tab", _first_open())), 0, Talents.ORDER.size() - 1)
	_sel = _next_star()
	_paint_all()
	UIKit.enter(self)

# ------------------------------------------------------------------ helpers

func _track() -> String:
	return String(Talents.ORDER[_tab])

# the first constellation that still has a star to chart (the page opens on it)
func _first_open() -> int:
	for i in Talents.ORDER.size():
		if Talents.have(d, String(Talents.ORDER[i])) < Talents.TRACK_SIZE:
			return i
	return 0

# the star the detail card opens on: the next one to chart (the capstone when all ten are)
func _next_star() -> int:
	return mini(Talents.have(d, _track()) + 1, Talents.TRACK_SIZE)

func _mat_icon(k: String) -> Texture2D:
	return Parts.icon(k) if Parts.KINDS.has(k) else Materials.icon(k)

# a one-line label steps its font down until its text fits the room it has
static func _fit(l: Label, base: int, min_px: int) -> void:
	var px := base
	if l.size.x > 0.0:
		var f := l.get_theme_font("font")
		while px > min_px and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > l.size.x:
			px -= 1
	if px != l.get_theme_font_size("font_size"):
		l.add_theme_font_size_override("font_size", px)

# a number that just changed gives a small jump
func _punch(c: Control) -> void:
	if c == null or not is_instance_valid(c) or not c.is_inside_tree():
		return
	var tw := c.create_tween()
	tw.tween_callback(func():   # (a frame on, when the label has its size)
		c.pivot_offset = c.size * 0.5
		c.scale = Vector2(1.35, 1.35))
	tw.tween_property(c, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ building the page (once)

func _build_top() -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE   # the house Back, 76 x 44 (size check 2026-12-03: was 70 x 32)
	back.pressed.connect(_go_back)
	top.add_child(back)
	var ttl := UIKit.screen_title("STAR CHART")
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(ttl)
	var wal := UIKit.iconed(UIKit.ic("ic_coin"), "", 13, UIKit.TEXT, 18.0)
	wal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_coins_l = wal.get_child(wal.get_child_count() - 1)
	top.add_child(wal)
	_count_l = UIKit.title("", 18, UIKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_count_l.custom_minimum_size = Vector2(68, 0)
	_count_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_count_l)
	_col.add_child(top)

# the slim line: the next power card and how many stars to go
func _build_card_line() -> void:
	var line := Button.new()
	line.custom_minimum_size = Vector2(0, 32)
	TouchPad.pad(line)   # (the slim line answers 50 tall: REVIEW-fuelcap.md)
	var sb := UIKit.pill(Color(UIKit.CARD, 0.78), 14, Vector2(10, 4))
	for st in ["normal", "hover", "disabled"]:
		line.add_theme_stylebox_override(st, sb)
	line.add_theme_stylebox_override("pressed", UIKit.pill(Color(UIKit.CARD_HI, 0.9), 14, Vector2(10, 4)))
	line.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10.0
	h.offset_right = -10.0
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_pic = TextureRect.new()
	_card_pic.custom_minimum_size = Vector2(22, 22)
	_card_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card_pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_card_pic)
	_card_box = HBoxContainer.new()
	_card_box.add_theme_constant_override("separation", 6)
	_card_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_card_box)
	var more := UIKit.label("›", 14, UIKit.SOFT)
	more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(more)
	line.add_child(h)
	line.pressed.connect(_bonus_sheet)
	UIKit.press_fx(line)
	_col.add_child(line)

func _build_detail() -> void:
	var card := UIKit.panel(20)
	card.custom_minimum_size = Vector2(0, 112)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	card.add_child(v)
	var h1 := HBoxContainer.new()
	h1.add_theme_constant_override("separation", 8)
	_d_head = UIKit.label("", 12, UIKit.SOFT)
	_d_head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h1.add_child(_d_head)
	_d_tag = UIKit.title("", 11, UIKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	h1.add_child(_d_tag)
	v.add_child(h1)
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 8)
	_d_icon = TextureRect.new()
	_d_icon.custom_minimum_size = Vector2(26, 26)
	_d_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_d_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_d_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h2.add_child(_d_icon)
	_d_big = UIKit.title("", 22, UIKit.TEXT)
	_d_big.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_d_big.clip_text = true
	_d_big.resized.connect(func(): _fit(_d_big, 22, 15))
	h2.add_child(_d_big)
	v.add_child(h2)
	_d_state = HBoxContainer.new()
	_d_state.add_theme_constant_override("separation", 12)
	_d_state.custom_minimum_size = Vector2(0, 22)
	v.add_child(_d_state)
	_d_sofar = UIKit.label("", 11, UIKit.SOFT)
	_d_sofar.clip_text = true
	_d_sofar.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_d_sofar.resized.connect(func(): _fit(_d_sofar, 12, 10))
	v.add_child(_d_sofar)
	_col.add_child(card)

func _build_foot() -> void:
	# THE ONE PRICE PATTERN (tab_kit.gd "price"; w1_prep, audit finding 1): the gain is the card's big line, the parts sit
	# as pills on the card, and the gold button reads CHART + the coin + the number (it read "CHART · 4320 coins" in
	# words, with the price a second time in a "Price" row). _paint_buy puts the button in this slot.
	_buy_at = VBoxContainer.new()
	_buy_at.name = "BuyAt"
	_buy_at.custom_minimum_size = Vector2(0, TabKit.PRICE_BTN_H)
	_col.add_child(_buy_at)
	var all := Button.new()
	all.text = "All bonuses  ›"
	all.custom_minimum_size = Vector2(0, 44)   # a finger-sized line (size check 2026-12-03: was 28)
	TouchPad.pad(all)   # (and 50 tall to the touch: REVIEW-fuelcap.md)
	all.add_theme_font_size_override("font_size", 13)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		all.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	all.add_theme_color_override("font_color", UIKit.SOFT)
	all.add_theme_color_override("font_hover_color", UIKit.TEXT)
	all.add_theme_color_override("font_pressed_color", UIKit.TEXT)
	all.pressed.connect(_bonus_sheet)
	UIKit.press_fx(all)
	_col.add_child(all)

# ------------------------------------------------------------------ painting (every change)

# `tick` = a star has just landed: the counters that moved give a small jump
func _paint_all(tick: bool = false) -> void:
	_paint_top(tick)
	_paint_card_line()
	_paint_tabs(tick)
	_view.show_track(_track(), Talents.have(d, _track()), _sel)
	_paint_detail()
	_paint_buy()

func _paint_top(tick: bool = false) -> void:
	_coins_l.text = UIKit.num(int(d.get("coins", 0)))
	_count_l.text = "%d / %d" % [Talents.count(d), Talents.SIZE]
	if tick:
		_punch(_count_l)

func _paint_card_line() -> void:
	for c in _card_box.get_children():
		_card_box.remove_child(c)
		c.queue_free()
	var nc := Talents.next_card(d)
	if nc.is_empty():
		_card_pic.texture = HeroCards.pic(String(Talents.CARD_AT[Talents.SIZE]))
		_card_box.add_child(UIKit.label("All four cards unlocked", 12, UIKit.GOLD))
		return
	var id := String(nc.id)
	_card_pic.texture = HeroCards.pic(id)
	_card_box.add_child(UIKit.label("Next card:", 12, UIKit.SOFT))
	_card_box.add_child(UIKit.label(String(Cards.CARDS[id].name), 12, UIKit.TEXT))
	_card_box.add_child(UIKit.label("·", 12, UIKit.SOFT))
	var left := int(nc.left)
	_card_box.add_child(UIKit.label("%d more star%s" % [left, "" if left == 1 else "s"], 12, UIKit.GOLD))

func _paint_tabs(tick: bool = false) -> void:
	for c in _tabs_at.get_children():
		_tabs_at.remove_child(c)
		c.queue_free()
	var names: Array = []
	var dots: Array = []
	for id in Talents.ORDER:
		names.append("")
		# (w1_prep, audit finding 9: all four tabs wore a red dot whenever he had the coins: a dot that is always on says
		# nothing. "You can afford it" is told by the gold button being lit. A dot marks only something NEW: the very
		# first star of a chart never used, and then ONE tab, the one the page opens on.)
		dots.append(Talents.ready_dot(d) and String(id) == Talents.open_track(d))
	var row := UIKit.sub_tabs(names, _tab, _on_tab, dots)
	var ticked: Label = null
	for i in row.get_child_count():
		var b: Button = row.get_child(i)
		var id := String(Talents.ORDER[i])
		var on: bool = i == _tab
		var n := Talents.have(d, id)
		var tcol: Color = Talents.TRACKS[id].col
		b.custom_minimum_size = Vector2(0, 48)
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_top = 3.0
		v.offset_bottom = -9.0
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", -2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(UIKit.label(String(TAB_NAMES[id]), 11, UIKit.TEXT if on else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		var cl := UIKit.title("%d/%d" % [n, Talents.TRACK_SIZE], 13, tcol if on else Color(tcol.lerp(UIKit.SOFT, 0.45), 0.9), HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(cl)
		b.add_child(v)
		# how far the constellation is, as a thin bar in its colour along the tab's foot
		var share: float = float(n) / float(Talents.TRACK_SIZE)
		b.draw.connect(func():
			var w: float = b.size.x - 28.0
			var y: float = b.size.y - 8.0
			b.draw_rect(Rect2(14.0, y, w, 3.0), Color(1, 1, 1, 0.08))
			if share > 0.0:
				b.draw_rect(Rect2(14.0, y, w * share, 3.0), Color(tcol, 1.0 if on else 0.55)))
		var dot := b.get_node_or_null("Dot")
		if dot:
			b.move_child(dot, -1)   # the red dot stays on top of the name
		if tick and on:
			ticked = cl
	_tabs_at.add_child(row)
	_punch(ticked)

func _paint_detail() -> void:
	var id := _track()
	var tr: Dictionary = Talents.TRACKS[id]
	var tcol: Color = tr.col
	var have := Talents.have(d, id)
	var s := Talents.star(id, _sel)
	_d_head.text = "Star %d  ·  %s" % [_sel, String(tr.name)]
	_d_tag.text = "CAPSTONE" if bool(s.capstone) else ""
	_d_icon.texture = UIKit.ic(String(s.icon))
	_d_big.text = Talents.star_text(id, _sel)
	_fit(_d_big, 22, 15)
	for c in _d_state.get_children():
		_d_state.remove_child(c)
		c.queue_free()
	if _sel <= have:
		_d_state.add_child(UIKit.label("Charted", 13, tcol.lerp(Color.WHITE, 0.25)))
	elif _sel > have + 1:
		_d_state.add_child(UIKit.label("Chart the stars before it first", 13, UIKit.SOFT))
	else:
		var k := Talents.next_k(d)
		var why := Talents.blocked_by(d, id)
		if why == "level":
			_d_state.add_child(UIKit.locked_chip(UIKit.need_pilot(Talents.door(k))))   # (w2_polish 3: the one locked state; it read "Opens at pilot Lv.N" in gold)
		else:
			var c := Talents.cost(k)
			var mats := {}
			for mk in Parts.all_order():   # (the page's own order: cores, essences, coils)
				if c.mats.has(mk):
					mats[mk] = int(c.mats[mk])
			if mats.is_empty():   # coins only: the price is on the gold button, once
				_d_state.add_child(UIKit.label("Next star", 13, tcol.lerp(Color.WHITE, 0.25)))
			else:   # the parts it asks for besides coins: a pill each (a tick when met, red have/need when short; a tap: where to find it)
				var pills := TabKit.price_pills(d, mats, DevTools.on)
				pills.alignment = BoxContainer.ALIGNMENT_BEGIN
				_d_state.add_child(pills)
	var sofar := Talents.totals_text(d, id)
	_d_sofar.text = ("So far: " + sofar) if sofar != "" else "Nothing charted in %s yet." % String(tr.name)
	_fit(_d_sofar, 12, 10)

func _paint_buy() -> void:
	var why := Talents.why_not(d, _track())
	var how := Talents.blocked_by(d, _track())
	for c in _buy_at.get_children():
		_buy_at.remove_child(c)
		c.queue_free()
	if how == "" or how == "coins" or how == "mats":   # a price: CHART + coin + number; dark when short, the short thing in red (the number, or its pill on the card)
		_buy = TabKit.price_btn("CHART", int(Talents.cost(Talents.next_k(d)).coins), why != "", how == "coins")
	else:   # no price to show: the one thing in the way ("Pilot Lv.5 first", "Constellation complete")
		_buy = TabKit.price_btn(why.to_upper(), 0, true)
	_buy.name = "ChartGo"
	_buy.pressed.connect(_on_chart)
	_buy_at.add_child(_buy)

# ------------------------------------------------------------------ what the player does

# (w2_polish 1) BACK KEEPS YOUR PLACE: the Star Chart is opened from the Heroes page's rail; Back returns there, on the
# hero that was in view and where the page was left (it was a hard cut to Home, then the Heroes tab from its top), with
# the house's back motion (UIKit.go)
func _go_back() -> void:
	var rt := get_tree().root
	if not rt.has_meta("hub_tab"):
		rt.set_meta("hub_tab", "NavGear")
	if String(rt.get_meta("hub_tab")) == "NavGear":
		UIKit.mark_return(self, "heroes")
	UIKit.go(self, "res://hub.tscn")

# the phone's Back (app_guard.gd): a sheet first (AppGuard), then the same way as the Back button
func phone_back() -> void:
	_go_back()

func _on_tab(i: int) -> void:
	_land()   # a star still on its way arrives before the sky changes
	_tab = clampi(i, 0, Talents.ORDER.size() - 1)
	get_tree().root.set_meta("star_tab", _tab)
	d = Progress.read()
	_sel = _next_star()
	_paint_all()
	_view.fade_in()

func _on_pick(i: int) -> void:
	Sfx.play("tap")
	_sel = clampi(i, 1, Talents.TRACK_SIZE)
	_view.sel = _sel
	_paint_detail()

# CHART: pay, then the light runs along the line to the new star (ChartView.chart); the rest
# of the page follows when it lands (_land). While that light is on its way (a third of a
# second) the button still shows the star just bought, so another press waits for it to land.
func _on_chart() -> void:
	if not _pending.is_empty():
		return
	d = Progress.read()
	var id := _track()
	var err := Talents.buy(d, id)
	if err != "":
		_toast(err)
		_paint_all()
		return
	Progress.write(d)
	Progress.bump("upgrades")
	d = Progress.read()
	var i := Talents.have(d, id)
	_pending = {"track": id, "i": i, "total": Talents.count(d)}
	_coins_l.text = UIKit.num(int(d.get("coins", 0)))   # the coins go at once; the rest when the light lands
	_view.chart(i)

# the light has reached its star: it flashes (ChartView), the detail card moves on to the next
# star, the counters tick, and a completed constellation or a new card gets the whole screen
func _land() -> void:
	if _pending.is_empty():
		return
	var p := _pending
	_pending = {}
	Sfx.play("upgrade")
	var id := String(p.track)
	var i := int(p.i)
	if _track() == id:
		_sel = mini(i + 1, Talents.TRACK_SIZE)
	_paint_all(true)
	if i >= Talents.TRACK_SIZE:
		var tr: Dictionary = Talents.TRACKS[id]
		_moments.append({"title": String(tr.name), "chip": "CONSTELLATION COMPLETE", "col": tr.col, "tex": _view.capstone_picture(),
			"text": "All ten stars are charted, for every hero.\n%s" % Talents.totals_text(d, id).replace("  ·  ", "\n")})
	var card := String(Talents.CARD_AT.get(int(p.total), ""))
	if card != "":
		_moments.append({"title": String(Cards.CARDS[card].name), "chip": "NEW POWER CARD", "col": HeroCards.color_of(card), "tex": HeroCards.pic(card),
			"text": "%d stars charted. This card can now come up in your fights.\n%s" % [int(p.total), String(Cards.CARDS[card].desc)]})
	if not _moments.is_empty():
		create_tween().tween_callback(_next_moment).set_delay(0.7)   # after the flash and the ring

func _next_moment() -> void:
	if _moments.is_empty() or not is_inside_tree() or is_queued_for_deletion() or has_node("Moment"):
		return
	var layer := Moment.show(self, _moments.pop_front())
	layer.tree_exited.connect(func():
		if is_inside_tree() and not is_queued_for_deletion():
			_next_moment.call_deferred())

# ------------------------------------------------------------------ "All bonuses"

# a bottom sheet, built the house way: a full-screen layer whose FIRST child is the dim button
# that closes it (so the Android back button closes it too: AppGuard.close_top_sheet)
func _sheet(title_text: String, sub: String = "") -> Array:
	# (menu pass 2026-12-02: the house sheet frame, UIKit.sheet_frame, as every pop-up: lit surface, handle,
	# the dim with its own screen copy, a body that scrolls on a short phone; Back closes it through the dim)
	var fr := UIKit.sheet_frame(self)
	var layer: Control = fr.layer
	layer.name = "Sheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 8)
	var head := HBoxContainer.new()
	var tl := UIKit.title(title_text, 22, UIKit.TEXT)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tl)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(x)   # Close pinned at the foot, as on every house sheet
	v.add_child(head)
	if sub != "":
		var sl := UIKit.label(sub, 12, UIKit.SOFT)
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(sl)
	return [layer, v]

func _group_head(text: String, count: String, col: Color) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var bar := ColorRect.new()
	bar.color = col
	bar.custom_minimum_size = Vector2(3, 14)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(bar)
	var t := UIKit.title(text, 14, col.lerp(Color.WHITE, 0.3))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(UIKit.label(count, 12, UIKit.SOFT))
	return h

# every stat's total from all four constellations, then the four power cards
func _bonus_sheet() -> void:
	d = Progress.read()
	var made := _sheet("All bonuses", "Where %s's power comes from. Stars count for every hero." % String(Heroes.ROSTER[Heroes.selected(Heroes.read(d))].name))
	var v: VBoxContainer = made[1]
	var sc := KineticScroll.new()
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 5)
	sc.set_content(inner)
	v.add_child(sc)
	inner.add_child(TabKit.ledger_view(d))   # (w2_polish 5: every source in one place, then the chart's own lines)
	var tot := Talents.totals(d)
	for id in Talents.ORDER:
		var tr: Dictionary = Talents.TRACKS[id]
		var tcol: Color = tr.col
		var mine: Array = Array(tr.stars) + [String(tr.cap.stat)]
		inner.add_child(_group_head(String(tr.name).to_upper(), "%d / %d" % [Talents.have(d, String(id)), Talents.TRACK_SIZE], tcol))
		for stat in Talents.STAT_ORDER:
			if not mine.has(stat):
				continue
			var got: bool = tot.has(stat)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var nm := UIKit.iconed(UIKit.ic(String(Talents.STATS[stat].icon)), String(Talents.STATS[stat].name), 13, UIKit.TEXT if got else UIKit.SOFT, 18.0)
			nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if not got:
				nm.get_child(0).modulate = Color(1, 1, 1, 0.45)
			row.add_child(nm)
			row.add_child(UIKit.title(Talents.value_text(stat, float(tot[stat])) if got else "–", 14, tcol.lerp(Color.WHITE, 0.3) if got else UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT))
			var pad := MarginContainer.new()
			pad.add_theme_constant_override("margin_left", 11)
			pad.add_child(row)
			inner.add_child(pad)
	var total := Talents.count(d)
	inner.add_child(_group_head("POWER CARDS", "%d / %d" % [Talents.cards(d).size(), Talents.CARD_AT.size()], UIKit.GOLD))
	var ats: Array = Talents.CARD_AT.keys()
	ats.sort()
	for at in ats:
		var cid := String(Talents.CARD_AT[at])
		var open: bool = total >= int(at)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var pic := TextureRect.new()
		pic.texture = HeroCards.pic(cid)
		pic.custom_minimum_size = Vector2(26, 26)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pic.modulate = Color(1, 1, 1, 1.0 if open else 0.4)
		row.add_child(pic)
		var nv := VBoxContainer.new()
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nv.add_theme_constant_override("separation", -1)
		nv.add_child(UIKit.label(String(Cards.CARDS[cid].name), 13, UIKit.TEXT if open else UIKit.SOFT))
		var ds := UIKit.label(String(Cards.CARDS[cid].desc), 11, UIKit.SOFT)
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nv.add_child(ds)
		row.add_child(nv)
		var st: Control = UIKit.label("Unlocked", 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT) if open else UIKit.locked_chip("Chart %d stars" % int(at))   # (w2_polish 3: the one locked state)
		st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(st)
		var pad := MarginContainer.new()
		pad.add_theme_constant_override("margin_left", 11)
		pad.add_child(row)
		inner.add_child(pad)
	var fit := func():
		if is_instance_valid(sc):
			sc.custom_minimum_size.y = minf(inner.get_combined_minimum_size().y, maxf(size.y - 230.0, 200.0))
	inner.minimum_size_changed.connect(fit)
	fit.call()

func _toast(text: String) -> void:
	var l := UIKit.label(text, 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(0.02, 0.04, 0.09, 0.95), 16, Vector2(16, 10)))
	p.add_child(l)
	p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -40.0
	p.custom_minimum_size = Vector2(300, 0)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)

# ------------------------------------------------------------------ capture hooks (tools/dev/capture.gd CAP_CALL)

func _dbg_tab(i = 0) -> void:
	_on_tab(int(i))

func _dbg_pick(i = 1) -> void:
	_on_pick(int(i))

func _dbg_all() -> void:
	_bonus_sheet()

# chart the next star of the constellation shown, topping the test save up with whatever the
# price asks for, so the animation (and a completion moment) can be captured
func _dbg_chart() -> void:
	d = Progress.read()
	var k := Talents.next_k(d)
	if k <= Talents.SIZE:
		var c := Talents.cost(k)
		d["coins"] = maxi(int(d.get("coins", 0)), int(c.coins))
		d["pilot_xp"] = maxi(int(d.get("pilot_xp", 0)), Turrets.xp_for_level(Talents.door(k)))
		for mk in c.mats:
			if int(Parts.read(d).get(mk, 0)) < int(c.mats[mk]):
				Parts.add(d, String(mk), int(c.mats[mk]) - int(Parts.read(d).get(mk, 0)))
		Progress.write(d)
	_on_chart()

# ====================================================================== THE FIGURE
# One constellation: the sky picture, the ten stars on its figure, the lines between them.
# Three layers: this node (the card, the picture, the twinkling dots, the lines and stars not
# yet charted), _glow (ADDITIVE: the picture again as coloured light, the charted lines, the
# glints, the charted stars and the next one, the flash and ring of a star being charted) and
# _top (the stat icons, the ring round the star picked). Tap targets sit over the stars.
class ChartView extends Control:
	signal picked(i: int)
	signal landed

	# the ten stars of each figure as shares of the sky picture's box, in charting order (the
	# tables of the old Star Map, gear.gd StarMap.SHAPES: the artist's figures pass through them).
	# Index = Talents.TRACKS[id].sky: 0 the rifle, 1 the watcher, 2 the hive mother, 3 the dome.
	const SHAPES := [
		[Vector2(0.10, 0.80), Vector2(0.20, 0.72), Vector2(0.25, 0.88), Vector2(0.31, 0.67), Vector2(0.42, 0.61), Vector2(0.52, 0.56), Vector2(0.63, 0.50), Vector2(0.74, 0.44), Vector2(0.84, 0.38), Vector2(0.92, 0.28)],
		[Vector2(0.30, 0.88), Vector2(0.50, 0.93), Vector2(0.70, 0.88), Vector2(0.53, 0.76), Vector2(0.50, 0.62), Vector2(0.38, 0.52), Vector2(0.62, 0.52), Vector2(0.46, 0.38), Vector2(0.60, 0.26), Vector2(0.70, 0.12)],
		[Vector2(0.50, 0.92), Vector2(0.50, 0.76), Vector2(0.34, 0.66), Vector2(0.12, 0.54), Vector2(0.38, 0.54), Vector2(0.62, 0.54), Vector2(0.88, 0.54), Vector2(0.66, 0.66), Vector2(0.50, 0.42), Vector2(0.50, 0.22)],
		[Vector2(0.08, 0.84), Vector2(0.27, 0.86), Vector2(0.46, 0.86), Vector2(0.65, 0.86), Vector2(0.86, 0.84), Vector2(0.82, 0.62), Vector2(0.70, 0.42), Vector2(0.50, 0.32), Vector2(0.28, 0.42), Vector2(0.50, 0.12)],
	]
	const RUN_T := 0.35     # the charting light's run from the star before to the new one
	const FX_T := 1.15      # the run, then the flash and the ring
	const EDGE := 0.07      # the sky picture fades out over this share of its box at every edge
	const RADIUS := 20.0    # the card's corners
	const N := 10

	var track := ""
	var have := 0
	var sel := 1
	var col := Color.WHITE
	var t := 0.0
	var _fig := Rect2()                       # where the sky picture (and so the figure) sits
	var _tall := 1.25                         # the tallest the picture is drawn: height / width
	var _pts := PackedVector2Array()          # the ten stars, in this node's own pixels
	var _icon_at := PackedVector2Array()      # where each star's stat icon sits
	var _cum := PackedFloat32Array()          # the path's length from star 1 to each star
	var _dots: Array = []
	var _tex := {}                            # dim, lit, next, cap_dim, cap_lit, cap_next, glint
	var _dim_light := false                   # the small unlit star is the new picture (light on black)
	var _cap_white := false                   # the capstone pictures are the new ones (white light on black): tint them
	var _cap_lit_by := {}                     # the old gold capstone, relit per constellation colour
	var _mips := {}
	var _icons: Array = []
	var _sky: Texture2D
	var _bg: StyleBoxFlat
	var _glow: Control
	var _top: Control
	var _hits: Array = []
	var _name_l: Label
	var _theme_l: Label
	var _theme_p: PanelContainer
	var _lore_l: Label
	var _title_box: VBoxContainer
	var _name_rect := Rect2()                 # the corner the name takes, and the lore under it:
	var _lore_rect := Rect2()                 # stars and their icons keep out of both
	var _sky_gain := 0.9                      # how strongly the picture is drawn again as coloured light
	var _fx_i := 0            # the star being charted right now (0 = none)
	var _fx_t := 0.0
	var _fx_from := Vector2.ZERO
	var _fx_landed := true
	var _frame := 0

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_PASS
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in 130:
			_dots.append({"u": Vector2(rng.randf(), rng.randf()), "r": rng.randf_range(0.5, 1.5), "ph": rng.randf() * TAU, "sp": rng.randf_range(0.8, 2.2)})
		_tex["dim"] = _pick_tex(["star_dim", "node_dim"])
		_tex["lit"] = _pick_tex(["star_lit", "node_lit"])
		_tex["next"] = _pick_tex(["star_next", "node_next"])
		_dim_light = ResourceLoader.exists("res://talents/star_dim.png")
		_cap_white = ResourceLoader.exists("res://talents/cap_lit.png")
		_tex["cap_dim"] = _pick_tex(["cap_dim", "system_dim"])
		_tex["cap_lit"] = _pick_tex(["cap_lit", "system_lit"])
		_tex["cap_next"] = _pick_tex(["cap_next", "system_next"])
		_tex["glint"] = _pick_tex(["glint"])
		_glow = Control.new()
		_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
		_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow.material = add
		_glow.draw.connect(_draw_glow)
		add_child(_glow)
		_top = Control.new()
		_top.set_anchors_preset(Control.PRESET_FULL_RECT)
		_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_top.draw.connect(_draw_top)
		add_child(_top)
		# the constellation's name, its theme and its one line of lore, top left (no star sits there)
		_title_box = VBoxContainer.new()
		_title_box.position = Vector2(14, 10)
		_title_box.add_theme_constant_override("separation", 1)
		_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nh := HBoxContainer.new()
		nh.add_theme_constant_override("separation", 8)
		nh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_name_l = UIKit.title("", 16, Color.WHITE)
		nh.add_child(_name_l)
		_theme_p = PanelContainer.new()
		_theme_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_theme_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_theme_l = UIKit.label("", 11, UIKit.TEXT)
		_theme_p.add_child(_theme_l)
		nh.add_child(_theme_p)
		_title_box.add_child(nh)
		_lore_l = UIKit.label("", 11, UIKit.SOFT)
		_lore_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lore_l.custom_minimum_size = Vector2(178, 0)
		_lore_l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_title_box.add_child(_lore_l)
		add_child(_title_box)
		for i in N:
			var b := Button.new()
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			b.focus_mode = Control.FOCUS_NONE
			var k: int = i + 1
			b.pressed.connect(func(): picked.emit(k))
			TouchPad.pad(b)   # (each star answers over 50 x 50; the nearer star wins between two: REVIEW-fuelcap.md)
			add_child(b)
			_hits.append(b)
		resized.connect(_layout)

	func _pick_tex(names: Array) -> Texture2D:
		for n in names:
			var p := "res://talents/%s.png" % String(n)
			if ResourceLoader.exists(p):
				return _mip(load(p))
		return null

	# small pictures drawn far under their size shimmer without mipmaps: give them some
	func _mip(tex: Texture2D) -> Texture2D:
		if tex == null:
			return null
		var key := tex.resource_path
		if key != "" and _mips.has(key):
			return _mips[key]
		var img := tex.get_image()
		if img == null:
			return tex
		if img.is_compressed():
			img.decompress()
		img.generate_mipmaps()
		var out: Texture2D = ImageTexture.create_from_image(img)
		if key != "":
			_mips[key] = out
		return out

	# the artist's gold capstone, relit in a constellation's colour (her shading, another light)
	func _relit(tex: Texture2D, c: Color) -> Texture2D:
		if tex == null:
			return null
		var img := tex.get_image()
		if img == null:
			return tex
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var p := img.get_pixel(x, y)
				var l := minf(p.get_luminance() * 1.3, 1.0)
				var q := c.lerp(Color.WHITE, l * l * 0.5)
				img.set_pixel(x, y, Color(q.r * l, q.g * l, q.b * l, p.a))
		img.generate_mipmaps()
		return ImageTexture.create_from_image(img)

	func _cap_lit_tex() -> Texture2D:
		if _cap_white:
			return _tex["cap_lit"]
		if not _cap_lit_by.has(track):
			_cap_lit_by[track] = _relit(_tex["cap_lit"], col)
		return _cap_lit_by[track]

	# the capstone as a picture for the full-screen moment: its light keyed off the black
	func capstone_picture() -> Texture2D:
		var src := _cap_lit_tex()
		if src == null:
			return null
		var img := src.get_image()
		if img == null:
			return src
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var p := img.get_pixel(x, y)
				var m := maxf(p.r, maxf(p.g, p.b))
				if m > 0.004:
					img.set_pixel(x, y, Color(p.r / m, p.g / m, p.b / m, minf(m * 1.35, 1.0) * p.a))
				else:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		return ImageTexture.create_from_image(img)

	# show a constellation: `n` stars charted, star `picked_i` picked
	func show_track(id: String, n: int, picked_i: int) -> void:
		var changed := id != track
		track = id
		have = n
		sel = clampi(picked_i, 1, N)
		if not changed:
			return
		_fx_i = 0
		var tr: Dictionary = Talents.TRACKS[id]
		col = tr.col
		var own := "res://talents/sky_%s.png" % id
		if ResourceLoader.exists(own):   # the new square skies (LUNA-BRIEF-star-chart.md)
			_sky = load(own)
			_tall = 1.15
			_sky_gain = 0.3
		else:   # the old ones: mostly clear, a cloud in one corner (two of them fainter than the others)
			var old := "res://talents/nebula_%d.png" % int(tr.sky)
			_sky = load(old) if ResourceLoader.exists(old) else null
			_tall = 1.25
			_sky_gain = float([0.9, 0.9, 1.7, 1.6][clampi(int(tr.sky), 0, 3)])
		_bg = UIKit.box(Color(0.014 + 0.02 * col.r, 0.017 + 0.02 * col.g, 0.036 + 0.035 * col.b, 0.97), Color(col, 0.2), RADIUS, 1)
		_icons.clear()
		for i in range(1, N + 1):
			_icons.append(_mip(UIKit.ic(String(Talents.star(id, i).icon))))
		_name_l.text = String(tr.name).to_upper()
		_name_l.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.25))
		_theme_l.text = String(tr.theme).to_upper()
		_theme_p.add_theme_stylebox_override("panel", UIKit.pill(Color(col, 0.2), 9, Vector2(7, 0)))
		_lore_l.text = String(tr.lore)
		_layout()

	# a soft arrival when the tab changes
	func fade_in() -> void:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.22)

	# star `i` has just been charted: the light runs to it from the star before (from the gold
	# button below, for the first star), `landed` fires when it arrives, then it flashes
	func chart(i: int) -> void:
		have = i
		_fx_i = clampi(i, 1, N)
		_fx_t = 0.0
		_fx_landed = false
		_fx_from = _pts[_fx_i - 2] if _fx_i >= 2 and _pts.size() == N else Vector2(size.x * 0.5, size.y + 12.0)

	# how many stars are drawn as charted right now (the one being charted is not, until its light lands)
	func _lit() -> int:
		return have - 1 if (_fx_i > 0 and not _fx_landed) else have

	func _process(delta: float) -> void:
		t += delta
		_frame += 1
		if _fx_i > 0:
			_fx_t += delta
			if not _fx_landed and _fx_t >= RUN_T:
				_fx_landed = true
				landed.emit()
			if _fx_t >= FX_T:
				_fx_i = 0
		# battery saver: the sky twinkles a few times a second; the light keeps moving
		if not Perf.lite() or _fx_i > 0 or _frame % 6 == 0:
			queue_redraw()
		if not Perf.lite() or _fx_i > 0 or _frame % 2 == 0:
			_glow.queue_redraw()
			_top.queue_redraw()

	func _layout() -> void:
		if track == "" or size.x <= 0.0 or size.y <= 0.0:
			return
		var fh := minf(size.y, size.x * _tall)
		_fig = Rect2(0.0, (size.y - fh) * 0.5, size.x, fh)
		var shape: Array = SHAPES[int(Talents.TRACKS[track].sky)]
		_pts.clear()
		_cum.clear()
		var run := 0.0
		for i in N:
			var s: Vector2 = shape[i]
			_pts.append(_fig.position + s * _fig.size)
			if i > 0:
				run += _pts[i].distance_to(_pts[i - 1])
			_cum.append(run)
		_place_title()
		_place_icons()
		for i in N:
			var half := 30.0 if i == N - 1 else 23.0
			var rc := Rect2(_pts[i] - Vector2(half, half), Vector2(half, half) * 2.0).merge(Rect2(_icon_at[i] - Vector2(11, 11), Vector2(22, 22)))
			var b: Button = _hits[i]
			b.position = rc.position
			b.size = rc.size
		queue_redraw()

	static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
		var ab := b - a
		var l2 := ab.length_squared()
		if l2 <= 0.0001:
			return p.distance_to(a)
		return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))

	# the name and the line of lore sit top left; the lore runs as wide as the stars leave room
	# for, so it wraps as little as it can
	func _place_title() -> void:
		var f := _lore_l.get_theme_font("font")
		var px := _lore_l.get_theme_font_size("font_size")
		var head_w: float = (_title_box.get_child(0) as Control).get_combined_minimum_size().x
		_name_rect = Rect2(0.0, 0.0, 14.0 + head_w + 8.0, 34.0)
		for w in [300.0, 268.0, 236.0, 204.0, 178.0]:
			var h: float = f.get_multiline_string_size(_lore_l.text, HORIZONTAL_ALIGNMENT_LEFT, w, px).y
			_lore_rect = Rect2(0.0, 30.0, 14.0 + w + 8.0, h + 10.0)
			_lore_l.custom_minimum_size.x = w
			var free := true
			for i in N:
				var keep := 40.0 if i == N - 1 else 30.0
				for rc in [_name_rect, _lore_rect]:
					var near := Vector2(clampf(_pts[i].x, rc.position.x, rc.end.x), clampf(_pts[i].y, rc.position.y, rc.end.y))
					if near.distance_to(_pts[i]) < keep:
						free = false
			if free:
				break
		_title_box.reset_size()

	# each star's stat icon sits UNDER it; where a line, another star or the edge is in the way
	# it moves round the star to the first free side
	func _place_icons() -> void:
		_icon_at.clear()
		for i in N:
			var p := _pts[i]
			var reach := 38.0 if i == N - 1 else 27.0
			var best := p + Vector2(0, reach)
			var best_score := -INF
			var k := 0
			for dir in [Vector2(0, 1), Vector2(0.7071, 0.7071), Vector2(-0.7071, 0.7071), Vector2(1, 0), Vector2(-1, 0), Vector2(0.7071, -0.7071), Vector2(-0.7071, -0.7071), Vector2(0, -1)]:
				var c: Vector2 = p + dir * reach
				var room := 999.0
				for j in N - 1:
					room = minf(room, _seg_dist(c, _pts[j], _pts[j + 1]))
				for j in N:
					if j != i:
						room = minf(room, c.distance_to(_pts[j]) - (32.0 if j == N - 1 else 22.0))
				room = minf(room, minf(minf(c.x, size.x - c.x), minf(c.y, size.y - c.y)) - 2.0)
				if _name_rect.has_point(c) or _lore_rect.has_point(c):
					room = -1.0
				var score := minf(room, 13.0) - 0.6 * k   # enough room is enough: then the spot nearest "under" wins
				if score > best_score:
					best_score = score
					best = c
				k += 1
			_icon_at.append(best)

	func _inside_round(p: Vector2) -> bool:
		var cx := clampf(p.x, RADIUS, size.x - RADIUS)
		var cy := clampf(p.y, RADIUS, size.y - RADIUS)
		return Vector2(p.x - cx, p.y - cy).length() <= RADIUS - 1.5

	# the sky picture over its box, fading to nothing at the edges (so it never shows a cut)
	func _sky_pass(ci: CanvasItem, tint: Color) -> void:
		if _sky == null:
			return
		var stops := [0.0, EDGE, 1.0 - EDGE, 1.0]
		for iy in 3:
			for ix in 3:
				var pts := PackedVector2Array()
				var uvs := PackedVector2Array()
				var cols := PackedColorArray()
				for c in [[ix, iy], [ix + 1, iy], [ix + 1, iy + 1], [ix, iy + 1]]:
					var u := Vector2(float(stops[c[0]]), float(stops[c[1]]))
					pts.append(_fig.position + u * _fig.size)
					uvs.append(u)
					var rim: bool = c[0] == 0 or c[0] == 3 or c[1] == 0 or c[1] == 3
					cols.append(Color(tint.r, tint.g, tint.b, 0.0 if rim else tint.a))
				ci.draw_polygon(pts, cols, uvs, _sky)

	func _pic(ci: CanvasItem, tex: Texture2D, p: Vector2, px: float, tint: Color) -> void:
		if tex != null:
			ci.draw_texture_rect(tex, Rect2(p - Vector2(px, px) * 0.5, Vector2(px, px)), false, tint)

	# a soft round light (for the additive layer)
	func _halo(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void:
		for i in 7:
			var k := float(i) / 6.0
			ci.draw_circle(p, lerpf(r, r * 0.14, k), Color(c.r, c.g, c.b, c.a * 0.17))

	# the point `u` pixels along the figure's lines from star 1, and the way the line runs there
	func _path_at(u: float) -> Array:
		for j in range(1, N):
			if u <= _cum[j] or j == N - 1:
				var a := _pts[j - 1]
				var b := _pts[j]
				var seg := maxf(_cum[j] - _cum[j - 1], 0.001)
				return [a.lerp(b, clampf((u - _cum[j - 1]) / seg, 0.0, 1.0)), (b - a).normalized()]
		return [_pts[0], Vector2.RIGHT]

	# where the line INTO star `i` (2..10) stops: at the star, but short of the capstone's face
	func _line_end(i: int) -> Vector2:
		var p := _pts[i - 1]
		if i < N:
			return p
		return p - (p - _pts[i - 2]).normalized() * 20.0

	# ---- the sky: the card, the picture, the dots, the lines and stars not yet charted
	func _draw() -> void:
		if track == "" or _pts.size() < N:
			return
		draw_style_box(_bg, Rect2(Vector2.ZERO, size))
		_sky_pass(self, Color(1, 1, 1, 0.7 if _tall < 1.2 else 1.0))   # the new skies are a cloud across the whole picture: drawn a little quieter so the unlit stars still show
		for dot in _dots:
			var p: Vector2 = dot.u * size
			if _inside_round(p):
				draw_circle(p, float(dot.r), Color(1, 1, 1, 0.22 + 0.4 * (0.5 + 0.5 * sin(t * float(dot.sp) + float(dot.ph)))))
		var lit := _lit()
		for j in range(maxi(lit, 1), N):
			draw_line(_pts[j - 1], _line_end(j + 1), Color(0.8, 0.87, 1.0, 0.24), 1.0, true)
		for i in range(lit + 2, N + 1):   # (the new pictures are light on black: _draw_glow draws those)
			if i == N and not _cap_white:
				_pic(self, _tex["cap_dim"], _pts[i - 1], 46.0, Color(1, 1, 1, 0.85))
			elif i < N and not _dim_light:
				_pic(self, _tex["dim"], _pts[i - 1], 24.0, Color(1, 1, 1, 0.7))

	# a charted stretch of line: a wide soft light, a narrower one, a bright core
	func _beam(a: Vector2, b: Vector2) -> void:
		_glow.draw_line(a, b, Color(col.r, col.g, col.b, 0.11), 9.0, true)
		_glow.draw_line(a, b, Color(col.r, col.g, col.b, 0.3), 4.0, true)
		var core := col.lerp(Color.WHITE, 0.6)
		_glow.draw_line(a, b, Color(core.r, core.g, core.b, 0.9), 1.6, true)

	# the small bright light that travels the lines: its head at `p`, its tail back along `back`
	func _glint(p: Vector2, tail: Array, k: float, a: float) -> void:
		var hot := col.lerp(Color.WHITE, 0.55)
		if _tex["glint"] != null and tail.size() > 0:
			var dir: Vector2 = (p - (tail[0] as Vector2)).normalized()
			_glow.draw_set_transform(p, dir.angle(), Vector2.ONE)
			_glow.draw_texture_rect(_tex["glint"], Rect2(-46.0 * k, -7.0 * k, 56.0 * k, 14.0 * k), false, Color(hot.r, hot.g, hot.b, a))
			_glow.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		for s in tail.size():
			var f := 1.0 - float(s + 1) / float(tail.size() + 1)
			_glow.draw_circle(tail[s], 2.6 * f * k, Color(hot.r, hot.g, hot.b, 0.55 * f * a))
		_halo(_glow, p, 9.0 * k, Color(col.r, col.g, col.b, 0.9 * a))
		_glow.draw_circle(p, 2.1 * k, Color(1, 1, 1, a))

	# ---- the light (additive)
	func _draw_glow() -> void:
		if track == "" or _pts.size() < N:
			return
		# her picture once more, as light in the constellation's colour (it breathes a little)
		var gain := _sky_gain * (1.0 + 0.09 * sin(t * 0.7))
		while gain > 0.01:
			_sky_pass(_glow, Color(col.r, col.g, col.b, minf(gain, 1.0)))
			gain -= 1.0
		var lit := _lit()
		for j in range(1, lit):
			_beam(_pts[j - 1], _line_end(j + 1))
		var running: bool = _fx_i > 0 and not _fx_landed
		if running:
			# the charting light on its way, the line lighting up behind it
			var k := 1.0 - pow(1.0 - clampf(_fx_t / RUN_T, 0.0, 1.0), 2.0)
			var to := _pts[_fx_i - 1]
			var head := _fx_from.lerp(to, k)
			if _fx_i >= 2:
				_beam(_fx_from, head)
			var back := (_fx_from - to).normalized()
			var tail: Array = []
			for s in 8:
				tail.append(head + back * minf(5.0 * (s + 1), head.distance_to(_fx_from)))
			_glint(head, tail, 1.7, 1.0)
		elif lit >= 2:
			# the glint that travels the charted lines, again and again
			var total := _cum[lit - 1]
			var speed := 150.0
			var u := fmod(t, total / speed + 1.5) * speed
			if u <= total:
				var a := clampf(minf(u, total - u) / 18.0, 0.0, 1.0)
				var tail: Array = []
				for s in 8:
					tail.append(_path_at(maxf(u - 4.5 * (s + 1), 0.0))[0])
				_glint(_path_at(u)[0], tail, 1.3, a)
		for i in range(1, lit + 1):
			var p := _pts[i - 1]
			var tw := 0.5 + 0.5 * sin(t * 2.1 + i * 1.7)
			if i == N:
				_halo(_glow, p, 46.0, Color(col.r, col.g, col.b, 0.34 + 0.12 * tw))
				_pic(_glow, _cap_lit_tex(), p, 68.0 * (1.0 + 0.03 * tw), col.lerp(Color.WHITE, 0.35) if _cap_white else Color.WHITE)
			else:
				var lc := col.lerp(Color.WHITE, 0.35)
				_pic(_glow, _tex["lit"], p, 42.0 * (1.0 + 0.05 * tw), Color(lc.r, lc.g, lc.b, 0.88 + 0.12 * tw))
		for i in range(lit + 2, N + 1):   # stars still ahead, when their pictures are light on black
			if i == N and _cap_white:
				_pic(_glow, _tex["cap_dim"], _pts[i - 1], 50.0, Color(1, 1, 1, 0.65))
			elif i < N and _dim_light:
				_pic(_glow, _tex["dim"], _pts[i - 1], 40.0, Color(1, 1, 1, 1.0))
		if lit < N:
			# the NEXT star pulses gold, and a gold ripple leaves it
			var i := lit + 1
			var p := _pts[i - 1]
			var pulse := 0.5 + 0.5 * sin(t * 3.4)
			var gold := UIKit.GOLD.lerp(Color.WHITE, 0.12)
			if i == N:
				var ct: Color = gold if _cap_white else Color.WHITE
				_pic(_glow, _tex["cap_next"], p, 62.0 * (1.0 + 0.06 * pulse), Color(ct.r, ct.g, ct.b, 0.72 + 0.28 * pulse))
			else:
				_pic(_glow, _tex["next"], p, 40.0 * (1.0 + 0.08 * pulse), Color(gold.r, gold.g, gold.b, 0.72 + 0.28 * pulse))
			var rp := fmod(t, 1.7) / 1.7
			_glow.draw_arc(p, (31.0 if i == N else 20.0) + 15.0 * rp, 0.0, TAU, 48, Color(UIKit.GOLD.r, UIKit.GOLD.g, UIKit.GOLD.b, 0.6 * (1.0 - rp)), 1.5, true)
		if _fx_i > 0 and _fx_landed:
			# the star just charted: a white flash, four rays, a ring that grows, a few sparks
			var u := clampf((_fx_t - RUN_T) / (FX_T - RUN_T), 0.0, 1.0)
			var e := 1.0 - pow(1.0 - u, 3.0)
			var p := _pts[_fx_i - 1]
			var big := 1.5 if _fx_i == N else 1.0
			var fa := maxf(0.0, 1.0 - u * 2.4)
			if fa > 0.0:
				_halo(_glow, p, (24.0 + 50.0 * e) * big, Color(1, 1, 1, fa))
				var ray := (34.0 + 64.0 * e) * big
				_glow.draw_line(p - Vector2(ray, 0), p + Vector2(ray, 0), Color(1, 1, 1, fa * 0.85), 2.0, true)
				_glow.draw_line(p - Vector2(0, ray), p + Vector2(0, ray), Color(1, 1, 1, fa * 0.85), 2.0, true)
			var rc := col.lerp(Color.WHITE, 0.35)
			_glow.draw_arc(p, 14.0 + 70.0 * e * big, 0.0, TAU, 72, Color(rc.r, rc.g, rc.b, 0.95 * (1.0 - u)), 0.8 + 2.4 * (1.0 - u), true)
			if _fx_i == N:
				var e2 := 1.0 - pow(1.0 - clampf(u * 1.5 - 0.25, 0.0, 1.0), 3.0)
				_glow.draw_arc(p, 14.0 + 150.0 * e2, 0.0, TAU, 96, Color(rc.r, rc.g, rc.b, 0.6 * (1.0 - e2)), 1.5, true)
			for s in 10:
				var ang := TAU * float(s) / 10.0 + 0.35
				var far := (16.0 + (52.0 + 16.0 * float(s % 3)) * e) * big
				_glow.draw_circle(p + Vector2(cos(ang), sin(ang)) * far, 1.8 * (1.0 - u), Color(rc.r, rc.g, rc.b, 1.0 - u))

	# ---- on top: the ring round the star picked, the stat icons
	func _draw_top() -> void:
		if track == "" or _pts.size() < N:
			return
		var lit := _lit()
		_top.draw_arc(_pts[sel - 1], 34.0 if sel == N else 23.0, 0.0, TAU, 64, Color(1, 1, 1, 0.92), 1.2, true)
		for i in range(1, N + 1):
			var c := _icon_at[i - 1]
			var on: bool = i <= lit
			# a small dark plate so the icon reads over the sky; a charted one wears the colour's edge
			_top.draw_circle(c, 11.0, Color(0.075, 0.105, 0.19, 0.92 if on else 0.62))
			if on:
				_top.draw_arc(c, 11.0, 0.0, TAU, 32, Color(col.r, col.g, col.b, 0.55), 1.0, true)
			var px := 15.0
			var tint := Color(1, 1, 1, 1.0) if on else (Color(1, 1, 1, 0.78) if i == lit + 1 else Color(0.8, 0.84, 0.92, 0.5))
			var tex: Texture2D = _icons[i - 1] if i - 1 < _icons.size() else null
			if tex != null:
				_top.draw_texture_rect(tex, Rect2(c - Vector2(px, px) * 0.5, Vector2(px, px)), false, tint)
