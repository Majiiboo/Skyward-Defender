class_name Deals
extends RefCounted
# TODAY'S DEALS (2026-11-10). Three offers that change every day, each a third or more off, each
# buyable once that day. Picked from POOL by the date, so everyone sees the same three and they
# cannot be re-rolled. One of them is always paid in coins, the others in crystals. A reason to
# look into the Store daily and a place for both currencies to go.
# Save "deals": {"day": n, "bought": [ids]}. Opens once stage DEALS_FROM is cleared.
#
# THE ONE PRICE TABLE (REVIEW-economy-2.md, 2026-12-02). Every crystal price in the shops is read off
# the same worth: a crystal is COIN_CR coins (the Store's Coin Pouch), a part or a material is its
# Parts / Materials "crystals" price, a hero shard SHARD_CR, a point of Season XP XP_CR. worth() adds a
# bundle up. A deal's "was" is that worth, its "cost" OFF below it (price_for: rounded down to 5
# crystals, or to 50 coins for a coin deal); smoke checks every row against the rule. Stage offers use
# the same worth, priced in real money (StageOffers.PRICE_BANDS). Epic Keycards are never sold: Epic pods are earned only.

const DEALS_FROM := 18   # (was 6; the first-hour ladder 2026-12-07, Unlocks "deals")
const COIN_CR := 20       # coins a crystal is worth everywhere (the Store's Coin Pouch: 600 coins for 30)
const SHARD_CR := 6       # a hero shard
const XP_CR := 0.2        # a point of Season XP (a 250-XP tier = 50 crystals)
const OFF := 0.34         # a deal is this much below its worth (a third or more off, as the Today hint says)
# "give" = the reward (hero shards go to the hero on duty: "shards_duty"); "cost" in "cur"; "was" = its worth
# (until 2026-12-02: an Epic Keycard for 80; 3 cores for 70 where the Store asked 45; 6,000 coins for 45 = 133 a crystal)
const POOL := [
	{"id": "core_cell", "name": "2 Cores + 4 Cells", "give": {"core": 2, "cell": 4}, "cur": "crystals", "cost": 35,   "was": 54,   "icon": "ic_core"},   # (was 3 Uncommon Keycards: no keycard is sold, five make an Epic one)
	{"id": "cells_cr", "name": "8 Plasma Cells",   "give": {"cell": 8},         "cur": "crystals", "cost": 30,   "was": 48,   "icon": "ic_cell"},
	{"id": "shards",   "name": "12 Hero Shards",   "give": {"shards_duty": 12}, "cur": "crystals", "cost": 45,   "was": 72,   "icon": "mat_shard"},
	{"id": "cores",    "name": "3 Void Cores",     "give": {"core": 3},         "cur": "crystals", "cost": 25,   "was": 45,   "icon": "ic_core"},
	{"id": "coins_big", "name": "3,000 Coins",     "give": {"coins": 3000},     "cur": "crystals", "cost": 95,   "was": 150,  "icon": "ic_coin"},
	{"id": "season_xp", "name": "300 Season XP",   "give": {"season_xp": 300},  "cur": "crystals", "cost": 35,   "was": 60,   "icon": "tab_trophies"},
	{"id": "alloy",    "name": "30 Alloy",         "give": {"alloy": 30},       "cur": "coins",    "cost": 750,  "was": 1200, "icon": "ic_alloy"},
	{"id": "cells",    "name": "8 Plasma Cells",   "give": {"cell": 8},         "cur": "coins",    "cost": 600,  "was": 960,  "icon": "ic_cell"},
	{"id": "core_coin", "name": "Void Core",        "give": {"core": 1},         "cur": "coins",    "cost": 150,  "was": 300,  "icon": "ic_core"},   # (was an Uncommon Keycard for 500 coins: no keycard is sold)
]

# what a bundle is worth in crystals (the one price table above)
static func worth(give: Dictionary) -> float:
	var w := 0.0
	for k in give:
		var key := String(k)
		var v = give[k]
		var n := 0.0
		if typeof(v) == TYPE_DICTIONARY:   # shards: {hero: n}
			for h in v:
				n += float(v[h])
		else:
			n = float(v)
		match key:
			"coins": w += n / float(COIN_CR)
			"crystals": w += n
			"shards", "shards_duty": w += n * float(SHARD_CR)
			"season_xp": w += n * XP_CR
			_: w += n * float(Parts.kind(key).crystals)
	return w

# what a bundle worth `w` crystals costs `off` below it: crystals rounded down to 5, coins (w x COIN_CR) down to 50
static func price_for(w: float, cur: String, off: float = OFF) -> int:
	if cur == "coins":
		return int(floor(w * float(COIN_CR) * (1.0 - off) / 50.0)) * 50
	return int(floor(w * (1.0 - off) / 5.0)) * 5

