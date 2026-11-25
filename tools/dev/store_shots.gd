extends SceneTree
# GOOGLE PLAY SCREENSHOTS: one real capture of the real game per run, at 1080 x 1920.
# Do not run this by hand; run tools/dev/store_shots.sh, which makes all eight and looks after
# the separate save folder. This script refuses to start without that folder (override.cfg).
#
# HOW THE SIZE IS DONE. The game is laid out 480 wide and stretched (canvas_items / expand), so a
# 1080 x 1920 window draws the same layout 2.25 times bigger, sharp (text and art are drawn at that
# size, nothing is scaled up afterwards). Windows will not open a window taller than the monitor,
# so a few frames in we raise the window's size limit and ask for 1080 x 1920 again: the window
# then hangs off the bottom of the screen but is drawn in full, and the picture is read straight
# from it (root.get_texture()). --write-movie is NOT used: on a monitor shorter than 1920 it
# silently squashes a shorter window into a 1920 frame.
#
# Env: SHOT = home | heroes | base | weapon | modes | campaign | fight | boss | cards
#      SHOT_OUT = folder for the PNG (a Windows-style path, C:/...)   SHOT_NAME = file name without .png
# Optional, for trying things out: SHOT_STAGE, SHOT_HERO, SHOT_EVO (evolution ids, comma list),
#      SHOT_FROM / SHOT_TO (seconds of the fight to choose the frame from), SHOT_SEED,
#      SHOT_ALTS=n (also save the n next-best frames into <SHOT_OUT>/alternates), SHOT_WAIT (frames),
#      SHOT_CARDS (three card ids for the pick), SHOT_SWIVEL (turn of the hero on the stand, -1..1)

const W := 1080
const H := 1920
const SAVE_SRC := "res://tools/dev/store_shots_save.json"
const DT := 1.0 / 30.0

# what each picture is. "stage" / "hero" go into the save before the game starts.
const SHOTS := {
	"home":     {"kind": "hub", "stage": 36, "hero": "ember", "wait": 130},   # 36 = the Crystal World, the brightest planet
	"heroes":   {"kind": "hub", "hero": "ember", "nav": ["NavGear", "res://gear.tscn"], "meta": {"gear_page": 0}, "swivel": "0", "wait": 170},
	"base":     {"kind": "hub", "hero": "ember", "nav": ["NavGear", "res://gear.tscn"], "meta": {"gear_page": 1}, "wait": 150},
	"weapon":   {"kind": "hub", "hero": "ember", "nav": ["NavGear", "res://gear.tscn"], "meta": {"gear_page": 0}, "call": "_dbg_weapons", "wait": 190},
	"modes":    {"kind": "hub", "hero": "ember", "nav": ["NavModes", "res://modes.tscn"], "wait": 150},
	"campaign": {"kind": "scene", "scene": "res://stage_map.tscn", "stage": 31, "wait": 110},   # 31: two planets, a boss node and a planet name in view
	"fight":    {"kind": "battle", "stage": 45, "hero": "ember", "evo": "railstorm,guardian_wing,thunder_lance", "from": 30.0, "to": 95.0, "seed": 7},
	# a hero a little under the stage, or the boss is gone in two seconds
	"boss":     {"kind": "battle", "stage": 30, "hero": "sparks", "evo": "storm_volley,guardian_wing", "seed": 11, "boss": true},
	# the pick an evolution opens: a bond first, then two of the hero's evolutions, as the game deals them
	# (it never mixes an evolution in among ordinary cards). Cards with long texts spill out of the
	# card today (Railshot, Guardian Wing, the hero signatures): these three fit.
	"cards":    {"kind": "battle", "stage": 31, "hero": "nyx", "evo": "", "from": 22.0, "to": 60.0, "seed": 5,
		"cards": "carrier_strike,storm_volley,thunder_lance", "evo_pick": true},
}

