extends SceneTree
# RIG TRACE (rook10): proof that a change to a hero's fight LOOK moved nothing the fight plays with.
# Every fight hero (and every look with its own joints) is flown through the same fixed script of moves (no dice):
# drags left, right, forward and back, shots, hits and the ability, 900 steps of 1/60 s. At every step the point his
# bolts start from (HeroFight.muzzle, both guns for a two-gun hero) is added to a checksum, and the last one is printed.
# Run it before and after a change: the lines must be the same, letter for letter.
#   godot --headless --path . --script res://tools/dev/rig_trace.gd > trace.txt
# (The hit box, speed and damage live in battle.gd and never read the rig: battle.gd only asks it for the muzzle.)

func _initialize() -> void:
	PilotRig.set_gear(Progress.read())
	HeroFight.on = true
	var rows: Array = []
	for id in HeroFight.SETS:
		rows.append([String(id), ""])
	for key in HeroFight.LOOK_SETS:
		rows.append([String(key).get_slice("/", 0), String(key).get_slice("/", 1)])
	for row in rows:
		var id: String = row[0]
		PilotRig.hero = id
		PilotRig.fight_hero = id
		PilotRig.fight_look_dir = "" if row[1] == "" else "res://heroes/%s/skins/%s/fight/" % [id, row[1]]
		PilotRig.held = String(GearData.CLASS_ITEM[String((Arsenal.SETS[id] as Array)[0])])
		HeroFight.warm(id)
		var st := HeroFight.State.new()
		var at := Vector2(240, 700)
		var sum := 0.0
		var last := Vector2.ZERO
		for i in 900:
			var ph := (i / 60) % 6
			var v: Vector2 = [Vector2.ZERO, Vector2(300, 0), Vector2(-300, 0), Vector2(0, -300), Vector2(0, 300), Vector2(210, -120)][ph]
			at += v / 60.0
			st.update(1.0 / 60.0, at, -PI / 2.0 + 0.3 * sin(i * 0.05))
			if i % 14 == 0:
				st.fire(1.0 + float(i % 3))
			if i % 211 == 100:
				st.hit()
			if i % 307 == 200:
				st.do_cast()
			for which in [-1, 0, 1]:
				last = HeroFight.muzzle(st, at, 60.0 * PilotRig.SIZE, which)
				sum += last.x * 1.0001 + last.y * 0.9999
		print("trace %-10s %-6s class %-8s muzzle sum %.4f last (%.4f, %.4f)" % [id, row[1], HeroFight.wclass(), sum, last.x, last.y])
	print("battle PILOT_HEIGHT %s  PilotRig.SIZE %s  HeroFight.SIZE %s" % [load("res://battle.gd").PILOT_HEIGHT, PilotRig.SIZE, HeroFight.SIZE])
	quit()
