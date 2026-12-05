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
	# Luna's icons: icons/mat_suitpatch / mat_servojoint / mat_herocore (tools/cut_icons_hero.gd, 2026-12-04); "fb" only if one is missing.
	"suitpatch":  {"name": "Suit Patch",   "color": Color(0.75, 0.82, 0.92), "crystals": 6,  "fb": "ic_pack"},
	"servojoint": {"name": "Servo Joint",  "color": Color(0.55, 0.8, 1.0),   "crystals": 20, "fb": "gear_on"},
	"herocore":   {"name": "Hero Core",    "color": Color(1.0, 0.8, 0.35),   "crystals": 60, "fb": "ui_heart"},
	# keys for the Store's chests (Store 2.0, dev189): drop on boss stages, in Elite and in Horde
	"key_u":      {"name": "Uncommon Keycard", "color": Color(0.35, 0.95, 0.85), "crystals": 40, "fb": "ic_key"},
	"key_e":      {"name": "Epic Keycard",     "color": Color(0.75, 0.55, 1.0),  "crystals": 120, "fb": "ic_key"},
	# RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8, build step 5; beacons.gd): only ever hero shards. Luna's icon
	# (icons/beacon_recruit.png, brief 2) is not painted yet: Materials.icon reads it first, "fb" is a stand-in.
	"beacon":     {"name": "Recruit Beacon", "color": Color(0.55, 0.85, 1.0), "crystals": 50, "fb": "ic_token", "pic": "beacon_recruit"},
	"beacon_e":   {"name": "Recruit Beacon (Epic)", "color": Color(0.71, 0.55, 1.0), "crystals": 250, "fb": "ic_token", "pic": "beacon_recruit"},
	"beacon_l":   {"name": "Recruit Beacon (Legendary)", "color": Color(1.0, 0.8, 0.3), "crystals": 500, "fb": "ic_token", "pic": "beacon_recruit"},
	# THE STELLAR BEACON (beacons.gd STELLAR, 2026-12-05): better odds, its own luck counter. Luna's gold-violet tower
	"stellar":    {"name": "Stellar Beacon", "color": Color(0.92, 0.72, 1.0), "crystals": 120, "fb": "ic_token", "pic": "stellar_beacon"},
	# LOOK SHARDS (skins.gd, the look ladder, 2026-12-05): earned in play, they buy a chosen look at a fixed price. Not
	# sold, no crystal worth (0: no price lists them). Icon: Luna's icons/look_shard.png ("pic", in since 2026-12-05;
	# the orange star token "fb" only if it goes missing).
	"look_shard": {"name": "Look Shards", "color": Color(1.0, 0.55, 0.85), "crystals": 0, "fb": "mat_token", "pic": "look_shard"},
}
const ORDER := ["ess_ion", "ess_scavenger", "ess_frost", "ess_void", "ess_nightmare", "ess_solar",
	"barrel", "lens", "coil", "rotor", "gyro", "flightcore", "suitpatch", "servojoint", "herocore", "key_u", "key_e", "beacon", "beacon_e", "beacon_l", "stellar", "look_shard"]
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
	if KINDS[k].has("pic") and ResourceLoader.exists("res://icons/%s.png" % String(KINDS[k].pic)):   # (a beacon: Luna's one picture for all three)
		return load("res://icons/%s.png" % String(KINDS[k].pic))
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
# PARTS START EARLY (HERO-PROGRESSION-PLAN.md section 5, build step 3, 2026-12-04; first numbers, balance later):
# every line asks one tier-1 part a level from Lv.5, then ramps. Alloy, Cells and Cores LEFT weapon and drone
# prices (they stay with buildings and the Lab), so weapon_need and drone_need are the WHOLE parts price of a
# level now: never add Parts.need to them. (Until 2026-12-04: Parts.need + barrels from Lv.15, lenses from Lv.20.)
# a weapon level from `level` to level + 1: Scrap Barrels from Lv.5, a Focus Lens joins at Lv.15, Lenses only
# from Lv.20, a Prime Coil and an essence of its element from Lv.25. To Lv.18: 23 Barrels, 3 Lenses; to Lv.30:
# 27 Barrels, 25 Lenses, 5 Coils.
static func weapon_need(level: int, element: String) -> Dictionary:
	if level < 5:
		return {}
	if level < 8:
		return {"barrel": 1}
	if level < 15:
		return {"barrel": 2}
	if level < 20:
		return {"barrel": 2, "lens": 1}
	if level < 25:
		return {"lens": 2}
	return {"lens": 2, "coil": 1, essence_of(element): 1}

# the weapon line's share of a level's price UNTIL 2026-12-04 (dev462 and before; Parts.need came on top): what an
# old save PAID, so a weapon reset gives that back (Arsenal.old_need / "wpn_paid"). Never a price of today.
static func weapon_need_old(level: int, element: String) -> Dictionary:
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

