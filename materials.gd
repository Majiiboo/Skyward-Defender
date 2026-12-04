class_name Materials
extends RefCounted
# Materials per domain (Rudy, DESIGN-materials.md, dev189). On top of the base PARTS (Alloy ->
# Cells -> Cores, parts.gd) each domain has its own line:
#   heroes   ESSENCE per element ("<Element> Essence": Laser, Electric, Ice, Void, Dark,
#            Fire; renamed 2026-12-03, ids unchanged): hero tiers (evolutions) and the 3-star+ hero unlocks
#   weapons  Scrap Barrel -> Focus Lens -> Prime Coil: weapon levels from Lv.15 (+ an essence
#            of the weapon's element from Lv.25)
#   turrets  the turret's essence for track levels past 10
#   drones   Rotor -> Gyro -> Flight Core: drone levels from Lv.5
# Where they come from: boss stages and Elite wins pay the essence of that planet's weakness,
# an element trial step pays its own essence, Horde pays barrels and rotors, Patrol trickles
# both lines, and the Workshop CRAFT tab turns lower materials into higher ones (RECIPES).
# Save: "materials": {id: n}. Parts.read / pay / text know these ids, so every price that
# lists parts can list materials too.

const KINDS := {
	"ess_ion":       {"name": "Laser Essence", "element": "ion",       "crystals": 20, "fb": "el_energy"},
	"ess_scavenger": {"name": "Electric Essence", "element": "scavenger", "crystals": 20, "fb": "el_electric"},
	"ess_frost":     {"name": "Ice Essence",   "element": "frost",     "crystals": 20, "fb": "el_ice"},
	"ess_void":      {"name": "Void Essence",  "element": "void",      "crystals": 20, "fb": "el_void"},
	"ess_nightmare": {"name": "Dark Essence",  "element": "nightmare", "crystals": 20, "fb": "el_dark"},
	"ess_solar":     {"name": "Fire Essence",  "element": "solar",     "crystals": 20, "fb": "el_fire"},
	"barrel":     {"name": "Scrap Barrel", "color": Color(0.8, 0.72, 0.55), "crystals": 6,  "fb": "ic_alloy"},
	"lens":       {"name": "Focus Lens",   "color": Color(0.6, 0.9, 1.0),   "crystals": 20, "fb": "ic_cell"},
	"coil":       {"name": "Prime Coil",   "color": Color(1.0, 0.75, 0.4),  "crystals": 60, "fb": "ic_core"},
	"rotor":      {"name": "Rotor",        "color": Color(0.7, 0.8, 0.9),   "crystals": 6,  "fb": "ic_alloy"},
	"gyro":       {"name": "Gyro",         "color": Color(0.5, 0.95, 0.8),  "crystals": 20, "fb": "ic_cell"},
	"flightcore": {"name": "Flight Core",  "color": Color(0.95, 0.8, 0.5),  "crystals": 60, "fb": "ic_core"},
	# THE HERO LINE (HERO-PROGRESSION-PLAN.md section 5, 2026-12-04): hero levels from Lv.5 and hero stars.
	# Luna's icons (icons/mat_suitpatch / mat_servojoint / mat_herocore) are not painted yet: "fb" is a stand-in.
	"suitpatch":  {"name": "Suit Patch",   "color": Color(0.75, 0.82, 0.92), "crystals": 6,  "fb": "ic_pack"},
	"servojoint": {"name": "Servo Joint",  "color": Color(0.55, 0.8, 1.0),   "crystals": 20, "fb": "gear_on"},
	"herocore":   {"name": "Hero Core",    "color": Color(1.0, 0.8, 0.35),   "crystals": 60, "fb": "ui_heart"},
	# keys for the Store's chests (Store 2.0, dev189): drop on boss stages, in Elite and in Horde
	"key_u":      {"name": "Uncommon Keycard", "color": Color(0.35, 0.95, 0.85), "crystals": 40, "fb": "ic_key"},
	"key_e":      {"name": "Epic Keycard",     "color": Color(0.75, 0.55, 1.0),  "crystals": 120, "fb": "ic_key"},
}
const ORDER := ["ess_ion", "ess_scavenger", "ess_frost", "ess_void", "ess_nightmare", "ess_solar",
	"barrel", "lens", "coil", "rotor", "gyro", "flightcore", "suitpatch", "servojoint", "herocore", "key_u", "key_e"]
