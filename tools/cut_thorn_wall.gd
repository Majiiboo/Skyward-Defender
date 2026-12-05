extends "res://tools/cut_ui_art.gd"
# Cuts Luna's Thornwing poison wall (art_src/thornwing_wall, 5 Dec 2026: thorn_wall_seg = a long band of yellow-green
# mist through dark thorny brambles, both ends fading to black; thorn_wall_end = the wall's tip at the gap, facing
# RIGHT, a curled bright-rimmed edge) into fx/boss/thorn_wall_seg.png and thorn_wall_end.png, at twice the size the
# fight draws them. Keying: the mist's glow by brightness (soft edges), the dark brambles kept solid where the mist
# closes round them; both pieces scaled by the SAME factor so their vines match.
# Run: godot --headless --path . --script res://tools/cut_thorn_wall.gd   (then --import)

const WALL_SRC := "res://art_src/thornwing_wall/"
const SEG_H := 140   # the band's height in the file (the fight draws it at half: 70 px)

func _key(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var solid := _solid(img.duplicate(), 40.0, 40.0, 2)   # dark brambles enclosed by bright mist stay opaque
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data(); var s := solid.get_data()
	for i in w * h:
		var m: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		var al: float = clampf((m - 6.0) / 100.0, 0.0, 1.0)
		var as_: float = s[i * 4 + 3] / 255.0
		if as_ >= al:
			d[i * 4 + 3] = int(as_ * 255.0)
		else:
			for c in 3:
				d[i * 4 + c] = int(clampf(d[i * 4 + c] / maxf(al, 0.01), 0.0, 255.0))
			d[i * 4 + 3] = int(al * 255.0)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

func _initialize() -> void:
	var seg := _trim(_key(Image.load_from_file(ProjectSettings.globalize_path(WALL_SRC + "thorn_wall_seg.png"))), 2)
	var end := _trim(_key(Image.load_from_file(ProjectSettings.globalize_path(WALL_SRC + "thorn_wall_end.png"))), 2)
	var f: float = float(SEG_H) / seg.get_height()
	for pair in [[seg, "thorn_wall_seg"], [end, "thorn_wall_end"]]:
		var im: Image = pair[0]
		im.resize(maxi(1, roundi(im.get_width() * f)), maxi(1, roundi(im.get_height() * f)), Image.INTERPOLATE_LANCZOS)
		_save(im, "res://fx/boss/%s.png" % pair[1])
	quit()
