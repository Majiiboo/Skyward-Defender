class_name Talents
extends RefCounted
# THE STAR CHART (2026-11-25, Rudy: "the constellation upgrades need a major overhaul"). It was the
# pilot talent map of dev197: ONE path of forty nodes bought in a fixed order. Now it is FOUR
# CONSTELLATIONS, each with its own theme and its own track of ten stars:
#   THE RIFLE  attack   ·   THE DOME  defence   ·   THE WATCHER  tempo   ·   THE HIVE MOTHER  the hunt
# The player chooses which constellation to advance; inside one the stars are charted in order,
# and the tenth is its CAPSTONE (a bigger star, a bigger bonus). Every bonus is permanent and
# counts for every hero. What the page says is what you get: a stat's stars simply add up.
# COST and DOOR follow the number of stars charted OVERALL, never the constellation: the k-th
# star costs cost(k) and opens at pilot level door(k) (a star a level: the brake on money,
# DESIGN-stars.md). Coins first, then cores, then essences, then Prime Coils.
# POWER CARDS hang on the TOTAL as well: 10 / 20 / 30 / 40 stars unlock a card for the fights
# (CARD_AT; cards.gd "talent"), so count() is the total, as it always was.
# Save: "talents" = the total (an int, as before) and "talent_tracks" = {rifle, dome, watcher,
# hive}. An OLD save has no "talent_tracks": its N stars are read in the old map's order, the
# first ten in rifle, the next ten in watcher (it was THE SENTRY), then hive, then dome.
# The page is star_chart.gd.

const SIZE := 40         # stars in all
const TRACK_SIZE := 10   # stars a constellation; the last one is the capstone
const ORDER := ["rifle", "dome", "watcher", "hive"]       # the page's tabs
const OLD_ORDER := ["rifle", "watcher", "hive", "dome"]   # the single path of the old map

# What a star can give. "per" = what ONE ordinary star adds, "tag" = the short word, "icon" =
# icons/<icon>.png, "show" = how the amount reads (pct "+1.5%", faster "2% faster", px "+10 px"),
# "mult" = Heroes.stats multiplies by 1 + the sum (else it adds the sum).
const STATS := {
	"damage":        {"name": "Bolt damage",      "per": 0.015, "tag": "ATK",   "icon": "st_atk",    "show": "pct",    "mult": true},
	"crit_rate":     {"name": "Crit rate",        "per": 0.005, "tag": "CRIT",  "icon": "st_aim",    "show": "pct",    "mult": false},
	"crit_dmg":      {"name": "Crit damage",      "per": 0.04,  "tag": "CRIT+", "icon": "st_crit",   "show": "pct",    "mult": false},
	"hp_mult":       {"name": "Hero health",      "per": 0.02,  "tag": "HP",    "icon": "st_hp",     "show": "pct",    "mult": false},
	"fortress":      {"name": "Base health",      "per": 0.02,  "tag": "BASE",  "icon": "ic_base",   "show": "pct",    "mult": true},
	"fire_rate":     {"name": "Fire rate",        "per": 0.01,  "tag": "RATE",  "icon": "st_rate",   "show": "pct",    "mult": true},
	"ability_haste": {"name": "Ability recharge", "per": 0.02,  "tag": "ABIL",  "icon": "ic_energy", "show": "faster", "mult": false},
	"coins":         {"name": "Coins",            "per": 0.03,  "tag": "COIN",  "icon": "ic_coin",   "show": "pct",    "mult": false},
	"gem_xp":        {"name": "Gem XP",           "per": 0.03,  "tag": "XP",    "icon": "st_xp",     "show": "pct",    "mult": false},
	"magnet":        {"name": "Pickup reach",     "per": 10.0,  "tag": "REACH", "icon": "st_magnet", "show": "px",     "mult": false},
}
const STAT_ORDER := ["damage", "crit_rate", "crit_dmg", "hp_mult", "fortress", "fire_rate", "ability_haste", "coins", "gem_xp", "magnet"]

