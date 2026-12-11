class_name Commander
extends RefCounted
# THE COMMANDER IS THE VOICE OF THE GAME (Rudy 2026-11-26: "the face of introduction of different
# things and new elements and new information. She pops up and explains things or lets the player
# know"). Luna's four portraits (ui/commander_<mood>.png, one shared crop, tools/cut_commander.gd).
# Everything that tells the player something new goes through here, so she looks the same everywhere:
#   Commander.face(h, mood)            her bust standing in a small lit tile (the head rises out of it)
#   Commander.line(text, mood, size)   her tile + what she says in a speech box (unlock moments)
#   Commander.header(title, sub, mood) her tile beside a sheet's title (What's New)
#   Commander.card(title, text, mood)  the comms card at the foot of a page (the hints)
# moods: "calm", "urgent", "helmet_calm", "helmet_urgent".
# Used by hints.gd, moment.gd, whats_new.gd; the in-fight briefing (battle _maybe_brief)
# and the campaign story notes (stage_map) load the same pictures themselves.

const ASPECT := 203.0 / 256.0   # her pictures: width over height
const TAG := "COMMANDER"

static var _tex_cache := {}   # (phase 4: looked up once a mood; two ResourceLoader.exists a call cost ~2 ms in a sheet's build)
static func tex(mood: String = "calm") -> Texture2D:
	if _tex_cache.has(mood):
		return _tex_cache[mood]
	var p := "res://ui/commander_%s.png" % mood
	if not ResourceLoader.has_cached(p) and not ResourceLoader.exists(p):
		p = "res://ui/commander_calm.png"
	var t: Texture2D = load(p) if ResourceLoader.has_cached(p) or ResourceLoader.exists(p) else null
	_tex_cache[mood] = t
	return t

# her bust in a tile `h` px tall: the tile is the lower three quarters, her head rises above it
static func face(h: float, mood: String = "calm", col: Color = UIKit.CYAN) -> Control:
	var w := roundf(h * ASPECT)
	var c := Control.new()
	c.name = "CommanderFace"
	c.custom_minimum_size = Vector2(w, h)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tile := Panel.new()
	tile.position = Vector2(0, h * 0.24)
	tile.size = Vector2(w, h * 0.76)
	tile.add_theme_stylebox_override("panel", UIKit.box(Color(0.07, 0.13, 0.22), Color(col, 0.7), 12, 1))
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(tile)
	var clip := Control.new()   # cuts her shoulders off at the tile's foot; the head is free above
	clip.position = Vector2(2, 0)
	clip.size = Vector2(w - 4, h - 2)
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(clip)
	var pic := TextureRect.new()
	pic.texture = tex(mood)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	pic.size = Vector2(w - 4, h + 4)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(pic)
	return c