# evolutions the stand-in player takes when the ones the picture asks for are not on offer, best first
const EVO_LIKES := ["thunder_lance", "guardian_wing", "storm_volley", "railstorm", "cluster_storm", "gem_barrage", "prism_shot", "afterburner"]
# a boss picture: the seconds to choose the frame from, counted from the moment the boss can be hurt
const BOSS_FROM := 1.5
const BOSS_TO := 40.0
# cards the stand-in player likes, best first (anything else: the first card offered)
const LIKES := ["burst_fire", "split_shot", "piercing_rounds", "seeker", "chain_spark", "ricochet", "shrapnel", "overdrive",
	"rapid_pulse", "heavy_bolts", "killer_instinct", "heavy_caliber", "hair_trigger", "drone_barrage", "reinforced_hull", "shield_recharge", "aegis"]

var shot := ""
var spec := {}
var out_dir := ""
var out_name := ""
var frame := 0
var started := -1          # the frame the game scene was opened on (-1 = still sizing the window)
var _navved := false
var _called := false
var _done := false
# fights
var _evos: Array = []
var _best: Array = []      # [{score, img, t}] the best frames so far, best first
var _keep := 1
var _from := 0.0
var _to := 0.0
var _cards_at := -1        # frame the card pick was opened on
var _seeded := false
var _boss_t0 := -1.0       # the second of the fight the boss could first be hurt

func _env(k: String, fallback: String = "") -> String:
	var v := OS.get_environment(k)
	return v if v != "" else fallback

func _fail(msg: String) -> void:
	push_error("store_shots: " + msg)
	printerr("store_shots: " + msg)
	_done = true
	quit(1)

func _initialize() -> void:
	shot = _env("SHOT")
	out_dir = _env("SHOT_OUT")
	out_name = _env("SHOT_NAME", shot)
	if not SHOTS.has(shot):
		_fail("SHOT must be one of %s" % ", ".join(SHOTS.keys()))
		return
	if out_dir == "":
		_fail("SHOT_OUT (the folder for the pictures) is not set")
		return
	# never touch the real save: stop unless override.cfg gives this run its own save folder
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		_fail("no override.cfg with a separate save folder; run tools/dev/store_shots.sh")
		return
	spec = SHOTS[shot].duplicate(true)
	if _env("SHOT_STAGE") != "":
		spec["stage"] = int(_env("SHOT_STAGE"))
	if _env("SHOT_HERO") != "":
		spec["hero"] = _env("SHOT_HERO")
	if OS.has_environment("SHOT_EVO"):
		spec["evo"] = _env("SHOT_EVO")
	if _env("SHOT_WAIT") != "":
		spec["wait"] = int(_env("SHOT_WAIT"))
	if _env("SHOT_CARDS") != "":
		spec["cards"] = _env("SHOT_CARDS")
	_from = float(_env("SHOT_FROM", str(spec.get("from", 0.0))))
	_to = float(_env("SHOT_TO", str(spec.get("to", 0.0))))
	_keep = 1 + int(_env("SHOT_ALTS", "0"))
	for id in String(spec.get("evo", "")).split(",", false):
		_evos.append(id)
	DirAccess.make_dir_recursive_absolute(out_dir)
	_write_save()

