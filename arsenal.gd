class_name Arsenal
extends RefCounted
# ONE WEAPON PER HERO (Rudy, 2026-11-30). Every hero carries the ONE weapon he was designed with; there
# is no switching between a pistol, twins, a rifle and a cannon any more. What grows is the weapon
# itself: its level, its three evolutions (WeaponSteps: Lv.6 / 14 / 30 by decision 10.g, 10 Dec 2026; they were 10 / 20 / 30), its chips, its mastery.
# - UNDERNEATH the weapon still has a CLASS (sidearm / twin / main / heavy): the class decides the
#   shot's shape, its level steps, its chip pace and its mastery key ("<hero>:<class>"), so the fight
#   and old saves keep working. A hero only ever has the one class in SETS.
# - It levels as far as its hero's rarity step allows (CAPS: Common 10 .. Legendary and up 30).
# - The SPECIALTY weapon (SPECIALS) opens when the hero reaches the Legendary step (SPECIAL_STAR).
# save "arsenal" = {hero: {"equipped": class, "owned": [class], "levels": {class: n}}}, "one_weapon": true
# An older save had up to four weapons a hero: to_one() folds them into the one, once (see there).
#
# The rest of the game still reads GearData.read(save): its "Weapon" slot, levels and rarity are a
# VIEW of the arsenal of the hero on duty (class -> GearData.CLASS_ITEM). Never call Heroes.read from
# here (Heroes.read -> migrate -> GearData.read -> here): the raw_ readers take what they need
# straight from the save.

const ORDER := ["sidearm", "twin", "main", "heavy"]   # the four classes there are (not: what a hero has)
const SETS := {"rook": ["sidearm"], "sparks": ["twin"], "frost": ["main"], "hollow": ["heavy"], "nyx": ["main"], "ember": ["main"],
	"orbit": ["main"], "gizmo": ["heavy"], "tundra": ["heavy"], "inkwell": ["main"], "mirage": ["sidearm"], "blaze": ["twin"],
	"cinder": ["heavy"], "tusk": ["sidearm"], "prism": ["main"], "arc": ["main"], "solstice": ["sidearm"], "berg": ["heavy"]}   # wave 1
const OPEN_LEVEL := [1]          # (his one weapon comes with him)
const OPEN_COST := [0]
const SPECIAL_STAR := 5                     # the hero's step that opens his Specialty weapon: Legendary (Gates)
const CAPS := [10, 15, 20, 25, 30]    # weapon level cap by the hero's step (5 and up = 30)
const SPECIALTY := "Specialty"
const FLAG := "one_weapon"                  # set in the save once its weapons have been folded into one a hero

static func classes(hid: String) -> Array:
	return SETS.get(hid, SETS["rook"])

static func first(hid: String) -> String:
	return String(classes(hid)[0])

static func raw_selected(save: Dictionary) -> String:
	var h = save.get("hero", {})
	var id := String(h.get("selected", "rook")) if h is Dictionary else "rook"
	return id if SETS.has(id) and Heroes.shown(id) else "rook"   # (a new hero not released yet only flies in dev mode: Heroes.read does the same)

static func _raw_int(save: Dictionary, block: String, hid: String, fallback: int) -> int:
	var h = save.get("hero", {})
	if not (h is Dictionary):
		return fallback
	var b = h.get(block, {})
	return int(b.get(hid, fallback)) if b is Dictionary else fallback

# the hero's step, 1..10 (the same sum as Heroes.tier)
static func raw_star(save: Dictionary, hid: String) -> int:
	var grade := Heroes.arrive_star(hid)   # (the star he arrived at)
	return clampi(maxi(_raw_int(save, "tiers", hid, 1), 1) + grade - 1, 1, 10)

static func raw_level(save: Dictionary, hid: String) -> int:
	return maxi(_raw_int(save, "levels", hid, 1), 1)

static func cap(save: Dictionary, hid: String) -> int:
	return int(CAPS[clampi(raw_star(save, hid), 1, CAPS.size()) - 1])

# the rarity word that carries the same cap in GearData (the view)
static func rarity_for(save: Dictionary, hid: String) -> String:
	return String(GearData.RARITIES[clampi(raw_star(save, hid), 1, GearData.RARITIES.size()) - 1])

