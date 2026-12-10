extends SceneTree
# FIGHT SHEET (rook10): one row a hero, to check three things at a glance: torso, pack and jet fire.
#   left    the rig at rest with its flames, 0.4 of Luna's whole picture, on grey
#   next    her whole picture at the same size
#   right   the REAL fight figure (PilotRigView, fight size 60, with ink, rim and flames) on the fight's dark sky:
#           top strip   eight moves at real size: still, right, left, forward, back, firing, hit, ability
#           below       still / forward / firing, three times bigger (pixels kept)
# Needs a real window (override.cfg with [display] window/size/mode=0).
#   FS_HEROES=rook,nyx,tundra FS_OUT=C:/tmp/sheet.png godot --path . --script res://tools/dev/fight_sheet.gd
#   FS_LOOK=neon (or neon/arcade): every hero in that look's fight pieces; FS_BG=light a pale sky behind the small ones
const ROW_H := 410
const ROW_W := 1540
const POSES := ["rest", "right", "left", "up", "down", "fire", "hit", "cast"]

class Big extends Node2D:
	var st: HeroFight.State
	var whole: Texture2D
	func _draw() -> void:
		var kit: Dictionary = HeroFight.kit_for(PilotRig.fight_hero)
		var org: Vector2 = kit.get("origin", HeroFight.ORIGIN)
		var h := float(kit.get("len", HeroFight.BODY_LEN)) / HeroFight.SIZE
		draw_rect(Rect2(0, 0, 1024, 1024), Color(0.42, 0.44, 0.5))
		draw_rect(Rect2(1024, 0, 1024, 1024), Color.BLACK)
		HeroFight.draw(self, st, org, h, 1.0, Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if whole != null:
			draw_texture(whole, Vector2(1024, 0))

class BigGlow extends Node2D:
	var st: HeroFight.State
	func _draw() -> void:
		var kit: Dictionary = HeroFight.kit_for(PilotRig.fight_hero)
		var org: Vector2 = kit.get("origin", HeroFight.ORIGIN)
		HeroFight.draw_flames(self, st, org, float(kit.get("len", HeroFight.BODY_LEN)) / HeroFight.SIZE, 1.0)

var vp: SubViewport
var heroes: Array = []
var idx := -1
var frames := 0
var holder: Node2D
var sheet: Image
var look := ""

func _initialize() -> void:
	var hs := OS.get_environment("FS_HEROES")
	heroes = Array(hs.split(",")) if hs != "" else HeroFight.SETS.keys()
	look = OS.get_environment("FS_LOOK")
	vp = SubViewport.new()
	vp.size = Vector2i(ROW_W, ROW_H)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	sheet = Image.create(ROW_W, ROW_H * heroes.size(), false, Image.FORMAT_RGBA8)
	PilotRig.set_gear(Progress.read())
	HeroFight.on = true
	_next()

func _pose(st: HeroFight.State, pose: String, at: Vector2) -> void:
	var v := Vector2.ZERO
	match pose:
		"right": v = Vector2(300, 0)
		"left": v = Vector2(-300, 0)
		"up": v = Vector2(0, -300)
		"down": v = Vector2(0, 300)
	var p := at
	for i in 40:
		st.update(0.02, p, -PI / 2.0)
	if pose == "fire":
		st.fire(1.0)
	elif pose == "hit":
		st.hit()
	elif pose == "cast":
		st.do_cast()
	for i in (20 if v != Vector2.ZERO else (3 if pose == "fire" else 8)):
		p += v * 0.02
		st.update(0.02, p, -PI / 2.0)

func _next() -> void:
	idx += 1
	frames = 0
	if holder != null:
		holder.queue_free()
		holder = null
	if idx >= heroes.size():
		var out := OS.get_environment("FS_OUT")
		sheet.save_png(out)
		print("sheet saved ", out)
		quit()
		return
	var id := String(heroes[idx])
	PilotRig.hero = id
	PilotRig.fight_hero = id
	PilotRig.fight_tint = Color.WHITE
	PilotRig.fight_look_dir = ""
	if look != "" and ResourceLoader.exists("res://heroes/%s/skins/%s/fight/body.png" % [id, look]):
		PilotRig.fight_look_dir = "res://heroes/%s/skins/%s/fight/" % [id, look]
	PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[id] as Array)[0])])
	HeroFight.warm(id)
	holder = Node2D.new()
	vp.add_child(holder)
	var bg := ColorRect.new()
	bg.color = Color(0.45, 0.6, 0.8) if OS.get_environment("FS_BG") == "light" else Color(0.02, 0.03, 0.08)
	bg.size = Vector2(ROW_W, ROW_H)
	holder.add_child(bg)
	var kit: Dictionary = HeroFight.kit_for(id)
	var org: Vector2 = kit.get("origin", HeroFight.ORIGIN)
	var big := Big.new()
	big.st = HeroFight.State.new()
	_pose(big.st, "rest", org)
	big.st.update(0.0, org, -PI / 2.0)
	var src := "res://art_src/heroes/%s/fight/%sfight_whole.webp" % [id, id]
	if PilotRig.fight_look_dir != "":
		src = "res://art_src/skins_in/%s_%s_fight_whole.png" % [id, look.get_slice("/", 0)]
	if FileAccess.file_exists(src):
		big.whole = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(src)))
	big.scale = Vector2(0.4, 0.4)
	holder.add_child(big)
	var glow := BigGlow.new()
	glow.st = big.st
	glow.scale = Vector2(0.4, 0.4)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	holder.add_child(glow)
	for i in POSES.size():
		var view := PilotRigView.new()
		view.fight = true
		view.ink = true
		view.height = 60.0
		holder.add_child(view)
		var at := Vector2(860 + i * 84, 58)
		_pose(view.fstate, String(POSES[i]), at)
		view.update(0.0, at, -PI / 2.0, 0.0, 1.0, 0.0)

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5 and idx < heroes.size():
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		# still / forward / firing, three times bigger
		var n := 0
		for i in [0, 3, 5]:
			var cell := img.get_region(Rect2i(818 + i * 84, 6, 84, 100))
			cell.resize(252, 300, Image.INTERPOLATE_NEAREST)
			img.blit_rect(cell, Rect2i(0, 0, 252, 300), Vector2i(830 + n * 236, 110))
			n += 1
		sheet.blit_rect(img, Rect2i(0, 0, ROW_W, ROW_H), Vector2i(0, ROW_H * idx))
		_next()
	return false
