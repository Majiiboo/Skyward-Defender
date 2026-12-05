class_name Beacons
extends RefCounted
# RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8, build step 5, 2026-12-04; first numbers, balance later).
# A beacon is a one-use item that only ever gives HERO SHARDS. It is the one way to new heroes.
#   beacon     a Recruit Beacon: one random result (SINGLE)
#   beacon_e   a Recruit Beacon with the "Epic" tag: 15 shards of an Epic hero
#   beacon_l   a Recruit Beacon with the "Legendary" tag: 15 shards of a Legendary hero
# They are materials (materials.gd KINDS), so every reward table, Progress.grant, the reward tiles and
# "where to find it" know them. Open 10 at once: ten results plus a BONUS result that is always Rare or better.
#
# THE RULES (section 8, one line each):
#   1  a Common or Uncommon result goes to a hero of that rarity you do NOT own (shared evenly); when you own
#      them all it goes to their stars (shared evenly by all of that rarity)
#   2  a Rare, Epic or Legendary result: half goes to your WANTED hero if he is of that rarity, the other half is
#      shared evenly by every hero of that rarity (him included)
#   3  one wanted hero, Rare or above, changed any time; it applies to every beacon, the tags and the bonus
#   4  the weekly event's FEATURED hero: his even share is doubled for the week
#   5  the LUCK COUNTER: every 100 opens (an open-10 counts as 10; was 50 before 2026-12-04) pays a Legendary result of 25 shards, on top;
#      it never resets
#   6  the odds shown are per hero with rules 1-4 applied (odds()), so the screen is always true
# The gift hero (Sparks) is never dealt shards while the first boss still holds him.
#
# THE STAGE-20 GUARANTEE (section 7): clearing stage 20 the first time marks the next open-10 to complete one
# Uncommon hero you do not own ("guar"); the bay shows "Guaranteed: an Uncommon hero" in place of the odds.
#
# Save "beacon": {"opens": n (the luck counter), "wanted": hero id, "guar": 0/1, "day": n, "b1": singles bought
# today, "b10": open-10s bought today}.

const KINDS := ["beacon", "beacon_e", "beacon_l"]
# one open: [rarity 1..5, chance %, shards]. Rudy 2026-12-04: Legendary and Epic rarer (was 40/30/20/8/2: Legendary
# halved, Epic a third less, the rest to Common and Rare); the luck counter below now comes every 100 opens (was 50)
const SINGLE := [[1, 42, 8], [2, 30, 6], [3, 22, 6], [4, 5, 5], [5, 1, 5]]
# the open-10's bonus result: always Rare or better (Rudy 2026-12-04: was Rare 60 / Epic 34 / Legendary 6)
const BONUS := [[3, 74, 12], [4, 23, 10], [5, 3, 8]]
const TAG := {"beacon_e": 4, "beacon_l": 5}   # a tagged beacon: its rarity
const TAG_SHARDS := 15
const LUCK_EVERY := 100   # Rudy 2026-12-04: Legendary rarer. Was 50: the counter paid ~85-90% of Legendary shards, so halving the odds alone slowed Ember only ~10%
const LUCK_SHARDS := 25
const WANTED_SHARE := 0.5
const WANTED_FROM := 3   # the wanted hero is Rare or above
# for crystals (decision 8): 50 for one, 450 for ten, at most 10 singles and 2 open-10s a day
const PRICE_ONE := 50
const PRICE_TEN := 450
const DAY_ONE := 10
const DAY_TEN := 2
const GUARANTEE_STAGE := 20
const GUARANTEE_RARITY := 2   # an Uncommon hero

