class_name Legal
extends RefCounted
# The two sheets a store build must carry (2026-11-25), opened from Settings > About:
#   PRIVACY   what the game does with the player's data (nothing), in plain words, with the public
#             policy's address and the support address when BuildInfo has them.
#   LICENCES  the notices the engine and the fonts oblige us to show: Godot Engine (MIT) and the
#             libraries inside it, and the four fonts (SIL Open Font License 1.1). The fonts' full
#             licence files travel with the game (export presets: include_filter "fonts/*.txt").
# Both are bottom sheets built the way every sheet in the game is (a full-screen layer whose first
# child is the dim button that closes it), so the Android Back button closes them too (AppGuard).

const FONTS := [
	["Inter", "Copyright 2020 The Inter Project Authors (https://github.com/rsms/inter)", "res://fonts/OFL-Inter.txt"],
	["Oxanium", "Copyright 2019 The Oxanium Project Authors (https://github.com/sevmeyer/oxanium)", "res://fonts/OFL-Oxanium.txt"],
	["Exo 2", "Copyright 2013 The Exo 2 Project Authors (https://github.com/googlefonts/Exo-2.0)", "res://fonts/OFL-Exo2.txt"],
	["Orbitron", "Copyright 2018 The Orbitron Project Authors (https://github.com/theleagueof/orbitron), with Reserved Font Name: \"Orbitron\"", "res://fonts/OFL-Orbitron.txt"],
]

const PRIVACY := [
	["No personal data", "Skybound Defender does not collect, store or share any personal information."],
	["No account, no ads, no tracking", "There is no sign-in, no advertising and no analytics in the game."],
	["Plays offline", "The game does not use the internet."],
	["Your progress stays on this device", "Your save is a file on this phone. Uninstalling the game deletes it. Nobody else can see it."],
	["One permission: vibration", "It is used for the short buzz when you or the base are hit. You can turn it off under Fight in Settings."],
	["Children", "The game is not directed at children under 13."],
]

static func show_privacy(host: Control) -> void:
	var v := _sheet(host, "Privacy", "What the game does with your data")
	for row in PRIVACY:
		v.add_child(_row(String(row[0]), String(row[1])))
	if BuildInfo.PRIVACY_URL != "":
		var b := UIKit.teal_button("Read the full policy online", 13)
		b.custom_minimum_size = Vector2(0, 42)
		b.pressed.connect(func(): OS.shell_open(BuildInfo.PRIVACY_URL))
		v.add_child(b)
	if BuildInfo.SUPPORT_EMAIL != "":
		v.add_child(_row("Questions", BuildInfo.SUPPORT_EMAIL))

static func show_licences(host: Control) -> void:
	var v := _sheet(host, "Licences", "The software and fonts inside the game")
	v.add_child(_row("Godot Engine", "This game uses Godot Engine, available under the following license:\n\n" + reflow(Engine.get_license_text())))
	for f in FONTS:
		v.add_child(_row("Font: " + String(f[0]), String(f[1]) + "\nLicensed under the SIL Open Font License, Version 1.1."))
	var ofl := font_licence_text()
	if ofl != "":
		v.add_child(_row("SIL Open Font License 1.1", reflow(ofl)))
	v.add_child(_row("Inside Godot Engine", third_party_list()))
	# the full texts are long: built only when asked for
	var more := UIKit.ghost_button("Show every licence text", 13)
	more.custom_minimum_size = Vector2(0, 42)
	more.pressed.connect(func():
		more.disabled = true
		more.text = "Licence texts"
		var info := Engine.get_license_info()
		var names: Array = info.keys()
		names.sort()
		for n in names:
			v.add_child(_row(String(n), reflow(String(info[n])))))
	v.add_child(more)

