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
# A look counts when its menu figure is there: turn_1.png (the turning figure) or pose.png (a showcase pose,
# tools/cut_pose.gd: the Heroes page draws the pose; places that turn the figure keep his normal one).
# fight/body.png is optional: without it he flies in his normal pieces ("Menus only for now" in the drawer).
#
# Save "looks": {"own": {hero: [keys]}, "on": {hero: key}}. No "on" = today's rule (the five-star look
# from five stars, else basic): an old save looks exactly as before.

const KEY := "looks"
const SKIN_PRICE := 300   # crystals for a themed skin (a crystal = 20 coins: Deals.COIN_CR; cosmetic, so no coin worth)
const CW_PRICE := 120     # crystals for a colourway
const FX_PRICE := 400     # crystals for an EFFECTS look (rung 3: none painted yet)

# THE LOOK LADDER (SETTLED-2026-12-05.md "After the research" item 4; REVIEW-look-ladder.md). LOOKS NEVER CHANGE NUMBERS:
# no stats, no talents, same shot size (smoke checks a look swap leaves the fight's numbers equal). Every look sits on
# one rung, shown as tiers in the Looks drawer (a rung only orders them: none is a gate for the next):
#   1 COLOURWAY   his basic and five-star looks and their recolours
#   2 GALACTIC    the earned space-armour look (heroes/<id>/skins/galactic/, earned on his hero quests like Veteran;
#                 not painted yet: the rung shows "soon" and the tile appears by itself with the art)
#   3 EFFECTS     a look with its own shot colour and trail ("shot": Color in THEMED / LINES; same shape and size:
#                 Shots.set_tint, battle.gd _hk_setup). No look carries one yet.
#   4 THEMED      the themed skins and theme lines (Ceremonial, Neon Runner ...)
const RUNGS := [{"n": 1, "name": "Colourway"}, {"n": 2, "name": "Galactic"}, {"n": 3, "name": "Effects"}, {"n": 4, "name": "Themed"}]
const GALACTIC := "galactic"
const RULE_TEXT := "Looks never change numbers."

# LOOK SHARDS: a currency earned in play that buys a CHOSEN look at a FIXED, shown price. Never a random skin draw
# (no pod, spin or beacon gives a look). A material (Materials "look_shard"), so rewards, the Patrol store and the
# "where to find it" sheet carry it like any other. Earned from (dials; REVIEW-look-ladder.md has the reasons):
#   Patrol         Patrol.per_wave "look_shard": about SHARD_PATROL_DAY a full day, 2 a Fuel fill
#   Weekly Event   Events.TRACK: +10 at 100 points, +15 at 280 (from stage Events.EVENT_FROM)
#   hero quests    HeroQuests.STEPS: +10 at step 8, +20 at step 10 (once per hero)
const SHARD := "look_shard"
const SHARD_CW := 100      # Look Shards for a colourway (about two weeks of play)
const SHARD_SKIN := 250    # for a themed skin (about five weeks)
const SHARD_FX := 300      # for an effects look
const SHARD_PATROL_DAY := 3.0   # Look Shards a full Patrol day pays (Patrol.DAY_WORTH_S at full speed)

# the themed skins painted or planned; a folder Luna adds that is not listed here still shows (named
# from its folder, sold in the Store at SKIN_PRICE)
const THEMED := {
	"rook": [{"id": "ceremonial", "theme": "Ceremonial", "name": "Ceremonial", "source": "store", "price": SKIN_PRICE,
		"dot": Color(0.96, 0.82, 0.42)},   # (white and gold: the gold is what tells it apart)
		{"id": "neon", "theme": "Neon Runner", "name": "Neon Runner", "source": "store", "price": SKIN_PRICE,
		"dot": Color(1.0, 0.32, 0.78)}],   # (Luna's try 2, 2026-12-03: hot pink neon on a black street outfit, hood over the helmet)
}

