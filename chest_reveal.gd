class_name ChestReveal
extends RefCounted
const MT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node itself through UIKit.mo())
# THE BIG ONE: OPENING A SUPPLY POD. The same opening for a Store pod, Open 10, the Home pod, a pod won
# from a mode / quest / season, and the campaign star chest (the pod pictures with a gold star badge):
#
#   ChestReveal.show(host, tier, reward, on_close, opts)
#
#   tier    "u" / "e" / "l" (Uncommon green, Epic purple, Legendary gold: Rewards.tier_col)
#   reward  what was GRANTED already: Progress.grant's shape, or with "items" [{k, n, rarity, bonus}]
#           (Store.chest_open_in). The summary reads NEW and the shard bars from the save (no "Now n": Rewards.SHOW_HAVE).
#   opts    "title": the line at the top (default "EPIC POD"), "count": how many were opened (Open 10),
#           "badge": "star" (the campaign star chest), "save": the save after the grant,
#           "again": {"label": "OPEN ANOTHER", "call": Callable} = the gold button on the summary offers
#           the next pod (a quiet "Done" sits under it); without it the gold button is COLLECT.
#           "paid": how the pod was paid for: "key" (a Keycard: the default, also for a pod that was a prize),
#           "free" (the free open: the card wears a small FREE tag), "crystals" (a crystal flies in and
#           becomes the card). It only changes what the unlock beat shows.
#           "beacon" (a Recruit Beacon, beacons.gd: no card goes in; with "badge": "beacon" the beacon's picture
#           stands over the lock until Luna's own beacon opening is painted; with icons/beacon_closed + beacon_open
#           her beacon stands in place of the pod and opens with its beam, the cards wear icons/beacon_card_back).
#
# WHAT PLAYS (REVIEW-pods.md, 2026-12-01; Rudy: "not just a list... cards that come up in a stacked
# order, one after the other, and when something rare comes an animation showing off what you unlocked"):
#   1  the pod drops in, LOCKED: its lock light is red. THE KEYCARD OPENS IT (2026-12-02): the card of the
#      pod's tier comes up from the bottom of the screen, turns to line up and slides INTO the slot (it is
#      cut off at the slot's edge, so it shortens as it goes in), a click, a nudge of the pod; the light
#      sweeps red > white > the pod's colour, light runs along the seam to the ORB, the orb lights and GROWS
#      (a little past its size and back), the bolts pull outward, a rising hum, a short hold.
#      About 0.9 s Uncommon, 1.1 s Epic, 1.4 s Legendary; "Open another" plays it at 0.6 of that; Open 10
#      plays it once (a fan of cards and "x10"); battery saver: the light only fades from red to accepted.
#      A tap skips it. Where the slot, the light, the orb and the bolts are: HomeProp.SLOT (today's pods:
#      the card goes down into the lock ring, a glow at the lock is the orb) and HomeProp.SLOT2 (Luna's
#      keycard pod, used by itself once icons/pod2_<tier>_* exist: the card goes UP into the foot).
#      Then the halves part and the core flares (as before)
#   2  every reward is a CARD. The cards are dealt out of the core into a fanned stack, face down
#   3  the top card turns face up, the plainest first, the best last. A tap turns the next one; left
#      alone they turn by themselves. A turned card slides down into the tray under the stack.
#   4  a card of Epic grade or better, and any BONUS FIND, is SHOWN OFF: it lifts out of the stack,
#      trembles face down, flips in a burst of rays in its rarity colour, grows, and waits (Legendary
#      is bigger, longer, with a flash and a shake)
#   5  the tray becomes the summary sheet: everything won as tiles, ONE gold button
# Open 10 is one run: the same kind from all ten pods is one card whose number counts up, plain cards
# go by fast, and only Epic and better stops the flow.
# "Skip" jumps to the summary at any moment; nothing ever forces a wait. A single Uncommon pod with
# three plain cards is on its summary in about four and a half seconds untouched (the unlock beat added
# half a second), or in four taps.

const WIND := {"u": 0.4, "e": 0.6, "l": 0.85}       # (the old lock ring wind-up: the unlock beat took its place)
# ---- the unlock beat (the keycard goes into the pod)
const UNLOCK := {"u": 0.9, "e": 1.1, "l": 1.4}      # its whole length in seconds, by pod
const UNLOCK_AGAIN := 0.6                           # "Open another": the same beat, shorter
const UNLOCK_LITE := 0.45                           # battery saver: a fade from locked to accepted, no flight
const K_FLY := 0.38       # shares of the beat: the card has come up and lined up at the slot
const K_IN := 0.58        # ... it is in (the click); the lock light starts its sweep
const K_LIT := 0.74       # ... the light is the pod's colour
const K_RUN0 := 0.62      # light runs from the lock light along the seam ...
const K_RUN1 := 0.78      # ... and has reached the orb
const K_ORB := 0.74       # the orb starts to light and grow (it is full, after a small overshoot, near 0.95)
const K_BOLT0 := 0.78     # the bolts pull outward from here ...
const K_BOLT1 := 0.94     # ... to here
const K_GEM := 0.26       # paid with crystals: the crystal becomes the card here
const RED := Color(1.0, 0.16, 0.14)
# Luna's keycard picture (icons/keycard_<tier>.png, cut by tools/cut_pods.gd): the card lies at a slant in it.
const KEY_AXIS := 2.566   # the angle (radians) from its far end to its CONTACT end in the picture: that end goes in first
const KEY_SHORT := 0.39   # the card's short side, as a share of the picture's width
const KEY_LONG := 0.84    # ... and its long side
const T_DROP := 0.38
const T_OPEN := 0.42
const T_DEAL := 0.24      # a card's flight from the core to the stack
const T_TURN := 0.2       # a plain card turning face up
const T_RISE := 0.28      # a show-off card lifting out of the stack
const T_FLIP := 0.24
const T_LEAVE := 0.24     # a turned card sliding into the tray
const T_SUM := 0.32       # the tray becoming the summary sheet
const COLLECT_LIFT := 56.0   # COLLECT: each prize lifts this far off the sheet (its time and stagger are motion.gd's tokens)
const COLLECT_SMALL := 0.6   # ... and shrinks to this as it goes
const LINGER := 0.45      # a plain card stays face up this long when nobody taps
const LINGER_FAST := 0.2  # ... in a long run (Open 10, or more than six cards)
const HOLD_SHOW := {3: 0.3, 4: 0.6, 5: 0.6}       # by rarity rank (3 Epic, 4 Legendary, 5 Mythic): the tremble before the flip
const LINGER_SHOW := {3: 1.9, 4: 2.6, 5: 2.6}     # how long it is held up when nobody taps
const BIG_SHOW := {3: 1.22, 4: 1.4, 5: 1.4}       # how much it grows
const RANK := Rewards.RANK
enum {WAIT, DEAL, STACK, TURN, SHOWN, LEAVE, DONE}
static var _played := {}   # tier -> times shown this session (a repeat plays faster)
static var _again_next := false   # the next show() was asked for by "Open another" (its unlock beat is shorter)

# how long the unlock beat is, in seconds
static func unlock_len(tier: String, again: bool = false, lite: bool = false) -> float:
	if lite:
		return UNLOCK_LITE
	return float(UNLOCK.get(tier, 0.9)) * (UNLOCK_AGAIN if again else 1.0)

# the Keycard that opens a pod of that tier (the large cut if it is there, else the small icon)
static func key_tex(tier: String) -> Texture2D:
	return UIKit.ic("keycard_" + tier, "key_l" if tier == "l" else ("mat_key_" + tier))

# LUNA'S BEACON OPENING (2026-12-04, tools/cut_beacons.gd): her closed beacon and the same beacon open with its beam,
# both on one 512 canvas, NOT cropped. Her two pictures are not the same size: BCN_* line their bodies up (measured
# on the cut pictures: the body's middle and the top of its bottom band; the open one's body is BCN_OPEN_K smaller).
const BCN_CLOSED_AT := Vector2(0.499, 0.665)
const BCN_OPEN_AT := Vector2(0.511, 0.655)
const BCN_OPEN_K := 1.342
const BCN_SIZE := 1.2      # the closed picture against the pod's size
const BCN_BACK_EDGE := Color(0.45, 0.85, 1.0)   # the edge of a beacon's card back (her star's light)
static func beacon_tex(open: bool) -> Texture2D:
	return UIKit.ic("beacon_open" if open else "beacon_closed")

# the card back of a beacon opening (null: not painted, the pod's back is used)
static func beacon_back() -> Texture2D:
	return UIKit.ic("beacon_card_back")

# kept for older callers and the smoke check: these live in Rewards now
static func icon_of(item: Dictionary) -> Texture2D:
	return Rewards.icon_of(item)

static func name_of(item: Dictionary) -> String:
	return Rewards.name_of(item)

static func merged(items: Array) -> Array:
	return Rewards.merged(items)