# the made-up player, plus the housekeeping that keeps every once-only pop-up off the screen
func _write_save() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_SRC))
	if typeof(d) != TYPE_DICTIONARY:
		_fail("cannot read " + SAVE_SRC)
		return
	d.erase("_note")
	d["dev_mode"] = false
	if String(spec.kind) == "battle":
		d["dmg_numbers"] = false   # Settings > Fight > damage numbers: off, so the art is not buried under figures
	if spec.has("stage"):
		d["selected_stage"] = int(spec.stage)
	if spec.has("hero"):
		d["hero"]["selected"] = String(spec.hero)
	var now := int(Time.get_unix_time_from_system())
	d["last_seen"] = now          # no Welcome back sheet
	d["energy_t"] = now
	d["seen_build"] = BuildInfo.BUILD   # no What's new sheet
	d["seen_new"] = Unlocks.UNLOCKS.keys()   # no unlock moments
	d["stage_offers"] = {"bought": [5, 10, 15, 20], "seen": 9999}
	var seen: Array = ["tip_move", "runner"]
	for id in StageData.ENEMIES:
		seen.append(id)
	var variants: Dictionary = load("res://battle.gd").get_script_constant_map().get("VARIANTS", {})
	for v in variants:
		seen.append("v_" + String(v))
	for i in 10:
		seen.append("hazard_%d" % i)
	d["seen_enemies"] = seen      # no NEW ENEMY cards in a fight, no "?" portraits on Home
	for a in Campaign.STORY.size():   # every story note already read (the newest opens by itself otherwise)
		for i in Campaign.STORY[a].size():
			if Campaign.note_open(d, a, i):
				Campaign.mark_read(d, a, i)
	Progress.write(d)
	DevTools.on = false

func _open() -> void:
	started = frame
	var metas: Dictionary = spec.get("meta", {})
	match String(spec.kind):
		"hub":
			change_scene_to_file("res://hub.tscn")
		"scene":
			for k in metas:
				root.set_meta(k, metas[k])
			change_scene_to_file(String(spec.scene))
		"battle":
			seed(int(_env("SHOT_SEED", str(spec.get("seed", 1)))))
			change_scene_to_file("res://battle.tscn")

func _grab() -> Image:
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)   # no see-through pixels in a store picture
	return img

func _save_png(img: Image, path: String) -> bool:
	if img.get_width() != W or img.get_height() != H:
		_fail("the picture came out %d x %d, not %d x %d" % [img.get_width(), img.get_height(), W, H])
		return false
	var err := img.save_png(path)
	if err != OK:
		_fail("could not write " + path)
		return false
	print("store_shots: wrote ", path)
	return true

func _finish_one() -> bool:
	_done = true
	if _save_png(_grab(), "%s/%s.png" % [out_dir, out_name]):
		return true   # quit, exit code 0
	return true

func _process(_delta: float) -> bool:
	if _done:
		return true
	frame += 1
	if started < 0:
		# size the window first, so every page is built at the real size
		if frame == 3:
			DisplayServer.window_set_max_size(Vector2i(8192, 8192))
			DisplayServer.window_set_position(Vector2i(60, 0))
			DisplayServer.window_set_size(Vector2i(W, H))
		if frame >= 8:
			if root.size == Vector2i(W, H):
				_open()
			elif frame > 90:
				_fail("could not get a %d x %d window (got %s)" % [W, H, str(root.size)])
		return false
	var sc := current_scene
	if sc == null:
		return false
	var f := frame - started
	match String(spec.kind):
		"hub":
			return _step_hub(sc, f)
		"scene":
			if f >= int(spec.get("wait", 100)):
				return _finish_one()
		"battle":
			return _step_battle(sc, f)
	return false

# ------------------------------------------------------------------ menu pages (opened the way a tap on the bar opens them)
func _step_hub(hub: Node, f: int) -> bool:
	if spec.has("nav") and not _navved and f >= 45:
		_navved = true
		var metas: Dictionary = spec.get("meta", {})
		for k in metas:
			root.set_meta(k, metas[k])
		hub.call("_on_nav_tap", String(spec.nav[0]), String(spec.nav[1]))
	var view = hub.get("_current_view")
	if spec.has("call") and not _called and f >= 100 and view != null:
		_called = true
		view.call(String(spec.call))
	# the hero on the stand faces front and the "drag to turn" hint is put away
	var swivel := _env("SHOT_SWIVEL", String(spec.get("swivel", "")))
	if swivel != "" and f == 100 and view != null and view.has_method("_dbg_swivel"):
		view.call("_dbg_swivel", swivel)
		var stand = view.get("_showcase")
		if stand is CanvasItem:
			stand.queue_redraw()   # (the hook switches the hint off but leaves its last drawing on screen)
	if f >= int(spec.get("wait", 130)):
		return _finish_one()
	return false

