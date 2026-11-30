class_name ChestReveal
extends RefCounted
# THE BIG ONE: OPENING A SUPPLY POD. The same opening for a Store pod, Open 10, the Home pod, a pod won
# from a mode / quest / season, and the campaign star chest (the pod pictures with a gold star badge):
#
#   ChestReveal.show(host, tier, reward, on_close, opts)
#
#   tier    "u" / "e" / "l" (Uncommon green, Epic purple, Legendary gold: Rewards.tier_col)
#   reward  what was GRANTED already: Progress.grant's shape, or with "items" [{k, n, rarity, bonus}]
#           (Store.chest_open_in). The summary reads "you now have" from the save.
#   opts    "title": the line at the top (default "EPIC POD"), "count": how many were opened (Open 10),
#           "badge": "star" (the campaign star chest), "save": the save after the grant,
#           "again": {"label": "OPEN ANOTHER", "call": Callable} = the gold button on the summary offers
#           the next pod (a quiet "Done" sits under it); without it the gold button is COLLECT.
#
# WHAT PLAYS (REVIEW-pods.md, 2026-12-01; Rudy: "not just a list... cards that come up in a stacked
# order, one after the other, and when something rare comes an animation showing off what you unlocked"):
#   1  the pod drops in, its lock ring lights round, the halves part, the core flares (as before)
#   2  every reward is a CARD. The cards are dealt out of the core into a fanned stack, face down
#   3  the top card turns face up, the plainest first, the best last. A tap turns the next one; left
#      alone they turn by themselves. A turned card slides down into the tray under the stack.
#   4  a card of Epic grade or better, and any BONUS FIND, is SHOWN OFF: it lifts out of the stack,
#      trembles face down, flips in a burst of rays in its rarity colour, grows, and waits (Legendary
#      is bigger, longer, with a flash and a shake)
#   5  the tray becomes the summary sheet: everything won as tiles with "Now n", ONE gold button
# Open 10 is one run: the same kind from all ten pods is one card whose number counts up, plain cards
# go by fast, and only Epic and better stops the flow.
# "Skip" jumps to the summary at any moment; nothing ever forces a wait. A single Uncommon pod with
# three plain cards is on its summary in under four seconds untouched, or in three taps.

const WIND := {"u": 0.4, "e": 0.6, "l": 0.85}       # seconds the lock ring takes to light
const T_DROP := 0.38
const T_OPEN := 0.42
const T_DEAL := 0.24      # a card's flight from the core to the stack
const T_TURN := 0.2       # a plain card turning face up
const T_RISE := 0.28      # a show-off card lifting out of the stack
const T_FLIP := 0.24
const T_LEAVE := 0.24     # a turned card sliding into the tray
const T_SUM := 0.32       # the tray becoming the summary sheet
const LINGER := 0.45      # a plain card stays face up this long when nobody taps
const LINGER_FAST := 0.2  # ... in a long run (Open 10, or more than six cards)
const HOLD_SHOW := {3: 0.3, 4: 0.6, 5: 0.6}       # by rarity rank (3 Epic, 4 Legendary, 5 Mythic): the tremble before the flip
const LINGER_SHOW := {3: 1.9, 4: 2.6, 5: 2.6}     # how long it is held up when nobody taps
const BIG_SHOW := {3: 1.22, 4: 1.4, 5: 1.4}       # how much it grows
const RANK := Rewards.RANK
enum {WAIT, DEAL, STACK, TURN, SHOWN, LEAVE, DONE}
static var _played := {}   # tier -> times shown this session (a repeat plays faster)

# kept for older callers and the smoke check: these live in Rewards now
static func icon_of(item: Dictionary) -> Texture2D:
	return Rewards.icon_of(item)

static func name_of(item: Dictionary) -> String:
	return Rewards.name_of(item)

static func merged(items: Array) -> Array:
	return Rewards.merged(items)

# is this item shown off (Epic grade or better, or a bonus find)
static func is_show(item: Dictionary) -> bool:
	return Rewards.rank(String(item.get("rarity", "common"))) >= 3 or bool(item.get("bonus", false))

