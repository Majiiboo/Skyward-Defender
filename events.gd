class_name Events
extends RefCounted
# THE WEEKLY EVENT (2026-11-10; IDEAS-2026-11-10.md 9): a themed week. Each week has a name, a
# pair of twists that set its mood, and a track of ten rewards filled with event points. A fight
# is your best cleared stage under the week's twists (battle `event_run`, counted as a trial: no
# stars, no stage unlocks). Points: EVENT_WIN for a win, more for a clean one, a few for a loss.
# The theme and your points change over on their own every seven days. Opens once stage
# EVENT_FROM is cleared. Save "event": {"week": n, "points": n, "claimed": n}.
# More themes = more entries in THEMES; nothing else changes.

const EVENT_FROM := 30   # (was 10, then 18; modes spaced out 2026-12-02, one every five stages 2026-12-07: SETTLED-2026-12-07.md)
const WEEK_S := 7 * 86400
const EVENT_HP := 1.1
const ANOMALY_HP := 2.4        # a loadout week with no "hp" of its own (the given kit walks through the fight untouched; see anomaly_hp)
const EVENT_WIN := 20
const THEMES := [
	{"id": "scrap_rush", "name": "Scrap Rush", "text": "Scrap flies. Lean on your ability.",
		"mods": ["turret_boost", "thick_shells"], "col": Color(0.75, 0.8, 0.9), "icon": "ic_alloy"},
	{"id": "night_hunt", "name": "Night Hunt", "text": "Hunt in the dark.",
		"mods": ["sharpshooter", "swift_bugs"], "col": Color(0.71, 0.55, 1.0), "icon": "el_dark"},
	{"id": "iron_dome", "name": "Iron Dome", "text": "A stronger shield under heavier spit.",
		"mods": ["fortified", "double_spit"], "col": Color(0.31, 0.88, 1.0), "icon": "st_def"},
	{"id": "overdrive", "name": "Overdrive", "text": "Build fast, live fast.",
		"mods": ["overcharge", "weak_shield"], "col": Color(1.0, 0.78, 0.27), "icon": "ic_energy"},
	# ANOMALY weeks: a theme with a "loadout" hands EVERYONE the same kit (see THE ANOMALY below)
	{"id": "borrowed_wings", "name": "Borrowed Wings", "text": "Fly Frost. Hold the line.",
		"mods": ["fortified", "swift_bugs"], "col": Color(0.55, 0.85, 1.0), "icon": "el_ice",
		"loadout": {"hp": [[14, 2.0], [22, 2.9], [30, 3.3], [38, 3.9], [46, 4.5], [58, 6.2]], "hero": "frost", "weapon_class": "main", "base": ["shield_gen", "repair_bay", "plating", "medbay"]}},
	{"id": "glass_arsenal", "name": "Glass Arsenal", "text": "Fly Ember. All attack, no walls.",
		"mods": ["sharpshooter", "weak_shield"], "col": Color(1.0, 0.55, 0.3), "icon": "el_fire",
		"loadout": {"hp": [[14, 2.6], [22, 2.3], [30, 2.5], [38, 3.8], [46, 4.8], [58, 6.2]], "hero": "ember", "weapon_class": "main", "base": ["armory", "reactor", "radar", "hangar"]}},
]
# the track: event points needed, and what it pays
const TRACK := [
	{"points": 20,  "reward": {"coins": 500}},
	{"points": 40,  "reward": {"key_u": 1}},
	{"points": 70,  "reward": {"crystals": 10, "beacon": 1}},
	{"points": 100, "reward": {"cell": 5, "look_shard": 10}},   # (Look Shards: skins.gd, the look ladder)
	{"points": 140, "reward": {"coins": 2000, "beacon": 1}},
	{"points": 180, "reward": {"key_u": 2}},
	{"points": 230, "reward": {"crystals": 20, "beacon": 1}},
	{"points": 280, "reward": {"core": 2, "look_shard": 15}},
	{"points": 340, "reward": {"key_u": 2}},
	{"points": 400, "reward": {"crystals": 50, "key_e": 1, "beacon_e": 1}}   # (REVIEW-pods.md: the track paid 160 crystals and two Epic Keycards a week; now 80 and one),
]

# RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8, build step 5): three tiers pay a beacon, the top tier an Epic-tagged
# beacon, every 4th week a Legendary-tagged one instead (track_reward). TRACK_LEGEND_EVERY = that 4th week.
const TRACK_LEGEND_EVERY := 4
static func track_reward(i: int, w: int = -1) -> Dictionary:
	var r: Dictionary = Dictionary(TRACK[clampi(i, 0, TRACK.size() - 1)].reward).duplicate()
	if r.has("beacon_e") and posmod(week() if w < 0 else w, TRACK_LEGEND_EVERY) == 0:
		r.erase("beacon_e")
		r["beacon_l"] = 1
	return r

