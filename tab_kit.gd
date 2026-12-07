class_name TabKit
extends RefCounted
# The pieces the Base tab (base_tab.gd) and the Drone tab (drone_tab.gd) share (2026-11-30, Rudy:
# "just as clean as the hero menu ... easy to pick and choose ... what they do, easily explained").
# Everything here is built from the UIKit surfaces (glass / pill / sheet), so the shared surface
# recipes reach these tabs too. No page logic: only controls.
#   pick_card   a thing to choose BY ITS PICTURE: picture, name, one icon + number for its job, its level,
#               a mark when it is in use, a padlock + the one condition when it is closed, NEW when new
#   stat_chip   icon + number, and "now -> next" in green when it can grow
#   cmp_row     one line of a comparison: now -> then, green up or red down
#   pips        a level as dots, the milestone levels bigger
#   fly         a picture travels from one place to another (a building to its pod)
#   seen / mark_seen   what the player has opened once (the NEW chip), kept in the save

const GOOD := Color(0.44, 0.94, 0.72)
const ARROW := "→"

static func pic(tex: Texture2D, px: float, dim: bool = false) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dim:
		tr.modulate = UIKit.LOCKED_TINT
	return tr

# the card's surface: the shared card, its edge and a faint wash in the thing's own colour when picked
# (the shared kit, ui_states.gd: the glass; a picked card is SELECTED: the cool lit frame and a slight lift, never warm,
# so it never reads as IN USE; a faint wash of the thing's own colour stays under it)
static func card_style(col: Color, sel: bool) -> StyleBoxFlat:
	var sb := UIStates.socket_style(col)
	if sel:
		sb.bg_color = Color(0.04 + col.r * 0.1, 0.07 + col.g * 0.1, 0.12 + col.b * 0.1, 0.96)
		sb = UIStates.frame_style(sb, UIStates.SELECTED)
	return sb

static func mark(b: Button, col: Color, sel: bool) -> void:
	if b.has_meta("sel") and bool(b.get_meta("sel")) == sel:
		return
	b.set_meta("sel", sel)
	var sb := card_style(col, sel)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, sb)

