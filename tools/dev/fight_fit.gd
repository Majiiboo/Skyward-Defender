extends SceneTree
# FIT CHECK of a fight hero (HeroFight) against Luna's approved whole picture, at the whole picture's own size:
#   left   the rig at rest on grey (gaps at the joints and black fringes show here)
#   middle her whole picture with the rig laid over it half see-through (size and place of every piece)
#   right  her whole picture alone
# Needs a real window (override.cfg with [display] window/size/mode=0) and the pieces cut and imported.
#   FIT_HERO=tundra FIT_OUT=C:/tmp/tundra_fit.png godot --path . --script res://tools/dev/fight_fit.gd
#   FIT_MARK=1 draws a cross on every pivot; FIT_ALPHA (0.5) how solid the rig lies over the whole;
#   FIT_POSE=right|left|up|down|fire|hit|cast puts him in a move instead of at rest; FIT_T seconds of idle first.

class Board extends Node2D:
	var id := ""
	var whole: Texture2D
	var st := HeroFight.State.new()
	var mark := false
	var over := 0.5

	func _draw() -> void:
		var kit: Dictionary = HeroFight.kit_for(id)
		var org: Vector2 = kit.get("origin", HeroFight.ORIGIN)
		var h := float(kit.get("len", HeroFight.BODY_LEN)) / HeroFight.SIZE   # one rig pixel = one pixel of the whole
		draw_rect(Rect2(0, 0, 1024, 1024), Color(0.42, 0.44, 0.5))
		draw_rect(Rect2(1024, 0, 2048, 1024), Color.BLACK)
		HeroFight.draw(self, st, org, h, 1.0, Color.WHITE)
		# (the flames are light: the Glow child draws them, added on top)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_texture(whole, Vector2(1024, 0))
		HeroFight.draw(self, st, org + Vector2(1024, 0), h, over, Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_texture(whole, Vector2(2048, 0))
		if mark:
			for key in kit:
				var v: Variant = kit[key]
				if v is Dictionary and (v as Dictionary).has("at"):
					_cross((v as Dictionary).at, Color(1, 0.2, 0.2))
			for ex in kit.get("extras", []):
				_cross(ex.at, Color(1, 0.9, 0.1))
			for j in kit.get("jets", []):
				_cross(j, Color(0.2, 1, 0.4))
			_cross(org, Color(1, 1, 1))

	func _cross(p: Vector2, col: Color) -> void:
		for off in [Vector2.ZERO, Vector2(1024, 0), Vector2(2048, 0)]:
			var q: Vector2 = p + off
			draw_line(q - Vector2(9, 0), q + Vector2(9, 0), col, 2.0)
			draw_line(q - Vector2(0, 9), q + Vector2(0, 9), col, 2.0)

class Glow extends Node2D:
	var board: Board

	func _draw() -> void:
		var kit: Dictionary = HeroFight.kit_for(board.id)
		var org: Vector2 = kit.get("origin", HeroFight.ORIGIN)
		HeroFight.draw_flames(self, board.st, org, float(kit.get("len", HeroFight.BODY_LEN)) / HeroFight.SIZE, 1.0)

var vp: SubViewport
var board: Board
var frames := 0

func _initialize() -> void:
	var id := OS.get_environment("FIT_HERO")
	PilotRig.hero = id
	PilotRig.fight_hero = id
	var look := OS.get_environment("FIT_LOOK")   # FIT_LOOK=neon: a skin's fight pieces and joints (LOOK_SETS) against art_src/skins_in/<id>_<look>_fight_whole.png
	if look != "":
		PilotRig.fight_look_dir = "res://heroes/%s/skins/%s/fight/" % [id, look]
	PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[id] as Array)[0])])
	HeroFight.on = true
	HeroFight.warm(id)
	vp = SubViewport.new()
	vp.size = Vector2i(3072, 1024)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	board = Board.new()
	board.id = id
	board.mark = OS.get_environment("FIT_MARK") == "1"
	if OS.get_environment("FIT_ALPHA") != "":
		board.over = float(OS.get_environment("FIT_ALPHA"))
	var src := "res://art_src/heroes/%s/fight/%sfight_whole.webp" % [id, id]
	if look != "":
		src = "res://art_src/skins_in/%s_%s_fight_whole.png" % [id, look]
	if OS.get_environment("FIT_SRC") != "":   # a whole picture kept elsewhere (Rook's Neon: art_src/skins_try/rook_neon_try3/)
		src = OS.get_environment("FIT_SRC")
	var img := Image.load_from_file(ProjectSettings.globalize_path(src))
	board.whole = ImageTexture.create_from_image(img)
	var kit: Dictionary = HeroFight.kit_for(id)
	var at: Vector2 = kit.get("origin", HeroFight.ORIGIN)
	var idle := float(OS.get_environment("FIT_T")) if OS.get_environment("FIT_T") != "" else 0.0
	var n := 0
	while n * 0.02 < idle:
		board.st.update(0.02, at, -PI / 2.0)
		n += 1
	var pose := OS.get_environment("FIT_POSE")
	if pose != "":
		# the state only knows how fast its point moves: walk the point, then draw him back at his own place
		var v := Vector2.ZERO
		match pose:
			"right": v = Vector2(300, 0)
			"left": v = Vector2(-300, 0)
			"up": v = Vector2(0, -300)
			"down": v = Vector2(0, 300)
		var p := at
		board.st.update(0.02, p, -PI / 2.0)
		if pose == "fire":
			board.st.fire(1.0)
		elif pose == "hit":
			board.st.hit()
		elif pose == "cast":
			board.st.do_cast()
		for i in (20 if v != Vector2.ZERO else 5):
			p += v * 0.02
			board.st.update(0.02, p, -PI / 2.0)
	vp.add_child(board)
	var glow := Glow.new()
	glow.board = board
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	vp.add_child(glow)

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 6:
		var out := OS.get_environment("FIT_OUT")
		vp.get_texture().get_image().save_png(out)
		print("fit saved ", out)
		quit()
	return false
