extends SceneTree
# A LOOK NEXT TO THE BASIC ONE IN THE FIGHT (2026-12-04): one picture per hero, his fight figure (HeroFight) in the
# same moves twice, top row in his normal pieces, bottom row in a skin's (LOOK_SETS), so a fitted look can be
# judged against the one that is right. Moves: rest, right, left, climb, back up, fire, fire again (the second gun
# of two), the ability. A cyan cross marks where his bolts start (HeroFight.muzzle; both guns when he carries two,
# the one that just fired brighter), with a short line where they go. Under the big rows, both looks at the size
# the fight draws him (battle.gd PILOT_HEIGHT x PilotRig.SIZE), firing.
# Needs a real window (override.cfg [display] window/size/mode=0) and the pieces imported.
#   LS_HERO=rook LS_LOOK=neon LS_OUT=C:/.../rook.png godot --path . --script res://tools/dev/look_sheet.gd
#   LS_MARK=0 hides the muzzle crosses.

const CELL := Vector2(250, 330)
const H := 230.0                   # the review size (fight_capture.gd's default)
const GAME_H := 60.0 * 1.12        # the size in the fight
const MOVES := ["rest", "right", "left", "up", "down", "fire", "fire2", "cast"]

class Fig extends Node2D:
	var hero := ""
	var dir := ""                  # the look's fight folder ("" = his normal pieces)
	var st := HeroFight.State.new()
	var at := Vector2.ZERO
	var h := 230.0
	var glow := false              # the flames pass (drawn added, like the fight's front layer)
	var mark := true

	func _draw() -> void:
		PilotRig.fight_hero = hero
		PilotRig.fight_look_dir = dir
		if glow:
			HeroFight.draw_flames(self, st, at, h, 1.0)
			return
		HeroFight.draw(self, st, at, h, 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not mark:
			return
		var guns := [0, 1] if HeroFight.wclass() == "twin" else [-1]
		for g in guns:
			var m := HeroFight.muzzle(st, at, h, g)
			var hot: bool = g == -1 or g == st.shot
			var col := Color(0.2, 1.0, 1.0, 1.0 if hot else 0.45)
			var r := maxf(3.0, h / 30.0)
			draw_line(m - Vector2(r, 0), m + Vector2(r, 0), col, 2.0)
			draw_line(m - Vector2(0, r), m + Vector2(0, r), col, 2.0)
			draw_line(m, m + Vector2(0, -h * 0.35), Color(col, 0.35 if hot else 0.15), 1.5)

var vp: SubViewport
var frames := 0

func _pose(hero: String, dir: String, move: String) -> HeroFight.State:
	PilotRig.fight_hero = hero
	PilotRig.fight_look_dir = dir
	var s := HeroFight.State.new()
	var p := Vector2(500, 500)
	for i in 60:   # a second of hanging still first
		s.update(0.02, p, -PI / 2.0)
	var v := Vector2.ZERO
	match move:
		"right": v = Vector2(300, 0)
		"left": v = Vector2(-300, 0)
		"up": v = Vector2(0, -300)
		"down": v = Vector2(0, 300)
	if move == "fire" or move == "fire2":
		s.fire(1.0)
		if move == "fire2":
			for i in 6:
				s.update(0.02, p, -PI / 2.0)
			s.fire(1.0)
	elif move == "cast":
		s.do_cast()
	for i in (20 if v != Vector2.ZERO else (12 if move == "cast" else 3)):
		p += v * 0.02
		s.update(0.02, p, -PI / 2.0)
	return s

func _fig(hero: String, dir: String, st: HeroFight.State, at: Vector2, h: float, mark: bool) -> void:
	for g in [false, true]:
		var f := Fig.new()
		f.hero = hero
		f.dir = dir
		f.st = st
		f.at = at
		f.h = h
		f.glow = g
		f.mark = mark
		if g:
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			f.material = mat
		vp.add_child(f)

func _initialize() -> void:
	var hero := OS.get_environment("LS_HERO")
	var look := OS.get_environment("LS_LOOK")
	var mark := OS.get_environment("LS_MARK") != "0"
	PilotRig.hero = hero
	PilotRig.fight_hero = hero
	PilotRig.fight_tint = Color.WHITE
	PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[hero] as Array)[0])])
	HeroFight.on = true
	var dirs := ["", "res://heroes/%s/skins/%s/fight/" % [hero, look]]
	for d in dirs:
		PilotRig.fight_look_dir = d
		HeroFight.warm(hero)
	vp = SubViewport.new()
	vp.size = Vector2i(int(CELL.x) * MOVES.size(), int(CELL.y) * 2 + 140)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	root.add_child(vp)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.1)
	bg.size = Vector2(vp.size)
	vp.add_child(bg)
	for row in 2:
		for col in MOVES.size():
			var st := _pose(hero, dirs[row], MOVES[col])
			var at := Vector2(CELL.x * (col + 0.5), CELL.y * row + CELL.y * 0.47)
			_fig(hero, dirs[row], st, at, H, mark)
	# at fight size: normal and look, at rest and firing, side by side
	var x := 60.0
	for row in 2:
		for mv in ["rest", "fire", "right"]:
			_fig(hero, dirs[row], _pose(hero, dirs[row], mv), Vector2(x, CELL.y * 2 + 60), GAME_H, false)
			x += 70.0
		x += 60.0

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 6:
		var out := OS.get_environment("LS_OUT")
		vp.get_texture().get_image().save_png(out)
		print("sheet saved ", out)
		quit()
	return false