# THEME LINES that run across the heroes (Rudy 2026-12-02: skins come in themes, so they feel like a
# collection): any hero's skin folder with one of these names is that line's skin, named and priced the same
# (Luna paints them hero by hero; a hero's folder appears by itself, no code per hero)
const LINES := {
	"neon": {"theme": "Neon Runner", "name": "Neon Runner", "source": "store", "price": SKIN_PRICE},
}

# colourway folder -> its name and the dot the drawer shows (set by hand: the average colour of a painted
# figure is muddy and two colourways of one skin often average to the same grey). A folder not listed shows
# its own name, capitalised, and a dot from the art's most saturated colour.
const COLOURWAYS := {
	"midnight": {"name": "Midnight", "dot": Color(0.25, 0.30, 0.62)},
	"dawn": {"name": "Dawn", "dot": Color(1.0, 0.62, 0.45)},
	"veteran": {"name": "Veteran", "dot": Color(0.55, 0.60, 0.38)},
	"aurora": {"name": "Aurora", "dot": Color(0.35, 0.95, 0.70)},
	"eclipse": {"name": "Eclipse", "dot": Color(0.55, 0.25, 0.70)},
	"tidal": {"name": "Tidal", "dot": Color(0.20, 0.70, 0.90)},
	"royal": {"name": "Royal", "dot": Color(0.62, 0.20, 0.35)},
	"phantom": {"name": "Phantom", "dot": Color(0.78, 0.84, 0.95)},
	"arcade": {"name": "Arcade", "dot": Color(1.0, 0.84, 0.22)},   # Neon Runner colourways (2026-12-03)
	"toxic": {"name": "Toxic", "dot": Color(0.55, 1.0, 0.25)},
}
# one hero's colourway painted in other colours than the name usually means: "<id>/<look>/<cw>" -> dot
const CW_DOT := {}
# where a colourway comes from when nothing else says (default: the Store at CW_PRICE)
const CW_SOURCE := {"veteran": "quest"}   # basic/veteran: the top step of his hero quests

# unlock sources, as the drawer says them (short)
# (no "pod": a look is never a random find, the ladder's rule)
const SOURCE_TEXT := {"free": "Yours", "stars": "5 stars", "quest": "Hero quests", "store": "Store",
	"season": "Season track", "event": "Events", "trophy": "Trophies"}
# a look that came from an event: said in the drawer (event looks come back later, in the Store)
const EVENT_NOTE := "Event look · returns later"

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
		var d := dir_of(id, key)
		_avail[k] = ResourceLoader.exists(d + "turn_1.png") or (key != "five" and ResourceLoader.exists(d + "pose.png"))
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
	var e = COLOURWAYS.get(cw, {})
	return String((e as Dictionary).get("name", cw.capitalize())) if typeof(e) == TYPE_DICTIONARY else cw.capitalize()

# the dot set by hand for a look or colourway (alpha 0 = none: the art decides)
static func _hand_dot(id: String, key: String) -> Color:
	var cw := cw_of(key)
	if cw != "":
		if CW_DOT.has(id + "/" + key):
			return CW_DOT[id + "/" + key]
		var e = COLOURWAYS.get(cw, {})
		if typeof(e) == TYPE_DICTIONARY and (e as Dictionary).has("dot"):
			return (e as Dictionary).dot
		return Color(0, 0, 0, 0)
	for s in THEMED.get(id, []):
		if String(s.id) == key and (s as Dictionary).has("dot"):
			return (s as Dictionary).dot
	return Color(0, 0, 0, 0)

# a colourway needs its look first ("" = it has none, or he owns it)
static func parent_missing(save: Dictionary, id: String, key: String) -> String:
	if cw_of(key) == "" or owned(save, id, skin_of(key)):
		return ""
	return String(info(id, skin_of(key)).name)

