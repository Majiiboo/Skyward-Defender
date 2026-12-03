extends "res://tools/cut_ui_art.gd"
# Cuts Luna's NEW bottom-bar icons (round 4; brief: Desktop "Luna to-do 3 Dec/9 bottom bar icons").
# She sends, per tab, one whole picture and 2-3 moving pieces, all on a 1024 canvas on black, every piece
# at the SAME size and place as in the whole picture:
#   art_src/nav4/nav4_<tab>.png|webp   and   nav4_<tab>_<piece>.png|webp   (a .webp wins over a .png)
# Each picture is keyed off black (dark insides kept, like cut_nav3), every file of one icon gets the SAME
# square crop (the union of that icon's pictures), so the pieces still stack exactly, then all are scaled
# to PX (the nav3 size the bar already draws) -> icons/nav4/<tab>.png, icons/nav4/<tab>_<piece>.png.
# A tab with only the whole picture is fine: NavIcon then plays its "whole picture" pop and glow.
# NavIcon (nav_icon.gd) picks nav4 for a tab as soon as icons/nav4/<tab>.png is imported, else nav3.
# Run: godot --headless --path . --script res://tools/cut_nav4.gd   (then --headless --import --path .)
# CUT_ONLY=<tab> cuts one tab.

const SRCN := "res://art_src/nav4/"
const OUTN := "res://icons/nav4/"
const PX := 192
const SETS := {   # keep in step with NavIcon.PARTS4
	"store": ["", "_body", "_lid", "_gem"],
	"heroes": ["", "_helmet", "_visor"],
	"battle": ["", "_left", "_right", "_target"],
	"modes": ["", "_planet", "_ring_back", "_ring_front"],
	"quests": ["", "_scroll", "_medal", "_ribbon"],
}

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTN))
	var only := OS.get_environment("CUT_ONLY")
	for icon in SETS:
		if only != "" and only != icon:
			continue
		var cuts := {}
		var u := Rect2i()
		var missing: Array[String] = []
		for suf in SETS[icon]:
			var p: String = SRCN + "nav4_%s%s.webp" % [icon, suf]
			if not FileAccess.file_exists(p):
				p = SRCN + "nav4_%s%s.png" % [icon, suf]
			if not FileAccess.file_exists(p):
				missing.append("nav4_%s%s" % [icon, suf])
				continue
			var c := _solid(_img(p), 14.0, 30.0, 2)
			cuts[suf] = c
			var r := c.get_used_rect()
			u = r if u.size == Vector2i.ZERO else u.merge(r)
		if cuts.is_empty():
			print(icon, ": no pictures yet (nav3 stays)")
			continue
		var side := maxi(u.size.x, u.size.y) + 8
		var org := u.position + u.size / 2 - Vector2i(side, side) / 2
		for suf in cuts:
			var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
			sq.blit_rect(cuts[suf], Rect2i(org, Vector2i(side, side)), Vector2i.ZERO)
			sq.resize(PX, PX, Image.INTERPOLATE_LANCZOS)
			sq.save_png(ProjectSettings.globalize_path(OUTN + icon + suf + ".png"))
		var note := "" if missing.is_empty() else "   missing: " + ", ".join(missing)
		if not cuts.has(""):
			note += "   (NO whole picture: the bar will not use this tab's nav4 set)"
		elif cuts.size() < SETS[icon].size():
			note += "   (pieces incomplete: the bar plays the whole-picture pop)"
		print(icon, ": ", cuts.size(), " pictures, crop ", Rect2i(org, Vector2i(side, side)), note)
	quit()

func _img(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img