# o: tex, name, col, sel, h (height), lv (0 = none), job [icon, "text"], lock ("Stage 12": closed, dark),
#    price (a Control in place of the job), badge ("2": the pod it stands on), on (in use: a tick),
#    new (NEW chip), up (a gold arrow: it can be levelled now), corner (a small icon, top left)
static func pick_card(o: Dictionary) -> Button:
	var col: Color = o.get("col", UIKit.CYAN)
	var locked: bool = String(o.get("lock", "")) != ""
	var dim: bool = locked or bool(o.get("dim", false))
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, float(o.get("h", 128.0)))
	b.clip_contents = true
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	mark(b, col, bool(o.get("sel", false)))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8.0
	v.offset_right = -8.0
	v.offset_top = 10.0
	v.offset_bottom = -8.0
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder := Control.new()   # the picture on a faint light of its own colour (a dark building on a dark card still reads)
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.custom_minimum_size = Vector2(0, 40)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not locked:
		holder.draw.connect(func():
			var c := holder.size * 0.5
			var r: float = minf(holder.size.x, holder.size.y) * 0.62
			for i in 6:
				holder.draw_circle(c, r * (1.0 - i * 0.13), Color(col, 0.016 + 0.006 * i)))
	var tr := pic(o.get("tex", null), 40.0, locked)
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	if dim and not locked:
		tr.modulate = Color(0.66, 0.7, 0.8, 0.92)   # yours to buy: quieter than an owned one, brighter than a locked one
	holder.add_child(tr)
	v.add_child(holder)
	var nl := UIKit.label(String(o.get("name", "")), 12, UIKit.SOFT if dim else UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	UIKit.fit(nl, 10)   # a long name steps down a size or two; it is never cut in the middle
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(nl)
	var foot := CenterContainer.new()
	foot.custom_minimum_size = Vector2(0, 24)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if locked:
		foot.add_child(UIKit.locked_chip(String(o.lock)))
	elif o.get("price", null) != null:
		foot.add_child(o.price)
	elif o.has("job"):
		var job: Array = o.job
		var jr := UIKit.iconed(job[0], String(job[1]), 13, UIKit.TEXT, 16.0)
		jr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		foot.add_child(jr)
	v.add_child(foot)
	b.add_child(v)
	# top left: NEW, else its level (gold with an arrow when it can go up), else a small icon
	var tl := HBoxContainer.new()
	tl.add_theme_constant_override("separation", 3)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.position = Vector2(8, 6)
	if bool(o.get("new", false)):
		tl.add_child(UIKit.new_chip())
	elif int(o.get("lv", 0)) > 0:
		var up: bool = bool(o.get("up", false))
		tl.add_child(UIKit.title("Lv.%d" % int(o.lv), 11, UIKit.GOLD if up else UIKit.SOFT))
		if up:
			tl.add_child(arrow(1, UIKit.GOLD))
	elif o.get("corner", null) != null:
		tl.add_child(pic(o.corner, 18.0, dim))
	b.add_child(tl)
	# top right: IN USE in the shared kit's state language (warm, never by colour alone): the pod it stands on as a
	# number on a gold pill, or the equipped mark (a gold disc with a tick)
	if String(o.get("badge", "")) != "":
		var bd := PanelContainer.new()
		bd.name = "PodBadge"
		bd.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bd.add_theme_stylebox_override("panel", UIKit.pill(UIStates.USE, 9, Vector2(6, 0)))
		bd.add_child(UIKit.title(String(o.badge), 11, UIKit.GOLD_INK, HORIZONTAL_ALIGNMENT_CENTER))
		bd.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		bd.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		bd.offset_right = -7.0
		bd.offset_top = 7.0
		b.add_child(bd)
	elif bool(o.get("on", false)):
		UIStates.equip_badge(b, 18.0)
	UIKit.press_fx(b)
	return b

# a small triangle: up (1) or down (-1)
static func arrow(dir: int, col: Color, px: float = 9.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var s := c.size
		var pts := PackedVector2Array([Vector2(s.x * 0.5, 0.0), Vector2(s.x, s.y), Vector2(0.0, s.y)]) if dir > 0 else PackedVector2Array([Vector2(0.0, 0.0), Vector2(s.x, 0.0), Vector2(s.x * 0.5, s.y)])
		c.draw_colored_polygon(pts, col))
	return c

static func tick(col: Color, px: float = 14.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var s := c.size
		c.draw_polyline(PackedVector2Array([Vector2(s.x * 0.18, s.y * 0.52), Vector2(s.x * 0.42, s.y * 0.76), Vector2(s.x * 0.84, s.y * 0.26)]), col, 2.2, true))
	return c

# icon + number; with `next` it reads "now -> next" and the next number is green
static func stat_chip(icon: Texture2D, text: String, next: String = "", size_px: int = 15) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 17, Vector2(12, 4)))
	var h := UIKit.iconed(icon, text, size_px, UIKit.TEXT, float(size_px) + 6.0)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	if next != "":
		h.add_child(UIKit.label(ARROW, size_px - 2, UIKit.SOFT))
		var nl := UIKit.label(next, size_px, GOOD)
		nl.name = "Next"
		h.add_child(nl)
	p.add_child(h)
	return p

# a chip for something that is LIVE (gold) or waiting (grey): a link, a pulse shape, a perk
static func live_chip(icon: Texture2D, text: String, live: bool = true) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.GOLD, 0.16) if live else Color(1, 1, 1, 0.05), 12, Vector2(9, 3)))
	p.add_child(UIKit.iconed(icon, text, 12, UIKit.GOLD if live else UIKit.SOFT, 15.0))
	return p

# one line of a comparison: [icon] what ......... now -> then (dir: 1 better, -1 worse, 0 the same)
static func cmp_row(icon: Texture2D, what: String, now: String, then: String, dir: int) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(0.075, 0.118, 0.2), 14, Vector2(12, 7)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	if icon != null:
		h.add_child(pic(icon, 22.0))
	var wl := UIKit.label(what, 13, UIKit.SOFT)
	wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wl.clip_text = true
	h.add_child(wl)
	var col: Color = GOOD if dir > 0 else (UIKit.RED if dir < 0 else UIKit.TEXT)
	if now != "":
		h.add_child(UIKit.title(now, 14, UIKit.SOFT))
		h.add_child(UIKit.label(ARROW, 12, UIKit.SOFT))
	h.add_child(UIKit.title(then, 15, col))
	if dir != 0:
		h.add_child(arrow(dir, col))
	p.add_child(h)
	return p

# a level as dots: `filled` of `total`, the ones in `big` (milestone levels, 1-based) larger
static func pips(total: int, filled: int, col: Color, big: Array = []) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(total * 13.0 + big.size() * 4.0, 16.0)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var x := 6.0
		for i in total:
			var is_big: bool = big.has(i + 1)
			var r: float = 5.5 if is_big else 3.5
			if is_big:
				x += 2.0
			var on: bool = i < filled
			var pc: Color = (UIKit.GOLD if is_big else col) if on else Color(1, 1, 1, 0.14)
			c.draw_circle(Vector2(x, c.size.y * 0.5), r, pc)
			if is_big and not on:
				c.draw_arc(Vector2(x, c.size.y * 0.5), r, 0.0, TAU, 20, Color(UIKit.GOLD, 0.55), 1.2, true)
			x += 13.0 + (2.0 if is_big else 0.0))
	return c