# the themed skins of a hero: the table, then any folder on disk the table does not list
static func themed(id: String) -> Array:
	var out: Array = []
	var seen := {}
	for s in THEMED.get(id, []):
		out.append((s as Dictionary).duplicate())
		seen[String(s.id)] = true
	for f in _sub_dirs("res://heroes/%s/skins/" % id):
		if f == "basic" or f == "five" or f == GALACTIC or seen.has(f):   # (Galactic is its own rung)
			continue
		if LINES.has(f):
			var line: Dictionary = (LINES[f] as Dictionary).duplicate()
			line["id"] = f
			out.append(line)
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
		GALACTIC:   # the earned space-armour look: his hero quests, never sold
			base = {"name": "Galactic", "theme": "Galactic", "source": "quest", "price": 0}
		_:
			for s in themed(id):
				if String(s.id) == sk:
					base = s
			if base.is_empty():
				base = {"name": sk.capitalize(), "theme": sk.capitalize(), "source": "store", "price": SKIN_PRICE}
	var fx: bool = base.has("shot")
	var out := {"key": key, "name": String(base.get("name", sk)), "theme": String(base.get("theme", "")),
		"source": String(base.get("source", "store")), "price": int(base.get("price", FX_PRICE if fx else SKIN_PRICE)), "dir": dir_of(id, key)}
	out["tier"] = _rung(sk, fx)
	out["shards"] = int(base.get("shards", SHARD_FX if fx else SHARD_SKIN)) if out.source == "store" else 0
	if cw != "":
		out["name"] = _cw_name(cw)
		out["source"] = String(CW_SOURCE.get(cw, "store"))
		out["price"] = CW_PRICE if out.source == "store" else 0
		out["shards"] = SHARD_CW if out.source == "store" else 0
	return out

# the rung of a look (its colourways sit on its rung)
static func _rung(sk: String, fx: bool) -> int:
	if sk == "basic" or sk == "five":
		return 1
	if sk == GALACTIC:
		return 2
	return 3 if fx else 4

static func tier(id: String, key: String) -> int:
	return int(info(id, key).tier)

# the fixed Look Shard price (0 = not sold: earned elsewhere)
static func shard_price(id: String, key: String) -> int:
	return int(info(id, key).shards)

# everything he can wear that is painted: [{look info + "cws": [colourway infos]}], in ladder order (basic first)
static func looks(id: String) -> Array:
	var keys: Array = ["basic"]
	if available(id, "five"):
		keys.append("five")
	if available(id, GALACTIC):
		keys.append(GALACTIC)
	var fx_keys: Array = []
	for s in themed(id):
		if available(id, String(s.id)):
			if (s as Dictionary).has("shot"):
				fx_keys.append(String(s.id))
			else:
				keys.append(String(s.id))
	var at := keys.find(GALACTIC) + 1 if keys.has(GALACTIC) else (2 if keys.has("five") else 1)
	for i in fx_keys.size():
		keys.insert(at + i, fx_keys[i])   # (rung 3 before the themed skins)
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
	if cw_of(key) != "" and not owned(save, id, skin_of(key)):
		return false   # a colourway counts only with its look (no cheap way into a skin or past the five-star step)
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

# give a look (a hook for the season track, events, trophies; never a random find); false if already his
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
	var need := parent_missing(save, id, key)
	if need != "":
		return "Get %s first" % need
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
	if not Heroes.unlocked(save, id):
		return "Hero locked"
	var need := parent_missing(save, id, key)
	if need != "":
		return "Get %s first" % need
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

# ------------------------------------------------------------------ Look Shards
static func shards(save: Dictionary) -> int:
	return int(Materials.read(save).get(SHARD, 0))

# pay Look Shards once, at the look's fixed price; "" = bought. The look is the one he chose: never a draw.
static func buy_shards(save: Dictionary, id: String, key: String) -> String:
	if not available(id, key):
		return "Not painted yet"
	if not Heroes.unlocked(save, id):
		return "Hero locked"
	var need := parent_missing(save, id, key)
	if need != "":
		return "Get %s first" % need
	if owned(save, id, key):
		return "Already yours"
	var price := shard_price(id, key)
	if price <= 0:
		return source_text(id, key)
	if shards(save) < price:
		return "Not enough Look Shards"
	Materials.add(save, SHARD, -price)
	grant(save, id, key)
	return ""