# ------------------------------------------------------------------ read / write
static func read(save: Dictionary) -> Dictionary:
	var raw = save.get("arsenal", null)
	var old := _old(save) if not (raw is Dictionary) else {}
	var out := {}
	for hid in SETS:
		var set_: Array = SETS[hid]
		var row := {"equipped": String(set_[0]), "owned": [String(set_[0])], "levels": {}}
		if raw is Dictionary:
			var r = raw.get(hid, {})
			if r is Dictionary:
				var ow = r.get("owned", [])
				if ow is Array:
					for c in ow:
						if set_.has(String(c)) and not row.owned.has(String(c)):
							row.owned.append(String(c))
				var lv = r.get("levels", {})
				if lv is Dictionary:
					for c in lv:
						if set_.has(String(c)):
							row.levels[String(c)] = clampi(int(lv[c]), 1, GearData.MAX_LEVEL)
				var e := String(r.get("equipped", ""))
				if row.owned.has(e):   # (a class he no longer has falls back to his one weapon)
					row.equipped = e
		else:   # a save from before the arsenal: the best level any of the shared weapons had, for every hero
			var best := 1
			for c in old.levels:
				best = maxi(best, int(old.levels[c]))
			if best > 1:
				row.levels[String(set_[0])] = best
		out[hid] = row
	return out

static func write(save: Dictionary, a: Dictionary) -> void:
	_put(save, a)

# every write of the arsenal goes through here: a save that still holds up to four weapons a hero
# (no FLAG yet) keeps that block aside as "arsenal_old" until to_one() has folded it, so nothing a
# player levelled can be lost by a write that came first
static func _put(save: Dictionary, a: Dictionary) -> void:
	if not bool(save.get(FLAG, false)) and save.get("arsenal") is Dictionary and not save.has("arsenal_old"):
		save["arsenal_old"] = Dictionary(save["arsenal"]).duplicate(true)
	save["arsenal"] = a

