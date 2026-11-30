extends RefCounted
# WHO DRAWS WHAT in a fight frame. Not used by the game: tools/dev/draw_census.sh rewrites the drawing
# calls of the fight's scripts (in the working copy, to be undone with git) so each one passes through
# d() here and is counted by the function that made it; perf_probe.gd then prints the table
# (PROBE_CENSUS=1). Why it matters on a phone: a circle, an arc, a polyline, a polygon or a style box
# is its own draw call AND its own little vertex buffer made and thrown away every frame; a picture,
# a filled rect or a plain line is batched with its neighbours and costs almost nothing.
static var on := false
static var by := {}      # "function < caller | kind" -> count
static var frames := 0

const HEAVY := ["draw_circle", "draw_arc", "draw_polyline", "draw_polyline_colors", "draw_colored_polygon", "draw_polygon", "draw_style_box", "draw_multiline", "draw_mesh"]

static func d(kind: String, c: Object, ...args: Array) -> void:
	if on:
		var st: Array = get_stack()
		var who: String = String(st[1].function) if st.size() > 1 else "?"
		if st.size() > 2 and (who == "soft_glow" or who.begins_with("draw") or who == "_ell" or who == "dot" or who == "ring"):
			who += " < " + String(st[2].function)   # a shared helper: say who asked
		var k: String = who + "|" + kind
		by[k] = int(by.get(k, 0)) + 1
		# an estimate of the draw calls: light calls batch while the layer, the kind of shape and the
		# picture stay the same; anything else starts a new batch (a heavy call always does)
		var bk: String = "heavy"
		if not HEAVY.has(kind):
			var shape: String = "prim" if (kind == "draw_line" or kind == "draw_primitive" or kind == "draw_dashed_line") else ("text" if kind.contains("string") else "rect")
			var tex: int = (args[0] as Object).get_instance_id() if (kind.begins_with("draw_texture") and args[0] != null) else 0
			bk = "%d %s %d" % [c.get_instance_id(), shape, tex]
		if bk == "heavy" or bk != _last:
			breaks[who] = int(breaks.get(who, 0)) + 1
		_last = bk
	c.callv(kind, args)

static var breaks := {}
static var _last := ""

static func report() -> void:
	var n: float = maxf(float(frames), 1.0)
	var per_func := {}
	var heavy := 0.0
	var light := 0.0
	var per_kind := {}
	for k in by:
		var who: String = String(k).get_slice("|", 0)
		var kind: String = String(k).get_slice("|", 1)
		var v: float = float(by[k]) / n
		per_kind[kind] = float(per_kind.get(kind, 0.0)) + v
		if not per_func.has(who):
			per_func[who] = [0.0, 0.0, ""]
		if HEAVY.has(kind):
			per_func[who][0] += v
			heavy += v
			per_func[who][2] += "%s %.1f  " % [kind.trim_prefix("draw_"), v]
		else:
			per_func[who][1] += v
			light += v
	print("")
	print("DRAW CENSUS (a frame, over %d frames): %.0f heavy calls (each its own draw call and buffer), %.0f light (batched)" % [frames, heavy, light])
	var kinds: Array = per_kind.keys()
	kinds.sort_custom(func(x, y): return float(per_kind[x]) > float(per_kind[y]))
	for k in kinds:
		print("  %-26s %8.1f%s" % [k, float(per_kind[k]), "   heavy" if HEAVY.has(k) else ""])
	var bt := 0.0
	for w in breaks:
		bt += float(breaks[w]) / n
	print("  about %.0f draw calls a frame start in these functions (batches begun):" % bt)
	var bw: Array = breaks.keys()
	bw.sort_custom(func(x, y): return int(breaks[x]) > int(breaks[y]))
	for w in bw:
		if float(breaks[w]) / n >= 1.0:
			print("    %-38s %8.1f" % [w, float(breaks[w]) / n])
	print("  BY FUNCTION                               heavy    light")
	var whos: Array = per_func.keys()
	whos.sort_custom(func(x, y): return float(per_func[x][0]) * 1000.0 + float(per_func[x][1]) > float(per_func[y][0]) * 1000.0 + float(per_func[y][1]))
	for w in whos:
		if float(per_func[w][0]) + float(per_func[w][1]) < 0.05:
			continue
		print("  %-38s %8.1f %8.1f   %s" % [w, float(per_func[w][0]), float(per_func[w][1]), String(per_func[w][2])])
