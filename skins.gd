class_name Skins
extends RefCounted
# HERO LOOKS (Rudy 2026-12-02: "more skins for the heroes, different themes, and for those skins different
# colours; even the basic skins in different colours, so people can choose what represents them").
# Cosmetic only: a look never changes a number. REVIEW-skins.md explains it in plain English.
#
# A hero's LOOKS:
#   "basic"        his first look (always his)
#   "five"         the five-star look (heroes/<id>/t3/), his once he has five stars
#   "<skin>"       a THEMED skin (Rook's "ceremonial"), from the THEMED table or found on disk
# and each look can have COLOURWAYS: "<look>/<colourway>" (named like themes, never colours).
#
# WHERE LUNA'S FILES GO (a look exists only when its art is on disk, so her files appear by themselves):
#   res://heroes/<id>/skins/<skin>/                  turn_1..8.png, pose.png, portrait.png, fight/<pieces>.png
#   res://heroes/<id>/skins/<skin>/<colourway>/      the same set for a colourway of that skin
#   res://heroes/<id>/skins/basic/<colourway>/       a colourway of his basic look
#   res://heroes/<id>/skins/five/<colourway>/        a colourway of his five-star look
# A look counts when turn_1.png (the menu figure) is there. fight/body.png is optional: without it he
# flies in his normal pieces ("Menus only for now" in the drawer).
#
# Save "looks": {"own": {hero: [keys]}, "on": {hero: key}}. No "on" = today's rule (the five-star look
# from five stars, else basic): an old save looks exactly as before.

const KEY := "looks"
const SKIN_PRICE := 300   # crystals for a themed skin (a crystal = 20 coins: Deals.COIN_CR; cosmetic, so no coin worth)
const CW_PRICE := 120     # crystals for a colourway

# the themed skins painted or planned; a folder Luna adds that is not listed here still shows (named
# from its folder, sold in the Store at SKIN_PRICE)
const THEMED := {
	"rook": [{"id": "ceremonial", "theme": "Ceremonial", "name": "Ceremonial", "source": "store", "price": SKIN_PRICE}],
}

# colourway folder -> the name shown (a folder not listed shows its own name, capitalised)
const COLOURWAYS := {"midnight": "Midnight", "dawn": "Dawn", "veteran": "Veteran", "aurora": "Aurora",
	"eclipse": "Eclipse", "tidal": "Tidal", "royal": "Royal", "phantom": "Phantom"}
# where a colourway comes from when nothing else says (default: the Store at CW_PRICE)
const CW_SOURCE := {"veteran": "quest"}   # basic/veteran: the top step of his hero quests

# unlock sources, as the drawer says them (short)
const SOURCE_TEXT := {"free": "Yours", "stars": "5 stars", "quest": "Hero quests", "store": "Store",
	"season": "Season track", "event": "Events", "trophy": "Trophies", "pod": "Rare pod find"}

# ------------------------------------------------------------------ where the art is
static func art(id: String) -> String:
	return Heroes.art_id(id) if Heroes.ROSTER.has(id) else id

static func skin_of(key: String) -> String:
	return key.get_slice("/", 0)

static func cw_of(key: String) -> String:
	return key.get_slice("/", 1) if key.contains("/") else ""

# the folder a look's pictures live in
static func dir_of(id: String, key: String) -> String:
	var sk := skin_of(key)
	var cw := cw_of(key)
	if cw == "":
		if sk == "basic":
			return "res://heroes/%s/" % art(id)
		if sk == "five":
			return "res://heroes/%s/t3/" % art(id)
		return "res://heroes/%s/skins/%s/" % [id, sk]
	return "res://heroes/%s/skins/%s/%s/" % [id, sk, cw]

static var _avail := {}
# is its art on disk? (basic always is: Rook's basic is the old part rig)
static func available(id: String, key: String) -> bool:
	if key == "basic":
		return true
	var k := id + "|" + key
	if not _avail.has(k):
		_avail[k] = ResourceLoader.exists(dir_of(id, key) + "turn_1.png")
	return bool(_avail[k])

# does the look fly in its own fight pieces?
static func has_fight(id: String, key: String) -> bool:
	if key == "basic" or key == "five":
		return true   # (his normal pieces ARE this look)
	return ResourceLoader.exists(dir_of(id, key) + "fight/body.png")

static func _sub_dirs(path: String) -> Array:
	var out: Array = []
	if not DirAccess.dir_exists_absolute(path):
		return out
	for e in ResourceLoader.list_directory(path):
		var s := String(e)
		if s.ends_with("/") and s != "fight/":
			out.append(s.trim_suffix("/"))
	out.sort()
	return out

static func _cw_name(cw: String) -> String:
	return String(COLOURWAYS.get(cw, cw.capitalize()))