# FOUR WEAPONS BECOME ONE (2026-11-30), ONCE per save (FLAG). For every hero:
# - every coin, part and material spent on the levels of the weapons he LOSES comes back, and what
#   those weapons cost to unlock (OLD_COST), and the coins of their bought mastery steps,
# - his one weapon takes the HIGHEST level any of his four had (never over his step's cap),
# - general chips that sat in a lost weapon move into free slots of the kept one (the rest simply
#   stay owned), the lost weapons' own chips go with them,
# - the kills the lost weapons had are added to the kept weapon's mastery.
# Returns {coins, parts {id: n}} paid back (also left in the save as "weapon_refund" when there was
# anything, for a line on Home).
const OLD_COST := {"sidearm": 0, "twin": 2000, "main": 5000, "heavy": 10000}
const OLD_LEVEL := {"sidearm": 1, "twin": 5, "main": 10, "heavy": 15}   # the hero level each used to open at
const REFUND_CAP := 200000                 # coins, over the whole save (three weapons taken to Lv.30 cost about 157,000)
static func to_one(save: Dictionary) -> Dictionary:
	var out := {"coins": 0, "parts": {}}
	if bool(save.get(FLAG, false)):
		return out
	var raw = save.get("arsenal_old", save.get("arsenal", null))
	save.erase("arsenal_old")
	save[FLAG] = true
	if not (raw is Dictionary):
		return out
	var a := read(save)
	var chips = save.get("chips", {})
	var fit = chips.get("fit", {}) if chips is Dictionary else {}
	var mast = save.get("mastery", {})
	# ONLY WHAT WAS REALLY SPENT comes back. The first arsenal (2026-11-13) COPIED the old shared weapons'
	# levels to every hero for free, so the same class at the same level on several heroes was paid for
	# once: (a) a hero the player does not own is paid nothing, (b) a lost weapon of the same class and
	# level as one already paid back for another hero is taken to be that free copy and paid nothing,
	# (c) an unlock price comes back only where his hero level could have bought it (OLD_LEVEL),
	# (d) the coins are capped at REFUND_CAP in all.
	var hero_block = save.get("hero", {})
	var have = hero_block.get("owned", []) if hero_block is Dictionary else []
	var paid_once := {}
	for hid in SETS:
		var keep := first(hid)
		var el := String(Heroes.ROSTER[hid].element) if Heroes.ROSTER.has(hid) else "ion"
		var r = raw.get(hid, {})
		var best := level(a, hid, keep)
		var his: bool = hid == "rook" or (have is Array and have.has(hid))
		if r is Dictionary:
			var lv = r.get("levels", {})
			if lv is Dictionary:
				for c in lv:
					var n := clampi(int(lv[c]), 1, GearData.MAX_LEVEL)
					best = maxi(best, n)
					if String(c) == keep or not ORDER.has(String(c)) or not his or n <= 1:
						continue
					if paid_once.has("%s:%d" % [String(c), n]):
						continue
					paid_once["%s:%d" % [String(c), n]] = true
					for l in range(1, n):
						out.coins += GearData.upgrade_cost_old(l)
						var need := old_need(l, el)   # (a fold is always an old save: what it paid then)
						for k in need:
							out.parts[k] = int(out.parts.get(k, 0)) + int(need[k])
			var ow = r.get("owned", [])
			if ow is Array:
				for c in ow:
					if String(c) != keep and his and raw_level(save, hid) >= int(OLD_LEVEL.get(String(c), 99)):
						out.coins += int(OLD_COST.get(String(c), 0))
		best = mini(best, cap(save, hid))
		if best > 1:
			a[hid].levels[keep] = best
			note_old_paid(save, hid, keep, best)   # (bought before 2026-12-04: a reset pays back that price)
		a[hid].owned = [keep]
		a[hid].equipped = keep
		var kk := key(hid, keep)
		for c in ORDER:
			if c == keep:
				continue
			var lk := key(hid, String(c))
			if fit is Dictionary and fit.has(lk):
				if fit[lk] is Array:
					var row: Array = (fit[kk] as Array).duplicate() if fit.get(kk) is Array else Chips.defaults(best)
					while row.size() < Chips.SLOT_COUNT:
						row.append("")
					for id in fit[lk]:
						var sid := String(id)
						if not Chips.CHIPS.has(sid) or row.has(sid):
							continue
						for i in [0, 1, 2, Chips.CHIP_SLOT]:   # (the chip slot last: a chip that found no room before goes there now)
							if Chips.slot_open(best, int(i)) and String(row[i]) == "":
								row[i] = sid
								break
					fit[kk] = row
				fit.erase(lk)
			if mast is Dictionary and mast.get(lk) is Dictionary:
				var kept: Dictionary = mast[kk] if mast.get(kk) is Dictionary else {"kills": 0, "level": 0}
				kept["kills"] = int(kept.get("kills", 0)) + int(mast[lk].get("kills", 0))
				var m_lv := clampi(int(mast[lk].get("level", 0)), 0, Mastery.STEPS)
				if his and m_lv > 0 and not paid_once.has("m:%s:%d" % [String(c), m_lv]):   # (class mastery was copied to every hero too)
					paid_once["m:%s:%d" % [String(c), m_lv]] = true
					for s in m_lv:
						out.coins += int(Mastery.COST[s])
				mast[kk] = kept
				mast.erase(lk)
	save["arsenal"] = a
	out.coins = mini(int(out.coins), REFUND_CAP)
	save["coins"] = int(save.get("coins", 0)) + int(out.coins)
	for k in out.parts:
		Parts.add(save, String(k), int(out.parts[k]))
	if int(out.coins) > 0 or not Dictionary(out.parts).is_empty():
		save["weapon_refund"] = out.duplicate(true)
	return out

# what the old shared weapons were: {owned [class], levels {class: n}, equipped class, spare_coins}
static func _old(save: Dictionary) -> Dictionary:
	var out := {"owned": [], "levels": {}, "equipped": "", "spare_coins": 0}
	var g = save.get("gear", {})
	if not (g is Dictionary):
		return out
	var levels = g.get("levels", {})
	var copies = g.get("copies", {})
	var eq = g.get("equipped", {})
	var unlocked := int(save.get("stage_unlocked", 1))
	for id in GearData.ITEMS:
		if String(GearData.ITEMS[id].slot) != "Weapon":
			continue
		var cls := GearData.weapon_class(id)
		var had: bool = (copies is Dictionary and copies.has(id)) or GearData.set_unlocked(String(GearData.ITEMS[id].set), unlocked)
		if had and not out.owned.has(cls):
			out.owned.append(cls)
		if levels is Dictionary and levels.has(id):
			out.levels[cls] = maxi(int(out.levels.get(cls, 1)), clampi(int(levels[id]), 1, GearData.MAX_LEVEL))
		if copies is Dictionary and copies.get(id) is Dictionary:
			for r in copies[id]:
				out.spare_coins += int(copies[id][r]) * GearData.drop_coins(String(r))
			if GearData.set_unlocked(String(GearData.ITEMS[id].set), unlocked):
				out.spare_coins -= GearData.drop_coins("common")   # the one free copy every open weapon counted as
	out.spare_coins = maxi(int(out.spare_coins), 0)
	if eq is Dictionary and GearData.ITEMS.has(String(eq.get("Weapon", ""))):
		out.equipped = GearData.weapon_class(String(eq.get("Weapon", "")))
	return out

