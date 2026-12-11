extends Control
# THE STORE (SETTLED-2026-12-07.md "Store"; REVIEW-store.md). Five top tabs (TAB_NAMES), a tab with nothing in it hidden:
#   Pods      the daily gift card (the 30-day track in its drawer), the three Supply Pods as wide cards (Keycards, a free
#             Uncommon open a day, the counters), the Beacons link, the real-money stage bundles (StageOffers: one-time
#             tiles that appear when earned and go when bought; not shown while BuildInfo.REAL_PURCHASES is off), and
#             "Have a code?" small at the foot.
#   Supplies  ONE scrolling page of time-boxed sections, each header saying how long is left ("Ends in 6 h 12 m"):
#             Today (the free Daily Pack first, the spin, the deals), This week (the free Weekly Pack), This month (the
#             Season Pass banner, the free Monthly Pack), then Coins, Fuel, Parts, Special parts.
#   Looks     hero skins and colourways: a tile opens a small preview sheet that buys in place (crystals or Look Shards).
#   Crystals  everything sold for real money: the Starter Pack, six crystal packs (each with a first-buy bonus), the
#             Speed Pack. "Coming soon" while real purchases are off.
#   Event     the event store (tokens from the weekly event), only while the event is live.
# ONE TILE everywhere (_tile_sq): 3 across, one height, the name on top, the picture with its count in the corner, the
# limit under it ("1/1 today"), one price pill, a "?" peek on anything with contents. Wide cards only for showcase
# things (the pods, the Season Pass, the Starter Pack). Honest prices: a "was" only where it is a real price (honest_was).
# Every free timer turns at 00:00 UTC (a day, a week, a 30-day month: free_left_s). Every reward goes through
# Progress.grant. Keycards are materials (materials.gd key_u / key_e).

# THE COIN PACKS (Supplies > Coins; six sizes since 2026-12-04, were two). The rate grows a little with the size,
# 20 coins a crystal (Deals.COIN_CR, the Pouch) up to about 24.7 (smoke: never below the table, at most a quarter
# above it, and never lower than the smaller pack). Balance is deferred: the two old packs keep their numbers.
# (The Speed Pack is sold in ONE place since 7 Dec: Crystals, for real money. Its 300-crystal copy here is gone.)
const OFFERS := [
	{"id": "coins_s", "name": "Coin Pouch", "text": "+600 coins", "price": 30, "reward": {"coins": 600}, "color": "rare"},
	{"id": "coins_m", "name": "Coin Bag", "text": "+1,250 coins", "price": 60, "reward": {"coins": 1250}, "color": "rare"},
	{"id": "coins_l", "name": "Coin Crate", "text": "+2,000 coins", "price": 90, "reward": {"coins": 2000}, "color": "epic"},
	{"id": "coins_xl", "name": "Coin Chest", "text": "+4,500 coins", "price": 200, "reward": {"coins": 4500}, "color": "epic"},
	{"id": "coins_xxl", "name": "Coin Sack", "text": "+9,600 coins", "price": 400, "reward": {"coins": 9600}, "color": "legendary"},
	{"id": "coins_max", "name": "Coin Hoard", "text": "+18,500 coins", "price": 750, "reward": {"coins": 18500}, "color": "legendary"},
]
# KEY CHESTS. A roll's "ess" = that many essences of the element the selected planet is weak to;
# "gear" = a gear copy of the selected stage's set at that rarity (both resolved when opened).
const DAY_S := 86400
# THE COUNTERS (REVIEW-pods.md, 2026-12-01; Rudy: "after many Uncommon pods you get something Epic, after many
# Epic pods something Legendary"). Each number is ONE dial:
#   POD_COUNTER  every Nth open of that pod pays its BONUS FIND (one grade up) in place of the usual roll
#                (was 10 and 10: an Epic find every tenth free open made Epic things ordinary)
#   POD_LUCKY    the chance that ANY open is a bonus find anyway (the surprise; it does not move the counter)
# Opens already counted in an old save stay counted (the counter is opens modulo N).
const POD_COUNTER := {"u": 50, "e": 30}
const POD_LUCKY := {"u": 0.02, "e": 0.01}
const KEY_CHESTS := {
	"u": {"name": "Uncommon Pod", "color": "rare", "key": "key_u", "crystals": 40, "free": true, "icon": "ic_chest_u", "pity": POD_COUNTER["u"],
		"pity_text": "an Epic find", "pity_reward": {"key_e": 1, "core": 1, "ess": 1, "gear": "epic"},
		"rolls": [[45, {"coins": 600}], [22, {"alloy": 6}], [15, {"cell": 2}], [12, {"barrel": 1, "rotor": 1}], [6, {"cell": 3}]],   # (no crystals in the Uncommon Pod: day one is a sure 60, REVIEW-pods.md)
		"extra_n": 2, "extras": [{"coins": 150}, {"coins": 250}, {"alloy": 2}, {"barrel": 1}, {"rotor": 1}, {"suitpatch": 1}], "beacon_roll": [3, {"beacon": 1}]},
	# EPIC PODS ARE EARNED ONLY (2026-12-02, REVIEW-economy-2.md): "crystals" 0 = no crystal open; only an Epic
	# Keycard opens it (boss first clears, Elite, the event track, the free season track, star chests, the counter)
	"e": {"name": "Epic Pod", "color": "epic", "key": "key_e", "crystals": 0, "free": false, "icon": "ic_chest_e", "pity": POD_COUNTER["e"],
		"pity_text": "a Legendary find", "pity_reward": {"core": 3, "ess": 3, "gear": "legendary", "crystals": 150},
		"rolls": [[32, {"coins": 2500}], [24, {"cell": 5}], [16, {"core": 1}], [16, {"ess": 1}], [12, {"crystals": 80}]],
		"extra_n": 3, "extras": [{"coins": 600}, {"coins": 900}, {"alloy": 5}, {"cell": 1}, {"rotor": 2}, {"barrel": 2}, {"suitpatch": 2}], "beacon_roll": [25, {"beacon": 2}]},
	"l": {"name": "Legendary Pod", "color": "legendary", "key": "", "crystals": 300, "free": false, "icon": "ic_chest_l", "pity": 0,
		"rolls": [[38, {"coins": 6000, "core": 2}], [30, {"ess": 3}], [22, {"gear": "legendary"}], [10, {"crystals": 400}]],
		"extra_n": 4, "extras": [{"coins": 1500}, {"coins": 2200}, {"cell": 3}, {"core": 1}, {"lens": 1}, {"alloy": 10}, {"servojoint": 1}]},
}
const CHEST_ORDER := ["u", "e", "l"]
# the free packs: claimable once a UTC day, week or 30-day month (`every` picks which: free_left_s). ("paid" is the old
# line of a paid part that was never sold; not shown.)
const PACKS_FREE := [
	{"id": "daily", "name": "Daily Pack", "every": DAY_S, "free": {"coins": 300, "alloy": 3, "fuel": Energy.DAILY_PACK_FUEL}, "paid": "Coins x3 + Alloy", "color": "rare"},
	{"id": "weekly", "name": "Weekly Pack", "every": 7 * DAY_S, "free": {"cell": 3, "key_u": 2}, "paid": "Cores + Plasma Cells", "color": "epic"},   # (paid part was "+ an Epic Keycard", then "+ 5 Uncommon Keycards": no keycard is sold)
	{"id": "monthly", "name": "Monthly Pack", "every": 30 * DAY_S, "free": {"crystals": 20, "core": 1, "ess": 1}, "paid": "Crystals x300 + a Legendary pod", "color": "legendary"},
]
# THE LAUNCH BUILD SELLS NOTHING FOR REAL MONEY (2026-11-25, for the Google Play release): while this is
# false the real-money packs below, the "paid part" of the weekly pack and every "opens with the Google
# Play release" line are not shown at all. A store page must not show prices nobody can pay. Set it true
# only once Google Play Billing is wired in. The switch lives in BuildInfo.REAL_PURCHASES (2026-12-02): the
# crystal pack tiles below (both pages) are not built at all while it is off.
const REAL_MONEY := BuildInfo.REAL_PURCHASES
# placeholder prices until Google Play Billing; one of Luna's five crystal piles per size.
# THE RATE GROWS WITH THE SIZE (2026-12-02, REVIEW-economy-2.md; smoke checks it): 61, 66, 72, 80, 90 crystals
# a dollar, so "best value" is the best value (it was 64 a dollar, and the $0.99 pack the best at 81). The
# one-time Starter Pack (1,500 coins = 75 crystals at Deals.COIN_CR, + 100) is about 88 a dollar.
# SIX CRYSTAL PACKS (2026-12-04, Rudy: everything that is real money in its own tab): the standard price points
# $0.99 .. $99.99; the $99.99 pack (10,000, 100 a dollar) is the new "best value". Each tile shows its BONUS against
# 60 crystals a dollar (pack_bonus): none, +10%, +20%, +33%, +50%, +67%.
const PACKS := [
	["Starter Pack", "1,500 coins + 100 crystals", "$1.99"], ["Crystals x60", "premium currency", "$0.99"],
	["Crystals x330", "premium currency", "$4.99"], ["Crystals x720", "premium currency", "$9.99"],
	["Crystals x1600", "premium currency", "$19.99"], ["Crystals x4500", "premium currency", "$49.99"],
	["Crystals x10000", "best value", "$99.99"],
	["Speed Pack", "x2 game speed forever", "$2.99"],
]
const PACK_BASE := 60   # crystals a (rounded-up) dollar with no bonus: the $0.99 pack

# THE FIRST-BUY BONUS (SETTLED-2026-12-07.md): the first time a crystal pack is bought it pays its own crystals again,
# once ("First time: +60, once"). Save "crystal_first": [pack ids already bought]. The line shows only while crystals
# are really sold (or Fair.preview); deliver_pack is what the billing path calls once a purchase went through.
static func pack_amount(name: String) -> int:
	return int(name.get_slice("x", 1)) if name.begins_with("Crystals x") else 0

static func pack_id(amount: int) -> String:
	return "crystals_%d" % amount

static func first_bonus(save: Dictionary, amount: int) -> int:
	var got = save.get("crystal_first", [])
	if typeof(got) == TYPE_ARRAY and Array(got).has(pack_id(amount)):
		return 0
	return amount

static func first_shown() -> bool:
	return BuildInfo.REAL_PURCHASES or Fair.preview

# a crystal pack bought for real money: its crystals, plus the first-buy bonus the first time. Returns what it paid.
static func deliver_pack(save: Dictionary, amount: int) -> Dictionary:
	var bonus := first_bonus(save, amount)
	var got: Array = Array(save.get("crystal_first", [])) if typeof(save.get("crystal_first", [])) == TYPE_ARRAY else []
	if not got.has(pack_id(amount)):
		got.append(pack_id(amount))
	save["crystal_first"] = got
	var r := {"crystals": amount + bonus}
	Progress.grant(save, r)
	return r

# a crystal pack's bonus in percent against PACK_BASE a dollar ("$4.99" and 330 -> 10)
static func pack_bonus(amount: int, price: String) -> int:
	var base := ceili(float(price.trim_prefix("$"))) * PACK_BASE
	return maxi(roundi(100.0 * (float(amount) / float(maxi(base, 1)) - 1.0)), 0)

# Luna's crystal piles (store2 crystals_1..5): one crystal, a handful, a small pile, a big pile, a heap
static func crystal_pile(n: int) -> Texture2D:
	var k := 1 if n < 150 else (2 if n < 500 else (3 if n < 1000 else (4 if n < 2500 else 5)))
	if n >= 8000 and ResourceLoader.exists("res://icons/crystals_6.png"):   # the biggest pack's own picture, once Luna has painted it (w1_store ask; until then it shares the heap)
		k = 6
	return UIKit.ic("crystals_%d" % k, "ui_crystal")

# a fixed amount or price on a Store tile, in full with a thousands comma ("1,250", "18,500", "10,000"), so every pack
# on one screen reads in the same style (UIKit.num turned only the biggest into "18.5k" / "10.0k"; the wallet keeps k)
static func full_num(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out

# Redeem codes (upper case). Add a code here to give everyone something free.
const CODES := {
	"SKYBOUND": {"coins": 500, "crystals": 20},
	"WELCOME": {"coins": 300},
	"LUNA": {"crystals": 30},
}
# Upgrade parts for crystals, at the same rate crystals stand in for missing parts
# (Parts.KINDS crystals), so buying them is a shortcut, never a better deal.
const PART_DEALS := [{"kind": "alloy", "n": 5}, {"kind": "cell", "n": 3}, {"kind": "core", "n": 1}]
const PART_COLOR := {"alloy": "rare", "cell": "epic", "core": "legendary"}
# the material lines for crystals (Materials.KINDS crystals x n). NO KEYCARD IS SOLD (2026-12-02, round 3): five Uncommon
# Keycards make an Epic one at the Forge, so a bought Uncommon key was an Epic Pod for about 200 crystals.
const SPECIALTY := [{"kind": "ess", "n": 1, "color": "legendary"}, {"kind": "barrel", "n": 3, "color": "rare"}, {"kind": "rotor", "n": 3, "color": "rare"}, {"kind": "lens", "n": 1, "color": "epic"}]

# THE TOP TABS (SETTLED-2026-12-07.md: six tabs became five). A tab with nothing in it is hidden, not greyed (Looks
# before a look is on sale, Event while no event is live). NAMES ONLY, no tab icons: five names fill the strip.
const TAB_NAMES := ["Pods", "Supplies", "Looks", "Crystals", "Event"]
const T_PODS := 0
const T_SUPPLIES := 1
const T_LOOKS := 2
const T_CRYSTALS := 3
const T_EVENT := 4
# THE OLD TAB NUMBERS STILL WORK (root meta "store_tab": Home's coin and crystal taps, the Home pods, the quests' and
# "where do I get this" Go buttons, the event page): 0 Store, 1 Offers, 2 Supplies, 3 Looks, 4 Crystals, 5 Event, mapped
# here. Offers' sections went to Supplies (Weekly, Monthly) and to Pods (Stage); "offers_tab" 1 / 2 / 3 opens that
# section. A tab can also be asked for by name ("Pods", "Supplies" ...).
const OLD_TAB := [T_PODS, T_SUPPLIES, T_SUPPLIES, T_LOOKS, T_CRYSTALS, T_EVENT]
const OLD_OFFERS := {1: "Week", 2: "Month", 3: "Stage"}

static func tab_of(v) -> int:
	if typeof(v) == TYPE_STRING or typeof(v) == TYPE_STRING_NAME:
		var nm := String(v).capitalize()
		var alias := {"Store": T_PODS, "Offers": T_SUPPLIES}
		if alias.has(nm):
			return int(alias[nm])
		return maxi(TAB_NAMES.find(nm), 0)
	return int(OLD_TAB[clampi(int(v), 0, OLD_TAB.size() - 1)])

var tab := 0
var _returning := false   # (w2_polish 1) built by a Back from a page the Store sent him to: lists where they were left
var d := {}
var _page: VBoxContainer
var _tab_pages: Array[VBoxContainer] = []   # one list per main tab (phase 2: kept in a TabPager)
var _pager: TabPager
var _wallet: HBoxContainer
var _tabs_row: HBoxContainer
var _gift_btn: Button   # the daily gift (tips)
# ONE GOLD THING A SCREEN (DESIGN-BAR; sweep 2026-12-02: today's gift, a 30-day prize and a pod's OPEN were all gold
# at once). Each fill hands out the gold top-down: the first thing to do now takes it, the next ones wear the dark
# button (a waiting prize keeps a gold edge and gold words). Claim one and the gold moves on to the next.
var _gold_left := true
# FREE IS THE GOLD BUTTON (Rudy 2026-12-03, mock-up B): a ready FREE claim takes the page's gold (the pod's FREE, a
# pack's or the spin's FREE pill); any other ready thing on that page is the dark button with gold words / a gold
# edge, never mint. On the Store tab a ready pod FREE outranks today's gift square and a waiting 30-day prize (they
# sit above it, so the fill reserves the gold for it first); with no pod FREE ready the gift takes it as before.
var _gold_pod := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)   # the living planet wallpaper behind the page
	d = Progress.read()
	_build()
	_fade_in_overlay()
	_day_watch()

# A NEW UTC DAY WHILE THE STORE IS OPEN: the daily gift, the Daily Pack, the Spin and today's deals turn at 00:00 UTC,
# but a day turning does not write the save, so nothing marked the pages stale (the gift card kept "taken", the Spin
# "Back tomorrow"; only the sale clock refilled Supplies, and only once the sale was open). One clock for the page:
# every page already built is refilled in place (the list where it was) and the tab dots are repainted.
var _day_seen := -1

func _day_watch() -> void:
	_day_seen = Progress.today()
	var t := Timer.new()
	t.name = "DayWatch"
	t.wait_time = 20.0
	t.autostart = true
	add_child(t)
	t.timeout.connect(_day_check)

func _day_check() -> void:
	if Progress.today() == _day_seen:
		return
	_day_seen = Progress.today()
	d = Progress.read()
	for i in _tab_pages.size():
		if (_tab_pages[i] as Control).get_child_count() > 0:   # (a page not built yet is built fresh when first seen)
			_prep_tab(i, false)
	_fill_frame()

# ------------------------------------------------------------------ the rules (static: Home uses them too)
static func now_s() -> int:
	return int(Time.get_unix_time_from_system())

static func _free_block(save: Dictionary) -> Dictionary:
	var f = save.get("store_free", {})
	return f if typeof(f) == TYPE_DICTIONARY else {}

# seconds until the free open / claim `key` is ready again (0 = ready)
# THE LONGER GAME (2026-12-01, REVIEW-economy.md): the Store was over-generous.
#   FREE_EVERY  the free Epic Pod comes once a WEEK, not once a day (it alone was 24 crystals and 2,700 coins a day)
#   FREE_FROM   the free Epic Pod, the Weekly Pack and the Monthly Pack wait until stage 10 is cleared: the
#               first Store visit (minute 6) no longer hands out 1,900 coins and 120 crystals. The daily
#               gift, the Daily Pack and the free Uncommon Pod are there from the start.
# Both are applied HERE, whatever `every` a caller passes, so no page has to know.
# REVIEW-pods.md (2026-12-01): the Epic Pod has NO free open any more (KEY_CHESTS "e" free = false), so its
# entries left these two tables; the Daily Pack no longer holds a Keycard and the Weekly Pack holds two
# Uncommon ones (Epic Keycards are earned: boss first clears, the event track, the season, star chests).
const FREE_EVERY := {}
const FREE_FROM := {"pack_weekly": 17, "pack_monthly": 17}   # (was 10; the first-hour ladder 2026-12-07: with the Season Pass, Unlocks "packs")
const LOCKED_S := 2000000000   # "not yet": left_text() reads it as the stage that opens it
const WEEK_S := 7 * DAY_S      # (= Events.WEEK_S: the event week)
const MONTH_S := 30 * DAY_S    # (= Season.SEASON_S: the season's 30 days)

static func free_locked(save: Dictionary, key: String) -> bool:
	return FREE_FROM.has(key) and not Unlocks.open(save, "packs")   # (Unlocks: dev mode, and a save that had them before the ladder keeps them)

