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
#      it never resets. Its WHOLE result goes to the wanted hero when he is Legendary (2026-12-05, the beacon bundle)
#   6  the odds shown are per hero with rules 1-4 applied (odds()), so the screen is always true
# The gift hero (Sparks) is never dealt shards while the first boss still holds him.
#
# THE STAGE-20 GUARANTEE (section 7): clearing stage 20 the first time marks the next open-10 to complete one
# Uncommon hero you do not own ("guar"); the bay shows "Guaranteed: an Uncommon hero" in place of the odds.
#
# THE BEACON BUNDLE (SETTLED-2026-12-05.md "After the research", item 2: the sure route to a chosen hero):
#   MARKS      every beacon opened gives 1 Beacon Mark (an open-10: 10; tagged beacons too); never expire, never reset
#   STAR DUST  shards a hero at his top star can never use turn into Star Dust, DUST_PER to 1, by themselves
#   THE SHOP   Marks or Star Dust buy shards of ANY hero (not the gift hero before the first boss), MARK_LOT at a time,
#              priced by his rarity (MARK_PRICE). Shards only: a hero joins when his shards are complete.
#
# THE STELLAR BEACON (SETTLED-2026-12-05.md "After the research", item 3; REVIEW-stellar-beacon.md): a second, better
#   beacon, "stellar". Its own odds (STELLAR: no Common, more Epic, a real Legendary chance), its own open-10 bonus
#   (STELLAR_BONUS: always Epic or better), its OWN luck counter (LUCK_EVERY_S, save "sopens"; its Legendary goes whole
#   to a wanted Legendary like the Recruit one), its own crystal price and daily limits. The same pool rules 1-4, the
#   same Marks (1 an open). THE HARD RULE: no hero is ever Stellar-only. Stellar only shifts the odds between heroes the
#   Recruit Beacon already deals (Recruit's SINGLE has every rarity) and the Marks shop sells every hero; stellar_only()
#   lists any hero that breaks it (smoke wants none). Earned rarely: the Week track's last chest (progress.gd), the
#   first clears of Expeditions 2, 6 and 10 (STELLAR_EXP, runs.gd prize).
#   The Platform shows TWO DOORS (door_of): "recruit" (beacon and its Epic / Legendary tags) and "stellar".
#
# Save "beacon": {"opens": n (the luck counter), "wanted": hero id, "guar": 0/1, "day": n, "b1": singles bought
# today, "b10": open-10s bought today, "marks": n, "dust": n, "sopens": n (the Stellar luck counter), "s1" / "s10":
# Stellar singles / open-10s bought today}. The pull history: save "beacon_log" (fair.gd).

const KINDS := ["beacon", "beacon_e", "beacon_l", "stellar"]
const DOORS := ["recruit", "stellar"]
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

# THE STELLAR BEACON's dials (first numbers, BALANCE-PASS DIALS; REVIEW-stellar-beacon.md has the sums). One open:
# [rarity, chance %, shards]. Epic or better 20% (Recruit 6%), Legendary 4% (Recruit 1%), and more shards a result.
const STELLAR := [[2, 40, 8], [3, 40, 8], [4, 16, 8], [5, 4, 10]]
const STELLAR_BONUS := [[4, 85, 12], [5, 15, 12]]   # its open-10's bonus result: always Epic or better
const LUCK_EVERY_S := 40   # its OWN luck counter: a Legendary result (LUCK_SHARDS) every 40 Stellar opens
const PRICE_S_ONE := 120   # crystals (Recruit 50): about 2.4x the price for about 1.7x the shard value, tilted to the rare
const PRICE_S_TEN := 1080
const DAY_S_ONE := 3
const DAY_S_TEN := 1
const STELLAR_EXP := [2, 6, 10]   # the Expedition first clears that pay one (runs.gd prize)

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
		"day": maxi(day0, today), "b1": maxi(int(b.get("b1", 0)), 0) if same_day else 0, "b10": maxi(int(b.get("b10", 0)), 0) if same_day else 0,
		"marks": maxi(int(b.get("marks", 0)), 0), "dust": maxi(int(b.get("dust", 0)), 0),
		"sopens": maxi(int(b.get("sopens", 0)), 0), "s1": maxi(int(b.get("s1", 0)), 0) if same_day else 0, "s10": maxi(int(b.get("s10", 0)), 0) if same_day else 0}

