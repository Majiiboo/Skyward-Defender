extends SceneTree
# REVIEW OF w1_motion (10 Dec): WHAT IS PAID AND WHAT IS GRANTED, on a test save, through the claim and purchase
# paths whose pictures the motion pass touched (reward card, small claim, pod opening, the level-up counter).
# Run it on the code before and on the code after, and compare the two outputs line by line: every PAY line must be
# the same. Needs a window and an override.cfg with its own save folder (never Rudy's save):
#   sed 's/skybound_sim/skybound_sim_rv_w1_motion/' tools/sim_override.cfg > override.cfg
#   printf '\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   godot --path . --fixed-fps 60 --script res://tools/dev/rv_w1_motion_pay.gd
# Env: RP_REDUCED=1 (Reduce motion on), RP_SAVE (default tools/dev/save_rich.json).

var _hub: Node = null
var _calls := {}

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w1_motion_pay.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var sv := OS.get_environment("RP_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f: FileAccess = null if sv == "early" else FileAccess.open(sv, FileAccess.READ)
	var d: Dictionary = {"stage": 4, "coins": 900, "crystals": 60, "tutorial_done": true} if sv == "early" else {}
	if f:
		var j = JSON.parse_string(f.get_as_text())
		if typeof(j) == TYPE_DICTIONARY:
			d = j
	d["hints_on"] = false
	d["sound_on"] = false
	d["music_on"] = false
	if OS.get_environment("RP_REDUCED") == "1":
		d["reduce_motion"] = true
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(d))
	out.close()
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

# what the save holds that money can be: every whole number in it that is not a clock
func _dump(tag: String) -> void:
	var d: Dictionary = Progress.read()
	var parts: Array = []
	for k in ["coins", "crystals", "energy", "pilot_xp", "stage_unlocked"]:
		parts.append("%s=%s" % [k, str(d.get(k, 0))])
	for k in ["materials", "parts", "heroes", "hero", "arsenal", "keys", "chest_count", "monthly", "daily", "weekly", "claimed", "quests"]:
		if d.has(k):
			var txt := JSON.stringify(d[k], "", true)
			parts.append("%s#%d" % [k, txt.hash()])
	print("PAY %-22s %s" % [tag, " ".join(parts)])

func _open(tab: String) -> Node:
	_hub.call("_on_nav_tap", tab, String(_hub.get("NAV_PATHS").get(tab, "")))
	for i in 900:
		if _hub.get("_current_view") != null and String(_hub.get("_current_view_name")) == tab:
			break
		await process_frame
	await _frames(80)
	return _hub.get("_current_view")

# close whatever stands on top through its own Back, the way the phone's Back does (twice: land, then close)
func _back_all(host: Node, times: int = 3) -> void:
	for k in times:
		for c in host.find_children("*", "", true, false):
			if is_instance_valid(c) and c.has_meta("back") and not c.is_queued_for_deletion():
				var cb: Variant = c.get_meta("back")
				if cb is Callable and (cb as Callable).is_valid():
					(cb as Callable).call()
		await _frames(50)

func _run() -> void:
	seed(11)
	change_scene_to_file("res://hub.tscn")
	await _frames(100)
	_hub = current_scene
	for i in 4:
		for nm in ["Moment", "WhatsNew", "Welcome"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame
	_dump("start")
	# 1. Quests: five daily tasks made ready, one claimed (a small claim), then CLAIM ALL (a reward card)
	var q := await _open("NavQuests")
	if q != null and q.has_method("_dbg_daily"):
		q.call("_dbg_daily", "5")
		await _frames(60)
		q.call("_dbg_claim_one")
		await _frames(120)
		_dump("quest one")
		q.call("_dbg_claim_one")   # ... and a second while the first may still count
		await _frames(5)
		q.call("_dbg_claim_all")
		await _frames(150)
		await _back_all(_hub)
		_dump("quest all")
	# 2. Store: today's gift, then a pod bought for crystals, skipped to its summary, COLLECT pressed twice
	var s := await _open("NavStore")
	if s != null and s.has_method("_dbg_claim"):
		s.call("_dbg_claim")
		await _frames(150)
		await _back_all(_hub)
		_dump("gift")
		s.call("_dbg_chest", "u")   # (the day's free open goes first)
		await _frames(40)
		for c0 in _hub.find_children("*", "", true, false):
			if c0.has_method("_skip") and c0.has_method("_close"):
				c0.call("_skip")
				await _frames(60)
				c0.call("_close", false)
		await _frames(120)
		var before: Dictionary = Progress.read()
		s.call("_dbg_chest", "u")
		await _frames(40)
		var after: Dictionary = Progress.read()
		print("PAY pod price           crystals paid=%d" % (int(before.get("crystals", 0)) - int(after.get("crystals", 0))))
		for c in _hub.find_children("*", "", true, false):
			if c.has_method("_skip") and c.has_method("_close"):
				c.call("_skip")
				await _frames(90)
				c.call("_close", false)
				c.call("_close", false)
		await _frames(150)
		var end: Dictionary = Progress.read()
		print("PAY pod after collect   crystals paid=%d (the same: COLLECT pays nothing)" % (int(before.get("crystals", 0)) - int(end.get("crystals", 0))))
		print("PAY pod granted on open %s" % str(JSON.stringify(after.get("materials", {})).hash() == JSON.stringify(end.get("materials", {})).hash() and int(after.get("coins", 0)) == int(end.get("coins", 0))))
	# 3. Heroes: one level bought with coins
	var g := await _open("NavGear")
	if g != null and g.has_method("_dbg_page_level"):
		var c0 := int(Progress.read().get("coins", 0))
		g.call("_dbg_page_level", "1")
		await _frames(90)
		print("PAY level up            coins paid=%d" % (c0 - int(Progress.read().get("coins", 0))))
		_dump("level up")
	# 4. the callbacks a prize may hang on run ONCE: a pod's on_close, a reward card's on_close, a moment's button
	await _open("NavBattle")
	var host := _hub as Control
	_calls = {"pod": 0, "card": 0, "go": 0}
	var pod: Node = ChestReveal.show(host, "e", {"coins": 800, "alloy": 4, "crystals": 15, "herocore": 1}, func() -> void: _calls.pod += 1, {"paid": "free"})
	await _frames(30)
	for c in ([pod] + pod.find_children("*", "", true, false)):
		if c.has_method("_skip") and c.has_method("_close"):
			c.call("_skip")
			await _frames(90)
			c.call("_close", false)
			await _frames(3)
			c.call("_close", false)
			if c.has_method("_on_back"):
				c.call("_on_back")
	await _frames(120)
	var card: Control = Rewards.card(host, "PATROL", {"coins": 500, "alloy": 3, "crystals": 20, "herocore": 1}, {"on_close": func() -> void: _calls.card += 1})
	await _frames(4)
	await _back_all(_hub, 4)
	var m: Control = Moment.show(host, {"title": "Research Lab", "text": "x", "tex": UIKit.ic("ic_crystal", "ui_crystal"), "go_text": "SHOW ME", "go": func() -> void: _calls.go += 1})
	await _frames(6)
	for b in m.find_children("*", "Button", true, false):
		if String((b as Button).text) == "SHOW ME":
			(b as Button).pressed.emit()
			(b as Button).pressed.emit()
	await _frames(90)
	print("PAY callbacks           pod=%d card=%d go=%d (each must be 1)   layers left: card %s, moment %s" % [int(_calls.pod), int(_calls.card), int(_calls.go), str(is_instance_valid(card)), str(is_instance_valid(m))])
	_dump("end")
	print("RV PAY DONE")
	quit(0)