# ONCE per save (hub and the Heroes page call it on opening): writes the arsenal, pays the spare
# weapon copies out as coins, and gives every hero's weapon the mastery its class had. Returns
# the coins paid (-1 = nothing to do).
static func settle(save: Dictionary) -> int:
	if save.get("arsenal") is Dictionary:
		if bool(save.get(FLAG, false)):
			return -1
		return int(to_one(save).coins)   # an arsenal of four a hero: folded into one, once
	save[FLAG] = true   # (a save from before the arsenal goes straight to one weapon a hero: read() below)
	var old := _old(save)
	var a := read(save)
	_put(save, a)
	save["coins"] = int(save.get("coins", 0)) + int(old.spare_coins)
	var m = save.get("mastery", {})
	if m is Dictionary:
		var out := {}
		for k in m:
			if String(k).contains(":"):
				out[k] = m[k]
				continue
			for hid in SETS:
				if classes(hid).has(String(k)) and m[k] is Dictionary:
					out[key(hid, String(k))] = Dictionary(m[k]).duplicate()
		save["mastery"] = out
	return int(old.spare_coins)

# ------------------------------------------------------------------ one weapon
static func key(hid: String, cls: String) -> String:
	return "%s:%s" % [hid, cls]

static func owned(a: Dictionary, hid: String, cls: String) -> bool:
	return DevTools.on and classes(hid).has(cls) or Array(a[hid].owned).has(cls)

static func level(a: Dictionary, hid: String, cls: String) -> int:
	return int(a[hid].levels.get(cls, 1))

static func equipped(a: Dictionary, hid: String) -> String:
	return String(a[hid].equipped)

# "" when `cls` can be unlocked for `hid` now, else what is in the way
static func why_not(save: Dictionary, hid: String, cls: String) -> String:
	var i := classes(hid).find(cls)
	if i < 0:
		return "Not his"
	if owned(read(save), hid, cls):
		return "Owned"
	if DevTools.on:
		return ""
	if raw_level(save, hid) < int(OPEN_LEVEL[i]):
		return "Hero Lv.%d" % int(OPEN_LEVEL[i])
	if int(save.get("coins", 0)) < int(OPEN_COST[i]):
		return "Not enough coins"
	return ""

static func cost(hid: String, cls: String) -> int:
	return int(OPEN_COST[maxi(classes(hid).find(cls), 0)])

static func open_level(hid: String, cls: String) -> int:
	return int(OPEN_LEVEL[maxi(classes(hid).find(cls), 0)])

static func unlock(save: Dictionary, hid: String, cls: String) -> bool:
	if why_not(save, hid, cls) != "":
		return false
	if not DevTools.on:
		save["coins"] = int(save.get("coins", 0)) - cost(hid, cls)
	var a := read(save)
	if not Array(a[hid].owned).has(cls):
		a[hid].owned.append(cls)
	_put(save, a)
	return true

# a weapon is waiting to be unlocked for this hero (the red dot)
static func ready(save: Dictionary, hid: String) -> bool:
	for c in classes(hid):
		if why_not(save, hid, String(c)) == "":
			return true
	return false

static func equip(save: Dictionary, hid: String, cls: String) -> bool:
	var a := read(save)
	if not Array(a[hid].owned).has(cls) and not (DevTools.on and classes(hid).has(cls)):
		return false
	if not Array(a[hid].owned).has(cls):
		a[hid].owned.append(cls)
	a[hid].equipped = cls
	_put(save, a)
	return true

