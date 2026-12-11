class_name Chips
# WEAPON CHIPS (Rudy 2026-11-16): power-ups you EMBED into a weapon. They REPLACE the level
# milestones: levelling a weapon gives plain numbers, and at Lv.10 / 20 / 30 it opens a chip slot.
# What used to arrive by itself at those levels is now a chip of that weapon:
#   "shape2" / "shape3" = its two evolved shapes (WeaponSteps.form), earned at Lv.10 / 20, Epic,
#   "cap"               = its capstone by element (WeaponSteps.CAPSTONE), earned at Lv.30, Legendary,
#   "special"           = the hero's Specialty weapon (Arsenal.SPECIALS), Mythic, his when the hero reaches Legendary (Arsenal.SPECIAL_STAR).
# Those four belong to their weapon / hero. The GENERAL chips (CHIPS) are bought once with coins and
# fit any weapon of any hero; each is an "every Nth shot" trigger, N scaled by the class (RATE) so a
# fast stream and a slow cannon trigger about as often. Each has a RARITY: rarer = stronger, dearer
# and behind a later stage. One of each per weapon; the two shapes never together.
# A weapon nobody has touched wears its own chips by default (fitted), so nothing is lost.
# Chips are chosen BEFORE a fight; power cards are picked DURING one.
# Save: "chips" {owned: [ids], fit: {"<hero>:<class>": [id x4]}} (an old row of three reads with the fourth empty).
#
# THE CHIP SLOT (LONGEVITY-MAP.md item 3a, 2026-12-04): the three slots above fill with the weapon's own shape, its
# capstone and the Specialty, so a general chip you bought almost never had a place. A FOURTH slot, CHIP_SLOT, opens at
# weapon Lv.CHIP_SLOT_LEVEL and takes the general chips only (CHIPS), so a chip you earn always has a place. It is drawn
# apart from the three (a round socket, gear.gd _chip_sockets). `slots(level)` still counts the three own-chip slots
# (the ladder, the "chip slot opened" moment); `slot_open` / `open_slots` know the fourth.

const SLOT_LEVELS := [10, 20, 30]
const CHIP_SLOT := 3            # the fourth slot: general chips only
const CHIP_SLOT_LEVEL := 5      # (decision 10.h, 10 Dec 2026: it was 10, with the first own slot; a named number for the balance pass)
const SLOT_COUNT := 4
const RATE := {"sidearm": 1.0, "twin": 1.0, "main": 3.0, "heavy": 0.4}
const SPECIAL := "special"
const OWN := ["shape2", "shape3", "cap"]          # the weapon's own chips
const OWN_LEVEL := {"shape2": 10, "shape3": 20, "cap": 30}

const RARITIES := ["common", "uncommon", "epic", "legendary", "mythic"]
const RARITY := {
	"common": {"name": "Common", "col": Color(0.72, 0.78, 0.86), "cost": 800, "stage": 0},
	"uncommon": {"name": "Uncommon", "col": Color(0.45, 0.9, 0.5), "cost": 2500, "stage": 8},
	"epic": {"name": "Epic", "col": Color(0.72, 0.5, 1.0), "cost": 7000, "stage": 20},
	"legendary": {"name": "Legendary", "col": Color(1.0, 0.78, 0.27), "cost": 18000, "stage": 35},
	"mythic": {"name": "Mythic", "col": Color(1.0, 0.33, 0.33), "cost": 45000, "stage": 50},
}