# the week's FEATURED hero (Beacons rule 4: his even share of beacon results is doubled): a loadout week's hero,
# else a hero of Rare or above, in turn by the week
static func featured(w: int = -1) -> String:
	var th := theme(w)
	if th.has("loadout") and Heroes.ROSTER.has(String(th.loadout.get("hero", ""))):
		return String(th.loadout.hero)
	var pool: Array = Beacons.wantable()
	return String(pool[posmod(week() if w < 0 else w, pool.size())]) if not pool.is_empty() else ""

# how much tougher the bugs of a loadout week are: the theme's own "hp" (each kit is tuned by itself,
# REVIEW-modes-jobs.md), else ANOMALY_HP; the balance simulator can override it (SIM_ANOMALY)
# The given kit grows faster than the bugs do (it is a whole hero, weapon and base at the level of the
# stage, where a player's own kit lags behind), so the toughness RISES with the stage the week is fought
# on: "hp" = points [stage, toughness] measured with the test player (REVIEW-modes-jobs.md). Glass Arsenal dips
# at stages 22-30: Ember fights the Magma family there, which resists fire.
static func anomaly_hp(th: Dictionary = {}, stage_n: int = 14) -> float:
	var e := OS.get_environment("SIM_ANOMALY")
	if e != "":
		return float(e)
	if th.is_empty():
		th = theme()
	if not th.has("loadout"):
		return 1.0
	if not th.loadout.has("hp"):
		return ANOMALY_HP
	var pts: Array = th.loadout.hp   # [[stage, toughness], ...] rising by stage: straight lines between, flat outside
	if stage_n <= int(pts[0][0]):
		return float(pts[0][1])
	for i in range(1, pts.size()):
		if stage_n <= int(pts[i][0]):
			return lerpf(float(pts[i - 1][1]), float(pts[i][1]), float(stage_n - int(pts[i - 1][0])) / float(int(pts[i][0]) - int(pts[i - 1][0])))
	return float(pts[-1][1])

static func week() -> int:
	return int(Time.get_unix_time_from_system() / float(WEEK_S))

# a save key "event_theme_test" (a theme id) forces that theme for testing; it is picked up
# whenever a save passes through open / stage / state, which every user of theme() does first
static var forced := ""

static func _sync(save: Dictionary) -> void:
	forced = String(save.get("event_theme_test", ""))

static func theme(w: int = -1) -> Dictionary:
	if w < 0:
		for th in THEMES:
			if forced != "" and String(th.id) == forced:
				return th
		w = week()
	return THEMES[w % THEMES.size()]

static func ends_in_s() -> int:
	return (week() + 1) * WEEK_S - int(Time.get_unix_time_from_system())

static func open(save: Dictionary) -> bool:
	_sync(save)
	return DevTools.on or int(save.get("stage_unlocked", 1)) > EVENT_FROM or Unlocks.kept(save, "event")   # (a save that had it keeps it)

static func stage(save: Dictionary) -> int:
	_sync(save)
	return Promotion.daily_stage(save)

# this week's points and rewards taken (a save from another week starts fresh)
static func state(save: Dictionary) -> Dictionary:
	_sync(save)
	var e = save.get("event", {})
	# only an OLDER saved week is stale (night round 4): a phone clock set back must neither hand out a fresh
	# track to fill again nor wipe this week's points; a week saved ahead of the clock is kept as it is
	if typeof(e) != TYPE_DICTIONARY or int(e.get("week", -1)) < week():
		return {"week": week(), "points": 0, "claimed": 0}
	return {"week": maxi(int(e.get("week", -1)), week()), "points": maxi(int(e.get("points", 0)), 0), "claimed": clampi(int(e.get("claimed", 0)), 0, TRACK.size())}

# the points a fight pays: a win, +5 with the hull above half, +5 with the hero (nearly) untouched (Promotion.untouched: under a tenth of his health lost; `hp_share` = lost / full); 5 for a loss
static func points_for(won: bool, hull_share: float, hp_share: float) -> int:
	if not won:
		return 5
	return EVENT_WIN + (5 if hull_share >= 0.5 else 0) + (5 if Promotion.untouched(hp_share) else 0)

static func add_points(save: Dictionary, n: int) -> void:
	var st := state(save)
	st.points = int(st.points) + maxi(n, 0)
	save["event_tokens"] = int(save.get("event_tokens", 0)) + maxi(n, 0)   # a token a point, for the Event store
	save["event"] = st

# how many track steps the points have reached
static func reached(save: Dictionary) -> int:
	var st := state(save)
	var n := 0
	for t in TRACK:
		if int(st.points) >= int(t.points):
			n += 1
	return n