# The four constellations. "stars" = the stat of stars 1 to 9 (no two neighbours the same),
# "cap" = the tenth star, "sky" = the artist's picture talents/nebula_<sky>.png and the figure
# the page draws its stars on (star_chart.gd SHAPES).
const TRACKS := {
	"rifle": {"name": "The Rifle", "theme": "Attack", "col": Color(0.2, 0.85, 1.0), "sky": 0,
		"lore": "Every cadet of the Guard learns to shoot before learning to fly.",
		"stars": ["damage", "crit_rate", "damage", "crit_dmg", "damage", "crit_rate", "damage", "crit_dmg", "crit_rate"],
		"cap": {"stat": "damage", "per": 0.03}},
	"dome": {"name": "The Dome", "theme": "Defence", "col": Color(1.0, 0.8, 0.3), "sky": 3,
		"lore": "Home. Everything the Guard has ever defended.",
		"stars": ["hp_mult", "fortress", "hp_mult", "fortress", "hp_mult", "fortress", "hp_mult", "fortress", "hp_mult"],
		"cap": {"stat": "fortress", "per": 0.04}},
	"watcher": {"name": "The Watcher", "theme": "Tempo", "col": Color(0.45, 1.0, 0.5), "sky": 1,
		"lore": "The first eye over the deck. It never blinks.",
		"stars": ["fire_rate", "ability_haste", "fire_rate", "ability_haste", "fire_rate", "ability_haste", "fire_rate", "ability_haste", "fire_rate"],
		"cap": {"stat": "fire_rate", "per": 0.02}},
	"hive": {"name": "The Hive Mother", "theme": "The hunt", "col": Color(0.75, 0.5, 1.0), "sky": 2,
		"lore": "She came out of the dark once. The Guard has hunted her since.",
		"stars": ["gem_xp", "coins", "gem_xp", "coins", "magnet", "coins", "gem_xp", "coins", "gem_xp"],
		"cap": {"stat": "coins", "per": 0.05}},
}
# every 10 stars IN TOTAL: a new power card (cards.gd "talent": the total it needs)
const CARD_AT := {10: "focus_fire", 20: "salvage", 30: "second_wind", 40: "mirror_shell"}
const ELEMENTS := ["ion", "scavenger", "frost", "void", "nightmare", "solar"]

# ------------------------------------------------------------------ what is charted

# the four tracks of a save: {rifle, dome, watcher, hive}, each 0..10
static func tracks(save: Dictionary) -> Dictionary:
	var out := {}
	var t = save.get("talent_tracks", null)
	if typeof(t) == TYPE_DICTIONARY:
		for id in ORDER:
			out[id] = clampi(int(t.get(id, 0)), 0, TRACK_SIZE)
		return out
	# an old save: one number, spent in the old map's order
	var n := clampi(int(save.get("talents", 0)), 0, SIZE)
	for id in ORDER:
		out[id] = 0
	for id in OLD_ORDER:
		out[id] = mini(n, TRACK_SIZE)
		n -= int(out[id])
	return out

# the stars charted in one constellation, 0..10
static func have(save: Dictionary, track: String) -> int:
	return int(tracks(save).get(track, 0))

# the stars charted in all (what the power cards and the price look at)
static func count(save: Dictionary) -> int:
	var t := tracks(save)
	var n := 0
	for id in ORDER:
		n += int(t[id])
	return n

# the star that would be charted next is the k-th overall (SIZE + 1 when the chart is done)
static func next_k(save: Dictionary) -> int:
	return count(save) + 1

# ------------------------------------------------------------------ the stars

# star `i` (1..10) of a constellation: {track, i, stat, per, name, tag, icon, capstone}
static func star(track: String, i: int) -> Dictionary:
	var t: Dictionary = TRACKS[track]
	var cap: bool = i >= TRACK_SIZE
	var stat := String(t.cap.stat) if cap else String(t.stars[clampi(i, 1, TRACK_SIZE - 1) - 1])
	var s: Dictionary = STATS[stat]
	return {"track": track, "i": i, "stat": stat, "per": float(t.cap.per) if cap else float(s.per),
		"name": String(s.name), "tag": String(s.tag), "icon": String(s.icon), "capstone": cap}

