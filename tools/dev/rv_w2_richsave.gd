extends SceneTree
# (rv_w2_polish) A RICH save for the "All bonuses" sheet: RV_IN (a save json) + half the Research tree, 16 Star Chart
# stars, three base buildings at level 6, pilot rank 3, hero level 30 / 3 stars -> RV_OUT. Only for review pictures.
func _initialize() -> void:
	var f := FileAccess.open(OS.get_environment("RV_IN"), FileAccess.READ)
	var sv: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	var done: Array = []
	var i := 0
	for id in ResearchTree.NODES:
		if i % 2 == 0:
			done.append(String(id))
		i += 1
	sv["research_tree"] = {"done": done, "lv": {}, "active": ""}
	sv["talent_tracks"] = {"rifle": 6, "dome": 5, "watcher": 3, "hive": 2}
	sv["talents"] = 16
	sv["base"] = {"slots": ["armory", "medbay", "plating", "shield_gen"], "levels": {"armory": 6, "medbay": 6, "plating": 6, "shield_gen": 4}}
	sv["promotion"] = 3
	sv["hero"] = {"selected": "rook", "owned": ["rook", "frost", "sparks"], "levels": {"rook": 30, "frost": 12, "sparks": 10},
		"tiers": {"rook": 3, "frost": 1, "sparks": 1}}
	var o := FileAccess.open(OS.get_environment("RV_OUT"), FileAccess.WRITE)
	o.store_string(JSON.stringify(sv))
	o.close()
	quit(0)
