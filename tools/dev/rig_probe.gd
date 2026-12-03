extends SceneTree
# RIG PROBE (night round 6): what the hero figure costs a frame in a fight, outside battle.gd (the fight's
# own probe, perf_probe.gd, does not see it). Puts one PilotRigView in fight mode on the screen, moves it
# every frame as the fight does (update, a shot every 6th frame, the muzzle asked three times) and times
# its layers: the figure, the rim copies, the light behind, the front layer, update() and muzzle().
# Headless is enough (the drawing code still runs):
#   cp tools/sim_override.cfg override.cfg      (its own save folder; nothing is written, but to be safe)
#   godot --headless --path . --script res://tools/dev/rig_probe.gd
#   rm override.cfg
# Env: RP_HERO (rook), RP_TIER (4: the star count, picks his look), RP_FRAMES (3600), RP_SHIELD=1 (Aegis band on)

const Timed := preload("res://tools/dev/rig_probe_view.gd")

var _v: Node2D
var _f := 0
var _n := 3600
var _mz_us := 0
var _up_us := 0

func _initialize() -> void:
	var hid := OS.get_environment("RP_HERO") if OS.get_environment("RP_HERO") != "" else "rook"
	var tier := int(OS.get_environment("RP_TIER")) if OS.get_environment("RP_TIER") != "" else 4
	if OS.get_environment("RP_FRAMES") != "":
		_n = int(OS.get_environment("RP_FRAMES"))
	# his gear as a fight sets it (PilotRig.set_gear), from a mid-game save with this hero on duty at this tier
	var sv: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/dev/save_rich.json"))
	var hh: Dictionary = sv.get("hero", {})
	hh["selected"] = hid
	var owned: Array = hh.get("owned", [])
	if not owned.has(hid):
		owned.append(hid)
	hh["owned"] = owned
	var tiers: Dictionary = hh.get("tiers", {})
	tiers[hid] = tier
	hh["tiers"] = tiers
	sv["hero"] = hh
	PilotRig.set_gear(sv)
	_v = Timed.new()
	_v.set("fight", true)
	_v.set("height", 64.0)
	if OS.get_environment("RP_SHIELD") == "1":
		_v.set("shield", 1.0)
	root.add_child(_v)
	print("RIG PROBE hero %s tier %d  fight pieces ready: %s  frames %d" % [hid, tier, str(HeroFight.ready()), _n])

func _process(_d: float) -> bool:
	_f += 1
	var t := float(_f) / 60.0
	var at := Vector2(240.0 + sin(t * 1.3) * 120.0, 760.0 + sin(t * 2.1) * 30.0)
	var t0 := Time.get_ticks_usec()
	_v.call("update", 1.0 / 60.0, at, -PI / 2.0 + sin(t) * 0.2, sin(t * 1.3), 1.0, 0.0, 1.0)
	_up_us += Time.get_ticks_usec() - t0
	if _f % 6 == 0:
		_v.call("fire", 1.0)
	t0 = Time.get_ticks_usec()
	for i in 3:
		_v.call("muzzle")
	_mz_us += Time.get_ticks_usec() - t0
	if _f >= _n:
		var tm: Dictionary = _v.get("times")
		print("average microseconds a frame over %d frames:" % _n)
		print("  update()            %7.1f" % (float(_up_us) / _n))
		print("  muzzle() x3         %7.1f" % (float(_mz_us) / _n))
		for k in ["figure", "rim", "shield", "behind", "front"]:
			print("  %-18s  %7.1f" % [k, float(tm.get(k, 0)) / _n])
		var tot := float(_up_us + _mz_us)
		for k in tm:
			tot += float(tm[k])
		print("  all told            %7.1f" % (tot / _n))
		return true
	return false