const ORDER := ["frag", "drill", "cryo", "fire", "sure", "arc", "guard", "bounty", "split", "leech", "mark", "over", "stun", "reaper"]
const CHIPS := {
	"frag": {"name": "Frag", "rarity": "common", "every": 8, "icon": "chip_frag", "text": "bursts and hurts the enemies around it"},
	"drill": {"name": "Drill", "rarity": "common", "every": 6, "icon": "chip_drill", "text": "flies on through every enemy in its way"},
	"cryo": {"name": "Cryo", "rarity": "common", "every": 8, "icon": "chip_cryo", "text": "slows the enemy it hits"},
	"fire": {"name": "Incendiary", "rarity": "common", "every": 8, "icon": "chip_fire", "text": "sets the enemy it hits burning"},
	"sure": {"name": "Sure Shot", "rarity": "uncommon", "every": 10, "icon": "chip_sure", "text": "is a sure critical hit"},
	"arc": {"name": "Arc", "rarity": "uncommon", "every": 10, "icon": "chip_arc", "text": "jumps on to a second enemy"},
	"guard": {"name": "Guard", "rarity": "uncommon", "every": 20, "icon": "chip_guard", "text": "mends a little of the base shield"},
	"bounty": {"name": "Bounty", "rarity": "uncommon", "every": 25, "icon": "chip_bounty", "text": "knocks coins out of the enemy it hits"},
	"split": {"name": "Splitter", "rarity": "epic", "every": 9, "icon": "chip_split", "text": "brings two smaller shots beside it"},
	"leech": {"name": "Leech", "rarity": "epic", "every": 15, "icon": "chip_leech", "text": "gives the hero 1% of his health back"},
	"mark": {"name": "Tracer", "rarity": "epic", "every": 12, "icon": "chip_mark", "text": "marks the enemy: every hit on it crits for a moment"},
	"over": {"name": "Overload", "rarity": "legendary", "every": 12, "icon": "chip_over", "text": "hits two and a half times as hard"},
	"stun": {"name": "Shock", "rarity": "legendary", "every": 14, "icon": "chip_stun", "text": "stops the enemy dead for a moment"},
	"reaper": {"name": "Reaper", "rarity": "mythic", "every": 20, "icon": "chip_reaper", "text": "finishes an enemy that is under a third of its health (not a boss)"},
}

static func def(id: String) -> Dictionary:
	return CHIPS.get(id, {})

static func rarity_of(id: String) -> String:
	if id == SPECIAL:
		return "mythic"
	if id == "cap":
		return "legendary"
	if id == "shape2" or id == "shape3":
		return "epic"
	return String(def(id).get("rarity", "common"))

# the colour a chip is SHOWN in. The Specialty counts as Mythic (its row of RARITY) but shows in Legendary gold:
# it is earned at the Legendary step and its node ends the weapon track in gold (SETTLED 7 Dec: "gold, not red")
static func color(id: String) -> Color:
	if id == SPECIAL:
		return RARITY.legendary.col
	return RARITY[rarity_of(id)].col

# the rarity word a chip is shown with (the Specialty: "Legendary", like its colour)
static func rarity_name(id: String) -> String:
	if id == SPECIAL:
		return String(RARITY.legendary.name)
	return String(RARITY[rarity_of(id)].name)

static func cost(id: String) -> int:
	return int(RARITY[rarity_of(id)].cost)

# how many of the three own-chip slots a weapon of this level has open (the chip slot: slot_open / open_slots)
static func slots(level: int) -> int:
	var n := 0
	for l in SLOT_LEVELS:
		if level >= int(l):
			n += 1
	return n

# the level a slot opens at (0-2 the own slots, CHIP_SLOT the chip slot)
static func slot_level(slot: int) -> int:
	return CHIP_SLOT_LEVEL if slot == CHIP_SLOT else int(SLOT_LEVELS[clampi(slot, 0, SLOT_LEVELS.size() - 1)])

static func slot_open(level: int, slot: int) -> bool:
	return slot >= 0 and slot < SLOT_COUNT and level >= slot_level(slot)

# every open slot, the chip slot included
static func open_slots(level: int) -> int:
	var n := 0
	for i in SLOT_COUNT:
		if slot_open(level, i):
			n += 1
	return n