# the themed skins of a hero: the table, then any folder on disk the table does not list
static func themed(id: String) -> Array:
	var out: Array = []
	var seen := {}
	for s in THEMED.get(id, []):
		out.append((s as Dictionary).duplicate())
		seen[String(s.id)] = true
	for f in _sub_dirs("res://heroes/%s/skins/" % id):
		if f == "basic" or f == "five" or seen.has(f):
			continue
		out.append({"id": f, "theme": f.capitalize(), "name": f.capitalize(), "source": "store", "price": SKIN_PRICE})
	return out

# one look's facts: {key, name, theme, source, price, dir}
static func info(id: String, key: String) -> Dictionary:
	var sk := skin_of(key)
	var cw := cw_of(key)
	var base := {}
	match sk:
		"basic":
			base = {"name": "Basic", "theme": "Basic", "source": "free", "price": 0}
		"five":
			base = {"name": "Five-star", "theme": "Five-star", "source": "stars", "price": 0}
		_:
			for s in themed(id):
				if String(s.id) == sk:
					base = s
			if base.is_empty():
				base = {"name": sk.capitalize(), "theme": sk.capitalize(), "source": "store", "price": SKIN_PRICE}
	var out := {"key": key, "name": String(base.get("name", sk)), "theme": String(base.get("theme", "")),
		"source": String(base.get("source", "store")), "price": int(base.get("price", SKIN_PRICE)), "dir": dir_of(id, key)}
	if cw != "":
		out["name"] = _cw_name(cw)
		out["source"] = String(CW_SOURCE.get(cw, "store"))
		out["price"] = CW_PRICE if out.source == "store" else 0
	return out

# everything he can wear that is painted: [{look info + "cws": [colourway infos]}], basic first
static func looks(id: String) -> Array:
	var keys: Array = ["basic"]
	if available(id, "five"):
		keys.append("five")
	for s in themed(id):
		if available(id, String(s.id)):
			keys.append(String(s.id))
	var out: Array = []
	for k in keys:
		var e := info(id, String(k))
		var cws: Array = []
		for cw in _sub_dirs("res://heroes/%s/skins/%s/" % [id, k]):
			var ck := "%s/%s" % [k, cw]
			if available(id, ck):
				cws.append(info(id, ck))
		e["cws"] = cws
		out.append(e)
	return out

# ------------------------------------------------------------------ the save
static func _block(save: Dictionary) -> Dictionary:
	var b = save.get(KEY, {})
	return b if typeof(b) == TYPE_DICTIONARY else {}

static func owned(save: Dictionary, id: String, key: String) -> bool:
	if key == "basic":
		return true
	var src := String(info(id, key).source)
	if src == "stars" or (key == "five"):
		return PilotRig.look_tier(Heroes.tier(Heroes.read(save), id)) >= 3
	if src == "quest" and HeroQuests.finished(save, id):   # earned on the day the ladder is done (and later, when the art lands)
		return true
	var own = _block(save).get("own", {})
	if typeof(own) != TYPE_DICTIONARY:
		return false
	var list = (own as Dictionary).get(id, [])
	return typeof(list) == TYPE_ARRAY and (list as Array).has(key)

# give a look (a hook for the season track, events, trophies, pod finds); false if already his
static func grant(save: Dictionary, id: String, key: String) -> bool:
	if owned(save, id, key):
		return false
	var b := _block(save).duplicate(true)
	var own: Dictionary = b.get("own", {}) if typeof(b.get("own", {})) == TYPE_DICTIONARY else {}
	var list: Array = own.get(id, []) if typeof(own.get(id, [])) == TYPE_ARRAY else []
	list.append(key)
	own[id] = list
	b["own"] = own
	save[KEY] = b
	return true

# the look he wears ("" = today's rule)
static func equipped(save: Dictionary, id: String) -> String:
	var on = _block(save).get("on", {})
	if typeof(on) != TYPE_DICTIONARY:
		return ""
	var k := String((on as Dictionary).get(id, ""))
	if k == "" or not available(id, k) or not owned(save, id, k):
		return ""   # (a look whose art or ownership is gone falls back by itself)
	return k

# what the drawer shows as worn ("" resolved to the look the rule picks)
static func shown(save: Dictionary, id: String) -> String:
	var k := equipped(save, id)
	if k != "":
		return k
	return "five" if available(id, "five") and owned(save, id, "five") else "basic"

static func equip(save: Dictionary, id: String, key: String) -> String:
	if not available(id, key):
		return "Not painted yet"
	if not owned(save, id, key):
		return "Locked"
	var b := _block(save).duplicate(true)
	var on: Dictionary = b.get("on", {}) if typeof(b.get("on", {})) == TYPE_DICTIONARY else {}
	on[id] = key
	b["on"] = on
	save[KEY] = b
	sync(save)
	return ""

