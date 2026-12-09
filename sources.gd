class_name Sources
extends RefCounted
# WHERE TO FIND IT (2026-11-30). One table for every currency, part, material and shard: where a
# player gets it. A player short of something is never left guessing.
#   Sources.show(host, id)        the bottom sheet "Where to find it" (icon, name, how many you have,
#                                 the list of places, a Go button on those with a page to open)
#   Sources.tap(ctrl, id)         makes a chip tappable: a tap opens the sheet for `id` (returns ctrl)
#   Sources.tap_needs(ctrl, needs, coins)  the same for a price: opens the sheet of the first thing short
#   Sources.list(id)              the lines themselves: [{"text": ..., "go": {...}}]
# ids: "coins", "crystals", "power", "pilot_xp", "season_xp", "event_tokens", "shards" (the hero on
# duty) or "shards:<hero id>", and every id of Parts.all_order() (alloy, cell, core, the materials).
#
# THE LINES ARE READ FROM THE GAME'S OWN TABLES AND DROP CODE, never typed twice: a stage drop is found
# by asking Materials.stage_drop for every stage, Patrol by Patrol.per_wave, the recipes by
# Materials.RECIPES, the pods by store.gd KEY_CHESTS, and so on (see _build). Change a drop and the sheet
# follows. Only what happens inside a running fight (bugs dropping parts and coins) is written by hand.
# smoke.gd checks that every id has at least one line.
#
# "go" is where a line's Go button leads: {"tab": a Home nav tab, "meta": {root meta: value}} or
# {"scene": a scene file, "meta": {...}}; empty = no button.

const EXTRA := ["coins", "crystals", "power", "pilot_xp", "season_xp", "event_tokens", "shards"]
const NAMES := {"coins": "Coins", "crystals": "Crystals", "power": Energy.WORD, "pilot_xp": "Pilot XP", "season_xp": "Season XP",
	"event_tokens": "Event tokens", "shards": "Hero shards"}
const ICONS := {"coins": ["ic_coin", "ui_coin"], "crystals": ["ic_crystal", "ui_crystal"], "power": ["ic_energy", "ui_energy"],
	"pilot_xp": ["st_xp", "tab_hero"], "season_xp": ["tab_trophies", "ic_trial"], "event_tokens": ["ic_exchange", "ic_trial"],
	"shards": ["mat_shard", "ic_shard"]}
const TABS := {"NavStore": "res://store.tscn", "NavGear": "res://gear.tscn", "NavModes": "res://modes.tscn", "NavQuests": "res://quests.tscn"}
const GO_CAMPAIGN := {"scene": "res://stage_map.tscn"}
const GO_ELITE := {"scene": "res://stage_map.tscn", "meta": {"campaign_elite": true}}
const GO_MODES := {"tab": "NavModes"}
const GO_PODS := {"tab": "NavStore", "meta": {"store_tab": 0}}
const GO_BEACONS := {"scene": "res://beacon_page.tscn"}   # the Beacon Platform (beacon_page.gd, 2026-12-05: beacons are not a Store item)
const GO_STELLAR := {"scene": "res://beacon_page.tscn", "meta": {"beacon_door": "stellar"}}   # the Platform, at its Stellar door
const GO_OFFERS := {"tab": "NavStore", "meta": {"store_tab": 1}}
const GO_SUPPLIES := {"tab": "NavStore", "meta": {"store_tab": 2}}   # Store > Supplies (store.gd TAB_NAMES, 2026-12-04)
# a Supplies section: the one Supplies page opens scrolled to it (store.gd SUPPLY_KINDS, 2026-12-04)
const GO_SALE := {"tab": "NavStore", "meta": {"store_tab": 2, "supply_kind": "Sale"}}
const GO_COINS := {"tab": "NavStore", "meta": {"store_tab": 2, "supply_kind": "Coins"}}
const GO_EVENT := {"tab": "NavStore", "meta": {"store_tab": 5}}
const GO_QUESTS := {"tab": "NavQuests"}
const GO_WEEK := {"tab": "NavQuests", "meta": {"quests_tab": 0, "quests_daily": "week"}}   # Quests > Daily > Week (the weekly track)
const GO_HERO := {"tab": "NavGear", "meta": {"gear_page": 0}}
const GO_MERGE := {"tab": "NavGear", "meta": {"gear_page": 3, "forge_tab": 0}}   # the Forge tab of the Heroes page (2026-12-04: no page of its own)
const GO_CRAFT := {"tab": "NavGear", "meta": {"gear_page": 3, "forge_tab": 1}}
const GO_SEASON := {"scene": "res://season_page.tscn"}
const PROBES := 60        # how often a stage's drop is rolled to learn what it can pay
const SHEET_MAX_H := 330.0

