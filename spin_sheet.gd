class_name SpinSheet
extends RefCounted
# The DAILY SPIN sheet (Spin): the wheel, a pointer at the top, ONE gold button (FREE SPIN, or
# the crystal price, or "Back tomorrow"), the odds behind a small "i". SpinSheet.show(host, on_done).
#
# OVERHAUL (Rudy 2026-12-02: "the daily spin needs an overhaul"): a bigger wheel in a lit rim of bulbs that
# chase while it turns and flash the prize's colour when it stops; wedges with depth (a lighter inner band) and
# gold dividers; the two rare wedges glow and sparkle; the pointer flicks as each divider passes it, with a
# tick; the hub in the middle says how many spins are left; no Close button (a tap outside closes it), the
# odds folded behind an "i".

class Wheel extends Control:
	var rot := 0.0          # radians the wheel has turned (a wedge's middle starts at the top)
	var glow := -1          # the wedge that just won (ringed)
	var glow_t := 0.0
	var spinning := false
	var hub_text := ""      # the hub: "FREE", "2 left", ""
	var flick := 0.0        # the pointer's kick as a divider passes it (1 -> 0)
	var _last_under := -1
	const R := 150.0
	const BULBS := 24
	var _pics: Array = []   # loaded once: a texture first loaded inside _draw shows as a white square

	func _ready() -> void:
		for seg in Spin.SEGMENTS:
			_pics.append(_icon(String(seg.reward.keys()[0])))

	func _process(delta: float) -> void:
		glow_t += delta
		flick = maxf(flick - delta * 7.0, 0.0)
		# which wedge sits under the pointer: a change while turning = a divider went past it
		var n := Spin.SEGMENTS.size()
		var under := posmod(int(floor((-rot) / (TAU / n) + 0.5)), n)
		if under != _last_under:
			if spinning and _last_under >= 0:
				flick = 1.0
				Sfx.play("tap")
			_last_under = under
		queue_redraw()

	func _icon(k: String) -> Texture2D:
		match k:
			"coins": return UIKit.ic("ic_coin")
			"crystals": return UIKit.ic("ic_crystal")
			"key_u": return UIKit.ic("mat_key_u")
			"key_e": return UIKit.ic("mat_key_e")
		return Parts.icon(k)

	func _wedge(c: Vector2, r0: float, r1: float, a0: float, a1: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for s in 13:
			var a := a0 + (a1 - a0) * s / 12.0
			pts.append(c + Vector2(cos(a), sin(a)) * r1)
		for s in 13:
			var a := a1 - (a1 - a0) * s / 12.0
			pts.append(c + Vector2(cos(a), sin(a)) * r0)
		draw_colored_polygon(pts, col)

	func _draw() -> void:
		var c := size * 0.5
		var n := Spin.SEGMENTS.size()
		var step := TAU / n
		var won_col: Color = Spin.SEGMENTS[glow].col if glow >= 0 else UIKit.GOLD
		# the rim: dark metal with a lit edge
		draw_circle(c, R + 22.0, Color(0.02, 0.035, 0.075))
		draw_arc(c, R + 22.0, 0.0, TAU, 128, Color(UIKit.GOLD, 0.35), 2.0, true)
		draw_arc(c, R + 4.0, 0.0, TAU, 128, Color(0, 0, 0, 0.6), 3.0, true)
		# the wedges: a darker outer part and a lighter band near the hub, so each reads as a lit dish
		for i in n:
			var seg: Dictionary = Spin.SEGMENTS[i]
			var mid := -PI / 2.0 + i * step + rot
			var a0 := mid - step * 0.5
			var a1 := mid + step * 0.5
			var col: Color = seg.col
			var won: bool = i == glow
			var rare: bool = float(seg.w) <= 5.0
			var k: float = 0.5 + 0.25 * sin(glow_t * 9.0) if won else (0.3 if rare else 0.2)
			_wedge(c, 0.0, R, a0, a1, Color(col.r * k + 0.03, col.g * k + 0.04, col.b * k + 0.08))
			_wedge(c, 34.0, R * 0.62, a0, a1, Color(col, 0.07 if not won else 0.18))
			draw_arc(c, R - 4.0, a0 + 0.03, a1 - 0.03, 16, Color(col, 0.95), 5.0, true)
			if rare:   # the jackpot wedges: a soft glow and a slow sparkle
				_wedge(c, R * 0.78, R - 6.0, a0 + 0.02, a1 - 0.02, Color(col, 0.10 + 0.06 * sin(glow_t * 3.0 + i)))
				var sp := c + Vector2(cos(mid + 0.22), sin(mid + 0.22)) * R * 0.86
				var tw: float = maxf(0.0, sin(glow_t * 2.6 + i * 1.7))
				if tw > 0.3:
					var sl: float = 6.0 * (tw - 0.3) / 0.7
					draw_line(sp - Vector2(sl, 0), sp + Vector2(sl, 0), Color(1, 1, 1, 0.9 * tw), 1.6, true)
					draw_line(sp - Vector2(0, sl), sp + Vector2(0, sl), Color(1, 1, 1, 0.9 * tw), 1.6, true)
			if won:
				draw_arc(c, R - 4.0, a0 + 0.03, a1 - 0.03, 16, Color(1, 1, 1, 0.55 + 0.45 * sin(glow_t * 8.0)), 7.0, true)
			# the prize: its picture and amount, upright, two thirds of the way out
			var p := c + Vector2(cos(mid), sin(mid)) * R * 0.64
			var key := String(seg.reward.keys()[0])
			var tx: Texture2D = _pics[i] if i < _pics.size() else null
			if tx != null:
				draw_texture_rect(tx, Rect2(p - Vector2(17, 24), Vector2(34, 34)), false)
			draw_string(UIKit.title_font(), p + Vector2(-30, 26), UIKit.num(int(seg.reward[key])), HORIZONTAL_ALIGNMENT_CENTER, 60.0, 15, Color.WHITE)
		# gold dividers
		for i in n:
			var a := -PI / 2.0 + i * step + rot - step * 0.5
			draw_line(c + Vector2(cos(a), sin(a)) * 30.0, c + Vector2(cos(a), sin(a)) * R, Color(UIKit.GOLD, 0.55), 2.0, true)
		# the bulbs: a slow breath at rest, a chase while it turns, the prize's colour flashing when it stops
		for b in BULBS:
			var a := TAU * b / BULBS
			var bp := c + Vector2(cos(a), sin(a)) * (R + 13.0)
			var on: float
			if spinning:
				on = 1.0 if (b + int(glow_t * 18.0)) % 4 == 0 else 0.25
			elif glow >= 0 and glow_t < 2.5:
				on = 1.0 if (b + int(glow_t * 6.0)) % 2 == 0 else 0.3
			else:
				on = 0.45 + 0.35 * sin(glow_t * 2.0 + b * 0.5)
			var bc: Color = won_col if glow >= 0 and not spinning else Color(1.0, 0.88, 0.55)
			Backdrop.dot(self, bp, 5.5, Color(bc, 0.18 * on))
			Backdrop.dot(self, bp, 3.0, Color(bc.lightened(0.3), 0.35 + 0.65 * on))
		# the hub
		draw_circle(c, 32.0, Color(0.06, 0.09, 0.16))
		draw_arc(c, 32.0, 0.0, TAU, 48, UIKit.GOLD, 3.0, true)
		draw_arc(c, 26.0, 0.0, TAU, 48, Color(UIKit.GOLD, 0.25), 1.5, true)
		if hub_text != "":
			draw_string(UIKit.title_font(), c + Vector2(-32, 6), hub_text, HORIZONTAL_ALIGNMENT_CENTER, 64.0, 13, UIKit.GOLD)
		# the pointer, fixed at the top: it kicks to the side as a divider passes it
		var top := c + Vector2(0, -R - 14.0)
		var kick := -0.45 * flick
		var tri := PackedVector2Array([Vector2(-14, -12), Vector2(14, -12), Vector2(0, 20)])
		var pts := PackedVector2Array()
		for v in tri:
			pts.append(top + v.rotated(kick))
		draw_colored_polygon(pts, UIKit.GOLD)
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.25, 0.16, 0.02), 2.0, true)
		Backdrop.dot(self, top + Vector2(0, -6).rotated(kick), 4.0, Color(1, 1, 1, 0.9))

