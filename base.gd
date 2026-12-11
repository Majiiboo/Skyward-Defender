class_name Base
extends RefCounted
# THE BASE YOU BUILD (Rudy, 2026-11-10: "scrap the turrets ... build a new home base ... different
# buildings that give power-ups, choosing four of them ... they have their own level"). It takes the
# turrets' place. The base never shoots: it is purely DEFENSIVE AND SUPPORTIVE. Each building gives
# one kind of help (the base's defence, repair, the hero's health or punch, his ability, the drone,
# warnings, coins), has its own level, and stands on one of the four slots, so which four you field
# is the decision. Slots open with the campaign (SLOT_OPENS_AFTER).
# Save "base": {"slots": [id x4], "levels": {id: n}}; a building you own has a level >= 1.
# Turret art is NOT used (Rudy: scrap it); a building shows an icon until the new base is painted.
# The first time a save meets the base, what was spent on turrets comes back as coins (migrate).

const SLOTS := 4
const MAX_LEVEL := 10
# "from" = the stage that must be cleared before it can be built; "cost" = coins to build it;
# "per" = what one level gives; "text" = the line shown, with %s for the number at that level
const BUILDINGS := {
	# (the first three: "from" / "cost" here are an OLDER save's. A save of the new first minutes: from_of / cost_of)
	"shield_gen": {"name": "Shield Generator", "icon": "st_def", "col": Color(0.31, 0.88, 1.0), "from": 5, "cost": 0,
		"stat": "shield", "per": 0.08, "text": "Base shield +%d%%", "kind": "Defence"},
	"repair_bay": {"name": "Repair Bay", "icon": "ic_cell", "col": Color(0.44, 0.94, 0.72), "from": 5, "cost": 800,
		"stat": "repair", "per": 0.015, "text": "Mends %s%% of the shield and hull after every wave", "kind": "Repair"},
	"armory":     {"name": "Armory", "icon": "st_atk", "col": Color(1.0, 0.6, 0.3), "from": 8, "cost": 1500,
		"stat": "damage", "per": 0.03, "text": "Hero damage +%d%%", "kind": "Attack"},
	"medbay":     {"name": "Med Bay", "icon": "st_hp", "col": Color(1.0, 0.45, 0.5), "from": 10, "cost": 2000,
		"stat": "hp", "per": 0.05, "text": "Hero health +%d%%, and he heals a little after every wave", "kind": "Hero"},
	"plating":    {"name": "Hull Plating", "icon": "ic_base", "col": Color(0.75, 0.8, 0.9), "from": 12, "cost": 2500,
		"stat": "hull", "per": 0.08, "text": "Base hull +%d%%, hits on the base hurt less", "kind": "Defence"},
	"hangar":     {"name": "Hangar", "icon": "tab_drone", "col": Color(0.71, 0.55, 1.0), "from": 14, "cost": 3000,
		"stat": "drone", "per": 0.10, "text": "Drone damage +%d%%", "kind": "Helpers"},
	"reactor":    {"name": "Reactor", "icon": "ic_energy", "col": Color(1.0, 0.85, 0.4), "from": 16, "cost": 4000,
		"stat": "ability", "per": 0.04, "text": "The hero's ability charges %d%% faster", "kind": "Ability"},
	"radar":      {"name": "Radar", "icon": "st_aim", "col": Color(0.5, 1.0, 0.78), "from": 20, "cost": 5000,
		"stat": "warn", "per": 0.08, "text": "Runner lanes and hazards warn %d%% earlier", "kind": "Warning"},
	"refinery":   {"name": "Refinery", "icon": "ic_coin", "col": Color(1.0, 0.78, 0.27), "from": 25, "cost": 6000,
		"stat": "coins", "per": 0.04, "text": "Coins from fights +%d%%", "kind": "Economy"},
}
const ORDER := ["shield_gen", "repair_bay", "armory", "medbay", "plating", "hangar", "reactor", "radar", "refinery"]

static func read(save: Dictionary) -> Dictionary:
	var b = save.get("base", null)
	if typeof(b) != TYPE_DICTIONARY:
		# THE FIRST MINUTES (10 Dec, first_minutes.gd): a NEW save starts with no building (it chooses its first one after
		# stage 1); an older save that never wrote its base keeps the Shield Generator every base started with
		if FM.is_new(save):
			return {"slots": ["", "", "", ""], "levels": {}}
		return {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 1}}
	var out := {"slots": ["", "", "", ""], "levels": {}}
	var lv = b.get("levels", {})
	if typeof(lv) == TYPE_DICTIONARY:
		for id in lv:
			if BUILDINGS.has(id):
				out.levels[id] = clampi(int(lv[id]), 1, MAX_LEVEL)
	var sl = b.get("slots", [])
	if typeof(sl) == TYPE_ARRAY:
		for i in mini(sl.size(), SLOTS):
			var id := String(sl[i])
			if out.levels.has(id) and not out.slots.has(id):
				out.slots[i] = id
	return out

static func write(b: Dictionary) -> Dictionary:
	return {"slots": b.slots, "levels": b.levels}

static func owned(b: Dictionary, id: String) -> bool:
	return b.levels.has(id) or DevTools.on