# EVERY FREE TIMER TURNS AT 00:00 UTC (SETTLED-2026-12-07.md, 7 Dec; until then the Daily Pack and the free pod waited a
# rolling 24 h from the claim while the gift, the spin and the deals turned at midnight). A claim is good for its UTC
# period: the day, the event week (Events.week) or the season's 30 days (Season.number), picked by `every`. The next
# turn is never later than the old rolling wait, so a save that claimed before this change waits less, never more.
static func period_s(every: int) -> int:
	if every >= MONTH_S:
		return MONTH_S
	return WEEK_S if every >= WEEK_S else DAY_S

static func free_left_s(save: Dictionary, key: String, every: int) -> int:
	if free_locked(save, key):
		return LOCKED_S
	var t := int(_free_block(save).get(key, 0))
	if t <= 0:
		return 0
	var p := period_s(int(FREE_EVERY.get(key, every)))
	return maxi(0, (t / p + 1) * p - now_s())

# how long a time-boxed section of Supplies has left: "6 h 12 m", "3 d 4 h", "12 m" (a DURATION, never a clock time)
static func dur_text(s: int) -> String:
	s = maxi(s, 0)
	if s >= DAY_S:
		return "%d d %d h" % [s / DAY_S, (s % DAY_S) / 3600]
	if s >= 3600:
		return "%d h %d m" % [s / 3600, (s % 3600) / 60]
	return "%d m" % maxi(1, s / 60)

# seconds left in the period that holds now ("Today" / "This week" / "This month")
static func period_left_s(p: int) -> int:
	return p - now_s() % p

static func _mark_free(save: Dictionary, key: String) -> void:
	var f := _free_block(save)
	f[key] = now_s()
	save["store_free"] = f

static func left_text(s: int) -> String:
	if s >= LOCKED_S:
		return "stage %d" % Unlocks.stage_of("packs")   # ("Free in stage 17": held until that stage is cleared, FREE_FROM)
	if s >= DAY_S:
		return "%dd %dh" % [s / DAY_S, (s % DAY_S) / 3600]
	return "%dh %02dm" % [s / 3600, (s % 3600) / 60] if s >= 3600 else "%dm" % maxi(1, s / 60)

static func opens_of(save: Dictionary, tier: String) -> int:
	var o = save.get("chest_opens", {})
	return int(o.get(tier, 0)) if typeof(o) == TYPE_DICTIONARY else 0

# "ess" and "gear" entries become real rewards for the selected stage
static func resolve(save: Dictionary, reward: Dictionary, rng: RandomNumberGenerator = null) -> Dictionary:
	var out := {}
	var stage := clampi(int(save.get("selected_stage", 1)), 1, StageData.MAX_STAGE)
	for k in reward:
		if k == "ess":
			out[Materials.essence_of(String(Heroes.family(stage).weak))] = int(reward[k])
		elif k == "gear":
			var r := rng if rng != null else RandomNumberGenerator.new()
			if rng == null:
				r.randomize()
			out["coins"] = int(out.get("coins", 0)) + GearData.drop_coins(String(reward[k])) * 2   # weapon copies are gone (Arsenal): a chest's weapon is a pile of coins
		elif k == "coins":
			out["coins"] = int(out.get("coins", 0)) + int(reward[k])
		else:
			out[k] = reward[k]
	return out

# the odds line of a chest: "45% 600 coins · 22% 6 Alloy ..."
static func odds_text(c: Dictionary) -> String:
	var bits: Array = []
	for r in c.rolls:
		bits.append(("%d%% %s" % [int(r[0]), roll_text(r[1])]))
	if c.has("beacon_roll"):   # the beacon roll comes on top of the main roll
		bits.append("+ %d%% %s" % [int(c.beacon_roll[0]), roll_text(c.beacon_roll[1])])
	return "  ·  ".join(bits)

# the same line for a wrapping label: no line break inside one item, and never a line that starts with the dot
static func odds_wrap(c: Dictionary) -> String:
	var bits: Array = []
	for b in odds_text(c).split("  ·  "):
		bits.append(String(b).replace(" ", " "))
	return "  ·  ".join(bits)

static func roll_text(reward: Dictionary) -> String:
	var bits: Array = []
	for k in reward:
		if k == "ess":
			bits.append("%d essence" % int(reward[k]))
		elif k == "gear":
			bits.append("%s coins" % UIKit.num(GearData.drop_coins(String(reward[k])) * 2))
		elif k == "coins" or k == "crystals":
			bits.append("%s %s" % [UIKit.num(int(reward[k])), k])
		else:
			bits.append("%d %s" % [int(reward[k]), Parts.kind(String(k)).name])
	return " + ".join(bits)

# Open key chest `tier` paying `how` ("free", "key" or "crystals"). Changes `save` in place.
# Returns the reward (resolved and granted; "pity": true when the pity item came), or {"why": ...}.
static func chest_open_in(save: Dictionary, tier: String, how: String, rng: RandomNumberGenerator = null) -> Dictionary:
	if not KEY_CHESTS.has(tier):
		return {"why": "No such pod"}
	var c: Dictionary = KEY_CHESTS[tier]
	if how == "free":
		if not c.free or free_left_s(save, "chest_" + tier, DAY_S) > 0:
			return {"why": "The free open is not ready"}
		_mark_free(save, "chest_" + tier)
	elif how == "gift":   # a prize (Monthly day 21): nothing to pay
		pass
	elif how == "key":
		if String(c.key) == "" or int(Materials.read(save).get(c.key, 0)) <= 0:
			return {"why": "No %s" % Materials.name_of(String(c.key))}
		Materials.add(save, String(c.key), -1)
	else:
		if int(c.crystals) <= 0:   # earned only (the Epic Pod): no crystal open, not even in dev mode
			return {"why": "Opens with a %s" % Materials.name_of(String(c.key))}
		if Fair.paid_random_blocked(save):   # the Belgium rule (fair.gd): a pod is a random result; Keycards and the free open still work
			return {"why": Fair.BLOCK_TEXT}
		if int(save.get("crystals", 0)) < int(c.crystals) and not DevTools.on:
			return {"why": "Not enough crystals"}
		if not DevTools.on:
			save["crystals"] = int(save.get("crystals", 0)) - int(c.crystals)
	var o = save.get("chest_opens", {})
	if typeof(o) != TYPE_DICTIONARY:
		o = {}
	o[tier] = int(o.get(tier, 0)) + 1
	save["chest_opens"] = o
	var r := rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		r.randomize()
	var reward: Dictionary
	var pity := int(c.pity) > 0 and int(o[tier]) % int(c.pity) == 0
	# the surprise: any open can be a bonus find (it does not move the counter)
	var lucky := not pity and c.has("pity_reward") and r.randf() < float(POD_LUCKY.get(tier, 0.0))
	if pity or lucky:
		reward = resolve(save, c.pity_reward, r)
		# an Epic find from a pod BOUGHT with crystals holds no Epic Keycard (Epic pods are earned only,
		# 2026-12-02 round 3): a second Void Core instead
		if not (how in ["free", "gift", "key"]) and reward.has("key_e"):
			reward.erase("key_e")
			reward["core"] = int(reward.get("core", 0)) + 1
	else:
		var roll := r.randi() % 100
		var picked: Dictionary = c.rolls[0][1]
		var acc := 0
		for rr in c.rolls:
			acc += int(rr[0])
			if roll < acc:
				picked = rr[1]
				break
		reward = resolve(save, picked, r)
	# A SET of items (2026-11-10, Rudy: a chest should show a list of what you got): the main roll
	# plus a few small extras; "items" lists them in the order the reveal shows them (ChestReveal),
	# the extras first, the main item last. The main item wears the chest's rarity, a pity item one above.
	var items: Array = []
	var extras: Array = c.get("extras", [])
	for i in (int(c.get("extra_n", 0)) if not extras.is_empty() else 0):
		var ex: Dictionary = extras[r.randi() % extras.size()]
		for k in ex:
			items.append({"k": k, "n": int(ex[k]), "rarity": "common"})
	var main_r: String = {"u": "uncommon", "e": "epic", "l": "legendary"}.get(tier, "uncommon")
	if pity or lucky:
		main_r = "epic" if tier == "u" else "legendary"
	for k in reward:
		if k == "gear":
			for piece in reward.gear:
				items.append({"k": "gear", "n": 1, "rarity": String(piece.get("rarity", main_r)), "gear": piece})
		else:
			items.append({"k": k, "n": int(reward[k]), "rarity": main_r})
			if pity or lucky:
				items[-1]["bonus"] = true   # the opening shows it off as a BONUS FIND
	# RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8): a roll of its own on top, rolled last so the draws above stay as
	# they were (Uncommon 3% for 1, Epic 25% for 2; the odds line shows it)
	if c.has("beacon_roll") and r.randf() * 100.0 < float(c.beacon_roll[0]):
		for bk in Dictionary(c.beacon_roll[1]):
			items.append({"k": String(bk), "n": int(c.beacon_roll[1][bk]), "rarity": "rare"})
			reward[bk] = int(reward.get(bk, 0)) + int(c.beacon_roll[1][bk])
	for it in items:
		if String(it.k) != "gear" and String(it.rarity) == "common":
			reward[it.k] = int(reward.get(it.k, 0)) + int(it.n)
	Progress.bump_in(save, "chests")   # every pod opened, wherever (Store, Home, a prize): the weekly goal "Open 5 supply pods"
	Progress.grant(save, reward)
	reward["items"] = items
	if pity:
		reward["pity"] = true
	if lucky:
		reward["lucky"] = true
	return reward

# claim a pack's free part; "" on success or why not
static func claim_pack_in(save: Dictionary, p: Dictionary) -> String:
	if free_left_s(save, "pack_" + String(p.id), int(p.every)) > 0:
		return "Not ready"
	_mark_free(save, "pack_" + String(p.id))
	Progress.grant(save, resolve(save, p.free))
	return ""

# is any free thing waiting (the Store's red dot)
# a free pod waits (the Home pods button's red dot: its sheet opens it)
static func free_pod(save: Dictionary) -> bool:
	for t in CHEST_ORDER:
		if bool(KEY_CHESTS[t].free) and free_left_s(save, "chest_" + String(t), DAY_S) == 0:
			return true
	return false

static func free_waiting(save: Dictionary) -> bool:
	if free_pod(save):
		return true
	for p in PACKS_FREE:
		if free_left_s(save, "pack_" + String(p.id), int(p.every)) == 0:
			return true
	return false

# ------------------------------------------------------------------ the page
# One screen per tab, no long lists (Rudy): picture tiles, big numbers, few words. The Shop is
# the one scrolling page, in sections.
func _build() -> void:
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))   # the page's picture runs up behind the camera cutout; its buttons start below it
	root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	root.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_on_back_pressed)
	top.add_child(back)
	top.add_child(UIKit.screen_title("STORE"))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_wallet = HBoxContainer.new()
	_wallet.add_theme_constant_override("separation", 10)
	top.add_child(_wallet)
	col.add_child(top)
	# a link can ask for a tab ("store_tab": an old number or a name, OLD_TAB) and a section in it ("offers_tab" for the
	# old Offers sections, "supply_kind" by name, "supply_tab" by place: captures)
	var rt := get_tree().root
	var deep := false   # opened by a link to a tab or a section: that list opens at its top
	for mk in ["store_tab", "offers_tab", "supply_tab", "supply_kind"]:
		deep = deep or rt.has_meta(mk)
	if UIKit.take_return(self, "store"):   # (w2_polish 1: Back from the Season Pass or the Recruit platform: the tab it asks for, where it was left)
		deep = false
		_returning = true
	if rt.has_meta("store_tab"):
		tab = tab_of(rt.get_meta("store_tab"))
		rt.remove_meta("store_tab")
	if rt.has_meta("offers_tab"):   # Weekly / Monthly are Supplies sections now, Stage a Pods one
		_supply_kind = String(OLD_OFFERS.get(int(rt.get_meta("offers_tab")), ""))
		if _supply_kind == "Stage":
			tab = T_PODS
		elif _supply_kind != "":
			tab = T_SUPPLIES
		rt.remove_meta("offers_tab")
	if rt.has_meta("supply_tab"):   # ... a Supplies section by its place among those shown (captures use it)
		_supply_tab = int(rt.get_meta("supply_tab"))
		rt.remove_meta("supply_tab")
	if rt.has_meta("supply_kind"):   # ... or by its name ("Parts" / "Special": sources.gd's Go button; "Coins": Home)
		_supply_kind = String(rt.get_meta("supply_kind"))
		rt.remove_meta("supply_kind")
	tab = clampi(tab, 0, TAB_NAMES.size() - 1)
	var hide_tabs: Array = []   # a tab with nothing in it yet is hidden, not greyed (2026-12-02)
	if Skins.store_items(d).is_empty():
		hide_tabs.append(T_LOOKS)
	# (Rudy's 7 Dec note 14: the Crystals tab shows even without real purchases, its packs "Coming soon" and not
	# buyable, so Home's crystal counter lands on it instead of on Supply Pods)
	if not Events.open(d):   # the Event tab only while the weekly event is live
		hide_tabs.append(T_EVENT)
	if hide_tabs.has(tab):
		tab = T_PODS
	_tabs_row = UIKit.tabs(TAB_NAMES, func(i): var td := signi(i - tab); tab = i; _fill("tab" if td != 0 else "tap", td), tab, [], hide_tabs, [])
	col.add_child(_tabs_row)
	for pk in [[T_EVENT, "event"], [T_LOOKS, "looks"]]:   # a tab that has just appeared: NEW until opened
		if not hide_tabs.has(int(pk[0])):
			_new_here(String(pk[1]), UIKit.tab_button(_tabs_row, int(pk[0])))
	# THE TAB PAGES (MOTION-STANDARD.md phase 2): one list per tab, side by side in a TabPager. A tab tap slides to
	# its page, a sideways swipe moves them; a page is built when first seen and then KEPT (its scroll too), and
	# refreshed in place when the save changed while it was away (_prep_tab).
	var pages := {}
	for i in TAB_NAMES.size():
		var psc := KineticScroll.new()   # every tab scrolls (the house list: a drag works from anywhere, a glide is caught)
		if deep and i == tab:
			psc.rekey(_place_key(i))
		else:
			psc.remember(_place_key(i))   # each tab (and section) comes back where it was, for the session
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 10)
		psc.set_content(v)
		_tab_pages.append(v)
		pages[i] = psc
	_pager = UIKit.tab_pager(_tabs_row, pages, Callable(), false)
	col.add_child(_pager)
	_page = _tab_pages[tab]
	# ("Have a code?" was a strip pinned under every tab: it is the last line of the Store list now, _code_line)
	_fill("arrive")
	_pager.mark_fresh(tab)
	_pager.prepare = _prep_tab
	var ct := Timer.new()   # the "Ends in" clocks of the Supplies sections tick while the page is open
	ct.name = "ClockTick"
	ct.wait_time = 20.0
	ct.autostart = true
	add_child(ct)
	ct.timeout.connect(_clock_tick)

# "Have a code?": small, the last line of the Pods list (size check 2026-12-03: it was a strip pinned under every tab,
# eating list room and cutting the Legendary Pod card in half on a shorter phone)
func _code_line() -> Control:
	var code := UIKit.ghost_button("Have a code?", 12)
	code.name = "CodeButton"
	code.custom_minimum_size = Vector2(150, 40)
	code.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	code.pressed.connect(_code_popup)
	return code

# the key of tab i's scroll place (ScrollMemory)
func _place_key(i: int) -> String:
	if i == T_SUPPLIES and _supply_sub > 0:   # (each Supplies sub-tab keeps its own place)
		return "store/supplies/%d" % _supply_sub
	return "store/%s" % String(TAB_NAMES[i]).to_lower()

# the TabPager's prepare: fill tab page i (first time: as it is; later: in place, the list where it was)
func _prep_tab(i: int, first: bool) -> void:
	var keep := tab
	tab = i
	_fill("prep" if first else "refresh")
	tab = keep
	_page = _tab_pages[tab]

# SMOOTH (Rudy 2026-11-26: "the page feels like it refreshes every time you click something"): `how` says
# why the page is being filled. "arrive" = you opened the Store or one of its three tabs: the content
# rises in. "sub" = a sub-tab (Daily / Weekly ..., Coins / Keys ...): only what is under the sub-tab row
# comes in, the rest stays put. "tap" (every buy, claim and chest) = nothing is animated and the list
# stays where you scrolled it: the page just shows the new state.
# MOTION, PART TWO (2026-11-28): "tab" = one of the three main tabs was switched: the content comes in together
# from the side that tab lies on (`dir`); "sub" does the same under the sub-tab row. After a "tap" the tile
# that was tapped springs back in place (the rebuilt one takes over from the pressed one) and the wallet
# swells once when its numbers changed; nothing else moves.
# PHASE 2 (TabPager): "tab" = the pager has slid to the tab (it filled the page itself if it was new or out of
# date, through _prep_tab): nothing is rebuilt, only the wallet, the dots and what opening the tab means.
# "prep" / "refresh" = the pager fills a tab page (first time / in place); no entrance, no tips.
func _fill(how: String = "tap", dir: int = 0) -> void:
	_page = _tab_pages[tab]
	if how == "tab":
		_fill_frame()
		_tab_seen()
		if tab == T_PODS:
			call_deferred("_tips")
		return
	if how != "arrive" and how != "prep" and how != "sub":
		var ks := KineticScroll.of(_page)
		if ks != null:
			ks.keep_across_refill()   # (the list stays where it is across the refill)
	var place := UIKit.tapped_place(_page) if how == "tap" else ""
	UIKit.clear(_page)
	_gold_left = true
	_fill_frame()
	if how != "prep" and how != "refresh":
		_tab_seen()
	match tab:
		T_PODS: _fill_pods()
		T_SUPPLIES: _fill_supplies()
		T_LOOKS:
			_fill_looks(Skins.store_items(d))
		T_CRYSTALS: _fill_crystals()
		_: _fill_event()
	if how == "sub":   # a sub-tab of Supplies was picked: its list opens at its top
		var sks := KineticScroll.of(_page)
		if sks != null:
			sks.rekey(_place_key(tab))
			sks.scroll_to(0.0, false)
	_open_section()   # a link asked for a section of this page: open there
	if how == "prep" or how == "refresh":
		return
	if how == "arrive":
		UIKit.reveal(_page)
	elif how == "sub":
		UIKit.slide_under(_page, dir)
	elif place != "":
		var again := UIKit.at_place(_page, place)
		if again is Button:
			UIKit.pulse(again, 0.95)
	if tab == T_PODS:   # the daily gift's tip
		call_deferred("_tips")
		if how == "arrive" and get_tree().root.has_meta("store_point_free"):
			get_tree().root.remove_meta("store_point_free")
			get_tree().create_timer(0.35).timeout.connect(_point_free)   # (after the page's own arrival)