static func _special_ok(save: Dictionary, hid: String) -> bool:
	return Arsenal.special_earned(save, hid) or bool(save.get("special_test", false))

static func read(save: Dictionary) -> Dictionary:
	var out := {"owned": [], "fit": {}}
	var raw = save.get("chips", null)
	if raw is Dictionary:
		var ow = raw.get("owned", [])
		if ow is Array:
			for id in ow:
				if CHIPS.has(String(id)) and not out.owned.has(String(id)):
					out.owned.append(String(id))
		var ft = raw.get("fit", {})
		if ft is Dictionary:
			for k in ft:
				var row: Array = ["", "", "", ""]
				if ft[k] is Array:
					for i in mini(ft[k].size(), SLOT_COUNT):
						var id := String(ft[k][i])
						if i == CHIP_SLOT and not CHIPS.has(id):
							continue   # the chip slot takes general chips only
						if id == SPECIAL or OWN.has(id) or out.owned.has(id):
							row[i] = id
				out.fit[String(k)] = row
	return out

static func owned(save: Dictionary, id: String) -> bool:
	return read(save).owned.has(id) or DevTools.on

# what a weapon wears before anyone has touched its slots: its own chips, newest shape first
static func defaults(level: int) -> Array:
	var out: Array = ["", "", "", ""]
	if level >= 20:
		out[0] = "shape3"
	elif level >= 10:
		out[0] = "shape2"
	if level >= 30:
		out[1] = "cap"
	return out

# the four slots of one weapon ("" = empty); a slot the level has not opened reads empty
static func fitted(save: Dictionary, hid: String, cls: String, level: int) -> Array:
	var c := read(save)
	var k := Arsenal.key(hid, cls)
	var row: Array = c.fit[k] if c.fit.has(k) else defaults(level)
	var out: Array = ["", "", "", ""]
	for i in SLOT_COUNT:
		if not slot_open(level, i) or i >= row.size():
			continue
		var id := String(row[i])
		if id == SPECIAL and not _special_ok(save, hid):
			id = ""
		if OWN.has(id) and level < int(OWN_LEVEL[id]):
			id = ""
		out[i] = id
	return out

# N for this chip on this class of weapon. `hid`: a hero whose class fires at another pace than the
# class default has his own rate (RATE_HERO): Orbit's "main" is one sniper round a second, not a
# stream of ten bolts, so its chips count as slowly as a cannon's.
const RATE_HERO := {"orbit": {"main": 0.3}, "nyx": {"main": 2.0}}
static func every(id: String, cls: String, hid: String = "") -> int:
	var rate: float = float(RATE.get(cls, 1.0))
	if RATE_HERO.has(hid) and RATE_HERO[hid].has(cls):
		rate = float(RATE_HERO[hid][cls])
	return maxi(2, int(round(float(def(id).get("every", 10)) * rate)))

static func nth(n: int) -> String:
	if n % 100 >= 11 and n % 100 <= 13:
		return "%dth" % n
	match n % 10:
		1: return "%dst" % n
		2: return "%dnd" % n
		3: return "%drd" % n
	return "%dth" % n

# an own chip's {name, text} comes from the weapon ITEM and the hero's element
static func _own_info(id: String, hid: String, item: String) -> Dictionary:
	var el := Heroes.style_of(hid)   # the second six have their own (keyed by hero)
	if id == "cap":
		return WeaponSteps.step(item, el, WeaponSteps.LEVELS.size() - 1)
	return WeaponSteps.form(item, el, 2 if id == "shape2" else 3)

static func chip_name(id: String, hid: String, item: String) -> String:
	if id == SPECIAL:
		return String(Arsenal.special(hid).get("name", "Specialty"))
	if OWN.has(id):
		return String(_own_info(id, hid, item).get("name", ""))
	return String(def(id).get("name", ""))

