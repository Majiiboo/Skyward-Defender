extends SceneTree
# Pictures of EXPEDITION 1's landed map (run_map.gd _ld_*, REVIEW-exp1land.md). A window, not headless.
#   cp tools/sim_override.cfg override.cfg (own save folder) + [display] 480 x 1040 or 480 x 960
#   EL_SEED=7 EL_STEPS=2 EL_LZ=1 EL_CALL="_dbg_land_sheet|0" EL_CALL_AT=40 EL_SHOTS="60:mid" \
#     godot --path . --script res://tools/dev/exp1land_capture.gd
# EL_SEED: the run's layout. EL_STEPS: stops cleared first (fights won; a station taken). EL_LZ=1: the landing was
# seen (else it plays when the page opens). EL_PICK: which open stop each step takes (index, default 0).
# EL_SCROLL=<px>: the map scrolled there at frame EL_CALL_AT. EL_SHOTS="frame:name,...": saved to
# captures_review/exp1land/<name>.png. EL_STAGE=<n>: the board of stage n (0-based) of the three.
const OUT := "res://captures_review/exp1land/"
var _shots: Dictionary = {}
var _last := 0
var _f := 0
var _call := PackedStringArray()
var _call_at := 30

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("exp1land_capture.gd: no override.cfg with its own save folder: refused")
		quit(1)
		return
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	var save: Dictionary = JSON.parse_string(f.get_as_text())
	save.erase("run")
	save["exped"] = {}
	save["stage_unlocked"] = 40
	var rng := RandomNumberGenerator.new()
	rng.seed = int(OS.get_environment("EL_SEED")) if OS.get_environment("EL_SEED") != "" else 7
	# EL_EXP=n: another expedition's landed map (its kit: exp_land.gd KITS + route/exp<n>/). EL_TESTKIT=n: try a kit cut
	# into route/exp<n>/ before its KITS entry is written (Expedition 1's keep-out zones, the ember accent of SETTLED,
	# no filler table: every piece found); nothing cut there yet: Expedition 1's pictures stand in
	if OS.get_environment("EL_TESTKIT") != "":
		var tn := int(OS.get_environment("EL_TESTKIT"))
		var tk := {"keep_out": ExpLand.KEEP_OUT, "dark": Color(0.34, 0.29, 0.28), "dark_edge": Color(1.0, 0.45, 0.08, 0.72)}
		if not ResourceLoader.exists("res://route/exp%d/ground.png" % tn):
			tk["dir"] = ExpLand.DIR
		ExpLand.test_kits[tn] = tk
	var run := Runs.new_run(int(OS.get_environment("EL_EXP")) if OS.get_environment("EL_EXP") != "" else 1, rng.randi() % 100000 + 1)
	save["run"] = run
	Runs.ensure_map(run)
	for _s in int(OS.get_environment("EL_STAGE")):
		Runs.next_stage(run)
		Runs.ensure_map(run)
	var pick := int(OS.get_environment("EL_PICK"))
	for _n in int(OS.get_environment("EL_STEPS")):
		run.erase("prize")
		run.erase("prize_k")
		var links := Runs.links(run)
		if links.is_empty():
			break
		var j := int(links[pick % links.size()])
		for want in ["fight", "elite", "supply", "rest", "works"]:   # a kind this script can clear
			var ok := false
			for l in links:
				if Runs.kind_at(run, int(run.get("step", 0)) + 1, int(l)) == want and (want != "fight" or pick == 0):
					j = int(l)
					ok = true
					break
			if ok or Runs.kind_at(run, int(run.get("step", 0)) + 1, j) in ["fight", "elite", "supply", "rest", "works"]:
				break
		for k in Runs.route_to(run, j):
			Runs.hop(run, int(k))
		var kind := Runs.go(run, j)
		if Runs.is_fight(kind):
			Runs.fight_done(run, true, 0.8, 0.9, 0.9, {})
		elif kind == "rest":
			Runs.take_rest(run, "hero")
		elif kind == "supply":
			Runs.take_cache(save, run, "coins")
		elif kind == "works":
			Runs.take_works(run, String(Runs.works_offers(run)[0]))
		else:
			break
		run.erase("prize")
		run.erase("prize_k")
	if OS.get_environment("EL_PRIZE") != "1":   # (a new run opens with a free pick: off unless asked for)
		run.erase("prize")
		run.erase("prize_k")
	if OS.get_environment("EL_LZ") == "1":
		run["lz"] = 1
	save["run"] = run
	save["selected_mode"] = "normal"
	Progress.write(save)
	print("run: exp %d stage %d step %d at %d  rows %s" % [int(run.exp), Runs.stage_i(run), int(run.get("step", 0)), int(run.get("at", 0)), str(_kinds(run))])
	for s in OS.get_environment("EL_SHOTS").split(",", false):
		_shots[int(s.get_slice(":", 0))] = s.get_slice(":", 1)
		_last = maxi(_last, int(s.get_slice(":", 0)))
	_call = OS.get_environment("EL_CALL").split("|", false)
	if OS.get_environment("EL_CALL_AT") != "":
		_call_at = int(OS.get_environment("EL_CALL_AT"))
	change_scene_to_file("res://run_map.tscn")

func _kinds(run: Dictionary) -> Array:
	var out: Array = []
	for row in Runs.rows(run):
		var ks: Array = []
		for p in row:
			ks.append(String(p.get("k", "")) + ("!" if bool(p.get("rage", false)) else ""))
		out.append(ks)
	return out

func _process(_d: float) -> bool:
	_f += 1
	var page := current_scene
	if _f == _call_at and page != null:
		if not _call.is_empty() and page.has_method(_call[0]):
			if _call.size() > 1:
				page.call(_call[0], _call[1])
			else:
				page.call(_call[0])
		if OS.get_environment("EL_SCROLL") != "":
			_scroll(page, int(OS.get_environment("EL_SCROLL")))
	if OS.get_environment("EL_DEBUG") == "1" and page != null and _f % 6 == 0 and "_landing" in page:
		print("f%d landing=%s u=%.2f busy=%s amb=%s choices=%d lz=%s" % [_f, page._landing, page._land_u, page._busy, page._amb_on, page._ld_choices().size() if page._ld != null else -1, page.run.has("lz")])
	if _shots.has(_f):
		var name := String(_shots[_f])
		RenderingServer.frame_post_draw.connect(func() -> void:
			var img := root.get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path(OUT + name + ".png"))
			print("saved ", name), CONNECT_ONE_SHOT)
	if _f > _last + 2:
		quit()
	return false

func _scroll(n: Node, px: int) -> void:
	if n is KineticScroll:
		(n as KineticScroll).scroll_to(float(px), false)
	for c in n.get_children():
		_scroll(c, px)
