extends SceneTree
# Which hero portraits are true busts and which are face close-ups (the Heroes column, DESIGN-DECISIONS R8)?
# A bust ends in shoulders that stay inside the picture; a close-up is cut by the picture's own edge: a long run of
# solid pixels along the bottom row, or down a side. Prints one line a picture; reads the PNGs, writes nothing.
#   godot --headless --path . --script res://tools/dev/portrait_probe.gd
# A portrait cut down a side, or right across its foot, belongs in gear.gd COL_SOFT (the soft fade at its cut edges)
# until Luna repaints it.

func _initialize() -> void:
	for id in Heroes.pool():
		var hid := String(id)
		for nm in ["portrait", "portrait_t2", "portrait_t3"]:
			var p := "res://heroes/%s/%s.png" % [Heroes.art_id(hid), nm]
			if not FileAccess.file_exists(p):
				continue
			var im := Image.load_from_file(ProjectSettings.globalize_path(p))
			if im == null:
				continue
			im.convert(Image.FORMAT_RGBA8)
			var w := im.get_width()
			var h := im.get_height()
			var bot := 0
			var top := 0
			var lft := 0
			var rgt := 0
			for x in w:
				if im.get_pixel(x, h - 1).a > 0.5:
					bot += 1
				if im.get_pixel(x, 0).a > 0.5:
					top += 1
			for y in h:
				if im.get_pixel(0, y).a > 0.5:
					lft += 1
				if im.get_pixel(w - 1, y).a > 0.5:
					rgt += 1
			var y0 := 0   # the first painted row (air over the head)
			while y0 < h - 1:
				var n := 0
				for x in w:
					if im.get_pixel(x, y0).a > 0.5:
						n += 1
				if n > 2:
					break
				y0 += 1
			var foot := h - 1   # the last row that is a real edge (the same rule as gear.gd _bust_foot)
			while foot > 0:
				var n2 := 0
				for x in w:
					if im.get_pixel(x, foot).a > 0.5:
						n2 += 1
				if n2 > w / 6:
					break
				foot -= 1
			var side: int = (lft + rgt) * 100 / h
			print("PORTRAIT %-9s %-11s %dx%d  bottom %3d%%  left %3d%%  right %3d%%  top %3d%%  air over head %2d%%  foot %.3f  %s" % [hid, nm, w, h,
				bot * 100 / w, lft * 100 / h, rgt * 100 / h, top * 100 / w, y0 * 100 / h, float(foot + 1) / float(h), "CUT AT A SIDE OR THE TOP" if side > 8 or top * 100 / w > 5 else ""])
	quit()
