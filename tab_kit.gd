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
# Since 9 Dec ("pgcard", the last section): THE ONE PROGRESSION CARD of Base, Drone and the Research bench.
#   prog_card / prog_rows   the card's rows in one order: head, strength, "this level gives", "next milestone", ONE action
#   need_chip / need_chips  a material with its picture and owned / needed; a tap opens "Where to find it" (sources.gd)
#   gives_row / milestone_line   the green line with its chips, and the gold line
#   upgrade_fx / upgrade_value   the short completion effect: the value counts up, a small green delta rises and fades

const GOOD := UIKit.T_UPGRADE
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
	p.add_theme_stylebox_override("panel", UIKit.pill(UIKit.T_INSET, 14, Vector2(12, 7)))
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
	bar.add_theme_stylebox_override("background", UIKit.pill(UIKit.T_TRACK, 3, Vector2.ZERO))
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
	var sb := UIKit.pill(Color(UIKit.GOLD, 0.09) if live else UIKit.T_INSET, 14, Vector2(12, 8))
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

# =============================================================================================== pgcard
# THE ONE PROGRESSION CARD (9 Dec, key "pgcard"; REVIEW-pgcard.md; PAGE-SPECS.md 5-8; the Heroes card as built, R5 of
# REVIEW-heroes1.md, is the model). Base, Drone and the Research bench read top to bottom the same way:
#   head       what it is and its level (the caller's own row: a picture, a name, a level bar, a track)
#   strength   up to three STAT TILES, or ONE big line for a thing with one number ("Shield +8% -> +16%")
#   gives      "Lv.7 gives ATK 3.6 -> 3.8" in upgrade green: what THIS level buys, and beside it the MATERIAL CHIPS it
#              asks for, each with its picture and owned / needed; a tap on a chip opens "Where to find it" (sources.gd)
#   milestone  "Milestone Lv.10: Twin shot" in gold: the next milestone, apart from the line above
#   action     ONE action
# Nothing here knows a page's rules: the caller hands in the words, the numbers and its own button.

const PG_GIVES_H := 26.0   # the gives row keeps its height with or without chips (the card never jumps)
const PG_MS_PX := 12
const PG_SHORT := UIKit.T_WARN_TEXT