# (fresh review, 11 Dec) HOME SENT HIM HERE FOR HIS FREE POD (the pods sheet's "All pods"): the ready pod's FREE is
# pointed at once, a soft gold ring that breathes three times and goes (about 2.4 s), scrolled into view on a short
# screen. Looks only: nothing is opened for him. Under Reduce motion the ring simply stands, then fades.
const POINT_FREE_S := 2.4
func _point_free() -> void:
	if not is_inside_tree() or _page == null or not is_instance_valid(_page):
		return
	var btn: Control = null
	for n in _page.find_children("PodFree_*", "Button", true, false):
		if (n as Control).is_visible_in_tree():
			btn = n as Control
			break
	if btn == null:
		return
	var p := btn.get_parent()
	while p != null and not (p is ScrollContainer):
		p = p.get_parent()
	if p is ScrollContainer:
		(p as ScrollContainer).ensure_control_visible(btn)
	var ring := Control.new()
	ring.name = "PointFree"
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := UIKit.box(Color(0, 0, 0, 0), Color(UIKit.GOLD, 0.95), 18, 3)
	UIKit.flat(sb)
	var born := Time.get_ticks_msec()
	var still: bool = UIKit.mo() == null or UIKit.mo().still()
	ring.draw.connect(func() -> void:
		var t := float(Time.get_ticks_msec() - born) / 1000.0
		var g: float = 0.0 if still else 0.5 - 0.5 * cos(t * TAU / 0.8)
		sb.border_color = Color(UIKit.GOLD, 0.55 + 0.45 * g)
		ring.draw_style_box(sb, Rect2(Vector2.ZERO, ring.size).grow(3.0 + 3.0 * g)))
	btn.add_child(ring)
	if not still:   # the breath: the ring redrawn a few times a second while it stands
		var tick := Timer.new()
		tick.wait_time = 0.04
		tick.autostart = true
		tick.timeout.connect(ring.queue_redraw)
		ring.add_child(tick)
	var wr: WeakRef = weakref(ring)
	get_tree().create_timer(POINT_FREE_S).timeout.connect(func() -> void:
		var r0 := wr.get_ref() as Control
		if r0 == null:
			return
		if UIKit.mo() == null:
			r0.queue_free()
			return
		UIKit.mo().timed(r0, "modulate:a", 0.0, UIKit.MotionT.SHORT, UIKit.MotionT.STANDARD)
		r0.get_tree().create_timer(UIKit.MotionT.SHORT + 0.05).timeout.connect(func() -> void:
			var r1 := wr.get_ref() as Control
			if r1 != null:
				r1.queue_free()))

# the frame around the tab pages: the wallet (its numbers ROLL to a new total on a VALUE spring, phase 2: a second buy
# mid-roll keeps rolling, never restarts) and the tabs' red dots
func _fill_frame() -> void:
	var coins := int(d.get("coins", 0))
	var crys := int(d.get("crystals", 0))
	var wsig := "%d|%d" % [coins, crys]
	if String(_wallet.get_meta("sig", "")) != wsig:
		var first := not _wallet.has_meta("sig") or _wallet.get_child_count() == 0
		_wallet.set_meta("sig", wsig)
		if first:
			UIKit.clear(_wallet)
			_wallet.add_child(UIKit.wallet(coins, crys))
		else:
			UIKit.wallet_roll(_wallet.get_child(0), coins, crys)
	UIKit.tab_dots(_tabs_row, tab_dot_list(d))

# THE RED DOTS [Pods, Supplies, Looks, Crystals, Event] (SETTLED-2026-12-07.md: a dot on every tab with something free
# or claimable; nothing else lights one). Pods: today's gift, a 30-day prize put off with "Later", the free Uncommon
# open (and a new stage bundle, as Home's Gifts button promises, while they are on sale). Supplies: the free Daily /
# Weekly / Monthly Pack, the free spin, Season Pass rewards waiting. Looks, Crystals and Event sell only: no dot.
static func tab_dot_list(save: Dictionary) -> Array:
	var chest_free := free_left_s(save, "chest_u", DAY_S) == 0
	var pods := chest_free or bool(Progress.attend(save).claimable) or Monthly.waiting(save) or (bool(save.get("stage_offer_dot", false)) and StageOffers.on())
	var supplies := today_free(save) or Season.claimable(save)
	for p in PACKS_FREE:
		supplies = supplies or free_left_s(save, "pack_" + String(p.id), int(p.every)) == 0
	return [pods, supplies, false, false, false]

# the tab just opened: a NEW chip on it (the Event or Looks tab that has just appeared) goes
func _tab_seen() -> void:
	var key := String({T_EVENT: "event", T_LOOKS: "looks"}.get(tab, ""))
	if key != "":
		_seen_here(key)
		UIKit.unpin_new(UIKit.tab_button(_tabs_row, tab))

# THE DAILY GIFTS (Rudy 2026-12-03: "maybe we don't have to show even the 30-day track, but just daily gifts showing,
# and if you click it, it goes into a full screen drawer ... the every 7-day is just like a pod, and then you'll find
# out what you get"). ONE card: today's gift and the next three days. Today's cell claims it; a tap anywhere else on
# the card opens the 30-day drawer (_gifts_drawer). Days 7, 14, 21, 30 and every day of the week's big daily gift
# show a MYSTERY POD (Monthly.mystery),
# never what they pay, so the hero of day 30 is a surprise; claiming one opens a pod (_claim_today). A 30-day prize
# left waiting (a choice put off with "Later") heads the row as its own pod with CLAIM. What each day pays, and when,
# is unchanged (Progress.ATTEND + Monthly). (Until 2026-12-03 these were two cards: a 7-day gift row and a 30-day
# track that named every prize, the hero included.)
func _gift_strip() -> void:
	_gift_btn = null   # (only today's cell, when there is one: never a cell freed by an earlier fill)
	var view := Monthly.round_view(d)
	# (w1_store, audit finding 10) NOTHING TO CLAIM = ONE SLIM LINE: today's gift taken and no 30-day prize waiting, the
	# card folds to "Daily gifts · Day 4 of 30 ›" (still the door to the 30-day drawer), so the three pods stand on
	# the first screen under the Recruit banner. It stands tall again the moment there is something to take.
	if not bool(view.claimable) and Array(Monthly.state(d).owed).is_empty():
		_page.add_child(_gift_line(view))
		return
	var card := Button.new()
	card.name = "GiftCard"
	card.custom_minimum_size = Vector2(0, GIFT_H)
	card.focus_mode = Control.FOCUS_NONE
	var gs := UIKit.glass(22.0)
	for st in ["normal", "hover", "pressed", "disabled"]:
		card.add_theme_stylebox_override(st, gs)
	card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	card.pressed.connect(_gifts_drawer)
	UIKit.press_fx(card)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 16.0
	v.offset_right = -16.0
	v.offset_top = 9.0
	v.offset_bottom = -10.0
	v.add_theme_constant_override("separation", 7)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := UIKit.title("Daily gifts", 18, UIKit.TEXT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(UIKit.label("Day %d of %d  ›" % [clampi(maxi(int(view.today), 1), 1, Monthly.DAYS), Monthly.DAYS], 12, UIKit.CYAN))
	v.add_child(head)
	var cells := HBoxContainer.new()
	cells.add_theme_constant_override("separation", 6)
	cells.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shown := 0
	var ready: bool = bool(view.claimable)
	# today first (it takes the page's gold when no pod FREE is ready), then a waiting prize, then the days ahead
	var first: int = int(view.today) if int(view.today) >= 1 else 1
	var today_cell := _gift_day(view, first, GIFT_CELL, ready and _gold_left and not _gold_pod)
	if ready and _gold_left and not _gold_pod:
		_gold_left = false
	var owed: Array = Monthly.state(d).owed
	for mark in Monthly.MARKS:
		if owed.has(mark) and shown < 2:
			var pc := _gift_prize(int(mark), owed.count(mark), GIFT_CELL)
			cells.add_child(pc)
			shown += 1
	cells.add_child(today_cell)
	cells.move_child(today_cell, 0)
	shown += 1
	var k := first + 1
	while shown < 4:
		cells.add_child(_gift_day(view, k, GIFT_CELL))
		k += 1
		shown += 1
	v.add_child(cells)
	card.add_child(v)
	_page.add_child(card)

const GIFT_H := 124.0     # the gifts card while something waits (was 142: with the Recruit banner the third pod fell under the bar)
const GIFT_CELL := 74.0
const GIFT_LINE_H := 50.0

# the gifts card folded to one line (nothing to claim now): a tap opens the 30-day drawer, as the card does
func _gift_line(view: Dictionary) -> Button:
	var b := Button.new()
	b.name = "GiftCard"
	b.set_meta("slim", true)
	b.custom_minimum_size = Vector2(0, GIFT_LINE_H)
	b.focus_mode = Control.FOCUS_NONE
	var gs := UIKit.glass(18.0)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, gs)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 16.0
	h.offset_right = -16.0
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := TextureRect.new()
	ic.texture = UIKit.ic("ic_gift")
	ic.custom_minimum_size = Vector2(26, 26)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ic)
	var t := UIKit.title("Daily gifts", 16, UIKit.TEXT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	var day := UIKit.label("Day %d of %d  ›" % [clampi(maxi(int(view.today), 1), 1, Monthly.DAYS), Monthly.DAYS], 12, UIKit.CYAN)
	day.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(day)
	b.add_child(h)
	b.pressed.connect(_gifts_drawer)
	UIKit.press_fx(b)
	return b

# one day of the daily gifts (DailyGifts.day_cell: the drawing is shared with Home's new-day box, pn_home). Today's
# cell, when its gift is ready, claims it (gold = the page's gold thing, else a gold edge, and it breathes); other
# cells pass the tap through to what holds them (the card opens the drawer; in the drawer nothing happens).
func _gift_day(view: Dictionary, k: int, h: float, gold: bool = false, on_tap: Callable = Callable()) -> Button:
	var b := DailyGifts.day_cell(view, k, h, gold)
	if bool(b.get_meta("ready", false)):
		_gift_btn = b
		b.pressed.connect(on_tap if on_tap.is_valid() else _claim_today)
	return b

# a 30-day prize still waiting (its choice was put off): the mystery pod of its day with CLAIM
func _gift_prize(mark: int, owed: int, h: float, in_drawer: Control = null) -> Button:
	var gold: bool = _gold_left and not _gold_pod and in_drawer == null   # (in the drawer the gold is its own button)
	if gold:
		_gold_left = false
	var b := Button.new()
	b.name = "MonthPrize%d" % mark
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	b.focus_mode = Control.FOCUS_NONE
	var bs := UIKit.box(UIKit.GOLD if gold else Color(0.11, 0.086, 0.25), Color(0, 0, 0, 0) if gold else UIKit.GOLD, 12, 0 if gold else 2)
	bs.set_content_margin_all(2)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, bs)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 5.0
	v.offset_bottom = -5.0
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_mystery_pic(mark, h * 0.5))
	v.add_child(UIKit.title("CLAIM" if owed == 1 else "CLAIM x%d" % owed, 12, UIKit.GOLD_INK if gold else UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	b.add_child(v)
	var mk := mark
	b.pressed.connect(func():
		if in_drawer != null:
			UIKit.close_sheet(in_drawer)
		_month_claim(mk))
	UIKit.press_fx(b)
	return b

# the mystery pod of a day (DailyGifts.mystery_pic)
func _mystery_pic(k: int, h: float) -> Control:
	return DailyGifts.mystery_pic(k, h)

# THE 30-DAY DRAWER: the whole month in weeks of seven, each week ending on its mystery pod, then day 29 and the
# big day 30. Today's cell (and the one gold button, when today's gift is ready) claims it; a waiting prize's day
# says CLAIM. It fills the phone: the house drawer (UIKit.sheet), dragged down or Close to leave.
func _gifts_drawer() -> void:
	d = Progress.read()
	var view := Monthly.round_view(d)
	var o := {"title": "Daily gifts", "sub": "Every 7th day is a mystery pod", "accent": UIKit.GOLD, "close": "Close"}
	if bool(view.claimable):
		o["main"] = ["CLAIM TODAY", _claim_today]
	var sh := UIKit.sheet(self, o)
	var layer: Control = sh.layer
	layer.name = "GiftsDrawer"
	var body: VBoxContainer = sh.body
	var bar := UIKit.sheet_bar(float(view.base), float(Monthly.DAYS), "%d of %d days" % [int(view.base), Monthly.DAYS], UIKit.GOLD)
	body.add_child(bar)
	# the drawer fills the phone (Rudy: "a full screen drawer"): five rows share the room the title, the bar and the
	# buttons leave (about 410 px), as tall as 124 each and never under 66
	var cell_h: float = clampf((size.y - 410.0 - 24.0) / 5.0, 66.0, 124.0)
	var weeks := VBoxContainer.new()
	weeks.name = "Month"
	weeks.add_theme_constant_override("separation", 6)
	var owed: Array = Monthly.state(d).owed
	var k := 1
	while k <= Monthly.DAYS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		var last := mini(k + 6, Monthly.DAYS)
		for day in range(k, last + 1):
			var cell: Button
			# a prize still waiting: a past day of this round, or one owed from the last round (Monthly.note_claim keeps
			# it across rounds), which a day not yet reached this round shows too, so it can be claimed here. Today's
			# own cell stays the day's gift while it can be claimed (its prize then joins the waiting ones).
			if owed.has(day) and (day <= int(view.base) or not (bool(view.claimable) and day == int(view.today))):
				cell = _gift_prize(day, owed.count(day), cell_h, layer)
			else:
				cell = _gift_day(view, day, cell_h, false, func():
					UIKit.close_sheet(layer)
					_claim_today())
			if day == Monthly.DAYS:
				cell.size_flags_stretch_ratio = 6.0   # the big day: the rest of its row
			row.add_child(cell)
		weeks.add_child(row)
		k = last + 1
	body.add_child(weeks)
	UIKit.fade_rows(weeks)
	# (the cells are sized above so the month fills the phone)

# today's daily gift (DailyGifts.claim_today: the claim and its reveal are shared with Home's new-day box, pn_home):
# a plain day shows the Rewards card, a mystery day opens a pod; on 14 / 30 the choice (_month_pick) follows the pod.
func _claim_today() -> void:
	d = Progress.read()
	if DailyGifts.claim_today(self, d, _month_pick):
		_fill()

# is day `day` (1..7) of the daily gift week taken? `at` = Progress.attend(). Once today's gift is claimed, every
# day up to it is (the day 7 is claimed `next` has wrapped to 1: that is the whole week done, not none of it; until
# the sweep of 2026-12-02 days 1-6 showed as unclaimed for the rest of that day).
static func gift_taken(at: Dictionary, day: int) -> bool:
	if bool(at.get("claimed_today", false)):
		return day <= int(at.get("day", 0))
	return day < int(at.get("next", 1))

func _month_claim(mark: int, pick: String = "") -> void:
	d = Progress.read()
	var opts := Monthly.options(d, mark)
	if pick == "" and not opts.is_empty():
		_month_pick(mark, opts)
		return
	var got := Monthly.claim(d, mark, pick)
	if got.has("why"):
		_toast(String(got.why))
		return
	Progress.write(d)
	# every prize on the Rewards family (sweep 2026-12-02: a chosen chip or hero was only a line of toast text)
	if got.has("chest"):
		_chest_fx(got.chest, "l")   # BIG: the Legendary pod opens
	elif got.has("hero"):
		_hero_joins(String(got.hero))   # a hero joins: the new-hero moment, as Home's
	elif got.has("chip"):
		_chip_moment(String(got.chip))
	else:
		Rewards.card(self, "Day %d prize" % mark, Dictionary(got.get("reward", {})), {"save": d})   # MEDIUM (rewards.gd)
	_fill()

# choose one, on the standard sheet: the Epic chip of day 14 (each with its picture and what it does), the hero of
# day 30 (their faces in a grid). "Later" keeps the prize waiting.
func _month_pick(mark: int, opts: Array) -> void:
	var heroes: bool = mark == Monthly.DAYS
	var joins: bool = heroes and Monthly.keeps_hero(d)   # (a track started before shard unlocks: a whole hero)
	var sub := "Fits any weapon"
	if heroes:
		sub = "Joins your roster" if joins else "%d shards for the one you choose" % Monthly.HERO_SHARDS
	var sh := UIKit.sheet(self, {"kicker": "Day %d surprise" % mark, "title": "Choose a hero" if heroes else "Choose an Epic chip", "sub": sub, "close": "Later"})
	var layer: Control = sh.layer
	var body: VBoxContainer = sh.body
	var take := func(oid: String):
		UIKit.close_sheet(layer)
		_month_claim(mark, oid)
	var box: Container
	if heroes:
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 8)
		g.add_theme_constant_override("v_separation", 8)
		box = g
	else:
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 8)
		box = list
	for o in opts:
		var oid := String(o.id)
		var col: Color = Heroes.element_color(String(Heroes.ROSTER[oid].get("element", ""))) if heroes else Chips.color(oid)
		var b := Button.new()
		b.name = "Pick_" + oid
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 116 if heroes else 66)
		var bs := UIKit.box(Color(col.r * 0.12 + 0.04, col.g * 0.12 + 0.06, col.b * 0.12 + 0.1), Color(col, 0.55), 16, 1)
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, bs)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var pic := TextureRect.new()
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nm := UIKit.title(String(o.name), 14 if heroes else 15, col.lightened(0.35), HORIZONTAL_ALIGNMENT_CENTER if heroes else HORIZONTAL_ALIGNMENT_LEFT)
		UIKit.fit(nm)
		if heroes:   # a face and the name under it
			pic.texture = Rewards.hero_face(oid)
			pic.custom_minimum_size = Vector2(0, 76 if joins else 62)
			var v := VBoxContainer.new()
			v.set_anchors_preset(Control.PRESET_FULL_RECT)
			v.offset_left = 6.0
			v.offset_right = -6.0
			v.offset_top = 8.0
			v.offset_bottom = -6.0
			v.add_theme_constant_override("separation", 4)
			v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(pic)
			v.add_child(nm)
			if not joins:   # where his shards would stand: "55 / 75 shards", "Joins your roster", or his stars' shards
				var sl := UIKit.label(String(o.text), 11, UIKit.GOLD if String(o.text) == "Joins your roster" else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
				UIKit.fit(sl)
				v.add_child(sl)
			b.add_child(v)
		else:   # the chip in its colour, its name, what it does
			pic.texture = UIKit.ic(String(Chips.def(oid).get("icon", "st_atk")), "st_atk")
			pic.modulate = col
			pic.custom_minimum_size = Vector2(44, 44)
			pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var h := HBoxContainer.new()
			h.set_anchors_preset(Control.PRESET_FULL_RECT)
			h.offset_left = 12.0
			h.offset_right = -12.0
			h.add_theme_constant_override("separation", 12)
			h.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(pic)
			var tv := VBoxContainer.new()
			tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tv.alignment = BoxContainer.ALIGNMENT_CENTER
			tv.add_theme_constant_override("separation", 1)
			tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tv.add_child(nm)
			var line := String(o.text)
			var tl := UIKit.label(line.substr(0, 1).to_upper() + line.substr(1), 12, UIKit.SOFT)
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tv.add_child(tl)
			h.add_child(tv)
			b.add_child(h)
		UIKit.press_fx(b)
		b.pressed.connect(take.bind(oid))
		box.add_child(b)
	body.add_child(box)
	UIKit.fade_rows(box)

# a chosen Epic chip (day 14): the unlock moment, the chip in its colour and what it does
func _chip_moment(id: String) -> void:
	var cd := Chips.def(id)
	Moment.show(self, {"title": String(cd.get("name", id)), "chip": "EPIC CHIP", "col": Chips.color(id),
		"tex": UIKit.ic(String(cd.get("icon", "st_atk")), "st_atk"),
		"text": "Every few shots it %s.\nFits any weapon." % String(cd.get("text", ""))})

# a hero who joined from day 30: the same moment as Home's new hero, with a way to him
func _hero_joins(id: String) -> void:
	var hd: Dictionary = Heroes.ROSTER[id]
	Moment.show(self, {"title": String(hd.name), "chip": "A NEW HERO JOINS YOU", "col": Heroes.element_color(String(hd.get("element", ""))), "big": true,
		"tex": Rewards.hero_face(id), "text": String(hd.get("blurb", "")), "go_text": "SHOW ME", "go": func():
			get_tree().root.set_meta("gear_page", 0)
			get_tree().root.set_meta("gear_hero", id)
			UIKit.to_tab(self, "NavGear")})

# a big square: the button, a chest picture that floats, keys held, the pity bar, the state
func _square() -> Button:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 206)
	var nb := UIKit.glass(24.0)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, nb)
	var pb := UIKit.glass(24.0)
	pb.bg_color = UIKit.CARD_HI
	b.add_theme_stylebox_override("pressed", pb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UIKit.press_fx(b)
	return b

# A POD PICTURE IN ITS TILE, CENTRED BY WHAT YOU SEE (Rudy 2026-12-03: the Uncommon Pod floated high and touched its
# box). The picture is cut to the painted pod (HomeProp.pic_crop), then it and its platform are centred in the tile
# with the same room on every side; the Uncommon / Epic / Legendary take 88 / 94 / 100 % of that room
# (HomeProp.POD_SHOW), so they still read small to big. `tier` "" = a plain pod picture with no tier (no platform).
const POD_SHOWCASE_PAD := 4.0   # the Store pod cards (key lunaart): the rim left round the painted pod in its tile (the usual tile keeps 7+)
static func pod_pic(tier: String, h: float, delay: float = 0.0, col: Color = Color(0, 0, 0, 0), tex: Texture2D = null, showcase_pad: float = -1.0) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, h)
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic: Texture2D = tex if tex != null else UIKit.ic("chest2_%s_closed" % tier, "ic_chest_%s" % tier)
	var tr := TextureRect.new()
	tr.texture = HomeProp.pic_crop(tier, pic)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lit: bool = col.a > 0.0
	var glow := Control.new()
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.draw.connect(func():
		Backdrop.soft_glow(glow, tr.position + tr.size * 0.5, minf(glow.size.x, glow.size.y) * 0.52, Color(col, 0.30)))
	var plat := Control.new()
	plat.set_anchors_preset(Control.PRESET_FULL_RECT)
	plat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plat.draw.connect(func():   # the lit platform the pod stands on: under its foot, a little wider than it
		var w := tr.size.x * 1.15
		var c := Vector2(tr.position.x + tr.size.x * 0.5, tr.position.y + tr.size.y - w * 0.05)
		var top := PackedVector2Array()
		var rim := PackedVector2Array()
		for k in 33:
			var a := TAU * float(k) / 32.0
			top.append(c + Vector2(cos(a) * w * 0.5, sin(a) * w * 0.10))
			rim.append(c + Vector2(cos(a) * w * 0.5, sin(a) * w * 0.10 + w * 0.035))
		plat.draw_colored_polygon(rim, Color(0.02, 0.04, 0.08))
		plat.draw_colored_polygon(top, Color(0.08, 0.12, 0.19))
		plat.draw_polyline(top, Color(col, 0.75), 1.6, true)
		Backdrop.soft_glow(plat, c, w * 0.34, Color(col, 0.22)))
	if lit:
		holder.add_child(glow)
		holder.add_child(plat)
	holder.add_child(tr)
	var k_show: float = HomeProp.show_scale(tier)
	if showcase_pad >= 0.0:   # (showcase: each pod half-way to the full room, still Uncommon < Epic < Legendary: 0.94 / 0.97 / 1.0)
		k_show = lerpf(k_show, 1.0, 0.5)
	var place := func():
		var ts: Vector2 = tr.texture.get_size() if tr.texture != null else Vector2.ONE
		var pad: float = showcase_pad if showcase_pad >= 0.0 else maxf(7.0, minf(holder.size.x, holder.size.y) * 0.065)   # (lunaart: a Store pod card is a SHOWCASE, its pod fills the picture tile but for a thin even rim)
		var room := holder.size - Vector2(pad, pad) * 2.0
		var s: float = minf(room.x / ts.x, room.y / ts.y)
		if lit:   # the platform's front rim hangs under the foot: the pod and its platform are centred as one
			var under: float = ts.x * s * 1.15 * 0.085
			s = minf(room.x / ts.x, (room.y - under) / ts.y)
		var sz := ts * s * k_show
		var under2: float = sz.x * 1.15 * 0.085 if lit else 0.0
		tr.size = sz
		tr.position = ((holder.size - Vector2(sz.x, sz.y + under2)) * 0.5).round()
		glow.queue_redraw()
		plat.queue_redraw()
	holder.resized.connect(place)
	if not lit:
		glow.free()
		plat.free()
		return holder
	if not Perf.lite():
		glow.modulate.a = 0.55
		var tw := glow.create_tween().set_loops()
		tw.tween_interval(delay)
		tw.tween_property(glow, "modulate:a", 1.0, 2.2).set_trans(Tween.TRANS_SINE)
		tw.tween_property(glow, "modulate:a", 0.55, 2.2).set_trans(Tween.TRANS_SINE)
	return holder