const LINES := {"weapon": ["barrel", "lens", "coil"], "drone": ["rotor", "gyro", "flightcore"], "hero": ["suitpatch", "servojoint", "herocore"]}

static func is_material(k: String) -> bool:
	return KINDS.has(k)

static func essence_of(element: String) -> String:
	return "ess_" + element if KINDS.has("ess_" + element) else "ess_ion"

# "shards" = hero shards of the hero on duty: not a material, but the Forge can MAKE them (RECIPES "shards")
const SHARDS := "shards"

static func name_of(k: String) -> String:
	if k == SHARDS:
		return "Hero Shards"
	return String(KINDS[k].name) if KINDS.has(k) else k

static func color_of(k: String) -> Color:
	if not KINDS.has(k):
		return Color.WHITE
	if KINDS[k].has("element"):
		return Heroes.element_color(String(KINDS[k].element))
	return KINDS[k].color

# Luna's icon when painted (icons/mat_<id>.png), else the element badge or the parts icon
static func icon(k: String) -> Texture2D:
	if k == SHARDS:
		return UIKit.ic("mat_shard", "ic_shard")
	if not KINDS.has(k):
		return null
	var p := "res://icons/mat_%s.png" % k
	if ResourceLoader.exists(p):
		return load(p)
	return UIKit.ic(String(KINDS[k].fb))

static func read(save: Dictionary) -> Dictionary:
	var m = save.get("materials", {})
	var out := {}
	for k in ORDER:
		out[k] = int(m.get(k, 0)) if typeof(m) == TYPE_DICTIONARY else 0
	return out

static func add(save: Dictionary, k: String, n: int) -> void:
	if not KINDS.has(k) or n == 0:
		return
	var m := read(save)
	m[k] = maxi(0, int(m[k]) + n)
	save["materials"] = m

static func owned_any(save: Dictionary) -> bool:
	for v in read(save).values():
		if int(v) > 0:
			return true
	return false

# ------------------------------------------------------------------ what things cost
# a weapon level from `level` to level + 1 (on top of Parts.need): barrels from Lv.15, lenses
# from Lv.20, a coil and an essence of its element from Lv.25
static func weapon_need(level: int, element: String) -> Dictionary:
	var n := {}
	if level >= 15:
		n["barrel"] = 1 + (level - 15) / 3
	if level >= 20:
		n["lens"] = 1 + (level - 20) / 4
	if level >= 25:
		n["coil"] = 1 + (level - 25) / 5
		n[essence_of(element)] = 1
	return n

# a turret track level past 10: its element's essence, one more every three levels
static func turret_need(track_level: int, element: String) -> Dictionary:
	if track_level < 10:
		return {}
	return {essence_of(element): 1 + (track_level - 10) / 3}

# a drone level from `level`: rotors from Lv.5, gyros from Lv.10, a flight core from Lv.15
static func drone_need(level: int) -> Dictionary:
	var n := {}
	if level >= 5:
		n["rotor"] = 1 + (level - 5) / 3
	if level >= 10:
		n["gyro"] = 1 + (level - 10) / 4
	if level >= 15:
		n["flightcore"] = 1
	return n

# a HERO level from `level` to level + 1 (HERO-PROGRESSION-PLAN.md section 5, 2026-12-04), on top of the
# coins (Heroes.level_cost): coins only to Lv.5, then Suit Patches, Servo Joints from Lv.25, Hero Cores from
# Lv.45. To Lv.40: 45 Patches and 25 Servos; to Lv.100: 45 Patches, 95 Servos, 125 Cores.
static func hero_need(level: int) -> Dictionary:
	if level < 5:
		return {}
	if level < 10:
		return {"suitpatch": 1}
	if level < 25:
		return {"suitpatch": 2}
	if level < 30:
		return {"suitpatch": 2, "servojoint": 1}
	if level < 40:
		return {"servojoint": 2}
	if level < 45:
		return {"servojoint": 3}
	if level < 50:
		return {"servojoint": 3, "herocore": 1}
	if level < 60:
		return {"herocore": 2}
	if level < 80:
		return {"servojoint": 2, "herocore": 2}
	return {"herocore": 3}

# a hero's next tier (2 or 3): essences of his element on top of the shards
static func tier_need(element: String, next_tier: int) -> Dictionary:
	return {essence_of(element): 2 if next_tier <= 2 else 5}