# the Store: pay crystals once; "" = bought
static func buy(save: Dictionary, id: String, key: String) -> String:
	if not available(id, key):
		return "Not painted yet"
	if owned(save, id, key):
		return "Already yours"
	var e := info(id, key)
	if String(e.source) != "store":
		return String(SOURCE_TEXT.get(e.source, "Locked"))
	var price := int(e.price)
	if int(save.get("crystals", 0)) < price:
		return "Not enough crystals"
	save["crystals"] = int(save.get("crystals", 0)) - price
	grant(save, id, key)
	return ""

# every look the Store sells right now: [{hero, key, name, price, dir}]
static func store_items(save: Dictionary) -> Array:
	var out: Array = []
	for hid in Heroes.ORDER:
		var id := String(hid)
		for e in looks(id):
			var all: Array = [e]
			all.append_array(e.cws)
			for x in all:
				if String(x.source) == "store":
					var it: Dictionary = (x as Dictionary).duplicate()
					it.erase("cws")
					it["hero"] = id
					it["owned"] = owned(save, id, String(x.key))
					out.append(it)
	return out

# how a locked look is had, short ("Store 300", "Hero quests")
static func source_text(id: String, key: String) -> String:
	var e := info(id, key)
	if String(e.source) == "store":
		return "Store %d" % int(e.price)
	return String(SOURCE_TEXT.get(e.source, "Locked"))

# ------------------------------------------------------------------ what the pictures read
# a copy of what each hero wears, refreshed from the save (PilotRig.set_gear, equip), so a portrait
# drawn every frame needs no save
static var _on := {}
static func sync(save: Dictionary) -> void:
	_on.clear()
	var on = _block(save).get("on", {})
	if typeof(on) != TYPE_DICTIONARY:
		return
	for id in on:
		var k := equipped(save, String(id))
		if k != "":
			_on[String(id)] = k

static func worn(id: String) -> String:
	return String(_on.get(id, ""))

# the menu figure's folder ("" = today's rule: PilotRig picks by stars)
static func menu_dir(id: String) -> String:
	var k := worn(id)
	return "" if k == "" else dir_of(id, k)

# the fight pieces' folder, when the look has its own ("" = his normal pieces)
static func fight_dir(id: String) -> String:
	var k := worn(id)
	if k == "" or k == "basic" or k == "five" or not has_fight(id, k):
		return ""
	return dir_of(id, k) + "fight/"

# his portrait for the worn look ("" = the usual lookup)
static func portrait_path(id: String) -> String:
	var k := worn(id)
	if k == "":
		return ""
	return look_portrait(id, k)

# a look's portrait ("" = none painted)
static func look_portrait(id: String, key: String) -> String:
	var p := dir_of(id, key) + "portrait.png"
	if key == "five":
		p = "res://heroes/%s/portrait_t3.png" % art(id)
	return p if ResourceLoader.exists(p) else ""

# the picture a drawer tile shows: pose, else portrait, else the front turn frame
static func tile_path(id: String, key: String) -> String:
	var d := dir_of(id, key)
	for f in ["pose.png", "portrait.png", "turn_1.png"]:
		if ResourceLoader.exists(d + String(f)):
			return d + String(f)
	if key == "basic":
		var p := "res://heroes/%s/portrait.png" % art(id)
		if ResourceLoader.exists(p):
			return p
	return look_portrait(id, key)

# the swatch: the average colour of the look's art (its portrait, else its front frame), cached
static var _swatch := {}
static func swatch(id: String, key: String) -> Color:
	var k := id + "|" + key
	if _swatch.has(k):
		return _swatch[k]
	var col := Heroes.hero_color(id) if Heroes.ROSTER.has(id) else Color(0.6, 0.7, 0.8)
	var p := look_portrait(id, key)
	if p == "" and ResourceLoader.exists(dir_of(id, key) + "turn_1.png"):
		p = dir_of(id, key) + "turn_1.png"
	if p != "":
		var tx: Texture2D = load(p)
		var img: Image = tx.get_image() if tx != null else null
		if img != null:
			if img.is_compressed():
				img.decompress()
			img.resize(16, 16, Image.INTERPOLATE_BILINEAR)
			var sum := Vector3.ZERO
			var wsum := 0.0
			for y in 16:
				for x in 16:
					var c := img.get_pixel(x, y)
					if c.a > 0.5:
						sum += Vector3(c.r, c.g, c.b) * c.a
						wsum += c.a
			if wsum > 0.0:
				var a := sum / wsum
				col = Color(a.x, a.y, a.z)
				# the average of a painted figure is muddy: lift it so the dot reads as the look's main colour
				var hsv_s := clampf(col.s * 1.5, 0.0, 1.0)
				col = Color.from_hsv(col.h, hsv_s, clampf(col.v * 1.25, 0.25, 1.0))
	_swatch[k] = col
	return col