# ------------------------------------------------------------------ fights (the game's own autopilot plays)
func _visible_bugs(b: Node) -> Array:
	var out: Array = []
	var top: float = 110.0
	var bottom: float = float(b.get("BASE_Y")) - 120.0
	for e in b.get("enemies"):
		var p: Vector2 = e.pos
		if float(e.hp) > 0.0 and p.x > 10.0 and p.x < 470.0 and p.y > top and p.y < bottom:
			out.append(e)
	return out

func _boss(b: Node):
	for e in b.get("enemies"):
		if StageData.is_boss(String(e.type)) and float(e.hp) > 0.0:
			return e
	return null

func _take_card(b: Node) -> void:
	var offer: Array = b.call("_offer")
	if offer.is_empty():
		return
	var pick: String = String(offer[0])
	var found := false
	for id in offer:   # an evolution we want, when it is on offer
		if _evos.has(String(id)):
			pick = String(id)
			found = true
			break
	if not found:
		for like in EVO_LIKES + LIKES:
			if offer.has(like):
				pick = like
				break
	b.call("_pick_card", pick)

func _step_battle(b: Node, f: int) -> bool:
	if not _seeded:
		_seeded = true
		var r = b.get("rng")
		if r is RandomNumberGenerator:
			r.seed = int(_env("SHOT_SEED", str(spec.get("seed", 1))))
	if b.get("game_over") == true:
		if _best.is_empty():
			_fail("the stand-in player lost the fight before a frame was chosen")
			return true
		return _finish_best()
	if b.get("_supply_open") == true:
		b.call("_supply_pick", 0)
		return false
	var t: float = float(b.get("time_alive"))
	var want_pick: bool = spec.has("cards")
	if b.get("picking") == true:
		if _cards_at >= 0:   # the pick this picture is of: let the cards pop in, then take the frame
			if frame - _cards_at >= 40:
				return _finish_one()
			return false
		_take_card(b)
		return false
	# the evolutions this picture shows: taken the way a pick takes them, once the fight is under way
	var levels: Dictionary = b.get("card_levels")
	for i in _evos.size():
		var id := String(_evos[i])
		if not levels.has(id) and t >= 12.0 + 5.0 * i:
			b.call("_pick_card", id)
			return false
	if b.get("stage_cleared") == true or float(b.get("_outro_t")) >= 0.0:
		if _best.is_empty():
			_fail("the stage ended before a frame was chosen")
			return true
		return _finish_best()
	# a boss picture counts its seconds from the moment the boss can be hurt
	if spec.get("boss", false):
		var boss = _boss(b)
		if boss != null and bool(boss.get("arrived", false)) and _boss_t0 < 0.0:
			_boss_t0 = t
			_from = t + BOSS_FROM
			_to = t + BOSS_TO
		if _boss_t0 < 0.0:
			if boss == null:
				_skip_ahead(b)
			return false
	if t < _from:
		if t > 8.0 and t < _from - 4.0:
			_skip_ahead(b)
		return false
	if not (b.get("_intro") as Dictionary).is_empty():
		return false   # a NEW ENEMY card is up
	var bugs := _visible_bugs(b)
	if want_pick:
		if bugs.size() >= 8 or t >= _to:
			_cards_at = frame
			if spec.get("evo_pick", false):
				b.set("_evo_due", 1)   # an evolution pick is owed: the game titles the screen EVOLUTION
			b.call("_dbg_cards", String(spec.cards))
		return false
	if _env("SHOT_DEBUG") != "" and frame % 30 == 0:
		var bb = _boss(b)
		print("store_shots: t=%.1f bugs=%d hero=%s boss=%s" % [t, bugs.size(), str(b.get("soldier_pos")),
			"none" if bb == null else "%s y=%.0f hp=%.2f arrived=%s" % [String(bb.type), float(bb.pos.y), float(bb.hp) / maxf(float(bb.hp_max), 1.0), str(bb.get("arrived", false))]])
	var s := _score(b, bugs)
	if s > 0.0:
		_consider(s, t)
	if t >= _to:
		if _best.is_empty():
			_fail("no good frame between %.0f s and %.0f s" % [_from, _to])
			return true
		return _finish_best()
	return false

