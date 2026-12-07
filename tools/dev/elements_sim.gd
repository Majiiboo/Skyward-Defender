extends "res://tools/balance_sim.gd"
# THE ELEMENT TEST (REVIEW-elements.md): the ordinary fight simulator, with the planet's weakness
# FORCED, so the same hero with the same kit plays the same stage three ways and only the element
# rule differs. Everything else is balance_sim's (read its header for the settings).
#   SIM_ELEM = weak    the bugs are weak to the hero's element (Heroes.WEAK_MULT, x1.2)
#              resist  the old "they resist it" case: since 2026-12-07 no element is resisted (RESIST_MULT 1.0), so it plays as neutral
#              neutral neither (x1.0)
# The other side of the pair is an element nobody in the fight carries, so the drone is not caught up
# in it (unless its body shares the hero's element, as it would on the real planet).
# Run it like balance_sim, with an override.cfg whose folder name contains "sim".

func _initialize() -> void:
	var hid := OS.get_environment("SIM_HERO")
	if not Heroes.ROSTER.has(hid):
		hid = "rook"
	var el: String = Heroes.element_of(hid)
	var spare: Array = ["void", "nightmare", "scavenger"].filter(func(k): return k != el)   # (the drone bodies are ion, solar, frost)
	match OS.get_environment("SIM_ELEM"):
		"weak": Heroes.TEST_FAMILY = {"name": "test", "weak": el, "resist": String(spare[0])}
		"resist": Heroes.TEST_FAMILY = {"name": "test", "weak": String(spare[0]), "resist": el}
		"neutral": Heroes.TEST_FAMILY = {"name": "test", "weak": String(spare[0]), "resist": String(spare[1])}
	print("ELEM %s hero %s (%s) family %s" % [OS.get_environment("SIM_ELEM"), hid, el, str(Heroes.TEST_FAMILY)])
	super._initialize()
