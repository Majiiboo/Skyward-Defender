class_name ChestReveal
extends RefCounted
# THE BIG ONE: OPENING A SUPPLY POD (Rudy, 2026-11-30: "when you open the new pods and chests, I
# want consistency over that... lively and more detailed... it should be fun"). The same opening
# for a Store pod, x10, the Home pod, a pod won from a mode / quest / season, and the campaign star
# chest (the pod pictures with its own gold star badge):
#
#   ChestReveal.show(host, tier, reward, on_close, opts)
#
#   tier    "u" / "e" / "l" (Uncommon green, Epic purple, Legendary gold: Rewards.tier_col)
#   reward  what was GRANTED already: Progress.grant's shape, or with "items" [{k, n, rarity}] and
#           "pity" (Store.chest_open_in). The tiles read "you now have" from the save.
#   opts    "title": the line at the top (default "EPIC POD"), "count": how many were opened (x10),
#           "badge": "star" (the campaign star chest), "save": the save after the grant.
#
# What plays (seconds at first speed; the same tier again in one session plays half as fast again):
#   0.38  the pod drops in and settles (a squash, a ring of dust)
#   0.4-0.85 the lock ring on its seam lights round, the pod trembling harder (longer for a better pod)
#   0.42  the halves slide apart with a small shake, the core flares, Luna's burst of light rises
#         (+0.3 and a much bigger flare for Legendary)
#   then  the items fly out of the core one by one as tiles (Rewards.tile); Epic and better arrive
#         face down, tremble, then flip in a burst of rays, a longer beat and a flash for Legendary;
#         more than six items come as a quick cascade with the best one held for last
#   end   the tiles stand as the summary grid; tap to continue; coins and crystals fly to the counters
# A TAP AT ANY MOMENT SKIPS TO THE SUMMARY (nothing ever forces a wait).

const WIND := {"u": 0.4, "e": 0.6, "l": 0.85}       # seconds the lock ring takes to light
const T_DROP := 0.38
const T_OPEN := 0.42
const T_FLY := 0.3
const T_FLIP := 0.22
const RANK := Rewards.RANK
static var _played := {}   # tier -> times shown this session (a repeat plays faster)

# kept for older callers and the smoke check: these live in Rewards now
static func icon_of(item: Dictionary) -> Texture2D:
	return Rewards.icon_of(item)

static func name_of(item: Dictionary) -> String:
	return Rewards.name_of(item)

static func merged(items: Array) -> Array:
	return Rewards.merged(items)

static func show(host: Control, tier: String, reward: Dictionary, on_close: Callable = Callable(), opts: Dictionary = {}) -> Control:
	var o := Opening.new()
	o.tier = tier if Rewards.TIER_RARITY.has(tier) else "u"
	o.items = Rewards.items(reward)
	o.pity = bool(reward.get("pity", false))
	o.on_close = on_close
	o.opts = opts
	o.host = host
	o.sp = 1.0 if int(_played.get(o.tier, 0)) == 0 else 1.5
	_played[o.tier] = int(_played.get(o.tier, 0)) + 1
	host.add_child(o)
	return o

