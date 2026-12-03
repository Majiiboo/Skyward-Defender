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
# the same worth (StageOffers.OFF). Epic Keycards are never sold: Epic pods are earned only.

const DEALS_FROM := 6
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
	return DevTools.on or int(save.get("stage_unlocked", 1)) > DEALS_FROM

# today's three: one coin deal and two crystal deals, by the date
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
	var a: int = absi(d * 7 + 3) % crys.size()
	var b: int = (a + 1 + absi(d * 5) % (crys.size() - 1)) % crys.size()
	return [crys[a], crys[b], coin[absi(d * 3 + 1) % coin.size()]]

static func bought(save: Dictionary) -> Array:
	var s = save.get("deals", {})
	if typeof(s) != TYPE_DICTIONARY or int(s.get("day", -1)) < day():   # "<": a clock set back does not re-open a deal bought "tomorrow"
		return []
	return Array(s.get("bought", []))

static func off_percent(deal: Dictionary) -> int:
	return roundi(100.0 * (1.0 - float(deal.cost) / float(deal.was)))

static func why_not(save: Dictionary, deal: Dictionary) -> String:
	if not open(save):
		return "Opens after stage %d" % DEALS_FROM
	if bought(save).has(String(deal.id)):
		return "Bought today"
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