# the ladder as the drawer shows it: [{n, name, has (a look of this rung is painted), own (he has one)}]
static func rungs(save: Dictionary, id: String) -> Array:
	var out: Array = []
	var all: Array = []
	for e in looks(id):
		all.append(e)
		all.append_array(e.cws)
	for r in RUNGS:
		var has := false
		var own := false
		for x in all:
			if int(x.tier) == int(r.n) and not (int(r.n) == 1 and String(x.key) == "basic"):   # (Basic alone is not a rung climbed)
				has = true
				own = own or owned(save, id, String(x.key))
		out.append({"n": int(r.n), "name": String(r.name), "has": has, "own": own})
	return out

# ------------------------------------------------------------------ effects (rung 3)
# the shot colour of the look he wears (alpha 0 = none: his normal colours). Colour only: the shot's shape and size
# never change (battle.gd _hk_setup hands it to Shots.set_tint).
static func shot_tint(id: String) -> Color:
	var k := worn(id)
	if k == "":
		return Color(0, 0, 0, 0)
	var sk := skin_of(k)
	for s in themed(id):
		if String(s.id) == sk and (s as Dictionary).has("shot"):
			return (s as Dictionary).shot
	return Color(0, 0, 0, 0)

# every look the Store sells right now: [{hero, key, name, price, dir}]
static func store_items(save: Dictionary) -> Array:
	var out: Array = []
	for hid in Heroes.pool():
		var id := String(hid)
		if not Heroes.unlocked(save, id):
			continue   # (a look for a hero he does not have could not be worn)
		for e in looks(id):
			var all: Array = [e]
			all.append_array(e.cws)
			for x in all:
				if String(x.source) == "store" and parent_missing(save, id, String(x.key)) == "":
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

# the swatch: the dot set by hand (THEMED "dot", COLOURWAYS "dot", CW_DOT), else the art's most saturated
# colour band (a plain average of a white-and-metal look comes out grey, and two colourways of one skin
# often average to the same grey), cached
static var _swatch := {}
static func swatch(id: String, key: String) -> Color:
	var k := id + "|" + key
	if _swatch.has(k):
		return _swatch[k]
	var col := _hand_dot(id, key)
	if col.a > 0.0:
		_swatch[k] = col
		return col
	col = Heroes.hero_color(id) if Heroes.ROSTER.has(id) else Color(0.6, 0.7, 0.8)
	var p := look_portrait(id, key)
	if p == "" and ResourceLoader.exists(dir_of(id, key) + "turn_1.png"):
		p = dir_of(id, key) + "turn_1.png"
	if p != "":
		var tx: Texture2D = load(p)
		var img: Image = tx.get_image() if tx != null else null
		if img != null:
			if img.is_compressed():
				img.decompress()
			img.resize(24, 24, Image.INTERPOLATE_BILINEAR)
			# twelve hue bands, each pixel weighted by how coloured it is; the strongest band wins
			var bands: Array = []
			var wts: Array = []
			for i in 12:
				bands.append(Vector3.ZERO)
				wts.append(0.0)
			for y in 24:
				for x in 24:
					var c := img.get_pixel(x, y)
					if c.a < 0.5 or c.v < 0.12:
						continue
					var w := c.s * c.s * c.a
					var bi := int(c.h * 12.0) % 12
					bands[bi] = (bands[bi] as Vector3) + Vector3(c.r, c.g, c.b) * w
					wts[bi] = float(wts[bi]) + w
			var best := 0
			for i in 12:
				if float(wts[i]) > float(wts[best]):
					best = i
			if float(wts[best]) > 0.5:
				var a: Vector3 = (bands[best] as Vector3) / float(wts[best])
				col = Color(a.x, a.y, a.z)
				col = Color.from_hsv(col.h, clampf(col.s * 1.2, 0.35, 1.0), clampf(col.v * 1.15, 0.45, 1.0))
	_swatch[k] = col
	return col
