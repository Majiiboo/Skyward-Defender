extends Control
# (THE TABS TODAY: see "THE TOP TABS" at TAB_NAMES. The list below is the Store 2.0 history.)
# Store 2.0 (queue item 18, Rudy; dev189). Tabs:
#   Pods     - three Supply Pods opened with KEYCARDS (earned by play, or bought). REVIEW-pods.md, 2026-12-01:
#              the Uncommon Pod has one FREE open a day; the Epic Pod has none (it is worked for); the
#              Legendary Pod opens with crystals only. A COUNTER on the Uncommon and Epic Pod pays a find
#              one grade up every POD_COUNTER opens, and any open has a small POD_LUCKY chance of one.
#   Offers   - the attendance calendar, then the daily / weekly / monthly packs with their FREE
#              part claimable on a timer (the paid part "coming soon"), stage packs later.
#   Shop     - one scrolling page: coins, keys, parts, a Specialty section (essences, the lines).
#   Crystals - real-money crystal packs: shown, "coming soon" until Google Play billing.
#   Exchange - event tokens traded for items (2.0, with events); "coming soon".
#   "Have a code?" (pop-up) - redeem codes (CODES; one use per player).
# Every reward goes through Progress.grant. Keys are materials (materials.gd key_u / key_e).

# THE COIN PACKS (Supplies > Coin packs; six sizes since 2026-12-04, were two). The rate grows a little with the size,
# 20 coins a crystal (Deals.COIN_CR, the Pouch) up to about 24.7 (smoke: never below the table, at most a quarter
# above it, and never lower than the smaller pack). Balance is deferred: the two old packs keep their numbers.
const OFFERS := [
	{"id": "coins_s", "name": "Coin Pouch", "text": "+600 coins", "price": 30, "reward": {"coins": 600}, "color": "rare"},
	{"id": "coins_m", "name": "Coin Bag", "text": "+1,250 coins", "price": 60, "reward": {"coins": 1250}, "color": "rare"},
	{"id": "coins_l", "name": "Coin Crate", "text": "+2,000 coins", "price": 90, "reward": {"coins": 2000}, "color": "epic"},
	{"id": "coins_xl", "name": "Coin Chest", "text": "+4,500 coins", "price": 200, "reward": {"coins": 4500}, "color": "epic"},
	{"id": "coins_xxl", "name": "Coin Sack", "text": "+9,600 coins", "price": 400, "reward": {"coins": 9600}, "color": "legendary"},
	{"id": "coins_max", "name": "Coin Hoard", "text": "+18,500 coins", "price": 750, "reward": {"coins": 18500}, "color": "legendary"},
	{"id": "speed", "name": "Speed Pack", "text": "Unlocks x2 game speed", "price": 300, "once": true, "flag": "speed_pack", "color": "legendary"},
]
# the old crystal crates, kept so an old Home chest overlay and saves keep working
const CHESTS := [
	{"id": "supply", "name": "Supply Crate", "price": 25, "color": "rare",
		"rolls": [[60, {"coins": 400}], [30, {"coins": 800}], [10, {"crystals": 40}]]},
	{"id": "vault", "name": "Coin Vault", "price": 80, "color": "epic",
		"rolls": [[50, {"coins": 1500}], [35, {"coins": 3000}], [15, {"crystals": 150}]]},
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
# the packs: the free part is claimable every `every` seconds; the paid part waits for billing
const PACKS_FREE := [
	{"id": "daily", "name": "Daily Pack", "every": DAY_S, "free": {"coins": 300, "alloy": 3}, "paid": "Coins x3 + Alloy", "color": "rare"},
	{"id": "weekly", "name": "Weekly Pack", "every": 7 * DAY_S, "free": {"cell": 3, "key_u": 2}, "paid": "Cores + Plasma Cells", "color": "epic"},   # (paid part was "+ an Epic Keycard", then "+ 5 Uncommon Keycards": no keycard is bought, KEY_DEALS)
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

# a crystal pack's bonus in percent against PACK_BASE a dollar ("$4.99" and 330 -> 10)
static func pack_bonus(amount: int, price: String) -> int:
	var base := ceili(float(price.trim_prefix("$"))) * PACK_BASE
	return maxi(roundi(100.0 * (float(amount) / float(maxi(base, 1)) - 1.0)), 0)

# Luna's crystal piles (store2 crystals_1..5): one crystal, a handful, a small pile, a big pile, a heap
static func crystal_pile(n: int) -> Texture2D:
	var k := 1 if n < 150 else (2 if n < 500 else (3 if n < 1000 else (4 if n < 2500 else 5)))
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
# keys and the material lines for crystals (Materials.KINDS crystals x n)
# (2026-12-02, round 3: NO KEYCARD IS SOLD. Five Uncommon Keycards make an Epic one at the Forge, so a bought Uncommon
# key was an Epic Pod for about 200 crystals. The Uncommon Pod still opens for its crystals on its own sheet.)
const KEY_DEALS: Array = []
const SPECIALTY := [{"kind": "ess", "n": 1, "color": "legendary"}, {"kind": "barrel", "n": 3, "color": "rare"}, {"kind": "rotor", "n": 3, "color": "rare"}, {"kind": "lens", "n": 1, "color": "epic"}]

# THE TOP TABS (Rudy 2026-12-04: "Parts, Special and Looks sit at the bottom of the Store tab and nobody finds them").
# Store = the daily gift and the pods; Offers = weekly / monthly packs and stage offers (the daily pack and the spin
# are under Supplies > Today since LONGEVITY-MAP.md item 7); Supplies = coins,
# parts and the specialty items for crystals; Looks = hero skins and colourways; Crystals = real-money packs (only
# while BuildInfo.REAL_PURCHASES); Event = the event store (only while the weekly event is open). A tab with nothing
# in it is hidden, not greyed. Room for more later (Exchange): add a name, an icon and a T_ index.
const TAB_NAMES := ["Store", "Offers", "Supplies", "Looks", "Crystals", "Event"]
# (NAMES ONLY, no tab icons: with five or six tabs the strip has no room for icon + name, and TabStrip then shows
# the closed tabs as icons alone; the whole point of these tabs is that each one can be read and found)
const T_STORE := 0
const T_OFFERS := 1
const T_SUPPLIES := 2
const T_LOOKS := 3
const T_CRYSTALS := 4
const T_EVENT := 5

var tab := 0
var d := {}
var _page: VBoxContainer
var _tab_pages: Array[VBoxContainer] = []   # one list per main tab (phase 2: kept in a TabPager)
var _pager: TabPager
var _wallet: HBoxContainer
var _tabs_row: HBoxContainer
var _gift_btn: Button   # the daily gift (tips)
var _shop_tab := 0      # the Shop's section (clean look): Coins / Keys / Parts / Special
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
const FREE_FROM := {"pack_weekly": 10, "pack_monthly": 10}
const LOCKED_S := 2000000000   # "not yet": left_text() reads it as the stage that opens it

static func free_locked(save: Dictionary, key: String) -> bool:
	return FREE_FROM.has(key) and not DevTools.on and int(save.get("stage_unlocked", 1)) <= int(FREE_FROM[key])

static func free_left_s(save: Dictionary, key: String, every: int) -> int:
	if free_locked(save, key):
		return LOCKED_S
	var t := int(_free_block(save).get(key, 0))
	return maxi(0, int(FREE_EVERY.get(key, every)) - (now_s() - t)) if t > 0 else 0

static func _mark_free(save: Dictionary, key: String) -> void:
	var f := _free_block(save)
	f[key] = now_s()
	save["store_free"] = f

static func left_text(s: int) -> String:
	if s >= LOCKED_S:
		return "stage 10"   # ("Free in stage 10": held until stage 10 is cleared, FREE_FROM)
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

# the old crystal crates (Home's overlay on older builds)
static func open_chest_in(save: Dictionary, c: Dictionary) -> Dictionary:
	if int(save.get("crystals", 0)) < int(c.price):
		return {}
	save["crystals"] = int(save.get("crystals", 0)) - int(c.price)
	var roll := randi() % 100
	var reward: Dictionary = c.rolls[0][1]
	var acc := 0
	for r in c.rolls:
		acc += int(r[0])
		if roll < acc:
			reward = r[1]
			break
	Progress.grant(save, reward)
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
	# Home's Gifts / Starter / Chest buttons can ask for a tab ("store_tab" meta on the tree root)
	var deep := false   # opened by a link to a tab or a section: that list opens at its top
	for mk in ["store_tab", "offers_tab", "shop_tab", "supply_tab", "supply_kind"]:
		deep = deep or get_tree().root.has_meta(mk)
	if get_tree().root.has_meta("store_tab"):
		tab = int(get_tree().root.get_meta("store_tab"))
		get_tree().root.remove_meta("store_tab")
	if get_tree().root.has_meta("offers_tab"):   # ... and for an Offers section (Home's stage offer, captures)
		_offers_tab = int(get_tree().root.get_meta("offers_tab"))
		get_tree().root.remove_meta("offers_tab")
	if get_tree().root.has_meta("shop_tab"):   # ... and for a Shop section (captures use it)
		_shop_tab = int(get_tree().root.get_meta("shop_tab"))
		get_tree().root.remove_meta("shop_tab")
	if get_tree().root.has_meta("supply_tab"):   # ... and for a Supplies section (captures use it)
		_supply_tab = int(get_tree().root.get_meta("supply_tab"))
		get_tree().root.remove_meta("supply_tab")
	if get_tree().root.has_meta("supply_kind"):   # ... or by its name ("Parts" / "Special": sources.gd's Go button)
		_supply_kind = String(get_tree().root.get_meta("supply_kind"))
		get_tree().root.remove_meta("supply_kind")
	tab = clampi(tab, 0, TAB_NAMES.size() - 1)
	var hide_tabs: Array = []   # a tab with nothing in it yet is hidden, not greyed (2026-12-02)
	if Skins.store_items(d).is_empty():
		hide_tabs.append(T_LOOKS)
	if not REAL_MONEY:   # no prices nobody can pay (BuildInfo.REAL_PURCHASES)
		hide_tabs.append(T_CRYSTALS)
	if not Events.open(d):   # the Event tab only once the weekly event is open
		hide_tabs.append(T_EVENT)
	if offers_shown(d).is_empty():   # Offers holds weekly / monthly / stage only since the daily pack and spin moved to Supplies (item 7)
		hide_tabs.append(T_OFFERS)
	if hide_tabs.has(tab):
		tab = T_STORE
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

# "Have a code?": the last line of the Store tab's list (size check 2026-12-03: it was a strip pinned under every tab,
# eating list room and cutting the Legendary Pod card in half on a shorter phone)
func _code_line() -> Control:
	var code := UIKit.ghost_button("Have a code?", 12)
	code.name = "CodeButton"
	code.custom_minimum_size = Vector2(0, 44)
	code.pressed.connect(_code_popup)
	return code

# the key of tab i's scroll place (ScrollMemory): the tab and the section open in it
func _place_key(i: int) -> String:
	match i:   # (Supplies is one page since 2026-12-04: one place, "store/2")
		T_OFFERS:
			return "store/%d/%d" % [i, _offers_tab]
	return "store/%d" % i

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
		if tab == (0 if UIKit.CLEAN else 1):
			call_deferred("_tips")
		return
	if how != "arrive" and how != "prep":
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
		T_STORE:
			_fill_main()
			_page.add_child(_code_line())
		T_OFFERS: _fill_offers2()
		T_SUPPLIES: _fill_supplies()
		T_LOOKS:
			var lg := _wide_grid()
			_fill_looks(lg, Skins.store_items(d))
		T_CRYSTALS: _fill_crystals_clean()
		_: _fill_event()
	var pks := KineticScroll.of(_page)
	if pks != null:   # (another section in place: its rests are its own; the list does not jump)
		pks.rekey(_place_key(tab))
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
	if tab == (0 if UIKit.CLEAN else 1):   # the daily gift's tip, wherever the gift is
		call_deferred("_tips")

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

# the Store's tab dots [Store, Offers, Supplies, Looks, Crystals, Event]. ONE PACKS DOT, AS BEFORE (review of item 7,
# 2026-12-04): the free packs used to light one dot (Offers). Now the day's pack and spin light Supplies, so the
# Offers dot (the weekly / monthly free pack, a stage offer) waits until nothing daily is left on Supplies: never
# two "free pack" dots at once. The Store tab's own dot (gift, free pod) is unchanged.
static func tab_dot_list(save: Dictionary) -> Array:
	var chest_free := free_left_s(save, "chest_u", DAY_S) == 0
	var pack_free := false   # the weekly / monthly packs (Offers); the daily pack and the spin light Supplies (today_free, item 7)
	for p in PACKS_FREE:
		if String(p.id) != "daily":
			pack_free = pack_free or free_left_s(save, "pack_" + String(p.id), int(p.every)) == 0
	pack_free = pack_free and not offers_shown(save).is_empty()
	var day_free := today_free(save)
	var offers_dot := (pack_free or (bool(save.get("stage_offer_dot", false)) and StageOffers.on())) and not day_free
	# (the Store tab also lights for a 30-day prize put off with "Later": Home's Store dot and Gifts button point here for it)
	return [chest_free or bool(Progress.attend(save).claimable) or Monthly.waiting(save), offers_dot, day_free, false, false, false]

# the tab just opened: a NEW chip on it (the Event or Looks tab that has just appeared) goes
func _tab_seen() -> void:
	var key := String({T_EVENT: "event", T_LOOKS: "looks"}.get(tab, ""))
	if key != "":
		_seen_here(key)
		UIKit.unpin_new(UIKit.tab_button(_tabs_row, tab))

# A shop tile: a big picture, a big number, one short line, the button.
func _tile(icon: Texture2D, big: String, small: String, color: String, button: Button) -> PanelContainer:
	var col: Color = UIKit.RARITY.get(color, UIKit.CYAN)
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", UIKit.lift(UIKit.box(Color(col.r * 0.12, col.g * 0.12, col.b * 0.2, 0.82), Color(col, 0.6), 14)))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var tr := TextureRect.new()
	tr.texture = icon
	tr.custom_minimum_size = Vector2(0, 92)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(tr)
	v.add_child(UIKit.label(big, 22, col, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.label(small, 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	button.custom_minimum_size = Vector2(0, 44)
	v.add_child(button)
	p.add_child(v)
	UIKit.depth(p, col, true, 0.3)
	return p

func _grid(into: Control = null) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	(into if into != null else _page).add_child(g)
	return g

# a crystal price: the crystal picture and the number
func _price_button(price: int, ok: bool, gold: bool = false) -> Button:
	var b := UIKit.gold_button(str(price), 14) if gold else UIKit.teal_button(str(price), 14)
	b.icon = load("res://icons/ui_crystal.png")
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 18)
	b.disabled = not ok
	return b

# ------------------------------------------------------------------ chests
# One wide card per chest: the picture, the odds, the pity counter, and the ways to open it:
# FREE (or when it is back), a key (how many you hold), crystals.
func _fill_chests() -> void:
	if UIKit.CLEAN:
		_fill_chests_clean()
		return
	var mats := Materials.read(d)
	for tier in CHEST_ORDER:
		var c: Dictionary = KEY_CHESTS[tier]
		var col: Color = UIKit.RARITY.get(String(c.color), UIKit.CYAN)
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UIKit.lift(UIKit.box(Color(col.r * 0.12, col.g * 0.12, col.b * 0.2, 0.82), Color(col, 0.6), 14)))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var tr := TextureRect.new()
		tr.texture = HomeProp.pic_crop(String(tier), UIKit.ic("chest2_%s_closed" % String(tier), String(c.icon)))   # Luna's tier chest (store2) when cut, else her icon
		tr.custom_minimum_size = Vector2(72, 72)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(tr)
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 1)
		tv.add_child(UIKit.label(String(c.name), 16, col))
		var odds := UIKit.label(odds_text(c), 10, UIKit.MUTED)
		odds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(odds)
		if int(c.pity) > 0:
			var left: int = int(c.pity) - opens_of(d, tier) % int(c.pity)
			tv.add_child(UIKit.iconed(UIKit.ic("ic_pity"), "%s in %d open%s" % [String(c.pity_text).capitalize(), left, "" if left == 1 else "s"], 10, UIKit.GOLD, 16.0))   # Luna's pity badge (store2)
		h.add_child(tv)
		v.add_child(h)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var t2: String = tier
		if c.free:
			var left_s := free_left_s(d, "chest_" + tier, DAY_S)
			var fb := UIKit.gold_button("FREE" if left_s == 0 else "Free in %s" % left_text(left_s), 13)
			if left_s == 0 and UIKit.ic("ic_free") != null:   # Luna's free tag (store2)
				fb.icon = UIKit.ic("ic_free")
				fb.add_theme_constant_override("icon_max_width", 20)
			fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fb.custom_minimum_size = Vector2(0, 44)
			fb.disabled = left_s > 0
			fb.pressed.connect(func(): _open_key_chest(t2, "free"))
			row.add_child(fb)
		if String(c.key) != "":
			var have := int(mats.get(c.key, 0))
			var kb := UIKit.teal_button("Keycard  (%d)" % have, 13)
			kb.icon = Materials.icon(String(c.key))
			kb.expand_icon = true
			kb.add_theme_constant_override("icon_max_width", 18)
			kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kb.custom_minimum_size = Vector2(0, 44)
			kb.disabled = have <= 0
			kb.pressed.connect(func(): _open_key_chest(t2, "key"))
			row.add_child(kb)
		if int(c.crystals) > 0:   # (none on the Epic Pod: earned only)
			var cb := _price_button(int(c.crystals), int(d.get("crystals", 0)) >= int(c.crystals) or DevTools.on, String(c.key) == "")
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cb.custom_minimum_size = Vector2(0, 44)
			cb.pressed.connect(func(): _open_key_chest(t2, "crystals"))
			row.add_child(cb)
		v.add_child(row)
		p.add_child(v)
		UIKit.depth(p, col, true, 0.3)
		_page.add_child(p)
	_page.add_child(UIKit.label("Earn Keycards from bosses, Elite and Horde.", 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	_page.get_child(_page.get_child_count() - 1).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

# ---- the CLEAN Chests tab (Rudy, 2026-11-09, mock-up "Round 2 · Clean") ----
# The daily gift strip on top (today's gift is the gold cell), then four big squares: the three
# chests (keys you hold, the pity bar, FREE / when it is back / the crystal price) and a key bundle.
# Tapping a chest slides up its sheet: open free, open 1 or 10 with keys, buy 1 or 10 with crystals.
func _fill_chests_clean() -> void:
	_gift_strip()
	var g := _grid()
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	var mats := Materials.read(d)
	for tier in CHEST_ORDER:
		g.add_child(_chest_square(String(tier), mats))
	g.add_child(_key_square())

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
	var card := Button.new()
	card.name = "GiftCard"
	card.custom_minimum_size = Vector2(0, 142)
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
	v.offset_top = 12.0
	v.offset_bottom = -14.0
	v.add_theme_constant_override("separation", 10)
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
	var today_cell := _gift_day(view, first, 78.0, ready and _gold_left and not _gold_pod)
	if ready and _gold_left and not _gold_pod:
		_gold_left = false
	var owed: Array = Monthly.state(d).owed
	for mark in Monthly.MARKS:
		if owed.has(mark) and shown < 2:
			var pc := _gift_prize(int(mark), owed.count(mark), 78.0)
			cells.add_child(pc)
			shown += 1
	cells.add_child(today_cell)
	cells.move_child(today_cell, 0)
	shown += 1
	var k := first + 1
	while shown < 4:
		cells.add_child(_gift_day(view, k, 78.0))
		k += 1
		shown += 1
	v.add_child(cells)
	card.add_child(v)
	_page.add_child(card)

# one day of the daily gifts: "Today" / "Day n" over what it pays (icon and amount), a MYSTERY POD on days 7, 14, 21,
# 28 and 30, a tick once taken. `k` counts from the round's day 1 (past 30 = the next round's days). Today's cell, when
# its gift is ready, claims it (gold = the page's gold thing, else a gold edge, and it breathes); other cells pass the
# tap through to what holds them (the card opens the drawer; in the drawer nothing happens).
func _gift_day(view: Dictionary, k: int, h: float, gold: bool = false, on_tap: Callable = Callable()) -> Button:
	var rd: int = ((k - 1) % Monthly.DAYS) + 1
	var is_today: bool = k == int(view.today)
	var ready: bool = is_today and bool(view.claimable)
	var done: bool = k <= int(view.base)
	var myst: bool = Monthly.mystery(k, view)
	var b := Button.new()
	b.name = "GiftToday" if is_today else "GiftDay%d" % k
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "" if myst else Progress.reward_text(Monthly.gift_on(view, k))
	var fill: Color = UIKit.GOLD if gold else (Color(0.11, 0.086, 0.25) if myst else Color(0.075, 0.122, 0.208))
	var edge := Color(0, 0, 0, 0)
	var ew := 0
	if ready and not gold:
		edge = UIKit.GOLD
		ew = 2
	elif myst and not done:
		edge = Color(1.0, 0.78, 0.32, 0.85) if rd == Monthly.DAYS else Color(0.63, 0.48, 1.0, 0.85)   # (the big day in gold)
		ew = 1
	var bs := UIKit.box(fill, edge, 12, ew)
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
	var tag := UIKit.label("Today" if is_today else "Day %d" % rd, 10, UIKit.GOLD_INK if gold else (UIKit.GOLD if is_today else UIKit.SOFT), HORIZONTAL_ALIGNMENT_CENTER)
	UIKit.fit(tag)
	v.add_child(tag)
	if done:
		v.add_child(UIKit.title("✓", 18, Color(0.44, 0.94, 0.72), HORIZONTAL_ALIGNMENT_CENTER))
		b.modulate.a = 0.55
	elif myst:
		v.add_child(_mystery_pic(k, h * 0.62))
	else:
		var r: Dictionary = Monthly.gift_on(view, k)
		var ci := TextureRect.new()
		ci.texture = UIKit.ic("ic_crystal", "ui_crystal") if r.has("crystals") else UIKit.ic("ic_coin", "ui_coin")
		ci.custom_minimum_size = Vector2(0, h * 0.32)
		ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ci.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ci)
		var amount: int = int(r.get("crystals", r.get("coins", 0)))
		v.add_child(UIKit.title(UIKit.num(amount), 12, UIKit.GOLD_INK if gold else (UIKit.GOLD if ready else UIKit.TEXT), HORIZONTAL_ALIGNMENT_CENTER))
	b.add_child(v)
	if ready:
		_gift_btn = b
		b.pressed.connect(on_tap if on_tap.is_valid() else _claim_today)
		UIKit.press_fx(b)
		UIKit.breathe(b, 1.05)   # (Rudy: highlight what is not collected)
	else:
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

# the mystery pod of a day: the pod it opens as (Luna's closed Epic pod; the Legendary one for day 30), a little
# dimmed like a pod still locked, with a "?" on it. (Day 21 shows the Epic pod and opens Legendary: a surprise too.)
func _mystery_pic(k: int, h: float) -> Control:
	var rd: int = ((k - 1) % Monthly.DAYS) + 1
	var t := "l" if rd == Monthly.DAYS else "e"
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, h)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = HomeProp.pic_crop(t, UIKit.ic("chest2_%s_closed" % t, "ic_chest_%s" % t))
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = Color(0.8, 0.78, 0.9)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(tr)
	var q := UIKit.title("?", int(clampf(h * 0.42, 16.0, 34.0)), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	q.set_anchors_preset(Control.PRESET_FULL_RECT)
	q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	q.add_theme_constant_override("outline_size", 6)
	q.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.22))
	holder.add_child(q)
	return holder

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

# today's daily gift: a plain day shows what it gave (the Rewards card); a mystery day opens a pod with everything
# the day pays: its daily gift plus, on 7 / 21, the 30-day prize (keycards and coins; the Legendary pod's items), and
# on 14 / 30, after the pod, the choice of an Epic chip / a hero (the surprise). A day of the week's big daily gift
# (Monthly.mystery) is that gift in a pod.
func _claim_today() -> void:
	d = Progress.read()
	var view := Monthly.round_view(d)
	if not bool(view.claimable):
		return
	var k: int = int(view.today)
	var got := Progress.claim_attend(d)   # (also the day on the 30-day track: Monthly.note_claim)
	if got.is_empty():
		return
	if not Monthly.mystery(k, view):
		Progress.write(d)
		Rewards.card(self, "Daily gift", got, {"save": d})   # MEDIUM (rewards.gd; it plays the claim sound)
		_fill()
		return
	var reward: Dictionary = got.duplicate(true)
	var after := Callable()
	if Monthly.MARKS.has(k) and Monthly.owed_n(d, k) > 0:
		var opts := Monthly.options(d, k)
		if not opts.is_empty():   # 14 / 30: choose, once the pod has shown the day's gift
			after = func(): _month_pick(k, opts)
		else:
			var prize := Monthly.claim(d, k)
			if prize.has("chest"):   # 21: the Legendary pod's items and the day's gift, in one opening
				reward = Dictionary(prize.chest).duplicate(true)
				reward["items"] = Array(reward.get("items", [])) + Rewards.items(got)
			elif prize.has("reward"):
				reward = Rewards.sum([got, Dictionary(prize.reward)])
	Progress.write(d)
	ChestReveal.show(self, Monthly.pod_tier(k), reward, after, {"save": d, "title": "DAY %d GIFT" % k, "paid": "free"})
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
static func pod_pic(tier: String, h: float, delay: float = 0.0, col: Color = Color(0, 0, 0, 0), tex: Texture2D = null) -> Control:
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
	var place := func():
		var ts: Vector2 = tr.texture.get_size() if tr.texture != null else Vector2.ONE
		var pad: float = maxf(7.0, minf(holder.size.x, holder.size.y) * 0.065)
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

func _chest_square(tier: String, mats: Dictionary) -> Button:
	var c: Dictionary = KEY_CHESTS[tier]
	var b := _square()
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10.0
	v.offset_right = -10.0
	v.offset_top = 10.0
	v.offset_bottom = -10.0
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot := ColorRect.new()   # the chest's rarity colour
	dot.custom_minimum_size = Vector2(9, 9)
	dot.color = UIKit.RARITY.get(String(c.color), UIKit.CYAN)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(dot)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(sp)
	if String(c.key) != "":
		top.add_child(UIKit.iconed(Materials.icon(String(c.key)), str(int(mats.get(c.key, 0))), 13, UIKit.TEXT, 20.0))
	v.add_child(top)
	v.add_child(pod_pic(tier, 100.0, ["u", "e", "l"].find(tier) * 0.5, _pod_col(tier)))
	if int(c.pity) > 0:
		var into: int = opens_of(d, tier) % int(c.pity)
		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 6)
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bar := ProgressBar.new()
		bar.max_value = int(c.pity)
		bar.value = into
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 4)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", UIKit.pill(Color(0.1, 0.153, 0.25), 2, Vector2.ZERO))
		bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.GOLD if tier == "e" else UIKit.PURPLE, 2, Vector2.ZERO))
		pr.add_child(bar)
		pr.add_child(UIKit.title("%d/%d" % [into, int(c.pity)], 11, UIKit.SOFT))
		v.add_child(pr)
	# the state at the bottom: FREE, when the free open is back, or the crystal price
	var left_s := free_left_s(d, "chest_" + tier, DAY_S) if c.free else -1
	var state := PanelContainer.new()
	state.custom_minimum_size = Vector2(0, 40)
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sl: Control
	if left_s == 0:
		state.add_theme_stylebox_override("panel", UIKit.pill(Color(0.44, 0.94, 0.72), 14, Vector2(6, 0)))
		sl = UIKit.title("FREE", 17, Color(0.024, 0.19, 0.12), HORIZONTAL_ALIGNMENT_CENTER)
	elif left_s > 0:
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(6, 0)))
		sl = UIKit.label("Free in %s" % left_text(left_s), 14, Color(0.81, 0.86, 0.94), HORIZONTAL_ALIGNMENT_CENTER)
	elif int(c.crystals) <= 0:   # earned only (the Epic Pod): the Keycards held, never a crystal price
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(6, 0)))
		sl = UIKit.iconed(Materials.icon(String(c.key)), "x%d" % int(Materials.read(d).get(c.key, 0)), 16, UIKit.TEXT, 20.0)
		(sl as HBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	else:
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(6, 0)))
		sl = UIKit.iconed(UIKit.ic("ic_crystal", "ui_crystal"), str(int(c.crystals)), 16, UIKit.TEXT, 20.0)
		(sl as HBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	(sl as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	state.add_child(sl)
	v.add_child(state)
	b.pressed.connect(func(): _chest_sheet(tier))
	return b

func _key_square() -> Button:
	var deal: Dictionary = SPECIALTY[0]   # the planet essence (was five Uncommon keys: no keycard is sold, KEY_DEALS)
	var resolved := resolve(d, {String(deal.kind): int(deal.n)})
	var real: String = resolved.keys()[0]
	var price: int = int(deal.n) * int(Parts.kind(real).crystals)
	var b := _square()
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10.0
	v.offset_right = -10.0
	v.offset_top = 10.0
	v.offset_bottom = -10.0
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_END
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(UIKit.title("x%d" % int(deal.n), 15, UIKit.CYAN))
	v.add_child(top)
	v.add_child(_floating(Materials.icon(real), 100.0, 0.8))
	var state := PanelContainer.new()
	state.custom_minimum_size = Vector2(0, 40)
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(6, 0)))
	var sl := UIKit.iconed(UIKit.ic("ic_crystal", "ui_crystal"), str(price), 16, UIKit.TEXT, 20.0)
	sl.alignment = BoxContainer.ALIGNMENT_CENTER
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	state.add_child(sl)
	v.add_child(state)
	b.disabled = int(d.get("crystals", 0)) < price and not DevTools.on
	b.pressed.connect(func(): _buy_kind(deal))
	return b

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
	if int(c.crystals) > 0:   # earned only (the Epic Pod): no Buy row
		var br := HBoxContainer.new()
		br.add_theme_constant_override("separation", 10)
		for n in ([1, 10] if (crystals >= int(c.crystals) * 9 or DevTools.on) else [1]):   # Buy 10 only when it can be paid
			var price: int = int(c.crystals) * (9 if n == 10 else 1)   # ten for the price of nine
			var bb := UIKit.teal_button("Buy %d  ·  %d%s" % [n, price, "  (-10%)" if n == 10 else ""], 14)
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