static func _write(save: Dictionary, st: Dictionary) -> void:
	save["beacon"] = st

static func have(save: Dictionary, kind: String = "beacon") -> int:
	return int(Materials.read(save).get(kind, 0))

static func name_of(kind: String) -> String:
	return Materials.name_of(kind)

# the beacon's picture: Luna's icons/beacon_recruit.png (brief 2, cut by tools/cut_beacons.gd), else a stand-in
static func icon() -> Texture2D:
	return UIKit.ic("beacon_recruit", "ic_token")

# THE TWO DOORS: which door a beacon kind opens from ("recruit": the Recruit Beacon and its Epic / Legendary tags)
static func door_of(kind: String) -> String:
	return "stellar" if kind == "stellar" else "recruit"

# the plain beacon a door opens (OPEN, OPEN 10, crystals)
static func kind_of(door: String) -> String:
	return "stellar" if door == "stellar" else "beacon"

# the kinds a door holds (the tagged beacons live inside the Recruit door)
static func door_kinds(door: String) -> Array:
	return ["stellar"] if door == "stellar" else ["beacon", "beacon_e", "beacon_l"]

static func door_name(door: String) -> String:
	return "Stellar" if door == "stellar" else "Recruit"

# a door's picture: Luna's Stellar Beacon (icons/stellar_beacon.png, tools/cut_beacons.gd) or the Recruit Beacon
static func door_icon(door: String) -> Texture2D:
	if door == "stellar":
		return UIKit.ic("stellar_beacon", "beacon_recruit")
	return icon()

# the beacons held in a door (the Recruit door counts its tagged ones too)
static func held_in(save: Dictionary, door: String) -> int:
	var n := 0
	for k in door_kinds(door):
		n += have(save, String(k))
	return n

# a door's odds tables: one open, and the open-10's bonus result
static func table_of(door: String) -> Array:
	return STELLAR if door == "stellar" else SINGLE

static func bonus_of(door: String) -> Array:
	return STELLAR_BONUS if door == "stellar" else BONUS

# THE HARD RULE: heroes a Stellar Beacon can deal that the Recruit Beacon cannot (smoke wants none). A hero the
# Recruit tables never name would be Stellar-only; so would one missing from the Marks shop.
static func stellar_only(save: Dictionary) -> Array:
	var out: Array = []
	var shop := shop_heroes(save)
	for id in Heroes.pool():   # (the released heroes: a new one is checked from his release day on)
		var hid := String(id)
		var in_stellar := false
		for row in STELLAR + STELLAR_BONUS:
			in_stellar = in_stellar or int(row[0]) == Heroes.rarity(hid)
		if not in_stellar:
			continue
		var in_recruit := false
		for row in SINGLE:
			in_recruit = in_recruit or (int(row[0]) == Heroes.rarity(hid) and float(row[1]) > 0.0)
		if not in_recruit or (not shop.has(hid) and not Heroes.gift_locked(save, hid)):
			out.append(hid)
	return out

# the small coloured tag a tagged beacon carries ("" = none)
static func tag_text(kind: String) -> String:
	return String(Heroes.RARITIES[int(TAG[kind]) - 1].name) if TAG.has(kind) else ""

static func tag_color(kind: String) -> Color:
	return Heroes.RARITIES[int(TAG.get(kind, 1)) - 1].color

# opens to the next luck result (1..LUCK_EVERY): "Legendary in 23". Each door keeps its OWN counter (Stellar: LUCK_EVERY_S)
static func luck_every(door: String = "recruit") -> int:
	return LUCK_EVERY_S if door == "stellar" else LUCK_EVERY

static func luck_opens(save: Dictionary, door: String = "recruit") -> int:
	return int(state(save).sopens) if door == "stellar" else int(state(save).opens)

static func luck_left(save: Dictionary, door: String = "recruit") -> int:
	return luck_every(door) - luck_opens(save, door) % luck_every(door)