# the next reward still to be taken on the track ({} = every one is taken): {"points", "reward"}
static func next_step(save: Dictionary) -> Dictionary:
	var c := int(state(save).claimed)
	return {"points": int(TRACK[c].points), "reward": track_reward(c)} if c < TRACK.size() else {}

static func claimable(save: Dictionary) -> bool:
	return int(state(save).claimed) < reached(save)

# A WEEK THAT ENDED (night round 4): the track steps it reached but nobody claimed were lost when the week
# turned over. Hub calls this on opening Home: it pays them and starts the new week. Returns what it paid.
static func settle_week(save: Dictionary) -> Dictionary:
	var e = save.get("event", {})
	if typeof(e) != TYPE_DICTIONARY or int(e.get("week", -1)) < 0 or int(e.get("week", -1)) >= week():
		return {}
	var pts := maxi(int(e.get("points", 0)), 0)
	var out := {}
	for i in range(clampi(int(e.get("claimed", 0)), 0, TRACK.size()), TRACK.size()):
		if pts < int(TRACK[i].points):
			break
		var r: Dictionary = track_reward(i, int(e.get("week", -1)))
		for k in r:
			out[k] = int(out.get(k, 0)) + int(r[k])
	save["event"] = {"week": week(), "points": 0, "claimed": 0}
	if not out.is_empty():
		Progress.grant(save, out)
	return out

# take the next reward on the track; returns it ({} = nothing to take)
static func claim_next(save: Dictionary) -> Dictionary:
	if not claimable(save):
		return {}
	var st := state(save)
	var reward: Dictionary = track_reward(int(st.claimed))
	st.claimed = int(st.claimed) + 1
	save["event"] = st
	Progress.grant(save, reward)
	return reward

# ------------------------------------------------------------------ THE ANOMALY (a fixed-loadout week)
# A theme with a "loadout" {hero, weapon_class, base [four buildings]} is fought by EVERYONE with
# that same kit: a test of play and card choices, not of how levelled you are. The kit grows with
# the stage the event is fought on (your best cleared stage), so it is a fair fight at any point.
const KIT_LEVEL_PLUS := -3     # hero level = the stage + this, 8..60 (lean on purpose: the kit should make it a fight)
const KIT_ALL_SLOTS := 19      # a "stage_unlocked" at which all four base slots are open

static func has_loadout(th: Dictionary = {}) -> bool:
	if th.is_empty():
		th = theme()
	return th.has("loadout")

# the kit in numbers for a stage: {hero, hero_level, star, weapon_class, weapon_level, base, base_level}
# ({} for a week without one)
static func loadout(stage_n: int, th: Dictionary = {}) -> Dictionary:
	if th.is_empty():
		th = theme()
	if not th.has("loadout"):
		return {}
	var lo: Dictionary = th.loadout
	var hid := String(lo.hero)
	var lv := clampi(stage_n + KIT_LEVEL_PLUS, 8, 60)
	var star := clampi(int(ceil(lv / 10.0)), Heroes.arrive_star(hid), Gates.MAX_STAR)   # the step that allows that level
	var wcap := int(Arsenal.CAPS[clampi(star, 1, Arsenal.CAPS.size()) - 1])
	return {"hero": hid, "hero_level": lv, "star": star, "weapon_class": String(lo.weapon_class),
		"weapon_level": clampi(stage_n / 3 + 2, 3, mini(wcap, GearData.MAX_LEVEL)), "base": Array(lo.base).duplicate(),
		"base_level": clampi(stage_n / 8 + 1, 1, Base.MAX_LEVEL)}

# THE SAVE THE FIGHT READS ITS KIT FROM: a deep COPY of the real save with the loadout written in.
# It is only ever READ (battle._start_stage); it must never be written back. Everything of the
# player's own that would make two players differ is set aside in the copy: his hero, weapon, base,
# wingmate, ability upgrades, mastery and chips of that weapon, hero chips, talents, research, rank bonus, drone.
# A week without a loadout returns the save itself, untouched.
static func kit_save(real: Dictionary, stage_n: int) -> Dictionary:
	_sync(real)
	var k := loadout(stage_n)
	if k.is_empty():
		return real
	var d := real.duplicate(true)
	var hid := String(k.hero)
	var cls := String(k.weapon_class)
	var h := Heroes.read(d)
	if not h.owned.has(hid):
		h.owned.append(hid)
	h.selected = hid
	h.levels[hid] = int(k.hero_level)
	h.tiers[hid] = maxi(int(k.star) - Heroes.arrive_star(hid) + 1, 1)
	h.def[hid] = 1
	h.ability[hid] = 0
	h["wing"] = ""
	d["hero"] = Heroes.write(h)
	var a := Arsenal.read(d)
	a[hid] = {"equipped": cls, "owned": [cls], "levels": {cls: int(k.weapon_level)}}
	Arsenal.write(d, a)
	var levels := {}
	for id in k.base:
		levels[String(id)] = int(k.base_level)
	d["base"] = {"slots": Array(k.base).duplicate(), "levels": levels}
	d["stage_unlocked"] = maxi(int(d.get("stage_unlocked", 1)), KIT_ALL_SLOTS)
	var key := Arsenal.key(hid, cls)
	if d.get("mastery") is Dictionary:
		d.mastery.erase(key)
	if d.get("chips") is Dictionary and d.chips.get("fit") is Dictionary:
		d.chips.fit.erase(key)   # the weapon wears its own chips (Chips.defaults)
	d.erase("hero_chips")   # the hero wears the default perks only (HeroChips.defaults: Keen Eye), none bought
	d["talents"] = 0
	d.erase("talent_tracks")   # the star chart's four tracks (Talents reads them before the total)
	d.erase("research")
	d.erase("research_tree")   # (the Research Tree, 2026-12-04: a fair event kit has no lab either)
	d["promotion"] = 0
	d.erase("drone")
	d.erase("special_test")
	return d