static func _n(v: float) -> String:
	return str(roundi(v)) if absf(v - roundf(v)) < 0.05 else "%.1f" % v

# an amount of a stat in words: "+1.5%", "2% faster", "+10 px"
static func value_text(stat: String, v: float) -> String:
	match String(STATS[stat].show):
		"px":
			return "+%d px" % roundi(v)
		"faster":
			return "%s%% faster" % _n(v * 100.0)
	return "+%s%%" % _n(v * 100.0)

# "Bolt damage +1.5%"
static func star_text(track: String, i: int) -> String:
	var s := star(track, i)
	return "%s %s" % [s.name, value_text(String(s.stat), float(s.per))]

# what the charted stars add up to, per stat: the whole chart, or one constellation
static func totals(save: Dictionary, track: String = "") -> Dictionary:
	var out := {}
	var t := tracks(save)
	for id in ORDER:
		if track != "" and id != track:
			continue
		for i in range(1, int(t[id]) + 1):
			var s := star(id, i)
			out[s.stat] = float(out.get(s.stat, 0.0)) + float(s.per)
	return out

# "Bolt damage +3%  ·  Crit rate +0.5%" ("" while nothing is charted)
static func totals_text(save: Dictionary, track: String = "") -> String:
	var tot := totals(save, track)
	var bits := PackedStringArray()
	for stat in STAT_ORDER:
		if tot.has(stat):
			bits.append("%s %s" % [String(STATS[stat].name), value_text(stat, float(tot[stat]))])
	return "  ·  ".join(bits)

# ------------------------------------------------------------------ the price

# the pilot level the k-th star opens at
static func door(n: int) -> int:
	return n

# what the k-th star costs: coins always; cores from 11, an essence from 21, Prime Coils from 31
static func cost(n: int) -> Dictionary:
	var coins := roundi(300.0 * n * (1.0 + n / 10.0))
	var mats := {}
	if n > 30:
		mats["coil"] = 1 + (n - 31) / 3
		mats[Materials.essence_of(ELEMENTS[(n - 1) % ELEMENTS.size()])] = 3
	elif n > 20:
		mats[Materials.essence_of(ELEMENTS[(n - 1) % ELEMENTS.size()])] = 1 + (n - 21) / 3
	elif n > 10:
		mats["core"] = 1 + (n - 11) / 3
	return {"coins": coins, "mats": mats}

static func cost_text(n: int) -> String:
	var c := cost(n)
	var bits: Array = ["%s coins" % UIKit.num(int(c.coins))]
	if not Dictionary(c.mats).is_empty():
		bits.append(Parts.text(c.mats))
	return " + ".join(bits)

# the constellation the old single path would be in: the first one of the old order that is
# not complete ("" when all four are)
static func open_track(save: Dictionary) -> String:
	var t := tracks(save)
	for id in OLD_ORDER:
		if int(t[id]) < TRACK_SIZE:
			return String(id)
	return ""

# what stands in the way of the next star of `track`: "" nothing, "all" the chart is complete,
# "full" this constellation is, "level" the pilot level, "coins", "mats"
static func blocked_by(save: Dictionary, track: String = "") -> String:
	if count(save) >= SIZE:
		return "all"
	if track == "":
		track = open_track(save)
	if not TRACKS.has(track) or have(save, track) >= TRACK_SIZE:
		return "full"
	if DevTools.on:
		return ""
	var k := next_k(save)
	if Turrets.pilot_level(int(save.get("pilot_xp", 0))) < door(k):
		return "level"
	var c := cost(k)
	if int(save.get("coins", 0)) < int(c.coins):
		return "coins"
	if not Parts.has_all(Parts.read(save), c.mats):
		return "mats"
	return ""