# THE NAME UNDER A CHIP on the chip sheet (w1_prep, AUDIT-au_base.md finding 4): at most two words, so it fits under
# the shape ("Quick charge", "Sure Shot"); a longer name keeps its first two words
static func short_name(id: String, hid: String, item: String) -> String:
	var words := chip_name(id, hid, item).split(" ", false)
	if words.size() <= 2:
		return " ".join(words)
	return "%s %s" % [words[0], words[1]]

# THE CHIP SHEET'S THREE GROUPS (display only; the rules are why_not_have / why_not_buy): "yours" = he has it, "buy" =
# for sale at his stage (short of coins or not: the price says so), "later" = a stage or a weapon level comes first
const SHEET_GROUPS := {"yours": "YOURS", "buy": "BUY", "later": "LATER"}
static func sheet_group(save: Dictionary, hid: String, level: int, id: String) -> String:
	if why_not_have(save, hid, level, id) == "":
		return "yours"
	if CHIPS.has(id) and not why_not_buy(save, id).begins_with("Clear"):
		return "buy"
	return "later"

# the chip the sheet opens on when the slot is empty: the first he can fit now, else his first, else the first he can
# pay for, else the first for sale, else the first of all ("" = no chip at all). `groups` = {yours, buy, later: [ids]}
static func first_pick(save: Dictionary, hid: String, cls: String, level: int, slot: int, groups: Dictionary) -> String:
	var yours: Array = groups.get("yours", [])
	for id in yours:
		if why_not_fit(save, hid, cls, level, slot, String(id)) == "":
			return String(id)
	if not yours.is_empty():
		return String(yours[0])
	var buy_ids: Array = groups.get("buy", [])
	for id in buy_ids:
		if why_not_buy(save, String(id)) == "":
			return String(id)
	if not buy_ids.is_empty():
		return String(buy_ids[0])
	var later: Array = groups.get("later", [])
	return String(later[0]) if not later.is_empty() else ""

static func text(id: String, hid: String, item: String) -> String:
	if id == SPECIAL:
		var sp: Dictionary = Arsenal.special(hid)
		return "%s. Fires by itself every %d s." % [String(sp.get("text", "")), int(sp.get("cd", 9))]
	if OWN.has(id):
		return String(_own_info(id, hid, item).get("text", "")) + "."
	return "Every %s shot %s." % [nth(every(id, GearData.weapon_class(item), hid)), String(def(id).get("text", ""))]

# every chip that may be offered for this weapon, own ones first
static func offered(save: Dictionary, hid: String, item: String) -> Array:
	var out: Array = []
	if _special_ok(save, hid):
		out.append(SPECIAL)
	for id in ["cap", "shape3", "shape2"]:
		if not _own_info(id, hid, item).is_empty():
			out.append(id)
	out.append_array(ORDER)
	return out

static func why_not_buy(save: Dictionary, id: String) -> String:
	if not CHIPS.has(id):
		return "Not for sale"
	if read(save).owned.has(id):
		return "Owned"
	if DevTools.on:
		return ""
	var r: Dictionary = RARITY[rarity_of(id)]
	if int(save.get("stage_unlocked", 1)) <= int(r.stage):
		return "Clear stage %d" % int(r.stage)
	if int(save.get("coins", 0)) < int(r.cost):
		return "%d coins" % int(r.cost)
	return ""

static func buy(save: Dictionary, id: String) -> bool:
	if why_not_buy(save, id) != "":
		return false
	var c := read(save)
	if not DevTools.on:
		save["coins"] = int(save.get("coins", 0)) - cost(id)
	c.owned.append(id)
	save["chips"] = c
	return true

# do you have this chip for this weapon ("" = yes)
static func why_not_have(save: Dictionary, hid: String, level: int, id: String) -> String:
	if id == SPECIAL:
		return "" if _special_ok(save, hid) else Arsenal.special_rule()
	if OWN.has(id):
		return "" if level >= int(OWN_LEVEL[id]) else "Weapon Lv.%d" % int(OWN_LEVEL[id])
	return "" if owned(save, id) else "Not bought"

