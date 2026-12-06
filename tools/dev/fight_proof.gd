extends SceneTree
# PROOF PICTURES of a fight hero (HeroFight), as in REVIEW-new-heroes-fight.md (2026-12-05, wave 1):
#   FP_MODE=proof: Luna's whole picture | the rig at rest at the same size | up to three real-fight crops
#                  (look_fight.gd's <out>_N_hero.png files, FP_SHOTS="a.png,b.png,c.png")
#   FP_MODE=moves: one row of moves (rest, right, left, climb, back up, fire, heavy shot, hit, ability), and under
#                  it the hero at fight size beside FP_PEERS (default frost,ember) at rest and firing: the same
#                  size rule, head top to boot soles
# Needs a real window (override.cfg [display] window/size/mode=0) and the pieces imported.
#   FP_HERO=cinder FP_MODE=moves FP_OUT=C:/.../cinder_moves.png godot --path . --script res://tools/dev/fight_proof.gd

const MOVES := ["rest", "right", "left", "up", "down", "fire", "heavy", "hit", "cast"]
const CELL := Vector2(240, 330)
const H := 230.0
const GAME_H := 60.0 * 1.12        # the size the fight draws him (battle.gd PILOT_HEIGHT x PilotRig.SIZE)

class Fig extends Node2D:
	var hero := ""
	var st := HeroFight.State.new()
	var at := Vector2.ZERO
	var h := 230.0
	var glow := false
	var aura := false
	var edge := false

	func _draw() -> void:
		PilotRig.fight_hero = hero
		PilotRig.fight_look_dir = ""
		PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[hero] as Array)[0])])
		if aura:   # (behind him, as light: a hero's own aura and edge light, as PilotRigView draws them in the fight)
			HeroFight.draw_aura(self, st, at, h, 1.0)
		elif edge:
			HeroFight.draw_edge(self, st, at, h, 1.0)
		elif glow:
			HeroFight.draw_flames(self, st, at, h, 1.0)
		else:
			HeroFight.draw(self, st, at, h, 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

var vp: SubViewport
var frames := 0

func _pose(hero: String, move: String) -> HeroFight.State:
	PilotRig.fight_hero = hero
	PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[hero] as Array)[0])])
	var s := HeroFight.State.new()
	var p := Vector2(500, 500)
	for i in 60:
		s.update(0.02, p, -PI / 2.0)
	var v := Vector2.ZERO
	match move:
		"right": v = Vector2(300, 0)
		"left": v = Vector2(-300, 0)
		"up": v = Vector2(0, -300)
		"down": v = Vector2(0, 300)
	var n := 3
	match move:
		"fire": s.fire(1.0)
		"heavy": s.fire(2.5)
		"hit":
			s.hit()
			n = 4
		"cast":
			s.do_cast()
			n = 12
	if v != Vector2.ZERO:
		n = 20
	for i in n:
		p += v * 0.02
		s.update(0.02, p, -PI / 2.0)
	return s

func _fig(hero: String, st: HeroFight.State, at: Vector2, h: float) -> void:
	for g in ["aura", "edge", "body", "glow"]:
		var f := Fig.new()
		f.hero = hero
		f.st = st
		f.at = at
		f.h = h
		f.glow = g == "glow"
		f.aura = g == "aura"
		f.edge = g == "edge"
		if g == "edge":
			f.material = HeroFight.edge_material()
		elif g != "body":
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			f.material = mat
		vp.add_child(f)

func _tex_rect(tx: Texture2D, r: Rect2) -> void:
	var t := TextureRect.new()
	t.texture = tx
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.position = r.position
	t.size = r.size
	vp.add_child(t)

func _initialize() -> void:
	var hero := OS.get_environment("FP_HERO")
	PilotRig.hero = hero
	PilotRig.fight_hero = hero
	PilotRig.fight_tint = Color.WHITE
	PilotRig.fight_look_dir = ""
	HeroFight.on = true
	var peers: Array = Array((OS.get_environment("FP_PEERS") if OS.get_environment("FP_PEERS") != "" else "frost,ember").split(","))
	for id in [hero] + peers:
		PilotRig.fight_hero = String(id)
		PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[String(id)] as Array)[0])])
		HeroFight.warm(String(id))
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.1)
	vp.add_child(bg)
	if OS.get_environment("FP_MODE") == "proof":
		var ph := 520.0
		var shots: Array = Array(OS.get_environment("FP_SHOTS").split(",", false))
		vp.size = Vector2i(int(ph) * (2 + shots.size()), int(ph))
		var kit: Dictionary = HeroFight.kit_for(hero)
		var ln := float(kit.get("len", HeroFight.BODY_LEN))
		var org: Vector2 = kit.get("origin", HeroFight.ORIGIN)
		# the whole picture at the scale that makes his length fill SIZE of a rig drawn ph tall: the same scale both panels
		var k := ph * HeroFight.SIZE / ln
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://art_src/heroes/%s/fight/%sfight_whole.webp" % [hero, hero]))
		var at := Vector2(ph * 0.5, ph * 0.5)
		_tex_rect(ImageTexture.create_from_image(img), Rect2(at - org * k, Vector2(1024, 1024) * k))
		var grey := ColorRect.new()
		grey.color = Color(0.42, 0.44, 0.5)
		grey.position = Vector2(ph, 0)
		grey.size = Vector2(ph, ph)
		vp.add_child(grey)
		_fig(hero, _pose(hero, "rest"), Vector2(ph * 1.5, ph * 0.5), ph)
		for i in shots.size():
			var si := Image.load_from_file(String(shots[i]))
			_tex_rect(ImageTexture.create_from_image(si), Rect2(Vector2(ph * (2 + i), 0), Vector2(ph, ph)))
	else:
		vp.size = Vector2i(int(CELL.x) * MOVES.size(), int(CELL.y) + 150)
		for col in MOVES.size():
			_fig(hero, _pose(hero, MOVES[col]), Vector2(CELL.x * (col + 0.5), CELL.y * 0.5), H)
		var x := 60.0
		for id in [hero] + peers:
			for mv in ["rest", "fire"]:
				_fig(String(id), _pose(String(id), mv), Vector2(x, CELL.y + 75), GAME_H)
				x += 70.0
			x += 50.0
	bg.size = Vector2(vp.size)

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 6:
		var out := OS.get_environment("FP_OUT")
		vp.get_texture().get_image().save_png(out)
		print("proof saved ", out)
		quit()
	return false