static func level(b: Dictionary, id: String) -> int:
	return clampi(int(b.levels.get(id, 1 if DevTools.on else 0)), 0, MAX_LEVEL)

# Slot i opens once stage SLOT_OPENS_AFTER[i] is cleared (Rudy 2026-11-18: closer together than the old
# turret mounts at 5 / 15 / 25 / 40; the first is open from the start).
const SLOT_OPENS_AFTER := [0, 5, 10, 18]

static func slot_open(i: int, stage_unlocked: int) -> bool:
	return stage_unlocked > int(SLOT_OPENS_AFTER[i]) or DevTools.on

# WHEN A BUILDING OPENS AND WHAT IT COSTS, FOR THIS SAVE (10 Dec, DESIGN-DECISIONS.md 10.b). The table above holds the
# numbers of an OLDER save (every base started with the Shield Generator). A save of the new first minutes (FM.is_new)
# CHOOSES its first building among FM.TRIO after stage 1, free; the two it did not choose open after stages 5 and 8
# (FM.BACK_STAGE), in ORDER order, for 800 and 1,500 coins (FM.BACK_COST: the prices the second and third building
# always had, so the whole base costs what it did). Med Bay and everything after it: the table, for everyone.
static func from_of(save: Dictionary, id: String) -> int:
	if FM.TRIO.has(id) and FM.is_new(save):
		var p := FM.picked(save)
		if p == "" or p == id:
			return FM.OPEN_AFTER
		return int(FM.BACK_STAGE[FM.others(save).find(id)])
	return int(BUILDINGS[id].from)

static func cost_of(save: Dictionary, id: String) -> int:
	if FM.TRIO.has(id) and FM.is_new(save):
		var p := FM.picked(save)
		if p == "" or p == id:
			return 0
		return int(FM.BACK_COST[FM.others(save).find(id)])
	return int(BUILDINGS[id].cost)

static func can_build(save: Dictionary, id: String) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) > from_of(save, id)

# (the table's own price, an older save's. Menus and the build itself ask cost_of)
static func build_cost(id: String) -> int:
	return int(BUILDINGS[id].cost)

# coins for the next level (level 1 -> 2 costs level_cost(1))
# (2026-12-01, REVIEW-economy.md: LEVEL_CUBE x level cubed on top; was 150 x lv x (lv + 1) / 2 + 100 alone,
# a building to Lv.10 for 25,650 coins. The first levels barely move.)
static var LEVEL_CUBE := 20   # (SIM_BLD_CUBE in tools/balance_sim.gd)
static func level_cost(lv: int) -> int:
	return 150 * lv * (lv + 1) / 2 + 100 + LEVEL_CUBE * lv * lv * lv

# the parts of a building level from `lv` to lv + 1 (HERO-PROGRESSION-PLAN.md section 5, build step 3, 2026-12-04;
# first numbers): coins only to Lv.4, then Alloy by the ten, Plasma Cells from Lv.6, Void Cores from Lv.8.
# One building to Lv.10: 410 Alloy, 26 Cells, 3 Cores (was Parts.need: 63 Alloy, 10 Cells, 3 Cores).
const LEVEL_PARTS := {
	4: {"alloy": 10},
	5: {"alloy": 20},
	6: {"alloy": 40, "cell": 2},
	7: {"alloy": 70, "cell": 4},
	8: {"alloy": 110, "cell": 8, "core": 1},
	9: {"alloy": 160, "cell": 12, "core": 2},
}
static func level_parts(lv: int) -> Dictionary:
	return Dictionary(LEVEL_PARTS.get(lv, {})).duplicate()

# what `lv` levels of a building give, as the number its text shows
# LATE LEVELS COUNT MORE (2026-12-02, REVIEW-buildings-2.md): the level price is cubic, so a straight line of
# bonus made the late levels poor buys (base-first lost to weapon-first). Past LATE_FROM every level adds a
# little more than the one before: Lv.1-4 as before, Lv.5 x1.03, Lv.8 x1.3, Lv.10 x1.54 of the old number.
const LATE_FROM := 4
static var LATE_K := 0.15   # (a var so tools/balance_sim.gd SIM_BLD_K can try others)
static func level_weight(lv: int) -> float:
	var over := maxi(lv - LATE_FROM, 0)
	return float(lv) + LATE_K * over * over

# (the Refinery's coins stay a straight line: the income dial is not the base's to move)
const LINEAR := ["refinery", "repair_bay", "radar"]   # (review fix: the Repair Bay mends per wave with no cap, the Radar has no use for more)
static func amount(id: String, lv: int) -> float:
	if LINEAR.has(id):
		return float(BUILDINGS[id].per) * lv
	return float(BUILDINGS[id].per) * level_weight(lv)

# COOLDOWNS FROM LEVELLING (Rudy 2026-12-02; Heroes.CD_*): the Reactor's levels also cut the Core Pulse
# wait, PULSE_PER a level (-20% at Lv.10), on top of its ability line. battle.gd _bld_apply reads it.
const PULSE_PER := {"reactor": 0.02}

static func pulse_cut(id: String, lv: int) -> float:
	return float(PULSE_PER.get(id, 0.0)) * lv