# a drone level from `level` (its whole parts price, see above): Rotors from Lv.5, a Gyro joins at Lv.10,
# Gyros and a Flight Core from Lv.15. All 20 levels: 17 Rotors, 15 Gyros, 5 Flight Cores.
static func drone_need(level: int) -> Dictionary:
	if level < 5:
		return {}
	if level < 8:
		return {"rotor": 1}
	if level < 10:
		return {"rotor": 2}
	if level < 15:
		return {"rotor": 2, "gyro": 1}
	return {"gyro": 2, "flightcore": 1}

# THE WELCOME STOCK OF THE OTHER LINES (plan section 12): a save brought over ("hp_convert") gets, once
# ("hp_stock2"), the tier-1 parts of the next WELCOME_LEVELS levels of its highest weapon, its drone and its
# highest building (Scrap Barrels, Rotors, Alloy), so the earlier prices do not stop it the day it arrives.
const WELCOME_LEVELS := 5
static func welcome_lines(save: Dictionary) -> Dictionary:
	if int(save.get("hp_stock2", 0)) > 0:
		return {}
	var give := {}
	var wlv := 0
	var a := Arsenal.read(save)
	for hid in a:
		var lv = a[hid].get("levels", {}) if typeof(a[hid]) == TYPE_DICTIONARY else {}
		if typeof(lv) == TYPE_DICTIONARY:
			for c in lv:
				wlv = maxi(wlv, int(lv[c]))
	var dlv := int(DroneData.read(save).level)
	var blv := 0
	var b := Base.read(save)
	for id in b.levels:
		blv = maxi(blv, int(b.levels[id]))
	for l in range(maxi(wlv, 1), mini(maxi(wlv, 1) + WELCOME_LEVELS, GearData.MAX_LEVEL)):
		give["barrel"] = int(give.get("barrel", 0)) + int(weapon_need(l, "ion").get("barrel", 0))
	for l in range(dlv, mini(dlv + WELCOME_LEVELS, DroneData.MAX_LEVEL)):
		give["rotor"] = int(give.get("rotor", 0)) + int(drone_need(l).get("rotor", 0))
	if blv > 0:
		for l in range(blv, mini(blv + WELCOME_LEVELS, Base.MAX_LEVEL)):
			give["alloy"] = int(give.get("alloy", 0)) + int(Base.level_parts(l).get("alloy", 0))
	for k in give.keys():
		if int(give[k]) <= 0:
			give.erase(k)
		else:
			Parts.add(save, String(k), int(give[k]))
	save["hp_stock2"] = 1
	return give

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
	# THE TIER-1 RECIPES HAVE A DAILY LIMIT ("daily", plan section 5, build step 3): Alloy comes by the thousand, so
	# without one the Forge would be a way around every line. At most 25 tier-1 parts a day; the upper tiers use
	# parts you earned, so they have none. (The Forge's "Hero Shards" recipe went with step 3: shards are found
	# in Recruit Beacons now. Shards already made stay.)
	{"id": "barrel", "name": "Scrap Barrel", "makes": {"barrel": 1}, "needs": {"alloy": 10}, "coins": 200, "daily": 10,
		"desc": "For weapon levels from Lv.5. 10 a day."},
	{"id": "lens", "name": "Focus Lens", "makes": {"lens": 1}, "needs": {"barrel": 3}, "coins": 400,
		"desc": "For weapon levels from Lv.15. Three Scrap Barrels make one."},
	{"id": "coil", "name": "Prime Coil", "makes": {"coil": 1}, "needs": {"lens": 3, "core": 1}, "coins": 800,
		"desc": "For weapon levels from Lv.25."},
	{"id": "rotor", "name": "Rotor", "makes": {"rotor": 1}, "needs": {"alloy": 10}, "coins": 200, "daily": 10,
		"desc": "For drone levels from Lv.5. 10 a day."},
	{"id": "gyro", "name": "Gyro", "makes": {"gyro": 1}, "needs": {"rotor": 3}, "coins": 400,
		"desc": "For drone levels from Lv.10. Three Rotors make one."},
	{"id": "flightcore", "name": "Flight Core", "makes": {"flightcore": 1}, "needs": {"gyro": 3, "core": 1}, "coins": 800,
		"desc": "For drone levels from Lv.15 and drone stars."},
	{"id": "suitpatch", "name": "Suit Patch", "makes": {"suitpatch": 1}, "needs": {"alloy": 10}, "coins": 200, "daily": 5,
		"desc": "For hero levels from Lv.5. 5 a day."},
	{"id": "servojoint", "name": "Servo Joint", "makes": {"servojoint": 1}, "needs": {"suitpatch": 3}, "coins": 400,
		"desc": "For hero levels from Lv.25. Three Suit Patches make one."},
	{"id": "herocore", "name": "Hero Core", "makes": {"herocore": 1}, "needs": {"servojoint": 3, "core": 1}, "coins": 800,
		"desc": "For hero levels from Lv.45 and hero stars."},
	{"id": "key_e", "name": "Epic Keycard", "makes": {"key_e": 1}, "needs": {"key_u": 5}, "coins": 1500,   # (was 3 and 500: Epic Pods are worked for, REVIEW-pods.md)
		"desc": "Five Uncommon Keycards become an Epic Keycard for the Epic Pod."},
	{"id": "essence", "name": "Essence", "makes": {"ess_ion": 1}, "needs": {"cell": 10, "core": 2}, "coins": 1000, "pick": true,
		"desc": "Essence of the element you pick. Ranking up a hero takes essence of his own element."},
]

