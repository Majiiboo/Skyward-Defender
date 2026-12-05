extends "res://tools/cut_ui_art.gd"
# WAVE 1 OF THE NEW HEROES (2026-12-05, REVIEW-new-heroes-wave1.md): until Luna paints each hero's full set (turn
# pictures, portrait, pose, fight pieces), his approved CONCEPT (art_src/heroes_new/, one picture on plain black) gives
# him his own face and figure in the MENUS. Nothing is drawn: the concept is only keyed, cropped and scaled.
#   heroes/<id>/turn_1.png     the concept, 640 tall: his ONE menu frame (PilotRig's ring shows a lone frame at every
#                              facing, so he does not turn; never mirrored: his weapon keeps its hand)
#   heroes/<id>/portrait.png   his head and shoulders, a 256 px square
#   art_src/poses/<id>_pose.png  a copy of the concept, so tools/cut_pose.gd cuts his Heroes-page pose the usual way
# In the FIGHT he keeps the stand-in (Heroes.ART_OF, tinted) until heroes/<id>/fight/body.png lands, which is also the
# day he is released to players (Heroes.released).
# Run: godot --headless --path . --script res://tools/cut_new_heroes.gd   (CUT_ONLY=cinder,tusk cuts just those)
#   then CUT_ONLY=<ids> tools/cut_pose.gd, tools/dev/measure_feet.gd and --headless --import --path .

const CSRC := "res://art_src/heroes_new/"
const CONCEPT := {"cinder": "concept_cinder_v2.png", "tusk": "concept_tusk_v2.png", "prism": "concept_prism_alien.png",
	"arc": "concept_arc_v2.png", "solstice": "concept_solstice_spirit.png", "berg": "concept_berg.png"}
# painted dark on black (Cinder: a black salamander): only the true black of the background is keyed
const TIGHT := ["cinder"]
const TARGET_H := 640
const PORTRAIT := 256

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	for id in CONCEPT:
		if only != "" and not only.split(",").has(String(id)):
			continue
		_cut(String(id))
	quit()

func _cut(id: String) -> void:
	var path := ProjectSettings.globalize_path(CSRC + String(CONCEPT[id]))
	if not FileAccess.file_exists(path):
		print("%s: no concept at %s" % [id, path])
		return
	var img := Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	var keyed := _solid(img, 1.0, 6.0, 3) if TIGHT.has(id) else _solid(img)
	var out := "res://heroes/%s/" % id
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var used := keyed.get_used_rect()
	# his one menu frame: the whole figure, 640 tall
	var fr := keyed.get_region(used.grow(6).intersection(Rect2i(Vector2i.ZERO, keyed.get_size())))
	fr.resize(maxi(1, roundi(fr.get_width() * float(TARGET_H) / fr.get_height())), TARGET_H, Image.INTERPOLATE_LANCZOS)
	_save(fr, out + "turn_1.png")
	# the portrait: a square over his head (its middle = the middle of what is solid in the top fifth of the figure)
	var top_h := maxi(roundi(used.size.y * 0.2), 1)
	var sx := 0.0
	var cnt := 0
	for y in range(used.position.y, used.position.y + top_h):
		for x in range(used.position.x, used.end.x):
			if keyed.get_pixel(x, y).a > 0.8:
				sx += x
				cnt += 1
	var cx := roundi(sx / maxf(cnt, 1.0)) if cnt > 0 else used.position.x + used.size.x / 2
	var side := roundi(used.size.y * 0.56)
	var box := Rect2i(cx - side / 2, used.position.y - 6, side, side).intersection(Rect2i(Vector2i.ZERO, keyed.get_size()))
	var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
	sq.blit_rect(keyed, box, Vector2i((side - box.size.x) / 2, 0))
	sq.resize(PORTRAIT, PORTRAIT, Image.INTERPOLATE_LANCZOS)
	_save(sq, out + "portrait.png")
	# the pose: the concept goes to art_src/poses/ for tools/cut_pose.gd (it scales it to these turn frames)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art_src/poses/"))
	DirAccess.copy_absolute(path, ProjectSettings.globalize_path("res://art_src/poses/%s_pose.png" % id))
	print("%s: concept cut (figure %d x %d)" % [id, used.size.x, used.size.y])