# a picture standing in its tile (an item, a pack): its whole picture, centred (`delay` is kept for the callers; the
# pods on their lit platforms are pod_pic above)
func _floating(tex: Texture2D, h: float, _delay: float = 0.0) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, h)
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = tex
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(tr)
	return holder

# the chest sheet: slides up from the bottom over a dimmed page
func _chest_sheet(tier: String) -> void:
	var c: Dictionary = KEY_CHESTS[tier]
	var col: Color = UIKit.RARITY.get(String(c.color), UIKit.CYAN)
	var mats := Materials.read(d)
	var keys := int(mats.get(c.key, 0)) if String(c.key) != "" else 0
	var crystals := int(d.get("crystals", 0))
	# THE HOUSE SHEET (night round 4): it was a hand-built drawer (flat dim, no drag, no screen copy, the Buy row on
	# the swipe-home strip, Close at the top right); now UIKit.sheet_frame like every other sheet: lit in the pod's
	# colour, the buttons pinned at the foot with Close last, and a button slides the sheet away instead of a hard cut
	var fr := UIKit.sheet_frame(self, Callable(), Color(col, 0.8))
	var layer: Control = fr.layer
	var v: VBoxContainer = fr.body
	var foot: VBoxContainer = fr.foot
	if String(c.key) != "":   # the Keycards held, small over the pod
		var kc := UIKit.iconed(Materials.icon(String(c.key)), str(keys), 15, UIKit.TEXT, 22.0)
		kc.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(kc)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(fr.close)
	v.add_child(pod_pic(tier, 150.0, 0.0, _pod_col(tier)))
	v.add_child(UIKit.title(String(c.name), 26, col.lerp(Color.WHITE, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	if int(c.pity) > 0:
		var left: int = int(c.pity) - opens_of(d, tier) % int(c.pity)
		var pt := UIKit.iconed(UIKit.ic("ic_pity"), "%s in %d open%s" % [String(c.pity_text).capitalize(), left, "" if left == 1 else "s"], 13, UIKit.SOFT, 18.0)
		pt.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(pt)
	var odds := UIKit.label(odds_wrap(c), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	odds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(odds)
	if c.free:
		var left_s := free_left_s(d, "chest_" + tier, DAY_S)
		if left_s == 0:
			var fb := UIKit.gold_button("OPEN FREE", 20)
			fb.custom_minimum_size = Vector2(0, 56)
			fb.pressed.connect(func():
				UIKit.close_sheet(layer)
				_open_many(tier, "free", 1))
			foot.add_child(fb)
		else:
			v.add_child(UIKit.label("Next free open in %s" % left_text(left_s), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		v.add_child(UIKit.label("Earned from bosses and events" if String(c.key) != "" else "The best pod in the game", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if String(c.key) != "":
		var kr := HBoxContainer.new()
		kr.add_theme_constant_override("separation", 10)
		for n in ([1, 10] if keys >= 10 else [1]):   # Open 10 only when ten are held (REVIEW-pods.md)
			var kb := UIKit.teal_button("Open" if n == 1 else "Open 10", 15)
			kb.icon = Materials.icon(String(c.key))
			kb.add_theme_constant_override("icon_max_width", 20)
			kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kb.custom_minimum_size = Vector2(0, 50)
			kb.disabled = keys < n
			var nn: int = n
			kb.pressed.connect(func():
				UIKit.close_sheet(layer)
				_open_many(tier, "key", nn))
			kr.add_child(kb)
		foot.add_child(kr)
	if int(c.crystals) > 0 and Fair.paid_random_blocked(d):   # the Belgium rule (fair.gd): no crystal open of a pod
		v.add_child(UIKit.label(Fair.BLOCK_TEXT, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	elif int(c.crystals) > 0:   # earned only (the Epic Pod): no Buy row
		var br := HBoxContainer.new()
		br.add_theme_constant_override("separation", 10)
		for n in ([1, 10] if (crystals >= int(c.crystals) * 9 or DevTools.on) else [1]):   # Buy 10 only when it can be paid
			var price: int = int(c.crystals) * (9 if n == 10 else 1)   # ten for the price of nine
			var bb := UIKit.teal_button("Buy %d  ·  %d%s%s" % [n, price, "  (-10%)" if n == 10 else "", Fair.suffix(price)], 14)
			bb.icon = UIKit.ic("ic_crystal", "ui_crystal")
			bb.add_theme_constant_override("icon_max_width", 18)
			bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bb.custom_minimum_size = Vector2(0, 50)
			bb.disabled = crystals < price and not DevTools.on
			var nn: int = n
			bb.pressed.connect(func():
				UIKit.close_sheet(layer)
				_open_many(tier, "crystals", nn))
			br.add_child(bb)
		foot.add_child(br)
	foot.add_child(x)   # Close, last and pinned at the foot like every house sheet

# open a chest n times (Open 10 / Buy 10): one reward screen with everything added up
func _open_many(tier: String, how: String, n: int) -> void:
	d = Progress.read()
	var c: Dictionary = KEY_CHESTS[tier]
	if how == "crystals" and n > 1 and not DevTools.on:
		var cost := int(c.crystals) * (n - 1)
		if int(d.get("crystals", 0)) < cost:
			Sfx.play("locked"); _toast("Not enough crystals")
			return
		d["crystals"] = int(d.get("crystals", 0)) + int(c.crystals)   # the tenth is on the house
	var total := {}
	var all_items: Array = []
	var pity := false
	var opened := 0
	for i in n:
		var r := chest_open_in(d, tier, how)
		if r.has("why"):
			if opened == 0:
				_toast(String(r.why))
				return
			break
		opened += 1
		pity = pity or bool(r.get("pity", false))
		all_items.append_array(Array(r.get("items", [])))
		for k in r:
			if k == "pity" or k == "items" or k == "lucky":
				continue
			if k == "gear":
				total["gear"] = Array(total.get("gear", [])) + Array(r.gear)
			else:
				total[k] = int(total.get(k, 0)) + int(r[k])
	Sfx.play("buy")
	Progress.write(d)
	# (each open counted itself: chest_open_in, Progress.bump_in "chests")
	if pity:
		total["pity"] = true
	total["items"] = all_items
	_chest_fx(total, tier, opened, how)
	_fill()

func _open_key_chest(tier: String, how: String) -> void:
	d = Progress.read()
	var reward := chest_open_in(d, tier, how)
	if reward.has("why"):
		_toast(String(reward.why))
		return
	Sfx.play("buy")
	Progress.write(d)
	# (counted in chest_open_in)
	_chest_fx(reward, tier, 1, how)
	_fill()

# A BIG CRYSTAL SPEND ASKS ONCE (night round 2): the Legendary Pod (300), OPEN 10, the Speed Pack (300) and the stage
# offers were spent on one tap of a tile in a scrolling page, where a thumb that starts a scroll can count as a tap
# (KineticScroll and Gesture make that rare). From CONFIRM_FROM crystals up, a sheet asks first, as the Lab's Rush does. A price he cannot pay
# goes straight through (the buy then says "Not enough crystals"); the tests (headless) are never asked.
const CONFIRM_FROM := 100

func _spend_ok(cost: int, title_text: String, yes_text: String) -> bool:
	if cost < CONFIRM_FROM or DisplayServer.get_name() == "headless" or int(Progress.read().get("crystals", 0)) < cost:
		return true
	return await UIKit.confirm(self, title_text, "%s crystals%s" % [full_num(cost), Fair.suffix(cost)], yes_text, "Cancel", UIKit.ic("ic_crystal", "ui_crystal"))

func _buy(o: Dictionary) -> void:
	d = Progress.read()
	if int(d.get("crystals", 0)) < int(o.price):
		Sfx.play("locked"); _toast("Not enough crystals")
		return
	if not await _spend_ok(int(o.price), "Buy the %s?" % String(o.name), "Buy"):
		return
	d = Progress.read()   # (the save as it is after the question)
	d["crystals"] = int(d.get("crystals", 0)) - int(o.price)
	Sfx.play("buy")
	Progress.grant(d, o.reward)
	Progress.write(d)
	Rewards.small(self, get_local_mouse_position(), o.reward)   # SMALL: flies to the counters
	_fill()

func _buy_kind(deal: Dictionary) -> void:
	d = Progress.read()
	var reward := resolve(d, {String(deal.kind): int(deal.n)})
	var real: String = reward.keys()[0]
	var price: int = int(deal.n) * int(Parts.kind(real).crystals)
	if int(d.get("crystals", 0)) < price and not DevTools.on:
		Sfx.play("locked"); _toast("Not enough crystals")
		return
	if not DevTools.on:
		d["crystals"] = int(d.get("crystals", 0)) - price
	Progress.grant(d, reward)
	Progress.write(d)
	Sfx.play("buy")
	Rewards.small(self, get_local_mouse_position(), reward)   # SMALL: flies to the counters
	_fill()

# ------------------------------------------------------------------ THE ONE TILE
# SETTLED-2026-12-07.md (Store): one tile everywhere in the Store. 3 across, one height; the name on top, the picture
# with its count in the corner, the limit printed under it ("1/1 today") where there is one, ONE price pill (FREE, the
# price, or the state); a small "?" at the top right peeks at what is inside (Rewards.token_sheet, the shared reward
# sheet). The whole tile is the button. Wide cards are kept for showcase things only (_wide_card, _chest_card).
const TILE_H := 196.0
const TILE_COLS := 3
const PILL_H := 36.0

# the pill at a tile's foot: "free" = a ready FREE (the page's first one is gold, any other a dark pill with gold words)
func _state_pill(text: String, kind: String = "plain", icon: Texture2D = null, col: Color = UIKit.TEXT) -> PanelContainer:
	var state := PanelContainer.new()
	state.custom_minimum_size = Vector2(0, PILL_H)
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sl: Control
	if kind == "free":
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD if _gold_left else UIKit.CARD_HI, 14, Vector2(6, 0)))
		sl = UIKit.title(text, 17, UIKit.GOLD_INK if _gold_left else UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_gold_left = false
	else:
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(6, 0)))
		if icon != null:
			var ih := UIKit.iconed(icon, text, 15, col, 18.0)
			ih.alignment = BoxContainer.ALIGNMENT_CENTER
			sl = ih
		else:
			var tl := UIKit.title(text, 14, col, HORIZONTAL_ALIGNMENT_CENTER)
			UIKit.fit(tl)
			sl = tl
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	state.add_child(sl)
	return state

# a crystal price (red when he cannot pay), with its real-money price small after it while crystals are sold (fair.gd)
func _price_pill(price: int, ok: bool) -> PanelContainer:
	var p := _state_pill(full_num(price), "plain", UIKit.ic("ic_crystal", "ui_crystal"), UIKit.TEXT if ok else UIKit.RED)
	var mh := Fair.hint(price, 10)
	if mh != null and p.get_child_count() > 0 and p.get_child(0) is HBoxContainer:
		mh.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		p.get_child(0).add_child(mh)
	return p

# a real-money price, or "Coming soon" while nothing can be bought (BuildInfo.REAL_PURCHASES)
func _pack_tag(price: String) -> PanelContainer:
	if REAL_MONEY:
		return _state_pill(price, "plain", null, UIKit.TEXT)
	return _state_pill("Coming soon", "plain", null, UIKit.SOFT)

func _reward_icon(k: String) -> Texture2D:
	if k == "coins":
		return UIKit.ic("ic_coin", "ui_coin")
	if k == "crystals":
		return UIKit.ic("ic_crystal", "ui_crystal")
	return Materials.icon(k) if Materials.is_material(k) else Parts.icon(k)

# what is inside, as small pictures with numbers (no sentence): the Starter Pack's wide card
func _reward_row(reward: Dictionary) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in reward:
		if typeof(reward[k]) == TYPE_INT or typeof(reward[k]) == TYPE_FLOAT:
			h.add_child(UIKit.iconed(_reward_icon(String(k)), full_num(int(reward[k])), 12, UIKit.TEXT, 18.0))
	return h

func _small(text: String) -> Label:
	return UIKit.label(text, 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)

# a grid of tiles, 3 across, on the page
func _tile_grid(nm: String = "") -> GridContainer:
	var g := GridContainer.new()
	g.columns = TILE_COLS
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	if nm != "":
		g.name = nm
	_page.add_child(g)
	return g

# THE TILE. o: "tex", "name", "count" (in the picture's corner), "line" (a String or a Control under the picture: the
# limit), "state" (the pill), "peek" (a reward: the "?" opens it), "dim" (bought / sold out / locked), "id" (node name)
func _tile_sq(o: Dictionary) -> Button:
	var b := _square()
	b.custom_minimum_size = Vector2(0, TILE_H)
	if String(o.get("id", "")) != "":
		b.name = String(o.id)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8.0
	v.offset_right = -8.0
	v.offset_top = 9.0
	v.offset_bottom = -9.0
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var peek: Dictionary = o.get("peek", {})
	var nm := UIKit.label(String(o.get("name", "")), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "TileName"
	nm.custom_minimum_size = Vector2(0, 20)
	UIKit.fit(nm)   # (a long name shrinks to the tile; the whole width is its own)
	v.add_child(nm)
	var pic := _floating(o.get("tex", null), 60.0)
	pic.name = "TilePic"
	if bool(o.get("dim", false)):   # (the picture only: its "?" stays bright)
		(pic.get_child(0) as CanvasItem).modulate = Color(0.5, 0.55, 0.68, 0.8)
	if not peek.is_empty():   # the "?" in the picture's top-right corner (the count sits in the bottom-right one)
		var q := _peek_button(peek)
		q.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		q.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		q.offset_left = -PEEK_HIT + 6.0   # (the touch square reaches 6 px past the picture into the tile's own margin)
		q.offset_right = 6.0
		q.offset_top = -6.0
		q.offset_bottom = PEEK_HIT - 6.0
		pic.add_child(q)
	var count := String(o.get("count", ""))
	if count != "":   # the count in the picture's corner, as the reward pictures carry theirs (Rewards.token)
		var c := PanelContainer.new()
		c.name = "Count"
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_theme_stylebox_override("panel", UIKit.pill(Color(0.05, 0.07, 0.12, 0.88), 8, Vector2(6, 1)))
		c.add_child(UIKit.title(count, 13, UIKit.GOLD))
		c.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		c.grow_vertical = Control.GROW_DIRECTION_BEGIN
		pic.add_child(c)
	v.add_child(pic)
	var line_box := VBoxContainer.new()   # always there, so every tile's pill sits at the same height (full width: fit() needs it)
	line_box.alignment = BoxContainer.ALIGNMENT_CENTER
	line_box.name = "TileLine"
	line_box.custom_minimum_size = Vector2(0, 16)
	line_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line = o.get("line", "")
	if line is Control:
		(line as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		line_box.add_child(line)
	elif String(line) != "":
		var ll := UIKit.label(String(line), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		ll.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UIKit.fit(ll, 9)
		line_box.add_child(ll)
	v.add_child(line_box)
	var st: Control = o.get("state", null)
	if st != null:
		v.add_child(st)
	return b

# the small "?" of a tile with contents: what is inside, on the shared reward sheet (Rewards.token_sheet). A button of
# its own on top of the tile, so the tap peeks and never buys.
# (review 2 of 7 Dec: the "?" is drawn 24 px wide but TOUCHED over PEEK_HIT px: a near miss on a 24 px dot landed on the
# tile and bought the deal, with no question under CONFIRM_FROM crystals. The button is the bigger square, see-through,
# with the small dot in its top-right corner.)
const PEEK_HIT := 44.0
const PEEK_DOT := 24.0

func _peek_button(reward: Dictionary) -> Button:
	var q := Button.new()
	q.name = "Peek"
	q.focus_mode = Control.FOCUS_NONE
	q.custom_minimum_size = Vector2(PEEK_HIT, PEEK_HIT)
	TouchPad.pad(q)   # (50 x 50 to the touch, still never over the tile's buy: the tile is its parent, so the peek wins near the dot; REVIEW-fuelcap.md)
	for stn in ["normal", "hover", "pressed", "disabled", "focus"]:
		q.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
	var dot := Panel.new()
	dot.name = "PeekDot"
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var qs := UIKit.pill(Color(UIKit.CARD_HI, 0.95), 11, Vector2.ZERO)
	qs.border_color = Color(UIKit.CYAN, 0.45)
	qs.set_border_width_all(1)
	dot.add_theme_stylebox_override("panel", qs)
	dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	dot.offset_left = -PEEK_DOT - 6.0   # (the dot stays in the picture's corner: _tile_sq puts the square 6 px past it)
	dot.offset_right = -6.0
	dot.offset_top = 6.0
	dot.offset_bottom = PEEK_DOT + 6.0
	q.add_child(dot)
	var ql := UIKit.title("?", 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER)
	ql.set_anchors_preset(Control.PRESET_FULL_RECT)
	ql.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ql.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_child(ql)
	q.pressed.connect(func(): Rewards.token_sheet(q, reward))
	UIKit.press_fx(q)
	return q

# the limit under a tile: "1/1 today" (how many are left of how many), "2/3 this week"
static func limit_text(left: int, of: int, per: String) -> String:
	return "%d/%d %s" % [maxi(left, 0), of, per]

# HONEST PRICES (SETTLED-2026-12-07.md): a deal shows "was N" only where N is a real price, what the same things cost
# in this Store today: crystal deals of parts sold one by one under Supplies (Parts once the Workshop is open, Special
# parts), at their own price (Deals.worth, the one price table). Coins (cheaper in the bigger coin packs), hero shards
# and Season XP (not sold on their own) and coin-priced deals (nothing else is sold for coins) show no "was". 0 = none.
static func honest_was(save: Dictionary, deal: Dictionary) -> int:
	if String(deal.get("cur", "")) != "crystals":
		return 0
	var sold: Array = []
	if DevTools.on or Unlocks.open(save, "workshop"):
		for p in PART_DEALS:
			sold.append(String(p.kind))
	for p in SPECIALTY:
		sold.append(String(p.kind))
	for k in Dictionary(deal.get("give", {})):
		if not sold.has(String(k)):
			return 0
	var was := int(deal.get("was", 0))
	return was if absf(Deals.worth(Dictionary(deal.give)) - float(was)) < 1.0 and was > int(deal.get("cost", 0)) else 0

# "was 54", struck through (a line drawn over it: a Label cannot strike)
func _was_label(n: int) -> Label:
	var l := UIKit.label("was %s" % full_num(n), 11, UIKit.MUTED)
	l.name = "Was"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.draw.connect(func(): l.draw_line(Vector2(0, l.size.y * 0.55), Vector2(l.size.x, l.size.y * 0.55), Color(UIKit.MUTED, 0.9), 1.2))
	return l

# ------------------------------------------------------------------ CRYSTALS (real money)
# The Starter Pack as one wide card (a showcase), then the six crystal packs and the Speed Pack as tiles. Each crystal
# pack carries its first-buy bonus ("First time: +60, once") while crystals are sold. The Speed Pack is sold HERE ONLY
# (7 Dec: it was in Supplies too, for 300 crystals), "Owned" once he has it. Without real purchases every tile says
# "Coming soon" and a tap says so (the billing path will call deliver_pack / set the flag).
# (w1_store, audit finding 6) IT IS THE MONEY PAGE: it has to look the most finished. Seven grey "Coming soon" buttons
# are ONE calm band at the top while nothing is sold (the tiles carry no button until then; a tap still says why); the
# six packs have names of their own, in the family of the coin packs (CRYSTAL_NAMES: display only, PACKS and every
# price untouched); the Speed Pack is a wide card like the Starter Pack, so no tile stands alone on a row; the biggest
# pack has its own picture as soon as Luna paints one (icons/crystals_6.png: crystal_pile looks for it).
const CRYSTAL_NAMES := {60: "Crystal Shard", 330: "Crystal Handful", 720: "Crystal Stash", 1600: "Crystal Pile", 4500: "Crystal Hoard", 10000: "Crystal Vault"}
const CRYSTAL_TILE_H := 150.0   # a pack tile without a price pill (before the Play release)

static func crystal_name(amount: int) -> String:
	return String(CRYSTAL_NAMES.get(amount, "Crystals"))

func _fill_crystals() -> void:
	var soon := func(): _toast("Opens with the Google Play release")
	if not REAL_MONEY:
		_page.add_child(_soon_band())
	var g: GridContainer = null
	var speed: Button = null
	for p in PACKS:
		var name: String = p[0]
		if name.begins_with("Starter"):
			var wide := _wide_card(UIKit.ic(Rewards.pack_pic("starter"), "starter"), name, _reward_row({"coins": 1500, "crystals": 100}), _pack_tag(String(p[2])) if REAL_MONEY else null)
			wide.name = "StarterPack"
			wide.pressed.connect(soon)
			_page.add_child(wide)
			continue
		if name.begins_with("Speed"):
			var owned := bool(d.get("speed_pack", false))
			var sstate: Control = _state_pill("Owned", "plain", null, UIKit.SOFT) if owned else (_pack_tag(String(p[2])) if REAL_MONEY else null)
			speed = _wide_card(UIKit.ic("ic_energy", "ui_energy"), "Speed Pack", _small("x2 game speed, forever"), sstate)
			speed.name = "SpeedPack"
			if owned:
				speed.disabled = true
				var spic := speed.find_child("WidePic", true, false) as Control
				if spic != null:
					(spic.get_child(0) as CanvasItem).modulate = Color(0.5, 0.55, 0.68, 0.8)
			else:
				speed.pressed.connect(soon)
			continue
		if g == null:
			g = _tile_grid("CrystalPacks")
		var amount := pack_amount(name)
		var bonus := first_bonus(d, amount) if first_shown() else 0
		var line: Variant = ""
		if bonus > 0:
			line = UIKit.label("First time: +%s, once" % full_num(bonus), 11, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			(line as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (the big packs take two lines, never cut)
		var b := _tile_sq({"id": "Crystals%d" % amount, "tex": crystal_pile(amount), "name": crystal_name(amount), "count": full_num(amount), "line": line,
			"state": _pack_tag(String(p[2])) if REAL_MONEY else null})
		if not REAL_MONEY and bonus <= 0:
			b.custom_minimum_size.y = CRYSTAL_TILE_H
		b.pressed.connect(soon)
		g.add_child(b)
	if speed != null:   # under the six packs, full width
		_page.add_child(speed)

# "Coming soon", once, for the whole tab (instead of on every tile)
func _soon_band() -> Control:
	var band := PanelContainer.new()
	band.name = "SoonBand"
	var sb := UIKit.glass(18.0)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	band.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var ic := TextureRect.new()
	ic.texture = UIKit.ic("ic_crystal", "ui_crystal")
	ic.custom_minimum_size = Vector2(28, 28)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	v.add_child(UIKit.title("Coming soon", 16, UIKit.TEXT))
	v.add_child(UIKit.label("Opens with the Google Play release", 12, UIKit.SOFT))
	h.add_child(v)
	band.add_child(h)
	return band

# ------------------------------------------------------------------ code (pop-up)
func _code_popup() -> void:
	# the standard sheet (UIKit.sheet, 2026-11-30)
	var sh := UIKit.sheet(self, {"title": "Enter a code", "sub": "A gift code pays once.", "pic": UIKit.ic("ic_gift"), "pic_px": 64, "pic_col": UIKit.GOLD, "close": ""})
	var layer: Control = sh.layer
	var v: VBoxContainer = sh.foot
	var input := LineEdit.new()
	input.placeholder_text = "CODE"
	input.custom_minimum_size = Vector2(0, 44)
	input.add_theme_font_size_override("font_size", 18)
	input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	input.max_length = 20
	v.add_child(input)
	var msg := UIKit.label("", 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(msg)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var close := UIKit.ghost_button("Close", 14)
	close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close.custom_minimum_size = Vector2(0, 42)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	row.add_child(close)
	var go := UIKit.gold_button("Redeem", 14)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.custom_minimum_size = Vector2(0, 42)
	row.add_child(go)
	v.add_child(row)
	var redeem := func():
		var code := input.text.strip_edges().to_upper()
		d = Progress.read()
		var used: Array = d.get("codes_used", [])
		if not CODES.has(code):
			msg.text = "Not a valid code"
			msg.add_theme_color_override("font_color", UIKit.RED)
		elif used.has(code):
			msg.text = "Already used"
			msg.add_theme_color_override("font_color", Color(1.0, 0.75, 0.4))
		else:
			used.append(code)
			d["codes_used"] = used
			Progress.grant(d, CODES[code])
			Progress.write(d)
			# on the Rewards family (sweep 2026-12-02: it was a gold line inside the sheet): the sheet goes, the card comes
			UIKit.close_sheet(layer)
			Rewards.card(self, "Gift code", Dictionary(CODES[code]), {"save": d})   # MEDIUM (rewards.gd)
			_fill()
	go.pressed.connect(redeem)
	input.text_submitted.connect(func(_t): redeem.call())
	input.grab_focus()

# the pod opening (the old lid-and-light animation that sat dead after this return went in the sweep of 2026-12-02)
func _chest_fx(reward: Dictionary, tier: String = "", count: int = 1, how: String = "") -> void:
	# BIG: the one pod opening (ChestReveal). The gold button on its summary offers the next pod while
	# one can still be opened: "Open another" (a Keycard, or the crystal price), "Open 10 more" with ten held.
	var o := {"save": d, "count": count, "paid": how}   # how it was paid decides the card of the unlock beat
	var again := _again(tier, count, how)
	if not again.is_empty():
		o["again"] = again
	ChestReveal.show(self, tier, reward, Callable(), o)

# what the summary's gold button offers after `count` pods opened by `how`: {} = nothing more to open
func _again(tier: String, count: int, how: String) -> Dictionary:
	if how == "" or not KEY_CHESTS.has(tier):
		return {}
	var c: Dictionary = KEY_CHESTS[tier]
	var keys: int = int(Materials.read(d).get(c.key, 0)) if String(c.key) != "" else 0
	if how == "crystals":
		var n: int = 10 if count >= 10 else 1
		var price: int = int(c.crystals) * (9 if n == 10 else 1)
		if int(d.get("crystals", 0)) < price and not DevTools.on:
			return {}
		return {"label": (("OPEN 10 MORE  ·  %d" if n == 10 else "OPEN ANOTHER  ·  %d") % price) + Fair.suffix(price), "icon": UIKit.ic("ic_crystal", "ui_crystal"), "call": _pod_again_crystals.bind(tier, n, price)}
	if count >= 10 and keys >= 10:
		return {"label": "OPEN 10 MORE", "icon": Materials.icon(String(c.key)), "call": func(): _open_many(tier, "key", 10)}
	if keys >= 1:
		return {"label": "OPEN ANOTHER", "icon": Materials.icon(String(c.key)), "call": func(): _open_many(tier, "key", 1)}
	return {}

# a pod's summary "OPEN ANOTHER · 300" for crystals asks first, as the pod's own buttons do (CONFIRM_FROM)
func _pod_again_crystals(tier: String, n: int, price: int) -> void:
	var c: Dictionary = KEY_CHESTS[tier]
	var again := ChestReveal._again_next   # (second look 2026-12-05: read before the question; the closing opening clears it at our first await)
	if not await _spend_ok(price, ("Open 10 %ss?" if n == 10 else "Open the %s?") % String(c.name), "Open 10" if n == 10 else "Open"):
		return
	_again_open(again, _open_many.bind(tier, "crystals", n))

# runs an "Open another" opening with ChestReveal's again flag as it was when the summary's button was pressed (a
# crystal one asks first, and the flag is cleared while the question is up): the next opening keeps its short beat.
# The flag is put back to false after, so an opening that stops early (not enough crystals) leaves nothing behind.
func _again_open(again: bool, open: Callable) -> void:
	ChestReveal._again_next = again
	open.call()
	ChestReveal._again_next = false

func _toast(text: String) -> void:
	# the one toast (UIKit.toast, 2026-11-30): gold for something gained, plain for a "not yet"
	var gain := text.begins_with("+ ") or text.begins_with("Bought") or text.begins_with("Traded")
	UIKit.toast(self, text, null, UIKit.GOLD if gain else UIKit.TEXT)

func _on_back_pressed() -> void:
	UIKit.go(self, "res://hub.tscn")

# the page rises and fades in over the world (UIKit.enter, dev157); no more black cut
func _fade_in_overlay() -> void:
	UIKit.enter(self)

func _tips() -> void:
	Tips.first(get_tree(), [["calendar", _gift_btn]])
	var hs := Progress.read()   # the small one-line hints (Hints)
	var hl: Array = []
	if Spin.open(hs):
		hl.append("spin")
	if Deals.open(hs):
		hl.append("deals")
	Hints.show(self, hl)

# capture hook: the "ask once" sheet of a big crystal spend (CAP_CALL="_dbg_confirm")
func _dbg_confirm() -> void:
	await _spend_ok(300, "Open the Legendary Pod?", "Open")

# capture hook: the unlock moments the Store shows (CAP_CALL="_dbg_moment|chip:splitter", "hero:orbit", "speed")
func _dbg_moment(what: String = "speed") -> void:
	match what.get_slice(":", 0):
		"chip":
			_chip_moment(what.get_slice(":", 1))
		"hero":
			_hero_joins(what.get_slice(":", 1))
		_:
			Moment.show(self, {"title": "Speed Pack", "chip": "UNLOCKED", "col": UIKit.GOLD, "tex": UIKit.ic("ic_energy", "ui_energy"), "text": "Fights can now run at double speed."})

# capture hook: the Daily Spin sheet
func _dbg_spin() -> void:
	SpinSheet.show(self)

func _dbg_pod_sheet(t: String = "u") -> void:   # capture hook: a pod's sheet (CAP_CALL="_dbg_pod_sheet|e")
	_chest_sheet(t)

# capture hook (REVIEW-pods.md): a pod opening with a FIXED sample reward, held at a named moment.
# spec "tier:what:stop": what = three (three plain cards), main (the pod's own best card), bonus (a bonus find),
# ten (ten real opens); stop = deal, show, sum, key@0.5 (the unlock beat held at that share of it), or nothing
# (plays on). After that, any of: free / crystals (how it was paid; a Keycard if neither), again (the shorter
# "Open another" beat), lite (battery saver). Example: e:main:key@0.5:crystals. A TEST save only: the sample is granted.
func _dbg_pod(spec: String = "u:three:deal") -> void:
	d = Progress.read()
	var tier := spec.get_slice(":", 0)
	var what := spec.get_slice(":", 1)
	var r := {}
	var count := 1
	match what:
		"ten":
			count = 10
			var rr := RandomNumberGenerator.new()
			rr.seed = 5
			var all: Array = []
			for i in 10:
				all.append_array(Array(chest_open_in(d, tier, "gift", rr).get("items", [])))
			if tier == "e":
				all.append({"k": "crystals", "n": 150, "rarity": "legendary", "bonus": true})
				Progress.grant(d, {"crystals": 150})
			r = {"items": all}
		"bonus":
			r = {"items": [{"k": "coins", "n": 150, "rarity": "common"}, {"k": "alloy", "n": 2, "rarity": "common"}, {"k": "key_e", "n": 1, "rarity": "epic", "bonus": true}]}
			Progress.grant(d, {"coins": 150, "alloy": 2, "key_e": 1})
		"coins2":   # the phone note of 2026-12-02: main coins and a bonus find of coins (two cards, one "Now")
			r = {"items": [{"k": "coins", "n": 600, "rarity": "common"}, {"k": "alloy", "n": 2, "rarity": "common"}, {"k": "coins", "n": 400, "rarity": "uncommon", "bonus": true}]}
			Progress.grant(d, {"coins": 1000, "alloy": 2})
		"main":
			if tier == "l":
				r = {"items": [{"k": "coins", "n": 2200, "rarity": "common"}, {"k": "cell", "n": 3, "rarity": "common"}, {"k": "lens", "n": 1, "rarity": "common"}, {"k": "crystals", "n": 400, "rarity": "legendary"}]}
				Progress.grant(d, {"coins": 2200, "cell": 3, "lens": 1, "crystals": 400})
			else:
				r = {"items": [{"k": "coins", "n": 900, "rarity": "common"}, {"k": "rotor", "n": 2, "rarity": "common"}, {"k": "cell", "n": 1, "rarity": "common"}, {"k": "core", "n": 1, "rarity": "epic"}]}
				Progress.grant(d, {"coins": 900, "rotor": 2, "cell": 1, "core": 1})
		_:
			r = {"items": [{"k": "coins", "n": 250, "rarity": "common"}, {"k": "barrel", "n": 1, "rarity": "common"}, {"k": "alloy", "n": 6, "rarity": "uncommon"}]}
			Progress.grant(d, {"coins": 250, "barrel": 1, "alloy": 6})
	Progress.write(d)
	var flags := spec.split(":").slice(3)
	var o := {"save": d, "count": count, "dbg_stop": spec.get_slice(":", 2), "paid": "free" if flags.has("free") else ("crystals" if flags.has("crystals") else "key")}
	ChestReveal._again_next = flags.has("again")
	if flags.has("lite"):
		Perf.apply("saver")
	var again := _again(tier, count, "crystals" if flags.has("crystals") else "key")   # (paid with crystals: the summary offers the crystal "Open another")
	if not again.is_empty():
		o["again"] = again
	ChestReveal.show(self, tier, r, Callable(), o)

# capture hook: open a chest for crystals and show the reveal
func _dbg_chest(t) -> void:
	d = Progress.read()
	var how := "crystals"
	if int(KEY_CHESTS[String(t)].crystals) <= 0:   # earned only (the Epic Pod): a Keycard for the capture
		Materials.add(d, String(KEY_CHESTS[String(t)].key), 1)
		how = "key"
	var r := chest_open_in(d, String(t), how)
	if not r.has("why"):
		ChestReveal.show(self, String(t), r, Callable(), {"save": d})

# ================================================================== PODS
# The daily gift card, the three pods as WIDE cards (picture left, what it is and how far to the counter's find right,
# its button under), the Beacons link, the stage bundles (one-time tiles: real money only, appear when earned, go when
# bought), "Have a code?" small at the foot.
var _supply_tab := 0
var _supply_kind := ""   # a section asked for by name (root meta "supply_kind", or an old "offers_tab"), opened once
var _supply_heads := {}  # section name -> its header on the page (where a link scrolls to)
var _clocks: Array = []  # [label, section key]: the "Ends in" clocks of Supplies (_clock_tick)

func _fill_pods() -> void:
	_gold_pod = false   # a pod whose FREE is ready takes the gold ahead of the gift and the 30-day prize above it
	for tier in CHEST_ORDER:
		var kc: Dictionary = KEY_CHESTS[String(tier)]
		if bool(kc.get("free", false)) and free_left_s(d, "chest_" + String(tier), DAY_S) == 0:
			_gold_pod = true
	var big_beacon := BeaconPage.home_open(d)   # (pn_home: the Recruit banner heads the tab once the beacon stands on Home)
	if big_beacon:
		_page.add_child(_beacon_banner())
	_gift_strip()
	if not big_beacon:   # (w1_store, finding 10: under the Recruit banner the three pod cards follow at once: each says "Pod" itself, and the header's line is what the third pod needs to stand above the bar)
		_page.add_child(UIKit.header("Supply pods"))
	var mats := Materials.read(d)
	for tier in CHEST_ORDER:
		_page.add_child(_chest_card(String(tier), mats))
	if not big_beacon:
		_page.add_child(_beacon_link())   # (before its stage: the small link, after the pods, as it was)
	_fill_stage_bundles()
	_page.add_child(_code_line())

# THE STAGE BUNDLES (StageOffers; were Offers > Stage): every fifth stage cleared earns one, bought once with real money.
# Only the ones not bought are shown (one goes the moment it is bought); none at all while real purchases are off.
func _fill_stage_bundles() -> void:
	if not StageOffers.on():
		return
	var open: Array = StageOffers.stages(d).filter(func(s): return not StageOffers.bought(d, int(s)))
	if bool(d.get("stage_offer_dot", false)):   # seen: the dot Home's announcement left goes
		d.erase("stage_offer_dot")
		Progress.write(d)
	if open.is_empty():
		return
	var h := _supply_head("Stage", "Stage bundles")
	_new_here("stage", h, true)
	var g := _tile_grid("StageBundles")
	for s in open:
		var o := StageOffers.offer(int(s))
		var t := _tile_sq({"id": "StageBundle%d" % int(s), "tex": UIKit.ic(Rewards.pack_pic("stage"), "ic_pack"), "name": "Stage %d" % int(s),
			"line": "Once", "state": _pack_tag(String(o.price)), "peek": Dictionary(o.reward)})
		t.pressed.connect(func(): _toast("Opens with the Google Play release"))   # (the billing path will call StageOffers.buy)
		g.add_child(t)

# ================================================================== SUPPLIES: THREE SUB-TABS (w1_store, 10 Dec: it was one scrolling page of the
# seven sections below; they are grouped under Free & deals | Coins & Fuel | Parts now, see _fill_supplies. The section
# names and what each sells are as listed here; only today's deals and the Season Pass still show an "Ends in" clock.)
# SETTLED-2026-12-07.md: each section header says how long is left, as a duration ("Ends in 6 h 12 m"). In this order:
#   Today       the free Daily Pack FIRST, the Daily Spin, today's three deals (Deals)          ends at 00:00 UTC
#   This week   the free Weekly Pack (from stage 10)                                            ends with the event week
#   This month  the Season Pass as one wide banner on top, the free Monthly Pack (from stage 10) ends with the season
#   Coins       the six coin packs (OFFERS)
#   Fuel        the crystal top-up (Energy.refill, as Home's Fuel sheet), once anything costs Fuel
#   Parts       the part list (PART_DEALS), once the Workshop is open
#   Special     the essence and the material lines (SPECIALTY)
# A link asks for a section by name ("supply_kind": SUPPLY_KINDS; "Sale" is Today) or by its place among the sections
# shown ("supply_tab", captures): the page opens at that section's header.
const SUPPLY_KINDS := ["Sale", "Week", "Month", "Coins", "Fuel", "Parts", "Special"]

# THREE SUB-TABS, NO LONG SCROLL, NO HOLES (w1_store, audit finding 2; Rudy's menu rule: sub-tabs, not long scrolls).
# The seven sections used to stand under each other on one page, three of them one tile alone in a three-wide grid.
#   Free & deals   the free packs and the Daily Spin on ONE row (Daily, Spin, Weekly, Monthly: as many as are open,
#                  sharing the row's width; the Daily Pack alone is one wide card), today's three deals with their
#                  clock, then the Season Pass banner with the season's clock
#   Coins & Fuel   the six coin packs, the Fuel top-up as one wide card
#   Parts          the parts (three across), the special parts (four: two by two)
# A link still asks for a section by its old name (SUPPLY_KINDS) or its place: the sub-tab that holds it opens
# (SUPPLY_SUB) and the list stands at its header. What is sold, for how much and when is unchanged.
const SUPPLY_SUB := {"Sale": 0, "Week": 0, "Month": 0, "Coins": 1, "Fuel": 1, "Parts": 2, "Special": 2}
var _supply_sub := 0

# the sections on sale today, in the old page's order (a link by place counts along these)
func _supply_shown() -> Array:
	var out: Array = ["Sale"]
	if not free_locked(d, "pack_weekly"):
		out.append("Week")
	if not free_locked(d, "pack_monthly") or Season.open(d):
		out.append("Month")
	out.append("Coins")
	if Energy.in_use(d):
		out.append("Fuel")
	if Unlocks.open(d, "workshop"):
		out.append("Parts")
	out.append("Special")
	return out

func _supply_sub_names() -> Array:
	return ["Free & deals" if Deals.open(d) else "Free", "Coins & %s" % Energy.WORD if Energy.in_use(d) else "Coins", "Parts"]

func _fill_supplies() -> void:
	_clocks = []
	for k in SUPPLY_KINDS:
		_supply_heads.erase(k)
	if _supply_kind == "" and _supply_tab > 0:   # a link by place: the section's name
		var shown := _supply_shown()
		_supply_kind = String(shown[clampi(_supply_tab, 0, shown.size() - 1)])
	_supply_tab = 0
	if SUPPLY_SUB.has(_supply_kind):
		_supply_sub = int(SUPPLY_SUB[_supply_kind])
	var crystals := int(d.get("crystals", 0))
	var subs := UIKit.sub_tabs(_supply_sub_names(), _supply_sub, func(i: int) -> void:
		var was := _supply_sub
		_supply_sub = i
		_fill("sub", signi(i - was)), [bool(tab_dot_list(d)[T_SUPPLIES]), false, false])
	subs.name = "SupplySubs"
	_page.add_child(subs)
	match _supply_sub:
		0: _supplies_free()
		1: _supplies_coins(crystals)
		_: _supplies_parts(crystals)
	# (review of w1_store) A LINK TO A SECTION THAT IS NOT OPEN YET LETS GO HERE: "Parts" before the Forge, the Weekly
	# Pack before stage 17. Its sub-tab is open now, but it has no header for _open_section to find, so the link stayed
	# set, and every later fill put this sub-tab back: no other sub-tab of Supplies could be picked any more.
	if SUPPLY_SUB.has(_supply_kind) and not (_supply_heads.has(_supply_kind) and is_instance_valid(_supply_heads[_supply_kind])):
		_supply_kind = ""

# FREE & DEALS (LONGEVITY-MAP.md item 7: the day's Store things are one visit with one red dot)
func _supplies_free() -> void:
	var week := not free_locked(d, "pack_weekly")
	var month := not free_locked(d, "pack_monthly")
	var spin := Spin.open(d)   # (hidden until it opens: 2026-12-02)
	var fh := _supply_head("Sale", "Free")
	if week:
		_supply_heads["Week"] = fh
	if month:
		_supply_heads["Month"] = fh
	var n_free := 1 + (1 if spin else 0) + (1 if week else 0) + (1 if month else 0)
	if n_free == 1:   # the Daily Pack alone: one wide card, never one tile beside two holes
		var one := VBoxContainer.new()
		one.name = "TodayFree"
		one.add_child(_pack_tile(PACKS_FREE[0], true))
		_page.add_child(one)
	else:
		var tg := _tile_grid("TodayFree")
		tg.columns = n_free
		tg.add_child(_pack_tile(PACKS_FREE[0]))
		if spin:
			var sq := _spin_tile()
			tg.add_child(sq)
			_new_here("spin", sq)
			sq.pressed.connect(func(): _seen_here("spin"))
		if week:
			var wt := _pack_tile(PACKS_FREE[1])
			tg.add_child(wt)
			_new_here("packs", wt, true)
		if month:
			tg.add_child(_pack_tile(PACKS_FREE[2]))
	if Deals.open(d):
		var clock := UIKit.label("Ends in " + dur_text(period_left_s(DAY_S)), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
		clock.name = "SaleClock"
		clock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_clocks.append([clock, DAY_S])
		var dh := _supply_head("Deals", "Today's deals", clock)
		_new_here("deals", dh, true)
		var dg := _tile_grid("TodayDeals")
		var deals: Array = Deals.today()
		dg.columns = _cols_for(deals.size())
		for deal in deals:
			dg.add_child(_deal_tile(deal))
	if Season.open(d):
		var sb := _season_banner()
		_page.add_child(sb)
		_supply_heads["Month"] = sb
	# what opens next here, as one quiet line (hide what is locked, tease one thing: Rudy 2 Dec)
	var soon: Array = []
	if not week:
		soon.append([int(FREE_FROM.get("pack_weekly", 0)), "Weekly and Monthly Pack"])
	if not spin:
		soon.append([Spin.SPIN_FROM, "Daily Spin"])
	if not Deals.open(d):
		soon.append([Deals.DEALS_FROM, "Today's deals"])
	soon.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	if not soon.is_empty():
		var tease := UIKit.locked_chip_row(UIKit.need_stage(int(soon[0][0])), String(soon[0][1]))   # (w2_polish 3: the one locked wording)
		tease.name = "SupplyNext"
		_page.add_child(tease)

# COINS & FUEL
func _supplies_coins(crystals: int) -> void:
	_section("Coins", "Coins")
	var cg := _tile_grid("CoinPacks")
	for o in OFFERS:
		var oo: Dictionary = o
		var oc: int = int(Dictionary(oo.get("reward", {})).get("coins", 0))
		var b := _tile_sq({"tex": UIKit.ic("coins_%d" % coin_pile(oc), "ic_coin"), "name": String(oo.name), "count": full_num(oc),
			"state": _price_pill(int(oo.price), crystals >= int(oo.price))})
		b.pressed.connect(func(): _buy(oo))
		cg.add_child(b)
	if Energy.in_use(d):   # (review 7 Dec: not sold while nothing costs fuel yet, like Home's counter)
		_section("Fuel", Energy.WORD)   # (Rudy's 7 Dec note 13)
		var have := Energy.update(d)
		var line := _small("You have %d / %d" % [have, Energy.MAX])
		var fw := _wide_card(load("res://icons/ic_bolt.svg"), "+%d %s" % [Energy.REFILL, Energy.WORD], line, _price_pill(Energy.REFILL_PRICE, crystals >= Energy.REFILL_PRICE))
		fw.name = "FuelRefill"
		fw.pressed.connect(_buy_fuel)
		_page.add_child(fw)

# PARTS
func _supplies_parts(crystals: int) -> void:
	if Unlocks.open(d, "workshop"):   # parts once the Workshop is open
		var ph := _section("Parts", "Parts")
		_new_here("parts", ph, true)
		_fill_part_grid(PART_DEALS, crystals)
	_section("Special", "Special parts")
	_fill_part_grid(SPECIALTY, crystals)

# how many tiles across leave no hole: threes when they divide, four as two by two, two as halves, one whole
static func _cols_for(n: int) -> int:
	if n <= 0 or n % TILE_COLS == 0:
		return TILE_COLS
	if n == 4 or n == 2:
		return 2
	if n == 1:
		return 1
	return TILE_COLS

# a section's header, remembered by name (where a link scrolls to); `period` > 0 = a time-boxed section with its
# "Ends in" clock at the right (the time left of the day, the event week or the season's 30 days, all at 00:00 UTC)
func _section(key: String, text: String, period: int = 0) -> Control:
	var clock: Label = null
	if period > 0:
		clock = UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
		clock.name = "SaleClock" if key == "Sale" else "Clock" + key
		clock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_clocks.append([clock, period])
		clock.text = "Ends in " + dur_text(period_left_s(period))
	return _supply_head(key, text, clock)

func _supply_head(key: String, text: String, right: Control = null) -> Control:
	var h := UIKit.header(text)
	h.name = "Head" + key
	if right != null:
		h.add_child(right)
	_page.add_child(h)
	_supply_heads[key] = h
	return h

# the clocks tick (every 20 s while the Store is open); a new UTC day refills the pages (_day_check: the week and the
# season turn at a day's turn too)
func _clock_tick() -> void:
	for c in _clocks:
		var l: Label = c[0]
		if is_instance_valid(l):
			l.text = "Ends in " + dur_text(period_left_s(int(c[1])))
	_day_check()

# seconds to the next sale day (Deals.day: a UTC day)
static func sale_left_s() -> int:
	return period_left_s(DAY_S)

# a link asked for a section: open the page there (by name, or by its place among the Supplies sections shown)
func _open_section() -> void:
	var want := _supply_kind   # (a link by place was turned into its name by _fill_supplies, which also opened its sub-tab)
	if want == "" or not _supply_heads.has(want) or not is_instance_valid(_supply_heads[want]):
		return
	var h: Control = _supply_heads[want]
	if not _page.is_ancestor_of(h):   # (that section is on another tab)
		return
	_supply_kind = ""
	_supply_tab = 0
	if h.get_index() <= 1:   # the first section under the sub-tab row: the list opens at its top, the sub-tabs in view
		return
	if _returning:   # (w2_polish 1) a return: the list is where it was left (ScrollMemory), not at the section's head
		_returning = false
		return
	_scroll_to_section(want, tab)

# open tab `on`'s list at a section's header (once it is laid out)
func _scroll_to_section(key: String, on: int = T_SUPPLIES) -> void:
	var h: Control = _supply_heads.get(key, null)
	var ks := KineticScroll.of(_tab_pages[on])
	if h == null or ks == null:
		return
	for i in 3:   # (the page sorts its rows first)
		if not is_inside_tree():   # (q_bar, 10 Dec: the Store was left meanwhile; get_tree() is null then and the await was a script error)
			return
		await get_tree().process_frame
	if is_instance_valid(h) and is_instance_valid(ks):
		ks.scroll_to(maxf(h.position.y - 4.0, 0.0), false)
	# (review 7 Dec: the rows above still settle for about a third of a second after that, moving the header up by
	# ~11 px, so the Coin packs link left "Coin packs" cut in half under the tab strip. The list follows the header
	# until it stands still, and lets go at the first touch.)
	# (review 2 of 7 Dec: "still for 10 frames" let go before the rows began to settle when the first frames came quickly
	# (the Coins link left "Coins" cut in half again); it now follows for at least 40 frames AND 0.6 s, whichever is later)
	var still := 0
	var t0 := Time.get_ticks_msec()
	for i in 240:
		if not is_inside_tree():
			return
		await get_tree().process_frame
		if not is_instance_valid(h) or not is_instance_valid(ks) or ks.is_catching() or tab != on:
			return
		var want := clampf(h.position.y - 4.0, 0.0, ks.max_scroll())   # (a section near the end: as far as the list goes)
		if absf(ks.scroll_y - want) > 0.5:
			ks.scroll_to(want, false)
			still = 0
		else:
			still += 1
			if still >= 10 and i >= 40 and Time.get_ticks_msec() - t0 >= 600:
				return

# a free pack (Daily / Weekly / Monthly): FREE (the page's first ready FREE is gold), "Claimed" once taken this period;
# the "?" shows what is inside
# (`wide`: the same pack as one wide card, when it is the only free thing on its row: w1_store, finding 2)
func _pack_tile(p: Dictionary, wide: bool = false) -> Button:
	var left_s := free_left_s(d, "pack_" + String(p.id), int(p.every))
	var per := String({DAY_S: "today", WEEK_S: "this week", MONTH_S: "this month"}.get(period_s(int(p.every)), "today"))
	var got := resolve(d, p.free)
	var state := _state_pill("FREE", "free") if left_s == 0 else _state_pill("Claimed", "plain", null, UIKit.SOFT)
	var b: Button
	if wide:
		b = _wide_card(UIKit.ic(Rewards.pack_pic(String(p.id)), "ic_pack"), String(p.name), _small(limit_text(1 if left_s == 0 else 0, 1, per)), state)
		b.name = "Pack_" + String(p.id)
		var wpic := b.find_child("WidePic", true, false) as Control
		if wpic != null:
			if left_s > 0:
				(wpic.get_child(0) as CanvasItem).modulate = Color(0.5, 0.55, 0.68, 0.8)
			var q := _peek_button(got)   # (what is inside, as on the tile)
			q.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			q.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			q.offset_left = -PEEK_HIT + 6.0
			q.offset_right = 6.0
			q.offset_top = -6.0
			q.offset_bottom = PEEK_HIT - 6.0
			wpic.add_child(q)
	else:
		b = _tile_sq({"id": "Pack_" + String(p.id), "tex": UIKit.ic(Rewards.pack_pic(String(p.id)), "ic_pack"), "name": String(p.name),
			"line": limit_text(1 if left_s == 0 else 0, 1, per), "peek": got, "dim": left_s > 0, "state": state})
	var pk: Dictionary = p
	b.pressed.connect(func():
		d = Progress.read()
		var wait := free_left_s(d, "pack_" + String(pk.id), int(pk.every))
		if wait > 0:
			_toast("Back in " + dur_text(wait))
			return
		var reward := resolve(d, pk.free)
		if claim_pack_in(d, pk) != "":
			return
		Progress.write(d)
		Sfx.play("coin")
		Rewards.card(self, String(pk.get("name", "Free pack")), reward, {"save": d})   # MEDIUM (rewards.gd)
		_fill())
	return b

# the Daily Spin: FREE once a day, then up to EXTRA_MAX more for crystals (its sheet: spin_sheet.gd)
func _spin_tile() -> Button:
	var left := Spin.left(d)
	var state: PanelContainer
	if Spin.free_ready(d):
		state = _state_pill("FREE", "free")
	elif left <= 0:
		state = _state_pill("Done", "plain", null, UIKit.SOFT)
	else:
		state = _price_pill(Spin.cost(d), int(d.get("crystals", 0)) >= Spin.cost(d) or DevTools.on)
	var sq := _tile_sq({"id": "DailySpin", "tex": UIKit.ic("ic_gift"), "name": "Daily Spin", "line": limit_text(left, 1 + Spin.EXTRA_MAX, "today"),
		"state": state, "dim": left <= 0})
	sq.pressed.connect(func():
		SpinSheet.show(self, func():
			d = Progress.read()
			_fill()))
	return sq

# one of today's deals: once a day each, a crystal or coin price, "was N" only where that is a real price (honest_was)
func _deal_tile(deal: Dictionary) -> Button:
	var dl: Dictionary = deal
	var gone: bool = Deals.bought(d).has(String(dl.id))
	var can: bool = Deals.why_not(d, dl) == ""
	var shut: bool = not gone and Deals.locked(d, dl) != ""   # Season XP while the season track is shut or full (Deals.locked)
	var dstate: PanelContainer
	if gone:
		dstate = _state_pill("Bought", "plain", null, UIKit.SOFT)
	elif shut:   # the locked state (a padlock and the stage), not a red price money cannot fix
		var season_on := Season.open(d)
		dstate = _state_pill("Track full" if season_on else UIKit.need_stage(Season.SEASON_FROM), "plain", null if season_on else UIKit.ic("ui_padlock"), UIKit.SOFT)
	elif String(dl.cur) == "crystals":   # (a crystal price with its real-money price: _price_pill, fair.gd)
		dstate = _price_pill(int(dl.cost), can)
	else:
		dstate = _state_pill(full_num(int(dl.cost)), "plain", UIKit.ic("ic_coin", "ui_coin"), UIKit.TEXT if can else UIKit.RED)
	# the name without its number when it is one thing ("8 Plasma Cells" -> "Plasma Cells", the 8 in the corner)
	var give: Dictionary = dl.give
	var nm := String(dl.name)
	var count := ""
	if give.size() == 1:
		var n := int(give.values()[0])
		var lead := nm.get_slice(" ", 0).replace(",", "")
		if lead.is_valid_int() and int(lead) == n:
			nm = nm.substr(nm.find(" ") + 1)
		count = "x" + full_num(n) if not give.has("coins") else full_num(n)
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 6)
	line.add_child(UIKit.label(limit_text(0 if gone else 1, 1, "today"), 11, UIKit.SOFT))
	var was := honest_was(d, dl) if not gone else 0
	if was > 0:
		line.add_child(_was_label(was))
	for c in line.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dsq := _tile_sq({"id": "Deal_" + String(dl.id), "tex": UIKit.ic(String(dl.icon), "ic_gift"), "name": nm, "count": count, "line": line,
		"state": dstate, "dim": gone or shut, "peek": give if give.size() > 1 else {}})
	dsq.pressed.connect(func():
		d = Progress.read()
		var why := Deals.buy(d, String(dl.id))
		if why != "":
			_toast(why)
			return
		Progress.write(d)
		Sfx.play("buy")
		Rewards.small(self, get_local_mouse_position(), dl.give)   # SMALL: flies to the counters
		_fill())
	return dsq

# THE SEASON PASS: one wide banner on top of This month (a showcase, SETTLED-2026-12-07.md). Its tiers and the premium
# track live on its own page; rewards waiting show as CLAIM (this tab's dot, tab_dot_list).
func _season_banner() -> Button:
	var claim := Season.claimable(d)
	# (w1_store: the banner stands without a "This month" header now, so the season's clock is its second line)
	var line := VBoxContainer.new()
	line.add_theme_constant_override("separation", 2)
	var l1 := _small("Tier %d of %d  ·  %s" % [Season.tier(d), Season.TIERS, Season.name_of()])
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.add_child(l1)
	var clock := _small("Ends in " + dur_text(period_left_s(MONTH_S)))
	clock.name = "ClockMonth"
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_clocks.append([clock, MONTH_S])
	line.add_child(clock)
	var w := _wide_card(UIKit.ic("tab_trophies", "ic_rank"), "Season Pass", line,
		_state_pill("CLAIM", "free") if claim else _state_pill("Open", "plain", null, UIKit.TEXT))
	w.name = "SeasonPass"
	w.pressed.connect(func():
		_seen_here("season")
		get_tree().root.set_meta("season_from_store", true)   # (its Back comes back here, to This month)
		UIKit.mark_return(self, "store")   # (w2_polish 1: ... where the list was left)
		UIKit.go(self, "res://season_page.tscn"))
	_new_here("season", w)
	return w

func _buy_fuel() -> void:
	d = Progress.read()
	if int(d.get("crystals", 0)) < Energy.REFILL_PRICE:
		Sfx.play("locked"); _toast("Not enough crystals")
		return
	if not await _spend_ok(Energy.REFILL_PRICE, "Buy +%d %s?" % [Energy.REFILL, Energy.WORD], "Buy"):
		return
	d = Progress.read()   # (the save as it is after the question)
	if not Energy.refill(d):
		return
	Progress.write(d)
	Sfx.play("buy")
	_toast("+%d %s" % [Energy.REFILL, Energy.WORD])
	_fill()

# Luna's coin piles (store2): six coin piles, one per coin pack size (Luna painted coins_5 and coins_6 on 4 Dec, so no
# two packs share a pile)
static func coin_pile(coins: int) -> int:
	return 1 + (1 if coins >= 1000 else 0) + (1 if coins >= 2000 else 0) + (1 if coins >= 4000 else 0) + (1 if coins >= 8000 else 0) + (1 if coins >= 15000 else 0)

# Supplies > Parts / Special parts: a part (or material) a tile ("ess" = the essence the picked planet is weak to)
func _fill_part_grid(list: Array, crystals: int) -> void:
	var sg := _tile_grid()
	sg.columns = _cols_for(list.size())   # (four special parts stand two by two: no tile alone on a row)
	var have := Parts.read(d)
	for item in list:
		var deal: Dictionary = item
		var resolved := resolve(d, {String(deal.kind): int(deal.n)})
		var real: String = resolved.keys()[0]
		var price: int = int(deal.n) * int(Parts.kind(real).crystals)
		var sb := _tile_sq({"tex": _reward_icon(real), "name": String(Parts.kind(real).name), "count": "x%d" % int(deal.n),
			"line": "Have %s" % full_num(int(have.get(real, 0))), "state": _price_pill(price, crystals >= price or DevTools.on)})
		sb.pressed.connect(func(): _buy_kind(deal))
		sg.add_child(sb)

# one wide card: the picture left, the name and a line under it, the state pill (price) right. The whole card is the
# button. Showcase things (SETTLED-2026-12-07.md: the Starter Pack, the Season Pass) and, since w1_store, anything that
# would stand alone on a row of tiles: the Speed Pack, the Fuel top-up, the Daily Pack while it is the only free thing.
func _wide_card(tex: Texture2D, title_text: String, line: Control, state: Control) -> Button:
	var wide := _square()
	wide.custom_minimum_size = Vector2(0, 112)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 14.0
	h.offset_right = -14.0
	h.offset_top = 10.0
	h.offset_bottom = -10.0
	h.add_theme_constant_override("separation", 12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := _floating(tex, 88.0, 0.0)
	pic.custom_minimum_size = Vector2(96, 88)
	pic.name = "WidePic"
	h.add_child(pic)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 6)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(UIKit.title(title_text, 20, UIKit.TEXT))
	if line != null:
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if line is Label:
			(line as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		elif line is BoxContainer:
			(line as BoxContainer).alignment = BoxContainer.ALIGNMENT_BEGIN
		tv.add_child(line)
	h.add_child(tv)
	if state != null:   # (no pill: a thing that cannot be bought yet, the Crystals tab before the Play release)
		state.custom_minimum_size = Vector2(92, 40)
		state.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(state)
	wide.add_child(h)
	return wide

# a chest as one wide card: the picture left; right its name, your keys, the bar to the pity
# item and ONE button (FREE, a key, or the crystal price). Tap the card for x10 and the odds.
func _chest_card(tier: String, mats: Dictionary) -> Button:
	var c: Dictionary = KEY_CHESTS[tier]
	var rc: Color = UIKit.RARITY.get(String(c.color), UIKit.CYAN)
	var b := _square()
	b.custom_minimum_size = Vector2(0, 150)
	# no plain surface (DESIGN-BAR rule 7; a LOCAL recipe, Rewards.Sheen / Rewards.lift, to be swapped for the shared
	# one in ui_kit.gd): the card is lit from the top in the pod's colour and the picture sits on a soft glow
	var sheen := Rewards.Sheen.new()
	sheen.top = Color(rc.lightened(0.2), 0.16)
	sheen.radius = 24.0
	sheen.inset = 1.0
	sheen.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sheen)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12.0
	h.offset_right = -14.0
	h.offset_top = 12.0
	h.offset_bottom = -12.0
	h.add_theme_constant_override("separation", 14)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(124, 0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fbox := UIKit.box(Color(rc.r * 0.1 + 0.04, rc.g * 0.1 + 0.06, rc.b * 0.1 + 0.1), Color(rc, 0.45), 18, 1)
	Rewards.lift(fbox, rc, 6)
	frame.add_theme_stylebox_override("panel", fbox)
	var fglow := Rewards.Glow.new()
	fglow.col = rc
	fglow.k = 2.2
	fglow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(fglow)
	frame.add_child(pod_pic(tier, 100.0, CHEST_ORDER.find(tier) * 0.5, _pod_col(tier), null, POD_SHOWCASE_PAD))   # (lunaart: showcase size)
	frame.clip_contents = true   # the Legendary rings may run past the tile: clipped
	h.add_child(frame)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.title(String(c.name), 18, rc.lightened(0.25))
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(nm)
	var keys: int = int(mats.get(c.key, 0)) if String(c.key) != "" else 0
	if String(c.key) != "":
		head.add_child(UIKit.iconed(Materials.icon(String(c.key)), str(keys), 14, UIKit.TEXT, 20.0))
	v.add_child(head)
	if int(c.pity) > 0:
		var into: int = opens_of(d, tier) % int(c.pity)
		var bar := ProgressBar.new()
		bar.max_value = int(c.pity)
		bar.value = into
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 6)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", UIKit.pill(UIKit.T_TRACK, 3, Vector2.ZERO))
		bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.GOLD, 3, Vector2.ZERO))
		v.add_child(bar)
		v.add_child(UIKit.label("%d / %d to %s" % [into, int(c.pity), String(c.pity_text)], 12, UIKit.SOFT))   # the counter as a goal (REVIEW-pods.md)
	else:
		v.add_child(UIKit.label("Five items, one of them Legendary", 12, UIKit.SOFT))
	# the one button
	var left_s := free_left_s(d, "chest_" + tier, DAY_S) if c.free else -1
	var how := "crystals"
	var act: Button
	if left_s == 0:
		how = "free"
		act = Button.new()
		act.name = "PodFree_" + tier   # (fresh review: the Store points at it when Home sent him here for his free pod, _point_free)
		act.text = "FREE"
		act.add_theme_font_override("font", UIKit.title_font())
		act.add_theme_font_size_override("font_size", 17)
		# the ready FREE is the page's one gold button (a second one, if ever, the dark button with gold words)
		var gs := UIKit.pill(UIKit.GOLD if _gold_left else UIKit.CARD_HI, 14, Vector2(10, 4))
		var ink: Color = UIKit.GOLD_INK if _gold_left else UIKit.GOLD
		_gold_left = false
		for stn in ["normal", "hover", "pressed"]:
			act.add_theme_stylebox_override(stn, gs)
		act.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
			act.add_theme_color_override(cn, ink)
		TouchPad.pad(act)   # (the other kinds are kit buttons, which already answer over 50: REVIEW-fuelcap.md)
		UIKit.press_fx(act)
	elif keys > 0:
		how = "key"
		act = UIKit.gold_button("OPEN", 16) if _gold_left else UIKit.teal_button("OPEN", 16)   # (one gold thing a screen: _gold_left)
		_gold_left = false
		act.add_theme_font_override("font", UIKit.title_font())
		act.icon = Materials.icon(String(c.key))
		act.add_theme_constant_override("icon_max_width", 20)
	elif int(c.crystals) > 0 and Fair.paid_random_blocked(d):   # the Belgium rule (fair.gd): no crystal open; the sheet says so
		how = "sheet"
		act = UIKit.ghost_button("Not in your region", 12)
	elif int(c.crystals) <= 0:   # earned only (the Epic Pod, 2026-12-02): no crystal price; the card's sheet says where Keycards come from
		how = "sheet"
		act = UIKit.ghost_button("Keycard needed", 13)
		act.icon = Materials.icon(String(c.key))
		act.add_theme_constant_override("icon_max_width", 18)
	else:
		act = UIKit.teal_button(str(int(c.crystals)), 16)
		act.icon = UIKit.ic("ic_crystal", "ui_crystal")
		act.add_theme_constant_override("icon_max_width", 20)
		act.add_theme_font_override("font", UIKit.title_font())
		if not DevTools.on and int(d.get("crystals", 0)) < int(c.crystals):   # cannot pay: the number in red
			for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
				act.add_theme_color_override(cn, UIKit.RED)
	act.custom_minimum_size = Vector2(0, 42)
	var open_how := how
	act.pressed.connect(func():
		if open_how == "sheet":
			_chest_sheet(tier)
		else:
			if open_how == "crystals" and not await _spend_ok(int(c.crystals), "Open the %s?" % String(c.name), "Open"):
				return
			_open_key_chest(tier, open_how))
	# TWO BUTTONS (REVIEW-pods.md): OPEN (one; the summary then offers "Open another"), and OPEN 10 beside it
	# only while ten can be opened at once (ten Keycards held, or the crystals for ten when none are held)
	var ten_how := ""
	if how == "key" and keys >= 10:
		ten_how = "key"
	elif how == "crystals" and not DevTools.on and int(d.get("crystals", 0)) >= int(c.crystals) * 9 and not Fair.paid_random_blocked(d):
		ten_how = "crystals"
	if ten_how == "":
		v.add_child(act)
	else:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		act.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(act)
		var ten := UIKit.teal_button("OPEN 10" if ten_how == "key" else "10  ·  %d" % (int(c.crystals) * 9), 15)
		ten.add_theme_font_override("font", UIKit.title_font())
		ten.custom_minimum_size = Vector2(0, 42)
		ten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ten.pressed.connect(func():
			if ten_how == "crystals" and not await _spend_ok(int(c.crystals) * 9, "Open 10 %ss?" % String(c.name), "Open 10"):
				return
			_open_many(tier, ten_how, 10))
		row.add_child(ten)
		v.add_child(row)
	# the real-money price of each crystal price, small, under its button (fair.gd; only while crystals are sold). Not
	# inside the buttons: "10 · 2700 ≈ $27.00" ran past the card's edge at 480 wide (review 2026-12-05)
	if how == "crystals" and Fair.show_money():
		var money := HBoxContainer.new()
		money.name = "PodMoney"
		money.add_theme_constant_override("separation", 8)
		money.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for pr in ([int(c.crystals)] + ([int(c.crystals) * 9] if ten_how == "crystals" else [])):
			var ml := UIKit.label(Fair.money_text(int(pr)), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ml.mouse_filter = Control.MOUSE_FILTER_IGNORE
			money.add_child(ml)
		v.add_child(money)
	if left_s > 0:
		v.add_child(UIKit.label("Free again in %s" % (left_text(left_s) if left_s >= LOCKED_S else dur_text(left_s)), 11, UIKit.SOFT))
	b.pressed.connect(func(): _chest_sheet(tier))
	return b

# a red dot on Supplies: the day's free pack or free spin waits there (the deals themselves never light one)
static func today_free(save: Dictionary) -> bool:
	return free_left_s(save, "pack_daily", DAY_S) == 0 or Spin.free_ready(save)

# ================================================================== EVENT: tokens from the weekly event, traded here
func _fill_event() -> void:
	var tok := UIKit.ic("ic_token", "mat_token")
	var head := UIKit.panel(22)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 12)
	var tr := TextureRect.new()
	tr.texture = tok
	tr.custom_minimum_size = Vector2(52, 52)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hh.add_child(tr)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	hv.add_theme_constant_override("separation", 2)
	hv.add_child(UIKit.title("%s tokens" % UIKit.num(Events.tokens(d)), 20, UIKit.GOLD))
	var sub := UIKit.label(("From %s in Modes  ·  ends in %s" % [String(Events.theme().name), dur_text(Events.ends_in_s())]) if Events.open(d) else "The weekly event opens after stage %d." % Events.EVENT_FROM, 12, UIKit.SOFT)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(sub)
	hh.add_child(hv)
	head.add_child(hh)
	_page.add_child(head)
	var g := _tile_grid("EventShop")
	for it in Events.SHOP:
		var item: Dictionary = it
		var left: int = int(item.limit) - Events.shop_bought(d, String(item.id))
		var can: bool = Events.shop_why_not(d, String(item.id)) == ""
		var state := _state_pill("Sold out", "plain", null, UIKit.SOFT) if left <= 0 else _state_pill(str(int(item.cost)), "plain", tok, UIKit.TEXT if can else UIKit.RED)
		var give: Dictionary = item.give
		var nm := String(item.name)
		var count := ""
		if give.size() == 1:
			var n := int(give.values()[0])
			var lead := nm.get_slice(" ", 0).replace(",", "")
			if lead.is_valid_int() and int(lead) == n:
				nm = nm.substr(nm.find(" ") + 1)
			count = full_num(n) if give.has("coins") or give.has("crystals") else "x%d" % n
		var sq := _tile_sq({"id": "EventItem_" + String(item.id), "tex": UIKit.ic(String(item.icon), "ic_gift"), "name": nm, "count": count,
			"line": limit_text(left, int(item.limit), "this week"), "state": state, "dim": left <= 0})
		sq.pressed.connect(func():
			d = Progress.read()
			var why := Events.shop_buy(d, String(item.id))
			if why != "":
				_toast(why)
				return
			Progress.write(d)
			Sfx.play("buy")
			Rewards.small(self, get_local_mouse_position(), item.give)   # SMALL: flies to the counters
			_fill())
		g.add_child(sq)

func _dbg_peek(tile: String = "Pack_daily") -> void:   # capture hook: a tile's "?" peek (CAP_CALL="_dbg_peek|Pack_weekly")
	var t := _page.find_child(tile, true, false)
	if t == null:
		return
	var q := t.find_child("Peek", true, false) as Button
	if q != null:
		q.pressed.emit()

func _dbg_gifts() -> void:   # capture hook: the 30-day drawer (CAP_CALL="_dbg_gifts")
	_gifts_drawer()

func _dbg_claim() -> void:   # capture hook: tap today's gift (a mystery day opens its pod)
	_claim_today()

func _dbg_month_pick(mark: String = "14") -> void:   # capture hook: the 30-day pick (CAP_CALL="_dbg_month_pick|30" for the heroes)
	_month_claim(int(mark))

# capture hook for the motion pass: one second in, do what a tap would (CAP_CALL="_dbg_motion|tab", "sub", "buy")
func _dbg_motion(what: String = "tab") -> void:
	await get_tree().create_timer(1.0).timeout
	match what:
		"tab":
			(_tabs_row as TabStrip).tap(1)   # (as a finger would: the pager slides, phase 2)
		"sub":   # (no sub-tabs any more: the Supplies tab, as a tab tap)
			(_tabs_row as TabStrip).tap(T_SUPPLIES)
		_:
			for b in _page.find_children("*", "Button", true, false):
				if b.get_parent() is GridContainer:   # the first coin tile, as if it had been tapped
					UIKit._tapped = b
					UIKit._tapped_ms = Time.get_ticks_msec()
					break
			d["crystals"] = int(d.get("crystals", 0)) - 50
			d["coins"] = int(d.get("coins", 0)) + 1000
			_fill()

static func _pod_col(tier: String) -> Color:   # the light of a pod's tier on its platform
	return {"u": Color(0.3, 0.85, 0.9), "e": Color(0.72, 0.45, 1.0), "l": Color(1.0, 0.78, 0.3)}.get(tier, Color(0.4, 0.8, 1.0))

# LOOKS (skins.gd; Rudy 2026-12-02: skins and colourways): every painted look on sale, a tile each (its picture, the
# hero, the look's name, the crystal price or Owned). Cosmetic only: a look changes no number. A tile opens the look's
# PREVIEW SHEET here (SETTLED-2026-12-07.md: buy in place, no jump to the Heroes page).
# (w1_store, audit finding 7) THE WARDROBE. Customisation is a pillar, and this is its shop window: it was two tiles
# 145 wide (the hero 90 px tall) on an empty page. Each look is a tall card now, two across: the look's showcase POSE
# (Skins.tile_path: Luna's pose, already cut for every look) standing on a lit floor in the look's own colour
# (LookStage: light and a floor only, her picture is placed and scaled), the look's name as the title, the hero small
# over it, ONE pill (the price, Owned, or Worn). An odd last look takes the whole width, so no card stands beside a
# hole. A tap opens the look's preview sheet (buy or wear in place, SETTLED-2026-12-07.md). Prices: Skins, untouched.
const LOOK_CARD_H := 312.0
const LOOK_CARD_TALL := 380.0   # one row of looks only: the cards take more of the page
const LOOK_WIDE_H := 208.0
const LOOK_FOOT := 92.0         # the words and the pill at a card's foot

func _fill_looks(items: Array) -> void:
	_page.add_child(_looks_head(items))
	var crystals := int(d.get("crystals", 0))
	var n := items.size()
	var g := _tile_grid("LooksGrid")
	g.columns = 2
	for i in n:
		var x: Dictionary = items[i]
		var wide: bool = n % 2 == 1 and i == n - 1
		var card := _look_card(x, crystals, wide, LOOK_CARD_TALL if n <= 2 else LOOK_CARD_H)
		if wide:
			_page.add_child(card)
		else:
			g.add_child(card)
	if g.get_child_count() == 0:
		g.queue_free()
	# what is still to come: the looks of heroes he has not recruited yet, as one quiet line (never a wall of padlocks)
	var more := 0
	for hid in Heroes.pool():
		if Heroes.unlocked(d, String(hid)):
			continue
		for e in Skins.looks(String(hid)):
			var all: Array = [e]
			all.append_array(Array((e as Dictionary).get("cws", [])))
			for one in all:
				if String((one as Dictionary).get("source", "")) == "store":
					more += 1
	if more > 0:
		var tease := UIKit.locked_chip_row("New heroes", "%d more look%s" % [more, "" if more == 1 else "s"])
		tease.name = "LooksMore"
		_page.add_child(tease)

# one look in the wardrobe (wide = the odd last one, across the page: the pose left, the words right)
func _look_card(x: Dictionary, crystals: int, wide: bool, tall: float) -> Button:
	var hid := String(x.hero)
	var key := String(x.key)
	var owned: bool = bool(x.owned)
	var worn: bool = owned and Skins.equipped(d, hid) == key
	var b := _square()
	b.name = "LookItem_%s_%s" % [hid, key.replace("/", "_")]
	b.custom_minimum_size = Vector2(0, LOOK_WIDE_H if wide else tall)
	b.clip_contents = true
	var stage := LookStage.new()
	stage.name = "Stage"
	stage.tex = _look_tex(hid, key)
	stage.col = Skins.swatch(hid, key)
	stage.wide = wide
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(stage)
	var v := VBoxContainer.new()
	v.name = "Words"
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	if wide:
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.anchor_left = LookStage.WIDE_SPLIT
		v.offset_left = 4.0
		v.offset_right = -16.0
		v.offset_top = 14.0
		v.offset_bottom = -14.0
		v.alignment = BoxContainer.ALIGNMENT_CENTER
	else:
		v.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		v.offset_left = 10.0
		v.offset_right = -10.0
		v.offset_top = -LOOK_FOOT
		v.offset_bottom = -10.0
		v.alignment = BoxContainer.ALIGNMENT_END
	var who := UIKit.label(String(Heroes.ROSTER[hid].name), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	who.name = "Hero"
	v.add_child(who)
	var nm := UIKit.title(String(x.name), 16, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "LookName"
	UIKit.fit(nm)
	v.add_child(nm)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap)
	var pill: PanelContainer
	if worn:
		pill = _state_pill("Worn", "plain", null, UIKit.CYAN)
	elif owned:
		pill = _state_pill("Owned", "plain", null, UIKit.SOFT)
	else:
		pill = _price_pill(int(x.price), crystals >= int(x.price))
	pill.name = "LookPill"
	v.add_child(pill)
	b.add_child(v)
	b.pressed.connect(func(): _look_sheet(hid, key))   # (an owned one opens too: to wear it)
	return b

# THE STAGE A LOOK STANDS ON: a soft light in the look's colour behind it and a lit floor under its feet; the pose
# itself is Luna's picture, scaled to the card and stood on the floor (nothing of it is drawn here)
class LookStage extends Control:
	const WIDE_SPLIT := 0.44   # a wide card: the pose keeps this share of the width, the words the rest
	var tex: Texture2D
	var col := Color(0.4, 0.8, 1.0)
	var wide := false
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	# the room the pose has (the card without its words)
	func room() -> Rect2:
		if wide:
			return Rect2(8.0, 10.0, size.x * WIDE_SPLIT - 8.0, size.y - 20.0)
		return Rect2(8.0, 10.0, size.x - 16.0, size.y - 10.0 - LOOK_FOOT)
	func _draw() -> void:
		var r := room()
		if r.size.x <= 8.0 or r.size.y <= 8.0:
			return
		var floor_w := minf(r.size.x * 0.72, r.size.y * 0.8)
		var fc := Vector2(r.get_center().x, r.end.y - floor_w * 0.13)
		Backdrop.soft_glow(self, Vector2(fc.x, r.position.y + r.size.y * 0.46), minf(r.size.x, r.size.y) * 0.62, Color(col, 0.34))
		var top := PackedVector2Array()
		var rim := PackedVector2Array()
		for k in 33:
			var a := TAU * float(k) / 32.0
			top.append(fc + Vector2(cos(a) * floor_w * 0.5, sin(a) * floor_w * 0.11))
			rim.append(fc + Vector2(cos(a) * floor_w * 0.5, sin(a) * floor_w * 0.11 + floor_w * 0.03))
		draw_colored_polygon(rim, Color(0.02, 0.04, 0.08))
		draw_colored_polygon(top, Color(0.08, 0.12, 0.19))
		draw_polyline(top, Color(col, 0.7), 1.4, true)
		Backdrop.soft_glow(self, fc, floor_w * 0.36, Color(col, 0.24))
		if tex == null:
			return
		var ts := Vector2(tex.get_size())
		var k2 := minf(r.size.x / ts.x, (fc.y + floor_w * 0.04 - r.position.y) / ts.y)
		var sz := ts * k2
		draw_texture_rect(tex, Rect2(fc.x - sz.x * 0.5, fc.y + floor_w * 0.04 - sz.y, sz.x, sz.y), false)

func _look_tex(hid: String, key: String) -> Texture2D:
	var tp := Skins.tile_path(hid, key)
	return load(tp) if tp != "" else UIKit.ic("ic_gift")

# the look's preview sheet: the picture large, the hero and the look, the rule; ONE gold BUY (crystals) when he can
# pay, the Look Shard price as the second way when he holds enough; an owned look offers WEAR instead. The sheet IS the
# question, so a buy here does not ask again (a stray tap on a scrolling tile only opens it).
func _look_sheet(hid: String, key: String) -> void:
	d = Progress.read()
	var e := Skins.info(hid, key)
	var price := int(e.price)
	var sp := int(e.get("shards", 0))
	var owned := Skins.owned(d, hid, key)
	var o := {"kicker": String(Heroes.ROSTER[hid].name), "title": String(e.name), "sub": Skins.RULE_TEXT, "pic": _look_tex(hid, key), "pic_px": 210,
		"accent": Skins.swatch(hid, key)}
	var lines: Array = []
	if owned:
		if Skins.equipped(d, hid) != key:
			o["main"] = ["WEAR IT", func(): _wear_look(hid, key)]
		else:
			lines.append("Yours, and worn")
	else:
		var can := int(d.get("crystals", 0)) >= price or DevTools.on
		if can:
			o["main"] = ["BUY  ·  %s%s" % [full_num(price), Fair.suffix(price)], func(): _buy_look(hid, key, "crystals")]
		else:
			lines.append("%s crystals needed" % full_num(price))
		if sp > 0 and Skins.shards(d) >= sp:
			o["second"] = ["Use %d Look Shards" % sp, func(): _buy_look(hid, key, "shards")]
		elif sp > 0:
			lines.append("or %d / %d Look Shards" % [Skins.shards(d), sp])
	if not lines.is_empty():
		o["lines"] = lines
	var sh := UIKit.sheet(self, o)
	(sh.layer as Control).name = "LookSheet"

# buy a look in place, with crystals or Look Shards; then it can be worn at once
func _buy_look(hid: String, key: String, how: String = "crystals") -> void:
	d = Progress.read()
	var why := Skins.buy_shards(d, hid, key) if how == "shards" else Skins.buy(d, hid, key)
	if why != "":
		Sfx.play("locked")
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("buy")
	Moment.show(self, {"title": String(Skins.info(hid, key).name), "chip": "NEW LOOK", "col": UIKit.GOLD, "tex": _look_tex(hid, key),
		"text": "%s's new look. Looks never change numbers." % String(Heroes.ROSTER[hid].name), "go_text": "WEAR IT", "go": func(): _wear_look(hid, key)})
	_fill()

func _wear_look(hid: String, key: String) -> void:
	d = Progress.read()
	var why := Skins.equip(d, hid, key)
	if why != "":
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("tap")
	_toast("%s wears %s" % [String(Heroes.ROSTER[hid].name), String(Skins.info(hid, key).name)])
	_fill()

# the Looks tab's head: the rule in one line, and the Look Shards he holds (a tap: where they come from)
func _looks_head(items: Array = []) -> Control:
	var row := HBoxContainer.new()
	row.name = "LooksHead"
	row.add_theme_constant_override("separation", 8)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.add_theme_constant_override("separation", 0)
	var mine := 0
	for it in items:
		mine += 1 if bool((it as Dictionary).get("owned", false)) else 0
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 8)
	th.add_child(UIKit.title("Wardrobe", 18, UIKit.TEXT))
	if not items.is_empty():
		var cnt := UIKit.label("%d / %d yours" % [mine, items.size()], 12, UIKit.SOFT)
		cnt.name = "LooksCount"
		cnt.size_flags_vertical = Control.SIZE_SHRINK_END
		th.add_child(cnt)
	tv.add_child(th)
	tv.add_child(UIKit.label(Skins.RULE_TEXT, 12, UIKit.SOFT))
	row.add_child(tv)
	var wb := Button.new()
	wb.name = "LookShards"
	wb.focus_mode = Control.FOCUS_NONE
	wb.custom_minimum_size = Vector2(0, 44)
	TouchPad.pad(wb)   # (touch area 50 tall: REVIEW-fuelcap.md)
	wb.add_theme_stylebox_override("normal", UIKit.pill(UIKit.CARD_HI, 14, Vector2(10, 2)))
	for st in ["hover", "pressed", "focus"]:
		wb.add_theme_stylebox_override(st, UIKit.pill(UIKit.CARD_HI, 14, Vector2(10, 2)))
	var ic := UIKit.iconed(Materials.icon(Skins.SHARD), str(Skins.shards(d)), 14, UIKit.TEXT, 20.0)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	ic.alignment = BoxContainer.ALIGNMENT_CENTER
	wb.add_child(ic)
	wb.custom_minimum_size.x = 84
	wb.pressed.connect(func(): Sources.show(self, Skins.SHARD))
	row.add_child(wb)
	return row

# NEW IN THE STORE (2026-12-02): a section or item that has just appeared (the Daily Spin, the deals, the Weekly and
# Monthly packs, stage offers, the Season Pass, Parts, Looks, the Event tab) wears the gold NEW chip at its top-right
# corner until it is opened once (Unlocks.news, category "store"; the first list is taken on Home: Unlocks.baseline).
# `seen_now`: something that cannot be tapped (a header) shows it this once.
func _new_here(key: String, ctl: Control, seen_now: bool = false) -> void:
	if ctl == null or not Unlocks.is_new(d, "store", key):
		return
	UIKit.pin_new(ctl)
	if Unlocks.first_sight("store", key):
		UIKit.pop_new(ctl, 0.3)
	if seen_now:
		Unlocks.opened(d, "store", key)

func _seen_here(key: String) -> void:
	if key != "" and Unlocks.is_new(d, "store", key):
		Unlocks.opened(d, "store", key)

# ------------------------------------------------------------------ RECRUIT BEACONS: A LINK, NOT AN ITEM
# Rudy 2026-12-05: beacons are not a Store item. Their bay moved to the Beacon Platform (beacon_page.gd: the opening,
# the odds, the wanted hero, crystal opens at today's prices and limits); the Store keeps one small link to it.
func _beacon_link() -> Button:
	var held := BeaconPage.held_all(d)
	var b := UIKit.ghost_button("Beacons  →", 14)   # (review 2026-12-05: Recruit AND Stellar behind it, both counted)
	b.name = "BeaconLink"
	b.icon = Beacons.icon()
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 26)
	b.custom_minimum_size = Vector2(0, 48)
	if held > 0:
		b.text = "Beacons  ·  %d  →" % held
	b.pressed.connect(func(): UIKit.mark_return(self, "store"))   # (w2_polish 1: its Back comes back here, where the list was left; connected first, so it runs first)
	b.pressed.connect(func(): BeaconPage.go(self, "NavStore"))
	return b


# ------------------------------------------------------------------ THE RECRUIT BANNER (pn_home, 10 Dec 2026)
# Rudy's play note 18: "it shouldn't be just a small square or small box in the Store. It's a very important aspect of
# the game": the Recruit Beacon heads the Store's first tab as ONE wide picture card, Luna's beacon platform (the disc
# and its ring, cut from backdrops/beacon_platform.webp) with her beacon standing on it (BeaconProp: its glow and its
# count badge, as on Home). A tap opens the Recruit page (beacon_page.gd: the opening, the odds, the history, every
# price: nothing of fair.gd is shown or changed here). It shows from the stage the beacon stands on Home
# (BeaconPage.home_open: stage 11, the first-hour ladder); before that the old small link keeps its place below the pods.
const BANNER_H := 150.0   # (w1_store, audit finding 10: was 210, and only one and a half pods fitted under it. At 150 her picture keeps its whole height, 320 wide at the card's right; the words stand on the card's own dark at its left)
const BANNER_PROP := Vector2(0.6, 0.62)   # the beacon's box on the disc, as shares of the banner's height
func _beacon_banner() -> Button:
	var held := BeaconPage.held_all(d)
	var b := Button.new()
	b.name = "RecruitBanner"
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, BANNER_H)
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art := BeaconBanner.new()
	art.name = "Art"
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(art)
	var prop := BeaconProp.new()   # Luna's beacon on the disc (it glows and wears its count while beacons wait)
	prop.name = "Prop"
	b.add_child(prop)
	var place := func() -> void:
		if not is_instance_valid(prop) or not is_instance_valid(art):
			return
		var pr: Rect2 = art.pic_rect()
		var box := BANNER_PROP * BANNER_H
		prop.size = box
		prop.position = Vector2(pr.position.x + pr.size.x * BeaconBanner.STAND.x - box.x * 0.5, pr.size.y * BeaconBanner.STAND.y - box.y).round()
	b.resized.connect(place)
	place.call()
	prop.set_state(d)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 18.0
	v.offset_top = 14.0
	v.offset_right = -18.0
	v.offset_bottom = -12.0
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := UIKit.title("RECRUIT", 26, UIKit.TEXT)
	t.name = "Title"
	v.add_child(t)
	var line := UIKit.label("%d beacon%s ready" % [held, "" if held == 1 else "s"] if held > 0 else "Call new heroes", 13, UIKit.GOLD if held > 0 else UIKit.SOFT)
	line.name = "Line"
	v.add_child(line)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap)
	var go := UIKit.title("OPEN  ›", 14, UIKit.CYAN)
	go.name = "Go"
	v.add_child(go)
	b.add_child(v)
	b.pressed.connect(func(): UIKit.mark_return(self, "store"))   # (w2_polish 1: its Back comes back here, where the list was left; connected first, so it runs first)
	b.pressed.connect(func(): BeaconPage.go(self, "NavStore"))
	UIKit.press_fx(b)
	return b

# the banner's picture: Luna's platform cut to its disc, placed at the card's right (the whole card on a phone), its
# left side fading into the card so the words read. Code only places, crops and fades her picture.
class BeaconBanner extends Control:
	const SLICE := Rect2(0, 850, 960, 450)      # the disc and its cyan ring on her 960 x 1440 picture
	const STAND := Vector2(0.502, 0.60)          # where the beacon's foot stands, as shares of the cut (the disc's middle)
	const RADIUS := 24.0
	const DARK := Color(0.035, 0.06, 0.105)
	const FADE := 0.62                           # the share of the picture's width its left fade runs over
	var _tex: Texture2D
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex = load(BeaconPage.PLATFORM)
		resized.connect(queue_redraw)
	# where the picture lies in the card: as tall as the card, at its right; never wider than the card
	func pic_rect() -> Rect2:
		var w := minf(size.x, size.y * SLICE.size.x / SLICE.size.y)
		return Rect2(size.x - w, 0.0, w, size.y)
	static func rounded(r: Rect2, rad: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var cs: Array = [r.position + Vector2(rad, rad), Vector2(r.end.x - rad, r.position.y + rad), r.end - Vector2(rad, rad), Vector2(r.position.x + rad, r.end.y - rad)]
		for ci in 4:
			for s in 7:
				pts.append((cs[ci] as Vector2) + Vector2.from_angle(PI + PI * 0.5 * ci + PI * 0.5 * s / 6.0) * rad)
		return pts
	func _draw() -> void:
		if size.x <= 2.0 * RADIUS or size.y <= 2.0 * RADIUS:
			return
		var card := rounded(Rect2(Vector2.ZERO, size), RADIUS)
		draw_colored_polygon(card, DARK)
		var pr := pic_rect()
		if _tex != null:
			var ts := _tex.get_size()
			for poly in Geometry2D.intersect_polygons(card, PackedVector2Array([pr.position, Vector2(pr.end.x, pr.position.y), pr.end, Vector2(pr.position.x, pr.end.y)])):
				var uvs := PackedVector2Array()
				for p in poly:
					uvs.append(Vector2((SLICE.position.x + (p.x - pr.position.x) / pr.size.x * SLICE.size.x) / ts.x, (SLICE.position.y + (p.y - pr.position.y) / pr.size.y * SLICE.size.y) / ts.y))
				draw_colored_polygon(poly, Color.WHITE, uvs, _tex)
		# the fade: the card's dark over the picture's left, thinning to nothing (one straight ramp)
		var fx := pr.position.x + pr.size.x * FADE
		for poly in Geometry2D.intersect_polygons(card, PackedVector2Array([Vector2(pr.position.x - 1.0, 0), Vector2(fx, 0), Vector2(fx, size.y), Vector2(pr.position.x - 1.0, size.y)])):
			var cols := PackedColorArray()
			for p in poly:
				cols.append(Color(DARK, clampf(1.0 - (p.x - pr.position.x) / (fx - pr.position.x), 0.0, 1.0) * 0.94))
			draw_polygon(poly, cols)
		card.append(card[0])
		draw_polyline(card, Color(UIKit.CYAN, 0.4), 1.0, true)
