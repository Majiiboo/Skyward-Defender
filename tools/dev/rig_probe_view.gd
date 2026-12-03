extends PilotRigView
# rig_probe.gd's figure: the same PilotRigView with a stopwatch round each of its draw layers

var times := {}

func _tm(k: String, t0: int) -> void:
	times[k] = int(times.get(k, 0)) + Time.get_ticks_usec() - t0

func _draw() -> void:
	var t0 := Time.get_ticks_usec()
	super()
	_tm("figure", t0)

func _draw_rim() -> void:
	var t0 := Time.get_ticks_usec()
	super()
	_tm("rim", t0)

func _draw_shield() -> void:
	var t0 := Time.get_ticks_usec()
	super()
	_tm("shield", t0)

func _draw_behind() -> void:
	var t0 := Time.get_ticks_usec()
	super()
	_tm("behind", t0)

func _draw_front() -> void:
	var t0 := Time.get_ticks_usec()
	super()
	_tm("front", t0)
