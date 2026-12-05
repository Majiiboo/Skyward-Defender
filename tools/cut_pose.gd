extends "res://tools/cut_ui_art.gd"
# Cuts Luna's SHOWCASE POSES (Rudy, 2026-12-02: "a cool stance in the heroes menu", e.g. Rook holding
# his rifle across his chest so you see the gun from the side) for the Heroes page:
#   art_src/poses/<id>_pose.png (or .webp), the whole hero on plain black
#     -> heroes/<id>/pose.png   keyed off black, cropped tight to the figure (his soles on the
#        bottom edge), scaled to the height of his turn frames' figure, so he stands as tall as now
#   art_src/poses/<id>_t3_pose.(png|webp) -> heroes/<id>/t3/pose.png   (his five-star look's pose)
#   art_src/poses/<id>_<skin>_pose.(png|webp) -> heroes/<id>/skins/<skin>/pose.png   (a themed skin, skins.gd)
#   art_src/poses/<id>_<skin>_portrait.(png|webp) -> heroes/<id>/skins/<skin>/portrait.png   (its roster
#        picture: keyed, trimmed, centred on a square, 256 px, the way cut_heroes.gd cuts portraits)
#   a third name part is a COLOURWAY: <id>_<skin>_<cw>_pose -> heroes/<id>/skins/<skin>/<cw>/pose.png
#        (<id>_basic_<cw> and <id>_five_<cw> / <id>_t3_<cw>: colourways of his basic and five-star looks)
# The Heroes page shows heroes/<id>/pose.png (the earned tier's first) in place of the turn frames,
# standing on the platform and breathing (gear.gd PilotShowcase, PilotRig.pose_path).
# Run: godot --headless --path . --script res://tools/cut_pose.gd   (CUT_ONLY=rook,frost cuts just those heroes;
#   CUT_STEMS=rook_neon cuts just those pictures)
#   then tools/dev/measure_feet.gd (writes hero_feet.gd) and --headless --import --path .

const POSE_SRC := "res://art_src/poses/"
const FRAME_H := 640   # the turn frames' height (cut_heroes.gd TARGET_H)
const PORTRAIT := 256  # a roster picture's side (cut_heroes.gd PORTRAIT)
# looks painted black on black (Neon Runner: a black street outfit): the usual key (anything darker than about
# 31 of 255 counts as background) eats the clothes, so these key only the true black of Luna's background (0)
const TIGHT_KEY_LOOKS := ["neon"]
# single pictures painted black on black (Rook's and Nyx's basic poses: their dark capes fell to the usual key; Rudy 2026-12-04)
const TIGHT_KEY_STEMS := ["rook", "nyx", "rook_basic_veteran", "nyx_basic_veteran", "cinder"]   # (cinder: wave 1's black salamander, tools/cut_new_heroes.gd)   # checked by eye: Orbit and Hollow keep the usual key (the tight one leaves a dark floor smudge)
# pictures checked BY EYE whose closed-in black pockets are background (not on Orbit: his black shadows are pure black too)
const HOLE_STEMS := ["frost_t3", "ember_t3"]
const HOLE_PX := 1500   # a closed-in black pocket at least this big (Luna's 1024 x 1536 picture) is background

func _key(img: Image, look: String, portrait: bool, stem: String = "") -> Image:
	if TIGHT_KEY_LOOKS.has(look) or TIGHT_KEY_STEMS.has(stem):
		return _solid(img, 1.0, 5.0, 3, not portrait)
	# an ice floor or a fire ring can close the outline: big black pockets keyed too, for the listed pictures only
	return _solid(img, 14.0, 34.0, 3, not portrait, HOLE_PX if HOLE_STEMS.has(stem) else 0)

