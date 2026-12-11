extends "res://tools/dev/capture.gd"
# A page captured at a phone's sharpness (the reviewer of w1_store): everything tools/dev/capture.gd does, but the
# picture is the WINDOW's own pixels (run with --resolution 864x1728 and NO --write-movie, which only ever writes the
# 480-wide page). Env: RV_OUT (the png to write), RV_FRAMES (default 110; and never before 3.5 s have passed, so a
# page that is read from disk in real time is up). Needs the same override.cfg as capture.gd.
var _rv_n := 0
var _rv_t0 := 0
var _rv_done := false

func _process(delta: float) -> bool:
	var r: bool = super._process(delta)
	if _rv_t0 == 0:
		_rv_t0 = Time.get_ticks_msec()
	_rv_n += 1
	var want := int(OS.get_environment("RV_FRAMES")) if OS.get_environment("RV_FRAMES") != "" else 110
	if not _rv_done and _rv_n >= want and Time.get_ticks_msec() - _rv_t0 >= 3500:
		_rv_done = true
		_rv_snap()
	return r

func _rv_snap() -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(OS.get_environment("RV_OUT"))
	print("sharp picture: %d x %d" % [img.get_width(), img.get_height()])
	quit(0)