static func text(id: String, lv: int) -> String:
	var a := amount(id, lv) * 100.0
	var t := String(BUILDINGS[id].text)
	return t % (("%.1f" % a) if t.contains("%s") else roundi(a))

# build it (coins); "" on success or why not
static func build(save: Dictionary, b: Dictionary, id: String) -> String:
	if not BUILDINGS.has(id):
		return "No such building"
	if owned(b, id) and not DevTools.on:
		return "Already built"
	if not can_build(save, id):
		return "Clear stage %d first" % from_of(save, id)
	if not DevTools.on:
		var price := cost_of(save, id)
		if int(save.get("coins", 0)) < price:
			return "%s coins needed" % UIKit.num(price)
		save["coins"] = int(save.get("coins", 0)) - price
		if FM.TRIO.has(id) and FM.is_new(save) and FM.picked(save) == "":
			save[FM.PICK] = id   # THE FIRST BUILDING IS CHOSEN: the other two of the trio lock again until stages 5 and 8
	b.levels[id] = maxi(int(b.levels.get(id, 0)), 1)
	return ""

static func why_not_level(save: Dictionary, b: Dictionary, id: String) -> String:
	var lv := level(b, id)
	if lv <= 0:
		return "Build it first"
	if lv >= MAX_LEVEL:
		return "Max level"
	if DevTools.on:
		return ""
	if int(save.get("coins", 0)) < level_cost(lv):
		return "%s coins needed" % UIKit.num(level_cost(lv))
	if not Parts.has_all(Parts.read(save), level_parts(lv)):
		return "Short of %s" % Parts.text(level_parts(lv))
	return ""

static func level_up(save: Dictionary, b: Dictionary, id: String) -> String:
	var why := why_not_level(save, b, id)
	if why != "":
		return why
	var lv := level(b, id)
	if not DevTools.on:
		var paid := Parts.pay(save, level_cost(lv), level_parts(lv), false)
		if paid != "":
			return paid
	b.levels[id] = lv + 1
	return ""

# put a building on a slot (it leaves the slot it was on); "" takes it off
static func place(b: Dictionary, slot: int, id: String) -> void:
	if slot < 0 or slot >= SLOTS:
		return
	if id != "":
		var old: int = b.slots.find(id)
		if old >= 0:
			b.slots[old] = ""
	b.slots[slot] = id

# the bonuses the buildings ON OPEN SLOTS give this fight
static func stats(save: Dictionary) -> Dictionary:
	var st := {"shield": 0.0, "repair": 0.0, "damage": 0.0, "hp": 0.0, "hull": 0.0, "drone": 0.0, "ability": 0.0, "warn": 0.0, "coins": 0.0, "on": []}
	var b := read(save)
	var su := int(save.get("stage_unlocked", 1))
	for i in SLOTS:
		var id := String(b.slots[i])
		if id == "" or not (slot_open(i, su) or DevTools.on):
			continue
		st[String(BUILDINGS[id].stat)] = float(st[String(BUILDINGS[id].stat)]) + amount(id, level(b, id))
		st.on.append(id)
	return st

# the first time a save meets the base: every coin spent on turrets (buying them and their tracks)
# comes back, so nothing put into the old system is lost. Returns the coins refunded (0 = done before).
static func migrate(save: Dictionary) -> int:
	if save.has("base") or bool(save.get("turrets_refunded", false)):
		return 0
	save["turrets_refunded"] = true
	var t := Turrets.read(save)
	var back := 0
	for id in Turrets.TURRETS:
		if not Turrets.owned(t, id):
			continue
		back += int(Dictionary(Turrets.TURRETS[id].get("cost", {})).get("coins", 0))
		var tr := Turrets.one_tracks(t.get("tracks", {}), id)
		for k in Turrets.TRACKS:
			for l in range(1, int(tr[k])):
				back += Turrets.track_cost(l)
	save["coins"] = int(save.get("coins", 0)) + back
	save["base"] = write(read(save))
	return back

# LEVEL 5 PERKS (2026-11-10): at PERK_LEVEL every building gains one thing that changes a fight,
# not only a bigger number, so a level is worth chasing and "which four" is a sharper choice.
const PERK_LEVEL := 5
const PERKS := {
	"shield_gen": "Emergency shield: once a fight, a broken shield comes back at 30%",
	"repair_bay": "Repairs are doubled while the hull is below half",
	"armory":     "Crit rate +5%",
	"medbay":     "Second wind: once a fight, a blow that would down the hero leaves him standing",
	"plating":    "Runners that get through do half damage",
	"hangar":     "Your gun drone hits 20% harder",
	"reactor":    "Every fight starts with the ability ready",
	"radar":      "A caught runner pays double",
	"refinery":   "2 more Alloy for every stage cleared",
}

static func perk_text(id: String) -> String:
	return String(PERKS.get(id, ""))

static func has_perk(b: Dictionary, id: String) -> bool:
	return level(b, id) >= PERK_LEVEL

# the perks in force this fight: buildings at PERK_LEVEL standing on open slots
static func perks(save: Dictionary) -> Array:
	var out: Array = []
	var b := read(save)
	for id in stats(save).on:
		if has_perk(b, String(id)):
			out.append(String(id))
	return out