# how many more of `r` the Forge makes today (-1 = no daily limit). Save: "forge_daily": {"day": n, id: made}.
static func daily_left(save: Dictionary, r: Dictionary) -> int:
	if not r.has("daily"):
		return -1
	if DevTools.on:
		return int(r.daily)   # (dev mode: no limit; craft does not count)
	var fd = save.get("forge_daily", {})
	var made := 0
	if typeof(fd) == TYPE_DICTIONARY and int(fd.get("day", -1)) >= Progress.today():   # (">=": a clock set back is not a new day)
		made = int(fd.get(String(r.id), 0))
	return maxi(0, int(r.daily) - made)

static func _count_daily(save: Dictionary, r: Dictionary, n: int) -> void:
	if not r.has("daily") or DevTools.on:
		return
	var fd = save.get("forge_daily", {})
	if typeof(fd) != TYPE_DICTIONARY or int(fd.get("day", -1)) < Progress.today():
		fd = {"day": Progress.today()}
	fd[String(r.id)] = int(fd.get(String(r.id), 0)) + n
	save["forge_daily"] = fd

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
	return daily_left(save, r) != 0 and int(save.get("coins", 0)) >= int(r.get("coins", 0)) and Parts.has_all(Parts.read(save), r.needs)

# Craft one. Changes `save` in place; returns "" on success or why it failed.
static func craft(save: Dictionary, r: Dictionary, el: String = "ion") -> String:
	if r.is_empty():
		return "No such recipe"
	if daily_left(save, r) == 0:
		return "Back tomorrow"
	var why := Parts.pay(save, int(r.get("coins", 0)), r.needs, false)
	if why != "":
		return why
	_count_daily(save, r, 1)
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
	# EACH LINE'S FIRST PARTS DROP BEFORE THEY ARE NEEDED (second review, 2026-12-04): Lv.5 of a weapon asks a Scrap
	# Barrel and of the drone a Rotor (weapon_need / drone_need), but they dropped only from stage 11 / 16 and the
	# Forge opens at 11, so a new player's weapon sat at Lv.5 '0/1 Scrap Barrel' for about eight stages. Now Barrels
	# drop from stage 3 and Rotors from the drone's stage at about the Suit Patch rate (a sure one on a boss stage)
	# until the old rolls above take over; Rook's first Patches come with the first clears of stages 1 and 2.
	# (Rolled after everything above, so those draws keep their old sequence. First numbers, balance later.)
	var mult2 := 2 if elite else 1
	if first and stage < HERO_PARTS_FROM:
		out["suitpatch"] = 1
	if stage >= EARLY_BARREL_FROM and stage < 11:
		if stage % 5 == 0 or rng.randf() < EARLY_PART_CHANCE:
			out["barrel"] = int(out.get("barrel", 0)) + mult2
	if stage >= EARLY_ROTOR_FROM and stage < 16:
		if stage % 5 == 0 or rng.randf() < EARLY_PART_CHANCE:
			out["rotor"] = int(out.get("rotor", 0)) + mult2
	return out

const HERO_PARTS_FROM := 3      # the stage from which wins pay Suit Patches
const PATCH_CHANCE := 0.45      # a win off a boss stage: a Suit Patch this often
const EARLY_BARREL_FROM := 3    # Scrap Barrels from here (weapon Lv.5 asks one) until the stage-11 roll takes over
const EARLY_ROTOR_FROM := 6     # Rotors from here (the drone opens at pilot Lv.8, about stage 9: Unlocks.DRONE_STAGE_GUESS)
const EARLY_PART_CHANCE := 0.45 # a win off a boss stage in those early spans: one this often

# Horde: a barrel and a rotor for every 10 waves survived
static func horde_drop(waves: int) -> Dictionary:
	return {"barrel": waves / 10, "rotor": waves / 10, "key_u": waves / 10} if waves >= 10 else {}