# the Heroes page edits the GearData view (equip, level up): put it back into the arsenal
# `for_hid`: the hero whose weapons the view holds (the Heroes page views a hero without putting him on duty: R1); "" = the hero on duty
static func take_view(save: Dictionary, gear: Dictionary, for_hid: String = "") -> void:
	var hid := for_hid if for_hid != "" and SETS.has(for_hid) else raw_selected(save)
	var a := read(save)
	var row: Dictionary = a[hid]
	var cls := GearData.weapon_class(String(gear.equipped.get("Weapon", "")))
	if classes(hid).has(cls) and (Array(row.owned).has(cls) or DevTools.on):
		if not Array(row.owned).has(cls):
			row.owned.append(cls)
		row.equipped = cls
	for c in row.owned:
		var id := String(GearData.CLASS_ITEM[c])
		if gear.levels.has(id):
			row.levels[c] = clampi(int(gear.levels[id]), 1, GearData.MAX_LEVEL)
	_put(save, a)

# ------------------------------------------------------------------ the Specialty slot
# The Specialty weapon opens when the hero reaches the Legendary step (Rudy 2026-11-30: "beyond Epic,
# to give players time with the main weapon"). It was: all four weapons at mastery step 3.
static func special_earned(save: Dictionary, hid: String) -> bool:
	return raw_star(save, hid) >= SPECIAL_STAR

# the rule in a few words, for the Weapon page and the chip sheet
static func special_rule() -> String:
	return "Unlocks at %s" % Gates.step_name(SPECIAL_STAR)

# ------------------------------------------------------------------ reset (Rudy's Wing Fighter note, 2026-11-16)
# A weapon can be taken back to Lv.1 and everything spent on its levels comes back: coins, parts,
# materials. Trying another weapon costs nothing. Its mastery (earned by kills) and its unlock stay.
# {coins, parts {id: n}} that a reset of this weapon pays back
static func refund(save: Dictionary, hid: String, cls: String) -> Dictionary:
	var out := {"coins": 0, "parts": {}}
	var lv := level(read(save), hid, cls)
	var el := String(Heroes.ROSTER[hid].element) if Heroes.ROSTER.has(hid) else "ion"
	var old_lv := paid_old(save, hid, cls)
	for l in range(1, lv):
		out.coins += GearData.upgrade_cost(l)
		# a level bought before 2026-12-04 paid that day's price (Alloy, Cells, Cores + late barrels); later ones today's
		var need := old_need(l, el) if l < old_lv else Materials.weapon_need(l, el)
		for k in need:
			out.parts[k] = int(out.parts.get(k, 0)) + int(need[k])
	out.coins = maxi(int(out.coins) - discount(save, hid, cls), 0)   # levels bought at the catch-up price pay back what was paid
	return out

# CATCH-UP (Heroes.CATCHUP_*, LONGEVITY-MAP.md item 4b): the coins this weapon's levels were bought below their price
# (save "wpn_cu", by key()), so a reset never pays back more than was paid
static func discount(save: Dictionary, hid: String, cls: String) -> int:
	var m = save.get("wpn_cu", {})
	return int(m.get(key(hid, cls), 0)) if typeof(m) == TYPE_DICTIONARY else 0

# WHAT AN OLD SAVE PAID (save "wpn_paid" {key(): level}): this weapon's levels BELOW that level were bought before
# 2026-12-04 at that day's price (old_need). Noted once by SaveIO._migrate (a save older than version 4, or one dev465-dev470
# brought over to version 4-6 without it: the version-7 step) and by
# to_one, so a reset pays back what was really paid, not today's price list. 0 = every level paid today's price.
static func paid_old(save: Dictionary, hid: String, cls: String) -> int:
	var m = save.get("wpn_paid", {})
	return int(m.get(key(hid, cls), 0)) if typeof(m) == TYPE_DICTIONARY else 0

static func old_need(l: int, el: String) -> Dictionary:
	var need := Parts.need(l)
	need.merge(Materials.weapon_need_old(l, el))
	return need

static func note_old_paid(save: Dictionary, hid: String, cls: String, lv: int) -> void:
	if lv <= 1:
		return
	var m = save.get("wpn_paid", {})
	if typeof(m) != TYPE_DICTIONARY:
		m = {}
	m[key(hid, cls)] = maxi(int(m.get(key(hid, cls), 0)), lv)
	save["wpn_paid"] = m