# one card a kind (phone note 2026-12-02: a pod's coins came as two tiles, "x400 Now 3072" and
# "x600 Now 3072"): the same thing twice is folded into one card before the deal, with the higher
# rarity of the two. A bonus find keeps its OWN card (shown off, "BONUS FIND", its own amount), so a
# kind can still have two cards: then only the last of them says "Now n" (the others carry "quiet").
# Gear pieces stay one card each.
static func fold(items: Array) -> Array:
	var out: Array = []
	var at := {}
	for it in items:
		if typeof(it) != TYPE_DICTIONARY:
			continue
		var k := String(it.get("k", ""))
		var key := "%s/%s%s" % [k, String(it.get("hero", "")), "/bonus" if bool(it.get("bonus", false)) else ""]
		if k == "gear" or not at.has(key):
			if k != "gear":
				at[key] = out.size()
			var c: Dictionary = Dictionary(it).duplicate()
			c.erase("quiet")
			out.append(c)
			continue
		var m: Dictionary = out[int(at[key])]
		m["n"] = int(m.get("n", 0)) + int(it.get("n", 0))
		if Rewards.rank(String(it.get("rarity", "common"))) > Rewards.rank(String(m.get("rarity", "common"))):
			m["rarity"] = String(it.get("rarity", "common"))
	out.sort_custom(func(a, b): return Rewards.rank(String(a.get("rarity", "common"))) < Rewards.rank(String(b.get("rarity", "common"))))
	var per := {}    # the whole reward's count of a kind (NEW and the shard bar agree across its cards)
	var last := {}   # the last card of a kind: the only one that says "Now"
	for i in out.size():
		var pk := "%s/%s" % [String(out[i].get("k", "")), String(out[i].get("hero", ""))]
		per[pk] = int(per.get(pk, 0)) + int(out[i].get("n", 0))
		last[pk] = i
	for i in out.size():
		var it: Dictionary = out[i]
		var pk2 := "%s/%s" % [String(it.get("k", "")), String(it.get("hero", ""))]
		if String(it.get("k", "")) == "gear":
			it["kn"] = int(it.get("kn", 1))
			continue
		it["kn"] = int(per[pk2])
		if int(last[pk2]) != i:
			it["quiet"] = true
	return out

# is this item shown off (Epic grade or better, or a bonus find)
static func is_show(item: Dictionary) -> bool:
	return Rewards.rank(String(item.get("rarity", "common"))) >= 3 or bool(item.get("bonus", false))

static func show(host: Control, tier: String, reward: Dictionary, on_close: Callable = Callable(), opts: Dictionary = {}) -> Control:
	var o := Opening.new()
	o.tier = tier if Rewards.TIER_RARITY.has(tier) else "u"
	o.items = fold(Rewards.items(reward))
	o.on_close = on_close
	o.opts = opts
	o.host = host
	o.sp = 1.0 if int(_played.get(o.tier, 0)) == 0 else 1.5
	o.is_again = _again_next
	_again_next = false
	_played[o.tier] = int(_played.get(o.tier, 0)) + 1
	host.add_child(o)
	o.add_to_group("sheet_cover")   # a drawer under the opening does not take a drag (sheet_drag.gd)
	return o

# The screen behind the opening (a LOCAL recipe, to be swapped for the shared one in ui_kit.gd): a deep
# blue-to-black gradient, a wide soft glow in the pod's colour where the cards are, a few faint motes.
class PodSky extends Control:
	var col := Color.WHITE
	func _draw() -> void:
		var top := Color(0.035, 0.06, 0.13, 1.0)
		var bot := Color(0.004, 0.008, 0.02, 1.0)
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]), PackedColorArray([top, top, bot, bot]))
		var c := Vector2(size.x * 0.5, size.y * 0.36)
		for i in 40:   # many thin steps, so the glow has no rings
			draw_circle(c, size.x * (0.95 - 0.022 * i), Color(col, 0.0042))
		var rng := RandomNumberGenerator.new()
		rng.seed = 41
		for i in 26:
			var p := Vector2(rng.randf() * size.x, rng.randf() * size.y)
			draw_circle(p, 0.8 + rng.randf() * 1.2, Color(col.lightened(0.6), 0.05 + rng.randf() * 0.1))

# one reward in the run: its big card, its tile on the summary, where it is in its life
class Card extends RefCounted:
	var item := {}
	var big: Control
	var tile: Control
	var state := 0
	var st := 0.0             # seconds in this state
	var rank := 0
	var rare := false         # shown off
	var mini := false         # a short show-off (an Epic card of an Epic pod inside Open 10)
	var bonus := false
	var col := Color.WHITE
	var pos := Vector2.ZERO   # where it lies in the stack
	var rot := 0.0
	var n := 1
	var amount := ""

