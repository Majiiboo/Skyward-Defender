class_name Rewards
extends RefCounted
const MT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node itself through UIKit.mo())
# ONE "YOU GOT SOMETHING" FOR THE WHOLE GAME (Rudy, 2026-11-30: "I want consistency all over...
# make them lively and more detailed... it should be fun"). Three levels, and every page uses them:
#
#   SMALL   a routine claim (a quest, a daily, a deal). No pop-up, never blocks:
#             Rewards.small(host, button_or_point, reward)
#           the icons fly from the button to their counters, the wallet counts up, a soft tick.
#   MEDIUM  several items at once or a milestone (a season tier, a gift day, welcome back, a mode prize):
#             Rewards.card(host, "Title", reward, {"sub": "one small line", "on_close": Callable})
#           one compact card: the items as tiles arriving one by one, a short shine, tap to close,
#           then coins and crystals fly to the counters.
#   BIG     opening a pod (also x10, the Home pod, a pod won somewhere, the campaign star chest):
#             ChestReveal.show(host, tier, reward, on_close, opts)       (chest_reveal.gd)
#
# `reward` is what Progress.grant takes ({"coins", "crystals", a part or material id: n,
# "materials": {id: n}, "shards": {hero: n}, "gear": [..]}), or the same with an "items" list
# ([{k, n, rarity}], what Store.chest_open_in returns). GRANT IT FIRST, then show it: the tiles read NEW and a hero's
# shard bar from the save. (10 Dec, Rudy: "it says what you're getting ... and then it says now you have this much. It
# doesn't need to say that": a tile no longer prints "Now n", SHOW_HAVE below; what you GOT stays.)
#
# RARITY HAS ONE COLOUR EVERYWHERE: Rewards.rarity_col (GearData.RARITY). A pod's tier is a rarity:
# Uncommon green, Epic purple, Legendary gold (Rewards.tier_col).

# false = a reward tile says what you got and nothing about what you hold now (the counters on the page show that)
const SHOW_HAVE := false

const TIER_RARITY := {"u": "uncommon", "e": "epic", "l": "legendary"}
const TIER_NAME := {"u": "UNCOMMON POD", "e": "EPIC POD", "l": "LEGENDARY POD"}
const RANK := ["common", "uncommon", "rare", "epic", "legendary", "mythic"]
# what an item is worth showing as when nobody says (a chest says it itself)
const KIND_RARITY := {"coins": "common", "pilot_xp": "common", "crystals": "rare",
	"alloy": "common", "cell": "uncommon", "core": "rare",
	"barrel": "uncommon", "rotor": "uncommon", "lens": "rare", "gyro": "rare", "coil": "epic", "flightcore": "epic",
	"suitpatch": "uncommon", "servojoint": "rare", "herocore": "epic",
	"key_u": "uncommon", "key_e": "epic", "key_l": "legendary",
	"beacon": "rare", "beacon_e": "epic", "beacon_l": "legendary", "stellar": "epic", "look_shard": "rare"}
const SKIP := ["items", "pity", "lucky", "why", "text", "name", "materials", "shards", "gear", "id", "title"]

# The free and paid PACKS wear the pod of their worth (2026-11-30: the painted crates read as boxes
# next to the pods). One place to change when the artist paints pack pictures in the pod family.
const PACK_PIC := {"stage": "chest2_e_closed"}   # daily / weekly / monthly / starter: Luna's cargo capsules (icons/pack_<id>.png, LUNA-BRIEF-last-boxes.md); the stage bundle keeps the Epic pod
static func pack_pic(id: String) -> String:
	return String(PACK_PIC.get(id, "pack_" + id))

static func rarity_col(r: String) -> Color:
	if r == "mythic":
		return Gates.RED_COL
	return Color(Dictionary(GearData.RARITY.get(r, GearData.RARITY["common"]))["color"])

static func rarity_name(r: String) -> String:
	return "Mythic" if r == "mythic" else String(Dictionary(GearData.RARITY.get(r, GearData.RARITY["common"]))["name"])

static func tier_rarity(tier: String) -> String:
	return String(TIER_RARITY.get(tier, "uncommon"))

static func tier_col(tier: String) -> Color:
	return rarity_col(tier_rarity(tier))

static func rank(r: String) -> int:
	return maxi(RANK.find(r), 0)

static func _kind_rarity(k: String) -> String:
	if KIND_RARITY.has(k):
		return String(KIND_RARITY[k])
	return "uncommon" if k.begins_with("ess_") else "common"

# ------------------------------------------------------------------ what is in a reward

# any reward as a list of items [{k, n, rarity, hero?, gear?}], the plainest first, the best last
static func items(reward: Dictionary) -> Array:
	var out: Array = []
	var listed: Array = Array(reward.get("items", []))
	if not listed.is_empty():
		for it in listed:
			if typeof(it) == TYPE_DICTIONARY:
				out.append(Dictionary(it).duplicate())
	else:
		for k in reward:
			var key := String(k)
			if SKIP.has(key):
				continue
			var tv := typeof(reward[k])
			if key == "shards_duty" and int(reward[k]) > 0:   # shards for the hero on duty (deals, stage offers, the event store)
				var duty := String(Heroes.read(Progress.read()).selected)
				out.append({"k": "shards", "n": int(reward[k]), "hero": duty, "rarity": String(RANK[Heroes.rarity(duty) - 1])})
			elif (tv == TYPE_INT or tv == TYPE_FLOAT) and int(reward[k]) > 0:
				out.append({"k": key, "n": int(reward[k]), "rarity": _kind_rarity(key)})
		var mb = reward.get("materials", {})
		if typeof(mb) == TYPE_DICTIONARY:
			for k in mb:
				if int(mb[k]) > 0:
					out.append({"k": String(k), "n": int(mb[k]), "rarity": _kind_rarity(String(k))})
		var gl = reward.get("gear", [])
		if typeof(gl) == TYPE_ARRAY:
			for piece in gl:
				if typeof(piece) == TYPE_DICTIONARY:
					out.append({"k": "gear", "n": 1, "rarity": String(piece.get("rarity", "common")), "gear": piece})
	var sh = reward.get("shards", {})
	if typeof(sh) == TYPE_DICTIONARY:
		for hid in sh:
			if int(sh[hid]) > 0 and Heroes.ROSTER.has(String(hid)):
				out.append({"k": "shards", "n": int(sh[hid]), "hero": String(hid), "rarity": String(RANK[Heroes.rarity(String(hid)) - 1])})
	return merged(out)

