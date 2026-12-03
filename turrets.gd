class_name Turrets
extends RefCounted
# The base turrets of before dev346 (they became the base's buildings, base.gd) and the PILOT LEVEL.
# What is left here: the pilot level from pilot XP (read everywhere), the first-clear XP bonus,
# reading an old save's turrets (the loadout slot, what was owned, and their tracks, which Base pays
# back in coins), and the mount rule Gear still asks. The turrets' fight numbers, stars, prices and
# buying were cut on 2026-12-02 (nothing called them; REVIEW-materials.md).
#
# Save: user://skybound_save.json "turrets" = {"loadout": [4 ids or ""], "levels": {id: level}}

const MOUNTS := 4
const DEFAULT_LOADOUT := ["sentry", "", "", ""]
# The base's four mounts open as you clear stages (Rudy, 2026-11-03): no turret until
# stage 5 is beaten, so the first stages are played with the pilot alone. Pilot level
# decides WHICH turrets you own (TURRETS.unlock); cleared stages decide HOW MANY stand
# on the base. Mount i opens once stage MOUNT_OPENS_AFTER[i] is cleared.
const MOUNT_OPENS_AFTER := [5, 15, 25, 40]

# art = file prefix in turrets/ (<art>_idle.png; the Sentry also has _head and _base).
# ready = the battle mechanic exists; the others show in Gear as "in development".
# unlock = the pilot level that USED to gate it (old saves keep what that level had unlocked).
# Since dev172 turrets are BOUGHT like heroes: "grade" (stars), "cost" (coins + parts) or
# "crystals", a few with a "stage" to clear first; "element" (Heroes.ELEMENTS: the same weak /
# resist table by planet) and "role" (the job, two words). strong = enemy traits it does +50%
# against, on top, for when the enemy families arrive.
const TURRETS := {
	"sentry":  {"name": "Sentry",         "art": "sentry",  "rarity": "common",    "unlock": 5, "ready": true,
		"element": "ion", "role": "Striker", "role_text": "steady single-target fire", "grade": 1, "cost": {}, "crystals": 0,
		"strong": [], "glow": Color(0.2, 0.85, 1.0),
		"damage": 1.0, "every": 0.55, "range": 520.0,
		"desc": "Twin cannons, steady fire"},
	"lance":   {"name": "Lance Pylon",    "art": "lance",   "rarity": "rare",      "unlock": 8, "ready": true,
		"element": "solar", "role": "Breaker", "role_text": "bosses and armour", "grade": 2, "cost": {"coins": 3000, "alloy": 15}, "crystals": 80,
		"strong": ["armoured", "boss"], "glow": Color(0.75, 0.9, 1.0),
		"damage": 3.0, "every": 2.2, "width": 26.0,
		"desc": "Charged beam up its whole column"},
	"storm":   {"name": "Storm Spire",    "art": "storm",   "rarity": "epic",      "unlock": 11, "ready": true,
		"element": "scavenger", "role": "Chain", "role_text": "crowds", "grade": 3, "cost": {"coins": 9000, "alloy": 20, "cell": 6}, "crystals": 200,
		"strong": ["swarm", "shielded"], "glow": Color(0.6, 0.55, 1.0),
		"damage": 1.1, "every": 1.5, "chain": 3, "cloud_r": 125.0, "cloud_h": 300.0,
		"desc": "Lightning chains between enemies"},
	"gravity": {"name": "Gravity Anchor", "art": "gravity", "rarity": "epic",      "unlock": 14, "ready": true,
		"element": "void", "role": "Control", "role_text": "groups enemies, then crushes", "grade": 3, "cost": {"coins": 12000, "cell": 10, "core": 1}, "crystals": 260, "stage": 15,
		"strong": ["swarm", "fast"], "glow": Color(0.71, 0.55, 1.0),
		"damage": 2.8, "every": 2.8, "pull": 2.0, "radius": 115.0, "crush_r": 85.0, "height": 230.0,
		"desc": "Pulls enemies together, then crushes"},
	"swarm":   {"name": "Swarm Hive",     "art": "swarm",   "rarity": "rare",      "unlock": 18, "ready": true,
		"element": "nightmare", "role": "Swarm", "role_text": "many small targets", "grade": 2, "cost": {"coins": 4000, "alloy": 20}, "crystals": 100,
		"strong": ["fast", "high"], "glow": Color(0.2, 0.85, 1.0),
		"damage": 0.5, "every": 3.0, "count": 4, "life": 4.0, "speed": 230.0,
		"desc": "Homing micro-drones"},
	"prism":   {"name": "Prism Tower",    "art": "prism",   "rarity": "legendary", "unlock": 22, "ready": true,
		"element": "frost", "role": "Support", "role_text": "slows what it hits", "grade": 4, "cost": {"coins": 25000, "cell": 16, "core": 4}, "crystals": 500, "stage": 25,
		"strong": ["wide"], "glow": Color(1.0, 0.85, 0.6),
		"damage": 0.7, "every": 2.6, "beams": 5, "spread": 1.0, "split_h": 300.0,
		"desc": "One shot splits into a fan of beams"},
	# round 2 (dev196, Luna's turrets round 2): a SECOND turret per element with a different
	# job, so the choice is a play style and never "the one Ice turret" (Rudy). "unlock" 99 =
	# an old save never gets them free; they are bought like the others.
	"repair":  {"name": "Repair Node",    "art": "repair",  "rarity": "rare",      "unlock": 99, "ready": true,
		"element": "ion", "role": "Support", "role_text": "mends the shield", "grade": 2, "cost": {"coins": 3500, "alloy": 15}, "crystals": 90, "stage": 10,
		"strong": [], "glow": Color(0.2, 0.85, 1.0),
		"damage": 0.0, "heal": 2.5, "every": 3.0,
		"desc": "Mends the base shield while it stands"},
	"tesla":   {"name": "Tesla Coil",     "art": "tesla",   "rarity": "rare",      "unlock": 99, "ready": true,
		"element": "scavenger", "role": "Striker", "role_text": "fast zaps up close", "grade": 2, "cost": {"coins": 4500, "alloy": 20}, "crystals": 110, "stage": 10,
		"strong": ["shielded"], "glow": Color(0.6, 1.0, 0.4),
		"damage": 0.7, "every": 0.4, "range": 260.0,
		"desc": "Fast zaps at the nearest enemy, short reach"},
	"cryo":    {"name": "Cryo Lens",      "art": "cryo",    "rarity": "epic",      "unlock": 99, "ready": true,
		"element": "frost", "role": "Control", "role_text": "a cone of cold slows", "grade": 3, "cost": {"coins": 10000, "cell": 8}, "crystals": 220, "stage": 20,
		"strong": ["fast"], "glow": Color(0.6, 0.9, 1.0),
		"damage": 0.35, "every": 0.5, "reach": 330.0, "cone": 0.55, "slow": 0.5,
		"desc": "A cone of cold slows every enemy in it"},
	"mines":   {"name": "Mine Layer",     "art": "mines",   "rarity": "epic",      "unlock": 99, "ready": true,
		"element": "void", "role": "Breaker", "role_text": "bosses and armour", "grade": 3, "cost": {"coins": 14000, "cell": 12, "core": 2}, "crystals": 300, "stage": 30,
		"strong": ["armoured", "boss"], "glow": Color(0.71, 0.55, 1.0),
		"damage": 7.0, "every": 4.0, "blast": 70.0, "mines": 3,
		"desc": "Floating mines burst on the biggest enemy"},
	"beacon":  {"name": "Dread Beacon",   "art": "beacon",  "rarity": "epic",      "unlock": 99, "ready": true,
		"element": "nightmare", "role": "Support", "role_text": "marks enemies, hero ATK +10%", "grade": 3, "cost": {"coins": 15000, "cell": 12, "core": 2, "ess_nightmare": 2}, "crystals": 320, "stage": 35,
		"strong": [], "glow": Color(1.0, 0.3, 0.3),
		"damage": 0.0, "every": 2.5, "range": 420.0, "mark": 3.0, "atk": 0.10,
		"desc": "Marks an enemy for critical hits; hero ATK +10%"},
	"flak":    {"name": "Flak Battery",   "art": "flak",    "rarity": "rare",      "unlock": 99, "ready": true,
		"element": "solar", "role": "Swarm", "role_text": "airbursts shred crowds", "grade": 2, "cost": {"coins": 5000, "alloy": 25}, "crystals": 120, "stage": 15,
		"strong": ["swarm", "wide"], "glow": Color(1.0, 0.7, 0.3),
		"damage": 1.3, "every": 1.4, "range": 520.0, "blast": 75.0,
		"desc": "Shells burst in the air over the thickest crowd"},
}