# LEVEL 10 EVOLUTIONS (2026-11-18): at EVO_LEVEL a building EVOLVES: a second, bigger milestone after
# the level-5 perk, earned here in the menu (never as a card in the fight). Each is one thing you can
# SEE in a fight, different in kind from the building's numbers and its perk. The names are the ones
# Cards.BEVO carried while buildings were cards. The fight side is battle.gd, block BUILDING EVOLUTIONS.
const EVO_LEVEL := 10
const EVOS := {
	"shield_gen": {"name": "Aegis Dome",     "text": "When the shield breaks it bursts: enemies near the base are stunned 3 s and lose 20% health"},
	"repair_bay": {"name": "Nanoforge",      "text": "A standing shield mends itself: 1% every 4 s after 8 s without a hit"},
	"armory":     {"name": "War Forge",      "text": "Every 12th hero shot is a sure crit"},
	"medbay":     {"name": "Trauma Ward",    "text": "Once a wave, a hero under 30% health gets 15% back"},
	"plating":    {"name": "Bastion Plate",  "text": "The first hit on the base in every wave does nothing"},
	"hangar":     {"name": "Carrier Deck",   "text": "Your gun drone fires 25% faster"},
	"reactor":    {"name": "Overdrive Core", "text": "The Core Pulse stands 2 s longer"},
	"radar":      {"name": "Deep Scan",      "text": "Runners are scanned as they arrive: they come in at half health"},
	"refinery":   {"name": "Mother Lode",    "text": "Every 10th coin you pick up is worth five"},
}

static func evo_name(id: String) -> String:
	return String(Dictionary(EVOS.get(id, {})).get("name", ""))

static func evo_text(id: String) -> String:
	return String(Dictionary(EVOS.get(id, {})).get("text", ""))

# `src` = a save, or the dict Base.read returns (it has "levels")
static func has_evo(src: Dictionary, id: String) -> bool:
	var b: Dictionary = src if src.has("levels") and src.has("slots") else read(src)
	return EVOS.has(id) and b.levels.has(id) and level(b, id) >= EVO_LEVEL

# the evolutions in force this fight: evolved buildings standing on open slots
static func evos(save: Dictionary) -> Array:
	var out: Array = []
	var b := read(save)
	for id in stats(save).on:
		if has_evo(b, String(id)):
			out.append(String(id))
	return out

# THEMES (Rudy 2026-12-02: the seven pair links become named themes). A theme is FOUR buildings.
# Field 2 of them (on open slots) for a small bonus, 3 for a bigger one, all 4 for a big one: then the
# base wears the theme's colour (core light, pod rims, the shield; Luna paints a dressed base later)
# and the Core Pulse becomes the theme's own power (battle.gd _pulse_theme_fire). A building sits in
# one or two themes, so "which four" is also "which theme". Nothing is saved: computed from the slots.
# "at" = what the theme gives with 2 / 3 / 4 fielded, as totals (not added up). Effect keys (battle.gd
# _bld_themes applies them): dr = hits on the base weaker, shield / hull / hp / dmg / drone / coins = +share,
# crit = crit rate, mend = mending after a wave stronger, ult = the hero's ability charges faster,
# pulse = the Core Pulse recharges faster (its wait is cut by this share).
# THE WORD ON SCREEN (Rudy 2026-12-05: "Themes" -> "Sets", not fully sure of the name): every player-facing word for
# these named groups of four comes from SET_WORD (the Base tab's sub-tab, "Fortress set", "A full set ..."). Change
# it here and only here. The code names (THEMES, theme ids, save keys) stay as they are so saves never break.
const SET_WORD := "Set"
const SETS_WORD := SET_WORD + "s"   # (the plural: the sub-tab's name)
static func set_title(th: String) -> String:   # "Fortress set" (not set_name: a script resource has its own set_name)
	return "%s %s" % [theme_name(th), SET_WORD.to_lower()]