# several rewards claimed at once (a row of season tiers) as one reward
static func sum(list: Array) -> Dictionary:
	var out := {}
	for r in list:
		if typeof(r) != TYPE_DICTIONARY:
			continue
		for k in r:
			var tv := typeof(r[k])
			if tv == TYPE_INT or tv == TYPE_FLOAT:
				out[k] = int(out.get(k, 0)) + int(r[k])
			elif tv == TYPE_DICTIONARY and (String(k) == "materials" or String(k) == "shards"):
				var blk: Dictionary = out.get(k, {})
				for kk in r[k]:
					blk[kk] = int(blk.get(kk, 0)) + int(r[k][kk])
				out[k] = blk
			elif tv == TYPE_ARRAY and String(k) == "gear":
				out[k] = Array(out.get(k, [])) + Array(r[k])
	return out

# the same kind and rarity folded into one tile (ten pods at once); gear kept apart; best last
static func merged(list: Array) -> Array:
	var out: Array = []
	var at := {}
	for it in list:
		var k := String(it.get("k", ""))
		var key := "%s/%s/%s%s" % [k, String(it.get("rarity", "common")), String(it.get("hero", "")), "/bonus" if bool(it.get("bonus", false)) else ""]   # (a pod's bonus find keeps its own card)
		if k != "gear" and at.has(key):
			out[at[key]]["n"] = int(out[at[key]].n) + int(it.get("n", 0))
			continue
		if k != "gear":
			at[key] = out.size()
		out.append(Dictionary(it).duplicate())
	out.sort_custom(func(a, b): return rank(String(a.get("rarity", "common"))) < rank(String(b.get("rarity", "common"))))
	var per := {}   # "kn": how many of that kind the whole reward holds (two tiles of one kind agree on NEW)
	for it in out:
		var pk := "%s/%s" % [String(it.get("k", "")), String(it.get("hero", ""))]
		per[pk] = int(per.get(pk, 0)) + int(it.get("n", 0))
	for it in out:
		it["kn"] = int(per["%s/%s" % [String(it.get("k", "")), String(it.get("hero", ""))]])
	return out

static func hero_face(id: String) -> Texture2D:
	var p := "res://heroes/%s/portrait.png" % Heroes.art_id(id)
	if ResourceLoader.exists(p):
		return load(p)
	# Rook has no base portrait render: head and shoulders from his turn frame (as the Heroes page does)
	if Heroes.art_id(id) == Heroes.DEFAULT and ResourceLoader.exists("res://pilot_turn/commander_3.png"):
		var tf: Texture2D = load("res://pilot_turn/commander_3.png")
		var at := AtlasTexture.new()
		at.atlas = tf
		at.region = Rect2(tf.get_width() * 0.08, 0.0, tf.get_width() * 0.84, tf.get_height() * 0.6)
		return at
	return UIKit.ic("mat_shard", "ic_shard")

static func icon_of(item: Dictionary) -> Texture2D:
	var k := String(item.get("k", ""))
	match k:
		"coins":
			return UIKit.ic("ic_coin", "ui_coin")
		"crystals":
			return UIKit.ic("ic_crystal", "ui_crystal")
		"pilot_xp":
			return UIKit.ic("q_xp", "st_xp")   # her pilot wings (the purple gem before)
		"fuel":
			return Energy.bolt()
		"season_xp":
			return UIKit.ic("tab_trophies", "ic_rank")   # the Season Pass's trophy (a deal pays it: it flew as a gift box)
		"shards":
			return hero_face(String(item.get("hero", "")))
		"key_l":
			return UIKit.ic("key_l", "ic_key")
		"gear":
			var id := String(Dictionary(item.get("gear", {})).get("id", ""))
			for p in ["res://gear/%s_t1.png" % id, "res://gear/%s.png" % id]:
				if ResourceLoader.exists(p):
					return load(p)
			return UIKit.ic("ic_pack")
	var tex: Texture2D = Materials.icon(k) if Materials.is_material(k) else Parts.icon(k)
	return tex if tex != null else UIKit.ic("ic_gift", "ic_pack")

static func name_of(item: Dictionary) -> String:
	var k := String(item.get("k", ""))
	match k:
		"coins":
			return "Coins"
		"crystals":
			return "Crystals"
		"pilot_xp":
			return "Pilot XP"
		"fuel":
			return Energy.WORD
		"season_xp":
			return "Season XP"
		"key_l":
			return "Legendary Keycard"
		"shards":
			var hid := String(item.get("hero", ""))
			return "%s shards" % (String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) else "Hero")
		"gear":
			var id := String(Dictionary(item.get("gear", {})).get("id", ""))
			return String(GearData.ITEMS[id].name) if GearData.ITEMS.has(id) else "Weapon"
	var nm := String(Parts.kind(k).name)
	return nm if nm != k else k.replace("_", " ").capitalize()