# the dull part of a fight, played five times as fast: the fight is stepped by hand between the
# frames that are drawn (the same small steps, so nothing plays differently)
func _skip_ahead(b: Node) -> void:
	for i in 5:
		if b.get("picking") == true or b.get("_supply_open") == true or b.get("game_over") == true or b.get("stage_cleared") == true:
			return
		b.call("_process", DT)

# how good a frame is: many bugs spread over the sky, the hero in view, an evolution at work
func _score(b: Node, bugs: Array) -> float:
	var hero: Vector2 = b.get("soldier_pos")
	if hero.x < 115.0 or hero.x > 365.0:
		return 0.0   # under the ability button or the AUTO button: he must be in the clear
	var s := minf(bugs.size(), 30.0)
	var mid := 0
	var cols := {}
	for e in bugs:
		cols[int(e.pos.x / 80.0)] = true
		if e.pos.y > 0.3 * float(b.get("FIELD_H")) and e.pos.y < hero.y - 40.0:
			mid += 1
	s += minf(mid, 16.0) * 1.2 + cols.size() * 1.5
	for e in b.get("enemies"):   # bugs under the top bar make a muddle of it
		if float(e.hp) > 0.0 and e.pos.y > 0.0 and e.pos.y < 100.0:
			s -= 0.7
	if bugs.size() < 6 and not spec.get("boss", false):
		return 0.0
	if float(b.get("_beam_t")) > 0.25:
		s += 12.0
	if float(b.get("_wall_t")) > 0.4:
		s += 6.0
	if int(b.get("_fan_left")) > 2:
		s += 6.0
	s += minf((b.get("bullets") as Array).size(), 40.0) * 0.08
	if spec.get("boss", false):
		var boss = _boss(b)
		if boss == null or not bool(boss.get("arrived", false)):
			return 0.0
		var share: float = float(boss.hp) / maxf(float(boss.hp_max), 1.0)
		if share > 0.95 or share < 0.2:
			return 0.0
		if boss.pos.y > hero.y - 110.0:
			return 0.0
		s += 14.0 - absf(share - 0.42) * 16.0
		# under half health the boss comes lower and fills the sky: the better picture, once it is down there
		s += clampf((float(boss.pos.y) - 210.0) / 80.0, 0.0, 1.0) * 16.0
	return s

func _consider(s: float, t: float) -> void:
	# frames closer than 1.2 s to a kept one count as the same moment: keep the better
	for i in _best.size():
		if absf(float(_best[i].t) - t) < 1.2:
			if s > float(_best[i].score):
				_best[i] = {"score": s, "t": t, "img": _grab()}
				_best.sort_custom(func(a, c): return float(a.score) > float(c.score))
			return
	if _best.size() >= _keep and s <= float(_best[-1].score):
		return
	_best.append({"score": s, "t": t, "img": _grab()})
	_best.sort_custom(func(a, c): return float(a.score) > float(c.score))
	if _best.size() > _keep:
		_best.resize(_keep)

func _finish_best() -> bool:
	_done = true
	if not _save_png(_best[0].img, "%s/%s.png" % [out_dir, out_name]):
		return true
	print("store_shots: %s chosen at %.1f s of the fight (score %.1f)" % [out_name, float(_best[0].t), float(_best[0].score)])
	if _best.size() > 1:
		DirAccess.make_dir_recursive_absolute(out_dir + "/alternates")
		for i in range(1, _best.size()):
			_save_png(_best[i].img, "%s/alternates/%s_alt%d.png" % [out_dir, out_name, i])
			print("store_shots:   alt%d at %.1f s (score %.1f)" % [i, float(_best[i].t), float(_best[i].score)])
	return true
