class_name MotionMeter
extends Node
# THE ON-PHONE FRAME LOG (MOTION-STANDARD.md section 3.9). Two parts:
#  - the frame stats every page can read (static): the length of each frame actually drawn (RenderingServer's
#    frame_post_draw), kept for the last few seconds; summary() gives frames a second, the 1 % low and the
#    panel's refresh rate. The Settings frame counter shows them.
#  - the log (a node, only while DevTools.on): every drawn frame's length, the panel rate, the draw calls and the
#    family that was moving (Motion.family), written into user://motion_log.csv every few seconds with
#    p50 / p99 / worst per family. Read it from a debug build on the phone with
#      adb exec-out run-as com.skybound.defender cat files/motion_log.csv
#    It draws nothing (the fight screen gets no new text) and costs a few array appends a frame.

const LOG := "user://motion_log.csv"
const KEEP := 720            # frames kept for the stats (6 s at 120 a second)
const GAP_MS := 250.0        # a longer gap is a parked screen (nothing to draw), not a slow frame
const FLUSH_S := 5.0
const MAX_BYTES := 4 * 1024 * 1024   # the log starts again past this size (checked at every write)
const HEADER := "kind,t_ms,family,frame_ms,hz,draw_calls,n,p50,p99,worst"

static var _ring := PackedFloat32Array()
static var _at := 0
static var _last_us := 0
static var _hooked := false

# start reading frames (once; safe to call from every page)
static func track() -> void:
	if _hooked:
		return
	_hooked = true
	RenderingServer.frame_post_draw.connect(MotionMeter._on_drawn)

static func _on_drawn() -> void:
	var now := Time.get_ticks_usec()
	if _last_us > 0:
		var ms := float(now - _last_us) / 1000.0
		if ms < GAP_MS:
			if _ring.size() < KEEP:
				_ring.append(ms)
			else:
				_ring[_at] = ms
				_at = (_at + 1) % KEEP
	_last_us = now

# the panel's refresh rate (0 when the platform does not say)
static func panel_hz() -> float:
	var hz := DisplayServer.screen_get_refresh_rate()
	return hz if hz > 0.0 else 0.0

# {fps: drawn frames a second over the kept frames, low1: the 1 % low (the mean of the slowest 1 % of frames, as
# frames a second), hz: the panel rate, n: frames kept}
static func summary() -> Dictionary:
	var n := _ring.size()
	if n == 0:
		return {"fps": 0.0, "low1": 0.0, "hz": panel_hz(), "n": 0}
	var s := Array(_ring)
	s.sort()
	var tot := 0.0
	for v in s:
		tot += float(v)
	var k := maxi(1, int(ceil(n * 0.01)))
	var worst := 0.0
	for i in k:
		worst += float(s[n - 1 - i])
	worst /= float(k)
	return {"fps": 1000.0 * n / maxf(tot, 0.001), "low1": 1000.0 / maxf(worst, 0.001), "hz": panel_hz(), "n": n}

# the Settings counter's words: "118 fps  120 Hz  1% low 97"
static func counter_text() -> String:
	var s := summary()
	var hz := float(s.hz)
	return "%d fps  %s  1%% low %d" % [roundi(float(s.fps)), ("%d Hz" % roundi(hz)) if hz > 0.0 else "? Hz", roundi(float(s.low1))]

# ---- the log node (DevTools.on) ----
var _rows: Array = []        # [usec since start, family, frame ms, hz, draw calls]
var _fam_ms := {}            # family -> PackedFloat32Array of frame ms since the last flush
var _t := 0.0
var _last := 0
var _t0 := 0

static func ensure(host: Node) -> void:
	if host == null or not host.is_inside_tree() or host.get_node_or_null("MotionMeter") != null:
		return
	var m := MotionMeter.new()
	m.name = "MotionMeter"
	host.add_child(m)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_t0 = Time.get_ticks_usec()
	RenderingServer.frame_post_draw.connect(_drawn)
	var f := FileAccess.open(LOG, FileAccess.READ_WRITE if FileAccess.file_exists(LOG) else FileAccess.WRITE)
	if f != null:
		if f.get_length() == 0 or f.get_length() > MAX_BYTES:
			f.close()
			f = FileAccess.open(LOG, FileAccess.WRITE)
			f.store_line(HEADER)
		f.close()

func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_drawn):
		RenderingServer.frame_post_draw.disconnect(_drawn)
	_flush()

func _family() -> String:
	var m := get_tree().root.get_node_or_null("Motion") if is_inside_tree() else null
	if m != null:
		return String(m.get("family"))
	return "?"

func _drawn() -> void:
	var now := Time.get_ticks_usec()
	if _last > 0:
		var ms := float(now - _last) / 1000.0
		if ms < GAP_MS:
			var fam := _family()
			_rows.append([float(now - _t0) / 1000.0, fam, ms, panel_hz(), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
			if not _fam_ms.has(fam):
				_fam_ms[fam] = PackedFloat32Array()
			(_fam_ms[fam] as PackedFloat32Array).append(ms)
	_last = now

func _process(delta: float) -> void:
	if not DevTools.on:
		queue_free()
		return
	_t += delta
	if _t >= FLUSH_S:
		_t = 0.0
		_flush()

func _flush() -> void:
	if _rows.is_empty():
		return
	var f := FileAccess.open(LOG, FileAccess.READ_WRITE)
	if f == null:
		_rows.clear()
		_fam_ms.clear()
		return
	f.seek_end()
	if f.get_length() > MAX_BYTES:   # a long session: start the log again rather than fill the phone
		f.close()
		f = FileAccess.open(LOG, FileAccess.WRITE)
		if f == null:
			_rows.clear()
			_fam_ms.clear()
			return
		f.store_line(HEADER)
	for r in _rows:
		f.store_line("frame,%.1f,%s,%.2f,%.0f,%d,,,," % [float(r[0]), String(r[1]), float(r[2]), float(r[3]), int(r[4])])
	for fam in _fam_ms:
		var a := Array(_fam_ms[fam] as PackedFloat32Array)
		a.sort()
		var n := a.size()
		f.store_line("summary,%.1f,%s,,%.0f,,%d,%.2f,%.2f,%.2f" % [float(Time.get_ticks_usec() - _t0) / 1000.0, String(fam), panel_hz(), n,
			float(a[n / 2]), float(a[mini(n - 1, int(n * 0.99))]), float(a[n - 1])])
	f.close()
	_rows.clear()
	_fam_ms.clear()
