class_name HeroChips
# HERO CHIPS (HERO-PROGRESSION-PLAN.md section 6, build step 6): shaped like weapon chips (chips.gd).
# Each perk has ONE fixed rarity, is bought once with coins behind a stage (the same five rarities, prices and
# stages as weapon chips: Chips.RARITY) and fits any hero; one of each perk per hero. Taking one out is free.
# No copies, no dust, no random drops. Slots open with the hero's STAR (1 at star 1 ... 5 at red 3); an Epic or
# Legendary hero arrives with his second slot (Heroes.arrive_slots). Keen Eye is every player's from the start,
# and a hero nobody has touched wears it, so his first slot is never empty.
# No cooldown cuts (Rudy: cooldowns come from levelling), no coins or loot, no healing.
# The fight reads `live` (battle.gd _hero_chips_setup); nothing new is shown on the fight screen.
# Save: "hero_chips" {owned: [ids], fit: {"<hero>": [id x5]}}.

const SLOT_STARS := [1, 2, 5, 6, 8]   # the star each slot opens at (decision 10.h, 10 Dec 2026: the second at 2 stars, it was 3)
const MAX_SLOTS := 5
const STARTER := "keen"

const ORDER := ["keen", "magnet", "plating", "steady", "heavy", "learner", "headstart", "evasive",
	"longburst", "planet", "lastline", "boss", "tap"]
# "pic": the stand-in picture until Luna paints icons/hchip_<id>.png (it is loaded first when there)
# "v": the number the fight uses
const PERKS := {
	"keen": {"name": "Keen Eye", "rarity": "common", "pic": "st_crit", "v": 0.04, "text": "+4% crit chance"},
	"magnet": {"name": "Gem Magnet", "rarity": "common", "pic": "st_magnet", "v": 0.30, "text": "+30% gem pickup range"},
	"plating": {"name": "Thick Plating", "rarity": "common", "pic": "st_hp", "v": 0.08, "text": "+8% max health"},
	"steady": {"name": "Steady Aim", "rarity": "common", "pic": "st_aim", "v": 0.08, "text": "+8% damage while he holds still"},
	"heavy": {"name": "Heavy Hitter", "rarity": "uncommon", "pic": "ic_weak", "v": 0.25, "text": "+25% crit damage"},
	"learner": {"name": "Fast Learner", "rarity": "uncommon", "pic": "st_xp", "v": 0.12, "text": "+12% gem XP: more card picks"},
	"headstart": {"name": "Head Start", "rarity": "uncommon", "pic": "gem_xp", "v": 0.20, "text": "His first card pick comes 20% sooner"},
	"evasive": {"name": "Evasive", "rarity": "uncommon", "pic": "st_def", "v": 0.04, "text": "4% of enemy hits miss him"},
	"longburst": {"name": "Long Burst", "rarity": "epic", "pic": "ic_energy", "v": 0.20, "text": "His ability lasts 20% longer"},
	"planet": {"name": "Planet Hunter", "rarity": "epic", "pic": "modes_planet", "v": 0.10, "text": "+10% damage where his element is strong"},
	"lastline": {"name": "Last Line", "rarity": "epic", "pic": "ic_base", "v": 0.12, "text": "+12% damage to bugs in the lower third of the sky"},
	"boss": {"name": "Boss Breaker", "rarity": "legendary", "pic": "ic_elite", "v": 0.12, "text": "+12% damage to bosses and mini-bosses"},
	"tap": {"name": "Double Tap", "rarity": "mythic", "pic": "st_rate", "v": 7, "text": "An extra shot every 7th volley"},
}

static func def(id: String) -> Dictionary:
	return PERKS.get(id, {})

static func rarity_of(id: String) -> String:
	return String(def(id).get("rarity", "common"))

static func color(id: String) -> Color:
	return Chips.RARITY[rarity_of(id)].col

static func rarity_name(id: String) -> String:
	return String(Chips.RARITY[rarity_of(id)].name)

static func cost(id: String) -> int:
	return 0 if id == STARTER else int(Chips.RARITY[rarity_of(id)].cost)