static var _cache := {}
static var _drops := {}   # "n" / "e" -> [stage -> {id: share of wins that paid it}]

# ------------------------------------------------------------------ ids, names, pictures, what you hold
static func ids() -> Array:
	return EXTRA + Parts.all_order()

static func _hero_of(id: String, save: Dictionary = {}) -> String:
	if id.begins_with("shards:"):
		return id.trim_prefix("shards:")
	return String(Heroes.selected(Heroes.read(save))) if not save.is_empty() else Heroes.DEFAULT

static func _is_shards(id: String) -> bool:
	return id == "shards" or id.begins_with("shards:")

static func known(id: String) -> bool:
	return NAMES.has(id) or Parts.KINDS.has(id) or Materials.KINDS.has(id) or (id.begins_with("shards:") and Heroes.ROSTER.has(id.trim_prefix("shards:")))

static func name_of(id: String, save: Dictionary = {}) -> String:
	if _is_shards(id):
		var hid := _hero_of(id, save)
		return "%s shards" % String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) and (id != "shards" or not save.is_empty()) else "Hero shards"
	if NAMES.has(id):
		return String(NAMES[id])
	return String(Parts.kind(id).name)

static func icon_of(id: String) -> Texture2D:
	if _is_shards(id):
		return UIKit.ic("mat_shard", "ic_shard")
	if ICONS.has(id):
		return UIKit.ic(String(ICONS[id][0]), String(ICONS[id][1]))
	if Materials.is_material(id):
		return Materials.icon(id)
	return Parts.icon(id)

static func have(save: Dictionary, id: String) -> int:
	if _is_shards(id):
		return Heroes.shards(Heroes.read(save), _hero_of(id, save))
	match id:
		"coins", "crystals":
			return int(save.get(id, 0))
		"power":
			return Energy.update(save.duplicate(true))
		"pilot_xp":
			return int(save.get("pilot_xp", 0))
		"season_xp":
			return int(Season.state(save).xp)
		"event_tokens":
			return Events.tokens(save)
	return int(Parts.read(save).get(id, 0))

# ------------------------------------------------------------------ reading rewards
# how many of `id` a reward dict pays ("ess" in a pod or pack = the essence of the planet picked on
# Home: it counts for an essence some planet is weak to; "shards_duty" / "shards" = hero shards)
static func _in(reward: Dictionary, id: String) -> int:
	var n := int(reward.get(id, 0)) if typeof(reward.get(id, 0)) != TYPE_DICTIONARY else 0
	var mb = reward.get("materials", {})
	if typeof(mb) == TYPE_DICTIONARY:
		n += int(mb.get(id, 0))
	if id.begins_with("ess_") and reward.has("ess") and _planets_weak(id.trim_prefix("ess_")).size() > 0:
		n += int(reward.ess)
	if _is_shards(id):
		n += int(reward.get("shards_duty", 0))
		var sh = reward.get("shards", {})
		if typeof(sh) == TYPE_DICTIONARY:
			for k in sh:
				n += int(sh[k])
	if id == "coins" and reward.has("gear"):
		n += 1
	return n

static func _any(rewards: Array, id: String) -> int:
	var best := 0
	for r in rewards:
		if typeof(r) == TYPE_DICTIONARY:
			best = maxi(best, _in(r, id))
	return best

# the planets (their names) whose bugs are weak to `el`
static func _planets_weak(el: String) -> Array:
	var out: Array = []
	for a in mini(Heroes.FAMILIES.size(), StageData.AREAS.size()):
		if String(Heroes.FAMILIES[a].weak) == el:
			out.append(String(StageData.AREAS[a].name))
	return out

