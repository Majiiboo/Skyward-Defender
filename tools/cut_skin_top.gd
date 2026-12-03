extends "res://tools/cut_ui_art.gd"
# A SKIN'S FIGHT WEAPON, seen from above (Luna job 4, 2026-12-03): she repaints the weapon the fight draws today
# (heroes/<id>/fight/top_<class>.png) in the skin's finish, same shape and angle, on 1024 black:
#   art_src/skins_in/<id>_<skin>_top_weapon.png
#   -> heroes/<id>/skins/<skin>/fight/top_<class>.png   keyed off black, trimmed, scaled to the SAME size as his
#      normal top picture (so his grip and the muzzle stay where hero_fight expects them; hero_fight._top() looks in
#      the worn look's fight folder first)
# Prints each size and writes captures_review/skin_top_<id>_<skin>.png (normal | new, side by side) to compare.
# Run: godot --headless --path . --script res://tools/cut_skin_top.gd   (CUT_ONLY=frost) then --import

const TOP_SRC := "res://art_src/skins_in/"
const SKIN := "neon"

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	var n := 0
	for id in Arsenal.SETS:
		if only != "" and only != String(id):
			continue
		var src := ProjectSettings.globalize_path(TOP_SRC + "%s_%s_top_weapon.png" % [id, SKIN])
		if not FileAccess.file_exists(src):
			continue
		var cls := GearData.weapon_class(String(GearData.CLASS_ITEM.get(String((Arsenal.SETS[id] as Array)[0]), "")))
		var piece := "top_" + ("sidearm" if cls == "twin" else cls)
		var normal := Image.load_from_file(ProjectSettings.globalize_path("res://heroes/%s/fight/%s.png" % [id, piece]))
		if normal == null:
			print(id, ": no normal ", piece)
			continue
		var img := Image.load_from_file(src)
		img.convert(Image.FORMAT_RGBA8)
		var cut := _trim(_solid(img, 8.0, 16.0, 3), 0)
		# match the normal picture's size: same height, the width follows the painting (a check below shows both)
		var want := normal.get_size()
		var s := float(want.y) / cut.get_height()
		cut.resize(maxi(1, roundi(cut.get_width() * s)), want.y, Image.INTERPOLATE_LANCZOS)
		var out := "res://heroes/%s/skins/%s/fight/" % [id, SKIN]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
		_save(cut, out + piece + ".png")
		print("%s %s: normal %s, new %s (width off by %d px)" % [id, piece, want, cut.get_size(), cut.get_width() - want.x])
		var sheet := Image.create(want.x + cut.get_width() + 30, want.y + 20, false, Image.FORMAT_RGBA8)
		sheet.fill(Color(0.16, 0.17, 0.2))
		normal.convert(Image.FORMAT_RGBA8)
		sheet.blend_rect(normal, Rect2i(Vector2i.ZERO, want), Vector2i(10, 10))
		sheet.blend_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()), Vector2i(want.x + 20, 10))
		sheet.save_png(ProjectSettings.globalize_path("res://captures_review/skin_top_%s_%s.png" % [id, SKIN]))
		n += 1
	print("skin weapons cut: ", n)
	quit()