# ONE MATERIAL CHIP: its picture and "owned/needed" (coins: the price alone), green when there is enough and warning
# red when not; the numbers say it too, never the colour alone. A tap opens "Where to find it"; the finger area is 50.
static func need_chip(id: String, have: int, need: int, ok_always: bool = false) -> PanelContainer:
	var ok: bool = have >= need or ok_always
	var p := PanelContainer.new()
	p.name = "Need_" + id
	p.add_theme_stylebox_override("panel", UIKit.pill(UIKit.T_INSET, 13, Vector2(10, 4)))
	var txt: String = UIKit.num(need) if id == "coins" else "%s/%s" % [UIKit.num(have), UIKit.num(need)]
	var row := UIKit.iconed(Sources.icon_of(id), txt, 13, GOOD if ok else PG_SHORT, 18.0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in row.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(row)
	p.set_meta("need_id", id)
	p.set_meta("need_ok", ok)
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	Sources.tap(p, id)
	p.gui_input.connect(func(ev: InputEvent) -> void:   # (after Sources' own handler) a chip inside a raised sheet: the
		if ev is InputEventMouseButton and not (ev as InputEventMouseButton).pressed:   # "Where to find it" sheet opens OVER it
			var top := Sources._host_of(p).get_node_or_null("SourcesSheet") as Control
			if top != null:
				top.z_index = maxi(top.z_index, 60))
	p.set_meta("pad_shift", Vector2(0, 4))   # (its 50 px finger area leans down a little: on the Drone card the stat tiles sit 8 px over it)
	TouchPad.pad(p)
	return p

# the chips of a price: {part: n} and coins (0 = the coins stay inside the action's own price), read against `save`
static func need_chips(save: Dictionary, mats: Dictionary, coins: int = 0, ok_always: bool = false) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Needs"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	for k in mats:
		var kk := String(k)
		row.add_child(need_chip(kk, Sources.have(save, kk), int(mats[k]), ok_always))
	if coins > 0:
		row.add_child(need_chip("coins", int(save.get("coins", 0)), coins, ok_always))
	return row

# "THIS LEVEL GIVES": the green line; the material chips ride beside it (alone and centred when there are no words)
static func gives_row(text: String, chips: Control = null) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Gives"
	row.custom_minimum_size = Vector2(0, PG_GIVES_H)
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	if text != "":
		var l := UIStates.next_line(text, GOOD)
		l.name = "GivesLine"
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if chips == null or chips.get_child_count() == 0:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(l)
	elif chips != null and chips.get_child_count() > 0:   # no words: the chips alone, named
		var nw := UIKit.label("Needs", 12, UIKit.SOFT)
		nw.name = "NeedsWord"
		nw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(nw)
	if chips != null and chips.get_child_count() > 0:
		chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(chips)
	return row

# "NEXT MILESTONE": the gold line
static func milestone_line(text: String) -> Label:
	var l := UIStates.next_line(text, UIKit.GOLD, PG_MS_PX)
	l.name = "MilestoneLine"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

# THE ROWS of the card into `v`, in the one order. o: head (Control), tiles ([[icon, value, word], ...] at most three)
# + tile_h + tile_tap (Callable), big (Control: the one big line), gives (String), needs (the chips row), milestone
# (String, or a Control of the caller's), action (Control), foot (Array of Controls under the action).
# Returns {"tiles": HBoxContainer or null, "gives": HBoxContainer or null, "milestone": Control or null}.
static func prog_rows(v: BoxContainer, o: Dictionary) -> Dictionary:
	var out := {"tiles": null, "gives": null, "milestone": null}
	if o.get("head", null) != null:
		v.add_child(o.head)
	var specs: Array = o.get("tiles", [])
	if not specs.is_empty():
		var tiles := UIStates.tile_row(specs, float(o.get("tile_h", UIStates.TILE_H_SHORT)))
		var tap: Callable = o.get("tile_tap", Callable())
		var i := 0
		for t in tiles.get_children():
			t.name = "Tile%d" % i
			i += 1
			if tap.is_valid():
				(t as Button).pressed.connect(tap)
		v.add_child(tiles)
		out.tiles = tiles
	if o.get("big", null) != null:
		v.add_child(o.big)
	var chips: Control = o.get("needs", null)
	var gives := String(o.get("gives", ""))
	if gives != "" or (chips != null and chips.get_child_count() > 0):
		var gr := gives_row(gives, chips)
		v.add_child(gr)
		out.gives = gr
	var ms = o.get("milestone", null)
	if ms is Control:
		v.add_child(ms)
		out.milestone = ms
	elif ms != null and String(ms) != "":
		var ml := milestone_line(String(ms))
		v.add_child(ml)
		out.milestone = ml
	if o.get("action", null) != null:
		v.add_child(o.action)
	for f in Array(o.get("foot", [])):
		v.add_child(f)
	return out

# THE CARD itself: the shared kit's info card (ui_states.gd part 2) holding the rows. Returns the card; meta "rows" =
# what prog_rows returned, meta "body" = its column.
static func prog_card(o: Dictionary) -> PanelContainer:
	var p := UIStates.card(o.get("edge", UIKit.CYAN))
	p.name = String(o.get("name", "InfoCard"))
	var v := VBoxContainer.new()
	v.name = "Rows"
	v.add_theme_constant_override("separation", int(o.get("sep", 12)))
	p.add_child(v)
	p.set_meta("rows", prog_rows(v, o))
	p.set_meta("body", v)
	return p


# THE SHORT COMPLETION EFFECT of an upgrade, local to the value that changed: the value answers (the house POP) and a
# small green delta ("+8%", "+0.2") rises beside it and fades. About a second, once, nothing left behind, no loop.
# Battery saver: nothing. Reduce motion / "Remove animations": the delta shows still and fades (Motion jumps the travel,
# fades still fade). All of it runs on the Motion autoload.
const FX_HOLD := 0.7
const FX_RISE := 14.0
static func upgrade_fx(ctl: Control, delta: String) -> void:
	if ctl == null or not is_instance_valid(ctl) or Perf.lite() or DisplayServer.get_name() == "headless":
		return
	UIKit.pulse(ctl, 1.12)
	var mo := UIKit.mo()
	if delta == "" or mo == null:
		return
	if not ctl.is_inside_tree():
		await ctl.tree_entered
	await ctl.get_tree().process_frame
	await ctl.get_tree().process_frame   # (the container has placed it)
	if not is_instance_valid(ctl) or ctl.is_queued_for_deletion() or not ctl.is_inside_tree():
		return
	var l := UIKit.title(delta, 15, GOOD)
	l.name = "UpgradeDelta"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.top_level = true
	l.z_index = 30
	ctl.add_child(l)
	var sz: Vector2 = l.get_combined_minimum_size()
	var at: Vector2 = ctl.get_global_rect().position + Vector2((ctl.size.x - sz.x) * 0.5, -sz.y + 1.0)
	l.position = at + Vector2(0.0, FX_RISE)
	mo.to(l, "position", at, UIKit.MotionT.SPATIAL)
	await ctl.get_tree().create_timer(FX_HOLD).timeout
	if not is_instance_valid(l) or not l.is_inside_tree():
		return
	mo.to(l, "modulate:a", 0.0, UIKit.MotionT.FADE_SLOW)
	mo.then(l, "modulate:a", func() -> void:
		if is_instance_valid(l):
			l.queue_free())

# the first number in a text and what stands round it: "Shield +53%" -> ["Shield +", 53.0, "%", 0 decimals]; [] = none
static func _num_in(text: String) -> Array:
	var re := RegEx.new()
	re.compile("\\d+(\\.\\d+)?")
	var m := re.search(text)
	if m == null:
		return []
	var s := m.get_string()
	return [text.substr(0, m.get_start()), float(s), text.substr(m.get_end()), (s.length() - s.find(".") - 1) if s.contains(".") else 0]

# A VALUE THAT JUST GREW: `l` shows `to_text`; its number counts up from `from_text`'s (the house VALUE spring), and
# the green delta of upgrade_fx says by how much ("+14%"). Texts that are not the same words round one number just
# answer with the pop. Returns the delta it showed ("" = none).
static func upgrade_value(l: Label, from_text: String, to_text: String) -> String:
	if l == null or not is_instance_valid(l):
		return ""
	l.text = to_text
	var a := _num_in(from_text)
	var b := _num_in(to_text)
	if a.is_empty() or b.is_empty() or String(a[0]) != String(b[0]) or String(a[2]) != String(b[2]) or is_equal_approx(float(a[1]), float(b[1])):
		upgrade_fx(l, "")
		return ""
	var dec: int = maxi(int(a[3]), int(b[3]))
	var k: float = pow(10.0, dec)
	var fmt := "%." + str(dec) + "f"
	var diff: float = float(b[1]) - float(a[1])
	var delta: String = ("+" if diff > 0.0 else "-") + (fmt % absf(diff)) + String(b[2]).strip_edges(false, true)
	if not Perf.lite() and DisplayServer.get_name() != "headless":
		var pre := String(b[0])
		var post := String(b[2])
		var n0: int = roundi(float(a[1]) * k)
		var n1: int = roundi(float(b[1]) * k)
		var go := func() -> void:
			UIKit.count_up(l, n0, n1, func(n: int) -> void:
				l.text = pre + (fmt % (float(n) / k)) + post)
		if l.is_inside_tree():
			go.call()
		else:   # (a card built before it is put on the page)
			l.tree_entered.connect(go, CONNECT_ONE_SHOT)
	upgrade_fx(l, delta)
	return delta

# =============================================================================================== price
# THE ONE PRICE PATTERN (10 Dec, key "w1_prep"; AUDIT-au_base.md finding 1; REVIEW-w1_prep.md). Every page that sells an
# upgrade says "what it gives, what it costs, do I have it" the same way, top to bottom:
#   price_gain    the gain on ONE line above the button, in upgrade green: "ATK +6%  →  +12%"
#   price_pills   the PARTS it asks for as pills right above the button, only what is NEEDED: its picture, the number and
#                 a tick when met; red "have/need" only when short. A tap on a pill: "Where to find it" (sources.gd)
#   price_btn     the gold button = the verb + the coin picture + the number ("UPGRADE (coin) 120"); no coins = the verb
#   price_block   the three in that order in one column (any of them may be left out)
# In use on: the Weapon page (UPGRADE, mastery, chip BUY), the Star Chart, the Research bench, the Drone card (LEVEL UP,
# a chassis UNLOCK) and the Forge's needs card (its gold button already read verb + coin + number).
# NOT YET on the Base card (base_tab.gd _pod_card / _fill_building: the file was locked while this was built): there,
# swap TabKit.need_chips for TabKit.price_pills and host._level_up_btn for TabKit.price_btn. The Hero card's own
# LEVEL UP (gear.gd _paint_hero) still carries its gain inside the button (UIStates.action_gets).
const PRICE_BTN_H := 56.0
const PRICE_BTN_PX := 18

# ONE PART PILL: met = picture, the number needed, a green tick; short = picture and "have/need" in warning red
static func price_pill(id: String, have: int, need: int, ok_always: bool = false) -> PanelContainer:
	var ok: bool = have >= need or ok_always
	var p := PanelContainer.new()
	p.name = "Price_" + id
	p.add_theme_stylebox_override("panel", UIKit.pill(UIKit.T_INSET, 13, Vector2(10, 4)))
	var row := UIKit.iconed(Sources.icon_of(id), UIKit.num(need) if ok else "%s/%s" % [UIKit.num(have), UIKit.num(need)], 13, UIKit.TEXT if ok else PG_SHORT, 18.0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ok:
		var tk := tick(GOOD, 12.0)
		tk.name = "Met"
		tk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(tk)
	for c in row.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(row)
	p.set_meta("need_id", id)
	p.set_meta("need_ok", ok)
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	Sources.tap(p, id)
	p.gui_input.connect(func(ev: InputEvent) -> void:   # (as need_chip: inside a raised sheet the "Where to find it" sheet opens OVER it)
		if ev is InputEventMouseButton and not (ev as InputEventMouseButton).pressed:
			var top := Sources._host_of(p).get_node_or_null("SourcesSheet") as Control
			if top != null:
				top.z_index = maxi(top.z_index, 60))
	TouchPad.pad(p)
	return p

# the pills of a price: {part: n}, read against `save`; an empty row when it asks for no parts
static func price_pills(save: Dictionary, mats: Dictionary, ok_always: bool = false) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "PricePills"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	for k in mats:
		var kk := String(k)
		row.add_child(price_pill(kk, Sources.have(save, kk), int(mats[k]), ok_always))
	return row

# the gain line: "ATK +6%  →  +12%" (have "" = the gain alone: "Bolt damage +1.5%")
static func price_gain(have: String, gets: String) -> Label:
	var l := UIStates.next_line(("%s  %s  %s" % [have, ARROW, gets]) if have != "" else gets, GOOD)
	l.name = "PriceGain"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

# THE GOLD BUTTON: the verb, the coin picture, the number. coins <= 0: the verb alone. Dark when `off` (the kit pales
# its ink and gives the coin its colours back); `short` = short of the coins: the number reads warning red on the dark
# button. Meta "verb" / "cost" = its two labels (a page may re-word them).
static func price_btn(verb: String, coins: int, off: bool = false, short: bool = false) -> Button:
	var b := UIKit.gold_button("", PRICE_BTN_PX)
	b.name = "PriceBtn"
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, PRICE_BTN_H)
	var box := HBoxContainer.new()
	box.name = "LevelCost"   # (the name UIStates.action_gets looks for, should a page still put a line in the button)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vl := UIKit.title(verb, PRICE_BTN_PX, UIKit.GOLD_INK)
	vl.name = "Verb"
	box.add_child(vl)
	b.set_meta("verb", vl)
	if coins > 0:
		var sp := Control.new()
		sp.custom_minimum_size = Vector2(4, 0)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(sp)
		var ic := pic(UIKit.ic("ic_coin", "ui_coin"), float(PRICE_BTN_PX) + 4.0)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.modulate = UIKit.COIN_ON_GOLD   # a gold coin on a gold button: tinted dark so it shows
		ic.set_meta("on_gold", true)
		box.add_child(ic)
		var cl := UIKit.title(UIKit.num(coins), PRICE_BTN_PX, UIKit.GOLD_INK)
		cl.name = "Cost"
		UIKit.steady_num(cl)   # (w2_polish 2: a new price never moves the verb: the number has a steady slot)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if short:
			cl.set_meta("short", true)
		box.add_child(cl)
		b.set_meta("cost", cl)
	b.add_child(box)
	UIStates.gold_corners(b)   # a page's ONE main action wears the shared kit's small gold corners
	b.disabled = off
	b.draw.connect(func() -> void:
		if bool(b.get_meta("short_red", false)) == b.disabled:
			return
		b.set_meta("short_red", b.disabled)
		var c := box.get_node_or_null("Cost") as Label
		if c != null and b.disabled:   # (lit again, the kit gives every label its own ink back)
			c.add_theme_color_override("font_color", PG_SHORT if c.has_meta("short") else UIKit.T_TEXT2))
	return b

# the wallet changed under a price_btn that stays on the page: is it short of its coins now? (its number re-reads)
static func price_btn_short(b: Button, short: bool) -> void:
	if b == null or not is_instance_valid(b) or not b.has_meta("cost"):
		return
	var c := b.get_meta("cost") as Label
	if c == null or not is_instance_valid(c):
		return
	if short:
		c.set_meta("short", true)
	elif c.has_meta("short"):
		c.remove_meta("short")
	b.set_meta("short_red", not b.disabled)
	b.queue_redraw()

# THE THREE IN ORDER. o: have / gets (the gain line), mats {part: n} + save (+ ok_always), btn (the caller's own
# button), or verb + coins (+ off, short) to have one made. Returns the column; meta "btn", "gain", "pills".
static func price_block(o: Dictionary) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "PriceBlock"
	v.add_theme_constant_override("separation", int(o.get("sep", 8)))
	var gain: Label = null
	if String(o.get("gets", "")) != "":
		gain = price_gain(String(o.get("have", "")), String(o.gets))
		v.add_child(gain)
	var pills: HBoxContainer = null
	var mats: Dictionary = o.get("mats", {})
	if not mats.is_empty():
		pills = price_pills(o.get("save", {}), mats, bool(o.get("ok_always", false)))
		v.add_child(pills)
	var b: Button = o.get("btn", null)
	if b == null:
		b = price_btn(String(o.get("verb", "")), int(o.get("coins", 0)), bool(o.get("off", false)), bool(o.get("short", false)))
	v.add_child(b)
	v.set_meta("btn", b)
	v.set_meta("gain", gain)
	v.set_meta("pills", pills)
	return v

# ==== W2_POLISH: WHERE YOUR POWER COMES FROM (the "All bonuses" sheet of the Lab and the Star Chart; AUDIT-au_depth
# finding 14, PREMIUM-PLAN B8). A reference, read only: for the hero on duty, what each system adds to his attack, his
# health and the base's health, each as the factor the fight multiplies by (heroes.gd stats, battle.gd _apply_research
# and _bld_apply read the same numbers). "Other" = what the listed rows do not explain (milestones, passives): the
# total is always the true one. NOT counted (they live only inside a fight or a mode): base set bonuses, power cards,
# elements, Expedition boosts, weapon mastery. No animation: a sheet to read.
# -> [{name, icon, total, rows: [[source, factor], ...]}]
static func power_ledger(save: Dictionary) -> Array:
	var h := Heroes.read(save)
	var id := Heroes.selected(h)
	var steps := Heroes.level(h, id) - 1
	var star := Heroes.tier(h, id)
	var gs := Heroes.stats(save)
	var tb := Talents.bonus(save)
	var tt := Talents.totals(save)
	var rb := Research.bonus(save)
	var bs := Base.stats(save)
	var bld := 1.0 + float(rb.get("bld", 0.0))
	var rank := Promotion.bonus(Promotion.rank(save))
	var star_f := Gates.power_mult(star)
	var edge_f := 1.0 + Heroes.edge(id, star)
	var gear := GearData.read(save)
	var wlv := GearData.level(gear, String(Dictionary(gear.equipped).get("Weapon", "")))
	var b_dmg := 1.0 + float(bs.damage) * bld
	var b_hp := 1.0 + float(bs.hp) * bld
	var b_hull := 1.0 + float(bs.hull) * bld
	var chart_hp := float(tt.get("hp_mult", 0.0))
	var out: Array = []
	var atk := [["Hero level", 1.0 + float(Heroes.PER_LEVEL.atk) * steps], ["Hero stars", star_f * edge_f],
		["Weapon", 1.0 + float(GearData.SLOT_STAT["Weapon"].per) * wlv], ["Star Chart", float(tb.damage)],
		["Pilot rank", rank], ["Research Lab", 1.0 + float(rb.damage)], ["Buildings", b_dmg]]
	out.append(_ledger_block("Attack", "st_atk", atk, float(gs.damage) * (1.0 + float(rb.damage)) * b_dmg))
	var tough := float(Dictionary(Dictionary(Heroes.ROSTER[id]).build).tough)
	var hp := [["Hero level", 1.0 + Heroes.HP_PER_LEVEL * steps], ["Hero stars", star_f * edge_f],
		["Star Chart", 1.0 + chart_hp], ["Research Lab", 1.0 + float(rb.hp)], ["Buildings", b_hp]]
	out.append(_ledger_block("Hero health", "st_hp", hp, float(gs.hp) / (Heroes.BASE_HP * tough) * (1.0 + float(rb.hp)) * b_hp))
	var fort := [["Hero stars", star_f], ["Star Chart", float(tb.fortress)], ["Pilot rank", rank],
		["Research Lab", 1.0 + float(rb.hull)], ["Buildings", b_hull]]
	out.append(_ledger_block("Base health", "ic_base", fort, float(gs.fortress) * (1.0 + float(rb.hull)) * b_hull))
	return out

static func _ledger_block(what: String, icon: String, rows: Array, total: float) -> Dictionary:
	var prod := 1.0
	for r in rows:
		prod *= float(r[1])
	var other := total / maxf(prod, 0.0001)
	if absf(other - 1.0) >= 0.005:
		rows.append(["Other", other])
	return {"name": what, "icon": icon, "total": total, "rows": rows}

# "+41%" for a factor of 1.41; "–" for nothing (also below 0.5%)
static func ledger_pct(f: float) -> String:
	var p := (f - 1.0) * 100.0
	if absf(p) < 0.5:
		return "–"
	# (rv_w2_polish: under 10% a half step shows, "+4.5%", as the Lab and Chart table under it prints it; it read "+4%")
	if absf(p) < 10.0 and absf(p - roundf(p)) >= 0.05:
		return ("+%.1f%%" % p) if p > 0.0 else ("%.1f%%" % p)
	return ("+%d%%" % roundi(p)) if p > 0.0 else ("%d%%" % roundi(p))

# the blocks as one column: each a head (icon, name, the total "x2.41" in gold) and its sources, each with a thin bar
# for its share of the gain (the log of its factor against the block's: the bars of a block add up to the whole) and
# its number in a fixed-width column (numbers line up)
static func ledger_view(save: Dictionary) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "PowerLedger"
	v.add_theme_constant_override("separation", 8)
	for blk in power_ledger(save):
		var card := PanelContainer.new()
		var cs := card_style(UIKit.CYAN, false).duplicate() as StyleBoxFlat
		cs.content_margin_left = 12.0
		cs.content_margin_right = 12.0
		cs.content_margin_top = 8.0
		cs.content_margin_bottom = 8.0
		card.add_theme_stylebox_override("panel", cs)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 2)
		card.add_child(cv)
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 8)
		head.add_child(pic(UIKit.ic(String(blk.icon), "ic_lab"), 22.0))
		var hn := UIKit.title(String(blk.name).to_upper(), 14, UIKit.TEXT)
		hn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(hn)
		var tot := float(blk.total)
		var tl := UIKit.title("x%.2f" % tot, 16, UIKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		tl.custom_minimum_size = Vector2(70, 0)
		head.add_child(tl)
		cv.add_child(head)
		var whole := maxf(log(maxf(tot, 1.0001)), 0.0001)
		for r in blk.rows:
			var f := float(r[1])
			var on := absf(f - 1.0) >= 0.005
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var nl := UIKit.label(String(r[0]), 13, UIKit.TEXT if on else UIKit.SOFT)
			nl.custom_minimum_size = Vector2(108, 0)
			row.add_child(nl)
			var track := Control.new()
			track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			track.custom_minimum_size = Vector2(0, 18)
			track.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var share := clampf(log(f) / whole, 0.0, 1.0) if f > 1.0 else 0.0
			track.draw.connect(func():
				var y := track.size.y * 0.5 - 3.0
				track.draw_rect(Rect2(0, y, track.size.x, 6), Color(1, 1, 1, 0.06))
				if share > 0.0:
					track.draw_rect(Rect2(0, y, maxf(track.size.x * share, 3.0), 6), Color(UIKit.CYAN, 0.8)))
			row.add_child(track)
			var pl := UIKit.title(ledger_pct(f), 13, (GOOD if f > 1.0 else UIKit.RED) if on else UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
			pl.custom_minimum_size = Vector2(56, 0)
			row.add_child(pl)
			cv.add_child(row)
		v.add_child(card)
	return v
# ==== END W2_POLISH LEDGER ====