# who the luck counter's Legendary result goes to: the wanted hero when he is Legendary (and not held by the first
# boss), else "" (it is picked as any Legendary result)
static func luck_hero(save: Dictionary) -> String:
	var w := wanted(save)
	if w != "" and Heroes.rarity(w) == 5 and not Heroes.gift_locked(save, w):
		return w
	return ""

# the short luck line: "Legendary in 7", with the wanted Legendary's name when he gets it ("Legendary in 7: Ember")
static func luck_line(save: Dictionary, door: String = "recruit") -> String:
	var lh := luck_hero(save)
	return ("Legendary in %d: %s" % [luck_left(save, door), String(Heroes.ROSTER[lh].name)]) if lh != "" else ("Legendary in %d" % luck_left(save, door))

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
		for id in Heroes.pool():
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
	for id in Heroes.pool():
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
		if Fair.paid_random_blocked(save):   # the Belgium rule (fair.gd): bought crystals never buy a random result there
			return Fair.BLOCK_TEXT
		if kind != "beacon" and kind != "stellar":
			return "Not for crystals here"
		if buys_left(save, n, kind) <= 0:
			return "Back tomorrow"
		if not DevTools.on and int(save.get("crystals", 0)) < price(n, kind):
			return "Not enough crystals"
		return ""
	if have(save, kind) < n:
		return "Not enough beacons"
	return ""

# the crystal price of `n` (1 or 10) beacons of `kind` ("beacon" or "stellar")
static func price(n: int, kind: String = "beacon") -> int:
	if kind == "stellar":
		return PRICE_S_TEN if n == 10 else PRICE_S_ONE * n
	return PRICE_TEN if n == 10 else PRICE_ONE * n

# how many more can be bought with crystals today (n = 1 or 10), each door its own limits
static func buys_left(save: Dictionary, n: int, kind: String = "beacon") -> int:
	var st := state(save)
	if kind == "stellar":
		return maxi((DAY_S_TEN - int(st.s10)) if n == 10 else (DAY_S_ONE - int(st.s1)), 0)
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
	var door := door_of(kind)
	var stellar := door == "stellar"
	if how == "crystals":
		if not DevTools.on:
			save["crystals"] = int(save.get("crystals", 0)) - price(n, kind)
		var day_key := ("s" if stellar else "b") + ("10" if n == 10 else "1")
		st[day_key] = int(st[day_key]) + 1
	else:
		Materials.add(save, kind, -n)
	var results: Array = []   # [hero id, shards, bonus, tag ("" | "bonus" | "luck" | "guar": the pull history)]
	# the guarantee is read before anything is dealt (the target is the Uncommon you lack with the most shards)
	var target := guarantee_target(save) if n == 10 and kind == "beacon" and int(st.guar) == 1 else ""
	var luck_key := "sopens" if stellar else "opens"   # each door its OWN luck counter
	var every := luck_every(door)
	for i in n:
		st[luck_key] = int(st[luck_key]) + 1
		if TAG.has(kind):
			results.append([_pick(save, r, int(TAG[kind])), TAG_SHARDS, false, ""])
		else:
			var row := _roll(r, table_of(door))
			results.append([_pick(save, r, int(row[0])), int(row[2]), false, ""])
		if int(st[luck_key]) % every == 0:   # rule 5: the luck counter, on top
			var lh := luck_hero(save)   # (the beacon bundle: the whole result to the wanted hero when he is Legendary)
			results.append([lh if lh != "" else _pick(save, r, 5), LUCK_SHARDS, true, "luck"])
	var bonus_hero := ""   # (who the open-10's bonus result went to: the Beacon Platform shows his card last)
	if n == 10:
		var b := _roll(r, bonus_of(door))
		bonus_hero = _pick(save, r, int(b[0]))
		results.append([bonus_hero, int(b[2]), true, "bonus"])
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
				results.append([target, short, false, "guar"])
			guaranteed = target
	st.marks = int(st.marks) + n   # BEACON MARKS: one a beacon opened (the bonus, luck and guarantee results are not opens)
	_write(save, st)
	for res in results:   # THE PULL HISTORY (fair.gd): every result, as dealt
		if String(res[0]) != "":
			Fair.log_result(save, kind, how, String(res[0]), int(res[1]), String(res[3]))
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

