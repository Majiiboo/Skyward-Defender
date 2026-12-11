extends SceneTree
# RULES DIGEST for the review of the Modes pages (REVIEW-rv_w1_modes.md): prints every pay / unlock table the mode
# pages read, then presses the Weekly Event's "Claim reward" on the page itself with a made-up save and prints what
# the save gained. Run it on main's files and on the branch's and compare the two outputs: they must be the same.
#   RV_SAVE=<prog save json> godot --headless --path . --script res://tools/dev/rv_w1_modes_rules.gd   (needs override.cfg)
var _page: Node = null
var _frames := 0
var _before := {}

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w1_modes_rules.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var f := FileAccess.open(OS.get_environment("RV_SAVE"), FileAccess.READ)
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(f.get_as_text())
	out.close()
	var sv := Progress.read()
	print("RULE ranks ", JSON.stringify(Promotion.RANKS))
	print("RULE rank_mods ", JSON.stringify(Promotion.RANK_MODS))
	print("RULE mods ", JSON.stringify(Promotion.MODS).md5_text())
	print("RULE untouched ", Promotion.UNTOUCHED_SHARE, " ", Promotion.untouched(0.24), Promotion.untouched(0.26))
	for st in [0, 1, 3, 7]:
		for i in 3:
			print("RULE daily ", st, " ", i, " ", JSON.stringify(Promotion.daily_step_reward(sv, i, st, 20000)))
	print("RULE daily_stage ", Promotion.daily_stage(sv), " from ", Promotion.DAILY_FROM)
	for m in [5, 10, 15, 20, 25, 30, 50, 100]:
		print("RULE horde ", m, " ", JSON.stringify(Horde.mile_reward(m)))
	for m in [4, 8, 12, 16, 20, 24, 40]:
		print("RULE rush ", m, " ", JSON.stringify(BossRush.mile_reward(m)))
	print("RULE rush_line ", JSON.stringify(BossRush.bosses()), " coins ", BossRush.round_coins(45), " start ", BossRush.start_round(sv, BossRush.stage(sv)))
	print("RULE horde_start ", Horde.start_wave(sv, Horde.stage_of(sv)), " mile ", Horde.MILE, " boss ", Horde.BOSS_EVERY)
	print("RULE event_track ", JSON.stringify(Events.TRACK))
	print("RULE event_points ", Events.points_for(true, 0.0, 1.0), " ", Events.points_for(true, 1.0, 0.0), " ", Events.points_for(false, 0.0, 1.0))
	for n in range(1, 13):
		print("RULE exp_prize ", n, " ", JSON.stringify(Runs.prize(n)))
	for id in ["daily", "trials", "run", "horde", "ranks", "event", "bossrush", "elite"]:
		print("RULE opens ", id, " ", Unlocks.stage_of(id))
	for el in Heroes.ELEMENTS:
		print("RULE etrial ", el, " ", JSON.stringify(Promotion.etrial_steps(sv, String(el))).md5_text())
	_before = JSON.parse_string(JSON.stringify(sv))
	root.set_meta("mode_page", "event")
	_page = (load("res://mode_page.tscn") as PackedScene).instantiate()
	root.add_child(_page)

func _process(_d: float) -> bool:
	_frames += 1
	if _frames == 20:
		_page.call("_claim_event")
	if _frames == 40:
		var now: Dictionary = JSON.parse_string(JSON.stringify(Progress.read()))
		for k in now:
			if k != "saved_at" and JSON.stringify(now[k]) != JSON.stringify(_before.get(k, null)):
				print("CLAIM ", k, ": ", JSON.stringify(_before.get(k, null)).left(700), " -> ", JSON.stringify(now[k]).left(700))
		print("RULES DONE")
		return true
	return false