static func show(host: Control, on_done: Callable = Callable()) -> void:
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.add_child(layer)
	var dim := Button.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.01, 0.024, 0.055, 0.66)
	for st in ["normal", "hover", "pressed", "focus"]:
		dim.add_theme_stylebox_override(st, ds)
	layer.add_child(dim)
	var slider := Control.new()
	slider.set_anchors_preset(Control.PRESET_FULL_RECT)
	slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(slider)
	var sheet := PanelContainer.new()
	var ss := UIKit.box(UIKit.CARD, Color(1, 1, 1, 0.06), 28)
	ss.corner_radius_bottom_left = 0
	ss.corner_radius_bottom_right = 0
	ss.content_margin_left = 18
	ss.content_margin_right = 18
	ss.content_margin_top = 14
	ss.content_margin_bottom = 26
	sheet.add_theme_stylebox_override("panel", ss)
	sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	slider.add_child(sheet)
	dim.modulate.a = 0.0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.2)
	slider.position.y = 700.0
	slider.create_tween().tween_property(slider, "position:y", 0.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	sheet.add_child(v)
	# the title row: the name in the middle, the odds behind a small "i" on the right
	var head := HBoxContainer.new()
	var lpad := Control.new()
	lpad.custom_minimum_size = Vector2(34, 0)
	head.add_child(lpad)
	var ttl := UIKit.popup_title("Daily spin")
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ttl)
	var info := Button.new()
	info.text = "i"
	info.custom_minimum_size = Vector2(34, 34)
	info.add_theme_font_override("font", UIKit.title_font())
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", UIKit.SOFT)
	var ib := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.14), 17, 1)
	ib.set_content_margin_all(0)
	for st in ["normal", "hover", "pressed", "focus"]:
		info.add_theme_stylebox_override(st, ib)
	head.add_child(info)
	v.add_child(head)
	var odds: Array = []
	for i in Spin.SEGMENTS.size():
		odds.append(("%s %d%%" % [Progress.reward_text(Spin.SEGMENTS[i].reward), roundi(Spin.chance(i) * 100.0)]).replace(" ", " "))   # (no line break inside one item)
	var small := UIKit.label("Odds: " + ",  ".join(odds) + ".  Spins bought with crystals never land on a Keycard.", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	small.visible = false
	v.add_child(small)
	info.pressed.connect(func():
		small.visible = not small.visible
		Sfx.play("tap"))
	var wheel := Wheel.new()
	wheel.custom_minimum_size = Vector2(0, 384)
	v.add_child(wheel)
	var result := UIKit.title("", 17, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	result.custom_minimum_size = Vector2(0, 24)
	v.add_child(result)
	var go := UIKit.gold_button("SPIN", 18)
	go.custom_minimum_size = Vector2(0, 56)
	v.add_child(go)
	var busy := [false]
	var paint := func():
		var s := Progress.read()
		var why := Spin.why_not(s)
		var cost := Spin.cost(s)
		if Spin.left(s) <= 0:
			go.text = "BACK TOMORROW"
			wheel.hub_text = ""
		elif cost == 0:
			go.text = "FREE SPIN"
			wheel.hub_text = "FREE"
		else:
			go.text = "SPIN  ·  %d crystals" % cost
			wheel.hub_text = "%d left" % Spin.left(s)
		go.disabled = why != "" or busy[0]
	paint.call()
	var shut := func():
		if busy[0]:
			return
		layer.queue_free()
		if on_done.is_valid():
			on_done.call()
	dim.pressed.connect(shut)   # (no Close button: a tap outside the sheet closes it)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	go.pressed.connect(func():
		if busy[0]:
			return
		var s := Progress.read()
		var pick := Spin.spin(s, rng)
		if pick < 0:
			result.text = Spin.why_not(s)
			return
		Progress.write(s)
		busy[0] = true
		go.disabled = true
		wheel.glow = -1
		wheel.spinning = true
		result.text = ""
		Sfx.play("tap")
		# turn so wedge `pick` ends under the pointer: a few whole turns, then the wedge, a little off centre
		var n := Spin.SEGMENTS.size()
		var target := -TAU * pick / n + rng.randf_range(-0.28, 0.28) * (TAU / n)
		var from := fposmod(wheel.rot, TAU)
		wheel.rot = from
		var to := target - TAU * 5.0
		while to > from - TAU * 4.0:
			to -= TAU
		var tw := wheel.create_tween()
		tw.tween_property(wheel, "rot", to, 3.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			busy[0] = false
			wheel.spinning = false
			wheel.glow = pick
			wheel.glow_t = 0.0
			result.text = "+ " + Progress.reward_text(Spin.SEGMENTS[pick].reward)
			# the prize, the same way as everywhere (rewards.gd): a rare wedge is a MEDIUM card, the
			# others fly from the wheel to the counters (SMALL)
			if float(Spin.SEGMENTS[pick].w) <= 5.0:
				Rewards.card(host, "Jackpot", Spin.SEGMENTS[pick].reward, {"sub": "The wheel stopped on a rare wedge."})
			else:
				Rewards.small(host, wheel.get_global_rect().get_center() - host.global_position, Spin.SEGMENTS[pick].reward)
			paint.call()))