const THEMES := {
	"fortress": {"name": "Fortress", "icon": "link_bulwark", "col": Color(0.42, 0.7, 1.0),
		"bld": ["shield_gen", "plating", "repair_bay", "reactor"],
		"at": {2: {"dr": 0.05}, 3: {"dr": 0.10, "shield": 0.10}, 4: {"dr": 0.15, "shield": 0.20, "pulse": 0.20}},
		"pulse": "Bastion Burst", "pulse_short": "Throws every enemy back", "pulse_stats": ["Every enemy on screen shoved back, stunned 2.5 s", "The wall stands 1 s longer"]},
	"war_machine": {"name": "War Machine", "icon": "link_arsenal", "col": Color(1.0, 0.42, 0.25),
		"bld": ["armory", "radar", "reactor", "hangar"],
		"at": {2: {"dmg": 0.05}, 3: {"dmg": 0.08, "ult": 0.10}, 4: {"dmg": 0.12, "ult": 0.15, "drone": 0.25}},
		"pulse": "Missile Barrage", "pulse_short": "Missiles rain on the toughest enemies", "pulse_stats": ["12 missiles", "Each takes 30% of an enemy's health (2% of a boss)"]},
	"lifeline": {"name": "Lifeline", "icon": "link_hospital", "col": Color(0.42, 1.0, 0.6),
		"bld": ["medbay", "repair_bay", "shield_gen", "hangar"],
		"at": {2: {"hp": 0.08}, 3: {"hp": 0.12, "mend": 0.4}, 4: {"hp": 0.15, "mend": 0.5, "pulse": 0.10}},
		"pulse": "Lifeline Surge", "pulse_short": "A wave of healing", "pulse_stats": ["Hero +20% health", "Shield +20%, hull +8%"]},
	"prospector": {"name": "Prospector", "icon": "link_prospector", "col": Color(1.0, 0.8, 0.3),
		"bld": ["refinery", "radar", "armory", "plating"],
		"at": {2: {"coins": 0.06}, 3: {"coins": 0.10, "crit": 0.04}, 4: {"coins": 0.16, "crit": 0.05, "pulse": 0.15}},
		"pulse": "Gold Rush", "pulse_short": "Shakes the coins out of every enemy", "pulse_stats": ["Every enemy on screen loses 25% health", "They drop all their coins at once"]},
	# STARFALL (Rudy 2026-12-02): the theme that brings NOVA BURST, once a power card. Its power clears every
	# bug on screen but waits much longer than any other (battle.gd NOVA_WAIT_K). It opens by itself: the four
	# slots are open from stage 18 and these four buildings are the late ones.
	"starfall": {"name": "Starfall", "icon": "link_capacitor", "col": Color(1.0, 0.9, 0.6),
		"bld": ["reactor", "radar", "refinery", "hangar"],
		"at": {2: {"crit": 0.03}, 3: {"crit": 0.05, "dmg": 0.04}, 4: {"crit": 0.06, "dmg": 0.06}},
		"pulse": "Nova Burst", "pulse_short": "Clears the screen of all enemies", "pulse_stats": ["A boss loses 15% of her health instead"]},
}
const THEME_ORDER := ["fortress", "war_machine", "lifeline", "prospector", "starfall"]
const THEME_FX := ["dr", "shield", "hull", "hp", "dmg", "crit", "drone", "mend", "ult", "pulse", "coins"]
# an effect as icon + words, for the Base tab ("Base hits -5%")
const FX_SHORT := {
	"dr":     {"icon": "st_def",    "what": "Base hits", "sign": "-"},
	"shield": {"icon": "st_def",    "what": "Shield",    "sign": "+"},
	"hull":   {"icon": "ic_base",   "what": "Hull",      "sign": "+"},
	"hp":     {"icon": "st_hp",     "what": "Health",    "sign": "+"},
	"dmg":    {"icon": "st_atk",    "what": "Damage",    "sign": "+"},
	"crit":   {"icon": "st_crit",   "what": "Crit rate", "sign": "+"},
	"drone":  {"icon": "tab_drone", "what": "Drone",     "sign": "+"},
	"mend":   {"icon": "ic_cell",   "what": "Mending",   "sign": "+"},
	"ult":    {"icon": "ic_energy", "what": "Ability wait", "sign": "-"},
	"pulse":  {"icon": "ic_energy", "what": "Pulse wait",   "sign": "-"},
	"coins":  {"icon": "ic_coin",   "what": "Coins",     "sign": "+"},
}

# how many of a theme's four stand in `on`
static func theme_count(th: String, on: Array) -> int:
	var n := 0
	for id in Array(THEMES[th].bld):
		n += 1 if on.has(String(id)) else 0
	return n

# 0, 2, 3 or 4: the step a count reaches (one building alone gives nothing)
static func theme_step(n: int) -> int:
	return n if n >= 2 else 0

# {theme: step} for every theme with 2 or more of its buildings on open slots
static func themes_live(save: Dictionary) -> Dictionary:
	return themes_for(stats(save).on)

static var THEMES_ON := true   # (a what-if switch for tools/balance_sim.gd SIM_THEMES=0: no theme does anything)

static func themes_for(on: Array) -> Dictionary:
	var out := {}
	if not THEMES_ON:
		return out
	for th in THEME_ORDER:
		var st := theme_step(theme_count(String(th), on))
		if st > 0:
			out[String(th)] = st
	return out

# the theme fielded whole ("" = none; four slots hold one whole theme at most)
static func full_theme(save: Dictionary) -> String:
	return full_theme_for(stats(save).on)

static func full_theme_for(on: Array) -> String:
	if not THEMES_ON:
		return ""
	for th in THEME_ORDER:
		if theme_count(String(th), on) >= 4:
			return String(th)
	return ""

# the themes a building belongs to
static func themes_of(id: String) -> Array:
	var out: Array = []
	for th in THEME_ORDER:
		if Array(THEMES[th].bld).has(id):
			out.append(String(th))
	return out