# "Lv.3  ------  10": the same bar as the Hero card; with `from` >= 0 it runs up from that level
static func level_bar(lv: int, cap: int, from: int = -1) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(UIKit.title("Lv.%d" % lv, 14, UIKit.TEXT))
	var bar := ProgressBar.new()
	bar.max_value = maxi(cap, 1)
	bar.value = mini(lv, cap)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 6)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", UIKit.pill(Color(0.1, 0.153, 0.25), 3, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.CYAN, 3, Vector2.ZERO))
	if from >= 0 and from != lv and not Perf.lite():
		bar.value = mini(lv, cap)
		UIKit.glide_bar(bar, float(mini(from, cap)))   # (phase 2: the house VALUE spring, from the old level)
	row.add_child(bar)
	# (never below the level: a drone keeps one level for every body, so a body with fewer stars can sit under it;
	# "Lv.6 [full] 2" read as a bug: overnight UI review 2026-12-05)
	row.add_child(UIKit.title(str(maxi(cap, lv)), 14, UIKit.SOFT))
	return row

# a row in a sheet for one thing a building or a drone can do: picture, a small heading, one short
# line; gold when it is live now, grey with a padlock word when it is not
static func mile_row(tex: Texture2D, head: String, text: String, live: bool, lock: String = "", chip: Control = null) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := UIKit.pill(Color(UIKit.GOLD, 0.09) if live else Color(0.075, 0.118, 0.2), 14, Vector2(12, 8))
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var tr := pic(tex, 34.0, not live)
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(tr)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UIKit.title(head, 13, UIKit.GOLD if live else UIKit.TEXT))
	var tl := UIKit.label(text, 12, UIKit.TEXT if live else UIKit.SOFT)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(tl)
	h.add_child(v)
	if chip != null:
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(chip)
	elif live:
		var tk := tick(UIKit.GOLD, 16.0)
		tk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(tk)
	elif lock != "":
		var lc := UIKit.locked_chip(lock)
		lc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(lc)
	p.add_child(h)
	return p

# a picture travels over the page from `from` to `to` (screen places) and is gone: a building to its
# pod, a part to the drone. Nothing under battery saver.
static func fly(host: Control, tex: Texture2D, from: Vector2, to: Vector2, px: float = 72.0, end_px: float = 44.0, then: Callable = Callable()) -> void:
	if Perf.lite() or host == null or not host.is_inside_tree() or DisplayServer.get_name() == "headless" or tex == null:
		if then.is_valid():
			then.call()
		return
	var tr := pic(tex, px)
	tr.size = Vector2(px, px)
	tr.z_index = 40
	tr.position = from - Vector2(px, px) * 0.5
	tr.pivot_offset = Vector2(px, px) * 0.5
	host.add_child(tr)
	var k := end_px / px
	# (phase 2) on SPATIAL springs: it lands when its place settles, then goes
	UIKit.mo().to(tr, "position", to - Vector2(px, px) * 0.5, UIKit.MotionT.SPATIAL)
	UIKit.mo().to(tr, "scale", Vector2(k, k), UIKit.MotionT.SPATIAL)
	UIKit.mo().then(tr, "position", func() -> void:
		tr.queue_free()
		if then.is_valid():
			then.call())

# out at once (the old and the new never share a box for a frame)
static func clear(box: Node) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()

# ---- NEW chips: what the player has opened once. Save "ui_seen": {group: [ids]} ----
# The first time a group is asked for, everything open NOW counts as seen, so an old save does not
# light up with NEW on things its player has had for weeks; only what opens later is new.
static func seen(save: Dictionary, group: String, open_now: Array) -> Array:
	var all = save.get("ui_seen", {})
	if typeof(all) != TYPE_DICTIONARY or not all.has(group) or typeof(all[group]) != TYPE_ARRAY:
		return open_now.duplicate()
	return all[group]

# true when the save changed (the caller writes it)
static func mark_seen(save: Dictionary, group: String, ids: Array, open_now: Array) -> bool:
	var all = save.get("ui_seen", {})
	if typeof(all) != TYPE_DICTIONARY:
		all = {}
	var had: bool = all.has(group) and typeof(all[group]) == TYPE_ARRAY
	var list: Array = seen(save, group, open_now).duplicate()
	var changed := not had
	for id in ids:
		if not list.has(id):
			list.append(id)
			changed = true
	if changed:
		all[group] = list
		save["ui_seen"] = all
	return changed
