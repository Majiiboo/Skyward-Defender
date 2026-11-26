extends "res://tools/cut_scrap.gd"
# The NEW commander (LUNA-BRIEF-commander.md, Rudy 2026-11-25: no more old man): four pictures in
# art_src/commander/, the same pose and size, helmet off (calm, urgent) and helmet on (calm, urgent).
# All four are cut with ONE shared crop so they line up when one is swapped for another:
#   ui/commander_calm.png, ui/commander_urgent.png                  her face (story notes, briefings)
#   ui/commander_helmet_calm.png, ui/commander_helmet_urgent.png    helmet on (boss-stage briefings)
# The old man is kept as art_src/scrap/commander_*.webp, no longer cut (cut_scrap skips him now).
#   godot --headless --path . --script res://tools/cut_commander.gd     (then --import)

const NAMES := ["calm", "urgent", "helmet_calm", "helmet_urgent"]
const OUT_H := 256

func _initialize() -> void:
	var imgs := {}
	var box := Rect2i()
	for n in NAMES:
		var path := "res://art_src/commander/commander_%s.webp" % n
		if not FileAccess.file_exists(path):
			print("commander_%s: not delivered" % n)
			continue
		var im: Image = _solid(_img(path))
		imgs[n] = im
		box = im.get_used_rect() if box.size == Vector2i.ZERO else box.merge(im.get_used_rect())
	for n in imgs:
		var cut: Image = imgs[n].get_region(box)
		cut.resize(maxi(1, roundi(float(box.size.x) * OUT_H / box.size.y)), OUT_H, Image.INTERPOLATE_LANCZOS)
		cut.save_png(ProjectSettings.globalize_path("res://ui/commander_%s.png" % n))
		print("ui/commander_%s.png  %dx%d" % [n, cut.get_width(), cut.get_height()])
	quit()