# ==== CORE TAP (LONGEVITY-MAP.md, 2026-12-04): THE THEME BONUS GROWS ON THE CORE ====
# 2 of a theme fielded = a small taste of its power on the core's base layer, 3 = a stronger taste, 4 = the power itself
# (full_theme_for). One theme gives the taste: the most fielded, then THEME_ORDER. battle.gd CORE_THEME_K holds the
# strength of each step; the Core Pulse row on the Base tab's Loadout shows the line.
const TASTE_WORD := {2: "small", 3: "strong"}
static func core_taste_for(on: Array) -> Dictionary:   # {"th": theme, "step": 2 or 3}, {} = none
	if full_theme_for(on) != "":
		return {}
	var live := themes_for(on)
	var best := ""
	var best_n := 0
	for th in THEME_ORDER:
		var n: int = int(live.get(String(th), 0))
		if n >= 2 and n <= 3 and n > best_n:
			best = String(th)
			best_n = n
	return {} if best == "" else {"th": best, "step": best_n}

static func taste_text(t: Dictionary) -> String:   # "+ Bastion Burst, small"
	if t.is_empty():
		return ""
	return "+ %s, %s" % [String(THEMES[String(t.th)].pulse), String(TASTE_WORD.get(int(t.step), ""))]
# ==== END CORE TAP ====

# what the live themes give together, every effect key (0.0 = nothing)
static func theme_bonus(save: Dictionary) -> Dictionary:
	return theme_bonus_for(stats(save).on)

static func theme_bonus_for(on: Array) -> Dictionary:
	var out := {}
	for k in THEME_FX:
		out[k] = 0.0
	var live := themes_for(on)
	for th in live:
		var d: Dictionary = Dictionary(THEMES[th].at).get(int(live[th]), {})
		for k in d:
			out[k] = float(out.get(k, 0.0)) + float(d[k])
	return out

static func theme_name(th: String) -> String:
	return String(Dictionary(THEMES.get(th, {})).get("name", ""))

static func theme_col(th: String) -> Color:
	return Color(Dictionary(THEMES.get(th, {})).get("col", Color(0, 0, 0, 0)))

static func theme_icon(th: String) -> Texture2D:
	return UIKit.ic(String(Dictionary(THEMES.get(th, {})).get("icon", "ic_base")), "ic_base")

# one step's effects as short pieces: [{"icon", "num", "what"}]
static func theme_lines(th: String, step: int) -> Array:
	var out: Array = []
	var d: Dictionary = Dictionary(THEMES[th].at).get(step, {})
	for k in THEME_FX:
		if float(d.get(k, 0.0)) <= 0.0:
			continue
		var fs: Dictionary = FX_SHORT[k]
		out.append({"icon": String(fs.icon), "num": "%s%d%%" % [String(fs.sign), roundi(float(d[k]) * 100.0)], "what": String(fs.what)})
	return out

# THE CORE PULSE IS SHAPED BY SLOT 1 (2026-11-18): the building on the FIRST slot adds one thing to
# the base's own button (battle.gd CORE PULSE), so the order of the slots is a choice too. Each is
# something the building does not already do with its levels, its Lv.5 perk or a link. First guesses,
# not balanced; the numbers live in battle.gd (_pulse_shape).
const PULSE := {
	"shield_gen": {"name": "Long Wall",     "text": "the wall stands 1.5 s longer"},
	"repair_bay": {"name": "Patch-Up",      "text": "it mends 8% of the hull (8% more shield when the hull is whole)"},
	"armory":     {"name": "Loaded",        "text": "the hero's shots hit 25% harder for 5 s"},
	"medbay":     {"name": "Healing",       "text": "the hero gets 12% of his health back"},
	"plating":    {"name": "Ram",           "text": "enemies it catches are shoved 60 px back up"},
	"hangar":     {"name": "Scramble",      "text": "the gun drone fires twice as fast for 6 s"},
	"reactor":    {"name": "Power Surge",   "text": "the hero's ability gains 25% of its charge"},
	"radar":      {"name": "Target Sweep",  "text": "enemies it catches are marked for 6 s: every hit on them crits"},
	"refinery":   {"name": "Shakedown",     "text": "every enemy it catches drops half its coins at once"},
}

const PULSE_FROM := 7   # the Core Pulse opens once this stage is cleared (battle.gd reads it)

static func pulse_open(save: Dictionary) -> bool:
	return int(save.get("stage_unlocked", 1)) > PULSE_FROM or DevTools.on

# the building that shapes the pulse: the one on slot 1 ("" = none)
static func pulse_of(save: Dictionary) -> String:
	var id := String(read(save).slots[0])
	return id if PULSE.has(id) else ""

static func pulse_name(id: String) -> String:
	return String(Dictionary(PULSE.get(id, {})).get("name", ""))

static func pulse_text(id: String) -> String:
	return String(Dictionary(PULSE.get(id, {})).get("text", ""))

# WHAT THE PULSE DOES (2026-12-02, Rudy): a whole theme fielded turns the pulse into the theme's power
# (Base.THEMES "pulse"; Starfall's is NOVA BURST, once a power card); without one, slot 1's building
# shapes it as before.

# what the pulse will be: a theme id (all four fielded), a building id (slot 1), or "" (plain)
static func pulse_power(save: Dictionary) -> String:
	var th := full_theme(save)
	return th if th != "" else pulse_of(save)

# its name and one short line, whatever kind it is
static func power_name(p: String) -> String:
	if THEMES.has(p):
		return String(THEMES[p].pulse)
	return pulse_name(p) if p != "" else PLAIN