static func stage_needed(id: String) -> int:
	return int(Chips.RARITY[rarity_of(id)].stage)

static func chip_name(id: String) -> String:
	return String(def(id).get("name", ""))

static func text(id: String) -> String:
	return String(def(id).get("text", ""))

# the text for one hero: Long Burst on an ability that strikes at once (Heroes.INSTANT_ABILITY) makes it hit harder
# and what it leaves last longer (battle.gd _ab_long), and says so
static func text_for(id: String, hid: String) -> String:
	if id == "longburst" and hid != "" and not Heroes.timed_ability(hid):
		var pc := roundi(float(def(id).v) * 100.0)
		return "His ability hits %d%% harder, its effects last %d%% longer" % [pc, pc]
	return text(id)

# Luna's own picture when it is in (icons/hchip_<id>.png), else the stand-in
static func icon_path(id: String) -> String:
	return "res://icons/hchip_%s.png" % id

static func has_art(id: String) -> bool:
	return ResourceLoader.exists(icon_path(id))

static func icon(id: String) -> Texture2D:
	return UIKit.ic("hchip_" + id, String(def(id).get("pic", "st_atk")))

# Luna's empty shield (icons/hchip_frame.png, tools/cut_hchips.gd); null = the drawn outline (gear.gd ChipTile).
# The game tints it by rarity; the emblem sits ON its inner slot, centred at FRAME_EMBLEM_Y of its height and
# FRAME_EMBLEM_W of its width across (the slot measured x 0.22..0.78, y 0.17..0.81; the shield narrows below)
const FRAME_EMBLEM_Y := 0.465
const FRAME_EMBLEM_W := 0.64
static func frame() -> Texture2D:
	return UIKit.ic("hchip_frame")

# the hero chip's outline: a small shield (weapon chips are hexes, triangles, diamonds and circles)
const SHIELD := [Vector2(-0.82, -0.88), Vector2(0.82, -0.88), Vector2(0.84, 0.08), Vector2(0.52, 0.62),
	Vector2(0.0, 0.98), Vector2(-0.52, 0.62), Vector2(-0.84, 0.08)]
