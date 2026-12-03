extends RefCounted
# PerfIdle (2026-11-28 to 2026-12-03): the old "rest at 30 after 4 s without a touch" autoload. Folded into Motion's
# frame policy (motion.gd, MOTION-STANDARD.md section 3.8, phase 1) and taken out of the autoloads. Kept only as
# a name for old notes and probes: may_rest() answers what Motion answers.

static func may_rest() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var mo: Node = tree.root.get_node_or_null("Motion") if tree != null and tree.root != null else null
	return mo != null and bool(mo.call("may_park"))