static func show(host: Control, tier: String, reward: Dictionary, on_close: Callable = Callable(), opts: Dictionary = {}) -> Control:
	var o := Opening.new()
	o.tier = tier if Rewards.TIER_RARITY.has(tier) else "u"
	o.items = Rewards.items(reward)
	o.on_close = on_close
	o.opts = opts
	o.host = host
	o.sp = 1.0 if int(_played.get(o.tier, 0)) == 0 else 1.5
	_played[o.tier] = int(_played.get(o.tier, 0)) + 1
	host.add_child(o)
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
		# the page behind goes quiet, but the screen is never one flat colour (DESIGN-BAR rule 7): a deep
		# gradient, a wide soft glow in the pod's colour behind the cards, a few faint motes
		var shade := ChestReveal.PodSky.new()
		shade.col = col
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
		dim = Button.new()   # every tap that is not a button lands here: the next card
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		var ds := StyleBoxEmpty.new()
		for stn in ["normal", "hover", "pressed", "focus", "disabled"]:
			dim.add_theme_stylebox_override(stn, ds)
		add_child(dim)
		dim.pressed.connect(_tap)
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.14)
		n = items.size()
		var count := int(opts.get("count", 1))
		fast = n > 6 or count > 1
		# ---- the layout: the title, the pod (it shrinks to the top), the stack, the tray under it
		ps0 = 228.0 if tier == "l" else 204.0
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
		tray_s = clampf((h - 70.0 - tray_top) / grid_h, 0.36, 0.8)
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
		t_lock = float(WIND.get(tier, 0.4))
		t_cards = T_DROP + t_lock + T_OPEN + (0.3 if tier == "l" else 0.0)
		flash = ColorRect.new()
		flash.color = Color(col.lightened(0.6), 0.0)
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flash)
		# ---- Skip (while the cards turn), then the summary's buttons
		skip_btn = UIKit.ghost_button("Skip", 13)
		skip_btn.position = Vector2(w * 0.5 - 54.0, h - 56.0)
		skip_btn.size = Vector2(108, 38)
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
		var bs := UIKit.box(Color(col.r * 0.14 + 0.03, col.g * 0.14 + 0.05, col.b * 0.14 + 0.09, 1.0), Color(col, 0.85), 22, 3)
		bs.set_content_margin_all(3)
		Rewards.lift(bs, col, 10)
		back.add_theme_stylebox_override("panel", bs)
		var bsheen := Rewards.Sheen.new()
		bsheen.top = Color(col.lightened(0.2), 0.26)
		bsheen.bot = Color(0, 0, 0, 0.25)
		bsheen.radius = 19.0
		bsheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.add_child(bsheen)
		var mark := TextureRect.new()   # the pod's own picture, dimmed, as the card back
		mark.texture = UIKit.ic("chest2_%s_closed" % tier, "ic_chest_%s" % tier)
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mark.modulate = Color(1, 1, 1, 0.34)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mm := MarginContainer.new()
		mm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
			mm.add_theme_constant_override(side, 26)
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
		var out := create_tween()
		out.tween_property(self, "modulate:a", 0.0, 0.16)
		out.tween_callback(func():
			queue_free()
			for pr in pairs:
				Rewards.fly(hst, pr[1], [pr[0]])
			if cb.is_valid():
				cb.call())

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
				bb.create_tween().tween_property(bb, "modulate:a", 1.0, 0.22).set_delay(T_SUM * 0.6)

	# the rays, the flash, the sound, the name chip: the moment a shown-off card turns its face
	func _show_fx(c: ChestReveal.Card) -> void:
		var legend: bool = c.rank >= 4 and not c.mini
		Sfx.play("reveal_rare" if (legend and Sfx.DEFS.has("reveal_rare")) else "reveal")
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
		pc.create_tween().tween_property(pc, "modulate:a", 1.0, 0.15)
		chip = pc

	func _process(delta: float) -> void:
		real_t += delta
		if not frozen:
			t += delta * sp
			if phase == 0 and t >= t_cards:
				phase = 1
				rt = 0.0
			elif phase == 1:
				rt += delta * sp
				_run(delta * sp)
			elif phase == 2:
				sum_t += delta
				if String(opts.get("dbg_stop", "")) == "sum" and sum_t > 0.9:
					frozen = true
			if phase == 0 and String(opts.get("dbg_stop", "")) == "sum" and t > 0.2:
				_skip()
		shake = maxf(shake - delta * 4.0, 0.0)
		flash.color.a = maxf(flash.color.a - delta * 2.2, 0.0)
		_apply_pod()
		_apply_cards()
		fx.queue_redraw()
		var star := get_node_or_null("Star") as Control
		if star != null:
			star.queue_redraw()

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
						c.pos = c.pos.lerp(target, 0.22)
						c.rot = lerpf(c.rot, trot, 0.22)
					pos = c.pos
					rot = c.rot
				TURN:
					if not c.rare:
						var k2: float = clampf(c.st / T_TURN, 0.0, 1.0)
						pos = c.pos.lerp(stage_c, k2)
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
			big.modulate.a = a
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
			c.tile.modulate.a = tile_a
			_put(c.tile, tp, Vector2.ONE * ts, 0.0)
		if sheet != null:
			sheet.modulate.a = clampf(sum_t / T_SUM, 0.0, 1.0) if phase == 2 else 0.0
		show_a = lerpf(show_a, want_rays, 0.2)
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
		rays.modulate.a = (clampf((t - T_DROP) / t_lock, 0.0, 1.0) * 0.45 + ko * 0.55) * lerpf(1.0, 0.6, km)

	func _core() -> Vector2:
		return pod.position + pod.core_at() * pod.scale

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
