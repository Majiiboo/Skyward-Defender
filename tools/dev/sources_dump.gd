extends SceneTree
# Prints the whole "Where to find it" table (sources.gd), to read it in one go:
#   godot --headless --path . --script res://tools/dev/sources_dump.gd

func _initialize() -> void:
	for id in Sources.ids() + ["shards:rook", "shards:ember", "shards:sparks"]:
		print("%s  [%s]" % [Sources.name_of(String(id)), String(id)])
		for ln in Sources.list(String(id)):
			print("    - %s%s" % [String(ln.text), ("   -> " + str(ln.go)) if not Dictionary(ln.go).is_empty() else ""])
	quit()