# ------------------------------------------------------------------ SPARE SHARDS -> STAR DUST (the beacon bundle, 2026-12-05)
# A hero at the very top (red 5, Gates.MAX_STAR) has no star left to spend shards on. What he holds beyond his
# unbought ability upgrades (Heroes.ABILITY_UP_COST, which are what shards are for) is SPARE: every DUST_PER of them
# turn into one Star Dust BY THEMSELVES (settle_spare: SaveIO.write runs it on every save, and the old-save step of
# save version 8 once). Star Dust buys shards of any hero in the Marks shop. A remainder below DUST_PER stays his.
# (Until 2026-12-05 the spare shards were turned in by hand, ten to a Recruit Beacon, from the Heroes page.)
const DUST_PER := 3
const DUST_NAME := "Star Dust"   # (one word for Rudy to rename)
const MARKS_NAME := "Marks"      # (the short name on buttons; "Beacon Marks" in full)

# shards he holds that no star or ability upgrade can use (0 below red 5 or for a hero you do not own)
static func spare_shards(save: Dictionary, hid: String) -> int:
	var h := Heroes.read(save)
	if not Heroes.ROSTER.has(hid) or not (h.owned.has(hid) or hid == Heroes.DEFAULT):
		return 0
	if Heroes.tier(h, hid) < Gates.MAX_STAR:
		return 0
	return maxi(Heroes.shards(h, hid) - _keep(h, hid), 0)

# the shards his unbought ability upgrades still want
static func _keep(h: Dictionary, hid: String) -> int:
	var keep := 0
	for i in range(Heroes.ability_ups(h, hid), Heroes.ABILITY_UP_COST.size()):
		keep += int(Heroes.ABILITY_UP_COST[i])
	return keep

# turn every hero's spare shards into Star Dust (DUST_PER to 1). Returns the Star Dust made (0 = none). Safe to run
# any number of times: the shards it takes are gone, so nothing is paid twice.
static func settle_spare(save: Dictionary) -> int:
	var hb = save.get("hero", null)
	if typeof(hb) != TYPE_DICTIONARY:
		return 0
	var h := Heroes.read(save)
	var made := 0
	for id in Heroes.pool():
		var hid := String(id)
		if not (h.owned.has(hid) or hid == Heroes.DEFAULT) or Heroes.tier(h, hid) < Gates.MAX_STAR:
			continue
		var n := maxi(Heroes.shards(h, hid) - _keep(h, hid), 0) / DUST_PER
		if n <= 0:
			continue
		h.shards[hid] = Heroes.shards(h, hid) - n * DUST_PER
		made += n
	if made > 0:
		save["hero"] = Heroes.write(h)
		var st := state(save)
		st.dust = int(st.dust) + made
		_write(save, st)
	return made

static func marks(save: Dictionary) -> int:
	return int(state(save).marks)

static func dust(save: Dictionary) -> int:
	return int(state(save).dust)

# ------------------------------------------------------------------ THE MARKS SHOP (the beacon bundle, 2026-12-05)
# Any hero's shards, MARK_LOT at a time, for Marks or Star Dust at the same price, by his RARITY. BALANCE-PASS DIALS.
# First numbers: a Legendary from nothing (160 shards = 32 lots x 6) costs 192 Marks, about 200 opens; an Epic (100)
# 100; a Rare (75) 60; an Uncommon (50) 30; a Common (40) 16 (SETTLED-2026-12-05.md: "about 200 opens earn a
# Legendary from zero; a Common costs a small part of that"). A random open pays about 6.8 shards of SOME hero; a Mark
# buys 0.8 (Legendary) to 2.5 (Common) of the hero you choose: the sure route is slower than luck, never faster.
const MARK_LOT := 5
const MARK_PRICE := [2, 3, 4, 5, 6]   # Marks (or Star Dust) for MARK_LOT shards, by rarity Common .. Legendary
const SHOP_CURS := ["marks", "dust"]
const FULL_TEXT := "Enough shards"   # (below red 5 but already holding every shard to the top)