# her tile and what she says, in one row
static func line(text: String, mood: String = "calm", size: int = 14, face_h: float = 68.0) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(face(face_h, mood))
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UIKit.box(Color(0.07, 0.13, 0.22, 0.9), Color(UIKit.CYAN, 0.35), 14, 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 9
	p.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UIKit.title(TAG, 10, UIKit.CYAN))
	var body := UIKit.label(text, size, UIKit.TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(body)
	p.add_child(v)
	h.add_child(p)
	return h

# the top of a sheet: her tile, then the title and a small line under it
static func header(title: String, sub: String = "", mood: String = "calm") -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.add_child(face(64.0, mood))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	v.add_child(UIKit.title(TAG, 10, UIKit.CYAN))
	v.add_child(UIKit.title(title, 20, UIKit.TEXT))
	if sub != "":
		v.add_child(UIKit.label(sub, 12, UIKit.SOFT))
	h.add_child(v)
	return h

# the comms card that slides up at the foot of a page: never dims, never blocks, a tap or `hold`
# seconds sends it away. Returns the card (add it to the page).
# (2026-12-02, the first-time guides of Hints.tour: `ch` = the card's height (a step says a little more), `ok` = the
# word at its right ("NEXT", "GOT IT"), `pic` = a small picture of what the step is about, beside the words)
static func card(title: String, text: String, mood: String = "calm", hold: float = 9.0, ch: float = 84.0, ok: String = "OK", pic: Texture2D = null) -> Control:
	var wrap := Control.new()
	wrap.name = "Hint"
	wrap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	wrap.offset_left = 12.0
	wrap.offset_right = -12.0
	wrap.offset_top = -14.0 - ch
	wrap.offset_bottom = -14.0
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.z_index = 20
	var b := Button.new()
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := UIKit.box(Color(0.055, 0.09, 0.16, 0.97), Color(UIKit.CYAN, 0.55), 18, 1)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	wrap.add_child(b)
	# she stands at the left, a little taller than the card, so she rises out of its top edge
	var who := face(92.0, mood)
	who.position = Vector2(10.0, ch - 92.0 - 3.0)
	who.size = who.custom_minimum_size
	b.add_child(who)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10.0 + roundf(92.0 * ASPECT) + 12.0
	h.offset_right = -12.0
	h.offset_top = 8.0
	h.offset_bottom = -8.0
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UIKit.title(title, 14, UIKit.GOLD))
	var body := UIKit.label(text, 12, UIKit.TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(body)
	h.add_child(v)
	if pic != null:
		var pr := TextureRect.new()
		pr.texture = pic
		pr.custom_minimum_size = Vector2(44, 44)
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(pr)
	var x := UIKit.label(ok, 12, UIKit.GOLD if ok != "OK" else UIKit.TEXT)
	x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# (fresh review, 11 Dec) the dismiss reads as a button: a small outline (third rank), not plain grey words that were
	# easy to miss. The whole card is still the one press.
	var xb := PanelContainer.new()
	xb.name = "OkPlate"
	var xs := UIKit.box(Color(0, 0, 0, 0), Color(UIKit.GOLD if ok != "OK" else UIKit.TEXT, 0.55), 10, 1)
	xs.content_margin_left = 12
	xs.content_margin_right = 12
	xs.content_margin_top = 5
	xs.content_margin_bottom = 5
	UIKit.flat(xs)
	xb.add_theme_stylebox_override("panel", xs)
	xb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xb.add_child(x)
	h.add_child(xb)
	# slides up, waits, slides away; a tap sends it away at once
	var close := func():
		if not is_instance_valid(wrap) or wrap.has_meta("closing"):
			return
		wrap.set_meta("closing", true)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE   # on its way out: what is under it can be tapped at once
		var tw := wrap.create_tween().set_parallel(true)
		tw.tween_property(wrap, "modulate:a", 0.0, 0.2)
		tw.tween_property(wrap, "position:y", wrap.position.y + 20.0, 0.2)
		tw.chain().tween_callback(wrap.queue_free)
	b.pressed.connect(close)
	wrap.modulate.a = 0.0
	# Until the card can be SEEN it takes no touches (Rudy 2026-11-26, "I have to click more than once"):
	# it waits half a second, invisible, over the bottom 84 px of the page, and a tap there in that time
	# was eaten by a card nobody had seen yet (and the hint was gone before it showed).
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.ready.connect(func():
		var y0 := wrap.position.y
		wrap.position.y = y0 + 30.0
		var tw := wrap.create_tween().set_parallel(true)
		tw.tween_interval(0.5)
		tw.chain().tween_callback(func():
			if not wrap.has_meta("closing"):
				b.mouse_filter = Control.MOUSE_FILTER_STOP)
		tw.parallel().tween_property(wrap, "modulate:a", 1.0, 0.25)
		tw.parallel().tween_property(wrap, "position:y", y0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		# she arrives a beat after the card, with a small bounce
		who.pivot_offset = Vector2(who.size.x * 0.5, who.size.y)
		who.scale = Vector2(0.7, 0.7)
		var pw := who.create_tween()
		pw.tween_interval(0.6)
		pw.tween_property(who, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if hold > 0.0:   # (hold <= 0: the card stays until its button: a guide step, Hints.tour)
			var tm := Timer.new()
			tm.one_shot = true
			tm.wait_time = hold
			tm.autostart = true
			tm.timeout.connect(close)
			wrap.add_child(tm))
	return wrap