static func _planets_of(stages: Array) -> String:
	var names: Array = []
	for s in stages:
		var nm := String(StageData.AREAS[StageData.area_index(int(s))].name)
		if not names.has(nm):
			names.append(nm)
	return " and ".join(names) if names.size() <= 2 else "%d planets" % names.size()

# what stage wins pay, learned by rolling the real drop code
static func _drop_table(elite: bool) -> Array:
	var key := "e" if elite else "n"
	if _drops.has(key):
		return _drops[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261130
	var table: Array = [{}]
	for s in range(1, StageData.MAX_STAGE + 1):
		var sum := {}
		for i in PROBES:
			var d := Materials.stage_drop(s, elite, rng)
			for k in d:
				sum[k] = float(sum.get(k, 0.0)) + 1.0 / PROBES
		table.append(sum)
	_drops[key] = table
	return table

# one line for a stage drop of `id`: "Boss stages (every 5th) on the Hive World", "Stage wins from stage 11, about 1 in 8"
static func _drop_lines(id: String, elite: bool) -> Array:
	var table := _drop_table(elite)
	var sure: Array = []
	var maybe: Array = []
	var rate := 0.0
	for s in range(1, table.size()):
		var p := float(table[s].get(id, 0.0))
		if p >= 0.97:
			sure.append(s)
		elif p > 0.0:
			maybe.append(s)
			rate += p
	var who := "Elite" if elite else "Campaign"
	var go: Dictionary = GO_ELITE if elite else GO_CAMPAIGN
	var out: Array = []
	if not sure.is_empty():
		var bosses := sure.all(func(s): return int(s) % 5 == 0)
		var everywhere := sure.size() >= (StageData.MAX_STAGE / 5 if bosses else StageData.MAX_STAGE)
		var where := "" if everywhere else (" on the %s" % _planets_of(sure) if _planets_of(sure).find("planets") < 0 else " from stage %d" % int(sure[0]))
		out.append({"text": "%s: boss stages%s" % [who, where] if bosses else "%s: every win%s" % [who, where], "go": go})
	if not maybe.is_empty():
		var from := "" if int(maybe[0]) <= 1 else " from stage %d" % int(maybe[0])
		var only := "" if maybe.size() >= StageData.MAX_STAGE / 2 or from != "" else " on the %s" % _planets_of(maybe)
		out.append({"text": "%s: sometimes for a win%s%s" % [who, from, only], "go": go})
	return out

static func _a(word: String) -> String:   # "a Laser", "a Fire"
	return ("an " if "AEIOU".contains(word.substr(0, 1).to_upper()) else "a ") + word

static func _needs_text(needs: Dictionary) -> String:
	var bits: Array = []
	for k in needs:
		bits.append("%d %s" % [int(needs[k]), String(Parts.kind(String(k)).name)])
	return " + ".join(bits)

# ------------------------------------------------------------------ the table
# every place `id` comes from: [{"text", "go"}], the surest and nearest first
static func list(id: String) -> Array:
	if _cache.has(id):
		return _cache[id]
	var out: Array = _build(id) if known(id) else []
	_cache[id] = out
	return out

static func _build(id: String) -> Array:
	var out: Array = []
	var add := func(text: String, go: Dictionary = {}): out.append({"text": text, "go": go})
	var store: GDScript = load("res://store.gd")
	var is_ess := id.begins_with("ess_")
	var el := id.trim_prefix("ess_")
	var shards := _is_shards(id)
	# ---- inside a fight (written by hand: it happens in battle.gd while the fight runs)
	match id:
		"coins":
			add.call("Every fight, win or lose", GO_CAMPAIGN)
			add.call("Salvage after boss and Elite wins", GO_CAMPAIGN)
		"pilot_xp":
			add.call("Every fight, plus a bonus for a first clear", GO_CAMPAIGN)
		"alloy":
			add.call("Every fight", GO_CAMPAIGN)
		"cell":
			add.call("Tough enemies and boss stages", GO_CAMPAIGN)
		"core":
			add.call("Bosses drop it now and then", GO_CAMPAIGN)
		"power":
			add.call("Refills by itself: 1 every %d min" % int(Energy.REGEN_S / 60.0))
			add.call("Top up: %d for %d crystals" % [Energy.REFILL, Energy.REFILL_PRICE])
			add.call("Stages 1 to %d cost none" % Energy.FREE_STAGES, GO_CAMPAIGN)
		"season_xp":
			add.call("Every fight (%d for a win)" % Season.XP_WIN, GO_SEASON)
			add.call("Daily quests", GO_QUESTS)
		"event_tokens":
			add.call("Weekly Event fights", GO_MODES)
	match id:   # RECRUIT BEACONS (beacons.gd; first clears, written here from Beacons.campaign_first / elite_first)
		"beacon":
			add.call("Campaign first clears: %d a planet, %d a mini-boss" % [int(Beacons.campaign_first(10).beacon), int(Beacons.campaign_first(5).beacon)], GO_CAMPAIGN)
			add.call("Elite first clears: mini-boss stages", GO_ELITE)
			if not Fair.paid_random_blocked():   # (the Belgium rule, fair.gd: no crystal open there)
				add.call("Recruit: %d crystals, %d a day" % [Beacons.PRICE_ONE, Beacons.DAY_ONE], GO_BEACONS)
			add.call("Daily Challenge: Sundays (after stage %d)" % Promotion.DAILY_FROM, GO_MODES)
		"beacon_e":
			add.call("Elite first clears: each planet", GO_ELITE)
		"stellar":   # THE STELLAR BEACON (beacons.gd): rare in play, also sold (not in Belgium)
			add.call("Quests: the Week track's last chest", GO_WEEK)
			add.call("Expeditions %s: first clear" % ", ".join(Beacons.STELLAR_EXP.map(func(x): return str(x))), GO_MODES)
			if not Fair.paid_random_blocked():
				add.call("Stellar: %d crystals, %d a day" % [Beacons.PRICE_S_ONE, Beacons.DAY_S_ONE], GO_STELLAR)
		"beacon_l":
			add.call("Campaign: the first clear of stage %d" % StageData.MAX_STAGE, GO_CAMPAIGN)
			add.call("Weekly Event: the top of the track, every %dth week" % Events.TRACK_LEGEND_EVERY, GO_MODES)
	if shards:
		add.call("Recruit Beacons", GO_BEACONS)
	if shards:
		var hid := _hero_of(id)
		var named := id != "shards" and Heroes.ROSTER.has(hid)
		var planets := _planets_weak(String(Heroes.ROSTER[hid].element)) if named else []
		if named and not planets.is_empty():
			add.call("%s bosses, with this hero" % " and ".join(planets), GO_CAMPAIGN)
			add.call("Elite on the %s, with this hero" % " and ".join(planets), GO_ELITE)
		else:
			add.call("Bosses where his element is strong", GO_CAMPAIGN)
			add.call("Elite on that planet", GO_ELITE)
		add.call("Hero quests", {"tab": "NavQuests", "meta": {"quests_tab": 1, "quests_sub": 0, "quests_hero": hid}})
		add.call("Hero contracts", {"tab": "NavQuests", "meta": {"quests_tab": 1}})
		add.call("His element's trial", GO_MODES)
		var src: Dictionary = Materials.recipe(Materials.SHARDS)
		if not src.is_empty():
			add.call("Forge: %d from %s" % [int(src.makes[Materials.SHARDS]), _needs_text(src.needs)], GO_CRAFT)
	# ---- stage wins, Elite, Patrol: asked from the drop code
	var other := 5 if String(Heroes.family(5).weak) != el else 15   # a boss stage on a planet NOT weak to it: only the hero-on-duty rule can pay it there
	if is_ess and int(Materials.stage_drop(other, false, RandomNumberGenerator.new(), true, el).get(id, 0)) > 0:
		add.call("Boss stages, with %s hero" % _a(Heroes.element_name(el)), GO_CAMPAIGN)
	if Materials.is_material(id):
		out.append_array(_drop_lines(id, false))
		out.append_array(_drop_lines(id, true))
	var pat: Array = []
	for s in range(1, StageData.MAX_STAGE + 1):
		if float(Patrol.per_wave(s).get(id, 0.0)) > 0.0:
			pat.append(s)
	if not pat.is_empty():
		var slow := float(Patrol.per_wave(int(pat[-1]))[id]) * Patrol.WAVES_PER_HOUR < 0.25
		if is_ess:
			add.call("Patrol on the %s%s" % [_planets_of(pat), ", slowly" if slow else ""])
		else:
			add.call("Patrol%s%s" % ["" if int(pat[0]) <= 1 else " on stage %d and later" % int(pat[0]), ", slowly" if slow else ""])
	# ---- the Forge: recipes and merges
	for rc in Materials.RECIPES:
		var mk := Materials.makes(rc, el if is_ess else "ion")
		if mk.has(id):
			add.call("Forge: craft from %s + %s coins%s" % [_needs_text(rc.needs), UIKit.num(int(rc.coins)), (", %d a day" % int(rc.daily)) if rc.has("daily") else ""], GO_CRAFT)
	for src in Parts.MERGE:
		if String(Parts.MERGE[src]) == id:
			add.call("Forge: refine %d %s" % [Parts.MERGE_COST, String(Parts.kind(String(src)).name)], GO_MERGE)
	# ---- one-time prizes of the campaign
	if is_ess or shards:
		var first := 0
		for k in Promotion.ETRIAL_STEPS:
			if first == 0 and _in(Promotion.etrial_reward(k, true, el if is_ess else "ion"), id) > 0:
				first = k + 1
		if is_ess and first > 0:
			add.call("The %s trial" % Heroes.element_name(el), GO_MODES)
	var b_first := 0
	for s in range(Bounties.BOUNTY_FROM, StageData.MAX_STAGE + 1):
		if b_first == 0 and _in(Bounties.reward(s), id) > 0:
			b_first = s
	if b_first > 0:
		var b_where := " on the %s" % " and ".join(_planets_weak(el)) if is_ess else ("" if b_first <= Bounties.BOUNTY_FROM else " from stage %d" % b_first)
		add.call("Stage bounties%s" % b_where, GO_CAMPAIGN)
	var chests: Array = []
	for a in StageData.AREAS.size():
		for k in Campaign.STAR_MARKS.size():
			chests.append(Campaign.chest_reward(a, k))
	if _any(chests, id) > 0:
		add.call("Campaign star chests: %s stars on a planet" % " / ".join(Campaign.STAR_MARKS.map(func(m): return str(m))), GO_CAMPAIGN)
	# ---- the modes
	if _in(Promotion.daily_reward({"stage_unlocked": 20}, Promotion.HERO_WEEKDAY + 1), id) > 0:   # (a day that is not the hero line's)
		add.call("Daily Challenge: once a day (after stage %d)" % Promotion.DAILY_FROM, GO_MODES)
	else:
		for wd in Promotion.LINE_DAYS:   # a part line's weekday (Mon weapon, Tue drone, Wed base, Thu hero)
			if _in(Promotion.daily_reward({"stage_unlocked": 30}, int(wd)), id) > 0:
				add.call("Daily Challenge: %s (after stage %d)" % [String(Promotion.LINE_DAY_NAMES[Promotion.LINE_DAYS[wd]]), Promotion.DAILY_FROM], GO_MODES)
				break
	var ev: Array = []
	for t in Events.TRACK:
		ev.append(t.reward)
	if _any(ev, id) > 0:
		add.call("Weekly Event: the points track (after stage %d)" % Events.EVENT_FROM, GO_MODES)
	for it in Events.SHOP:
		if _in(it.give, id) > 0:
			add.call("Event store: %s for %d tokens, %d a week" % [String(it.name), int(it.cost), int(it.limit)], GO_EVENT)
	var runs: Array = [Runs.PRIZE_LATE]
	for n in range(1, Runs.PRIZE_CRYSTALS.size() + 1):
		runs.append(Runs.prize(n))
	if _any(runs, id) > 0:
		var r_first := 0
		for n in range(1, Runs.PRIZE_CRYSTALS.size() + 1):
			if r_first == 0 and _in(Runs.prize(n), id) > 0:
				r_first = n
		add.call("Expedition wins%s" % ("" if r_first <= 1 else ", from Expedition %d" % r_first), GO_MODES)
	# (a Horde run itself pays no Keycard: battle.gd takes key_u out of its drop, 2026-12-02)
	var h_run: Dictionary = Materials.horde_drop(20).duplicate()
	h_run.erase("key_u")
	var h_miles: Array = []
	for m in range(Horde.MILE, 41, Horde.MILE):
		h_miles.append(Horde.mile_reward(m))
	var h_mile: bool = _any(h_miles, id) > 0
	var h_wave: bool = _in(h_run, id) > 0
	if h_mile or h_wave:
		var h_text: String = ("every %d waves reached the first time" % Horde.MILE) if h_mile else ""
		if h_wave:
			h_text += (", and " if h_mile else "") + "for every 10 waves survived"
		add.call("Horde: " + h_text, GO_MODES)
	var rush: Array = []
	for m in range(BossRush.MILE, 49, BossRush.MILE):
		rush.append(BossRush.mile_reward(m))
	if _any(rush, id) > 0:
		add.call("Boss Rush milestones", GO_MODES)
	# ---- the Store: pods, free things, deals
	var pods: Array = []
	for t in store.CHEST_ORDER:
		var c: Dictionary = store.KEY_CHESTS[t]
		var pool: Array = [c.get("pity_reward", {})] + Array(c.get("extras", []))
		if c.has("beacon_roll"):
			pool.append(c.beacon_roll[1])
		for rr in c.rolls:
			pool.append(rr[1])
		if _any(pool, id) > 0:
			# how THIS pod opens (2026-12-02: the Epic Pod opens by Epic Keycard only, never crystals)
			var p_how: String = "one free a day, a Keycard or crystals" if bool(c.free) else ("an Epic Keycard" if int(c.crystals) <= 0 else "crystals, or a mystery gift pod")
			if Fair.paid_random_blocked():   # (the Belgium rule, fair.gd: no crystal open of a pod there)
				p_how = "one free a day or a Keycard" if bool(c.free) else ("an Epic Keycard" if int(c.crystals) <= 0 else "a mystery gift pod")
			pods.append("%s: %s" % [String(c.name), p_how])
	var pod_where := (" (with the %s picked on Home)" % String(_planets_weak(el)[0])) if is_ess and not pods.is_empty() else ""
	for pl in pods:   # one line a pod, so each says how IT opens
		add.call(String(pl) + pod_where, GO_PODS)
	if _any(Progress.ATTEND, id) > 0:
		add.call("The daily gift: a seven-day round in the Store", GO_PODS)
	if _in(Monthly.KEYS_REWARD, id) > 0 or shards:   # (never which day pays what: the pods are a surprise, giftsfix)
		add.call("Mystery pods of the daily gifts (Store)", GO_PODS)
	for p in store.PACKS_FREE:
		if _in(p.free, id) > 0:
			if String(p.id) == "daily":   # (the Daily Pack and the spin are under Supplies > Today: LONGEVITY-MAP.md item 7)
				add.call("%s: free in Store, Supplies" % String(p.name), GO_SALE)
			else:
				add.call("%s: free in Store, Offers" % String(p.name), GO_OFFERS)
	var spin: Array = []
	for sg in Spin.SEGMENTS:
		spin.append(sg.reward)
	if _any(spin, id) > 0:
		add.call("Daily Spin: one free spin a day (after stage %d)" % Spin.SPIN_FROM, GO_SALE)
	var deal_cur: Array = []
	for dl in Deals.POOL:
		if _in(dl.give, id) > 0 and not deal_cur.has(String(dl.cur)):
			deal_cur.append(String(dl.cur))
	if not deal_cur.is_empty():
		add.call("Store, Supplies: the daily sale, some days", GO_SALE)
	var offers: Array = []
	for k in range(1, StageData.MAX_STAGE / StageOffers.EVERY + 1):
		offers.append(StageOffers.offer(k * StageOffers.EVERY).reward)
	if StageOffers.on() and _any(offers, id) > 0:   # (real money only: not a source while it is not on sale)
		add.call("Stage offers (real money)", GO_OFFERS)
	var sold := false
	for o in store.OFFERS:
		if o.has("reward") and _in(o.reward, id) > 0 and id == "coins":
			sold = true
	if sold:
		add.call("Store, Supplies: coin packs for crystals", GO_COINS)
		sold = false
	var sub := ""   # the Supplies section that sells it, by name (store.gd SUPPLY_KINDS: the page scrolls to it)
	for gi in 2:   # (the old Keycards group is gone: no keycard is sold)
		var group: Array = [store.PART_DEALS, store.SPECIALTY][gi]
		for it in group:
			if String(it.kind) == id or (String(it.kind) == "ess" and is_ess and not _planets_weak(el).is_empty()):
				sold = true
				if sub == "":
					sub = ["Parts", "Special"][gi]
	if sold:
		var go_sub: Dictionary = GO_SUPPLIES.duplicate(true)
		if sub != "":
			go_sub.meta["supply_kind"] = sub
		add.call("Store, Supplies: %d crystals each%s" % [int(Parts.kind(id).crystals), " (with the %s picked on Home)" % String(_planets_weak(el)[0]) if is_ess else ""], go_sub)
	# ---- quests, the season, the rest
	var season_free: Array = []
	var season_prem: Array = []
	for t in range(1, Season.TIERS + 1):
		season_free.append(Season.reward(t, false))
		season_prem.append(Season.reward(t, true))
	if _any(season_free, id) > 0:
		add.call("Season pass: the free row (after stage %d)" % Season.SEASON_FROM, GO_SEASON)
	elif _any(season_prem, id) > 0:
		add.call("Season pass: the premium row", GO_SEASON)
	var quests: Array = [Progress.DAILY_ALL_BONUS]
	for m in Progress.DAILY_POOL + Progress.CAREER:
		quests.append(m.reward)
	for m in Progress.REPEAT:
		quests.append(Progress.repeat_reward(m, 3))
	if _any(quests, id) > 0:
		add.call("Quests: daily and career", GO_QUESTS)
	var week: Array = []   # the weekly track (Progress.WEEKLY, its ladder): its own line, to Daily > Week (review of item 7)
	for m in Progress.weekly_defs():
		week.append(m.reward)
	for st in Progress.WEEKLY_LADDER:
		week.append(st.reward)
	if _any(week, id) > 0:
		add.call("Quests > Daily > Week: the week's goals (after stage %d)" % (Progress.WEEKLY_FROM - 1), GO_WEEK)
	if _any(Progress.TROPHY_REWARD, id) > 0:
		add.call("Milestones and the Collection book (Quests)", GO_QUESTS)
	if _in(Welcome.GIFT_DAY, id) > 0:
		add.call("The welcome-back gift after a day away")
	if id == Skins.SHARD:   # LOOK SHARDS (skins.gd): hero quests' top steps (HeroQuests.STEPS, read here)
		var hq := 0
		for s in HeroQuests.STEPS:
			hq += int((s.reward as Dictionary).get(id, 0))
		if hq > 0:
			add.call("Hero quests: the top steps (%d a hero)" % hq, {"tab": "NavQuests", "meta": {"quests_tab": 1}})
	if Parts.KINDS.has(id) or (Materials.is_material(id) and not id.begins_with("key_") and not Beacons.KINDS.has(id) and id != Skins.SHARD):
		add.call("Short in a weapon or drone level? Crystals can stand in: %d each" % int(Parts.kind(id).crystals))
	return out

# ------------------------------------------------------------------ the sheet
# the bottom sheet "Where to find it" for `id`, on `host` (a page; the sheet covers it)
static func show(host: Control, id: String) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or not known(id):
		return
	var old := host.get_node_or_null("SourcesSheet")
	if old != null:
		old.name = "SourcesSheetOld"
		old.queue_free()
	var save := Progress.read()
	var lines := _lines_for(id, save)
	# (menu pass 2026-12-02: the house sheet frame, UIKit.sheet_frame, as every pop-up: lit surface, handle,
	# the dim with its own screen copy, a body that scrolls on a short phone; Back closes it through the dim)
	var fr := UIKit.sheet_frame(host)
	var layer: Control = fr.layer
	layer.name = "SourcesSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 12)
	var top := HBoxContainer.new()
	var tl := UIKit.label("WHERE TO FIND IT", 12, UIKit.SOFT)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tl)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(x)   # Close pinned at the foot, as on every house sheet
	v.add_child(top)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var pic := TextureRect.new()
	pic.texture = icon_of(id)
	pic.custom_minimum_size = Vector2(52, 52)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(pic)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 0)
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var nm := UIKit.title(name_of(id, save), 22, UIKit.TEXT)
	nm.clip_text = true
	hv.add_child(nm)
	hv.add_child(UIKit.label("You have %s" % UIKit.num(have(save, id)), 13, UIKit.CYAN))
	head.add_child(hv)
	v.add_child(head)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for ln in lines:
		rows.add_child(_row(host, layer, ln))
	if lines.is_empty():
		rows.add_child(UIKit.label("Nothing gives this yet.", 13, UIKit.SOFT))
	v.add_child(rows)   # straight into the sheet's body: the house sheet already scrolls when taller than the screen (no scroller in a scroller)

