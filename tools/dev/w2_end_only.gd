extends "res://tools/dev/smoke.gd"
# w2_end: only the w2_end block of the smoke check (a quick run while working on it; the full smoke runs it last)
#   (PLAIN override.cfg first, as for smoke) godot --headless --path . --script res://tools/dev/w2_end_only.gd

func _initialize() -> void:
	Fair.locale_override = "en_US"
	await _check_w2_end()
	print("W2_END ONLY %s  (%d failures)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