# ------------------------------------------------------------------ the save block
static func state(save: Dictionary) -> Dictionary:
	var b = save.get("beacon", {})
	if typeof(b) != TYPE_DICTIONARY:
		b = {}
	var today := Progress.today()
	# ">=" as every other daily limit (Spin, Deals, the daily quests): a phone clock set back does not hand out a new
	# day, and the later day is kept, so setting the clock forward again does not reset the counts either
	var day0 := int(b.get("day", -1))
	var same_day := day0 >= today
	return {"opens": maxi(int(b.get("opens", 0)), 0), "wanted": String(b.get("wanted", "")), "guar": clampi(int(b.get("guar", 0)), 0, 1),
		"day": maxi(day0, today), "b1": maxi(int(b.get("b1", 0)), 0) if same_day else 0, "b10": maxi(int(b.get("b10", 0)), 0) if same_day else 0}

static func _write(save: Dictionary, st: Dictionary) -> void:
	save["beacon"] = st

static func have(save: Dictionary, kind: String = "beacon") -> int:
	return int(Materials.read(save).get(kind, 0))

static func name_of(kind: String) -> String:
	return Materials.name_of(kind)

# the beacon's picture: Luna's icons/beacon_recruit.png (brief 2, cut by tools/cut_beacons.gd), else a stand-in
static func icon() -> Texture2D:
	return UIKit.ic("beacon_recruit", "ic_token")

# the small coloured tag a tagged beacon carries ("" = none)
static func tag_text(kind: String) -> String:
	return String(Heroes.RARITIES[int(TAG[kind]) - 1].name) if TAG.has(kind) else ""

static func tag_color(kind: String) -> Color:
	return Heroes.RARITIES[int(TAG.get(kind, 1)) - 1].color

# opens to the next luck result (1..LUCK_EVERY): "Legendary in 23"
static func luck_left(save: Dictionary) -> int:
	return LUCK_EVERY - int(state(save).opens) % LUCK_EVERY

# ------------------------------------------------------------------ the wanted and featured hero
static func wanted(save: Dictionary) -> String:
	var w := String(state(save).wanted)
	return w if Heroes.ROSTER.has(w) and Heroes.rarity(w) >= WANTED_FROM else ""

static func can_want(id: String) -> bool:
	return Heroes.ROSTER.has(id) and Heroes.rarity(id) >= WANTED_FROM

static func set_wanted(save: Dictionary, id: String) -> bool:
	if id != "" and not can_want(id):
		return false
	var st := state(save)
	st.wanted = id
	_write(save, st)
	return true

# the heroes that may be wanted (Rare and above), rarest last
static func wantable() -> Array:
	var out: Array = []
	for r in range(WANTED_FROM, Heroes.RARITIES.size() + 1):
		for id in Heroes.ORDER:
			if Heroes.rarity(String(id)) == r:
				out.append(String(id))
	return out

# the event's featured hero while the weekly event runs ("" = none)
static func featured(save: Dictionary) -> String:
	if not Events.open(save):
		return ""
	return Events.featured()

# whether the featured hero's doubling changes any share (a rarity whose results go to him alone - Ember, the only
# Legendary - doubles nothing, so the odds drawer does not claim it)
static func featured_doubles(save: Dictionary) -> bool:
	var fe := featured(save)
	if fe == "":
		return false
	var pl := pool(save, Heroes.rarity(fe))
	if pl.size() < 2:
		return false
	for e in pl:
		if String(e[0]) == fe:
			return true
	return false

# ------------------------------------------------------------------ who gets a result (rules 1-4)
static func of_rarity(r: int) -> Array:
	var out: Array = []
	for id in Heroes.ORDER:
		if Heroes.rarity(String(id)) == r:
			out.append(String(id))
	return out

# [[hero id, chance 0..1], ...] for a result of rarity `r`, every rule applied
static func pool(save: Dictionary, r: int) -> Array:
	var h := Heroes.read(save)
	var every: Array = of_rarity(r).filter(func(id): return not Heroes.gift_locked(save, String(id)))
	if every.is_empty():
		return []
	var even: Array = every
	if r < WANTED_FROM:   # rule 1: the ones you lack first
		var lack: Array = every.filter(func(id): return not (h.owned.has(String(id)) or String(id) == Heroes.DEFAULT))
		if not lack.is_empty():
			even = lack
	var fe := featured(save)
	var wsum := 0.0
	for id in even:
		wsum += 2.0 if String(id) == fe else 1.0
	var w := wanted(save)
	var wants := r >= WANTED_FROM and w != "" and even.has(w)
	var out: Array = []
	for id in even:
		var p := (2.0 if String(id) == fe else 1.0) / wsum
		if wants:
			p = p * (1.0 - WANTED_SHARE) + (WANTED_SHARE if String(id) == w else 0.0)
		out.append([String(id), p])
	return out