# "3d 4h" / "5h 12m"
static func left_text() -> String:
	var s := ends_in_s()
	if s >= 86400:
		return "%dd %dh" % [s / 86400, (s % 86400) / 3600]
	return "%dh %02dm" % [s / 3600, (s % 3600) / 60]

# ------------------------------------------------------------------ THE EVENT STORE (Rudy, dev265)
# Every event point also pays one EVENT TOKEN. Tokens are kept from week to week and are spent in
# Store > Event on the items below; each has a limit that comes back with the new week.
# Save "event_tokens": n. Save "event_shop": {"week": n, "bought": {id: times}}.
const SHOP := [
	{"id": "coins",    "name": "3,000 Coins",    "give": {"coins": 3000},     "cost": 25, "limit": 10, "icon": "ic_coin"},
	{"id": "key_u",    "name": "Uncommon Keycard", "give": {"key_u": 1},        "cost": 30, "limit": 2,  "icon": "mat_key_u"},
	{"id": "cores",    "name": "2 Void Cores",   "give": {"core": 2},         "cost": 60, "limit": 3,  "icon": "ic_core"},
	{"id": "crystals", "name": "40 Crystals",    "give": {"crystals": 40},    "cost": 70, "limit": 1,  "icon": "ic_crystal"},
	{"id": "shards",   "name": "10 Hero Shards", "give": {"shards_duty": 10}, "cost": 80, "limit": 3,  "icon": "mat_shard"},
	{"id": "key_e",    "name": "Epic Keycard", "give": {"key_e": 1},        "cost": 90, "limit": 1,  "icon": "mat_key_e"},
]

static func tokens(save: Dictionary) -> int:
	return maxi(int(save.get("event_tokens", 0)), 0)

static func shop_bought(save: Dictionary, id: String) -> int:
	var s = save.get("event_shop", {})
	if typeof(s) != TYPE_DICTIONARY or int(s.get("week", -1)) < week():   # "<": a week saved ahead of a clock set back keeps its limits
		return 0
	var b = s.get("bought", {})
	return int(b.get(id, 0)) if typeof(b) == TYPE_DICTIONARY else 0

static func shop_item(id: String) -> Dictionary:
	for it in SHOP:
		if String(it.id) == id:
			return it
	return {}

static func shop_why_not(save: Dictionary, id: String) -> String:
	var it := shop_item(id)
	if it.is_empty():
		return "Not in the event store"
	if not open(save):
		return "Opens after stage %d" % EVENT_FROM
	if shop_bought(save, id) >= int(it.limit):
		return "Back next week"
	if not DevTools.on and tokens(save) < int(it.cost):
		return "%d tokens needed" % int(it.cost)
	return ""

# trade tokens for an item; "" on success
static func shop_buy(save: Dictionary, id: String) -> String:
	var why := shop_why_not(save, id)
	if why != "":
		return why
	var it := shop_item(id)
	if not DevTools.on:
		save["event_tokens"] = tokens(save) - int(it.cost)
	var give: Dictionary = Dictionary(it.give).duplicate()
	if give.has("shards_duty"):
		give["shards"] = {String(Heroes.read(save).selected): int(give.shards_duty)}
		give.erase("shards_duty")
	Progress.grant(save, give)
	var n := shop_bought(save, id) + 1
	var s = save.get("event_shop", {})
	var b: Dictionary = {}
	var sw := week()
	if typeof(s) == TYPE_DICTIONARY and int(s.get("week", -1)) >= week() and typeof(s.get("bought", {})) == TYPE_DICTIONARY:
		b = s.bought
		sw = int(s.get("week", -1))
	b[id] = n
	save["event_shop"] = {"week": sw, "bought": b}
	return ""