# ------------------------------------------------------------------ the Workshop CRAFT tab
# "pick" = the player picks the element of the essence made
const RECIPES := [
	{"id": "barrel", "name": "Scrap Barrel", "makes": {"barrel": 1}, "needs": {"alloy": 10}, "coins": 200,
		"desc": "For weapon levels from Lv.15. Made from spare Alloy."},
	{"id": "lens", "name": "Focus Lens", "makes": {"lens": 1}, "needs": {"barrel": 3}, "coins": 400,
		"desc": "For weapon levels from Lv.20. Three Scrap Barrels make one."},
	{"id": "coil", "name": "Prime Coil", "makes": {"coil": 1}, "needs": {"lens": 3, "core": 1}, "coins": 800,
		"desc": "For weapon levels from Lv.25."},
	{"id": "rotor", "name": "Rotor", "makes": {"rotor": 1}, "needs": {"alloy": 10}, "coins": 200,
		"desc": "For drone levels from Lv.5. Made from spare Alloy."},
	{"id": "gyro", "name": "Gyro", "makes": {"gyro": 1}, "needs": {"rotor": 3}, "coins": 400,
		"desc": "For drone levels from Lv.10. Three Rotors make one."},
	{"id": "flightcore", "name": "Flight Core", "makes": {"flightcore": 1}, "needs": {"gyro": 3, "core": 1}, "coins": 800,
		"desc": "For drone levels from Lv.15 and drone stars."},
	# the hero line's upper tiers (plan section 5: no daily limit, they use parts you earned; the Suit Patch
	# from Alloy, with its daily limit, comes with the other tier-1 recipes in build step 3)
	{"id": "servojoint", "name": "Servo Joint", "makes": {"servojoint": 1}, "needs": {"suitpatch": 3}, "coins": 400,
		"desc": "For hero levels from Lv.25. Three Suit Patches make one."},
	{"id": "herocore", "name": "Hero Core", "makes": {"herocore": 1}, "needs": {"servojoint": 3, "core": 1}, "coins": 800,
		"desc": "For hero levels from Lv.45 and hero stars."},
	{"id": "key_e", "name": "Epic Keycard", "makes": {"key_e": 1}, "needs": {"key_u": 5}, "coins": 1500,   # (was 3 and 500: Epic Pods are worked for, REVIEW-pods.md)
		"desc": "Five Uncommon Keycards become an Epic Keycard for the Epic Pod."},
	{"id": "essence", "name": "Essence", "makes": {"ess_ion": 1}, "needs": {"cell": 10, "core": 2}, "coins": 1000, "pick": true,
		"desc": "Essence of the element you pick. Ranking up a hero takes essence of his own element."},
	# THE SINK FOR THE PILES (2026-12-01, REVIEW-economy.md): Alloy and Cells piled up by the thousand with
	# nothing to spend them on, while hero shards are what the long game waits for. The shards go to the hero on duty.
	{"id": "shards", "name": "Hero Shards", "makes": {"shards": 5}, "needs": {"alloy": 300, "cell": 30}, "coins": 6000,
		"desc": "Spare Alloy and Cells become five shards for the hero on duty."},
]

static func recipe(id: String) -> Dictionary:
	for r in RECIPES:
		if String(r.id) == id:
			return r
	return {}

# what recipe `r` makes, for element `el` when it is an essence pick
static func makes(r: Dictionary, el: String = "ion") -> Dictionary:
	if r.get("pick", false):
		return {essence_of(el): int(r.makes.values()[0])}
	return r.makes

static func can_craft(save: Dictionary, r: Dictionary) -> bool:
	if DevTools.on:
		return true
	return int(save.get("coins", 0)) >= int(r.get("coins", 0)) and Parts.has_all(Parts.read(save), r.needs)

# Craft one. Changes `save` in place; returns "" on success or why it failed.
static func craft(save: Dictionary, r: Dictionary, el: String = "ion") -> String:
	if r.is_empty():
		return "No such recipe"
	var why := Parts.pay(save, int(r.get("coins", 0)), r.needs, false)
	if why != "":
		return why
	for k in makes(r, el):
		if String(k) == SHARDS:   # hero shards: to the hero on duty
			var hh := Heroes.read(save)
			Heroes.add_shards(hh, Heroes.selected(hh), int(makes(r, el)[k]))
			save["hero"] = Heroes.write(hh)
		else:
			add(save, k, int(makes(r, el)[k]))
	return ""