# THE ODDS AS SHOWN (rule 6): for a table (SINGLE or BONUS), per rarity: {"r", "p" (the rarity's chance %),
# "n" (shards), "heroes": [[id, chance % of one open]]}
static func odds(save: Dictionary, table: Array = SINGLE) -> Array:
	var out: Array = []
	for row in table:
		var heroes: Array = []
		for e in pool(save, int(row[0])):
			heroes.append([String(e[0]), float(row[1]) * float(e[1])])
		out.append({"r": int(row[0]), "p": float(row[1]), "n": int(row[2]), "heroes": heroes})
	return out

# one hero's chance (%) in one open of `table`
static func chance(save: Dictionary, id: String, table: Array = SINGLE) -> float:
	var p := 0.0
	for o in odds(save, table):
		for e in o.heroes:
			if String(e[0]) == id:
				p += float(e[1])
	return p

# ------------------------------------------------------------------ the stage-20 guarantee
static func guarantee_due(save: Dictionary) -> bool:
	return int(state(save).guar) == 1 and guarantee_target(save) != ""

# the Uncommon hero you do not own with the most shards ("" = you own them all)
static func guarantee_target(save: Dictionary) -> String:
	var h := Heroes.read(save)
	var best := ""
	for id in of_rarity(GUARANTEE_RARITY):
		if h.owned.has(String(id)) or Heroes.gift_locked(save, String(id)):
			continue
		if best == "" or Heroes.shards(h, String(id)) > Heroes.shards(h, best):
			best = String(id)
	return best

static func mark_guarantee(save: Dictionary) -> void:
	var st := state(save)
	st.guar = 1
	_write(save, st)

# ------------------------------------------------------------------ opening
static func _roll(rng: RandomNumberGenerator, table: Array) -> Array:
	var roll := rng.randf() * 100.0
	var acc := 0.0
	for row in table:
		acc += float(row[1])
		if roll < acc:
			return row
	return table[-1]

static func _pick(save: Dictionary, rng: RandomNumberGenerator, r: int) -> String:
	var p := pool(save, r)
	var down := r
	while p.is_empty() and down > 1:   # (no hero of that rarity: the next rarity down)
		down -= 1
		p = pool(save, down)
	if p.is_empty():
		return ""
	var roll := rng.randf()
	var acc := 0.0
	for e in p:
		acc += float(e[1])
		if roll < acc:
			return String(e[0])
	return String(p[-1][0])

# why `n` of `kind` cannot be opened now paying `how` ("have" = beacons held, "crystals"); "" = it can
static func why_not(save: Dictionary, kind: String, n: int, how: String) -> String:
	if not KINDS.has(kind) or not (n == 1 or n == 10):
		return "No such beacon"
	if how == "crystals":
		if kind != "beacon":
			return "Not for crystals here"
		var st := state(save)
		if n == 10 and int(st.b10) >= DAY_TEN:
			return "Back tomorrow"
		if n == 1 and int(st.b1) >= DAY_ONE:
			return "Back tomorrow"
		if not DevTools.on and int(save.get("crystals", 0)) < price(n):
			return "Not enough crystals"
		return ""
	if have(save, kind) < n:
		return "Not enough beacons"
	return ""

static func price(n: int) -> int:
	return PRICE_TEN if n == 10 else PRICE_ONE * n

