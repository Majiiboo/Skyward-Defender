extends SceneTree
# The bottom-bar icons' TAP ANIMATIONS, big, for checking Luna's moving pieces: the chosen tab icons in a row
# at 220 px inside an off-screen viewport, all tapped at once; a strip of frames through the tap and the idle
# after it is saved (each row = one icon, left to right = time). Needs a window (override.cfg [display] mode=0):
#   cp tools/sim_override.cfg override.cfg ; printf '\n[display]\nwindow/size/mode=0\n' >> override.cfg
#   NAV_KINDS=battle,store NAV_OUT=C:/.../nav_anim.png godot --path . --script res://tools/dev/nav_anim_capture.gd
# (the --write-movie recorder gave blank frames on this PC; this way is the one fight_fit.gd uses)

const CELL := 220
const AT := [0.0, 0.08, 0.16, 0.24, 0.32, 0.42, 0.55, 0.7, 0.9, 1.2, 1.6, 2.2]   # seconds after the tap

var icons: Array[NavIcon] = []
var vp: SubViewport
var t := 0.0
var shot := 0
var strip: Image
var rows := 0

func _initialize() -> void:
	var kinds := OS.get_environment("NAV_KINDS")
	var list: PackedStringArray = (kinds if kinds != "" else "store,heroes,battle,modes,quests").split(",")
	rows = list.size()
	vp = SubViewport.new()
	vp.size = Vector2i(CELL, CELL * rows)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.05, 0.1)
	bg.size = Vector2(CELL, CELL * rows)
	vp.add_child(bg)
	for i in rows:
		var ic := NavIcon.new()
		ic.size = Vector2(CELL, CELL)
		ic.position = Vector2(0, CELL * i)
		vp.add_child(ic)
		ic.setup(String(list[i]))
		icons.append(ic)
	strip = Image.create(CELL * (AT.size() + 1), CELL * rows, false, Image.FORMAT_RGBA8)

func _process(delta: float) -> bool:
	t += 1.0 / 60.0
	if t < 0.5:
		return false
	if shot == 0:
		_grab(0)   # before the tap, the closed icon
		for ic in icons:
			ic.set_open(true, true)
		shot = 1
		t = 0.5
		return false
	var since := t - 0.5
	if shot <= AT.size() and since >= float(AT[shot - 1]):
		_grab(shot)
		shot += 1
	if shot > AT.size():
		var out := OS.get_environment("NAV_OUT")
		strip.save_png(out if out != "" else ProjectSettings.globalize_path("res://captures_review/nav_anim.png"))
		print("nav anim saved")
		return true
	return false

func _grab(i: int) -> void:
	var im := vp.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	strip.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(CELL * i, 0))
