class_name Moment
extends RefCounted
# THE UNLOCK MOMENT (2026-11-10; REVIEW-2026-11-10.md, IDEAS-tap-titans-afk.md "a full unlock splash
# with art"): when something new opens, it gets the whole screen for a beat instead of a small
# pop-up. The page dims, rays turn behind the picture, a NEW chip, the name big, one line on what it
# is, and one gold button that takes you there (plus a quiet "Later").
# Moment.show(host, {"title", "text", "tex", "col", "chip", "go_text", "go": Callable}) -> the layer.
# The same look as the Ascend moment on the Heroes page (gear.gd _rarity_fx).

static func show(host: Control, o: Dictionary) -> Control:
	var col: Color = o.get("col", UIKit.CYAN)
	var layer := Control.new()
	layer.name = "Moment"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP   # nothing behind it can be tapped
	host.add_child(layer)
	layer.add_to_group("sheet_cover")   # a drawer under it does not take a drag (sheet_drag.gd)
	layer.add_to_group("motion")   # full frame rate for its entrance (perf_idle.gd); it leaves the group after 1.5 s
	# bound to the layer (not a lambda from this static function, which has no owner and outlived a moment closed
	# sooner: "Lambda capture at index 0 was freed"): a freed layer drops the call
	layer.get_tree().create_timer(1.5).timeout.connect(layer.remove_from_group.bind("motion"))
	var dim := UIKit.moment_bg(col, Vector2(0.5, 0.34))   # lit in the colour of what opened, not a flat black (rule 7)
	layer.add_child(dim)
	layer.modulate.a = 0.0
	layer.create_tween().tween_property(layer, "modulate:a", 1.0, 0.2)
	var mid := Vector2(host.size.x * 0.5, host.size.y * 0.34)
	var rays := Control.new()
	rays.position = mid
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.draw.connect(func():
		for i in 14:
			var a := TAU * i / 14.0
			var w := 0.085 if i % 2 == 0 else 0.05
			rays.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(cos(a - w), sin(a - w)) * 420.0, Vector2(cos(a + w), sin(a + w)) * 420.0]), Color(col, 0.13 if i % 2 == 0 else 0.07))
		rays.draw_circle(Vector2.ZERO, 92.0, Color(0.055, 0.09, 0.157))
		rays.draw_circle(Vector2.ZERO, 92.0, Color(col, 0.14))
		rays.draw_arc(Vector2.ZERO, 92.0, 0.0, TAU, 64, Color(col, 0.8), 2.0, true))
	layer.add_child(rays)
	rays.scale = Vector2(0.2, 0.2)
	rays.create_tween().tween_property(rays, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not Perf.lite():
		rays.create_tween().set_loops().tween_property(rays, "rotation", TAU, 24.0).from(0.0)
	var pic: Control = null
	var tex: Texture2D = o.get("tex", null)
	if tex != null:
		if bool(o.get("big", false)):   # a hero's face, inside the ring (sweep 2026-12-02: the square picture's bottom corners ran past it)
			var disc := Disc.new()
			disc.tex = tex
			pic = disc
		else:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE   # before the size, or the picture's own size wins
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic = tr
		var ps: float = 172.0 if bool(o.get("big", false)) else 124.0   # "big": a hero (the new-hero moment), larger than an icon
		pic.size = Vector2(ps, ps)
		pic.position = mid - Vector2(ps, ps) * 0.5
		pic.pivot_offset = Vector2(ps, ps) * 0.5
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(pic)
		pic.scale = Vector2(0.4, 0.4)
		pic.create_tween().tween_property(pic, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if not Perf.lite():
			var bob := pic.create_tween().set_loops()
			bob.tween_interval(0.5)
			bob.tween_property(pic, "position:y", mid.y - ps * 0.5 - 6.0, 1.4).set_trans(Tween.TRANS_SINE)
			bob.tween_property(pic, "position:y", mid.y - ps * 0.5, 1.4).set_trans(Tween.TRANS_SINE)
	var box := VBoxContainer.new()
	box.position = Vector2(28.0, mid.y + 120.0)
	box.size = Vector2(host.size.x - 56.0, 0.0)
	box.add_theme_constant_override("separation", 10)
	layer.add_child(box)
	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", UIKit.pill(col, 11, Vector2(12, 2)))
	chip.add_child(UIKit.title(String(o.get("chip", "NEW")), 12, Color(0.03, 0.07, 0.13)))
	chip_row.add_child(chip)
	var title := UIKit.title(String(o.get("title", "")).to_upper(), 34, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var text := UIKit.label(String(o.get("text", "")), 14, Color(0.8, 0.85, 0.93), HORIZONTAL_ALIGNMENT_CENTER)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 8)
	# leaving (2026-12-02 motion pass): never a hard cut. "Later" = the picture shrinks back while it all fades;
	# the gold button = the whole layer steps back (0.96) and fades, THEN takes you there.
	var leave := func(then: Callable, pic_out: bool):
		if not is_instance_valid(layer) or layer.has_meta("closing"):
			return
		layer.set_meta("closing", true)   # (its buttons stop answering; the layer stays STOP so no tap falls through while it fades)
		if Perf.lite() or DisplayServer.get_name() == "headless":
			layer.queue_free()
			then.call()
			return
		if not pic_out:   # the gold button answers at once; the step back plays over the change
			then.call()
			then = func(): pass
			if not is_instance_valid(layer) or layer.is_queued_for_deletion():
				return
		var secs: float = 0.2 if pic_out else 0.15
		layer.pivot_offset = layer.size * 0.5
		var out := layer.create_tween().set_parallel(true)
		out.tween_property(layer, "modulate:a", 0.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		if pic_out and pic != null:
			out.tween_property(pic, "scale", Vector2(0.85, 0.85), secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		elif not pic_out:
			out.tween_property(layer, "scale", Vector2(0.96, 0.96), secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		out.chain().tween_callback(func():
			layer.queue_free()
			then.call())
	var close := func(): leave.call(func(): pass, true)
	layer.set_meta("back", close)   # the phone's Back = "Later" / "Got it" (app_guard.gd close_top_sheet; night round 4)
	# "say": true = the commander tells it (the unlock moments on Home): her tile beside the line
	var told: Control = Commander.line(String(o.get("text", "")), String(o.get("mood", "calm"))) if bool(o.get("say", false)) else text
	if told != text:
		text.free()
	var items: Array = [chip_row, title, told, gap]
	var go: Callable = o.get("go", Callable())
	if go.is_valid():
		var gb := UIKit.gold_button(String(o.get("go_text", "SHOW ME")), 20)
		gb.custom_minimum_size = Vector2(0, 56)
		gb.pressed.connect(func(): leave.call(go, false))
		items.append(gb)
	var later := UIKit.ghost_button("Later" if go.is_valid() else "Got it", 14)
	later.custom_minimum_size = Vector2(0, 44)
	later.pressed.connect(close)
	items.append(later)
	var i := 0
	for it in items:
		box.add_child(it)
		(it as Control).modulate.a = 0.0
		var tw := (it as Control).create_tween()
		tw.tween_interval(0.25 + 0.12 * i)
		var ctl: Control = it
		if not Perf.lite():   # it rises 10 px as it fades in (the box has laid it out by then: the delay is longer than a frame)
			tw.tween_callback(func(): ctl.set_meta("y0", ctl.position.y))
			tw.tween_method(func(k: float): ctl.position.y = float(ctl.get_meta("y0", ctl.position.y)) + 10.0 * (1.0 - k), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(ctl, "modulate:a", 1.0, 0.25)
		else:
			tw.tween_property(ctl, "modulate:a", 1.0, 0.25)
		i += 1
	Sfx.play("unlock")
	return layer

# a picture drawn inside a circle, kept to its aspect and centred as a TextureRect would be (a hero's portrait is a
# square picture: drawn whole, its lower corners stood out past the ring). The circle never reaches past the picture.
class Disc extends Control:
	var tex: Texture2D
	func _draw() -> void:
		if tex == null or size.x <= 0.0 or size.y <= 0.0:
			return
		var ts := tex.get_size()
		var k := minf(size.x / ts.x, size.y / ts.y)
		var shown := ts * k
		var origin := (size - shown) * 0.5
		var c := size * 0.5
		var r := minf(shown.x, shown.y) * 0.5
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		for i in 64:
			var p := c + Vector2.from_angle(TAU * float(i) / 64.0) * r
			pts.append(p)
			uvs.append((p - origin) / shown)
		draw_colored_polygon(pts, Color.WHITE, uvs, tex)