# The Forge page (forge.gd) makes several at once. Both helpers only ask craft() itself, on a copy.
# How many of `r` this save can pay for, up to `cap`.
static func craft_max(save: Dictionary, r: Dictionary, el: String = "ion", cap: int = 99) -> int:
	if r.is_empty():
		return 0
	var copy: Dictionary = save.duplicate(true)
	var n := 0
	while n < cap and craft(copy, r, el) == "":
		n += 1
	return n

# Craft `times` of `r`: all of them or none. Changes `save` in place; returns "" or why not.
static func craft_many(save: Dictionary, r: Dictionary, el: String, times: int) -> String:
	if times <= 0:
		return "Nothing to make"
	var copy: Dictionary = save.duplicate(true)
	for i in times:
		var why := craft(copy, r, el)
		if why != "":
			return why
	for i in times:
		craft(save, r, el)
	return ""

# ------------------------------------------------------------------ drops
# what a won stage pays: a boss stage (every 5th) or an Elite win drops the essence of the
# element that planet is weak to (so you farm an essence where its hero shines); Elite and
# the later planets trickle the two lines
# THE LONGER GAME (2026-12-01, REVIEW-economy.md):
#   `first`   an Elite boss stage pays its EPIC Keycard the first time it is cleared and an Uncommon one
#             on replays (an Epic one every win was up to 690 crystals a day, five times everything else)
#   `duty_el` the element of the hero on duty: every boss-stage win also pays ONE essence of HIS element,
#             so the essence his Ascend asks for arrives by a path every player meets (Rook's Energy Sparks
#             dropped only on the last planet: a player who never found Trials or the Forge waited for good)
const ELITE_KEY_CHANCE := 0.15   # an Elite win off a boss stage: an Uncommon Keycard now and then (was 0.3)
static func stage_drop(stage: int, elite: bool, rng: RandomNumberGenerator, first: bool = true, duty_el: String = "") -> Dictionary:
	var out := {}
	var ess := essence_of(String(Heroes.family(stage).weak))
	if stage % 5 == 0:
		out[ess] = 1 + (1 if elite else 0)
		# KEYCARDS ARE EARNED ONCE (REVIEW-pods.md, 2026-12-01): a boss stage pays its Keycard on the FIRST clear
		# only (a replay paid an Uncommon one every win: 48 a day for power alone). The planet's big boss
		# (every 10th stage) and every Elite boss stage pay an EPIC one, a mini-boss stage an Uncommon one.
		if first:
			out["key_e" if (elite or stage % 10 == 0) else "key_u"] = 1
		if duty_el != "" and KINDS.has("ess_" + duty_el):
			out["ess_" + duty_el] = int(out.get("ess_" + duty_el, 0)) + 1
	elif elite and rng.randf() < 0.35:
		out[ess] = 1
	elif elite and rng.randf() < ELITE_KEY_CHANCE:
		out["key_u"] = 1
	if stage >= 11 and rng.randf() < (0.25 if elite else 0.12):
		out["barrel"] = 1
	if stage >= 16 and rng.randf() < (0.25 if elite else 0.12):
		out["rotor"] = 1
	# THE HERO LINE (HERO-PROGRESSION-PLAN.md section 9, 2026-12-04; first numbers, balance later): a Suit Patch
	# for about every other win from stage 3, a sure one and a Servo Joint on a boss stage; Elite pays twice that.
	# (Rolled last, so the draws above keep their old sequence.)
	if stage >= HERO_PARTS_FROM:
		var mult := 2 if elite else 1
		if stage % 5 == 0:
			out["suitpatch"] = mult
			out["servojoint"] = mult
		elif rng.randf() < PATCH_CHANCE:
			out["suitpatch"] = mult
	return out

const HERO_PARTS_FROM := 3      # the stage from which wins pay Suit Patches
const PATCH_CHANCE := 0.45      # a win off a boss stage: a Suit Patch this often

# Horde: a barrel and a rotor for every 10 waves survived
static func horde_drop(waves: int) -> Dictionary:
	return {"barrel": waves / 10, "rotor": waves / 10, "key_u": waves / 10} if waves >= 10 else {}