static func shield(c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in SHIELD:
		out.append(c + Vector2(p) * r)
	return out

# ---- slots

# how many slots a hero of this star has open (his rarity may bring the second one early)
static func slots_for(hid: String, star: int) -> int:
	var n := 0
	for s in SLOT_STARS:
		if star >= int(s):
			n += 1
	return clampi(maxi(n, Heroes.arrive_slots(hid) if Heroes.ROSTER.has(hid) else 1), 0, MAX_SLOTS)

static func slots(save: Dictionary, hid: String) -> int:
	return slots_for(hid, Heroes.tier(Heroes.read(save), hid))

# the star slot `i` opens at for this hero (an early slot: his arrive star)
static func slot_star(hid: String, i: int) -> int:
	if Heroes.ROSTER.has(hid) and i < Heroes.arrive_slots(hid):
		return mini(int(SLOT_STARS[i]), Heroes.arrive_star(hid))
	return int(SLOT_STARS[clampi(i, 0, MAX_SLOTS - 1)])

# ---- the save

static func _blank() -> Array:
	var r: Array = []
	r.resize(MAX_SLOTS)
	r.fill("")
	return r

static func read(save: Dictionary) -> Dictionary:
	var out := {"owned": [STARTER], "fit": {}}
	var raw = save.get("hero_chips", null)
	if raw is Dictionary:
		var ow = raw.get("owned", [])
		if ow is Array:
			for id in ow:
				if PERKS.has(String(id)) and not out.owned.has(String(id)):
					out.owned.append(String(id))
		var ft = raw.get("fit", {})
		if ft is Dictionary:
			for k in ft:
				var row := _blank()
				if ft[k] is Array:
					for i in mini(ft[k].size(), MAX_SLOTS):
						var id := String(ft[k][i])
						if PERKS.has(id) and not row.has(id):
							row[i] = id
				out.fit[String(k)] = row
	return out

static func owned(save: Dictionary, id: String) -> bool:
	return PERKS.has(id) and (read(save).owned.has(id) or DevTools.on)

# what a hero wears before anyone touched his slots: Keen Eye
static func defaults() -> Array:
	var r := _blank()
	r[0] = STARTER
	return r

# his five slots ("" = empty); a slot his star has not opened reads empty
static func fitted(save: Dictionary, hid: String) -> Array:
	var c := read(save)
	var row: Array = c.fit[hid] if c.fit.has(hid) else defaults()
	var n := slots(save, hid)
	var out := _blank()
	for i in mini(n, MAX_SLOTS):
		var id := String(row[i])
		if id != "" and (owned(save, id)):
			out[i] = id
	return out

static func why_not_buy(save: Dictionary, id: String) -> String:
	if not PERKS.has(id):
		return "Not for sale"
	if read(save).owned.has(id):
		return "Owned"
	if DevTools.on:
		return ""
	if int(save.get("stage_unlocked", 1)) <= stage_needed(id):
		return "Clear stage %d" % stage_needed(id)
	if int(save.get("coins", 0)) < cost(id):
		return "%d coins" % cost(id)
	return ""

static func buy(save: Dictionary, id: String) -> bool:
	if why_not_buy(save, id) != "":
		return false
	if DevTools.on:
		return true   # dev mode: every chip is his already (owned) and nothing free is kept for when it is off
	var c := read(save)
	save["coins"] = int(save.get("coins", 0)) - cost(id)
	c.owned.append(id)
	save["hero_chips"] = c
	return true

# "" when this perk may go into that slot of that hero
static func why_not_fit(save: Dictionary, hid: String, slot: int, id: String) -> String:
	if slot < 0 or slot >= MAX_SLOTS:
		return "No such slot"
	if slot >= slots(save, hid):
		return "Opens at %s" % Gates.step_name(slot_star(hid, slot))
	if id == "":
		return ""
	if not owned(save, id):
		return "Not bought"
	var row := fitted(save, hid)
	for i in row.size():
		if i != slot and String(row[i]) == id:
			return "In another slot"
	return ""

# put a perk into a slot ("" takes it out)
static func fit(save: Dictionary, hid: String, slot: int, id: String) -> bool:
	if why_not_fit(save, hid, slot, id) != "":
		return false
	var c := read(save)
	var row: Array = (c.fit[hid] as Array).duplicate() if c.fit.has(hid) else defaults()
	var now := fitted(save, hid)
	for i in MAX_SLOTS:   # a slot his star has not opened keeps what it had (it comes back with the star)
		if i < slots(save, hid):
			row[i] = now[i]
	row[slot] = id
	c.fit[hid] = row
	save["hero_chips"] = c
	return true

# an open, empty slot AND a perk he has that could go into it
static func can_fill(save: Dictionary, hid: String) -> bool:
	var row := fitted(save, hid)
	var free := false
	for i in slots(save, hid):
		if String(row[i]) == "":
			free = true
	if not free:
		return false
	for id in ORDER:
		if owned(save, String(id)) and not row.has(String(id)):
			return true
	return false

# ---- the fight

# what the fight needs, as plain numbers (0 = not fitted)
static func live(save: Dictionary, hid: String) -> Dictionary:
	var out := {"crit": 0.0, "magnet": 0.0, "hp": 0.0, "still": 0.0, "crit_dmg": 0.0, "xp": 0.0, "first_pick": 0.0,
		"evade": 0.0, "ability": 0.0, "planet": 0.0, "low": 0.0, "boss": 0.0, "tap": 0}
	var key := {"keen": "crit", "magnet": "magnet", "plating": "hp", "steady": "still", "heavy": "crit_dmg", "learner": "xp",
		"headstart": "first_pick", "evasive": "evade", "longburst": "ability", "planet": "planet", "lastline": "low", "boss": "boss"}
	for id in fitted(save, hid):
		var sid := String(id)
		if sid == "":
			continue
		if sid == "tap":
			out.tap = int(def(sid).v)
		elif key.has(sid):
			out[key[sid]] = float(def(sid).v)
	return out