static func day() -> int:
	return Promotion.day()

static func open(save: Dictionary) -> bool:
	return Unlocks.open(save, "deals")

# today's three: one coin deal and two crystal deals, by the date. The day number seeds a fixed draw, so every
# phone shows the same three and any deal can come up beside any other; the coin deal never sells what a crystal
# deal of the day already sells (the Plasma Cells are in both lists).
# (until 2026-12-02 the picks were (3d+1) mod 3 and 5d mod 5: the coin deal was ALWAYS the Plasma Cells, and the two
# crystal deals always neighbours in POOL, 6 of the 15 pairs in a fixed six-day cycle. Sweep, REVIEW-sweep-store.md)
static func today(d: int = -1) -> Array:
	if d < 0:
		d = day()
	var coin: Array = []
	var crys: Array = []
	for p in POOL:
		if String(p.cur) == "coins":
			coin.append(p)
		else:
			crys.append(p)
	var r := RandomNumberGenerator.new()
	r.seed = d
	var a: int = r.randi_range(0, crys.size() - 1)
	var b: int = (a + r.randi_range(1, crys.size() - 1)) % crys.size()
	var c: int = r.randi_range(0, coin.size() - 1)
	for i in coin.size():
		var cand: Dictionary = coin[(c + i) % coin.size()]
		if Dictionary(cand.give) != Dictionary(crys[a].give) and Dictionary(cand.give) != Dictionary(crys[b].give):
			c = (c + i) % coin.size()
			break
	return [crys[a], crys[b], coin[c]]

static func bought(save: Dictionary) -> Array:
	var s = save.get("deals", {})
	if typeof(s) != TYPE_DICTIONARY or int(s.get("day", -1)) < day():   # "<": a clock set back does not re-open a deal bought "tomorrow"
		return []
	var out: Array = Array(s.get("bought", [])).duplicate()
	if int(s.get("day", -1)) > day():
		# a clock set back shows an earlier day's three OTHER deals: they count as taken too (night round 4)
		for deal in today():
			out.append(String(deal.id))
	return out

static func off_percent(deal: Dictionary) -> int:
	return roundi(100.0 * (1.0 - float(deal.cost) / float(deal.was)))

# a reason no money can fix today ("" = none). Season XP lands only on an open season track with room left:
# Season.add_xp does nothing before stage Season.SEASON_FROM is cleared (the deals open earlier, DEALS_FROM) or
# once all its tiers are reached, and the crystals were taken for nothing (sweep 2026-12-02).
static func locked(save: Dictionary, deal: Dictionary) -> String:
	if Dictionary(deal.give).has("season_xp"):
		if not Season.open(save):
			return "Opens after stage %d" % Season.SEASON_FROM
		if Season.tier(save) >= Season.TIERS:
			return "Season track complete"
		# nearly full: Season.add_xp keeps only what fits, so the rest of what was paid for was lost (night round 2)
		if Season.TIERS * Season.TIER_XP - int(Season.state(save).xp) < int(Dictionary(deal.give).season_xp):
			return "Season track nearly full"
	return ""

static func why_not(save: Dictionary, deal: Dictionary) -> String:
	if not open(save):
		return "Opens after stage %d" % DEALS_FROM
	if bought(save).has(String(deal.id)):
		return "Bought today"
	var lock := locked(save, deal)
	if lock != "":
		return lock
	if not DevTools.on and int(save.get(String(deal.cur), 0)) < int(deal.cost):
		return "%s %s needed" % [UIKit.num(int(deal.cost)), String(deal.cur)]
	return ""

# buy one of today's deals; "" on success
static func buy(save: Dictionary, id: String) -> String:
	for deal in today():
		if String(deal.id) != id:
			continue
		var why := why_not(save, deal)
		if why != "":
			return why
		if not DevTools.on:
			save[String(deal.cur)] = int(save.get(String(deal.cur), 0)) - int(deal.cost)
		var give: Dictionary = Dictionary(deal.give).duplicate()
		if give.has("shards_duty"):
			give["shards"] = {String(Heroes.read(save).selected): int(give.shards_duty)}
			give.erase("shards_duty")
		if give.has("season_xp"):
			Season.add_xp(save, int(give.season_xp))
			give.erase("season_xp")
		Progress.grant(save, give)
		var got := bought(save)
		got.append(id)
		var was = save.get("deals", {})
		save["deals"] = {"day": maxi(day(), int(was.get("day", 0)) if typeof(was) == TYPE_DICTIONARY else 0), "bought": got}
		return ""
	return "Not on offer today"