# ------------------------------------------------------------------ offers
func _fill_offers() -> void:
	if UIKit.CLEAN:
		_fill_offers_clean()
		return
	# the attendance calendar (Progress.ATTEND): seven days across the top, today's cell lit,
	# claimed ones ticked, day 7 in gold; FREE claims today's gift
	var at := Progress.attend(d)
	var gift := UIKit.gold_button("Tomorrow" if at.claimed_today else "FREE", 15)
	_gift_btn = gift
	gift.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # its own height, so the tip ring fits it
	gift.disabled = at.claimed_today
	gift.custom_minimum_size = Vector2(100, 40)
	gift.pressed.connect(func():
		d = Progress.read()
		var got := Progress.claim_attend(d)
		Progress.write(d)
		if not got.is_empty():
			Rewards.card(self, "Daily gift", got, {"save": d})   # MEDIUM (rewards.gd)
		_fill())
	var gp := PanelContainer.new()
	gp.add_theme_stylebox_override("panel", UIKit.box(Color(0.16, 0.12, 0.03, 0.8), Color(UIKit.GOLD, 0.7), 14))
	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 6)
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 10)
	var chest := TextureRect.new()
	chest.texture = UIKit.ic("chest_closed", "ic_chest_u")   # the pod (was the old 3D chest)
	chest.custom_minimum_size = Vector2(44, 40)
	chest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	chest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gh.add_child(chest)
	var tl := VBoxContainer.new()
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.alignment = BoxContainer.ALIGNMENT_CENTER
	tl.add_theme_constant_override("separation", 0)
	tl.add_child(UIKit.label("DAILY GIFT  ·  DAY %d OF %d" % [int(at.day), Progress.ATTEND.size()], 14, UIKit.GOLD))
	tl.add_child(UIKit.label("Come back every day; day 7 is the big one", 10, UIKit.MUTED))
	gh.add_child(tl)
	gh.add_child(gift)
	gv.add_child(gh)
	var cells := HBoxContainer.new()
	cells.add_theme_constant_override("separation", 4)
	for i in Progress.ATTEND.size():
		var day := i + 1
		var r: Dictionary = Progress.ATTEND[i]
		var is_today: bool = day == int(at.day)
		var done: bool = gift_taken(at, day)
		var last: bool = day == Progress.ATTEND.size()
		var col: Color = UIKit.GOLD if last else UIKit.CYAN
		var c := PanelContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := UIKit.box(Color(col, 0.22 if is_today else 0.06), Color(col, 0.95 if is_today else 0.3), 8, 2 if is_today else 1)
		sb.set_content_margin_all(3)
		c.add_theme_stylebox_override("panel", sb)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_child(UIKit.label("✓" if done else "D%d" % day, 9, Color(0.5, 1.0, 0.6) if done else UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
		# the main thing in the gift: crystals if any, else coins, else the part
		var icon: Texture2D
		var amount := 0
		if r.has("crystals"):
			icon = load("res://icons/ui_crystal.png")
			amount = int(r.crystals)
		elif r.has("coins"):
			icon = load("res://icons/ui_coin.png")
			amount = int(r.coins)
		var ci := TextureRect.new()
		ci.texture = icon
		ci.custom_minimum_size = Vector2(0, 20)
		ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ci.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ci.modulate = Color(1, 1, 1, 0.45 if done else 1.0)
		cv.add_child(ci)
		cv.add_child(UIKit.label(str(amount) + ("+" if r.size() > 1 else ""), 10, Color.WHITE if not done else UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
		c.add_child(cv)
		c.tooltip_text = Progress.reward_text(r)
		cells.add_child(c)
	gv.add_child(cells)
	gp.add_child(gv)
	_page.add_child(gp)
	gp.visible = not UIKit.CLEAN   # the clean look keeps the gift strip on the Chests tab
	# the packs: each with a FREE part on its own timer; the paid part waits for billing
	_page.add_child(UIKit.header("PACKS"))
	for p in PACKS_FREE:
		var col: Color = UIKit.RARITY.get(String(p.color), UIKit.CYAN)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIKit.lift(UIKit.box(Color(col.r * 0.12, col.g * 0.12, col.b * 0.2, 0.82), Color(col, 0.6), 12)))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var ic := TextureRect.new()
		ic.texture = UIKit.ic(Rewards.pack_pic(String(p.id)), "ic_pack")   # Luna's crates (store2): daily, weekly, monthly
		ic.custom_minimum_size = Vector2(56, 56)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(ic)
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 0)
		tv.add_child(UIKit.label(String(p.name), 14, col))
		tv.add_child(UIKit.label("FREE: " + Progress.reward_text(resolve(d, p.free)), 10, Color(0.55, 1.0, 0.6)))
		tv.add_child(UIKit.label("Paid: %s  ·  coming soon" % String(p.paid), 10, UIKit.MUTED))
		for wl in tv.get_children():   # wrap, so a long line never widens the page
			(wl as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(tv)
		var left_s := free_left_s(d, "pack_" + String(p.id), int(p.every))
		var b := UIKit.gold_button("Claim" if left_s == 0 else left_text(left_s), 13)
		b.custom_minimum_size = Vector2(96, 44)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.disabled = left_s > 0
		var pk: Dictionary = p
		b.pressed.connect(func():
			d = Progress.read()
			var why := claim_pack_in(d, pk)
			if why != "":
				_toast(why)
				return
			Progress.write(d)
			Sfx.play("coin")
			Rewards.card(self, String(pk.get("name", "Free pack")), resolve(d, pk.free), {"save": d})   # MEDIUM (rewards.gd)
			_fill())
		h.add_child(b)
		card.add_child(h)
		_page.add_child(card)
	var g := _grid()
	g.add_child(_teaser(load("res://icons/starter.png"), "Stage Pack", "Beat stage 5: a pack for it"))
	g.add_child(_teaser(load("res://icons/gifts.png"), "Season Pass", "With events (2.0)"))

# A tile for what the Store will sell later (Store 2.0, dev141): the picture dimmed, a
# SOON chip where the price would be, so the page does not look half empty.
func _teaser(icon: Texture2D, big: String, small: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", UIKit.lift(UIKit.box(Color(0.05, 0.07, 0.14, 0.62), Color(1, 1, 1, 0.14), 14)))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var tr := TextureRect.new()
	tr.texture = icon
	tr.custom_minimum_size = Vector2(0, 92)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = Color(0.5, 0.55, 0.68, 0.8)
	v.add_child(tr)
	v.add_child(UIKit.label(big, 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.label(small, 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var chip := UIKit.chip("COMING SOON", UIKit.MUTED)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(0, 38)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(chip)
	v.add_child(box)
	p.add_child(v)
	UIKit.depth(p, UIKit.MUTED, false)
	return p

# A BIG CRYSTAL SPEND ASKS ONCE (night round 2): the Legendary Pod (300), OPEN 10, the Speed Pack (300) and the stage
# offers were spent on one tap of a tile in a scrolling page, where a thumb that starts a scroll can count as a tap
# (KineticScroll and Gesture make that rare). From CONFIRM_FROM crystals up, a sheet asks first, as the Lab's Rush does. A price he cannot pay
# goes straight through (the buy then says "Not enough crystals"); the tests (headless) are never asked.
const CONFIRM_FROM := 100

func _spend_ok(cost: int, title_text: String, yes_text: String) -> bool:
	if cost < CONFIRM_FROM or DisplayServer.get_name() == "headless" or int(Progress.read().get("crystals", 0)) < cost:
		return true
	return await UIKit.confirm(self, title_text, "%s crystals" % full_num(cost), yes_text, "Cancel", UIKit.ic("ic_crystal", "ui_crystal"))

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
	if o.has("flag"):
		d[o.flag] = true
	else:
		Progress.grant(d, o.reward)
	Progress.write(d)
	if o.has("flag"):   # x2 speed is an unlock: the unlock moment (sweep 2026-12-02: it was a toast)
		Moment.show(self, {"title": String(o.name), "chip": "UNLOCKED", "col": UIKit.GOLD, "tex": UIKit.ic("ic_energy", "ui_energy"), "text": "Fights can now run at double speed."})
	else:
		Rewards.small(self, get_local_mouse_position(), o.reward)   # SMALL: flies to the counters
	_fill()

# ------------------------------------------------------------------ shop (one scrolling page)
func _fill_shop() -> void:
	if UIKit.CLEAN:
		_fill_shop_clean()
		return
	var scroll := KineticScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	scroll.set_content(col)
	var have := Parts.read(d)
	var crystals := int(d.get("crystals", 0))
	# coins
	col.add_child(UIKit.header("COINS"))
	var g := _grid(col)
	for o in OFFERS:
		var owned: bool = o.get("once", false) and bool(d.get(o.flag, false))
		var b := _price_button(int(o.price), not owned and crystals >= int(o.price))
		if owned:
			b.text = "Owned"
			b.icon = null
		var offer: Dictionary = o
		b.pressed.connect(func(): _buy(offer))
		var speed: bool = o.id == "speed"
		var big: String = "x2 speed" if speed else "+" + full_num(int(o.reward.coins))
		# Luna's coin piles (store2): three coins, a stack, a pile, a sack, by the size of the deal
		var oc: int = int(Dictionary(o.get("reward", {})).get("coins", 0))
		var pile: int = 1 + (1 if oc >= 1000 else 0) + (1 if oc >= 3000 else 0) + (1 if oc >= 10000 else 0)
		g.add_child(_tile(UIKit.ic("ic_energy", "ui_energy") if speed else UIKit.ic("coins_%d" % pile, "ic_coin"), big, o.name, o.color, b))
	# parts (once the Workshop is open)
	if Unlocks.open(d, "workshop"):
		col.add_child(UIKit.header("PARTS"))
		var gp := _grid(col)
		for deal in PART_DEALS:
			gp.add_child(_deal_tile(deal, have, crystals))
	# specialty: essences and the material lines
	col.add_child(UIKit.header("SPECIALTY"))
	var gs := _grid(col)
	for deal in SPECIALTY:
		gs.add_child(_deal_tile(deal, have, crystals))
	col.add_child(UIKit.label("A shortcut, not a discount.", 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	col.get_child(col.get_child_count() - 1).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

# a tile selling n of a part, material or key ("ess" = the selected planet's essence)
func _deal_tile(deal: Dictionary, have: Dictionary, crystals: int) -> PanelContainer:
	var kind := String(deal.kind)
	var resolved := resolve(d, {kind: int(deal.n)})
	var real: String = resolved.keys()[0]
	var price: int = int(deal.n) * int(Parts.kind(real).crystals)
	var b := _price_button(price, crystals >= price)
	var dd: Dictionary = deal
	b.pressed.connect(func(): _buy_kind(dd))
	var icon: Texture2D = Materials.icon(real) if Materials.is_material(real) else Parts.icon(real)
	var color := String(deal.get("color", PART_COLOR.get(real, "rare")))
	return _tile(icon, "x%d" % int(deal.n), "%s  ·  have %d" % [Parts.kind(real).name, int(have.get(real, 0))], color, b)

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

# ------------------------------------------------------------------ crystals (real money, later)
func _fill_crystals() -> void:
	if not REAL_MONEY:
		return   # no tiles with prices nobody can pay (BuildInfo.REAL_PURCHASES)
	if UIKit.CLEAN:
		_fill_crystals_clean()
		return
	var g := _grid()
	for p in PACKS:
		var b := UIKit.ghost_button("%s  soon" % p[2], 13)
		b.disabled = true
		var name: String = p[0]
		# Luna's piles and crates (store2): a pile by the pack's size, the starter crate
		var icon: Texture2D = crystal_pile(int(name.get_slice("x", 1)) if name.contains("x") else 0)
		if name.begins_with("Speed"):
			icon = load("res://icons/ui_energy.png")
		elif name.begins_with("Starter"):
			icon = UIKit.ic(Rewards.pack_pic("starter"), "starter")
		g.add_child(_tile(icon, name, p[1], "epic", b))
	_page.add_child(UIKit.label("Opens on Google Play", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

# ------------------------------------------------------------------ exchange (events, 2.0)
func _fill_exchange() -> void:
	if UIKit.CLEAN:
		_fill_exchange_clean()
		return
	var g := _grid()
	g.add_child(_teaser(UIKit.ic("ic_token", "ui_coin"), "Event Tokens", "Trade them for pods and items"))
	g.add_child(_teaser(UIKit.ic("ic_exchange", "ic_pack"), "Season Shop", "Rank rewards every 30 days"))
	_page.add_child(UIKit.label("Events and seasons come with the online update (2.0)", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

# ------------------------------------------------------------------ the CLEAN Offers / Shop / Crystals / Exchange
# (2026-11-10) The same big flat squares as the Chests tab: a picture that floats, a short name, the
# amount in the corner and ONE state pill at the bottom (FREE, the wait, or the price). The whole
# square is the button. The Shop is split into sections by a small pill row instead of a long scroll.
func _state_pill(text: String, kind: String = "plain", icon: Texture2D = null, col: Color = UIKit.TEXT) -> PanelContainer:
	var state := PanelContainer.new()
	state.custom_minimum_size = Vector2(0, 40)
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sl: Control
	if kind == "free":   # the first ready FREE on the page is the gold one, any other a dark pill with gold words
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD if _gold_left else UIKit.CARD_HI, 14, Vector2(6, 0)))
		sl = UIKit.title(text, 17, UIKit.GOLD_INK if _gold_left else UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_gold_left = false
	else:
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(6, 0)))
		if icon != null:
			var ih := UIKit.iconed(icon, text, 16, col, 20.0)
			ih.alignment = BoxContainer.ALIGNMENT_CENTER
			sl = ih
		else:
			sl = UIKit.title(text, 15, col, HORIZONTAL_ALIGNMENT_CENTER)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	state.add_child(sl)
	return state

func _item_square(tex: Texture2D, name: String, corner: String, state: Control, extra: Control = null, h: float = 206.0, pic_h: float = 96.0, delay: float = 0.0, dim: bool = false) -> Button:
	var b := _square()
	b.custom_minimum_size = Vector2(0, h)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10.0
	v.offset_right = -10.0
	v.offset_top = 10.0
	v.offset_bottom = -10.0
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.label(name, 13, UIKit.SOFT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.fit(nm)   # "Uncommon Key" beside "x1" was cut to "Uncommon Ke" in a three-column tile
	top.add_child(nm)
	if corner != "":
		top.add_child(UIKit.title(corner, 15, UIKit.CYAN))
	v.add_child(top)
	var pic := _floating(tex, pic_h, delay)
	if dim:
		pic.modulate = Color(0.5, 0.55, 0.68, 0.8)
	v.add_child(pic)
	if extra != null:
		extra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(extra)
	v.add_child(state)
	return b

func _price_pill(price: int, ok: bool) -> PanelContainer:
	return _state_pill(full_num(price), "plain", UIKit.ic("ic_crystal", "ui_crystal"), UIKit.TEXT if ok else Color(1.0, 0.55, 0.55))

func _reward_icon(k: String) -> Texture2D:
	if k == "coins":
		return UIKit.ic("ic_coin", "ui_coin")
	if k == "crystals":
		return UIKit.ic("ic_crystal", "ui_crystal")
	return Materials.icon(k) if Materials.is_material(k) else Parts.icon(k)

# what is inside, as small pictures with numbers (no sentence)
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

func _wide_grid() -> GridContainer:
	var g := _grid()
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	return g

# Offers: the three packs (their free part on a timer) and the stage pack to come
func _fill_offers_clean() -> void:
	var g := _wide_grid()
	var i := 0
	for p in PACKS_FREE:
		var left_s := free_left_s(d, "pack_" + String(p.id), int(p.every))
		var state := _state_pill("FREE", "free") if left_s == 0 else _state_pill(left_text(left_s), "plain", null, UIKit.SOFT)
		var b := _item_square(UIKit.ic(Rewards.pack_pic(String(p.id)), "ic_pack"), String(p.name), "", state, _reward_row(resolve(d, p.free)), 206.0, 84.0, i * 0.5)
		var pk: Dictionary = p
		b.pressed.connect(func():
			d = Progress.read()
			var wait := free_left_s(d, "pack_" + String(pk.id), int(pk.every))
			if wait > 0:
				_toast("Back in " + left_text(wait))
				return
			var got := resolve(d, pk.free)
			if claim_pack_in(d, pk) != "":
				return
			Progress.write(d)
			Sfx.play("coin")
			Rewards.card(self, String(pk.get("name", "Free pack")), got, {"save": d})   # MEDIUM (rewards.gd)
			_fill())
		g.add_child(b)
		i += 1
	# the Daily Spin (Spin, spin_sheet.gd): one free turn of the wheel a day
	var sp_state := _state_pill("FREE", "free") if Spin.free_ready(d) else _state_pill("Back tomorrow" if Spin.left(d) <= 0 else ("%d left" % Spin.left(d) if Spin.open(d) else "Stage %d" % Spin.SPIN_FROM), "plain", null, UIKit.SOFT)
	var spin_sq := _item_square(UIKit.ic("ic_gift"), "Daily Spin", "", sp_state, _small("Eight prizes on a wheel"), 206.0, 84.0, i * 0.5)
	spin_sq.pressed.connect(func():
		if not Spin.open(d):
			_toast("Opens after stage %d" % Spin.SPIN_FROM)
			return
		SpinSheet.show(self, func():
			d = Progress.read()
			_fill()))
	g.add_child(spin_sq)

func _sub_tabs(names: Array, selected: int, on_pick: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for i in names.size():
		var b := Button.new()
		b.text = String(names[i])
		b.custom_minimum_size = Vector2(0, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 13)
		var on: bool = i == selected
		var sb := UIKit.pill(UIKit.CARD_HI if on else Color(UIKit.CARD, 0.6), 17, Vector2(8, 2))
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, UIKit.TEXT if on else UIKit.SOFT)
		var k: int = i
		b.pressed.connect(func(): on_pick.call(k))
		UIKit.press_fx(b)
		row.add_child(b)
	return row

func _fill_shop_clean() -> void:
	var names: Array = ["Coins", "Special"]   # (no Keycards tab: no keycard is sold, KEY_DEALS)
	var lists: Array = [OFFERS, SPECIALTY]
	if Unlocks.open(d, "workshop"):   # parts once the Workshop is open
		names.insert(1, "Parts")
		lists.insert(1, PART_DEALS)
	var look_items: Array = Skins.store_items(d)   # LOOKS (skins.gd): every painted skin and colourway sold for crystals
	if not look_items.is_empty():
		names.append("Looks")
		lists.append([])
	var deals_on: bool = Deals.open(d)   # Today: three deals that change every day (Deals)
	if deals_on:
		names.insert(0, "Today")
		lists.insert(0, [])
	_shop_tab = clampi(_shop_tab, 0, names.size() - 1)
	_page.add_child(UIKit.sub_tabs(names, _shop_tab, func(i): var hd := signi(i - _shop_tab); _shop_tab = i; _fill("sub", hd)))
	var g := _wide_grid()
	if deals_on and _shop_tab == 0:
		var di := 0
		for deal in Deals.today():
			var dl: Dictionary = deal
			var gone: bool = Deals.bought(d).has(String(dl.id))
			var can: bool = Deals.why_not(d, dl) == ""
			var cur_icon: Texture2D = UIKit.ic("ic_crystal", "ui_crystal") if String(dl.cur) == "crystals" else UIKit.ic("ic_coin", "ui_coin")
			var dstate := _state_pill("Bought", "plain", null, UIKit.SOFT) if gone else _state_pill(full_num(int(dl.cost)), "plain", cur_icon, UIKit.TEXT if can else Color(1.0, 0.55, 0.55))
			var dsq := _item_square(UIKit.ic(String(dl.icon), "ic_gift"), String(dl.name), "-%d%%" % Deals.off_percent(dl), dstate, _small("Was %s" % full_num(int(dl.was))), 206.0, 88.0, di * 0.4, gone)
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
			g.add_child(dsq)
			di += 1
		g.add_child(_item_square(UIKit.ic("tab_daily"), "New deals", "", _state_pill("Tomorrow", "plain", null, UIKit.SOFT), _small("Three a day, one of each"), 206.0, 88.0, 1.2, true))
		return
	if String(names[_shop_tab]) == "Looks":
		_fill_looks(g, look_items)
		return
	var have := Parts.read(d)
	var crystals := int(d.get("crystals", 0))
	var n := 0
	for item in lists[_shop_tab]:
		var b: Button
		if item.has("price"):   # a coin offer or the Speed Pack
			var o: Dictionary = item
			var owned: bool = o.get("once", false) and bool(d.get(o.get("flag", ""), false))
			var speed: bool = String(o.id) == "speed"
			var oc: int = int(Dictionary(o.get("reward", {})).get("coins", 0))
			var pile: int = 1 + (1 if oc >= 1000 else 0) + (1 if oc >= 3000 else 0) + (1 if oc >= 10000 else 0)
			var state := _state_pill("Owned", "plain", null, UIKit.SOFT) if owned else _price_pill(int(o.price), crystals >= int(o.price))
			b = _item_square(UIKit.ic("ic_energy", "ui_energy") if speed else UIKit.ic("coins_%d" % pile, "ic_coin"), String(o.name),
				"x2" if speed else "+" + full_num(oc), state, _small("Game speed, forever") if speed else null, 206.0, 96.0, n * 0.4)
			if owned:
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			else:
				b.pressed.connect(func(): _buy(o))
		else:
			var deal: Dictionary = item
			var resolved := resolve(d, {String(deal.kind): int(deal.n)})
			var real: String = resolved.keys()[0]
			var price: int = int(deal.n) * int(Parts.kind(real).crystals)
			b = _item_square(_reward_icon(real), String(Parts.kind(real).name), "x%d" % int(deal.n),
				_price_pill(price, crystals >= price or DevTools.on), _small("Have %d" % int(have.get(real, 0))), 206.0, 88.0, n * 0.4)
			b.pressed.connect(func(): _buy_kind(deal))
		g.add_child(b)
		n += 1

# Crystals (real money; only while BuildInfo.REAL_PURCHASES): the Starter Pack as one wide card, the six crystal packs
# three across (each with its bonus), the Speed Pack as one wide card. A tap is the stand-in until billing.
func _fill_crystals_clean() -> void:
	if not REAL_MONEY:
		return   # no tiles with prices nobody can pay (BuildInfo.REAL_PURCHASES)
	var soon := func(): _toast("Opens with the Google Play release")
	var g: GridContainer = null
	var n := 0
	var speed_row: Array = []
	for p in PACKS:
		var name: String = p[0]
		if name.begins_with("Starter"):
			var wide := _wide_card(UIKit.ic(Rewards.pack_pic("starter"), "starter"), name, _reward_row({"coins": 1500, "crystals": 100}), _state_pill(String(p[2]), "plain", null, UIKit.TEXT))
			wide.pressed.connect(soon)
			_page.add_child(wide)
			continue
		if name.begins_with("Speed"):   # (after the crystal packs)
			speed_row = p
			continue
		if g == null:
			g = _wide_grid()
			g.columns = 3
			g.add_theme_constant_override("h_separation", 10)
		var amount := int(name.get_slice("x", 1))
		var bonus := pack_bonus(amount, String(p[2]))
		var extra: Control = null
		if bonus > 0:
			extra = UIKit.label("+%d%% bonus" % bonus, 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		var b := _item_square(crystal_pile(amount), "Best" if String(p[1]).begins_with("best") else "", full_num(amount), _state_pill(String(p[2]), "plain", null, UIKit.TEXT), extra, 176.0, 66.0, n * 0.25)
		b.pressed.connect(soon)
		g.add_child(b)
		n += 1
	if not speed_row.is_empty():
		var sw := _wide_card(UIKit.ic("ic_energy", "ui_energy"), String(speed_row[0]), _small("x2 game speed, forever"), _state_pill(String(speed_row[2]), "plain", null, UIKit.TEXT))
		sw.pressed.connect(soon)
		_page.add_child(sw)
	_page.add_child(_small("Opens with the Google Play release"))

func _fill_exchange_clean() -> void:
	var g := _wide_grid()
	for t in [[UIKit.ic("ic_token", "ui_coin"), "Event Tokens", "Trade for pods"], [UIKit.ic("ic_exchange", "ic_pack"), "Season Shop", "Every 30 days"]]:
		var b := _item_square(t[0], String(t[1]), "", _state_pill("SOON", "plain", null, UIKit.SOFT), _small(String(t[2])), 206.0, 84.0, 0.0, true)
		b.pressed.connect(func(): _toast("Comes with the online update"))
		g.add_child(b)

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
			msg.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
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
		return {"label": ("OPEN 10 MORE  ·  %d" if n == 10 else "OPEN ANOTHER  ·  %d") % price, "icon": UIKit.ic("ic_crystal", "ui_crystal"), "call": _pod_again_crystals.bind(tier, n, price)}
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
	var again := _again(tier, count, "key")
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

# ================================================================== THE STORE, REBUILT (Rudy, dev265 playtest)
# The top tabs (2026-12-04, TAB_NAMES; until then three: Store with everything below the pods, Offers, Event):
#   STORE     the daily gift, the three pods as WIDE cards (picture left, what it is and how far to the
#             pity item right, its button under), "Have a code?" last.
#   OFFERS    Weekly | Monthly | Stage (StageOffers, real money only: one bundle per fifth stage cleared, a missed one
#             waits here). Hidden while none of them is open. (Its Daily section moved to Supplies' Today, item 7.)
#   SUPPLIES  ONE scrolling page (2026-12-04): Today (the Daily Pack, the Daily Spin, the daily sale) | Coin packs |
#             Parts | Special parts (_fill_supplies).
#   LOOKS     hero skins and colourways, for crystals (a tile opens the hero's Looks drawer).
#   CRYSTALS  everything bought with real money: the Starter Pack, six crystal packs, the Speed Pack (only while
#             BuildInfo.REAL_PURCHASES; stage offers stay under Offers > Stage).
#   EVENT     the event store: tokens from the weekly event traded for items (Events.SHOP).
var _offers_tab := 0
var _supply_tab := 0
var _supply_kind := ""   # a Supplies section asked for by name ("supply_kind" root meta: SUPPLY_KINDS), scrolled to once

func _fill_main() -> void:
	_gold_pod = false   # a pod whose FREE is ready takes the gold ahead of the gift and the 30-day prize above it
	for tier in CHEST_ORDER:
		var kc: Dictionary = KEY_CHESTS[String(tier)]
		if bool(kc.get("free", false)) and free_left_s(d, "chest_" + String(tier), DAY_S) == 0:
			_gold_pod = true
	_gift_strip()
	_page.add_child(UIKit.header("Recruit"))   # THE BEACON BAY (beacons.gd, HERO-PROGRESSION-PLAN.md sections 8 and 10)
	_page.add_child(_beacon_card())
	_page.add_child(UIKit.header("Supply pods"))
	var mats := Materials.read(d)
	for tier in CHEST_ORDER:
		_page.add_child(_chest_card(String(tier), mats))

# ---- SUPPLIES: ONE SCROLLING PAGE (Rudy 2026-12-04: no sub-menus). In this order, each under a small header:
#   Daily sale     today's deals (Deals: three a day by the date, the same on every phone, each once a day, a third
#                  to a half off, in coins or crystals; they were under Offers > Daily until 2026-12-04), with the
#                  time to the next sale day
#   Coin packs     six coin packs and the Speed Pack, for crystals (OFFERS)
#   Parts          the part list (PART_DEALS), once the Workshop is open
#   Special parts  the essence and the material lines (SPECIALTY)
# A link asks for a section by name ("supply_kind" root meta: SUPPLY_KINDS; sources.gd's Go button) or by its place
# among the sections shown ("supply_tab", captures): the page then opens scrolled to that section's header.
const SUPPLY_KINDS := ["Sale", "Coins", "Parts", "Special"]
const TODAY_SQ_H := 176.0    # the Daily Pack and Daily Spin squares at the top of Supplies (a little shorter than Offers' were: 206)
const TODAY_PIC_H := 66.0
var _supply_heads := {}   # section name -> its header on the page (where a link scrolls to)
var _sale_day := -1       # the sale day the page shows (a new day refills it)

func _fill_supplies() -> void:
	_supply_heads = {}
	var crystals := int(d.get("crystals", 0))
	# TODAY (LONGEVITY-MAP.md item 7, 2026-12-04: fewer daily chores): the free Daily Pack and the Daily Spin sit right
	# above today's three deals, so the day's Store things are one visit with one red dot (this tab's, today_free).
	# They came from Offers > Daily. The section keeps its key "Sale" (links and "where do I get this" use it).
	var clock: Label = null
	if Deals.open(d):
		clock = UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
		clock.name = "SaleClock"
		clock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sh := _supply_head("Sale", "Today", clock)
	var tg := _grid()
	tg.name = "TodayFree"
	tg.add_child(_pack_square(PACKS_FREE[0], 0, TODAY_SQ_H, TODAY_PIC_H))
	if Spin.open(d):   # (hidden until it opens: 2026-12-02)
		var sq := _spin_square(TODAY_SQ_H, TODAY_PIC_H)
		tg.add_child(sq)
		_new_here("spin", sq)
		sq.pressed.connect(func(): _seen_here("spin"))
	if clock != null:
		_new_here("deals", sh, true)
		_sale_tick(clock)
		_fill_sale()
	_supply_head("Coins", "Coin packs")
	_fill_coins(crystals)
	if Unlocks.open(d, "workshop"):   # parts once the Workshop is open
		var ph := _supply_head("Parts", "Parts")
		_new_here("parts", ph, true)
		_fill_part_grid(PART_DEALS, crystals, 3)
	_supply_head("Special", "Special parts")
	_fill_part_grid(SPECIALTY, crystals, 2)   # (four: two by two, no lone tile)
	# a link asked for a section: open there (by name, or by its place among the sections shown)
	var want := ""
	if _supply_kind != "":
		want = _supply_kind
	elif _supply_tab > 0:
		var shown: Array = SUPPLY_KINDS.filter(func(k): return _supply_heads.has(k))
		want = String(shown[clampi(_supply_tab, 0, shown.size() - 1)])
	_supply_kind = ""
	_supply_tab = 0
	if want != "" and _supply_heads.has(want):
		_scroll_to_section(want)

# a section's header (UIKit.header), remembered by name; `right` sits at its right end (the sale clock)
func _supply_head(key: String, text: String, right: Control = null) -> Control:
	var h := UIKit.header(text)
	h.name = "Head" + key
	if right != null:
		h.add_child(right)
	_page.add_child(h)
	_supply_heads[key] = h
	return h

# open the Supplies list at a section's header (once it is laid out)
func _scroll_to_section(key: String) -> void:
	var h: Control = _supply_heads.get(key, null)
	var ks := KineticScroll.of(_tab_pages[T_SUPPLIES])
	if h == null or ks == null:
		return
	for i in 3:   # (the page sorts its rows first)
		await get_tree().process_frame
	if is_instance_valid(h) and is_instance_valid(ks):
		ks.scroll_to(maxf(h.position.y - 4.0, 0.0), false)

# seconds to the next sale day (Deals.day: a UTC day)
static func sale_left_s() -> int:
	return DAY_S - int(Time.get_unix_time_from_system()) % DAY_S

# the sale clock ("New in 5h 12m"), ticking while the page is open; a new sale day refills the page
func _sale_tick(clock: Label) -> void:
	_sale_day = Deals.day()
	clock.text = "New in " + left_text(sale_left_s())
	var t := Timer.new()
	t.wait_time = 20.0
	t.autostart = true
	clock.add_child(t)
	t.timeout.connect(func():
		if Deals.day() != _sale_day:
			_day_check()   # today's three are new: the store's day clock refills the pages in place (this clock goes with them)
			return
		clock.text = "New in " + left_text(sale_left_s()))

# Supplies > Daily sale: today's three deals (Deals), three across
func _fill_sale() -> void:
	var dg := _wide_grid()
	dg.columns = 3
	dg.add_theme_constant_override("h_separation", 10)
	var di := 0
	for deal in Deals.today():
		var dl: Dictionary = deal
		var gone: bool = Deals.bought(d).has(String(dl.id))
		var can: bool = Deals.why_not(d, dl) == ""
		var shut: bool = not gone and Deals.locked(d, dl) != ""   # Season XP while the season track is shut or full (Deals.locked)
		var cur_icon: Texture2D = UIKit.ic("ic_crystal", "ui_crystal") if String(dl.cur) == "crystals" else UIKit.ic("ic_coin", "ui_coin")
		var dstate: PanelContainer
		if gone:
			dstate = _state_pill("Bought", "plain", null, UIKit.SOFT)
		elif shut:   # the locked state (a padlock and the stage), not a red price money cannot fix
			var season_on := Season.open(d)
			dstate = _state_pill("Track full" if season_on else "Stage %d" % Season.SEASON_FROM, "plain", null if season_on else UIKit.ic("ui_padlock"), UIKit.SOFT)
		else:
			dstate = _state_pill(full_num(int(dl.cost)), "plain", cur_icon, UIKit.TEXT if can else Color(1.0, 0.55, 0.55))
		var dsq := _item_square(UIKit.ic(String(dl.icon), "ic_gift"), String(dl.name), "", dstate, _sale_tag(dl), 196.0, 62.0, di * 0.3, gone or shut)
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
		dg.add_child(dsq)
		di += 1

# a sale tile's middle line: the discount as a small gold chip and the old price struck through in words ("was 54")
func _sale_tag(dl: Dictionary) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 6)
	var off := UIKit.chip("-%d%%" % Deals.off_percent(dl), UIKit.GOLD)
	off.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(off)
	h.add_child(UIKit.label("was %s" % full_num(int(dl.was)), 11, UIKit.MUTED))
	return h

# Supplies > Coin packs: six coin packs three across (crystals), then the Speed Pack as one wide card
func _fill_coins(crystals: int) -> void:
	var cg := _wide_grid()
	cg.columns = 3
	cg.add_theme_constant_override("h_separation", 10)
	var n := 0
	for o in OFFERS:
		var oo: Dictionary = o
		if String(oo.id) == "speed":
			continue
		var oc: int = int(Dictionary(oo.get("reward", {})).get("coins", 0))
		var b := _item_square(UIKit.ic("coins_%d" % coin_pile(oc), "ic_coin"), "", "+" + full_num(oc), _price_pill(int(oo.price), crystals >= int(oo.price)),
			_small(String(oo.name)), 176.0, 62.0, n * 0.25)
		b.pressed.connect(func(): _buy(oo))
		cg.add_child(b)
		n += 1
	for o in OFFERS:
		var sp: Dictionary = o
		if String(sp.id) != "speed":
			continue
		var owned: bool = bool(d.get(String(sp.get("flag", "")), false))
		var state := _state_pill("Owned", "plain", null, UIKit.SOFT) if owned else _price_pill(int(sp.price), crystals >= int(sp.price))
		var wide := _wide_card(UIKit.ic("ic_energy", "ui_energy"), String(sp.name), _small("x2 game speed, forever"), state)
		if owned:
			wide.disabled = true
		else:
			wide.pressed.connect(func(): _buy(sp))
		_page.add_child(wide)

# Luna's coin piles (store2): three coins, a stack, a pile, a sack, by the size of the pack
# six coin piles, one per coin pack size (Luna painted coins_5 and coins_6 on 4 Dec, so no two packs share a pile)
static func coin_pile(coins: int) -> int:
	return 1 + (1 if coins >= 1000 else 0) + (1 if coins >= 2000 else 0) + (1 if coins >= 4000 else 0) + (1 if coins >= 8000 else 0) + (1 if coins >= 15000 else 0)

# Supplies > Parts / Special parts: a part (or material) a tile, `cols` across
func _fill_part_grid(list: Array, crystals: int, cols: int) -> void:
	var sg := _wide_grid()
	sg.columns = cols
	sg.add_theme_constant_override("h_separation", 10)
	var have := Parts.read(d)
	var m := 0
	for item in list:
		var deal: Dictionary = item
		var resolved := resolve(d, {String(deal.kind): int(deal.n)})
		var real: String = resolved.keys()[0]
		var price: int = int(deal.n) * int(Parts.kind(real).crystals)
		# a small picture: these icons are 96 px, blown up they went soft (the "blurry key")
		var sb := _item_square(_reward_icon(real), String(Parts.kind(real).name).trim_suffix(" Keycard"), "x%d" % int(deal.n),
			_price_pill(price, crystals >= price or DevTools.on), _small("Have %d" % int(have.get(real, 0))), 176.0, 60.0, m * 0.25)
		sb.pressed.connect(func(): _buy_kind(deal))
		sg.add_child(sb)
		m += 1

# one wide card: the picture left, the name and a line under it, the state pill (price) right. The whole card is the
# button (the Starter and Speed Packs: the Speed Pack in Supplies, both in Crystals).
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
	frame.add_child(pod_pic(tier, 100.0, CHEST_ORDER.find(tier) * 0.5, _pod_col(tier)))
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
		bar.add_theme_stylebox_override("background", UIKit.pill(Color(0.1, 0.153, 0.25), 3, Vector2.ZERO))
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
		UIKit.press_fx(act)
	elif keys > 0:
		how = "key"
		act = UIKit.gold_button("OPEN", 16) if _gold_left else UIKit.teal_button("OPEN", 16)   # (one gold thing a screen: _gold_left)
		_gold_left = false
		act.add_theme_font_override("font", UIKit.title_font())
		act.icon = Materials.icon(String(c.key))
		act.add_theme_constant_override("icon_max_width", 20)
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
				act.add_theme_color_override(cn, Color(1.0, 0.55, 0.55))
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
	elif how == "crystals" and not DevTools.on and int(d.get("crystals", 0)) >= int(c.crystals) * 9:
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
	if left_s > 0:
		v.add_child(UIKit.label("Free again in %s" % left_text(left_s), 11, UIKit.SOFT))
	b.pressed.connect(func(): _chest_sheet(tier))
	return b

# ---- OFFERS
# ONLY WHAT IS THERE (2026-12-02): Weekly and Monthly once their free pack is (stage 10), Stage once a stage offer
# exists. NO DAILY SECTION ANY MORE (LONGEVITY-MAP.md item 7, 2026-12-04: fewer daily chores): the Daily Pack and the
# Daily Spin moved to the top of Supplies, beside the daily sale, so every daily thing to buy or spin is ONE visit with
# ONE red dot (the Supplies tab's). The section numbers stay (1 Weekly, 2 Monthly, 3 Stage: links use them); 0 is
# never shown. An Offers tab with no section at all is hidden (_build).
static func offers_shown(save: Dictionary) -> Array:
	var shown: Array = []
	if REAL_MONEY or not free_locked(save, "pack_weekly"):
		shown.append_array([1, 2])
	if StageOffers.on() and not StageOffers.stages(save).is_empty():   # real money only: not shown while it cannot be paid
		shown.append(3)
	return shown

# a red dot on Supplies: the day's free pack or free spin waits there (the daily sale itself never lights one)
static func today_free(save: Dictionary) -> bool:
	return free_left_s(save, "pack_daily", DAY_S) == 0 or Spin.free_ready(save)

func _fill_offers2() -> void:
	var pack_ready := func(id: String, every: int) -> bool:
		return free_left_s(d, "pack_" + id, every) == 0
	var dots: Array = [false, pack_ready.call("weekly", 7 * DAY_S), pack_ready.call("monthly", 30 * DAY_S), bool(d.get("stage_offer_dot", false)) and _offers_tab != 3]
	var shown := offers_shown(d)
	if shown.is_empty():   # (the tab is hidden then; nothing to fill)
		return
	if not shown.has(_offers_tab):
		_offers_tab = int(shown[0])
	var all_names := ["Daily", "Weekly", "Monthly", "Stage"]
	var names: Array = shown.map(func(k): return all_names[k])
	var sdots: Array = shown.map(func(k): return dots[k])
	var orow := UIKit.sub_tabs(names, shown.find(_offers_tab), func(i): var od := signi(int(shown[i]) - _offers_tab); _offers_tab = int(shown[i]); _fill("sub", od), sdots)
	_page.add_child(orow)
	for pair in [[1, "packs"], [3, "stage"]]:   # a section that has just appeared: NEW until it is opened
		if shown.has(pair[0]):
			_new_here(String(pair[1]), UIKit.tab_button(orow, shown.find(pair[0])))
	_seen_here(String({1: "packs", 2: "packs", 3: "stage"}.get(_offers_tab, "")))
	match _offers_tab:
		1:
			var g := _wide_grid()
			g.add_child(_pack_square(PACKS_FREE[1], 0))
			if REAL_MONEY:
				g.add_child(_item_square(UIKit.ic(Rewards.pack_pic("weekly"), "ic_pack"), "Weekly bundle", "", _state_pill("SOON", "plain", null, UIKit.SOFT), _small(String(PACKS_FREE[1].paid)), 206.0, 84.0, 0.4, true))
				_page.add_child(_small("The paid bundle opens with the Google Play release."))
		2:
			var g := _wide_grid()
			g.add_child(_pack_square(PACKS_FREE[2], 0))
			if Season.open(d):   # (hidden until it opens: 2026-12-02)
				var ss := _item_square(UIKit.ic("tab_trophies", "ic_rank"), "Season Pass", "", _state_pill("OPEN", "plain", null, UIKit.TEXT), _small("Thirty tiers every 30 days"), 206.0, 84.0, 0.4, false)
				ss.pressed.connect(func():
					_seen_here("season")
					get_tree().root.set_meta("season_from_store", true)   # (its Back comes back here)
					UIKit.go(self, "res://season_page.tscn"))
				g.add_child(ss)
				_new_here("season", ss)
		3:
			if bool(d.get("stage_offer_dot", false)):   # seen: the red dot that stood in for the Home sheet goes
				d.erase("stage_offer_dot")
				Progress.write(d)
			var list := StageOffers.stages(d)
			if list.is_empty():
				# the locked state (one family): the thing as a dark shape, a padlock and the one condition
				_page.add_child(UIKit.empty_state("A bundle lands here every fifth stage.", UIKit.ic("chest2_e_closed", "ic_pack")))
				_page.get_child(_page.get_child_count() - 1).get_child(1).modulate = UIKit.LOCKED_TINT
				_page.add_child(UIKit.locked_chip_row("Stage %d" % StageOffers.EVERY))
			for s in list:
				_page.add_child(_stage_offer_card(int(s)))

# the free part of a daily / weekly / monthly pack
func _pack_square(p: Dictionary, i: int, h: float = 206.0, pic_h: float = 84.0) -> Button:
	var left_s := free_left_s(d, "pack_" + String(p.id), int(p.every))
	var state := _state_pill("FREE", "free") if left_s == 0 else _state_pill(left_text(left_s), "plain", null, UIKit.SOFT)
	var b := _item_square(UIKit.ic(Rewards.pack_pic(String(p.id)), "ic_pack"), String(p.name), "", state, _reward_row(resolve(d, p.free)), h, pic_h, i * 0.5)
	var pk: Dictionary = p
	b.pressed.connect(func():
		d = Progress.read()
		var wait := free_left_s(d, "pack_" + String(pk.id), int(pk.every))
		if wait > 0:
			_toast("Back in " + left_text(wait))
			return
		var got := resolve(d, pk.free)
		if claim_pack_in(d, pk) != "":
			return
		Progress.write(d)
		Sfx.play("coin")
		Rewards.card(self, String(pk.get("name", "Free pack")), got, {"save": d})   # MEDIUM (rewards.gd)
		_fill())
	return b

func _spin_square(h: float = 206.0, pic_h: float = 84.0) -> Button:
	var sp_state := _state_pill("FREE", "free") if Spin.free_ready(d) else _state_pill("Back tomorrow" if Spin.left(d) <= 0 else ("%d left" % Spin.left(d) if Spin.open(d) else "Stage %d" % Spin.SPIN_FROM), "plain", null, UIKit.SOFT)
	var sq := _item_square(UIKit.ic("ic_gift"), "Daily Spin", "", sp_state, _small("Eight prizes on a wheel"), h, pic_h, 0.5)
	sq.pressed.connect(func():
		if not Spin.open(d):
			_toast("Opens after stage %d" % Spin.SPIN_FROM)
			return
		SpinSheet.show(self, func():
			d = Progress.read()
			_fill()))
	return sq

# one stage offer: a wide card with what is inside, the saving and the price
func _stage_offer_card(stage: int) -> Button:
	var o := StageOffers.offer(stage)
	var gone := StageOffers.bought(d, stage)
	var b := _square()
	b.custom_minimum_size = Vector2(0, 128)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12.0
	h.offset_right = -14.0
	h.offset_top = 10.0
	h.offset_bottom = -10.0
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var pic := _floating(UIKit.ic("chest2_e_closed", "ic_pack"), 80.0, 0.0)
	pic.custom_minimum_size = Vector2(80, 84)
	if gone:
		pic.modulate = Color(0.5, 0.55, 0.68, 0.8)
	h.add_child(pic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UIKit.title(String(o.name), 18, UIKit.GOLD if bool(o.boss) and not gone else (UIKit.TEXT if not gone else UIKit.SOFT)))
	var shown: Dictionary = Dictionary(o.reward).duplicate()
	var shards := int(shown.get("shards_duty", 0))
	shown.erase("shards_duty")
	var rr := _reward_row(shown)
	rr.alignment = BoxContainer.ALIGNMENT_BEGIN
	rr.add_theme_constant_override("separation", 7)   # five rewards beside the price: at 10 px apart the row pushed the price pill over the card edge
	if shards > 0:
		rr.add_child(UIKit.iconed(UIKit.ic("mat_shard", "ic_shard"), str(shards), 12, UIKit.TEXT, 18.0))
	v.add_child(rr)
	v.add_child(UIKit.label("Worth %s crystals" % full_num(int(o.was)), 11, UIKit.SOFT))
	h.add_child(v)
	# REAL MONEY ONLY (2026-12-04): the price is a store price, as on the crystal packs; until Google Play billing is
	# wired in a tap says so, as theirs does (the billing path will call StageOffers.buy to deliver it)
	var price := _state_pill("Bought", "plain", null, UIKit.SOFT) if gone else _state_pill(String(o.price), "plain", null, UIKit.TEXT)
	price.custom_minimum_size = Vector2(82, 42)
	price.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(price)
	if gone:
		b.disabled = true
	else:
		b.pressed.connect(func(): _toast("Opens with the Google Play release"))
	return b

# ---- EVENT: tokens from the weekly event, traded here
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
	hv.add_child(UIKit.title("%s event tokens" % UIKit.num(Events.tokens(d)), 20, UIKit.GOLD))
	var sub := UIKit.label(("Earn them in %s (Modes). %s left." % [String(Events.theme().name), Events.left_text()]) if Events.open(d) else "The weekly event opens after stage %d." % Events.EVENT_FROM, 12, UIKit.SOFT)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(sub)
	hh.add_child(hv)
	head.add_child(hh)
	_page.add_child(head)
	var g := _wide_grid()
	var i := 0
	for it in Events.SHOP:
		var item: Dictionary = it
		var left: int = int(item.limit) - Events.shop_bought(d, String(item.id))
		var can: bool = Events.shop_why_not(d, String(item.id)) == ""
		var state := _state_pill("Next week", "plain", null, UIKit.SOFT) if left <= 0 else _state_pill(str(int(item.cost)), "plain", tok, UIKit.TEXT if can else Color(1.0, 0.55, 0.55))
		var sq := _item_square(UIKit.ic(String(item.icon), "ic_gift"), String(item.name), "", state, _small("%d left this week" % maxi(left, 0)), 196.0, 76.0, i * 0.3, left <= 0)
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
		i += 1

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
		"sub":
			_offers_tab = 1
			_fill("sub", 1)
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

# LOOKS (skins.gd; Rudy 2026-12-02: skins and colourways): every painted look sold for crystals, a tile
# each (its picture, the hero and the look, the price or Owned). Cosmetic only: a look changes no number.
func _fill_looks(g: GridContainer, items: Array) -> void:
	var crystals := int(d.get("crystals", 0))
	var n := 0
	for it in items:
		var x: Dictionary = it
		var hid := String(x.hero)
		var key := String(x.key)
		var tp := Skins.tile_path(hid, key)
		var tex: Texture2D = load(tp) if tp != "" else UIKit.ic("ic_gift")
		var owned: bool = bool(x.owned)
		var state := _state_pill("Owned", "plain", null, UIKit.SOFT) if owned else _price_pill(int(x.price), crystals >= int(x.price))
		var b := _item_square(tex, String(Heroes.ROSTER[hid].name), "", state, _small(String(x.name)), 206.0, 96.0, n * 0.4)
		b.name = "LookItem_%s_%s" % [hid, key.replace("/", "_")]
		if owned:
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			b.pressed.connect(func(): _open_look(hid, key))
		g.add_child(b)
		n += 1

# a Looks tile opens that hero's Looks drawer with the look picked (a big picture to judge it by; its gold
# BUY is the one place that spends the crystals: no stray tap while scrolling costs 300)
func _open_look(hid: String, key: String) -> void:
	Sfx.play("tap")
	get_tree().root.set_meta("gear_page", 0)
	get_tree().root.set_meta("gear_hero", hid)
	get_tree().root.set_meta("gear_look", key)   # (gear.gd _ready opens the drawer on it)
	UIKit.to_tab(self, "NavGear")

# (kept for tests: buys at once, with no drawer)
func _buy_look(hid: String, key: String) -> void:
	d = Progress.read()
	var why := Skins.buy(d, hid, key)
	if why != "":
		Sfx.play("locked")
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("buy")
	_toast("%s: %s is yours. Wear it from Heroes > Looks" % [String(Heroes.ROSTER[hid].name), String(Skins.info(hid, key).name)])
	_fill()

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

# ------------------------------------------------------------------ THE BEACON BAY (beacons.gd; plan sections 8 and 10)
# One wide card like a pod's: the beacon on a glow at the left; at the right its name and how many you hold, the
# luck counter ("Legendary in 23"), the wanted hero, then OPEN and OPEN 10 (beacons held, else the crystal price).
# A tagged beacon you hold gets its own small OPEN under them. A tap on the card: the odds, per hero, and the
# wanted hero's pick. While the stage-20 guarantee waits, the card says so in gold.
func _beacon_card() -> Button:
	var rc := Color(0.4, 0.82, 1.0)
	var b := _square()
	b.name = "BeaconBay"
	b.custom_minimum_size = Vector2(0, 150)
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
	frame.custom_minimum_size = Vector2(104, 0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fbox := UIKit.box(Color(rc.r * 0.1 + 0.04, rc.g * 0.1 + 0.06, rc.b * 0.1 + 0.1), Color(rc, 0.45), 18, 1)
	Rewards.lift(fbox, rc, 6)
	frame.add_theme_stylebox_override("panel", fbox)
	var fglow := Rewards.Glow.new()
	fglow.col = rc
	fglow.k = 2.2
	fglow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(fglow)
	frame.add_child(_floating(Beacons.icon(), 84.0))
	h.add_child(frame)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.title("Recruit Beacon", 18, rc.lightened(0.25))
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(nm)
	var held := Beacons.have(d)
	head.add_child(UIKit.iconed(Beacons.icon(), str(held), 14, UIKit.TEXT, 20.0))
	v.add_child(head)
	# the luck counter as a goal (like a pod's counter)
	var left := Beacons.luck_left(d)
	var bar := ProgressBar.new()
	bar.max_value = Beacons.LUCK_EVERY
	bar.value = Beacons.LUCK_EVERY - left
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 6)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", UIKit.pill(Color(0.1, 0.153, 0.25), 3, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.GOLD, 3, Vector2.ZERO))
	v.add_child(bar)
	var info := HBoxContainer.new()
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ll := UIKit.label("Legendary in %d" % left, 12, UIKit.SOFT)
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(ll)
	var w := Beacons.wanted(d)
	if w != "":
		var wl := UIKit.iconed(Rewards.hero_face(w), "Wanted", 12, Heroes.rarity_color(w), 18.0)
		wl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(wl)
	v.add_child(info)
	if Beacons.guarantee_due(d):   # the stage-20 open-10 (plan section 7)
		v.add_child(UIKit.label("Open 10: an Uncommon hero, guaranteed", 12, UIKit.GOLD))
		b.custom_minimum_size.y += 20.0
	# the buttons: OPEN and OPEN 10
	var gold := _gold_left and not _gold_pod and held > 0
	var one: Button
	if held > 0:
		one = UIKit.gold_button("OPEN", 16) if gold else UIKit.teal_button("OPEN", 16)
		if gold:
			_gold_left = false
		one.pressed.connect(func(): _open_beacons("beacon", 1, "have"))
	else:
		one = _beacon_price_button(1)
	one.name = "BeaconOpen1"
	one.add_theme_font_override("font", UIKit.title_font())
	one.custom_minimum_size = Vector2(0, 42)
	one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ten: Button
	if held >= 10:
		ten = UIKit.teal_button("OPEN 10", 15)
		ten.pressed.connect(func(): _open_beacons("beacon", 10, "have"))
	else:
		ten = _beacon_price_button(10)
	ten.name = "BeaconOpen10"
	ten.add_theme_font_override("font", UIKit.title_font())
	ten.custom_minimum_size = Vector2(0, 42)
	ten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(one)
	row.add_child(ten)
	v.add_child(row)
	# a tagged beacon you hold: its own small OPEN, in its tag's colour
	for kind in ["beacon_e", "beacon_l"]:
		var k := String(kind)
		var n := Beacons.have(d, k)
		if n <= 0:
			continue
		var tb := UIKit.ghost_button("OPEN  %s  x%d" % [Beacons.tag_text(k), n], 13)
		tb.name = "Open_" + k
		tb.icon = Beacons.icon()
		tb.add_theme_constant_override("icon_max_width", 18)
		for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
			tb.add_theme_color_override(cn, Beacons.tag_color(k))
		tb.custom_minimum_size = Vector2(0, 38)
		tb.pressed.connect(func(): _open_beacons(k, 1, "have"))
		v.add_child(tb)
		b.custom_minimum_size.y += 44.0
	b.pressed.connect(_beacon_sheet)
	return b

# OPEN 1 / OPEN 10 for crystals: "50" / "10 · 450"; the number in red when it cannot be paid, "Tomorrow" when
# today's limit is used
func _beacon_price_button(n: int) -> Button:
	var price := Beacons.price(n)
	var why := Beacons.why_not(d, "beacon", n, "crystals")
	var tomorrow := why == "Back tomorrow"
	var text := "Tomorrow" if tomorrow else (str(price) if n == 1 else "10  ·  %d" % price)
	var act := UIKit.teal_button(text, 15)
	if not tomorrow:
		act.icon = UIKit.ic("ic_crystal", "ui_crystal")
		act.add_theme_constant_override("icon_max_width", 18)
	if why != "":
		for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
			act.add_theme_color_override(cn, UIKit.SOFT if tomorrow else Color(1.0, 0.55, 0.55))
	act.pressed.connect(func():
		var now_why := Beacons.why_not(Progress.read(), "beacon", n, "crystals")
		if now_why != "":
			Sfx.play("locked")
			_toast(now_why)
			return
		if not await _spend_ok(price, "Open %s?" % ("10 Recruit Beacons" if n == 10 else "a Recruit Beacon"), "Open"):
			return
		_open_beacons("beacon", n, "crystals"))
	return act

# open, then the opening (the pod opening with the beacon over its lock, until Luna's beacon opening is painted);
# a hero whose shards are now complete gets his moment when the opening closes
func _open_beacons(kind: String, n: int, how: String) -> void:
	d = Progress.read()
	var r := Beacons.open(d, kind, n, how)
	if r.has("why"):
		Sfx.play("locked")
		_toast(String(r.why))
		return
	Sfx.play("buy")
	Progress.write(d)
	var tier := "l" if kind == "beacon_l" else ("e" if kind == "beacon_e" else "u")
	var joined: Array = r.get("joined", [])
	var o := {"save": d, "count": n, "paid": "beacon", "badge": "beacon", "title": "RECRUIT BEACON"}
	if _beacon_dbg != "":   # (a capture: where the opening holds still)
		o["dbg_stop"] = _beacon_dbg
	if joined.is_empty():   # (the next one only while no hero waits for his moment: "again" skips on_close)
		var again_how := ""
		if Beacons.why_not(d, kind, n, "have") == "":
			again_how = "have"
		elif how == "crystals" and Beacons.why_not(d, kind, n, "crystals") == "":
			again_how = "crystals"
		if again_how != "":
			var lbl := ("OPEN 10 MORE" if n == 10 else "OPEN ANOTHER") + (("  ·  %d" % Beacons.price(n)) if again_how == "crystals" else "")
			o["again"] = {"label": lbl, "icon": UIKit.ic("ic_crystal", "ui_crystal") if again_how == "crystals" else Beacons.icon(),
				"call": _beacon_again.bind(kind, n, again_how)}
	var after := func():
		if not joined.is_empty() and is_inside_tree():
			_hero_joins(String(joined[0]))
	ChestReveal.show(self, tier, r, after, o)
	_fill()

# the summary's "OPEN ANOTHER" / "OPEN 10 MORE": a crystal one asks first as the bay's own buttons do (CONFIRM_FROM)
func _beacon_again(kind: String, n: int, how: String) -> void:
	var again := ChestReveal._again_next   # (read before the question: see _again_open)
	if how == "crystals" and not await _spend_ok(Beacons.price(n), "Open %s?" % ("10 Recruit Beacons" if n == 10 else "a Recruit Beacon"), "Open"):
		return
	_again_open(again, _open_beacons.bind(kind, n, how))

# THE ODDS (rule 6) and the wanted hero, in a drawer: each rarity's chance and shards, then each hero's own chance in
# one open with every rule applied; the open-10's bonus (always: it is always rolled; the guarantee is a line above
# it), a tagged beacon's own pick while one is held, and the luck counter. Picking a wanted hero refills the drawer
# in place (no slide out and in a tap); the bay behind it is rebuilt once, when the drawer has gone.
var _beacon_dirty := false

func _beacon_sheet() -> void:
	d = Progress.read()
	_beacon_dirty = false
	var sh := UIKit.sheet(self, {"kicker": "Recruit", "title": "Recruit Beacon", "sub": "Only hero shards", "close": "Close", "accent": Color(0.4, 0.82, 1.0)})
	var layer: Control = sh.layer
	layer.name = "BeaconSheet"
	layer.tree_exited.connect(func():
		if _beacon_dirty and is_inside_tree() and not is_queued_for_deletion():
			_beacon_dirty = false
			_fill())
	_beacon_fill(sh.body)

func _beacon_fill(body: VBoxContainer) -> void:
	if not is_instance_valid(body):
		return
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	body.add_child(UIKit.header("Wanted hero"))
	var wg := GridContainer.new()
	wg.name = "WantedGrid"
	wg.columns = 4
	wg.add_theme_constant_override("h_separation", 6)
	wg.add_theme_constant_override("v_separation", 6)
	var w := Beacons.wanted(d)
	for id in Beacons.wantable():
		var hid := String(id)
		var col := Heroes.rarity_color(hid)
		var on := hid == w
		var t := Button.new()
		t.name = "Want_" + hid
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.custom_minimum_size = Vector2(0, 78)
		var bs := UIKit.box(Color(col.r * 0.12 + 0.04, col.g * 0.12 + 0.06, col.b * 0.12 + 0.1), Color(UIKit.GOLD if on else col, 0.95 if on else 0.4), 14, 2 if on else 1)
		for st in ["normal", "hover", "pressed", "disabled"]:
			t.add_theme_stylebox_override(st, bs)
		t.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var tv := VBoxContainer.new()
		tv.set_anchors_preset(Control.PRESET_FULL_RECT)
		tv.offset_top = 4.0
		tv.offset_bottom = -4.0
		tv.add_theme_constant_override("separation", 2)
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pic := TextureRect.new()
		pic.texture = Rewards.hero_face(hid)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(0, 46)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(pic)
		var tn := UIKit.label(String(Heroes.ROSTER[hid].name), 11, UIKit.GOLD if on else col.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
		UIKit.fit(tn)
		tv.add_child(tn)
		t.add_child(tv)
		UIKit.press_fx(t)
		t.pressed.connect(func():
			var sv := Progress.read()
			Beacons.set_wanted(sv, "" if hid == Beacons.wanted(sv) else hid)
			Progress.write(sv)
			d = sv
			_beacon_dirty = true
			_beacon_fill.call_deferred(body))   # (deferred: this button is one of the children it frees)
		wg.add_child(t)
	body.add_child(wg)
	var wl := UIKit.label(_beacon_wanted_line(d), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	wl.name = "WantedLine"
	wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(wl)
	body.add_child(UIKit.header("Odds of one open"))
	body.add_child(_beacon_odds(Beacons.odds(d, Beacons.SINGLE)))
	body.add_child(UIKit.header("Open 10: ten opens and a bonus"))
	var tgt := Beacons.guarantee_target(d) if Beacons.guarantee_due(d) else ""
	if tgt != "":
		var gl := UIKit.label("Also guaranteed: an Uncommon hero (%s)" % String(Heroes.ROSTER[tgt].name), 13, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		gl.name = "GuaranteeLine"
		gl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(gl)
	var bo := _beacon_odds(Beacons.odds(d, Beacons.BONUS))
	bo.name = "BonusOdds"
	body.add_child(bo)
	# a tagged beacon's pick (its rarity's heroes, wanted and featured rules applied): shown while one is held
	for kind in Beacons.TAG:
		if Beacons.have(d, String(kind)) <= 0:
			continue
		var tr := int(Beacons.TAG[kind])
		var heroes: Array = []
		for e in Beacons.pool(d, tr):
			heroes.append([String(e[0]), float(e[1]) * 100.0])
		body.add_child(UIKit.header("%s: %d shards" % [Beacons.name_of(String(kind)), Beacons.TAG_SHARDS]))
		var tb := _beacon_odds([{"r": tr, "p": 100.0, "n": Beacons.TAG_SHARDS, "heroes": heroes}])
		tb.name = "TagOdds_" + String(kind)
		body.add_child(tb)
	if Beacons.featured_doubles(d):
		var fl := UIKit.label("This week: %s's chance is doubled" % String(Heroes.ROSTER[Beacons.featured(d)].name), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		fl.name = "FeaturedLine"
		body.add_child(fl)
	var luck := UIKit.label("Every %d opens: %d shards of a Legendary hero. Next in %d." % [Beacons.LUCK_EVERY, Beacons.LUCK_SHARDS, Beacons.luck_left(d)], 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	luck.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(luck)

# the wanted line, worded from the pool itself (a rarity of one hero: all of it is his)
static func _beacon_wanted_line(sv: Dictionary) -> String:
	var w := Beacons.wanted(sv)
	if w == "":
		return "Pick one: he gets a bigger share of his rarity's results"
	for e in Beacons.pool(sv, Heroes.rarity(w)):
		if String(e[0]) == w:
			var p := float(e[1]) * 100.0
			return "All of his rarity's results go to him" if p > 99.5 else "%s%% of his rarity's results go to him" % _pct(p)
	return "Half of his rarity's results go to him"

# one odds table: a line per rarity ("Rare   20%  ·  6 shards"), then its heroes as small chips with their own chance
func _beacon_odds(table: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	for o in table:
		var r := int(o.r)
		var col: Color = Heroes.RARITIES[r - 1].color
		var line := HBoxContainer.new()
		var rn := UIKit.title(String(Heroes.RARITIES[r - 1].name), 14, col)
		rn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(rn)
		line.add_child(UIKit.label("%s%%  ·  %d shards" % [_pct(float(o.p)), int(o.n)], 12, UIKit.SOFT))
		box.add_child(line)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 4)
		for e in o.heroes:
			flow.add_child(UIKit.iconed(Rewards.hero_face(String(e[0])), "%s %s%%" % [String(Heroes.ROSTER[String(e[0])].name), _pct(float(e[1]))], 11, UIKit.TEXT, 18.0))
		box.add_child(flow)
	return box

static func _pct(p: float) -> String:
	return str(int(round(p))) if absf(p - round(p)) < 0.05 else ("%.1f" % p)

func _dbg_beacon_sheet() -> void:   # capture hook: the Beacon bay's odds drawer (CAP_CALL="_dbg_beacon_sheet")
	_beacon_sheet()

var _beacon_dbg := ""
func _dbg_beacon_open(spec: String = "10", stop: String = "sum") -> void:   # capture hook: an opening (CAP_CALL="_dbg_beacon_open|10|sum", or "key@0.5", "show")
	_beacon_dbg = stop
	_open_beacons("beacon", int(spec), "have")
	_beacon_dbg = ""
