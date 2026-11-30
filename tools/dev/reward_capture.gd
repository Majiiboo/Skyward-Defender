extends SceneTree
# The three reward levels (rewards.gd, chest_reveal.gd) shown over any page, for a look at them.
# Needs override.cfg with its own save folder and a real window, like capture.gd:
#   RW=card CAP_SCENE=res://store.tscn CAP_SAVE=tools/dev/save_rich.json \
#     godot --path . --script res://tools/dev/reward_capture.gd --fixed-fps 10 --write-movie out/f.png --quit-after 60
# RW: small | card | cardbig (many items, shards, a NEW one) | big:u | big:e | big:l | x10:e | star:l
#     add ",skip" to tap once after a second (the skip), ",lite" for battery saver, ",twice" to
#     show the same opening a second time (the faster repeat)
var _frames := 0
var _did := false
var _tapped := false
var _again := false

func _initialize() -> void:
	var sv := OS.get_environment("CAP_SAVE")
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("reward_capture.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	if sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(f.get_as_text())
			out.close()
	var scene := OS.get_environment("CAP_SCENE")
	change_scene_to_file(scene if scene != "" else "res://store.tscn")

func _sample(kind: String, tier: String) -> Dictionary:
	var d := Progress.read()
	var duty := String(Heroes.read(d).selected)
	var r := {}
	match kind:
		"small":
			r = {"coins": 600, "crystals": 15, "key_u": 1}
		"card":
			r = {"coins": 1200, "crystals": 20, "key_u": 2}
		"cardbig":
			r = {"coins": 4000, "crystals": 60, "key_e": 1, "core": 2, "materials": {"lens": 3, "ess_frost": 4}, "shards": {duty: 12}}
		"x10":
			var store = load("res://store.gd")
			var items: Array = []
			for i in 10:
				var one: Dictionary = store.chest_open_in(d, tier, "gift")
				items.append_array(Array(one.get("items", [])))
			Progress.write(d)
			return {"items": items}
		_:
			var store2 = load("res://store.gd")
			r = store2.chest_open_in(d, tier, "gift")
			Progress.write(d)
			return r
	Progress.grant(d, r)
	Progress.write(d)
	return r

func _show() -> void:
	var host := current_scene as Control
	var spec := OS.get_environment("RW").split(",")[0]
	var kind := spec.get_slice(":", 0)
	var tier := spec.get_slice(":", 1) if spec.contains(":") else "u"
	var r := _sample(kind, tier)
	match kind:
		"welcome":
			Welcome.show(host, {"away_s": 90000, "gift": {"coins": 300, "crystals": 5}, "items": Welcome.items(Progress.read())})
		"small":
			Rewards.small(host, host.size * Vector2(0.5, 0.6), r)
		"card":
			Rewards.card(host, "Daily gift", r, {"sub": "Day 3 of 7"})
		"cardbig":
			Rewards.card(host, "Season rewards", r, {"sub": "4 tiers claimed"})
		"x10":
			ChestReveal.show(host, tier, r, Callable(), {"count": 10})
		"star":
			ChestReveal.show(host, tier, r, Callable(), {"title": "STAR CHEST", "badge": "star"})
		_:
			ChestReveal.show(host, tier, r)

func _process(_delta: float) -> bool:
	if current_scene == null:
		return false
	_frames += 1
	var flags := OS.get_environment("RW")
	if _frames == 8 and flags.contains("lite"):
		Perf.mode = "saver"
	if _frames == 10 and not _did:
		_did = true
		_show()
	if flags.contains("skip") and _frames == 20 and not _tapped:
		_tapped = true
		for c in current_scene.get_children():
			if c is ChestReveal.Opening:
				(c as ChestReveal.Opening)._tap()
	if flags.contains("twice") and not _again:
		var open := false
		for c in current_scene.get_children():
			if c is ChestReveal.Opening:
				open = true
				if (c as ChestReveal.Opening).t >= (c as ChestReveal.Opening).t_end and _frames > 20:
					(c as ChestReveal.Opening)._tap()
		if _did and not open and _frames > 30:
			_again = true
			_show()
	return false