static func lot_price(hid: String) -> int:
	return int(MARK_PRICE[Heroes.rarity(hid) - 1])

# Marks to unlock a hero from no shards at all (the review's table; smoke checks the Legendary ~200)
static func unlock_price(hid: String) -> int:
	return ceili(float(Heroes.unlock_shards(hid)) / float(MARK_LOT)) * lot_price(hid)

# the heroes in the shop, Legendary first (never the gift hero while the first boss still holds him)
static func shop_heroes(save: Dictionary) -> Array:
	var out: Array = []
	for r in range(Heroes.RARITIES.size(), 0, -1):
		for id in of_rarity(r):
			if not Heroes.gift_locked(save, String(id)):
				out.append(String(id))
	return out

# shards he can still use from the shop: what the rest of him wants (his unlock if he is not yours yet, every star
# left to red 5, his unbought ability upgrades) less what he holds. 0 = none: one more would only turn into Star Dust
# at a loss. (Review fix 2026-12-05: below red 5 there was no limit, so a red-4 hero already holding every shard to
# the top could still be bought for, and the extra came back as Star Dust at 3 to 1.)
static func shop_room(save: Dictionary, hid: String) -> int:
	if not Heroes.ROSTER.has(hid):
		return 0
	var h := Heroes.read(save)
	return maxi(still_wants(h, hid) - Heroes.shards(h, hid), 0)

# every shard he can still use from here: his unlock (not yours yet), the stars left to the top, the ability upgrades
static func still_wants(h: Dictionary, hid: String) -> int:
	var need := _keep(h, hid)
	if not (h.owned.has(hid) or hid == Heroes.DEFAULT):
		need += Heroes.unlock_shards(hid)
	for s in range(Heroes.tier(h, hid) + 1, Gates.MAX_STAR + 1):
		need += int(Gates.need("hero", s, Heroes.element_of(hid)).shards)
	return need

# lots that complete a hero you do not own (0 = he is yours, or his shards are already enough)
static func lots_to_unlock(save: Dictionary, hid: String) -> int:
	var h := Heroes.read(save)
	if h.owned.has(hid) or hid == Heroes.DEFAULT:
		return 0
	return ceili(float(maxi(Heroes.unlock_shards(hid) - Heroes.shards(h, hid), 0)) / float(MARK_LOT))

static func wallet(save: Dictionary, cur: String) -> int:
	return dust(save) if cur == "dust" else marks(save)

# why `lots` lots of his shards cannot be bought with `cur` now ("" = they can)
static func why_not_buy(save: Dictionary, hid: String, lots: int, cur: String) -> String:
	if not Heroes.ROSTER.has(hid) or lots <= 0 or not SHOP_CURS.has(cur):
		return "No such hero"
	if Heroes.gift_locked(save, hid):
		return "Beat the first boss"
	var room := shop_room(save, hid)
	if (lots - 1) * MARK_LOT >= room:   # (no lot past every shard he can still use; the last lot may round over)
		return "Max stars" if Heroes.tier(Heroes.read(save), hid) >= Gates.MAX_STAR else FULL_TEXT
	if wallet(save, cur) < lots * lot_price(hid):
		return "Not enough %s" % (DUST_NAME if cur == "dust" else MARKS_NAME)
	return ""

# BUY `lots` x MARK_LOT of his shards with `cur` ("marks" or "dust"). Changes `save`. {"why"} or {"shards": n,
# "paid": n, "joined": bool}
static func buy_shards(save: Dictionary, hid: String, lots: int, cur: String) -> Dictionary:
	var why := why_not_buy(save, hid, lots, cur)
	if why != "":
		return {"why": why}
	var cost := lots * lot_price(hid)
	var st := state(save)
	st[cur] = int(st[cur]) - cost
	_write(save, st)
	var h := Heroes.read(save)
	var joined := Heroes.gain_shards(save, h, hid, lots * MARK_LOT)
	save["hero"] = Heroes.write(h)
	return {"shards": lots * MARK_LOT, "paid": cost, "joined": joined}
