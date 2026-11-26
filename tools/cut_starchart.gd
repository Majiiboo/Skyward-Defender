extends SceneTree
# Luna's star chart art (LUNA-BRIEF-star-chart.md): art_src/starchart/starchart_<name>.webp -> talents/<name>.png.
# Nothing is keyed (the page draws them as light): resize and rename only. Skips what is not delivered.
#   godot --headless --path . --script res://tools/cut_starchart.gd     (then --import)
const OUT := {"sky_rifle": 768, "sky_dome": 768, "sky_watcher": 768, "sky_hive": 768,
	"star_dim": 128, "star_lit": 128, "star_next": 128, "cap_dim": 128, "cap_lit": 128, "cap_next": 128, "glint": 0}

func _initialize() -> void:
	for n in OUT:
		var src := ProjectSettings.globalize_path("res://art_src/starchart/starchart_%s.webp" % n)
		if not FileAccess.file_exists(src):
			print("starchart_%s: not delivered yet" % n)
			continue
		var im := Image.load_from_file(src)
		im.convert(Image.FORMAT_RGBA8)
		var s := int(OUT[n])
		if s > 0:
			im.resize(s, s, Image.INTERPOLATE_LANCZOS)
		im.save_png(ProjectSettings.globalize_path("res://talents/%s.png" % n))
		print("talents/%s.png  %dx%d" % [n, im.get_width(), im.get_height()])
	quit()