class Opening extends Control:
	var tier := "u"
	var items: Array = []
	var on_close := Callable()
	var opts := {}
	var host: Control
	var sp := 1.0
	var t := 0.0              # show time of the pod (already sped up)
	var t_end := 1.0e9        # the moment the summary came (older capture tools read it)
	var real_t := 0.0
	var rt := 0.0             # time since the first card left the core
	var sum_t := 0.0
	var phase := 0            # 0 the pod opens, 1 the cards, 2 the summary
	var col := Color.WHITE
	var lite := false
	var fast := false
	var pod: HomeProp
	var rays: Rewards.Rays
	var show_rays: Rewards.Rays
	var show_a := 0.0
	var fx: Control           # light drawn over the pod (added): the lock ring, the flare, sparks
	var flash: ColorRect
	var dim: Button
	var chip: Control
	var sheet: Control
	var skip_btn: Button
	var btn_main: Button
	var btn_done: Button
	var cards: Array = []
	var cur := 0
	var n := 0
	var deal_gap := 0.06
	var card_sz := Vector2(178, 240)
	var stage_c := Vector2.ZERO
	var tile_w := 104.0
	var tray_s := 0.7
	var tray_slots: Array = []
	var sum_slots: Array = []
	var t_lock := 0.4
	var t_cards := 1.2        # the first card leaves the core
	var ps0 := 200.0          # the pod's size centre stage
	var pod_c0 := Vector2.ZERO
	var pod_c1 := Vector2.ZERO
	var pod_s1 := 1.0
	var fired := {}
	var skipped := false
	var closing := false
	var frozen := false
	var collect_t := -1.0     # seconds since COLLECT was pressed (-1: not yet): the prizes lift away (_close, _apply_cards)
	var shake := 0.0
	var sparks: Array = []
	var dust_t := -1.0
	var is_again := false     # opened by "Open another"
	var paid := "key"         # "key" / "free" / "crystals" (opts "paid")
	var bart: Control         # Luna's beacon itself in place of the pod (a beacon opening, once she painted it; _draw_bart)
	var key_n := 1            # how many cards go in (Open 10: a fan of three stands for the ten)
	var key_pic: Texture2D
	var gem_pic: Texture2D
	var keyfx: Control        # the keycard(s), over the pod
	var over: Control         # over the card: the lock light
	var tag: Control          # "FREE" or "x10" beside the card
	var key_skipped := false  # a tap went past the unlock beat: its sounds stay silent
	var frame_dt := 1.0 / 60.0  # this frame's delta (eases that chase a target stay the same speed at 30, 60 or 120 fps)
	var ff := false            # a tap during the unlock beat: the rest of the beat plays 4x fast instead of jumping

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # it fills the host by its anchors (a plain "size =" here warned on the phone)
		z_index = 60
		add_to_group("motion")   # PerfIdle keeps the full frame rate while the show plays (perf_idle.gd)
		col = Rewards.tier_col(tier)
		lite = Perf.lite()
		var w: float = host.size.x
		var h: float = host.size.y
		var save: Dictionary = opts.get("save", {})
		if save.is_empty():
			save = Progress.read()
		# the page behind goes quiet, but the screen is never one flat colour (DESIGN-BAR rule 7): a deep
		# gradient, a wide soft glow in the pod's colour behind the cards, a few faint motes
		var shade := ChestReveal.PodSky.new()
		shade.col = col
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
		dim = Button.new()   # every tap that is not a button lands here: the next card
		dim.set_meta("no_press", true)   # an overlay, not a button (no press, no tap sound)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		var ds := StyleBoxEmpty.new()
		for stn in ["normal", "hover", "pressed", "focus", "disabled"]:
			dim.add_theme_stylebox_override(stn, ds)
		add_child(dim)
		dim.pressed.connect(_tap)
		set_meta("back", _on_back)   # the phone's Back skips to the summary, then closes (app_guard.gd; night round 4)
		modulate.a = 0.0
		UIKit.mo().fade_to(self, 1.0, MT.T_SELECT)   # (w1_motion: a token; it was 0.14)
		n = items.size()
		var count := int(opts.get("count", 1))
		fast = n > 6 or count > 1
		# ---- the layout: the title, the pod (it shrinks to the top), the stack, the tray under it
		ps0 = 228.0 if tier == "l" else 204.0
		if HomeProp.has_pod2(tier):   # the keycard pods: one size of stage for all three, so they keep their painted sizes (Legendary the biggest)
			ps0 = 250.0
		pod_c0 = Vector2(w * 0.5, h * 0.4)
		var ps1: float = 96.0 if h >= 760.0 else 80.0
		pod_s1 = ps1 / ps0
		pod_c1 = Vector2(w * 0.5, 56.0 + ps1 * 0.5)
		var pod_bot: float = 56.0 + ps1
		card_sz = Vector2(0.74, 1.0) * clampf(h * 0.3, 196.0, 264.0)
		stage_c = Vector2(w * 0.5 - 14.0, pod_bot + 44.0 + card_sz.y * 0.5)
		var cols: int = clampi(n, 1, 4) if n <= 4 else (3 if n <= 6 else 4)
		var rows: int = maxi(ceili(float(n) / cols), 1)
		tile_w = minf((w - 32.0 - 10.0 * (cols - 1)) / cols, 112.0)
		var has_again: bool = opts.has("again")
		var sum_top0: float = pod_bot + 22.0
		var sum_bot: float = h - (164.0 if has_again else 118.0)
		while rows * (tile_w * 1.34 + 10.0) - 10.0 > sum_bot - sum_top0 and tile_w > 70.0:
			tile_w -= 4.0
		var tile_h: float = tile_w * 1.34
		var grid_h: float = rows * (tile_h + 10.0) - 10.0
		var sum_top: float = sum_top0 + maxf(sum_bot - sum_top0 - grid_h, 0.0) * 0.28
		var tray_top: float = stage_c.y + card_sz.y * 0.5 + 46.0
		# (size check 2026-12-03: up to full size, was 0.8, so the names and "Now n" on a few tiles read at 12 px when
		# there is room; a big pod's tray still shrinks to fit)
		tray_s = clampf((h - 70.0 - tray_top) / grid_h, 0.36, 1.0)
		for i in n:
			var r: int = i / cols
			var row_n: int = mini(cols, n - r * cols)   # the last row is centred
			var row_w: float = row_n * tile_w + (row_n - 1) * 10.0
			var sx: float = (w - row_w) * 0.5 + (i % cols) * (tile_w + 10.0) + tile_w * 0.5
			sum_slots.append(Vector2(sx, sum_top + r * (tile_h + 10.0) + tile_h * 0.5))
			tray_slots.append(Vector2(w * 0.5 + (sx - w * 0.5) * tray_s, tray_top + (r * (tile_h + 10.0) + tile_h * 0.5) * tray_s))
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
		if pod.is_pod2():   # the keycard pod stands taller than its control: it shrinks a little more to sit over the cards
			pod_s1 /= HomeProp.POD2_H
		# ---- the unlock beat: the keycard over the pod, then the lock light over the card
		paid = String(opts.get("paid", "key"))
		if not (paid in ["key", "free", "crystals", "beacon"]):
			paid = "key"
		key_n = 3 if count > 1 else 1
		key_pic = null if paid == "beacon" else ChestReveal.key_tex(tier)   # (a Recruit Beacon: no card goes in, the beacon badge stands over the lock)
		if paid == "beacon" and ChestReveal.beacon_tex(false) != null and ChestReveal.beacon_tex(true) != null:
			pod.visible = false   # (it still keeps the places: the beacon stands where it would)
			bart = Control.new()
			bart.name = "BeaconArt"
			bart.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bart.draw.connect(_draw_bart)
			add_child(bart)
		gem_pic = UIKit.ic("ic_crystal", "crystal")
		keyfx = Control.new()
		keyfx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		keyfx.draw.connect(_draw_key)
		add_child(keyfx)
		over = Control.new()
		over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		over.draw.connect(_draw_over)
		add_child(over)
		if not lite and (paid == "free" or count > 1):
			tag = UIKit.chip("FREE" if count <= 1 else "x%d" % count, col)
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tag.modulate.a = 0.0
			add_child(tag)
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
		elif String(opts.get("badge", "")) == "beacon" and bart == null:   # (Luna's beacon stands there itself)
			var bcn := Control.new()
			bcn.name = "Beacon"
			bcn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bcn.draw.connect(func(): _draw_beacon(bcn))
			add_child(bcn)
		# ---- the top line
		var title := String(opts.get("title", String(Rewards.TIER_NAME.get(tier, "SUPPLY POD"))))
		if count > 1:
			title += "  x%d" % count
		var tl := UIKit.title(title, 20, col.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
		tl.position = Vector2(0, 18)
		tl.size = Vector2(w, 26)
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tl)
		# ---- the light behind a card that is shown off
		show_rays = Rewards.Rays.new()
		show_rays.count = 16
		show_rays.reach = 240.0
		show_rays.position = stage_c
		show_rays.modulate.a = 0.0
		show_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(show_rays)
		# ---- the summary's sheet: a raised panel under the tiles (it fades in when the tray becomes the summary)
		if n > 0:
			var x0: float = w
			var x1: float = 0.0
			for sl in sum_slots:
				x0 = minf(x0, (sl as Vector2).x - tile_w * 0.5)
				x1 = maxf(x1, (sl as Vector2).x + tile_w * 0.5)
			var sp_panel := Panel.new()
			var shs := UIKit.box(Color(0.05, 0.08, 0.15, 0.72), Color(col, 0.28), 26, 1)
			Rewards.lift(shs, col, 14)
			sp_panel.add_theme_stylebox_override("panel", shs)
			sp_panel.position = Vector2(maxf(x0 - 14.0, 6.0), sum_top - 14.0)
			sp_panel.size = Vector2(minf(x1 + 14.0, w - 6.0) - sp_panel.position.x, grid_h + 28.0)
			sp_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var ssh := Rewards.Sheen.new()
			ssh.top = Color(col.lightened(0.3), 0.12)
			ssh.radius = 25.0
			ssh.inset = 1.0
			ssh.set_anchors_preset(Control.PRESET_FULL_RECT)
			ssh.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sp_panel.add_child(ssh)
			sp_panel.modulate.a = 0.0
			add_child(sp_panel)
			sheet = sp_panel
		# ---- the cards (the first to turn lies on top: added last) and their tiles
		var tier_rank: int = Rewards.rank(Rewards.tier_rarity(tier))
		for i in n:
			var c := ChestReveal.Card.new()
			c.item = items[i]
			c.rank = Rewards.rank(String(c.item.get("rarity", "common")))
			c.bonus = bool(c.item.get("bonus", false))
			c.rare = ChestReveal.is_show(c.item)
			c.mini = c.rare and fast and not c.bonus and c.rank <= tier_rank and c.rank < 4
			c.col = Rewards.rarity_col(String(c.item.get("rarity", "common")))
			c.n = int(c.item.get("n", 1))
			c.amount = String(Rewards.detail(c.item, save).amount)
			cards.append(c)
		for i in range(n - 1, -1, -1):
			var c2: ChestReveal.Card = cards[i]
			c2.big = _make_card(c2)
			c2.big.modulate.a = 0.0
			add_child(c2.big)
		for i in n:
			var c3: ChestReveal.Card = cards[i]
			c3.tile = Rewards.tile(c3.item, Vector2(tile_w, tile_h), save)
			c3.tile.modulate.a = 0.0
			add_child(c3.tile)
		deal_gap = minf(0.07, 0.42 / maxf(float(n), 1.0))
		# ---- the timeline of the pod
		t_lock = ChestReveal.unlock_len(tier, is_again, lite) * sp   # the show clock runs at sp: the beat keeps its real length
		t_cards = T_DROP + t_lock + T_OPEN + (0.3 if tier == "l" else 0.0)
		flash = ColorRect.new()
		flash.color = Color(col.lightened(0.6), 0.0)
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flash)
		# ---- Skip (while the cards turn), then the summary's buttons
		skip_btn = UIKit.ghost_button("Skip", 13)
		UIKit.tap_tall(skip_btn, 44.0, 38.0)   # a 44 px finger area, the outline still drawn 38 (size check 2026-12-03)
		skip_btn.position = Vector2(w * 0.5 - 54.0, h - 59.0)
		skip_btn.size = Vector2(108, 44)
		skip_btn.pressed.connect(_skip)
		add_child(skip_btn)
		var again: Dictionary = opts.get("again", {})
		btn_main = UIKit.gold_button(String(again.get("label", "COLLECT")), 18)
		btn_main.position = Vector2(32.0, h - (150.0 if has_again else 104.0))
		btn_main.size = Vector2(w - 64.0, 56)
		btn_main.visible = false
		btn_main.pressed.connect(func(): _close(has_again))
		add_child(btn_main)
		if again.get("icon", null) is Texture2D:   # what the next one costs: the Keycard or the crystal, small, at the left of the button
			var bi := TextureRect.new()
			bi.texture = again.icon
			bi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bi.position = Vector2(22, 14)
			bi.size = Vector2(28, 28)
			bi.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn_main.add_child(bi)
		if has_again:
			btn_done = UIKit.ghost_button("Done", 14)
			btn_done.position = Vector2(w * 0.5 - 70.0, h - 82.0)
			btn_done.size = Vector2(140, 40)
			btn_done.visible = false
			btn_done.pressed.connect(func(): _close(false))
			add_child(btn_done)
		for i in (6 if lite else 22):
			sparks.append({"a": randf() * TAU, "v": 60.0 + randf() * 170.0, "r": 1.2 + randf() * 2.2, "d": randf() * 0.25})
		_apply_pod()
		_apply_cards()

	# A reward as a big card: a frame in its rarity colour, the picture large, the amount, a short name.
	# "Face" and "Back" children; the back wears the pod's colour and its picture, so the grade is a surprise.
	func _make_card(c: ChestReveal.Card) -> Control:
		var card := Control.new()
		card.size = card_sz
		card.pivot_offset = card_sz * 0.5
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rc := c.col
		var face := PanelContainer.new()
		face.name = "Face"
		face.set_anchors_preset(Control.PRESET_FULL_RECT)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.clip_contents = true
		var fs := UIKit.box(Color(rc.r * 0.16 + 0.03, rc.g * 0.16 + 0.04, rc.b * 0.16 + 0.07, 1.0), rc, 22, 3)
		fs.set_content_margin_all(3)
		Rewards.lift(fs, rc, 12)   # depth, not a flat box (DESIGN-BAR rule 7): a soft shadow, lit from the top, a glow behind the picture
		face.add_theme_stylebox_override("panel", fs)
		var sheen := Rewards.Sheen.new()
		sheen.top = Color(rc.lightened(0.25), 0.3)
		sheen.bot = Color(0, 0, 0, 0.22)
		sheen.radius = 19.0
		sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(sheen)
		var glow := Rewards.Glow.new()
		glow.col = rc
		glow.k = 1.6
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(glow)
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr := TextureRect.new()
		tr.texture = Rewards.icon_of(c.item)
		tr.custom_minimum_size = Vector2(0, card_sz.y * 0.5)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
		var amount := UIKit.title(c.amount, 30, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		amount.name = "Amount"
		v.add_child(amount)
		var nm := UIKit.label(Rewards.name_of(c.item), 14, rc.lightened(0.35), HORIZONTAL_ALIGNMENT_CENTER)
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(nm)
		var pad := MarginContainer.new()
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad.add_theme_constant_override("margin_left", 6)
		pad.add_theme_constant_override("margin_right", 6)
		pad.add_theme_constant_override("margin_top", 10)
		pad.add_theme_constant_override("margin_bottom", 10)
		pad.add_child(v)
		face.add_child(pad)
		face.visible = false
		card.add_child(face)
		var back := PanelContainer.new()
		back.name = "Back"
		back.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bcol: Color = ChestReveal.BCN_BACK_EDGE if paid == "beacon" and ChestReveal.beacon_back() != null else col   # (a beacon's card: her dark metal back, a cyan edge like its light)
		var bs := UIKit.box(Color(0.04, 0.05, 0.07, 1.0) if bcol != col else Color(col.r * 0.14 + 0.03, col.g * 0.14 + 0.05, col.b * 0.14 + 0.09, 1.0), Color(bcol, 0.85), 22, 3)
		bs.set_content_margin_all(3)
		Rewards.lift(bs, bcol, 10)
		back.add_theme_stylebox_override("panel", bs)
		var bsheen := Rewards.Sheen.new()
		bsheen.top = Color(bcol.lightened(0.2), 0.26 if bcol == col else 0.1)
		bsheen.bot = Color(0, 0, 0, 0.25)
		bsheen.radius = 19.0
		bsheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.add_child(bsheen)
		var mark := TextureRect.new()   # the pod's own picture, dimmed, as the card back
		var own_back: Texture2D = UIKit.ic("card_back_%s" % tier)   # Luna's card back for this pod (2026-12-01): the whole card
		var sq_back: Texture2D = ChestReveal.beacon_back() if paid == "beacon" else null   # a beacon's hero card back: square, kept square
		if sq_back != null:
			own_back = sq_back
		mark.texture = own_back if own_back != null else UIKit.ic("chest2_%s_closed" % tier, "ic_chest_%s" % tier)
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.stretch_mode = TextureRect.STRETCH_SCALE if own_back != null and sq_back == null else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mark.modulate = Color(1, 1, 1, 1.0 if own_back != null else 0.34)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mm := MarginContainer.new()
		mm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
			mm.add_theme_constant_override(side, 2 if own_back != null else 26)
		mm.add_child(mark)
		back.add_child(mm)
		card.add_child(back)
		return card

	func _once(key: String) -> bool:
		if fired.has(key):
			return false
		fired[key] = true
		return not skipped

	# ------------------------------------------------------------------ taps
	func _tap() -> void:
		if closing or frozen:
			return
		if phase == 0:
			if t < T_DROP + t_lock:   # a tap skips the unlock beat: straight to the opening
				# (key_skipped stays false: the keycard and its sounds play out at 4x instead of vanishing)
				ff = true   # (2026-12-02 motion pass: the rest of the beat plays fast; the doors no longer snap open)
			else:
				t = maxf(t, t_cards)   # the pod is open now
			return
		if phase != 1 or cur >= n:
			return
		var c: ChestReveal.Card = cards[cur]
		match c.state:
			WAIT, DEAL, STACK:   # still being dealt: the stack is whole now
				rt = maxf(rt, deal_gap * n + T_DEAL)
				for cc in cards:
					var c0: ChestReveal.Card = cc
					if c0.state <= DEAL:
						c0.state = STACK
			TURN:
				if c.rare:   # a show-off is never tapped past: it lands face up first
					c.st = _turn_len(c)
				else:
					_advance()
			SHOWN:
				if not c.rare or c.st > 0.25:
					_advance()

	# Back (AppGuard.close_top_sheet): the shade stands before the tap catcher, so Back never found this opening and
	# fell through to "Press back again to leave"
	func _on_back() -> void:
		if closing or frozen:
			return
		if phase == 2:
			_close(false)
		else:
			_skip()

	func _skip() -> void:
		if closing or phase == 2:
			return
		skipped = true
		t = maxf(t, t_cards + 0.4)
		for cc in cards:
			var c: ChestReveal.Card = cc
			c.state = DONE
			c.big.visible = false
		cur = n
		Sfx.play("claim")
		flash.color.a = 0.2
		_to_summary()

	func _close(again: bool) -> void:
		if closing:
			return
		closing = true
		var pairs: Array = []
		for i in n:
			var k := String(items[i].get("k", ""))
			if k == "coins" or k == "crystals":
				pairs.append([items[i], sum_slots[i]])
		var hst := host
		var cb: Callable = Dictionary(opts.get("again", {})).get("call", Callable()) if again else on_close
		# (w1_motion, 10 Dec; AUDIT-au_motion.md "the pod opening's last beat: COLLECT just closes".) COLLECT LANDS:
		# the phone confirms, every prize lifts off the sheet and shrinks away upward, one after the other (the list
		# stagger, T_PAGE each, the exit ease: _apply_cards reads collect_t), the buttons and the sheet let go, THEN
		# the layer fades (T_CLOSE) and the coins stream on to the counter from where their tiles went. "It is yours
		# now." Not for "Open another" (the next pod is the answer), in battery saver or under Reduce motion: there it
		# is the short fade alone, as before.
		var mo := UIKit.mo()
		var lands: bool = not again and mo != null and not mo.still() and not mo.reduced and n > 0
		var out := create_tween()
		if lands:
			Sfx.play("collect")   # (a named hook: silent until the sound pass makes it)
			Haptic.confirm()
			collect_t = 0.0
			add_to_group("motion")
			for b in [btn_main, btn_done]:
				if b != null and is_instance_valid(b):
					(b as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE   # (not `disabled`: that would turn the gold button grey as it goes)
					mo.fade_to(b as Button, 0.0, MT.T_CLOSE)
			for pr in pairs:
				pr[1] = (pr[1] as Vector2) + Vector2(0.0, -COLLECT_LIFT)
			out.tween_interval(MT.stagger(n - 1) + MT.T_PAGE - MT.T_CLOSE * 0.5)   # (the fade overlaps the last tile's lift by half)
		MT.eased(out.tween_property(self, "modulate:a", 0.0, MT.T_REDUCED if (mo != null and mo.reduced) else MT.T_CLOSE), MT.EXIT)
		out.tween_callback(func():
			queue_free()
			for pr in pairs:
				Rewards.fly(hst, pr[1], [pr[0]])
			if cb.is_valid():
				ChestReveal._again_next = again
				cb.call()
				ChestReveal._again_next = false)

	# ------------------------------------------------------------------ the run
	func _turn_len(c: ChestReveal.Card) -> float:
		return (T_RISE + _hold(c) + T_FLIP) if c.rare else T_TURN

	func _hold(c: ChestReveal.Card) -> float:
		return 0.12 if c.mini else float(HOLD_SHOW.get(clampi(c.rank, 3, 5), 0.3))

	func _big(c: ChestReveal.Card) -> float:
		if not c.rare:
			return 1.0
		return 1.1 if c.mini else float(BIG_SHOW.get(clampi(c.rank, 3, 5), 1.22))

	func _linger(c: ChestReveal.Card) -> float:
		if c.rare:
			return 0.9 if c.mini else float(LINGER_SHOW.get(clampi(c.rank, 3, 5), 1.9))
		return LINGER_FAST if fast else LINGER

	func _advance() -> void:
		var c: ChestReveal.Card = cards[cur]
		c.state = LEAVE
		c.st = 0.0
		if is_instance_valid(chip):
			chip.queue_free()
		chip = null
		cur += 1

	func _run(dt: float) -> void:
		for i in n:
			var c: ChestReveal.Card = cards[i]
			if c.state == WAIT and rt >= deal_gap * i:
				c.state = DEAL
				c.st = 0.0
				if i < 6 and _once("deal%d" % i):
					Sfx.play("card", 1.0 + 0.05 * i)
			else:
				c.st += dt
			match c.state:
				DEAL:
					if c.st >= T_DEAL:
						c.state = STACK
				TURN:
					if c.st >= _turn_len(c):
						c.state = SHOWN
						c.st = 0.0
						if not c.rare:
							Sfx.play("coin", 1.0 + 0.05 * float(mini(i, 12)))
							Rewards.feel(String(c.item.get("rarity", "common")))   # (w1_motion: the hand, by the one ladder of weight)
							Rewards.shine(c.big)
				SHOWN:
					if i == cur and c.st >= _linger(c):
						_advance()
				LEAVE:
					if c.st >= T_LEAVE:
						c.state = DONE
						c.big.visible = false
		if cur < n:
			var nx: ChestReveal.Card = cards[cur]
			var last: ChestReveal.Card = cards[n - 1]
			if nx.state == STACK and last.state >= STACK and (cur == 0 or (cards[cur - 1] as ChestReveal.Card).state >= LEAVE):
				nx.state = TURN
				nx.st = 0.0
				if nx.rare:
					show_rays.col = nx.col
					show_rays.count = (10 if lite else 16) + (6 if nx.rank >= 4 else 0)
					show_rays.reach = card_sz.y * (1.25 if nx.rank >= 4 else 1.0)
					show_rays.gain = 2.6 if nx.rank >= 4 else 2.0
		elif n == 0 or (cards[n - 1] as ChestReveal.Card).state == DONE:
			_to_summary()
		# capture stops (tools/dev: store.gd _dbg_pod): hold the picture at a named moment
		var stop := String(opts.get("dbg_stop", ""))
		if stop == "deal" and cur == 1 and n > 1 and (cards[1] as ChestReveal.Card).state == SHOWN and (cards[1] as ChestReveal.Card).st > 0.12:
			frozen = true
		elif stop == "show" and cur < n and (cards[cur] as ChestReveal.Card).rare and (cards[cur] as ChestReveal.Card).state == SHOWN and (cards[cur] as ChestReveal.Card).st > 0.45:
			frozen = true

	func _to_summary() -> void:
		if phase == 2:
			return
		phase = 2
		sum_t = 0.0
		t_end = t
		if is_instance_valid(chip):
			chip.queue_free()
		chip = null
		skip_btn.visible = false
		if not skipped:
			Sfx.play("claim")
		for b in [btn_main, btn_done]:
			if b != null:
				var bb: Button = b
				bb.visible = true
				bb.modulate.a = 0.0
				UIKit.mo().fade_to(bb, 1.0, MT.T_PAGE, T_SUM * 0.6)   # (w1_motion: a token)

	# the rays, the flash, the sound, the name chip: the moment a shown-off card turns its face
	func _show_fx(c: ChestReveal.Card) -> void:
		var legend: bool = c.rank >= 4 and not c.mini
		Sfx.play("reveal_rare" if (legend and Sfx.DEFS.has("reveal_rare")) else "reveal")
		Rewards.feel(String(c.item.get("rarity", "epic")))   # (w1_motion: the hand, by the one ladder: the thud for Epic, twice for Legendary)
		if legend:
			Sfx.play("unlock")
			shake = 0.8
		flash.color = Color(c.col.lightened(0.5), 0.3 if legend else (0.08 if c.mini else 0.16))
		var ring := Rewards.Rays.new()
		ring.col = c.col
		ring.count = (8 if lite else 14) + (6 if legend else 0)
		ring.reach = card_sz.x * (1.9 if legend else 1.3)
		ring.burst = true
		ring.position = stage_c + Vector2(14.0, -10.0)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(ring)
		move_child(ring, show_rays.get_index() + 1)
		Rewards.shine(c.big)
		if c.mini:
			return
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIKit.pill(c.col.lightened(0.15), 12, Vector2(12, 3)))
		pc.add_child(UIKit.title("BONUS FIND" if c.bonus else Rewards.rarity_name(String(c.item.get("rarity", "epic"))).to_upper(), 13, Color(0.03, 0.04, 0.08)))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.z_index = 3
		add_child(pc)
		pc.reset_size()
		pc.position = Vector2(stage_c.x + 14.0 - pc.size.x * 0.5, stage_c.y - 10.0 - card_sz.y * _big(c) * 0.5 - pc.size.y - 8.0)
		pc.modulate.a = 0.0
		UIKit.mo().fade_to(pc, 1.0, MT.T_SELECT)   # (w1_motion: a token)
		chip = pc

	func _process(delta: float) -> void:
		real_t += delta
		frame_dt = delta
		if collect_t >= 0.0:
			collect_t += delta
		if not frozen:
			t += delta * sp * (4.0 if ff and t < T_DROP + t_lock else 1.0)
			if phase == 0 and t >= t_cards:
				phase = 1
				rt = 0.0
			elif phase == 1:
				rt += delta * sp
				_run(delta * sp)
			elif phase == 2:
				sum_t += delta
				if sum_t > 1.0 and is_in_group("motion"):   # the summary stands still now: the screen may rest
					remove_from_group("motion")
				if String(opts.get("dbg_stop", "")) == "sum" and sum_t > 0.9:
					frozen = true
			if phase == 0 and String(opts.get("dbg_stop", "")) == "sum" and t > 0.2:
				_skip()
			# capture stop "key@0.5": hold the unlock beat at that share of it (tools/dev: store.gd _dbg_pod)
			if phase == 0 and String(opts.get("dbg_stop", "")).begins_with("key@"):
				var hold_t: float = T_DROP + t_lock * float(String(opts.dbg_stop).get_slice("@", 1))
				if t >= hold_t:
					t = hold_t
					frozen = true
		shake = maxf(shake - delta * 4.0, 0.0)
		flash.color.a = maxf(flash.color.a - delta * 2.2, 0.0)
		_apply_pod()
		_apply_cards()
		fx.queue_redraw()
		keyfx.queue_redraw()
		over.queue_redraw()
		if bart != null:
			bart.queue_redraw()
		_apply_tag()
		var star := get_node_or_null("Star") as Control
		if star != null:
			star.queue_redraw()
		var bcn := get_node_or_null("Beacon") as Control
		if bcn != null:
			bcn.queue_redraw()

	static func _put(ctl: Control, centre: Vector2, sc: Vector2, rot: float) -> void:
		ctl.scale = sc
		ctl.rotation = rot
		ctl.position = centre - ctl.size * 0.5

	# every card and tile as a function of its state (so a tap or a skip is one assignment)
	func _apply_cards() -> void:
		var core := _core()
		var base: int = cur if (cur < n and (cards[cur] as ChestReveal.Card).state <= STACK) else cur + 1   # the first card still in the stack
		var left: int = mini(n - base, 7)
		var want_rays := 0.0
		for i in n:
			var c: ChestReveal.Card = cards[i]
			var big := c.big
			var face: Control = big.get_node("Face")
			var back: Control = big.get_node("Back")
			var up := false
			var a := 1.0
			var pos := stage_c
			var sc := Vector2.ONE
			var rot := 0.0
			var tile_a := 0.0
			var lift := Vector2(14.0, -10.0) if c.rare else Vector2.ZERO   # a show-off stands in the very middle
			var glow := 1.0
			back.modulate = Color.WHITE
			match c.state:
				WAIT:
					a = 0.0
				DEAL, STACK:
					var jj: float = float(mini(maxi(i - base, 0), 6))
					# the stack fans out to the right behind the card that is face up, so what is left shows
					var target: Vector2 = stage_c + Vector2(12.0 + jj * 11.0, 4.0 + jj * 3.0)
					var trot: float = 0.035 + jj * 0.045
					if left <= 0:
						trot = 0.0
					if c.state == DEAL:
						var k: float = clampf(c.st / T_DEAL, 0.0, 1.0)
						var e: float = 1.0 - pow(1.0 - k, 3.0)
						c.pos = core.lerp(target, e) + Vector2(0, -40.0 * sin(PI * k))
						c.rot = lerpf(0.6 * (1.0 if i % 2 == 0 else -1.0), trot, e)
						sc = Vector2.ONE * lerpf(0.2, 1.0, e)
						a = clampf(k * 4.0, 0.0, 1.0)
					else:
						var kf: float = 1.0 - exp(-15.0 * frame_dt)   # = 0.22 a frame at 60 fps, the same speed at any rate
						c.pos = c.pos.lerp(target, kf)
						c.rot = lerpf(c.rot, trot, kf)
					pos = c.pos
					rot = c.rot
				TURN:
					if not c.rare:
						var k2: float = clampf(c.st / T_TURN, 0.0, 1.0)
						k2 = k2 * k2 * (3.0 - 2.0 * k2)   # eased (was linear): it leaves and lands softly
						if k2 >= 0.5 and k2 < 0.72:
							glow = 1.0 + 0.5 * (1.0 - (k2 - 0.5) / 0.22)   # the face catches the light as it comes round
						pos = c.pos.lerp(stage_c, k2) + Vector2(0.0, -8.0 * sin(PI * k2))   # a small lift while edge-on
						rot = c.rot * (1.0 - k2)
						sc = Vector2(absf(1.0 - 2.0 * k2), 1.0) * (1.0 + 0.06 * sin(PI * k2))
						up = k2 >= 0.5
					else:
						var hold := _hold(c)
						var bs := _big(c)
						if c.st < T_RISE:
							var k3: float = c.st / T_RISE
							k3 = k3 * k3 * (3.0 - 2.0 * k3)
							pos = c.pos.lerp(stage_c + lift, k3)
							rot = c.rot * (1.0 - k3)
							sc = Vector2.ONE * lerpf(1.0, bs * 0.92, k3)
						elif c.st < T_RISE + hold:
							var kk: float = (c.st - T_RISE) / maxf(hold, 0.01)
							pos = stage_c + lift
							rot = sin(real_t * 55.0) * 0.04 * kk
							sc = Vector2.ONE * bs * 0.92 * (1.0 + 0.04 * kk)
							back.modulate = Color(1.0 + 0.8 * kk, 1.0 + 0.8 * kk, 1.0 + 0.8 * kk)
						else:
							var f: float = clampf((c.st - T_RISE - hold) / T_FLIP, 0.0, 1.0)
							pos = stage_c + lift
							sc = Vector2(absf(1.0 - 2.0 * f), 1.0 + 0.1 * sin(PI * f)) * bs * lerpf(0.92, 1.0, f)
							up = f >= 0.5
							if up and _once("flip%d" % i):
								_show_fx(c)
				SHOWN:
					pos = stage_c + lift
					sc = Vector2.ONE * _big(c) * ((1.0 + 0.012 * sin(real_t * 3.0)) if c.rare else 1.0)
					up = true
					if c.rare:
						if not fired.has("flip%d" % i) and _once("flip%d" % i):   # tapped through the tremble: the moment still plays
							_show_fx(c)
						want_rays = 1.0
				LEAVE:
					var k4: float = clampf(c.st / T_LEAVE, 0.0, 1.0)
					var e4: float = k4 * k4 * (3.0 - 2.0 * k4)
					pos = (stage_c + lift).lerp(tray_slots[i], e4)
					sc = Vector2.ONE * lerpf(_big(c), tile_w * tray_s / card_sz.x, e4)
					a = 1.0 - clampf((k4 - 0.55) / 0.45, 0.0, 1.0)
					tile_a = clampf((k4 - 0.45) / 0.45, 0.0, 1.0)
					up = true
				DONE:
					a = 0.0
					tile_a = 1.0
			face.visible = up
			back.visible = not up
			big.modulate = Color(glow, glow, glow, a)
			big.z_index = 2 if (c.state == TURN or c.state == SHOWN) else (1 if c.state == LEAVE else 0)
			_put(big, pos, sc, rot)
			# the number counts up on a card of a long run
			var al := big.get_node("Face").find_child("Amount", true, false) as Label
			if al != null:
				if fast and c.n > 1 and c.amount.begins_with("x") and c.state == SHOWN and c.st < 0.3:
					al.text = "x%s" % UIKit.num(maxi(int(round(lerpf(0.0, float(c.n), c.st / 0.3))), 1))
				elif al.text != c.amount:
					al.text = c.amount
			# its tile: in the tray under the stack, then on the summary sheet
			var es: float = 0.0
			if phase == 2:
				es = clampf(sum_t / T_SUM, 0.0, 1.0)
				es = es * es * (3.0 - 2.0 * es)
			var tp: Vector2 = (tray_slots[i] as Vector2).lerp(sum_slots[i], es)
			var ts: float = lerpf(tray_s, 1.0, es)
			if c.state == LEAVE:
				ts *= 1.0 + 0.12 * sin(PI * tile_a)
			if collect_t >= 0.0:   # COLLECT: the prize lifts off the sheet and shrinks away (see _close)
				var cu: float = clampf((collect_t - MT.stagger(i)) / MT.T_PAGE, 0.0, 1.0)
				var ce: float = MT.ease_of(cu, MT.EXIT)
				tp.y -= COLLECT_LIFT * ce
				ts *= lerpf(1.0, COLLECT_SMALL, ce)
				tile_a *= 1.0 - clampf((cu - 0.5) / 0.5, 0.0, 1.0)
			c.tile.modulate.a = tile_a
			_put(c.tile, tp, Vector2.ONE * ts, 0.0)
		if sheet != null:
			sheet.modulate.a = clampf(sum_t / T_SUM, 0.0, 1.0) if phase == 2 else 0.0
			if collect_t >= 0.0:
				sheet.modulate.a *= 1.0 - clampf(collect_t / MT.T_CLOSE, 0.0, 1.0)
		show_a = lerpf(show_a, want_rays, 1.0 - exp(-13.4 * frame_dt))
		show_rays.modulate.a = show_a * 0.9
		show_rays.position = stage_c + Vector2(14.0, -10.0)
		skip_btn.visible = phase == 1 and n > 1 and not frozen

	# the pod: where, how big, how open, as a function of the show time
	func _apply_pod() -> void:
		var open_at: float = T_DROP + t_lock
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
			# the unlock beat: the click as the card goes home (a nudge the way it went), the hum as it is taken
			var uk: float = _uk()
			var ka: float = _ka()
			var heard: bool = not key_skipped
			if lite:
				if uk > 0.4 and _once("key_ok") and heard:
					Sfx.play("upgrade", 1.0)
			else:
				if paid == "crystals" and uk > K_GEM and _once("key_gem") and heard:
					Sfx.play("gem", 1.2)
				if uk >= K_IN and _once("key_in") and heard:
					Sfx.play("tap", 0.6)
					Sfx.buzz(14)
				if uk >= K_IN + 0.03 and _once("key_ok") and heard:
					Sfx.play("upgrade", float({"u": 1.0, "e": 0.92, "l": 0.84}.get(tier, 1.0)))
					if tier == "l":
						shake = 0.45
				if uk >= K_IN:
					c += Vector2(pod.slot().dir) * 5.0 * exp(-(uk - K_IN) * 26.0)
				rot = sin(real_t * 62.0) * 0.012 * ka * (1.0 - _ko())
		pod.key_k = _kb()
		pod.orb_k = _ko()
		pod.orb_s = _orb_s()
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
		# then it makes room for the cards
		var km: float = clampf((t - (t_cards - 0.12)) / 0.34, 0.0, 1.0)
		km = km * km * (3.0 - 2.0 * km)
		c = c.lerp(pod_c1, km)
		sc *= lerpf(1.0, pod_s1, km)
		if shake > 0.0 and not lite:
			c += Vector2(sin(real_t * 91.0), cos(real_t * 77.0)) * 4.0 * shake * lerpf(1.0, 0.4, km)
		pod.scale = sc
		pod.rotation = rot
		pod.pivot_offset = Vector2.ZERO
		pod.position = c - pod.size * sc * 0.5 + Vector2(0, (1.0 - sc.y) * ps0 * 0.4)
		rays.position = c
		rays.scale = Vector2.ONE * lerpf(1.0, maxf(pod_s1, 0.5), km)
		rays.modulate.a = (_ka() * 0.45 + ko * 0.55) * lerpf(1.0, 0.6, km)

	func _core() -> Vector2:
		if bart != null:   # Luna's beacon: the cards come out of the crystal under her beam
			return _bcn_at() + Vector2(0, -0.342 * _bcn_s())
		return pod.position + pod.core_at() * pod.scale

	# Luna's beacon (bart): where its body's middle stands (the pod's middle), and the closed picture's size
	func _bcn_at() -> Vector2:
		return pod.position + pod.size * pod.scale * 0.5 + Vector2(0, 0.05 * _bcn_s())

	func _bcn_s() -> float:
		return ps0 * ChestReveal.BCN_SIZE * pod.scale.x

	# the closed beacon until the opening, then (in a flash) the open one with its beam; both lined up on the body
	func _draw_bart() -> void:
		var b := _bcn_at()
		var s := _bcn_s()
		var a_in: float = clampf(t / T_DROP * 3.0, 0.0, 1.0)
		var ko: float = clampf((t - T_DROP - t_lock) / 0.12, 0.0, 1.0)
		if ko < 1.0:
			var tc := ChestReveal.beacon_tex(false)
			bart.draw_texture_rect(tc, Rect2(b - ChestReveal.BCN_CLOSED_AT * s, Vector2(s, s)), false, Color(1, 1, 1, a_in * (1.0 - ko)))
		if ko > 0.0:
			var so: float = s * ChestReveal.BCN_OPEN_K
			var to := ChestReveal.beacon_tex(true)
			bart.draw_texture_rect(to, Rect2(b - ChestReveal.BCN_OPEN_AT * so, Vector2(so, so)), false, Color(1, 1, 1, ko))

	# ------------------------------------------------------------------ the unlock beat (the keycard)
	# 0..1 through the beat (0 until the pod has landed, 1 from the moment the halves part)
	func _uk() -> float:
		return clampf((t - T_DROP) / t_lock, 0.0, 1.0)

	# 0..1: the card was taken (the light's sweep, the clamps pulling back, the hum)
	func _ka() -> float:
		var uk := _uk()
		if lite:
			return clampf((uk - 0.3) / 0.5, 0.0, 1.0)
		return clampf((uk - K_IN) / (K_LIT - K_IN), 0.0, 1.0)

	# 0..1: the orb is lit
	func _ko() -> float:
		var uk := _uk()
		return clampf((uk - 0.5) / 0.5, 0.0, 1.0) if lite else clampf((uk - K_ORB) / (0.95 - K_ORB), 0.0, 1.0)

	# the orb's size: it grows to the row's "orb_grow", a little past it and back
	func _orb_s() -> float:
		var x: float = _ko() - 1.0
		var back: float = 1.0 + 2.70158 * x * x * x + 1.70158 * x * x
		return 1.0 + (float(pod.slot().orb_grow) - 1.0) * (_ko() if lite else back)

	# 0..1: the bolts are pulled back
	func _kb() -> float:
		var k: float = clampf((_uk() - K_BOLT0) / (K_BOLT1 - K_BOLT0), 0.0, 1.0)
		return 1.0 - pow(1.0 - k, 3.0)

	# the pod's slot row (HomeProp.SLOT) on this screen, following the pod as it drops, squashes and nudges
	func _slot() -> Dictionary:
		var s := pod.slot()
		var xf := Transform2D(pod.rotation, pod.scale, 0.0, pod.position)
		var seam: Array = []
		for path in s.seam:
			var pts: Array = []
			for p in path:
				pts.append(xf * Vector2(p))
			seam.append(pts)
		var bolts: Array = []
		for p in s.bolts:
			bolts.append(xf * Vector2(p))
		return {"at": xf * Vector2(s.at), "w": float(s.w) * pod.scale.x, "dir": Vector2(s.dir).rotated(pod.rotation), "depth": float(s.depth),
			"light": xf * Vector2(s.light), "light_r": float(s.light_r) * pod.scale.x, "ring": bool(s.ring), "seam": seam,
			"orb": xf * Vector2(s.orb), "orb_r": float(s.orb_r) * pod.scale.x, "bolts": bolts}

	# where card j is at this moment: it comes up from the bottom of the screen in an arc, large, turning
	# until its contact end points into the slot, then slides in along the slot's own direction.
	# In a fan (Open 10) the cards wait side by side over the slot and go in one after the other.
	func _key_at(j: int, s: Dictionary) -> Dictionary:
		var uk := _uk()
		var dir: Vector2 = s.dir
		var at: Vector2 = s.at
		var tw: float = key_pic.get_width()
		var sc1: float = float(s.w) * 0.86 / (tw * KEY_SHORT)   # a little narrower than the slot
		var length: float = tw * KEY_LONG * sc1
		var rot1: float = dir.angle() - KEY_AXIS
		var e0: Vector2 = at - dir * (length * 0.5 + 8.0)                   # lined up, just clear of the slot
		var e1: Vector2 = at + dir * length * (float(s.depth) - 0.5)        # home
		var fan: float = float(j) - float(key_n - 1) * 0.5
		var wait: float = 0.05 * j if key_n > 1 else 0.0
		var span: float = K_IN - K_FLY - 0.05 * (key_n - 1)
		var ki: float = clampf((uk - K_FLY - wait) / span, 0.0, 1.0)
		var kf: float = clampf(uk / K_FLY, 0.0, 1.0)
		var pos := e0
		var rot := rot1
		var sc := sc1
		var a := 1.0
		if kf < 1.0:
			var ef: float = 1.0 - pow(1.0 - kf, 2.0)
			# into a slot that faces down or sideways it swings round the pod; into one in the foot it comes straight up
			var p0 := Vector2(size.x * 0.5 + ps0 * 0.5, size.y + length * 1.2)
			var p1 := Vector2(size.x * 0.5 + ps0 * 0.9, e0.y - length * 0.4)
			if dir.y < -0.5:
				p1 = Vector2(e0.x + ps0 * 0.35, lerpf(e0.y, size.y, 0.6))
			pos = p0.lerp(p1, ef).lerp(p1.lerp(e0, ef), ef)
			rot = lerpf(0.3, rot1, ef * ef * (3.0 - 2.0 * ef))
			sc = sc1 * lerpf(2.2, 1.0, ef)
			a = clampf(kf * 6.0, 0.0, 1.0)
		else:
			pos = e0.lerp(e1, ki * ki * (3.0 - 2.0 * ki))
			if ki >= 1.0:
				a = 0.0
		var spread: float = (1.0 - ki) * clampf(kf * 2.0, 0.0, 1.0)
		pos += dir.orthogonal() * fan * length * 0.34 * spread
		rot -= fan * 0.2 * spread
		return {"pos": pos, "rot": rot, "sc": sc, "a": a, "clip": kf >= 1.0, "len": length}

	# Luna's card, turned and scaled, CUT OFF at the slot's edge once it is lined up: what has passed the
	# edge is not drawn, so the card shortens as it goes in. (Her picture is only placed, never redrawn.)
	func _draw_card(st: Dictionary, s: Dictionary, alpha: float) -> void:
		var hs: Vector2 = key_pic.get_size() * float(st.sc) * 0.5
		var xf := Transform2D(float(st.rot), Vector2(st.pos))
		var pts := PackedVector2Array([xf * Vector2(-hs.x, -hs.y), xf * Vector2(hs.x, -hs.y), xf * Vector2(hs.x, hs.y), xf * Vector2(-hs.x, hs.y)])
		if bool(st.clip):
			var dir: Vector2 = s.dir
			var edge: Vector2 = s.at
			var side := dir.orthogonal() * 3000.0
			var keep := PackedVector2Array([edge - side, edge + side, edge + side - dir * 3000.0, edge - side - dir * 3000.0])
			var res: Array = Geometry2D.intersect_polygons(pts, keep)
			if res.is_empty():
				return
			pts = res[0]
		var area := 0.0
		for i in pts.size():
			area += pts[i].cross(pts[(i + 1) % pts.size()])
		if pts.size() < 3 or absf(area) < 8.0:
			return
		var inv := xf.affine_inverse()
		var uvs := PackedVector2Array()
		for p in pts:
			uvs.append((inv * p + hs) / (hs * 2.0))
		keyfx.draw_colored_polygon(pts, Color(1, 1, 1, alpha), uvs, key_pic)

	func _draw_key() -> void:
		if lite or key_skipped or t < T_DROP or t >= T_DROP + t_lock or key_pic == null:
			return
		var s := _slot()
		var uk := _uk()
		var gem_a := 0.0
		var card_a := 1.0
		if paid == "crystals":   # the crystal that paid comes up first and becomes the card on the way
			gem_a = 1.0 - clampf((uk - (K_GEM - 0.04)) / 0.07, 0.0, 1.0)
			card_a = clampf((uk - (K_GEM - 0.05)) / 0.07, 0.0, 1.0)
		if card_a > 0.0:
			for j in key_n:
				var st := _key_at(j, s)
				if float(st.a) > 0.0:
					_draw_card(st, s, float(st.a) * card_a)
		if gem_a > 0.0 and gem_pic != null:
			var mid := _key_at((key_n - 1) / 2, s)
			var gs: float = float(mid.len) * lerpf(1.25, 0.8, clampf(uk / K_GEM, 0.0, 1.0))
			keyfx.draw_texture_rect(gem_pic, Rect2(Vector2(mid.pos) - Vector2(gs, gs) * 0.5, Vector2(gs, gs)), false, Color(1, 1, 1, gem_a * float(mid.a)))

	# the lock light's colour: red while locked (it breathes), then through white to the pod's colour
	func _light_col() -> Color:
		var ka := _ka()
		if ka <= 0.0:
			return RED.darkened(0.12 - 0.12 * sin(real_t * 8.0))
		if ka < 0.45:
			return RED.lerp(Color.WHITE, ka / 0.45)
		return Color.WHITE.lerp(col.lightened(0.25), (ka - 0.45) / 0.55)

	func _light_a() -> float:
		return clampf((t - T_DROP * 0.5) / (T_DROP * 0.5), 0.0, 1.0) * (1.0 - clampf((t - T_DROP - t_lock) / 0.2, 0.0, 1.0))

	# over the card: the lock light itself, where HomeProp's row says: a ring (today's lock ring) or a small bar
	func _draw_over() -> void:
		if bart != null:   # (Luna's beacon has its own light: no lock light)
			return
		var la := _light_a()
		if la <= 0.0:
			return
		var lc := _light_col()
		var s := _slot()
		var lp: Vector2 = s.light
		var lr: float = s.light_r
		if bool(s.ring):
			over.draw_arc(lp, lr, 0.0, TAU, 40, Color(lc, la), maxf(lr * 0.3, 2.5), true)
		else:
			var along := Vector2(s.dir).orthogonal() * lr
			var th: float = maxf(lr * 0.45, 2.5)
			over.draw_line(lp - along, lp + along, Color(lc, la), th, true)
			over.draw_circle(lp - along, th * 0.5, Color(lc, la))
			over.draw_circle(lp + along, th * 0.5, Color(lc, la))

	# "FREE" (the free open) or "x10" (Open 10) rides beside the card and goes as the card goes in
	func _apply_tag() -> void:
		if tag == null:
			return
		if key_pic == null:   # (a beacon opening: no card to ride beside)
			tag.modulate.a = 0.0
			return
		if key_skipped or t < T_DROP or t >= T_DROP + t_lock:
			tag.modulate.a = 0.0
			return
		var uk := _uk()
		var sl := _slot()
		var st := _key_at(0, sl)
		for j in range(1, key_n):   # the card furthest to the right carries it
			var sj := _key_at(j, sl)
			if Vector2(sj.pos).x > Vector2(st.pos).x:
				st = sj
		var half: Vector2 = key_pic.get_size() * float(st.sc) * 0.5
		tag.scale = Vector2.ONE * 1.25
		var p: Vector2 = Vector2(st.pos) + Vector2(half.x * 0.62 + 6.0, -tag.size.y * 0.625)   # beside the card, clear of the pod
		p.x = clampf(p.x, 8.0, size.x - tag.size.x * 1.25 - 8.0)
		tag.position = p
		tag.modulate.a = clampf(uk / 0.1, 0.0, 1.0) * (1.0 - clampf((uk - K_FLY) / ((K_IN - K_FLY) * 0.7), 0.0, 1.0))

	# light added over the pod during the unlock beat: the glow of the lock light, a glint on the slot's
	# mouth as the card goes in, the flash of a crystal becoming a card, and on "accepted" a ring running
	# out from the lock with light along the seam (Legendary: a second, wider ring)
	func _draw_unlock_light(open_at: float) -> void:
		if bart != null:   # Luna's beacon: its dome wakes (a glow that grows as the beat runs), then a ring as it opens
			var dome: Vector2 = _bcn_at() + Vector2(0, -0.415 * _bcn_s())
			var fade_b: float = 1.0 - clampf((t - open_at) / 0.25, 0.0, 1.0)
			var kb: float = _ka() if not lite else _uk()
			if fade_b > 0.0 and t > T_DROP:
				var r0: float = _bcn_s() * 0.09 * (1.0 + 0.06 * sin(real_t * 7.0))
				for g in 5:
					fx.draw_circle(dome, r0 * (0.8 + 0.6 * g) * (1.0 + kb), Color(0.45, 0.95, 1.0, (0.05 + 0.08 * kb) * fade_b))
			var kr: float = clampf((t - open_at) / 0.45, 0.0, 1.0)
			if kr > 0.0 and kr < 1.0 and not lite:
				fx.draw_arc(dome, _bcn_s() * (0.1 + 0.6 * (1.0 - pow(1.0 - kr, 2.0))), 0.0, TAU, 48, Color(0.6, 1.0, 1.0, 0.8 * (1.0 - kr)), 3.0 - 1.5 * kr, true)
			return
		var la := _light_a()
		if la <= 0.0:
			return
		var s := _slot()
		var lc := _light_col()
		var lp: Vector2 = s.light
		var lr: float = s.light_r
		var uk := _uk()
		var ka := _ka()
		for g in 4:
			fx.draw_circle(lp, lr * (1.3 + 0.8 * g), Color(lc, (0.05 + 0.06 * ka) * la))
		if not lite and not key_skipped and t < open_at:
			var dir: Vector2 = s.dir
			if uk > K_FLY and uk < K_IN + 0.06:
				var kg: float = sin(PI * clampf((uk - K_FLY) / (K_IN + 0.06 - K_FLY), 0.0, 1.0))
				var half := dir.orthogonal() * float(s.w) * 0.5
				fx.draw_line(Vector2(s.at) - half * 0.95, Vector2(s.at) + half * 0.95, Color(col.lightened(0.5), 0.22 * kg), 6.0, true)
				fx.draw_line(Vector2(s.at) - half * 0.8, Vector2(s.at) + half * 0.8, Color(1, 1, 1, 0.7 * kg), 1.5, true)
			if paid == "crystals" and absf(uk - K_GEM) < 0.09:
				var kx: float = 1.0 - absf(uk - K_GEM) / 0.09
				var mid := _key_at((key_n - 1) / 2, s)
				for g in 5:
					fx.draw_circle(Vector2(mid.pos), float(mid.len) * (0.18 + 0.13 * g), Color(0.6, 0.9, 1.0, 0.15 * kx))
		var fade: float = 1.0 - clampf((t - open_at) / 0.2, 0.0, 1.0)
		var op: Vector2 = s.orb
		var ko := _ko()
		if not lite:
			# light runs from the lock light to the orb (today's pods: out along the seam both ways)
			var ks: float = clampf((uk - K_RUN0) / (K_RUN1 - K_RUN0), 0.0, 1.0)
			if ks > 0.0:
				var es: float = 1.0 - pow(1.0 - ks, 2.0)
				var sc_col := col.lightened(0.5)
				for path in s.seam:
					var total := 0.0
					var from := lp
					for p in path:
						total += from.distance_to(Vector2(p))
						from = p
					var left: float = total * es
					from = lp
					for p in path:   # the lit part of the path, piece by piece
						var d: float = from.distance_to(Vector2(p))
						var tip: Vector2 = from.lerp(Vector2(p), clampf(left / maxf(d, 0.001), 0.0, 1.0))
						fx.draw_line(from, tip, Color(sc_col, 0.2 * fade), 8.0, true)
						fx.draw_line(from, tip, Color(sc_col, 0.7 * fade), 2.5, true)
						left -= d
						if left <= 0.0:
							fx.draw_circle(tip, 4.0, Color(1, 1, 1, 0.9 * (1.0 - ks) * fade))
							break
						from = p
			# a ring runs out from the orb as it lights (Legendary: a second, wider one)
			var kr0: float = clampf((uk - K_ORB) / (1.0 - K_ORB), 0.0, 1.0)
			for i in (2 if tier == "l" else 1):
				var kr: float = clampf(kr0 * 1.25 - 0.3 * i, 0.0, 1.0)
				if kr <= 0.0 or kr >= 1.0:
					continue
				var er: float = 1.0 - pow(1.0 - kr, 2.0)
				fx.draw_arc(op, float(s.orb_r) * (1.1 + (2.6 + 1.6 * i) * er), 0.0, TAU, 48, Color(col.lightened(0.55), 0.9 * (1.0 - kr) * fade), 3.2 - 1.6 * kr, true)
			# the bolts let go: a glint on each (they pull outward too once Luna paints a bolt alone)
			var kbl: float = clampf((uk - K_BOLT0) / (K_BOLT1 - K_BOLT0), 0.0, 1.0)
			if kbl > 0.0 and kbl < 1.0:
				for bp in s.bolts:
					var gl: float = sin(PI * kbl)
					fx.draw_circle(Vector2(bp), float(s.orb_r) * 0.42, Color(col.lightened(0.5), 0.22 * gl * fade))
					fx.draw_circle(Vector2(bp), float(s.orb_r) * 0.2, Color(1, 1, 1, 0.7 * gl * fade))
		# THE ORB lights and grows. With Luna's orb picture the pod draws it and this is only its glow;
		# without one (today's pods) this glow at the lock IS the orb.
		if ko > 0.0:
			var orr: float = float(s.orb_r) * _orb_s()
			var own: float = 0.45 if pod.has_orb() else 1.0
			for g in 6:
				fx.draw_circle(op, orr * (0.5 + 0.34 * g), Color(col.lightened(0.35), 0.13 * ko * fade * own))
			fx.draw_circle(op, orr * 0.42, Color(col.lightened(0.75), 0.55 * ko * fade * own))
			fx.draw_circle(op, orr * 0.2, Color(1, 1, 1, 0.8 * ko * fade * own))


	# light over the pod: the dust ring as it lands, the lock ring lighting round, the core flare, sparks
	func _draw_fx() -> void:
		var open_at: float = T_DROP + t_lock
		if dust_t >= 0.0 and real_t - dust_t < 0.45:
			var dk: float = (real_t - dust_t) / 0.45
			var foot: Vector2 = pod.position + Vector2(pod.size.x * 0.5, pod.size.y * 0.86) * pod.scale
			if bart != null:
				foot = _bcn_at() + Vector2(0, 0.26 * _bcn_s())
			elif pod.is_pod2():
				foot = pod.position + Vector2(pod.slot().at) * pod.scale
			fx.draw_set_transform(foot, 0.0, Vector2(1.0, 0.22))
			fx.draw_arc(Vector2.ZERO, ps0 * (0.3 + 0.5 * dk), 0.0, TAU, 40, Color(col.lightened(0.5), 0.5 * (1.0 - dk)), 3.0, true)
			fx.draw_set_transform_matrix(Transform2D.IDENTITY)
		_draw_unlock_light(open_at)
		var beat: float = t - open_at
		if beat > 0.0:
			var core := _core()
			var len: float = 1.0 if tier == "l" else 0.6
			var fk: float = clampf(beat / 0.1, 0.0, 1.0) * clampf(1.0 - (beat - 0.1) / len, 0.0, 1.0)
			if fk > 0.0:
				var bigr: float = ps0 * float({"u": 0.5, "e": 0.62, "l": 0.9}.get(tier, 0.5)) * pod.scale.x
				for g in 7:
					fx.draw_circle(core, bigr * (0.12 + 0.15 * g) * (0.6 + 0.4 * fk), Color(col.lightened(0.55), 0.11 * fk))
				fx.draw_circle(core, bigr * 0.1, Color(1, 1, 1, 0.9 * fk))
			for sp_d in sparks:   # sparks thrown up and out of the core
				var st2: float = beat - float(sp_d.d)
				if st2 <= 0.0 or st2 > 0.9:
					continue
				var dir := Vector2.from_angle(-PI * 0.5 + (float(sp_d.a) - PI) * 0.42)
				var pp: Vector2 = core + dir * float(sp_d.v) * st2 * pod.scale.x + Vector2(0, 150.0 * st2 * st2)
				fx.draw_circle(pp, float(sp_d.r), Color(col.lightened(0.5), 1.0 - st2 / 0.9))

	# the campaign star chest's own badge: a gold star over the lock, gone as the halves part
	func _draw_star(star: Control) -> void:
		# it makes way for the keycard: gone as the card lines up over the slot
		var a: float = clampf(1.0 - ((t - T_DROP) / t_lock - 0.04) / 0.2, 0.0, 1.0) * clampf(t / T_DROP * 2.0 - 1.0, 0.0, 1.0)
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

	# A RECRUIT BEACON'S OPENING (beacons.gd; badge "beacon", paid "beacon"): until Luna's beacon opening is painted
	# (HERO-PROGRESSION-PLAN.md brief 3) the pod stands in, and the beacon's own picture stands over its lock on a
	# dark disc; it goes as the lock light turns to the pod's colour.
	func _draw_beacon(bcn: Control) -> void:
		var tex := Beacons.icon()
		if tex == null:
			return
		var a: float = clampf(1.0 - ((t - T_DROP) / maxf(t_lock, 0.01) - K_IN) / 0.2, 0.0, 1.0) * clampf(t / T_DROP * 2.0 - 1.0, 0.0, 1.0)
		if a <= 0.0:
			return
		var c: Vector2 = pod.position + (pod.lock_at() * pod.scale).rotated(pod.rotation)
		var r: float = pod.lock_r() * 2.6 * (1.0 + 0.04 * sin(real_t * 4.0))
		bcn.draw_circle(c, r * 1.08, Color(0.03, 0.05, 0.09, 0.85 * a))
		bcn.draw_arc(c, r * 1.08, 0.0, TAU, 32, Color(col.lightened(0.3), a), 2.0, true)
		bcn.draw_texture_rect(tex, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(1, 1, 1, a))