# how many more can be bought with crystals today (n = 1 or 10)
static func buys_left(save: Dictionary, n: int) -> int:
	var st := state(save)
	return maxi((DAY_TEN - int(st.b10)) if n == 10 else (DAY_ONE - int(st.b1)), 0)

# OPEN `n` (1 or 10) beacons of `kind`, paying `how`. Changes `save` in place: pays, rolls, deals the shards
# (Heroes.gain_shards: a hero whose shards are complete joins at once). Returns the reward for the opening
# (ChestReveal / Rewards): {"items": [{k "shards", hero, n, rarity, bonus?, joined?}], "dealt": {id: n},
# "joined": [ids], "guaranteed": id or ""} or {"why": ...}.
static func open(save: Dictionary, kind: String, n: int, how: String = "have", rng: RandomNumberGenerator = null) -> Dictionary:
	var why := why_not(save, kind, n, how)
	if why != "":
		return {"why": why}
	if how == "crystals" and DevTools.on:
		# dev mode opens for crystals free: the roll is shown, but dealt into a COPY, so no hero joins and no counter
		# moves for real (Settings: "Your real progress stays as it is")
		save = save.duplicate(true)
	var r := rng
	if r == null:
		r = RandomNumberGenerator.new()
		r.randomize()
	var st := state(save)
	if how == "crystals":
		if not DevTools.on:
			save["crystals"] = int(save.get("crystals", 0)) - price(n)
		if n == 10:
			st.b10 = int(st.b10) + 1
		else:
			st.b1 = int(st.b1) + 1
	else:
		Materials.add(save, kind, -n)
	var results: Array = []   # [hero id, shards, bonus]
	# the guarantee is read before anything is dealt (the target is the Uncommon you lack with the most shards)
	var target := guarantee_target(save) if n == 10 and kind == "beacon" and int(st.guar) == 1 else ""
	for i in n:
		st.opens = int(st.opens) + 1
		if TAG.has(kind):
			results.append([_pick(save, r, int(TAG[kind])), TAG_SHARDS, false])
		else:
			var row := _roll(r, SINGLE)
			results.append([_pick(save, r, int(row[0])), int(row[2]), false])
		if int(st.opens) % LUCK_EVERY == 0:   # rule 5: the luck counter, on top
			results.append([_pick(save, r, 5), LUCK_SHARDS, true])
	var bonus_hero := ""   # (who the open-10's bonus result went to: the Beacon Platform shows his card last)
	if n == 10:
		var b := _roll(r, BONUS)
		bonus_hero = _pick(save, r, int(b[0]))
		results.append([bonus_hero, int(b[2]), true])
	var guaranteed := ""
	if n == 10 and kind == "beacon" and int(st.guar) == 1:
		st.guar = 0
		if target != "":
			var got := 0
			for res in results:
				if String(res[0]) == target:
					got += int(res[1])
			var short := Heroes.unlock_shards(target) - Heroes.shards(Heroes.read(save), target) - got
			if short > 0:
				results.append([target, short, false])
			guaranteed = target
	_write(save, st)
	# deal: the shards, then the joins
	var shards := {}
	for res in results:
		if String(res[0]) != "":
			shards[String(res[0])] = int(shards.get(String(res[0]), 0)) + int(res[1])
	var h := Heroes.read(save)
	var joined: Array = []
	for id in shards:
		if Heroes.gain_shards(save, h, String(id), int(shards[id])):
			joined.append(String(id))
	save["hero"] = Heroes.write(h)
	# ONE card a hero, with everything this open dealt him (bug 2026-12-04: the open-10's bonus result was its own
	# card, so a hero dealt by the ten AND the bonus showed twice, "x6 Mirage" with no "Now" and "x12 Mirage Now 18").
	# A hero whose shards include a bonus (or luck) result keeps the bonus look; his amount is his whole total.
	var items: Array = []
	var at := {}
	for res in results:
		var hid := String(res[0])
		if hid == "":
			continue
		if not at.has(hid):
			at[hid] = items.size()
			items.append({"k": "shards", "hero": hid, "n": int(shards[hid]), "rarity": Heroes.rarity_key(hid)})
			if joined.has(hid):
				items[-1]["joined"] = true
		if bool(res[2]):
			items[int(at[hid])]["bonus"] = true
	return {"items": items, "dealt": shards, "joined": joined, "guaranteed": guaranteed, "bonus_hero": bonus_hero}   # ("dealt", not "shards": Rewards.items would count a "shards" block on top of the items)