# THE CORE PULSE WORDS (phone note 3, 2026-12-04: "what is Core for?"; the Core tab itself went 2026-12-05). One name for the pulse with nothing added
# (an empty pod 1), everywhere; the line under the title; what EVERY pulse does as icon + words; the extra a building
# on pod 1 adds, as "+ Name: what it does".
const PLAIN := "Plain pulse"
const CORE_LINE := "Tap the core: your hero's move fires, the base adds on top"   # (CORE TAP merge 2026-12-04; was "Tap the core in a fight")
const PULSE_SAFE_S := 4       # = battle.gd PULSE_T: the base takes no hits this long
const PULSE_STUN_S := 2       # battle.gd _use_pulse: enemies near the base frozen this long (a boss slowed instead)
const PULSE_HIT_PCT := 15     # battle.gd _use_pulse: and they lose this share of their health
static func pulse_row() -> Array:   # [[icon name, words]]
	return [["st_def", "Base safe %d s" % PULSE_SAFE_S], ["chip_stun", "Stuns nearby %d s" % PULSE_STUN_S],
		["st_atk", "-%d%% health" % PULSE_HIT_PCT]]

static func extra_text(id: String) -> String:   # "+ Patch-Up: mends 8% of the hull"
	if not PULSE_SHORT.has(id):
		return PLAIN
	var s := String(PULSE_SHORT[id])
	return "+ %s: %s" % [pulse_name(id), s.substr(0, 1).to_lower() + s.substr(1)]

static func power_short(p: String) -> String:
	if THEMES.has(p):
		return String(THEMES[p].pulse_short)
	return String(PULSE_SHORT.get(p, PULSE_LINE))

# FLAVOUR + NUMBERS (Rudy 2026-12-02): the power in a few words, and under it what you get
const PULSE_WAIT := 70.0      # = battle.gd PULSE_CD (the menus show it; smoke checks they match)
const NOVA_WAIT := 2.2        # = battle.gd NOVA_WAIT_K: Nova Burst waits this many times as long
const PULSE_WALL := "Base safe for 4 s, enemies near it stunned 2 s"   # battle.gd PULSE_T and _use_pulse
const PULSE_HIT := "Caught enemies lose 15% health, shield +5%"   # battle.gd _use_pulse (a boss is slowed 2.5 s instead of stunned)
static func power_flavour(p: String) -> String:
	if THEMES.has(p):
		return String(THEMES[p].pulse_short)
	return String(PULSE_SHORT.get(p, PLAIN))

static func power_stats(p: String) -> Array:
	if THEMES.has(p):
		return Array(THEMES[p].get("pulse_stats", [])).duplicate()
	var out: Array = [PULSE_WALL, PULSE_HIT]
	if PULSE_SHORT.has(p):
		out.append(String(PULSE_SHORT[p]))
	return out

# a building's picture: Luna's render (base/bld_<id>.png, tools/cut_base2.gd), else its icon.
# THREE LOOKS (SETTLED 7 Dec, "BASE TAB"): a building grows on the milestones the game already has. Tier I at
# Lv.1-4 (a station), Tier II at Lv.5-9 (a facility, with the perk), Tier III at Lv.10 (the named evolution).
# With `lv` the picture of that level's look: base/bld_<id>_t<n>.png once Luna has painted it, else the look
# below it, else today's one picture, so the buildings ship one at a time and an old save sees no change.
# lv 0 (no level known: the Codex, the Next card, a quest) = the first look.
const TIER_FROM := [1, PERK_LEVEL, EVO_LEVEL]   # the level each look starts at
static var _pics := {}

static func tier(lv: int) -> int:
	return 3 if lv >= EVO_LEVEL else (2 if lv >= PERK_LEVEL else 1)

# the level the next look comes at (0 = the last look is reached)
static func next_tier_level(lv: int) -> int:
	var t := tier(maxi(lv, 1))
	return int(TIER_FROM[t]) if t < TIER_FROM.size() else 0

static func tier_path(id: String, n: int) -> String:
	return "res://base/bld_%s_t%d.png" % [id, n]

# Luna has painted look n of this building (her own picture, not a fallback)
static func has_tier_pic(id: String, n: int) -> bool:
	return ResourceLoader.exists(tier_path(id, n))

static func pic(id: String, lv: int = 0) -> Texture2D:
	var t := tier(maxi(lv, 1))
	var key := "%s|%d" % [id, t]
	if not _pics.has(key):
		var tex: Texture2D = null
		for n in range(t, 0, -1):   # this look, else the one below it
			if has_tier_pic(id, n):
				tex = load(tier_path(id, n))
				break
		if tex == null:
			var p := "res://base/bld_%s.png" % id
			tex = load(p) if ResourceLoader.exists(p) else UIKit.ic(String(BUILDINGS[id].icon))
		_pics[key] = tex
	return _pics[key]

# level `lv` brings a different painting from the level before it (a new look to show off)
static func new_look_at(id: String, lv: int) -> bool:
	return lv > 1 and pic(id, lv) != pic(id, lv - 1)

