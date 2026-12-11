extends SceneTree
# One-off of the q_bar review: the Store taken out of the tree while it scrolls to a section (store.gd
# _scroll_to_section). Before the q_bar guards this printed "SCRIPT ERROR: Invalid access to property or key
# 'process_frame' on a base object of type 'null instance'"; with them the log stays clean.
#   cp tools/sim_override.cfg override.cfg; godot --headless --path . --script res://tools/dev/rv_q_scroll.gd

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_q_scroll.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_run.call_deferred()

func _run() -> void:
	root.set_meta("store_tab", 1)   # (Supplies: the tab with sections a link scrolls to)
	var st: Control = (load("res://store.tscn") as PackedScene).instantiate()
	root.add_child(st)
	for i in 40:
		await process_frame
	var heads: Dictionary = st.get("_supply_heads")
	print("sections: ", heads.keys())
	for gap in [0, 1, 2, 5, 20]:
		if heads.is_empty():
			break
		st.call("_scroll_to_section", String(heads.keys()[heads.size() - 1]), int(st.get("tab")))
		for i in gap:
			await process_frame
		root.remove_child(st)   # (left the tree, not freed: as a page is for a moment when Home changes tab)
		for i in 6:
			await process_frame
		root.add_child(st)
		for i in 30:
			await process_frame
		print("left the tree %d frames into the scroll: done" % gap)
	st.queue_free()
	await process_frame
	print("RV_Q_SCROLL DONE")
	quit(0)