# stage_unlocked = the save's highest playable stage (last cleared stage + 1).
static func mount_open(i: int, stage_unlocked: int) -> bool:
	return stage_unlocked > int(MOUNT_OPENS_AFTER[i]) or DevTools.on

# Pilot level from total pilot XP (Rudy, 2026-11-03): levels 2-5 come fast, so a
# player who clears stage 5 is about level 5 just as the first mount opens and the
# Sentry unlocks. After that each level needs 500, 650, 800, ... more XP, and
# missions (quests) are meant to make up the difference. Home and Gear use this too.
# NO CAP AT 60 ANY MORE (2026-12-02, REVIEW-materials.md): the level stopped at 60 while the XP kept
# coming (a 20-minute player is 60 on day 19 of a 7-week campaign), so Home showed "60,000 / 8,750 XP
# to level 61" for good. Past 60 the level simply goes on climbing on the same curve: a veteran's
# number, nothing more. Every door (hero stars 55, Star Chart 40, rank trials, the drone) is at 60
# or below, so nothing new opens and the pace does not move. PILOT_MAX only guards the arithmetic.
const LEVEL_XP_EARLY := [0, 150, 330, 560, 850]   # total XP to reach levels 1..5
const PILOT_MAX := 999

static func xp_for_level(level: int) -> int:
	if level <= LEVEL_XP_EARLY.size():
		return LEVEL_XP_EARLY[maxi(level, 1) - 1]
	var m := level - LEVEL_XP_EARLY.size()   # levels past 5: 500 + 150 (l - 6) each, summed
	return int(LEVEL_XP_EARLY[-1]) + 500 * m + 75 * m * (m - 1)