# what a tile says beyond the picture: {"amount", "have" (-1 = not counted), "new", "bar" (-1 = none), "bar_text"}
# `save` is the save AFTER the reward was granted.
static func detail(item: Dictionary, save: Dictionary) -> Dictionary:
	var k := String(item.get("k", ""))
	var n := int(item.get("n", 1))
	var kn := int(item.get("kn", n))
	var out := {"amount": "x%s" % UIKit.num(n), "have": -1, "new": false, "bar": -1.0, "bar_text": ""}
	match k:
		"coins", "crystals":
			out.have = int(save.get(k, 0)) if save.has(k) else -1
		"pilot_xp", "season_xp", "fuel":
			out.amount = "+%s" % UIKit.num(n)
		"gear":
			# weapon copies are gone (Arsenal): a piece pays coins by its rarity, and the tile says so
			out.amount = "+%s" % UIKit.num(GearData.drop_coins(String(item.get("rarity", "common"))))
		"shards":
			var hid := String(item.get("hero", ""))
			if Heroes.ROSTER.has(hid) and not save.is_empty():
				var hh := Heroes.read(save)
				var have := Heroes.shards(hh, hid)
				var need := Heroes.next_tier_cost(hh, hid) if Heroes.owned(hh, hid) else Heroes.unlock_shards(hid)   # (a hero you lack: the bar to his unlock)
				out.have = have
				out.new = have - kn <= 0 and not Heroes.owned(hh, hid)
				if bool(item.get("joined", false)):   # these shards completed him (a Recruit Beacon): he joined
					out.new = true
					out.bar = 1.0
					out.bar_text = "Joined"
				elif need > 0 and have < need:   # enough for the next star: a "31 / 5" bar read as a fault, "Now 31" says it plainly
					out.bar = clampf(float(have) / float(need), 0.0, 1.0)
					out.bar_text = "%d / %d" % [have, need]
		_:
			if not save.is_empty() and Parts.all_order().has(k):
				var have2 := int(Parts.read(save).get(k, 0))
				out.have = have2
				out.new = have2 > 0 and have2 - kn <= 0   # the first of its kind in your hold
	if bool(item.get("quiet", false)):   # one kind on two cards (a pod's bonus find): only the last says "Now n"
		out.have = -1
		out.bar = -1.0
		out.bar_text = ""
	return out

# ------------------------------------------------------------------ THE TILE (one look, every level)