# "" when this chip may go into that slot of that weapon
static func why_not_fit(save: Dictionary, hid: String, cls: String, level: int, slot: int, id: String) -> String:
	if slot < 0 or slot >= SLOT_COUNT:
		return "No such slot"
	if not slot_open(level, slot):
		return "Weapon Lv.%d" % slot_level(slot)
	if id == "":
		return ""
	if slot == CHIP_SLOT and not CHIPS.has(id):
		return "Chips only"   # (the weapon's own chips and the Specialty go in the three slots)
	var have := why_not_have(save, hid, level, id)
	if have != "":
		return have
	var row: Array = fitted(save, hid, cls, level)
	for i in row.size():
		if i == slot:
			continue
		if String(row[i]) == id:
			return "Already in this weapon"
		if (id == "shape2" or id == "shape3") and (String(row[i]) == "shape2" or String(row[i]) == "shape3"):
			return "One shape at a time"
	return ""

# put a chip into a slot ("" takes it out)
static func fit(save: Dictionary, hid: String, cls: String, level: int, slot: int, id: String) -> bool:
	if why_not_fit(save, hid, cls, level, slot, id) != "":
		return false
	var c := read(save)
	var row: Array = fitted(save, hid, cls, level)
	row[slot] = id
	# (review of q_chips, decision 10.h) A chip put into the round socket while NONE of the weapon's own slots is open
	# yet (Lv.5-9) writes this weapon's row for the first time, with slot 1 empty: at Lv.10 the weapon would then NOT
	# take its second shape by itself (a written row wins over defaults()), and the player who used the early socket
	# would have to find FIT for a shape everyone else gets. So such a row keeps the first own chip in slot 1: fitted()
	# hides it below its level and shows it from that level on, exactly as an untouched weapon. Once an own slot is
	# open the row is his choice again (taking the shape out at Lv.10 stays taken out).
	if slots(level) == 0:
		row[0] = OWN[0]
	c.fit[Arsenal.key(hid, cls)] = row
	save["chips"] = c
	return true

# what the fight needs: the general chips [{id, every}], the weapon's shape (1-3), whether its
# capstone is in, and whether the Specialty sits in a slot
static func live(save: Dictionary, hid: String, cls: String, level: int) -> Dictionary:
	var out := {"chips": [], "special": false, "form": 1, "cap": false}
	for id in fitted(save, hid, cls, level):
		match String(id):
			"":
				pass
			SPECIAL:
				out.special = true
			"shape2":
				out.form = maxi(int(out.form), 2)
			"shape3":
				out.form = 3
			"cap":
				out.cap = true
			_:
				out.chips.append({"id": String(id), "every": every(String(id), cls, hid)})
	return out

# the SHAPE a chip is drawn in says what kind it is: hex = the weapon's own (and the Specialty),
# tri = it hits harder, dia = it changes where the shot goes, circ = a status or a helper
const SHAPE := {"sure": "tri", "over": "tri", "reaper": "tri", "frag": "tri", "mark": "tri",
	"drill": "dia", "split": "dia", "arc": "dia",
	"cryo": "circ", "fire": "circ", "stun": "circ", "leech": "circ", "guard": "circ", "bounty": "circ"}
static func shape(id: String) -> String:
	return String(SHAPE.get(id, "hex"))

# is there an open, empty slot on this weapon AND a chip that could go into it right now
static func can_fill(save: Dictionary, hid: String, item: String, level: int) -> bool:
	var cls := GearData.weapon_class(item)
	var row: Array = fitted(save, hid, cls, level)
	for i in SLOT_COUNT:
		if not slot_open(level, i) or String(row[i]) != "":
			continue
		for id in offered(save, hid, item):
			if why_not_fit(save, hid, cls, level, i, String(id)) == "":
				return true
	return false