# ------------------------------------------------------------------ where they come from (first clears)
# a Campaign stage cleared the first time (battle.gd boss_trophy_reward): a planet (10, 20 ... 60) = an
# open-10's worth (10 beacons), a mini-boss (5, 15 ...) = 2, stage 60 also a Legendary-tagged beacon
static func campaign_first(stage: int) -> Dictionary:
	match StageData.boss_kind(stage):
		"boss":
			return {"beacon": 10, "beacon_l": 1} if stage >= StageData.MAX_STAGE else {"beacon": 10}
		"mini":
			return {"beacon": 2}
	return {}

# an Elite boss stage cleared the first time: a mini-boss 1 beacon, a planet an Epic-tagged beacon
static func elite_first(stage: int) -> Dictionary:
	match StageData.boss_kind(stage):
		"boss":
			return {"beacon_e": 1}
		"mini":
			return {"beacon": 1}
	return {}

# ------------------------------------------------------------------ old saves (SaveIO save version 6)
# A save that the hero-progression steps brought over (it carries "hp_convert") gets ONE free open-10 (plan
# section 12): ten beacons. A save already past stage 20 also gets the stage-20 guarantee it can no longer earn.
static func convert_save(save: Dictionary) -> void:
	if int(save.get("hp_convert", 0)) <= 0 or int(save.get("hp_beacons", 0)) > 0:
		return
	save["hp_beacons"] = 1
	Materials.add(save, "beacon", 10)
	if int(save.get("stage_unlocked", 1)) > GUARANTEE_STAGE:
		mark_guarantee(save)

# ------------------------------------------------------------------ SPARE SHARDS (HERO-PROGRESSION-PLAN.md decision 7; LONGEVITY-MAP.md item 3d)
# A hero at the very top (red 5, Gates.MAX_STAR) has no star left to spend shards on. What he holds beyond his
# unbought ability upgrades (Heroes.ABILITY_UP_COST) is SPARE: every SPARE_PER_BEACON of them turn into one Recruit
# Beacon (a tap on the Heroes page, where his shards are shown). The plan said "at the Forge"; it sits beside his
# shard line instead, where a player sees the pile (one place, no second page to learn). First number, balance later.
const SPARE_PER_BEACON := 10

# shards he could turn in now (0 below red 5 or for a hero you do not own)
static func spare_shards(save: Dictionary, hid: String) -> int:
	var h := Heroes.read(save)
	if not Heroes.ROSTER.has(hid) or not Heroes.owned(h, hid):
		return 0
	if Heroes.tier(h, hid) < Gates.MAX_STAR:
		return 0
	var keep := 0   # the ability upgrades still to buy come first (they are what shards are for)
	for i in range(Heroes.ability_ups(h, hid), Heroes.ABILITY_UP_COST.size()):
		keep += int(Heroes.ABILITY_UP_COST[i])
	return maxi(Heroes.shards(h, hid) - keep, 0)

# beacons his spare shards make right now
static func spare_beacons(save: Dictionary, hid: String) -> int:
	return spare_shards(save, hid) / SPARE_PER_BEACON

# turn every full SPARE_PER_BEACON of his spare shards into beacons; returns how many were made (0 = none)
static func turn_in(save: Dictionary, hid: String) -> int:
	var n := spare_beacons(save, hid)
	if n <= 0:
		return 0
	var h := Heroes.read(save)
	h.shards[hid] = Heroes.shards(h, hid) - n * SPARE_PER_BEACON
	save["hero"] = Heroes.write(h)
	Materials.add(save, "beacon", n)
	return n