# ------------------------------------------------------------------ SHORT WORDS (base_tab.gd, 2026-11-30)
# Rudy: "easily explained, so you don't have to read a paragraph". One line of about eight words a
# building, and every bonus as an icon + a number. DISPLAY ONLY: nothing above reads these, no rule
# or number changes. The long texts (text / PERKS / EVOS / PULSE) stay for the other pages.
const LINE := {
	"shield_gen": "A stronger shield over the base.",
	"repair_bay": "Mends shield and hull after every wave.",
	"armory":     "Your hero hits harder.",
	"medbay":     "More hero health, heals a little every wave.",
	"plating":    "A thicker hull. Hits on it hurt less.",
	"hangar":     "A stronger drone, and a second one.",
	"reactor":    "The hero's ability charges faster.",
	"radar":      "Earlier warnings for runners and hazards.",
	"refinery":   "More coins from every fight.",
}
# the word beside the number ("Shield +24%")
const STAT_NAME := {"shield": "Shield", "repair": "Repair", "damage": "Damage", "hp": "Health", "hull": "Hull",
	"drone": "Drone", "ability": "Ability", "warn": "Warning", "coins": "Coins"}
const PERK_SHORT := {
	"shield_gen": "A broken shield returns once, at 30%",
	"repair_bay": "Double repairs under half hull",
	"armory":     "Crit rate +5%",
	"medbay":     "Survive one deadly blow a fight",
	"plating":    "Runners that slip through hit half as hard",
	"hangar":     "Gun drone hits 20% harder",
	"reactor":    "Start with the ability ready",
	"radar":      "A caught runner pays double",
	"refinery":   "+2 Alloy for every stage cleared",
}
const EVO_SHORT := {
	"shield_gen": "A breaking shield blasts nearby enemies",
	"repair_bay": "A shield left alone mends itself",
	"armory":     "Every 12th shot is a sure crit",
	"medbay":     "Once a wave: 15% health back when low",
	"plating":    "The first base hit of a wave does nothing",
	"hangar":     "Gun drone fires 25% faster",
	"reactor":    "The Core Pulse lasts 2 s longer",
	"radar":      "Runners arrive at half health",
	"refinery":   "Every 10th coin is worth five",
}
const PULSE_SHORT := {
	"shield_gen": "The wall stands 1.5 s longer",
	"repair_bay": "Mends 8% of the hull",
	"armory":     "Hero shots +25% for 5 s",
	"medbay":     "The hero heals 12%",
	"plating":    "Shoves caught enemies back",
	"hangar":     "Gun drone fires twice as fast, 6 s",
	"reactor":    "Ability gains 25% charge",
	"radar":      "Caught enemies take crits for 6 s",
	"refinery":   "Caught enemies drop half their coins",
}
const PULSE_LINE := "Tap the core for a wall that stops everything."

static func line(id: String) -> String:
	return String(LINE.get(id, ""))

# (w2_base, 10 Dec; AUDIT-au_base.md finding 12) what an UNBUILT building does, in three or four words, under its name on
# the Buildings tab (the full line stays in its sheet). DISPLAY ONLY.
const LINE_TINY := {
	"shield_gen": "Stronger base shield",
	"repair_bay": "Mends after waves",
	"armory":     "Hero hits harder",
	"medbay":     "More hero health",
	"plating":    "Thicker base hull",
	"hangar":     "Stronger drones",
	"reactor":    "Faster hero ability",
	"radar":      "Earlier warnings",
	"refinery":   "More coins a fight",
}
static func line_tiny(id: String) -> String:
	return String(LINE_TINY.get(id, ""))

# (w2_base; PREMIUM-PLAN B5, AUDIT-au_depth.md finding 4) THE COVERAGE PIPS on the Loadout: what the fielded buildings
# cover, as three words Base / Hero / Attack. Read from each building's own job (the measured split of the audit:
# Shield, Repair, Plating guard the base; the Med Bay guards the hero; Armory, Hangar, Reactor, Radar add attack; the
# Refinery covers none). DISPLAY ONLY: nothing in the fight reads it.
const ROLE := {"shield_gen": "base", "repair_bay": "base", "plating": "base", "medbay": "hero",
	"armory": "attack", "hangar": "attack", "reactor": "attack", "radar": "attack"}
const ROLE_ORDER := ["base", "hero", "attack"]
const ROLE_WORD := {"base": "Base", "hero": "Hero", "attack": "Attack"}
static func covers(on: Array) -> Dictionary:   # {role: [building ids fielded that cover it]}
	var out := {"base": [], "hero": [], "attack": []}
	for id in on:
		var r := String(ROLE.get(String(id), ""))
		if r != "":
			(out[r] as Array).append(String(id))
	return out

# what `lv` levels give, as the number alone: "+24%" ("+1.5%" for the Repair Bay)
static func gain(id: String, lv: int) -> String:
	var a := amount(id, lv) * 100.0
	return ("+%.1f%%" % a) if String(BUILDINGS[id].text).contains("%s") else ("+%d%%" % roundi(a))

static func stat_name(id: String) -> String:
	return String(STAT_NAME.get(String(BUILDINGS[id].stat), ""))

static func stat_icon(id: String) -> Texture2D:
	return UIKit.ic(String(BUILDINGS[id].icon))