# the lines of `id` for THIS player: shards of the hero on duty read with his name and planets
static func _lines_for(id: String, save: Dictionary) -> Array:
	return list("shards:" + _hero_of(id, save) if id == "shards" else id)

static func _row(host: Control, layer: Control, ln: Dictionary) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 14, Vector2(12, 7)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var t := UIKit.label(String(ln.text), 13, UIKit.TEXT)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.custom_minimum_size = Vector2(0, 34)
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(t)
	var go: Dictionary = ln.get("go", {})
	if not go.is_empty():
		var b := UIKit.teal_button("Go", 13)
		b.custom_minimum_size = Vector2(58, 34)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func():
			UIKit.close_sheet(layer)
			_go(host, go))
		h.add_child(b)
	p.add_child(h)
	return p

# open the place a line points at: a Home nav tab (through Home when the page sits inside it) or a scene
static func _go(host: Control, go: Dictionary) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	var root := host.get_tree().root
	var metas: Dictionary = go.get("meta", {})
	for k in metas:
		root.set_meta(String(k), metas[k])
	if go.has("scene"):
		UIKit.go(host, String(go.scene))
		return
	var tab := String(go.get("tab", ""))
	if not TABS.has(tab):
		return
	var n: Node = host
	while n != null:
		if n.has_method("_on_nav_tap"):
			n.call("_on_nav_tap", tab, String(TABS[tab]))
			return
		n = n.get_parent()
	UIKit.go(host, String(TABS[tab]))