class Opening extends Control:
	var tier := "u"
	var items: Array = []
	var pity := false
	var on_close := Callable()
	var opts := {}
	var host: Control
	var sp := 1.0
	var t := 0.0              # show time (already sped up)
	var real_t := 0.0
	var col := Color.WHITE
	var lite := false
	var pod: HomeProp
	var rays: Rewards.Rays
	var fx: Control           # light drawn over the pod (added): the lock ring, the flare, sparks
	var flash: ColorRect
	var tip: Label
	var dim: Button
	var tiles: Array = []
	var slots: Array = []     # each tile's place in the grid (its middle)
	var plan: Array = []      # per tile: {t0, hold, rare, flip, done, s0, s1}
	var t_lock := 0.4
	var t_cards := 1.2        # the first item leaves the core
	var t_end := 2.0
	var ps0 := 200.0          # the pod's size centre stage
	var pod_c0 := Vector2.ZERO
	var pod_c1 := Vector2.ZERO
	var pod_s1 := 1.0
	var fired := {}
	var skipped := false
	var closing := false
	var shake := 0.0
	var sparks: Array = []
	var dust_t := -1.0

	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		z_index = 60
		col = Rewards.tier_col(tier)
		lite = Perf.lite()
		var w: float = host.size.x
		var h: float = host.size.y
		size = host.size
		var save: Dictionary = opts.get("save", {})
		if save.is_empty():
			save = Progress.read()
		dim = Button.new()   # every tap lands here: skip, then continue
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		var ds := StyleBoxFlat.new()
		ds.bg_color = Color(0.008, 0.016, 0.04, 0.975)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			dim.add_theme_stylebox_override(st, ds)
		add_child(dim)
		dim.pressed.connect(_tap)
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.14)
		# ---- the layout: a title line, the pod, the grid of tiles, the tip
		var n := items.size()
		var cols: int = 3 if n <= 9 else 4
		var cw: float = minf((w - 32.0 - 10.0 * (cols - 1)) / cols, 124.0)
		var rows: int = maxi(ceili(float(n) / cols), 1)
		var top_pad := 64.0
		var foot := 62.0
		var room := 0.0
		while true:
			room = h - foot - top_pad - (rows * (cw * 1.34 + 10.0) - 10.0) - 14.0
			if room >= 118.0 or cw <= 72.0:
				break
			cw -= 4.0
		var ch: float = cw * 1.34
		var grid_h: float = rows * (ch + 10.0) - 10.0
		ps0 = 228.0 if tier == "l" else 204.0
		pod_c0 = Vector2(w * 0.5, h * 0.4)
		var ps1: float = clampf(room * 0.86, 84.0, ps0 * 0.86)
		pod_s1 = ps1 / ps0
		var free_top: float = maxf(h - foot - grid_h - top_pad, ps1)
		pod_c1 = Vector2(w * 0.5, top_pad + minf(free_top * 0.5, h * 0.22))
		var grid_top: float = minf(maxf(pod_c1.y + ps1 * 0.5 + 12.0, h * 0.36), h - foot - grid_h)
		var spare: float = maxf(h - foot - grid_top - grid_h, 0.0) * 0.42   # a few items: the pod and its tiles sit in the middle, not at the top
		pod_c1.y += spare
		grid_top += spare
		# ---- behind the pod: turning rays in its colour
		rays = Rewards.Rays.new()
		rays.col = col
		rays.count = int({"u": 10, "e": 14, "l": 18}.get(tier, 10)) / (2 if lite else 1)
		rays.reach = float({"u": 200.0, "e": 250.0, "l": 310.0}.get(tier, 200.0))
		rays.position = pod_c0
		rays.modulate.a = 0.0
		rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(rays)
		pod = HomeProp.new()
		pod.kind = "chest"
		pod.tier = tier
		pod.still = true
		pod.size = Vector2(ps0, ps0)
		pod.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pod)
		pod.set_open(0.0)
		fx = Control.new()
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		fx.material = add
		fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx.draw.connect(_draw_fx)
		add_child(fx)
		if String(opts.get("badge", "")) == "star":
			var star := Control.new()
			star.name = "Star"
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
			star.draw.connect(func(): _draw_star(star))
			add_child(star)
		# ---- the top line
		var count := int(opts.get("count", 1))
		var title := String(opts.get("title", String(Rewards.TIER_NAME.get(tier, "SUPPLY POD"))))
		if count > 1:
			title += "  x%d" % count
		var tl := UIKit.title(title, 20, col.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
		tl.position = Vector2(0, 18)
		tl.size = Vector2(w, 26)
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tl)
		if pity:
			var pl := UIKit.title("PITY ITEM INSIDE", 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			pl.position = Vector2(0, 43)
			pl.size = Vector2(w, 16)
			pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(pl)
		# ---- the timeline
		t_lock = float(WIND.get(tier, 0.4))
		t_cards = T_DROP + t_lock + T_OPEN + (0.3 if tier == "l" else 0.0)
		var cascade: bool = n > 6
		var gap: float = 0.08 if cascade else 0.17
		var at: float = t_cards
		for i in n:
			var it: Dictionary = items[i]
			var rr := Rewards.rank(String(it.get("rarity", "common")))
			var rare: bool = rr >= 3
			var last: bool = i == n - 1
			var hold := 0.0
			if rare:
				hold = (0.55 if rr == 3 else 0.95) if (last or not cascade) else 0.25
			if last and n > 1 and rare:
				at += 0.3   # the best one is held back a beat
			var row_n: int = mini(cols, n - (i / cols) * cols)   # the last row is centred
			var row_w: float = row_n * cw + (row_n - 1) * 10.0
			slots.append(Vector2((w - row_w) * 0.5 + (i % cols) * (cw + 10.0) + cw * 0.5, grid_top + (i / cols) * (ch + 10.0) + ch * 0.5))
			var tile := Rewards.tile(it, Vector2(cw, ch), save)
			tile.modulate.a = 0.0
			add_child(tile)
			tiles.append(tile)
			var flip_at: float = at + T_FLY + hold
			plan.append({"t0": at, "hold": hold, "rare": rare, "flip": flip_at, "rank": rr, "done": flip_at + (T_FLIP if rare else 0.0)})
			at += gap + ((hold + T_FLIP + 0.1) if (rare and not cascade) else 0.0)
		t_end = (float(plan[-1].done) if n > 0 else t_cards) + 0.2
		flash = ColorRect.new()
		flash.color = Color(col.lightened(0.6), 0.0)
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flash)
		tip = UIKit.title("TAP TO SKIP", 13, Color(UIKit.SOFT, 0.7), HORIZONTAL_ALIGNMENT_CENTER)
		tip.position = Vector2(0, h - 44.0)
		tip.size = Vector2(w, 20)
		tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tip)
		for i in (6 if lite else 22):
			sparks.append({"a": randf() * TAU, "v": 60.0 + randf() * 170.0, "r": 1.2 + randf() * 2.2, "d": randf() * 0.25})
		_apply()

	func _once(key: String) -> bool:
		if fired.has(key):
			return false
		fired[key] = true
		return not skipped

	func _tap() -> void:
		if closing:
			return
		if t < t_end:
			# skip: everything jumps to the summary
			skipped = true
			t = t_end
			flash.color.a = 0.25
			Sfx.play("claim")
			_apply()
			return
		closing = true
		var pairs: Array = []
		for i in tiles.size():
			var k := String(items[i].get("k", ""))
			if k == "coins" or k == "crystals":
				pairs.append([items[i], slots[i]])
		var hst := host
		var cb := on_close
		var out := create_tween()
		out.tween_property(self, "modulate:a", 0.0, 0.18)
		out.tween_callback(func():
			queue_free()
			for pr in pairs:
				Rewards.fly(hst, pr[1], [pr[0]])
			if cb.is_valid():
				cb.call())

	func _process(delta: float) -> void:
		real_t += delta
		if t < t_end:
			t = minf(t + delta * sp, t_end)
		shake = maxf(shake - delta * 4.0, 0.0)
		flash.color.a = maxf(flash.color.a - delta * 2.2, 0.0)
		_apply()
		fx.queue_redraw()
		var star := get_node_or_null("Star") as Control
		if star != null:
			star.queue_redraw()

	# everything on screen as a function of the show time (so a skip is one assignment)
	func _apply() -> void:
		var open_at: float = T_DROP + t_lock
		# ---- the pod: where, how big, how open
		var c := pod_c0
		var sc := Vector2.ONE
		var rot := 0.0
		if t < T_DROP:
			var k: float = t / T_DROP
			c.y = lerpf(-ps0 * 0.6, pod_c0.y, k * k)
		else:
			var s: float = t - T_DROP   # the settle: a squash that rings out
			var sq: float = exp(-s * 11.0) * cos(s * 26.0) * 0.1
			sc = Vector2(1.0 + sq, 1.0 - sq)
			if _once("land"):
				Sfx.play("tap", 0.7)
				shake = 0.5
				dust_t = real_t
		if t >= T_DROP and t < open_at:
			var kl: float = (t - T_DROP) / t_lock
			rot = sin(real_t * 62.0) * 0.014 * kl * kl
			for j in 3:
				if kl > 0.2 + 0.28 * j and _once("lock%d" % j):
					Sfx.play("tap", 1.0 + 0.18 * j)
		var ko: float = clampf((t - open_at) / T_OPEN, 0.0, 1.0)
		if t >= open_at and _once("open"):
			Sfx.play("merge" if tier != "u" else "claim")
			if tier == "l":
				Sfx.play("unlock")
			shake = 1.0
			flash.color.a = float({"u": 0.16, "e": 0.24, "l": 0.36}.get(tier, 0.16))
		pod.set_open(1.0 - pow(1.0 - clampf(ko / 0.7, 0.0, 1.0), 3.0))
		# the flare out of the core: up fast, then settling to Luna's burst alone
		var beat: float = t - open_at
		var flare: float = 0.0
		if beat > 0.0:
			var len: float = 0.9 if tier == "l" else 0.55
			flare = clampf(beat / 0.1, 0.0, 1.0) * clampf(1.0 - (beat - 0.1) / len, 0.0, 1.0)
		pod.burst_k = 1.0 + flare * float({"u": 0.6, "e": 0.9, "l": 1.5}.get(tier, 0.6))
		# then it makes room for the tiles
		var km: float = clampf((t - (t_cards - 0.12)) / 0.34, 0.0, 1.0)
		km = km * km * (3.0 - 2.0 * km)
		c = c.lerp(pod_c1, km)
		sc *= lerpf(1.0, pod_s1, km)
		if shake > 0.0 and not lite:
			c += Vector2(sin(real_t * 91.0), cos(real_t * 77.0)) * 4.0 * shake
		pod.scale = sc
		pod.rotation = rot
		pod.pivot_offset = Vector2.ZERO
		pod.position = c - pod.size * sc * 0.5 + Vector2(0, (1.0 - sc.y) * ps0 * 0.4)
		rays.position = c
		rays.scale = Vector2.ONE * lerpf(1.0, maxf(pod_s1, 0.6), km)
		rays.modulate.a = clampf((t - T_DROP) / t_lock, 0.0, 1.0) * 0.45 + ko * 0.55
		# ---- the tiles
		var core := _core()
		for i in tiles.size():
			var tile: Control = tiles[i]
			var p: Dictionary = plan[i]
			var face: Control = tile.get_node("Face")
			var back: Control = tile.get_node("Back")
			var chip := tile.get_node_or_null("New") as Control
			var a: float = clampf((t - float(p.t0)) / T_FLY, 0.0, 1.0)
			if t < float(p.t0):
				tile.modulate.a = 0.0
				continue
			if _once("out%d" % i):
				Sfx.play("coin", 1.0 + 0.05 * float(mini(i, 12)))
			var e: float = 1.0 - pow(1.0 - a, 3.0)
			var slot: Vector2 = slots[i]
			var pos: Vector2 = core.lerp(slot, e) + Vector2(0, -46.0 * sin(PI * a))
			var s2 := Vector2.ONE * (lerpf(0.15, 1.0, e) + 0.1 * sin(PI * a))
			var r2: float = (1.0 - e) * 0.5 * (1.0 if i % 2 == 0 else -1.0)
			var up := true
			if bool(p.rare):
				var tf: float = float(p.flip)
				up = t >= tf + T_FLIP * 0.5
				if a >= 1.0 and t < tf:
					var kk: float = (t - float(p.t0) - T_FLY) / maxf(float(p.hold), 0.01)
					r2 = sin(real_t * 55.0) * 0.05 * kk
					back.modulate = Color(1.0 + 0.9 * kk, 1.0 + 0.9 * kk, 1.0 + 0.9 * kk)
					s2 *= 1.0 + 0.05 * kk
				elif t >= tf:
					var f: float = clampf((t - tf) / T_FLIP, 0.0, 1.0)
					s2.x *= absf(1.0 - 2.0 * f) if f < 1.0 else 1.0
					s2.y *= 1.0 + 0.14 * sin(PI * f)
					if f >= 0.5 and _once("flip%d" % i):
						_flip_fx(i, int(p.rank))
			elif a >= 1.0 and _once("in%d" % i):
				Rewards.shine(tile)
			face.visible = up
			back.visible = not up
			if chip != null:
				chip.visible = up
			tile.modulate.a = clampf(a * 4.0, 0.0, 1.0)
			tile.scale = s2
			tile.rotation = r2
			tile.position = pos - tile.size * 0.5
		if t >= t_end and _once_any("end"):
			tip.text = "TAP TO CONTINUE"
			tip.add_theme_color_override("font_color", UIKit.TEXT)
			tip.pivot_offset = tip.size * 0.5
			var tw := tip.create_tween().set_loops()
			tw.tween_property(tip, "modulate:a", 0.55, 0.7)
			tw.tween_property(tip, "modulate:a", 1.0, 0.7)

	func _once_any(key: String) -> bool:   # also after a skip
		if fired.has(key):
			return false
		fired[key] = true
		return true

	func _core() -> Vector2:
		return pod.position + pod.core_at() * pod.scale

	func _flip_fx(i: int, rr: int) -> void:
		var tile: Control = tiles[i]
		var legend: bool = rr >= 4
		Sfx.play("reveal_rare" if (legend and Sfx.DEFS.has("reveal_rare")) else "reveal")
		if legend:
			flash.color = Color(Rewards.rarity_col(String(items[i].get("rarity", "legendary"))).lightened(0.5), 0.28)
			shake = 0.7
		var ring := Rewards.Rays.new()
		ring.col = Rewards.rarity_col(String(items[i].get("rarity", "epic")))
		ring.count = (8 if lite else 14) + (6 if legend else 0)
		ring.reach = tile.size.x * (1.7 if legend else 1.15)
		ring.burst = true
		ring.position = slots[i]
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(ring)
		move_child(ring, tile.get_index())
		Rewards.shine(tile)

	# light over the pod: the dust ring as it lands, the lock ring lighting round, the core flare, sparks
	func _draw_fx() -> void:
		var open_at: float = T_DROP + t_lock
		if dust_t >= 0.0 and real_t - dust_t < 0.45:
			var dk: float = (real_t - dust_t) / 0.45
			var foot: Vector2 = pod.position + Vector2(pod.size.x * 0.5, pod.size.y * 0.86) * pod.scale
			fx.draw_set_transform(foot, 0.0, Vector2(1.0, 0.22))
			fx.draw_arc(Vector2.ZERO, ps0 * (0.3 + 0.5 * dk), 0.0, TAU, 40, Color(col.lightened(0.5), 0.5 * (1.0 - dk)), 3.0, true)
			fx.draw_set_transform_matrix(Transform2D.IDENTITY)
		if t >= T_DROP and t < open_at + 0.2:
			var kl: float = clampf((t - T_DROP) / t_lock, 0.0, 1.0)
			var fade: float = 1.0 - clampf((t - open_at) / 0.2, 0.0, 1.0)
			var lp: Vector2 = pod.position + (pod.lock_at() * pod.scale).rotated(pod.rotation)
			var lr: float = pod.lock_r() * 1.25
			for g in 4:
				fx.draw_circle(lp, lr * (1.0 + 0.9 * g), Color(col, 0.05 * kl * fade))
			fx.draw_arc(lp, lr, -PI * 0.5, -PI * 0.5 + TAU * kl, 32, Color(col.lightened(0.45), 0.95 * fade), 3.0, true)
			if kl >= 1.0:
				fx.draw_circle(lp, lr * 0.55, Color(col.lightened(0.6), 0.8 * fade))
			# light leaking from the seam as the lock comes round
			var top: Vector2 = pod.position + Vector2(pod.size.x * 0.5, pod.size.y * 0.2) * pod.scale
			var bot: Vector2 = pod.position + Vector2(pod.size.x * 0.5, pod.size.y * 0.8) * pod.scale
			fx.draw_line(top, bot, Color(col.lightened(0.5), 0.45 * kl * kl * fade), 2.0, true)
		var beat: float = t - open_at
		if beat > 0.0:
			var core := _core()
			var len: float = 1.0 if tier == "l" else 0.6
			var fk: float = clampf(beat / 0.1, 0.0, 1.0) * clampf(1.0 - (beat - 0.1) / len, 0.0, 1.0)
			if fk > 0.0:
				var big: float = ps0 * float({"u": 0.5, "e": 0.62, "l": 0.9}.get(tier, 0.5)) * pod.scale.x
				for g in 7:
					fx.draw_circle(core, big * (0.12 + 0.15 * g) * (0.6 + 0.4 * fk), Color(col.lightened(0.55), 0.11 * fk))
				fx.draw_circle(core, big * 0.1, Color(1, 1, 1, 0.9 * fk))
			for sp_d in sparks:   # sparks thrown up and out of the core
				var st: float = beat - float(sp_d.d)
				if st <= 0.0 or st > 0.9:
					continue
				var dir := Vector2.from_angle(-PI * 0.5 + (float(sp_d.a) - PI) * 0.42)
				var pp: Vector2 = core + dir * float(sp_d.v) * st * pod.scale.x + Vector2(0, 150.0 * st * st)
				fx.draw_circle(pp, float(sp_d.r), Color(col.lightened(0.5), 1.0 - st / 0.9))

	# the campaign star chest's own badge: a gold star over the lock, gone as the halves part
	func _draw_star(star: Control) -> void:
		var a: float = clampf(1.0 - (t - T_DROP - t_lock) / 0.15, 0.0, 1.0) * clampf(t / T_DROP * 2.0 - 1.0, 0.0, 1.0)
		if a <= 0.0:
			return
		var c: Vector2 = pod.position + (pod.lock_at() * pod.scale).rotated(pod.rotation)
		var r: float = pod.lock_r() * 2.3 * (1.0 + 0.05 * sin(real_t * 4.0))
		var pts := PackedVector2Array()
		for i in 10:
			pts.append(c + Vector2.from_angle(-PI * 0.5 + TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.46))
		star.draw_circle(c, r * 1.08, Color(0.05, 0.04, 0.02, 0.85 * a))
		star.draw_arc(c, r * 1.08, 0.0, TAU, 32, Color(UIKit.GOLD, a), 2.0, true)
		star.draw_colored_polygon(pts, Color(UIKit.GOLD, a))