# where a picture of <id>[_<look>[_<cw>]] goes: the base folder, a tier folder (t2, t3), a skin's folder, or a
# colourway's folder inside its look (skins.gd dir_of: skins/<skin>/<cw>/, skins/basic/<cw>/, skins/five/<cw>/)
func _look_dir(id: String, look: String, cw: String = "") -> String:
	var tier := look.length() == 2 and look.begins_with("t") and look.substr(1).is_valid_int()
	if cw != "":
		var sk := "five" if (look == "t3" or look == "five") else look
		return "res://heroes/%s/skins/%s/%s/" % [id, sk, cw]
	if look == "":
		return "res://heroes/%s/" % id
	if tier:
		return "res://heroes/%s/%s/" % [id, look]
	return "res://heroes/%s/skins/%s/" % [id, look]

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	var stems := OS.get_environment("CUT_STEMS")
	var n := 0
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(POSE_SRC)):
		print("no art_src/poses/ folder yet: nothing to cut")
		quit()
		return
	for f in DirAccess.get_files_at(POSE_SRC):
		var is_pose := f.ends_with("_pose.png") or f.ends_with("_pose.webp")
		var is_por := f.ends_with("_portrait.png") or f.ends_with("_portrait.webp")
		if not (is_pose or is_por):
			continue
		var stem := f.get_basename().trim_suffix("_pose").trim_suffix("_portrait")   # "rook", "rook_t3", "rook_neon", "rook_neon_toxic"
		var parts := stem.split("_")
		var id := parts[0]
		var tier := parts[1] if parts.size() > 1 else ""   # the look: t3, a skin, basic, five
		var cw := parts[2] if parts.size() > 2 else ""     # a colourway of that look
		if only != "" and not only.split(",").has(id):
			continue
		if stems != "" and not stems.split(",").has(stem):
			continue
		if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://heroes/" + id)):
			print("skipped %s: no hero called %s" % [f, id])
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(POSE_SRC + f))
		img.convert(Image.FORMAT_RGBA8)
		var out_dir := _look_dir(id, tier, cw)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
		if is_por:
			# a bust fades into black at its bottom: cut that strip off first, so the clothes meet the bottom edge
			# (which the key does not search from) and the black clothes are not keyed away through the fade
			var last_lit := img.get_height() - 1
			while last_lit > img.get_height() / 2:
				var lit_row := false
				for x in range(0, img.get_width(), 2):
					var c := img.get_pixel(x, last_lit)
					if maxf(c.r, maxf(c.g, c.b)) > 40.0 / 255.0:
						lit_row = true
						break
				if lit_row:
					break
				last_lit -= 1
			img = img.get_region(Rect2i(0, 0, img.get_width(), maxi(last_lit - 6, img.get_height() / 2)))
			var por := _key(img, tier, true)
			var pr := por.get_used_rect().grow(4).intersection(Rect2i(Vector2i.ZERO, por.get_size()))
			var p2 := por.get_region(pr)
			var side := maxi(p2.get_width(), p2.get_height())
			var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
			sq.blit_rect(p2, Rect2i(Vector2i.ZERO, p2.get_size()), Vector2i((side - p2.get_width()) / 2, (side - p2.get_height()) / 2))
			sq.resize(PORTRAIT, PORTRAIT, Image.INTERPOLATE_LANCZOS)
			_save(sq, out_dir + "portrait.png")
			n += 1
			continue
		var keyed := _key(img, tier, false, stem)
		if MASK_FROM_BASIC.has(stem):
			keyed = _basic_mask(img, id, keyed)
		var cut := _trim(keyed, 0)
		var want := roundi(FRAME_H * _figure_share(out_dir))
		var s := float(want) / cut.get_height()
		cut.resize(maxi(1, roundi(cut.get_width() * s)), want, Image.INTERPOLATE_LANCZOS)
		_save(cut, out_dir + "pose.png")
		n += 1
	print("poses cut: %d (now run tools/dev/measure_feet.gd and --import)" % n)
	quit()

# colourways Luna painted as an EDIT of the basic pose (same canvas, same outline) whose darkest parts went pure
# black and fell to the key (Rook's Veteran cape, 4 Dec): their outline is taken from the basic pose's own cut
const MASK_FROM_BASIC := ["rook_basic_veteran", "sparks_basic_veteran", "frost_basic_veteran", "hollow_basic_veteran", "nyx_basic_veteran", "ember_basic_veteran", "orbit_basic_veteran", "gizmo_basic_veteran", "tundra_basic_veteran", "inkwell_basic_veteran", "mirage_basic_veteran", "blaze_basic_veteran"]   # every Veteran look is an edit of the basic pose

func _basic_mask(img: Image, id: String, fallback: Image) -> Image:
	var src := POSE_SRC + id + "_pose.png"
	if not FileAccess.file_exists(src):
		src = POSE_SRC + id + "_pose.webp"
	if not FileAccess.file_exists(src):
		return fallback
	var base := Image.load_from_file(ProjectSettings.globalize_path(src))
	base.convert(Image.FORMAT_RGBA8)
	if base.get_size() != img.get_size():
		print("%s: the basic pose is another size, its outline not used" % id)
		return fallback
	var mask := _key(base, "", false, id)
	var out := img.duplicate()
	out.convert(Image.FORMAT_RGBA8)
	for y in out.get_height():
		for x in out.get_width():
			var c: Color = out.get_pixel(x, y)
			c.a = mask.get_pixel(x, y).a
			out.set_pixel(x, y, c)
	return out

# how much of his turn frame's height the figure fills (head to soles), from the frame facing you
func _figure_share(dir: String) -> float:
	var p := dir + "turn_3.png"
	if not FileAccess.file_exists(p):
		p = dir + "turn_1.png"
	if not FileAccess.file_exists(p):
		return 0.97
	var img := Image.load_from_file(ProjectSettings.globalize_path(p))
	img.convert(Image.FORMAT_RGBA8)
	var u := img.get_used_rect()
	return float(u.size.y) / img.get_height()