# the same in words ("" = the next star of that constellation can be charted now)
static func why_not(save: Dictionary, track: String = "") -> String:
	var k := next_k(save)
	match blocked_by(save, track):
		"all":
			return "Chart complete"
		"full":
			return "Constellation complete"
		"level":
			return "Pilot Lv.%d first" % door(k)
		"coins":
			return "%s coins needed" % UIKit.num(int(cost(k).coins))
		"mats":
			return "Short of %s" % Parts.text(cost(k).mats)
	return ""

# some constellation can be advanced now (the red dot): the price and the door are the same for
# all four, so any one that is not complete answers for them all
static func affordable(save: Dictionary) -> bool:
	return blocked_by(save, open_track(save)) == ""

# THE STAR CHART'S DOT (first-hour fixes (h)): only once the chart is open (Unlocks "talents", stage 12) AND a star can be
# charted right now (level door, coins and materials all there); it lit from the first coins on before
# RED DOTS ONLY FOR NEW OR FREE (10 Dec, w1_prep; AUDIT-au_base.md finding 9): "you can afford a star" lit this dot from
# then on for good, on the rail button, on Home's Heroes tab and on all four tabs of the chart; a dot that is always on
# says nothing. It now marks only what is NEW: the chart is open, a star can be charted, and NONE was charted yet (the
# feature has never been used). After the first star the lit gold CHART button is what says "you can afford it".
static func ready_dot(save: Dictionary) -> bool:
	return Unlocks.open(save, "talents") and count(save) == 0 and affordable(save)

# chart the next star of `track`; "" on success. Changes `save` in place.
static func buy(save: Dictionary, track: String = "") -> String:
	if track == "":
		track = open_track(save)
	var why := why_not(save, track)
	if why != "":
		return why
	var k := next_k(save)
	var c := cost(k)
	why = Parts.pay(save, int(c.coins), c.mats, false)
	if why != "":
		return why
	var t := tracks(save)
	t[track] = int(t[track]) + 1
	save["talent_tracks"] = t
	save["talents"] = k
	return ""

# ------------------------------------------------------------------ what the fight gets

# every charted star as the keys Heroes.stats applies: multipliers (1 + the sum) for damage,
# fortress and fire_rate; plain sums for hp_mult, crit_rate, crit_dmg, coins, gem_xp, magnet (px)
# and ability_haste (the share taken off the ability's cooldown)
static func bonus(save: Dictionary) -> Dictionary:
	var tot := totals(save)
	var b := {}
	for stat in STATS:
		var v := float(tot.get(stat, 0.0))
		b[stat] = 1.0 + v if bool(STATS[stat].mult) else v
	return b

# the power cards the chart has unlocked so far
static func cards(save: Dictionary) -> Array:
	var out: Array = []
	for n in CARD_AT:
		if count(save) >= int(n):
			out.append(String(CARD_AT[n]))
	return out

# the next power card: {id, at, left} ({} when all four are unlocked)
static func next_card(save: Dictionary) -> Dictionary:
	var n := count(save)
	var ats: Array = CARD_AT.keys()
	ats.sort()
	for at in ats:
		if n < int(at):
			return {"id": String(CARD_AT[at]), "at": int(at), "left": int(at) - n}
	return {}

# ------------------------------------------------------------------ the old single path
# The old Star Map (gear.gd StarMap / _talents_screen) asks in these words until its button
# points at star_chart.tscn: star n of 40 in the old order (rifle, watcher, hive, dome).

static func next(save: Dictionary) -> int:
	return next_k(save)

static func node(n: int) -> Dictionary:
	var k := clampi(n, 1, SIZE)
	var s := star(String(OLD_ORDER[(k - 1) / TRACK_SIZE]), (k - 1) % TRACK_SIZE + 1)
	s["n"] = n
	s["card"] = String(CARD_AT.get(n, ""))
	return s

static func bonus_text(n: int) -> String:
	var s := node(n)
	return value_text(String(s.stat), float(s.per))

static func text(n: int) -> String:
	var s := node(n)
	return "%s %s" % [s.name, value_text(String(s.stat), float(s.per))]