# ------------------------------------------------------------------ the hooks
# the page a control sits on (the sheet is added there)
static func _host_of(ctrl: Control) -> Control:
	var best: Control = ctrl
	var n: Node = ctrl
	while n != null:
		if n is Control:
			best = n
		n = n.get_parent()
	return best

static func _on_tap(ctrl: Control, ev: InputEvent, what: Callable) -> void:
	if not (ev is InputEventMouseButton) or (ev as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	var mb := ev as InputEventMouseButton
	if mb.pressed:
		ctrl.set_meta("src_down", mb.global_position)
		return
	if not ctrl.has_meta("src_down"):
		return
	var moved := (mb.global_position - Vector2(ctrl.get_meta("src_down"))).length()
	ctrl.remove_meta("src_down")
	if moved > 14.0:   # a drag (a scroll), not a tap
		return
	var id := String(what.call())
	if id != "":
		show(_host_of(ctrl), id)

# make `ctrl` (a chip showing a material) open the sheet for `id` when tapped. Returns ctrl.
static func tap(ctrl: Control, id: String) -> Control:
	if ctrl == null or not known(id):
		return ctrl
	if ctrl.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
	ctrl.gui_input.connect(func(ev: InputEvent): _on_tap(ctrl, ev, func(): return id))
	return ctrl

# the first thing of a price the player is short of ("" = he has it all)
static func first_short(save: Dictionary, needs: Dictionary, coins: int = 0) -> String:
	var hold := Parts.read(save)
	for k in needs:
		if int(hold.get(k, 0)) < int(needs[k]) and known(String(k)):
			return String(k)
	return "coins" if int(save.get("coins", 0)) < coins else ""

# make a price button answer a tap WHILE IT IS DISABLED for want of something: the sheet of the first
# thing short opens. An enabled button is left alone (it buys). Returns ctrl.
static func tap_needs(ctrl: Control, needs: Dictionary, coins: int = 0) -> Control:
	if ctrl == null:
		return ctrl
	ctrl.gui_input.connect(func(ev: InputEvent):
		if ctrl is BaseButton and not (ctrl as BaseButton).disabled:
			return
		_on_tap(ctrl, ev, func(): return first_short(Progress.read(), needs, coins)))
	return ctrl
