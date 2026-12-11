extends "res://tools/dev/smoke.gd"
# rv_ectrim: only the ectrim and rv_ectrim blocks of the smoke check (PLAIN override.cfg first, as for smoke)
#   godot --headless --path . --script res://tools/dev/rv_ectrim_only.gd

func _initialize() -> void:
	Fair.locale_override = "en_US"
	await _check_ectrim()
	await _check_rv_ectrim()
	print("RV_ECTRIM ONLY %s  (%d failures)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