# SaveIO._migrate, a save older than version 4: every weapon level it holds was bought at the old price
static func note_old_save(save: Dictionary) -> void:
	var a := read(save)
	for hid in a:
		for c in a[hid].levels:
			note_old_paid(save, String(hid), String(c), int(a[hid].levels[c]))

static func note_discount(save: Dictionary, hid: String, cls: String, n: int) -> void:
	var m = save.get("wpn_cu", {})
	if typeof(m) != TYPE_DICTIONARY:
		m = {}
	m[key(hid, cls)] = int(m.get(key(hid, cls), 0)) + maxi(n, 0)
	save["wpn_cu"] = m

static func reset(save: Dictionary, hid: String, cls: String) -> bool:
	var a := read(save)
	if not Array(a[hid].owned).has(cls) or level(a, hid, cls) <= 1:
		return false
	var back := refund(save, hid, cls)
	save["coins"] = int(save.get("coins", 0)) + int(back.coins)
	for k in back.parts:
		Parts.add(save, String(k), int(back.parts[k]))
	if typeof(save.get("wpn_cu", null)) == TYPE_DICTIONARY:
		Dictionary(save.wpn_cu).erase(key(hid, cls))
	if typeof(save.get("wpn_paid", null)) == TYPE_DICTIONARY:
		Dictionary(save.wpn_paid).erase(key(hid, cls))   # (paid back: levels bought from now on pay today's price)
	a[hid].levels[cls] = 1
	_put(save, a)
	return true

# ------------------------------------------------------------------ the Specialty weapons (2026-11-16)
# Each hero has a unique weapon, earned with all four of his weapons at mastery step SPECIAL_STEP.
# It rides in the EXTRA slot: it fires by itself every `cd` seconds beside the weapon in hand
# (battle _update_special). Stand-in looks drawn in code until Luna paints them.
const SPECIALS := {
	"frost": {"name": "Snow Globe", "text": "Lobs a globe that freezes every enemy where it lands", "cd": 9.0},
	"ember": {"name": "Dragon Breath", "text": "Breathes a wide cone of fire, short range", "cd": 8.0},
	"sparks": {"name": "Tesla Coil", "text": "Tosses a coil under the enemies that zaps them on its own", "cd": 12.0},
	"rook": {"name": "Orbital Strike", "text": "Marks the toughest enemy and calls a beam down on it", "cd": 9.0},
	"hollow": {"name": "Rift", "text": "Opens a rift that drags enemies in and swallows the weak ones", "cd": 12.0},
	"nyx": {"name": "Glaive", "text": "Throws a glaive that cuts through enemies and flies back", "cd": 6.0},
	# the second six (2026-11-27)
	"orbit": {"name": "Satellite", "text": "A small moon orbits him for a while and fires at the nearest enemy", "cd": 11.0},
	"gizmo": {"name": "Magnet Mine", "text": "Tosses a mine that pulls enemies together, then blows", "cd": 11.0},
	"tundra": {"name": "Ice Wall", "text": "Raises a wall in front of the base that stops enemy shots", "cd": 14.0},
	"inkwell": {"name": "Tentacle", "text": "Grabs the toughest enemy and holds it still", "cd": 9.0},
	"mirage": {"name": "Fox Ring", "text": "A ring of foxfire circles him and burns what it touches", "cd": 10.0},
	"blaze": {"name": "Solar Flare", "text": "A burst of light round him that scorches every enemy near", "cd": 7.0},
	# wave 1 (2026-12-05)
	"cinder": {"name": "Mortar Nest", "text": "Lobs five bombs onto the thickest crowd, one after another", "cd": 10.0},
	"tusk": {"name": "Ice Floe", "text": "A slab of ice slides up his lane, shoving enemies back and chilling them", "cd": 9.0},
	"prism": {"name": "Crystal Shard", "text": "A crystal hovers beside him and splits its light onto three enemies", "cd": 11.0},
	"arc": {"name": "Storm Pylon", "text": "A pylon beside him zaps the two nearest enemies, and the lightning jumps on", "cd": 10.0},
	"solstice": {"name": "Star Seed", "text": "Plants a small star in the thickest crowd; it pulses lightning five times", "cd": 11.0},
	"berg": {"name": "Frost Bloom", "text": "Ice spikes burst round him three times, freezing what they catch", "cd": 9.0},
}

static func special(hid: String) -> Dictionary:
	return SPECIALS.get(hid, {})