static func pilot_level(pilot_xp: int) -> int:
	if pilot_xp < int(LEVEL_XP_EARLY[-1]):
		var lv := 1
		while lv < LEVEL_XP_EARLY.size() and pilot_xp >= int(LEVEL_XP_EARLY[lv]):
			lv += 1
		return lv
	# solve 75 m^2 + 425 m <= xp - 850 for the levels past 5, then make sure of it either way
	var m := int(floor((-425.0 + sqrt(425.0 * 425.0 + 300.0 * float(pilot_xp - int(LEVEL_XP_EARLY[-1])))) / 150.0))
	var level := clampi(LEVEL_XP_EARLY.size() + maxi(m, 0), LEVEL_XP_EARLY.size(), PILOT_MAX)
	while level < PILOT_MAX and pilot_xp >= xp_for_level(level + 1):
		level += 1
	while level > LEVEL_XP_EARLY.size() and pilot_xp < xp_for_level(level):
		level -= 1
	return level

# Pilot XP for one run: what you destroyed (score / 50), plus a bonus the first time a
# stage is cleared (80 for stage 1, +20 per stage).
static func first_clear_bonus(stage: int) -> int:
	return 60 + 20 * stage

# Loadout and levels from a save dictionary, cleaned up.
static func read(save: Dictionary) -> Dictionary:
	var t: Dictionary = save.get("turrets", {}) if typeof(save.get("turrets", {})) == TYPE_DICTIONARY else {}
	var loadout: Array = DEFAULT_LOADOUT.duplicate()
	var saved = t.get("loadout", null)
	if typeof(saved) == TYPE_ARRAY:
		for i in mini(MOUNTS, saved.size()):
			var id := String(saved[i])
			# each turret stands on one mount at most
			loadout[i] = id if TURRETS.has(id) and TURRETS[id].ready and not loadout.slice(0, i).has(id) else ""
	# upgrade tracks {id: {atk, rate, range}}; an old save's single level becomes its ATK
	var tracks := {}
	var lv = t.get("levels", {})
	if typeof(lv) == TYPE_DICTIONARY:
		for id in lv:
			if TURRETS.has(id):
				tracks[id] = {"atk": clampi(int(lv[id]), 1, MAX_TRACK), "rate": 1, "range": 1}
	var tr = t.get("tracks", {})
	if typeof(tr) == TYPE_DICTIONARY:
		for id in tr:
			if TURRETS.has(id) and typeof(tr[id]) == TYPE_DICTIONARY:
				var one := {}
				for k in TRACKS:
					one[k] = clampi(int(tr[id].get(k, 1)), 1, MAX_TRACK)
				tracks[id] = one
	var levels := {}
	for id in tracks:
		levels[id] = level_of(tracks[id])
	# owned turrets (dev172): bought; a save from before keeps what its pilot level had unlocked
	var owned: Array = ["sentry"]
	var ow = t.get("owned", null)
	if typeof(ow) == TYPE_ARRAY:
		for id in ow:
			if TURRETS.has(String(id)) and not owned.has(String(id)):
				owned.append(String(id))
	else:
		var plevel := pilot_level(int(save.get("pilot_xp", 0)))
		for id in TURRETS:
			if plevel >= int(TURRETS[id].unlock) and not owned.has(id):
				owned.append(id)
	# stars (Gates, DESIGN-stars.md): {id: 1-10}
	var stars := {}
	var sv = t.get("stars", {})
	if typeof(sv) == TYPE_DICTIONARY:
		for id in sv:
			if TURRETS.has(id):
				stars[id] = Gates.clamp_star(int(sv[id]))
	return {"loadout": loadout, "levels": levels, "tracks": tracks, "owned": owned, "stars": stars}

# ---- upgrade tracks (Rudy, dev128): ATK, Rate and Range, each bought separately. Base.gd still
# reads an old save's tracks to pay their coins back (the turrets became buildings, dev346).
const TRACKS := ["atk", "rate", "range"]
const MAX_TRACK := 40

static func one_tracks(tracks: Dictionary, id: String) -> Dictionary:
	return tracks.get(id, {"atk": 1, "rate": 1, "range": 1})

static func level_of(tr: Dictionary) -> int:
	return int(tr.get("atk", 1)) + int(tr.get("rate", 1)) + int(tr.get("range", 1)) - 2

# coins one track cost from `level` to level + 1 (the pay-back above)
static func track_cost(level: int) -> int:
	return 60 * level

static func owned(t: Dictionary, id: String) -> bool:
	return id == "sentry" or Array(t.get("owned", [])).has(id) or DevTools.on

# no stage gates (Rudy, 2026-11-06); the "stage" keys are kept but unused
static func gate(_id: String) -> int:
	return 0
