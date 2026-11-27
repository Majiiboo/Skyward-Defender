extends "res://tools/cut_scrap.gd"
# Luna's Star Route pieces (LUNA-BRIEF-star-route.md): art_src/route/route_<name>.webp -> route/<name>.png.
# The platforms and emblems are SOLID (the black outside is keyed from the border, dark insides stay);
# each is cropped to what is painted and scaled to OUT wide. Skips what is not delivered yet.
#   godot --headless --path . --script res://tools/cut_route.gd     (then --import)
# After cutting it prints where the deck's top oval sits in the cut picture, for run_map.gd PLAT_*.

const SOLID := {"platform": 256, "platform_boss": 384, "pad_start": 192,
	"emblem_fight": 128, "emblem_elite": 128, "emblem_heal": 128, "emblem_supply": 128, "emblem_works": 128, "emblem_beacon": 128, "emblem_boss": 128}

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://route"))
	for n in SOLID:
		var path := "res://art_src/route/route_%s.webp" % n
		if not FileAccess.file_exists(path):
			print("route_%s: not delivered yet" % n)
			continue
		var im: Image = _solid(_img(path), 8.0, 20.0)   # her deck is dark graphite: a low threshold keeps it
		var box := im.get_used_rect()
		var cut: Image = im.get_region(box)
		var w := int(SOLID[n])
		cut.resize(w, maxi(1, roundi(float(box.size.y) * w / box.size.x)), Image.INTERPOLATE_LANCZOS)
		cut.save_png(ProjectSettings.globalize_path("res://route/%s.png" % n))
		print("route/%s.png  %dx%d   (painted box on her picture: %s)" % [n, cut.get_width(), cut.get_height(), box])
	quit()