# A reward as a tile: a box in its rarity colour, the real picture, the amount, its name, how many you
# now hold (a bar toward the next step for hero shards), NEW on a first one. It has a "Face" and a
# "Back" child: the big opening shows Epic and better face down first.
static func tile(item: Dictionary, sz: Vector2, save: Dictionary = {}) -> Control:
	var rarity := String(item.get("rarity", "common"))
	var rc := rarity_col(rarity)
	var info := detail(item, save)
	var card := Control.new()
	card.size = sz
	card.custom_minimum_size = sz
	card.pivot_offset = sz * 0.5
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var small: bool = sz.x < 96.0
	var face := PanelContainer.new()
	face.name = "Face"
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.clip_contents = true
	var fs := UIKit.box(Color(rc.r * 0.16 + 0.03, rc.g * 0.16 + 0.04, rc.b * 0.16 + 0.07, 0.98), Color(rc, 0.9), 16, 2)
	fs.content_margin_left = 4
	fs.content_margin_right = 4
	fs.content_margin_top = 6
	fs.content_margin_bottom = 5
	lift(fs, rc)
	face.add_theme_stylebox_override("panel", fs)
	var sheen := Sheen.new()   # no plain surface (DESIGN-BAR rule 7): lit from the top in its rarity colour
	sheen.top = Color(rc.lightened(0.2), 0.2)
	sheen.radius = 12.0
	sheen.edge = 0.0
	sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(sheen)
	var glow := Glow.new()   # a soft light of the rarity behind the picture
	glow.col = rc
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(glow)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = icon_of(item)
	tr.custom_minimum_size = Vector2(0, sz.y * ((0.40 if small else 0.42) if SHOW_HAVE else (0.43 if small else 0.47)))   # (no "Now n" line under it: the picture takes the room)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(tr)
	var amount := UIKit.title(String(info.amount), 15 if small else 17, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	amount.name = "Amount"
	v.add_child(amount)
	var short := name_of(item)
	if String(item.get("k", "")).begins_with("key_"):
		short = "Keycard"   # the tile's colour says which; the full name does not fit a tile
	var nm := UIKit.label(short, 12, rc.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if not ["coins", "crystals"].has(String(item.get("k", ""))):   # a coin is a coin: no label where the picture is unmistakable (DESIGN-BAR)
		v.add_child(nm)
	else:
		nm.free()
	if float(info.bar) >= 0.0:
		var bar := Bar.new()
		bar.k = float(info.bar)
		bar.col = rc
		bar.text = String(info.bar_text)
		bar.custom_minimum_size = Vector2(0, 14)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(bar)
	elif SHOW_HAVE and int(info.have) >= 0:
		var hv := UIKit.label("Now %s" % UIKit.num(int(info.have)), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		hv.clip_text = true
		v.add_child(hv)
	elif String(item.get("k", "")) == "gear":
		v.add_child(UIKit.label("coins", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	face.add_child(v)
	card.add_child(face)
	if bool(info.new):
		var chip := PanelContainer.new()
		chip.name = "New"
		chip.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD, 8, Vector2(6, 0)))
		var cl := UIKit.title("NEW", 12, UIKit.GOLD_INK)
		chip.add_child(cl)
		chip.position = Vector2(-3, -5)
		chip.rotation = -0.1
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(chip)
	var back := PanelContainer.new()
	back.name = "Back"
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_theme_stylebox_override("panel", UIKit.box(Color(rc.r * 0.3, rc.g * 0.3, rc.b * 0.3, 0.98), rc, 16, 3))
	var q := UIKit.title("?", 40, rc.lightened(0.4), HORIZONTAL_ALIGNMENT_CENTER)
	q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	back.add_child(q)
	back.visible = false
	card.add_child(back)
	return card

# a band of light that sweeps once across a tile (the short shine)
static func shine(card: Control) -> void:
	if Perf.lite() or not is_instance_valid(card):
		return
	var face := card.get_node_or_null("Face") as Control
	if face == null:
		return
	var band := ColorRect.new()
	band.color = Color(1, 1, 1, 0.22)
	band.size = Vector2(card.size.x * 0.3, card.size.y * 1.6)
	band.rotation = 0.35
	band.position = Vector2(-card.size.x * 0.6, -card.size.y * 0.3)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(band)
	var tw := band.create_tween()   # (w1_motion: T_UPGRADE on the continuous ease)
	UIKit.MotionT.eased(tw.tween_property(band, "position:x", card.size.x * 1.3, UIKit.MotionT.T_UPGRADE), UIKit.MotionT.CONT)
	tw.tween_callback(band.queue_free)

# ------------------------------------------------------------------ THE LADDER OF WEIGHT (w1_motion, 10 Dec)
# A rare prize weighs more than a coin (AUDIT-au_motion.md finding 4). The ladder itself is motion.gd's WEIGHT table,
# one row a rarity; these two read it, and every reward card and every pod opening uses them.
static func weight(rarity: String) -> Dictionary:
	return UIKit.MotionT.WEIGHT[clampi(rank(rarity), 0, UIKit.MotionT.WEIGHT.size() - 1)]

# the phone answers a prize landing, by the ladder: a tick for a coin, the firm confirm for Rare, the heavy thud for
# Epic, the thud twice for Legendary and Mythic. `last` = the last plain prize of a card takes the confirm.
static func feel(rarity: String, last: bool = false) -> void:
	var hand := String(weight(rarity).hand)
	if hand == "tick" and last:
		hand = "confirm"
	match hand:
		"confirm":
			Haptic.confirm()
		"heavy", "heavy2":
			Haptic.heavy()
			if hand == "heavy2":
				var tree := Engine.get_main_loop() as SceneTree
				if tree != null:
					tree.create_timer(UIKit.MotionT.HEAVY_GAP).timeout.connect(Haptic.heavy)
		_:
			Haptic.tick()

class Glow extends Control:
	var col := Color.WHITE
	var k := 1.0
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.3)
		for i in 5:
			draw_circle(c, size.x * (0.52 - 0.08 * i), Color(col, 0.045 * k))

# ---- NO PLAIN SURFACES (DESIGN-BAR rule 7, 2026-12-01). Two small LOCAL recipes for the reward tiles, the
# pod opening's cards and sheet, and the Store's pod cards. They are meant to be swapped for the shared
# surface recipes in ui_kit.gd once those exist: every use is one `Sheen.new()` or one `Rewards.lift(...)`.
#   lift(box, col)   a soft shadow under a flat box, tinted with what it holds
#   Sheen            a rounded panel lit from the top: `top` fades down to `bot`, a thin lit edge along the top
static func lift(box: StyleBoxFlat, col: Color, size_px: int = 8) -> void:
	box.shadow_color = Color(col.r * 0.25, col.g * 0.25, col.b * 0.3, 0.5)
	box.shadow_size = size_px
	box.shadow_offset = Vector2(0, size_px * 0.5)

class Sheen extends Control:
	var top := Color(1, 1, 1, 0.12)
	var bot := Color(0, 0, 0, 0.0)
	var radius := 16.0
	var inset := 0.0
	var edge := 0.22   # how bright the thin lit line along the top is (0 = none)
	func _draw() -> void:
		var r := Rect2(Vector2(inset, inset), size - Vector2(inset, inset) * 2.0)
		if r.size.x <= 2.0 or r.size.y <= 2.0:
			return
		var rad: float = minf(radius, minf(r.size.x, r.size.y) * 0.5)
		var centres: Array = [r.position + Vector2(rad, rad), Vector2(r.end.x - rad, r.position.y + rad), r.end - Vector2(rad, rad), Vector2(r.position.x + rad, r.end.y - rad)]
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		for ci in 4:
			for s in 7:
				var p: Vector2 = (centres[ci] as Vector2) + Vector2.from_angle(PI + PI * 0.5 * ci + PI * 0.5 * s / 6.0) * rad
				pts.append(p)
				cols.append(top.lerp(bot, clampf((p.y - r.position.y) / r.size.y, 0.0, 1.0)))
		draw_polygon(pts, cols)
		if edge > 0.0:
			draw_line(Vector2(r.position.x + rad, r.position.y + 1.0), Vector2(r.end.x - rad, r.position.y + 1.0), Color(1, 1, 1, edge), 1.5, true)

class Bar extends Control:
	var k := 0.0
	var col := Color.WHITE
	var text := ""
	func _draw() -> void:
		var w: float = size.x - 12.0
		var r := Rect2(6.0, size.y - 5.0, w, 4.0)
		draw_rect(r, Color(1, 1, 1, 0.14))
		draw_rect(Rect2(r.position, Vector2(w * k, 4.0)), col if k < 1.0 else UIKit.GOLD)
		draw_string(ThemeDB.fallback_font if UIKit.title_font() == null else UIKit.title_font(), Vector2(0, size.y - 7.0), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, UIKit.SOFT)

# ------------------------------------------------------------------ where the counters are

# the middle of the page's coin / crystal counter in `host`'s own coordinates. Pages keep theirs in
# `_wallet` (Store, Quests) or `_coin_btn` / `_crystal_btn` (Home); with neither, the top right corner.
static func counter_pos(host: Control, k: String) -> Vector2:
	var names: Array = ["_coin_btn" if k == "coins" else "_crystal_btn", "_wallet"]
	for nm in names:
		var c = host.get(nm)
		if c is Control and is_instance_valid(c) and (c as Control).is_visible_in_tree():
			return (c as Control).get_global_rect().get_center() - host.global_position
	return Vector2(host.size.x - (96.0 if k == "coins" else 44.0), 30.0)

# the counter itself (the control that answers when what flew to it lands: UIKit.land), or null when the page has none
static func counter_node(host: Control, k: String) -> Control:
	for nm in ["_coin_btn" if k == "coins" else "_crystal_btn", "_wallet"]:
		var c = host.get(nm)
		if c is Control and is_instance_valid(c) and (c as Control).is_visible_in_tree():
			return c as Control
	return null

static func _from_pos(host: Control, from) -> Vector2:
	if from is Control and is_instance_valid(from):
		return (from as Control).get_global_rect().get_center() - host.global_position
	if from is Vector2:
		return from
	return host.size * 0.5

# coins and crystals stream from `from` to their counters; anything else pops up beside it as a
# small "+n" with its picture and drifts away. Used by all three levels.
static func fly(host: Control, from: Vector2, list: Array, on_land: Callable = Callable()) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		if on_land.is_valid():
			on_land.call()
		return
	var landed := [false]
	var others: Array = []
	var cap: int = 4 if Perf.lite() else 14
	for it in list:
		var k := String(it.get("k", ""))
		if k == "coins" or k == "crystals":
			var n: int = mini((6 + int(it.get("n", 0)) / 150) if k == "coins" else (5 + int(it.get("n", 0)) / 4), cap)
			var cb := Callable()
			if not landed[0]:
				landed[0] = true
				cb = on_land
			UIKit.fly_reward(host, icon_of(it), from, counter_pos(host, k), n, cb, counter_node(host, k))   # (the counter answers as they land)
		else:
			others.append(it)
	if not landed[0] and on_land.is_valid():
		on_land.call()
	for i in mini(others.size(), 4):
		var it2: Dictionary = others[i]
		var row := UIKit.amount(icon_of(it2), 0, rarity_col(String(it2.get("rarity", "common"))).lightened(0.3), 20.0, 14)
		(row.get_child(1) as Label).text = "+%s" % UIKit.num(int(it2.get("n", 1)))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.z_index = 50
		row.position = from + Vector2(-26.0 + 54.0 * (float(i) - float(mini(others.size(), 4) - 1) * 0.5), -34.0)
		row.modulate.a = 0.0
		host.add_child(row)
		# (w1_motion, on the tokens: in over T_RELEASE, the drift is a deliberately long float (T_MOMENT_MAX, the
		# entrance ease), out over T_UPGRADE; the rows the one stagger apart. Reduce motion: no drift.)
		var calm: bool = UIKit.mo() != null and UIKit.mo().reduced
		var tw := row.create_tween()
		tw.tween_interval(MT.stagger(i))
		tw.tween_property(row, "modulate:a", 1.0, MT.T_RELEASE)
		if calm:
			tw.tween_interval(MT.T_MOMENT_MAX)
		else:
			MT.eased(tw.parallel().tween_property(row, "position:y", row.position.y - 26.0, MT.T_MOMENT_MAX), MT.ENTER)
		MT.eased(tw.tween_property(row, "modulate:a", 0.0, MT.T_UPGRADE), MT.EXIT)
		tw.tween_callback(row.queue_free)

# ------------------------------------------------------------------ SMALL

# A routine claim. `from` = the button pressed (or a point in host coordinates). The reward has
# been granted already. opts: "before": {"coins", "crystals"} (what the wallet read before the
# claim: then a page with a `_wallet` counts up to the new totals), "paint": Callable(coins, crystals)
# for a page that paints its own counters. Never blocks, shows no pop-up.
static func small(host: Control, from, reward: Dictionary, opts: Dictionary = {}) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	var list := items(reward)
	if list.is_empty():
		return
	Sfx.play("tap", 1.15)
	var before: Dictionary = opts.get("before", {})
	var paint: Callable = opts.get("paint", Callable())
	var land := Callable()
	if not before.is_empty():
		var c0 := int(before.get("coins", 0))
		var x0 := int(before.get("crystals", 0))
		var c1 := c0 + int(reward.get("coins", 0))
		var x1 := x0 + int(reward.get("crystals", 0))
		if opts.has("after"):
			c1 = int(Dictionary(opts.after).get("coins", c1))
			x1 = int(Dictionary(opts.after).get("crystals", x1))
		var wal = host.get("_wallet")
		# (w1_motion; AUDIT-au_motion.md findings 2 and 12.) THE TOTAL COUNTS ON THE ONE COUNT-UP. A page with a `_wallet`
		# box: the wallet row that stands in it ROLLS to the new totals (UIKit.wallet_roll, the VALUE count) once the
		# first coin lands. It used to be thrown away and rebuilt on every frame of 0.6 s (36 rebuilt rows while the
		# coins flew). A page that paints its own counters ("paint") is called with each number on the way of the same
		# count. The old totals are put on show first, so the count starts from what the player had.
		var show := func(c: int, x: int) -> void:   # the wallet box shows exactly (c, x), as one new row
			if wal is Control and is_instance_valid(wal):
				for ch in (wal as Control).get_children():
					(wal as Control).remove_child(ch)
					ch.queue_free()
				UIKit.total_plain = true   # (exactly these numbers, at once: no count of its own back to the old total)
				var w := UIKit.wallet(c, x)
				UIKit.total_plain = false
				(wal as Control).add_child(w)
		var row: Node = (wal as Control).get_child(0) if wal is Control and is_instance_valid(wal) and (wal as Control).get_child_count() > 0 else null
		var rolls: bool = not paint.is_valid() and row != null and row.has_meta("n")
		if paint.is_valid():
			paint.call(c0, x0)
		elif rolls:
			var was: Array = row.get_meta("n")
			if int(was[0]) != c0 or int(was[1]) != x0:   # (the page already painted the new totals: back to the old for the count)
				show.call(c0, x0)
		else:
			show.call(c0, x0)
		land = func():
			if not is_instance_valid(host) or not host.is_inside_tree():
				return
			if paint.is_valid():
				var seen := [c0, x0]
				var s := UIKit.mo().drive(host, &"small_claim", 0.0, 1.0, MT.VALUE, func(k: float) -> void:
					var c := roundi(lerpf(c0, c1, clampf(k, 0.0, 1.0)))
					var x := roundi(lerpf(x0, x1, clampf(k, 0.0, 1.0)))
					if c != int(seen[0]) or x != int(seen[1]):
						seen[0] = c
						seen[1] = x
						paint.call(c, x))
				if s != null:
					s.x = 0.0   # (a second claim while the first still counts starts its own count)
					s.eps = 0.001
				else:
					paint.call(c1, x1)
				return
			var now_row: Node = (wal as Control).get_child(0) if wal is Control and is_instance_valid(wal) and (wal as Control).get_child_count() > 0 else null
			if not UIKit.wallet_roll(now_row, c1, x1):
				show.call(c1, x1)
	fly(host, _from_pos(host, from), list, land)

# ------------------------------------------------------------------ MEDIUM

# One compact reward card. Returns its layer. opts: "sub" (a small line under the title), "save"
# (the save after the grant; read from disk when left out), "on_close" (Callable), "tier" ("u" / "e"
# / "l": the card wears that pod's colour), "pic" (a Texture2D beside the title), "foot" (a small
# grey line under the tiles, e.g. what comes next).
# (phase 4) It is a UIKit.dialog: the house dim with its frozen blur, the card's soft shadow, the dialog's open and
# close springs. A first tap before every tile is in lands them all; the next one closes it.
static func card(host: Control, title: String, reward: Dictionary, opts: Dictionary = {}) -> Control:
	var given := items(reward)
	var list: Array = []   # (w1_motion) plain to best, whatever order they were given in: the best prize lands last
	for r in RANK.size():
		for it0 in given:
			if rank(String(it0.get("rarity", "common"))) == r:
				list.append(it0)
	var save: Dictionary = opts.get("save", {})
	if save.is_empty():
		save = Progress.read()
	var best := "common"
	for it in list:
		if rank(String(it.get("rarity", "common"))) > rank(best):
			best = String(it.rarity)
	var col: Color = tier_col(String(opts.tier)) if opts.has("tier") else UIKit.GOLD
	var lite := Perf.lite()
	var w: float = host.size.x
	var n := list.size()
	var cols: int = clampi(n, 1, 4) if n != 5 and n != 6 else 3
	var tw_px: float = minf((minf(w - 40.0, 420.0) - 28.0 - 8.0 * (cols - 1)) / cols, 104.0)
	var tsz := Vector2(tw_px, tw_px * 1.36)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (a tap anywhere is the dialog's)
	var ps := UIKit.box(UIKit.CARD, Color(col, 0.55), 24, 2)
	ps.content_margin_left = 14
	ps.content_margin_right = 14
	ps.content_margin_top = 16
	ps.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", ps)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if opts.get("pic", null) is Texture2D:
		var pr := TextureRect.new()
		pr.texture = opts.pic
		pr.custom_minimum_size = Vector2(34, 34)
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(pr)
	var tl := UIKit.title(title, 20, col.lightened(0.25), HORIZONTAL_ALIGNMENT_CENTER)
	head.add_child(tl)
	v.add_child(head)
	if String(opts.get("sub", "")) != "":
		var sl := UIKit.label(String(opts.sub), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.custom_minimum_size = Vector2(minf(w - 80.0, 300.0), 0)
		v.add_child(sl)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 2)
	v.add_child(gap)
	var grid := GridContainer.new()
	grid.columns = cols
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gc := CenterContainer.new()
	gc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gc.add_child(grid)
	v.add_child(gc)
	# (w1_motion, 10 Dec; AUDIT-au_motion.md finding 4: "the reward card treats a rare prize like a coin".)
	# THE TILES LAND BY WEIGHT. They are in order plain to best (sorted above). Each pops in (Motion.pop, the reward
	# bounce) SHOW_STEP after the one before, its amount counting up as it lands, the phone ticking. The BEST prize, when
	# it is Rare or better, is given the weight of its rarity from the one ladder (weight(), motion.gd WEIGHT): a breath
	# before it (hold), it lands with a bigger swell (bump), its colour bursts through the rays behind the card (flash),
	# the whole card gives under it and springs back (dip), and the phone answers by rarity (feel()). Then the line.
	var tiles: Array = []
	for i in n:
		var t := tile(list[i], tsz, save)
		grid.add_child(t)
		tiles.append(t)
	if String(opts.get("foot", "")) != "":
		var fl := UIKit.label(String(opts.foot), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(fl)
	var tip := UIKit.title("TAP TO CONTINUE", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(tip)
	var wt: Dictionary = weight(best)
	var heavy: bool = rank(best) >= 2
	var all_in: float = MT.T_RELEASE + MT.show_step(maxi(n - 1, 0), n) + (float(wt.hold) if heavy and n > 1 else 0.0) + MT.T_OPEN
	Sfx.play("reveal" if rank(best) >= 3 else "claim")
	var born := [Time.get_ticks_msec()]
	var on_close: Callable = opts.get("on_close", Callable())
	var tip_tw: Array = [null]
	# a tap before every tile is in: they all land now (the dialog stays); the next tap closes it
	var early := func() -> bool:
		if Time.get_ticks_msec() - int(born[0]) >= int(all_in * 1000.0):
			return false
		born[0] = 0
		for t2 in tiles:
			UIKit.mo().pop_now(t2 as Control)
		if tip_tw[0] is Tween and (tip_tw[0] as Tween).is_valid():
			(tip_tw[0] as Tween).kill()
		tip.modulate.a = 1.0
		return true
	# closing: the coins and crystals fly from their tiles to the wallet as the card goes
	# (as before: they fly, and on_close runs, once the card has faded; the dialog's on_close comes when it starts to)
	var held: Array = [null]
	var closed := func() -> void:
		var pairs: Array = []
		for i2 in tiles.size():
			var k2 := String(list[i2].get("k", ""))
			if (k2 == "coins" or k2 == "crystals") and is_instance_valid(tiles[i2]):
				pairs.append([list[i2], (tiles[i2] as Control).get_global_rect().get_center() - host.global_position])
		var after := func() -> void:
			if not is_instance_valid(host):
				return
			for pr2 in pairs:
				fly(host, pr2[1], [pr2[0]])
			if on_close.is_valid():
				on_close.call()
		# (deferred: the dialog starts its closing springs right after this, and the wait is put on them)
		(func() -> void: UIKit.mo().then(held[0] as Object, "modulate:a", after)).call_deferred()
	var d := UIKit.dialog(host, panel, {"name": "RewardCard", "z": 60, "bg": UIKit.dim_rect(0.72), "tap": early, "on_close": closed})
	held[0] = d.holder
	var layer: Control = d.layer
	if not lite:   # slow rays behind the card in its colour (in the card's holder: they open and fade with it)
		var holder: Control = d.holder
		var rays := Rays.new()
		rays.col = col
		rays.count = 12
		rays.reach = 250.0
		rays.modulate.a = 0.55
		rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(rays)
		holder.move_child(rays, 0)
		var centre := func() -> void:
			if is_instance_valid(rays) and is_instance_valid(panel):
				rays.position = panel.position + panel.size * 0.5
		holder.resized.connect(centre)
		centre.call()
	# the show (the card is on screen now: the tiles can be timed). Nothing in battery saver or without a window.
	var mo := UIKit.mo()
	if mo == null or mo.still():
		return layer
	tip.modulate.a = 0.0
	tip_tw[0] = mo.fade_to(tip, 1.0, MT.T_SELECT, all_in)
	for i in n:
		var t: Control = tiles[i]
		var item: Dictionary = list[i]
		var top: bool = heavy and i == n - 1
		var at: float = MT.T_RELEASE + MT.show_step(i, n) + (float(wt.hold) if top and n > 1 else 0.0)
		var landed := func() -> void:
			if not is_instance_valid(t):
				return
			Sfx.play("coin", 1.0 + 0.05 * float(mini(i, 10)))
			count_amount(t, item)
			shine(t)
			if not top:
				feel(String(item.get("rarity", "common")), i == n - 1)
				return
			# the best prize: it weighs what its rarity weighs
			feel(best)
			mo.bump(t, float(wt.bump))
			if float(wt.dip) > 0.0 and is_instance_valid(panel):
				mo.kick(panel, "scale", -float(wt.dip) / MT.POP_PEAK, MT.POP)
			if float(wt.flash) > 0.0 and not lite and not mo.reduced and is_instance_valid(panel):
				var burst := Rays.new()
				burst.col = rarity_col(best)
				burst.count = 16
				burst.reach = 250.0
				burst.burst = true
				burst.gain = 1.0 + float(wt.flash)
				burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
				burst.position = panel.position + panel.size * 0.5
				(d.holder as Control).add_child(burst)
				(d.holder as Control).move_child(burst, 1 if (d.holder as Control).get_child_count() > 1 else 0)
		mo.pop(t, MT.POP_FROM, at, landed)
	return layer

# a tile's amount counts up from nothing as the tile lands ("x500": the one count-up, Motion.roll); a tile that
# shows something other than a plain amount is left as it is
static func count_amount(t: Control, item: Dictionary) -> void:
	var al := t.find_child("Amount", true, false) as Label
	var nn := int(item.get("n", 0))
	if al == null or nn < 10 or al.text != "x%s" % UIKit.num(nn):   # (a handful does not count: "x0, x1, x3" reads as a glitch)
		return
	UIKit.count_up(al, 0, nn, func(x: int) -> void: al.text = "x%s" % UIKit.num(x))

# ------------------------------------------------------------------ ONE PICTURE PER PRIZE
# REWARDS EVERYWHERE AS ONE PICTURE (Rudy's phone notes 7 Dec, SETTLED-2026-12-07.md Modes 6: "do not list every exact
# prize ... show a pod / chest / one picture instead (not hidden, just not a long list)"). A prize is shown as ONE
# token: the one item's own icon when it is one thing, else the tier chest Luna painted (icons/chest2_u / _e / _l
# _closed.png, by the best item inside), with a small gold count (the amount of the one item; for a chest how many
# things are inside). A tap opens a small sheet with everything in it, so nothing is hidden.
#   Rewards.token(reward, 56.0)                      the picture, tappable
#   Rewards.token(reward, 56.0, {"lead": "shards"})  one item of it stands for the prize (that hero's shards); the
#                                                    sheet still lists it all
#   {"done": true}                                   taken: dimmed with a tick
const TOKEN_TIER := {"legendary": "l", "mythic": "l", "epic": "e"}

static func token_tier(list: Array) -> String:
	var best := 0
	for it in list:
		best = maxi(best, rank(String(Dictionary(it).get("rarity", "common"))))
	return String(TOKEN_TIER.get(RANK[best], "u"))

# [picture, count text] of a prize
static func token_face(reward: Dictionary, lead: String = "") -> Array:
	var list := items(reward)
	if list.is_empty():
		return [UIKit.ic("ic_gift", "ic_pack"), ""]
	if lead != "":
		for it in list:
			if String(Dictionary(it).get("k", "")) == lead:
				return [icon_of(it), "x" + UIKit.num(int(Dictionary(it).get("n", 1)))]
	if list.size() == 1:
		var one: Dictionary = list[0]
		return [icon_of(one), "x" + UIKit.num(int(one.get("n", 1)))]
	return [UIKit.ic("chest2_%s_closed" % token_tier(list), "ic_pack"), str(list.size())]

static func token(reward: Dictionary, px: float = 56.0, o: Dictionary = {}) -> Button:
	var face := token_face(reward, String(o.get("lead", "")))
	var done: bool = bool(o.get("done", false))
	var b := Button.new()
	b.name = "RewardToken"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(px, px)
	TouchPad.pad(b)   # (a small token answers over 50 x 50, never over a neighbour: REVIEW-fuelcap.md)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.set_meta("reward", reward)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var tr := TextureRect.new()
	tr.name = "Pic"
	tr.texture = face[0]
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tr)
	if String(face[1]) != "" and not done:
		var c := PanelContainer.new()
		c.name = "Count"
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_theme_stylebox_override("panel", UIKit.pill(Color(0.05, 0.07, 0.12, 0.88), 8, Vector2(5, 0)))
		c.add_child(UIKit.title(String(face[1]), clampi(int(px * 0.24), 11, 15), UIKit.GOLD))
		c.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		c.grow_vertical = Control.GROW_DIRECTION_BEGIN
		c.offset_right = 4.0
		c.offset_bottom = 2.0
		b.add_child(c)
	if done:   # taken: the picture steps back, a green tick on it
		tr.modulate = Color(1, 1, 1, 0.35)
		var tk := Control.new()
		tk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tk.set_anchors_preset(Control.PRESET_FULL_RECT)
		tk.draw.connect(func() -> void:
			var cc := tk.size * 0.5
			var r := minf(tk.size.x, tk.size.y) * 0.2
			tk.draw_circle(cc, r, UIKit.T_UPGRADE)
			tk.draw_polyline(PackedVector2Array([cc + Vector2(-r * 0.45, 0), cc + Vector2(-r * 0.1, r * 0.38), cc + Vector2(r * 0.5, -r * 0.38)]), Color(0.04, 0.1, 0.08), maxf(r * 0.22, 2.0), true))
		b.add_child(tk)
	b.pressed.connect(func() -> void: token_sheet(b, reward))
	UIKit.press_fx(b)
	return b

# the small sheet a token opens: the picture, and every item in it as the house reward tiles
static func token_sheet(from: Control, reward: Dictionary) -> Dictionary:
	if from == null or not is_instance_valid(from) or not from.is_inside_tree():
		return {}
	var host: Control = from.get_tree().current_scene as Control
	if host == null:
		host = from
	var list := items(reward)
	var face := token_face(reward)
	var r := UIKit.sheet(host, {"title": name_of(list[0]) if list.size() == 1 else "Inside", "pic": face[0], "pic_px": 72})
	(r.layer as Control).name = "TokenSheet"
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	for it in list:
		flow.add_child(tile(it, Vector2(92, 108)))
	(r.body as VBoxContainer).add_child(flow)
	return r

# turning rays of light (behind a pod or a card), or one outward burst (behind a tile as it flips)
class Rays extends Control:
	var col := Color.WHITE
	var count := 12
	var reach := 200.0
	var burst := false
	var gain := 1.0   # how bright (a card shown off by the pod opening turns it up)
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		if burst and t > MT.T_MOMENT:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var k: float = clampf(t / MT.T_MOMENT, 0.0, 1.0) if burst else 0.0
		var r0: float = reach * (0.3 + 0.5 * k) if burst else 24.0
		var r1: float = reach * (0.7 + 0.6 * k) if burst else reach * (0.92 + 0.08 * sin(t * 2.0))
		var a: float = ((1.0 - k) * 0.6 if burst else 0.2) * gain
		for i in count:
			var ang: float = TAU * float(i) / float(count) + (0.0 if burst else t * 0.35)
			var half: float = (0.05 if burst else 0.11) * (1.0 if i % 2 == 0 else 0.6)
			var p0 := Vector2.from_angle(ang) * r0
			draw_polygon(PackedVector2Array([p0, Vector2.from_angle(ang - half) * r1, Vector2.from_angle(ang + half) * r1]),
				PackedColorArray([Color(col, a), Color(col, 0.0), Color(col, 0.0)]))
		if not burst:
			draw_circle(Vector2.ZERO, reach * 0.34, Color(col, 0.07 * gain))
