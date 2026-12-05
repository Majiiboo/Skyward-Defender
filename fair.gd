class_name Fair
extends RefCounted
# THE FAIR-PLAY PACK (SETTLED-2026-12-05.md "After the research", item 1; REVIEW-fairplay-beacons.md). Nothing random
# is sold for real money before it. The rules of the beacons themselves stay in beacons.gd; this file holds:
#   - the REAL-MONEY PRICE of a crystal price ("≈ $0.50"): EU consumer guidance (2025) asks a game to show what an
#     item priced in a bought currency costs in real money. Worked out from the BEST-VALUE crystal pack (the rate a
#     player gets at best, so the line never overstates the cost). Shown only while crystals are really sold
#     (BuildInfo.REAL_PURCHASES): no prices nobody can pay. `preview` turns it on for captures and tests.
#   - THE BELGIUM RULE: Belgium counts paid loot boxes as gambling. paid_random_blocked(): crystals cannot buy a random
#     result there (beacons, pods, extra spins); earned beacons, keycards and the free spin still open.
#   - the PULL HISTORY: the last HISTORY_MAX beacon results (Beacons.open writes them), shown from the Odds sheet.

# ------------------------------------------------------------------ the real-money price
static var preview := false   # (captures, smoke: show the "≈ $" lines although nothing is sold yet)
static var _rate := -1.0
static var _sym := "$"

static func show_money() -> bool:
	return BuildInfo.REAL_PURCHASES or preview

# crystals a unit of real money buys at the best rate: the crystal pack with the most crystals a dollar
# (store.gd PACKS, "Crystals xN" at "$P"; read by name so this file does not load the Store page's script up front).
# ONE place: when Google Play Billing hands real local prices, they replace the stand-in prices here.
static func rate() -> float:
	if _rate > 0.0:
		return _rate
	var best := 0.0
	var sc = load("res://store.gd")
	var packs: Array = []
	if sc != null:
		packs = Array((sc as Script).get_script_constant_map().get("PACKS", []))
	for p in packs:
		var nm := String(p[0])
		if not nm.begins_with("Crystals x"):
			continue
		var n := float(nm.trim_prefix("Crystals x").to_int())
		var price_s := String(p[2])
		var sym := price_s.left(1)
		var price := float(price_s.substr(1))
		if price > 0.0 and n / price > best:
			best = n / price
			_sym = sym
	_rate = best if best > 0.0 else 100.0
	return _rate

# what `crystals` cost in real money at the best rate (0.0 for nothing)
static func money(crystals: int) -> float:
	return float(maxi(crystals, 0)) / rate()

# "≈ $4.50" ("" while nothing is sold for real money)
static func money_text(crystals: int) -> String:
	if not show_money() or crystals <= 0:
		return ""
	var m := money(crystals)
	rate()   # (the symbol is read with the rate)
	if m < 0.01:
		return "≈ <%s0.01" % _sym
	return "≈ %s%.2f" % [_sym, m]

# a button's or a line's text with the real-money price after it: "BUY  300" -> "BUY  300  ≈ $3.00"
static func suffix(crystals: int) -> String:
	var t := money_text(crystals)
	return ("  " + t) if t != "" else ""

# a small quiet line with the real-money price (null while it is not shown): placed under a crystal price
static func hint(crystals: int, size_px: int = 11, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var t := money_text(crystals)
	if t == "":
		return null
	var l := UIKit.label(t, size_px, UIKit.SOFT, align)
	l.name = "MoneyHint"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# ------------------------------------------------------------------ the Belgium rule
const BLOCK_TEXT := "Not available in your region"
static var locale_override := ""   # (smoke: a locale to test with; "" = the phone's own)

# true where bought crystals may not buy a random result: the phone's locale is Belgian ("nl_BE", "fr_BE", "de_BE")
# or the save names the region ("region": "BE"; nothing sets it yet: kept for a later Settings choice or store data)
static func paid_random_blocked(save: Dictionary = {}) -> bool:
	var loc := locale_override if locale_override != "" else OS.get_locale()
	if loc.to_upper().ends_with("_BE"):
		return true
	return String(save.get("region", "")).to_upper() == "BE"

# ------------------------------------------------------------------ the pull history
const HISTORY_MAX := 100
const LOG_KEY := "beacon_log"

# one result into the log (newest last; the oldest fall off past HISTORY_MAX). `kind` = the beacon ("beacon",
# "beacon_e", "beacon_l", "stellar"), `how` = "have" or "crystals", `tag` = "" | "bonus" | "luck" | "guar"
static func log_result(save: Dictionary, kind: String, how: String, hero: String, shards: int, tag: String = "") -> void:
	var lg = save.get(LOG_KEY, [])
	if typeof(lg) != TYPE_ARRAY:
		lg = []
	(lg as Array).append({"t": int(Time.get_unix_time_from_system()), "k": kind, "d": Beacons.door_of(kind), "how": how,
		"r": Heroes.rarity(hero), "h": hero, "n": shards, "x": tag})   # ("d": which door, Recruit or Stellar)
	while (lg as Array).size() > HISTORY_MAX:
		(lg as Array).pop_front()
	save[LOG_KEY] = lg

# the log, newest first
static func history(save: Dictionary) -> Array:
	var lg = save.get(LOG_KEY, [])
	if typeof(lg) != TYPE_ARRAY:
		return []
	var out: Array = []
	for e in lg:
		if typeof(e) == TYPE_DICTIONARY:
			out.push_front(e)
	return out

# "5 Dec 14:03" in the phone's own time
static func when_text(t: int) -> String:
	var bias := int(Time.get_time_zone_from_system().get("bias", 0))
	var dt := Time.get_datetime_dict_from_unix_time(t + bias * 60)
	const MON := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	return "%d %s %02d:%02d" % [int(dt.day), MON[clampi(int(dt.month) - 1, 0, 11)], int(dt.hour), int(dt.minute)]

# the door and beacon an entry came from, short: "Recruit", "Recruit (crystals)", "Recruit · Epic tag", "Stellar",
# plus "bonus" / "luck" (an entry from before the doors has no "d": its kind says it)
static func door_text(e: Dictionary) -> String:
	return Beacons.door_name(String(e.get("d", Beacons.door_of(String(e.get("k", "beacon"))))))

static func source_text(e: Dictionary) -> String:
	var k := String(e.get("k", "beacon"))
	var s := door_text(e) + (("  ·  %s tag" % Beacons.tag_text(k)) if Beacons.TAG.has(k) else "")
	if String(e.get("how", "")) == "crystals":
		s += " (crystals)"
	match String(e.get("x", "")):
		"bonus": s += " · bonus"
		"luck": s += " · luck"
		"guar": s += " · guaranteed"
	return s