# Licence texts come hard-wrapped at 80 letters, which breaks in ugly places on a phone: join the lines of a
# paragraph and let the label wrap them. A line in CAPITALS, a list line or a line after a colon stays its own.
static func reflow(text: String) -> String:
	var out: Array = []
	for para in text.replace("", "").split("

"):
		var cur := ""
		for raw in String(para).split("
"):
			var line := String(raw).strip_edges()
			if line == "":
				continue
			var own: bool = cur == "" or cur.ends_with(":") or (cur == cur.to_upper() and cur.length() < 40) or line.begins_with("-") or line.begins_with("*") or (line.length() > 1 and line[0].is_valid_int() and line[1] in [")", "."])
			if own and cur != "":
				out.append(cur)
				cur = line
			elif cur == "":
				cur = line
			else:
				cur += " " + line
		if cur != "":
			out.append(cur)
		out.append("")
	return "
".join(PackedStringArray(out)).strip_edges()

# "FreeType: FTL", one a line, from the engine's own list
static func third_party_list() -> String:
	var lines: Array = []
	for comp in Engine.get_copyright_info():
		var lic := {}
		for part in comp.get("parts", []):
			lic[String(part.get("license", ""))] = true
		var names: Array = lic.keys()
		names.sort()
		lines.append("%s: %s" % [String(comp.get("name", "")), ", ".join(PackedStringArray(names))])
	return "\n".join(PackedStringArray(lines))

# the Open Font License itself, once (the four files differ only in their first line)
static func font_licence_text() -> String:
	for f in FONTS:
		if FileAccess.file_exists(String(f[2])):
			var t := FileAccess.get_file_as_string(String(f[2]))
			var at := t.find("This Font Software is licensed")
			return t.substr(maxi(at, 0)).strip_edges()
	return ""

static func _row(head: String, body: String) -> Control:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.CARD_HI, 0.5), Color(1, 1, 1, 0.04), 18, 1))
	var m := MarginContainer.new()
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 14)
	for side in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 10)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 4)
	rv.add_child(UIKit.title(head, 15, UIKit.TEXT))
	var l := UIKit.label(body, 12, UIKit.SOFT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(l)
	m.add_child(rv)
	row.add_child(m)
	return row

# the shared bottom sheet: returns the list the rows go into
static func _sheet(host: Control, title: String, sub: String) -> VBoxContainer:
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 30
	host.add_child(layer)
	var dim := Button.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.01, 0.024, 0.055, 0.7)
	for st in ["normal", "hover", "pressed", "focus"]:
		dim.add_theme_stylebox_override(st, ds)
	dim.pressed.connect(func(): UIKit.close_sheet(layer))
	layer.add_child(dim)
	var slider := Control.new()
	slider.set_anchors_preset(Control.PRESET_FULL_RECT)
	slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(slider)
	var sheet := PanelContainer.new()
	var ss := UIKit.box(UIKit.CARD, Color(1, 1, 1, 0.06), 28)
	ss.corner_radius_bottom_left = 0
	ss.corner_radius_bottom_right = 0
	ss.content_margin_left = 16
	ss.content_margin_right = 16
	ss.content_margin_top = 14
	ss.content_margin_bottom = 18
	sheet.add_theme_stylebox_override("panel", ss)
	sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	slider.add_child(sheet)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	sheet.add_child(v)
	v.add_child(UIKit.sheet_grip())
	v.add_child(UIKit.popup_title(title))
	v.add_child(UIKit.label(sub, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(0, minf(host.size.y * 0.62, 560.0))
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	sc.add_child(list)
	UIKit.smooth_scroll(sc)
	# a drawer like every house sheet (2026-12-02 motion pass): drag it down by its handle or head to close it, the
	# list hands the drag over at its top; it rises and leaves the same way (sheet_drag.gd)
	ss.content_margin_bottom += SheetDrag.LIP
	sheet.offset_bottom = SheetDrag.LIP
	sheet.set_meta("lip", true)
	layer.set_meta("slider", slider)
	layer.set_meta("panel", sheet)
	var drag := SheetDrag.attach(layer, dim, slider, sheet, sc, func(): UIKit.close_sheet(layer))
	dim.modulate.a = 0.0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.16 if Perf.lite() else 0.26)
	drag.rise()
	var ok := UIKit.gold_button("CLOSE", 15)
	ok.custom_minimum_size = Vector2(0, 48)
	ok.pressed.connect(func(): UIKit.close_sheet(layer))
	v.add_child(ok)
	return list
