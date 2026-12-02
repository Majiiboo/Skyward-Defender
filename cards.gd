class_name Cards
extends RefCounted
# Power cards offered on each run level. A card is one entry here; battle.gd
# applies "effect" to its run stats. Rarity sets draw weight and the frame.
# Four tiers: common 60%, uncommon 28%, epic 10%, legendary 2%.
# Every card has at most 3 levels (dev108); the third pick (the last for a card that stops
# at 2) is its overcharge, and a card at its max is never offered again. Overcharge adds
# a bonus on top. Fusion: two overcharged cards of a pair unlock a fusion card that
# keeps both powers and adds its own (FUSIONS; offered in the middle slot of a pick).

const WEIGHTS := {"common": 60.0, "uncommon": 28.0, "epic": 10.0, "legendary": 2.0}
const FRAME := {"common": "res://cards/frame_common.png", "uncommon": "res://cards/frame_uncommon.png",
	"epic": "res://cards/frame_epic.png", "legendary": "res://cards/frame_legendary.png",
	"fusion": "res://cards/frame_legendary.png"}   # battle.gd uses cards/frame_fusion.png when present
const COLOR := {"common": Color(0.75, 0.78, 0.85), "uncommon": Color(0.2, 0.9, 1.0),
	"epic": Color(0.71, 0.55, 1.0), "legendary": Color(1.0, 0.8, 0.3), "fusion": Color(1.0, 0.45, 0.8)}

const CARDS := {
	# offence
	"rapid_pulse":     {"name": "Rapid Pulse",     "family": "pilot",  "rarity": "common",    "max": 5, "icon": "nav_battle",
		"desc": "Fire rate +10%"},
	"heavy_bolts":     {"name": "Heavy Bolts",     "family": "pilot",  "rarity": "common",    "max": 5, "icon": "nav_battle",
		"desc": "Bolt damage +15%: bigger, hotter bolts"},
	"burst_fire":      {"name": "Burst Fire",      "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "nav_battle",
		"desc": "Fires bursts of 2, then 3, then 4 bolts"},
	"piercing_rounds": {"name": "Piercing Rounds", "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "nav_battle",
		"desc": "Bolts pass through 1 more bug per level"},
	"chain_spark":     {"name": "Chain Spark",     "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "event",
		"desc": "Every 5th bolt sparks to 1 more bug per level"},
	"frost_rounds":    {"name": "Frost Rounds",    "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "event",
		"desc": "Hits slow bugs by 15% (more each level)"},
	"split_shot":      {"name": "Split Shot",      "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_split.png",
		"desc": "Some volleys throw extra shots to the sides"},
	"seeker":          {"name": "Seeker",          "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/st_aim.png",
		"desc": "Your shots curve toward the nearest bug"},
	"drone_barrage":   {"name": "Drone Barrage",   "family": "pilot",  "rarity": "uncommon",  "max": 5, "building": "*drone", "pic": "res://drone/body_scout.png",
		"desc": "The drone hits harder"},
	# FIVE NEW CARDS (Rudy 2026-11-18, from his ideas): a kill meter, a bouncing shot, a bursting kill, and two trade-offs
	"overdrive":       {"name": "Overdrive",       "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_over.png",
		"desc": "Kills fill a meter; when it is full you fire charged shots for a few seconds"},
	"ricochet":        {"name": "Ricochet",        "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_arc.png",
		"desc": "A shot that hits bounces on to the next bug"},
	"shrapnel":        {"name": "Shrapnel",        "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_frag.png",
		"desc": "A bug you kill bursts into shards that hit its neighbours"},
	"hair_trigger":    {"name": "Hair Trigger",    "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_rate.png",
		"desc": "Much faster fire, a little less damage a shot"},
	"heavy_caliber":   {"name": "Heavy Caliber",   "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_atk.png",
		"desc": "Much bigger hits, a little slower fire"},
	# passive, open to everyone: the partner that evolves Piercing Rounds
	"killer_instinct": {"name": "Killer Instinct", "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_crit.png",
		"desc": "Critical hits hit 20% harder"},
	# CLOSE AND FAR (Rudy 2026-12-02): two ways to fight, open to every hero. Point Blank pays for flying right up
	# to the bugs, Far Reach for hanging back along the bottom and shooting up the sky.
	"point_blank":     {"name": "Point Blank",     "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_atk.png",
		"desc": "Bugs close to you take more damage"},
	"far_reach":       {"name": "Far Reach",       "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_aim.png",
		"desc": "Bugs far from you take more damage"},
	# defence
	"aegis":           {"name": "Aegis",           "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "nav_gear",
		"desc": "+30 max HP, healed now, and a shield of light"},
	"reinforced_hull": {"name": "Reinforced Hull", "family": "base",   "rarity": "common",    "max": 5, "icon": "chest",
		"desc": "Base shield +30 and hull +20, repaired now"},
	"shield_recharge": {"name": "Shield Recharge", "family": "base",   "rarity": "uncommon",  "max": 5, "icon": "chest", "from_level": 4,
		"desc": "Shield recharges 1%/s, more per level"},
	"field_medic":     {"name": "Field Medic",     "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/st_hp.png",
		"desc": "The hero slowly gets health back"},
	# utility
	"magnet":          {"name": "Magnet",          "family": "pilot",  "rarity": "common",    "max": 5, "icon": "gem",
		"desc": "Pulls gems and coins from further, +10% XP"},
	# BASE CARDS (Rudy 2026-11-18): ONE per building, taken ONCE ("max": 1, "bcard"), offered only while
	# that building stands ("building"), from in-fight level 4 ("from_level"), never two in one pick
	# (draw). Each changes what the building DOES; no "+5%" filler. "*pulse" = the Core Pulse is open.
	"reflective_barrier": {"name": "Reflective Barrier", "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "shield_gen", "pic": "res://base/bld_shield_gen.png",
		"desc": "Each hit the shield takes fires a bolt back"},
	"field_repairs":      {"name": "Field Repairs",      "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "repair_bay", "pic": "res://base/bld_repair_bay.png",
		"desc": "Every 25 kills mend 2% of the shield"},
	"full_magazine":      {"name": "Full Magazine",      "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "armory", "pic": "res://base/bld_armory.png",
		"desc": "+15% damage while the shield is above 80%"},
	"low_orbit_care":     {"name": "Low Orbit Care",     "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "medbay", "pic": "res://base/bld_medbay.png",
		"desc": "Fly close to the base: 1% health every 2 s"},
	"spiked_hull":        {"name": "Spiked Hull",        "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "plating", "pic": "res://base/bld_plating.png",
		"desc": "A bug that hits the base blasts the bugs near it"},
	"guard_wing":         {"name": "Guard Wing",         "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "hangar", "pic": "res://base/bld_hangar.png",
		"desc": "The Hangar shoots bugs that come near the base"},
	"arc_tether":         {"name": "Arc Tether",         "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "reactor", "pic": "res://base/bld_reactor.png",
		"desc": "Fly close to the base: fire rate +12%"},
	"target_lock":        {"name": "Target Lock",        "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "radar", "pic": "res://base/bld_radar.png",
		"desc": "The first 3 bugs of a wave are marked: every hit crits"},
	"coolant_vent":       {"name": "Coolant Vent",       "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "refinery", "pic": "res://base/bld_refinery.png",
		"desc": "Bugs close to the base are slowed 25%"},
	"core_overload":  {"name": "Core Overload",  "family": "base", "rarity": "epic", "max": 5, "building": "*pulse", "pic": "res://base/core_light.png",
		"desc": "The Core Pulse recharges 20% faster"},
	# talent cards (dev197, Talents.CARD_AT): the talent map's 10th / 20th / 30th / 40th node
	# unlocks one each ("talent" = the node); pictures borrow the stat icons until Luna paints them
	"focus_fire":   {"name": "Focus Fire",   "family": "pilot", "rarity": "uncommon", "max": 5, "talent": 10, "pic": "res://icons/st_atk.png",
		"desc": "Bolt damage +6% per level"},
	"salvage":      {"name": "Salvage",      "family": "pilot", "rarity": "uncommon", "max": 5, "talent": 20, "pic": "res://icons/ic_coin.png",
		"desc": "Bugs drop +25% coins per level"},
	"second_wind":  {"name": "Second Wind",  "family": "pilot", "rarity": "epic", "max": 5, "talent": 30, "pic": "res://icons/st_hp.png",
		"desc": "Once a run, a killing blow heals you to 50% (then 75%, then full)"},
	"mirror_shell": {"name": "Mirror Shell", "family": "pilot", "rarity": "epic", "max": 5, "talent": 40, "pic": "res://icons/st_def.png",
		"desc": "A bolt that stops a bug's shot throws it back for 50% damage (then 75%, then full)"},
	# hero cards (Rudy, dev172): one per hero, offered only while he is on duty ("hero" key).
	# They BUILD UP like every card: pick 1 the basic form, pick 2 more of it, pick 3 (the
	# overcharge) his max specialty. Not a legendary handed over: earned in the run.
	"rook_twin":    {"name": "Twin Trigger",  "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "rook", "pic": "res://gear/ion_weapon_t1.png",
		"desc": "Every 4th bolt fires a twin (then every 3rd, then every 2nd)"},
	"sparks_weld":  {"name": "Arc Weld",      "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "sparks", "pic": "res://gear/scavenger_weapon_t1.png",
		"desc": "Every 3rd bolt arcs to 1 more bug per level"},
	"frost_freeze": {"name": "Deep Freeze",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "frost", "pic": "res://gear/frost_weapon_t1.png",
		"desc": "Hits slow bugs 20% (more per level)"},
	"hollow_phase": {"name": "Phase Bolts",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "hollow", "pic": "res://gear/void_weapon_t1.png",
		"desc": "Bolts pass through 1 more bug per level"},
	"nyx_mark":     {"name": "Marked Prey",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "nyx", "pic": "res://gear/nightmare_weapon_t1.png",
		"desc": "Crit rate +10% per level"},
	"ember_burn":   {"name": "Afterburn",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "ember", "pic": "res://gear/solar_weapon_t1.png",
		"desc": "Hits set bugs burning: 5% HP a second, longer per level"},
	# the second six (2026-11-27): one each, built up the same way (battle.gd "THE SECOND SIX")
	"orbit_sight":  {"name": "Long Shot",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "orbit", "pic": "res://gear/ion_weapon_t1.png",
		"desc": "Bugs far from him take more damage, more per level"},
	"gizmo_scrap":  {"name": "Loose Screws",  "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "gizmo", "pic": "res://gear/scavenger_weapon_t1.png",
		"desc": "Every few shots a stray bolt flies off to the side"},
	"tundra_paw":   {"name": "Heavy Paw",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "tundra", "pic": "res://gear/frost_weapon_t1.png",
		"desc": "Every few shots one hits twice as hard and shoves its bug back"},
	"inkwell_stain": {"name": "Ink Stain",    "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "inkwell", "pic": "res://gear/void_weapon_t1.png",
		"desc": "Every hit coats its bug: it takes more damage"},
	"mirage_wisp":  {"name": "Fox Wisps",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "mirage", "pic": "res://gear/nightmare_weapon_t1.png",
		"desc": "Every few shots a wisp flies off to hunt a bug by itself"},
	"blaze_fury":   {"name": "Fury",          "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "blaze", "pic": "res://gear/solar_weapon_t1.png",
		"desc": "Bugs close to him take more damage, more per level"},
	# (Nova Burst left the cards on 2026-12-02, Rudy: it is a Core Pulse power now, with a long recharge)
}

# WHAT KIND OF CARD (Rudy 2026-12-02): the card book groups the cards by this. Hero cards and base cards
# are told by their own keys ("hero", "bcard"); every other card is listed here.
const KIND := {
	"rapid_pulse": "off", "heavy_bolts": "off", "burst_fire": "off", "piercing_rounds": "off", "chain_spark": "off",
	"frost_rounds": "off", "split_shot": "off", "seeker": "off", "drone_barrage": "off", "overdrive": "off",
	"ricochet": "off", "shrapnel": "off", "hair_trigger": "off", "heavy_caliber": "off", "killer_instinct": "off",
	"point_blank": "off", "far_reach": "off", "focus_fire": "off",
	"aegis": "def", "reinforced_hull": "def", "shield_recharge": "def", "mirror_shell": "def", "core_overload": "def",
	"field_medic": "heal", "second_wind": "heal",
	"magnet": "util", "salvage": "util",
}
const KIND_ORDER := ["off", "def", "heal", "util", "hero", "base", "evo"]
const KIND_NAME := {"off": "Offense", "def": "Defense", "heal": "Healing", "util": "Utility", "hero": "Hero", "base": "Base", "evo": "Evolutions"}

static func kind_of(id: String) -> String:
	if FUSIONS.has(id) or BONDS.has(id):
		return "evo"
	if not CARDS.has(id):
		return "util"
	if CARDS[id].has("hero"):
		return "hero"
	if CARDS[id].get("bcard", false):
		return "base"
	return String(KIND.get(id, "util"))

# Overcharge (battle.gd _overcharge).
# THE THREE TYPES (Rudy 2026-11-17). "off" = changes how you shoot (five levels, can EVOLVE),
# "def" = keeps the hero or the base alive, "pas" = a plain number. A card not listed is passive.
const TYPE := {
	"point_blank": "off", "far_reach": "off", "burst_fire": "off", "piercing_rounds": "off", "chain_spark": "off", "frost_rounds": "off", "split_shot": "off", "seeker": "off", "drone_barrage": "off", "overdrive": "off", "ricochet": "off", "shrapnel": "off",
	"rook_twin": "off", "sparks_weld": "off", "frost_freeze": "off", "hollow_phase": "off", "nyx_mark": "off", "ember_burn": "off",
	"orbit_sight": "off", "gizmo_scrap": "off", "tundra_paw": "off", "inkwell_stain": "off", "mirage_wisp": "off", "blaze_fury": "off",
	"aegis": "def", "field_medic": "def", "reinforced_hull": "def", "shield_recharge": "def", "reflective_barrier": "def", "field_repairs": "def", "low_orbit_care": "def", "spiked_hull": "def", "coolant_vent": "def",
	"core_overload": "def", "second_wind": "def", "mirror_shell": "def",
}
const TYPE_NAME := {"off": "OFFENSE", "def": "DEFENSE", "pas": "PASSIVE", "base": "BASE"}
const TYPE_COLOR := {"off": Color(1.0, 0.5, 0.35), "def": Color(0.4, 0.75, 1.0), "pas": Color(0.55, 0.95, 0.6), "base": Color(0.36, 0.9, 0.92)}

# BUILDINGS AS CARDS (Rudy 2026-11-18): the base is built DURING the fight. A building the player owns
# comes up as the card "bld:<id>": the first pick places it on the next free pod, each further pick
# strengthens it (BLD_MAX picks in all). Any three building cards earn a building evolution,
# "bevo:<id>", for a building that stands. These ids are not in CARDS; def() answers for them.
const BLD_MAX := 4
const BLD_COLOR := Color(0.36, 0.9, 0.92)
const BEVO := {
	"shield_gen": "Aegis Dome", "repair_bay": "Nanoforge", "armory": "War Forge", "medbay": "Trauma Ward", "plating": "Bastion Plate",
	"hangar": "Carrier Deck", "reactor": "Overdrive Core", "radar": "Deep Scan", "refinery": "Mother Lode",
}
# the old base card whose top-level effect a building s last upgrade brings (battle.gd _overcharge)
const BLD_OVER := {"shield_gen": "shield_surge", "repair_bay": "nanobots", "armory": "hot_rounds", "medbay": "stim_pack", "plating": "plate_up",
	"hangar": "drone_uplink", "reactor": "reactor_surge", "radar": "radar_sweep", "refinery": "rich_seam"}

# BONDS (Rudy 2026-11-18): a building on the base + its paired attack card at BOND_AT levels = a
# special evolution on the next evolution pick (never among the normal three). One per building.
# The hero's element flavours what a bond fires (battle _bond_flavour).
const BOND_AT := 3
const BONDS := {
	"mirror_dome":    {"name": "Mirror Dome",    "building": "shield_gen", "card": "ricochet",        "desc": "Bolts the shield fires back bounce on to 3 more bugs"},
	"overhaul":       {"name": "Overhaul",       "building": "repair_bay", "card": "overdrive",       "desc": "Each time Overdrive fires, the shield gets 5% back"},
	"arsenal_volley": {"name": "Arsenal Volley", "building": "armory",     "card": "burst_fire",      "desc": "Every 4th shot fires twice"},
	"mending_volley": {"name": "Mending Volley", "building": "medbay",     "card": "split_shot",      "desc": "Side shots give a little health back on each hit"},
	"bastion_rounds": {"name": "Bastion Rounds", "building": "plating",    "card": "piercing_rounds", "desc": "Piercing shots shove every bug they pass back"},
	"carrier_strike": {"name": "Carrier Strike", "building": "hangar",     "card": "drone_barrage",   "desc": "Every 6 s the Hangar launches 4 missiles"},
	"lightning_rod":  {"name": "Lightning Rod",  "building": "reactor",    "card": "chain_spark",     "desc": "Every 10th shot arcs from you to the base, hitting what is between"},
	"hunter_net":     {"name": "Hunter Net",     "building": "radar",      "card": "seeker",          "desc": "A marked bug that dies passes its mark to the nearest bug"},
	"fallout":        {"name": "Fallout",        "building": "refinery",   "card": "shrapnel",        "desc": "Shards carry the dead bug's burn or chill to the bugs they hit"},
}

# the bonds that can be offered now: the building stands, the paired card has BOND_AT levels, not taken yet
static func bonds_open(levels: Dictionary, fielded: Array) -> Array:
	var out: Array = []
	for id in BONDS:
		if not levels.has(id) and fielded.has(String(BONDS[id].building)) and int(levels.get(String(BONDS[id].card), 0)) >= BOND_AT:
			out.append(id)
	return out

# the bond this card is working toward with a building that stands ("" when none, or already taken)
static func bond_of(card: String, levels: Dictionary, fielded: Array) -> String:
	for id in BONDS:
		if String(BONDS[id].card) == card and fielded.has(String(BONDS[id].building)) and not levels.has(id):
			return id
	return ""

static func is_bld(id: String) -> bool:
	return id.begins_with("bld:")

static func is_bevo(id: String) -> bool:
	return id.begins_with("bevo:")

static func is_evo(id: String) -> bool:
	return FUSIONS.has(id) or BONDS.has(id) or is_bevo(id)

static func bld_id(id: String) -> String:
	return id.get_slice(":", 1)

static func type_of(id: String) -> String:
	if is_bld(id) or is_bevo(id):
		return "base"
	return String(TYPE.get(id, "pas"))

# FIVE LEVELS, NO OVERCHARGE (Rudy 2026-12-02): every growing card has five levels. The fifth is a
# bigger step of the SAME thing, never a new trick: a card at its top with its partner already evolves,
# and a trick on top of the evolution was too much. The tricks the old top levels gave moved INTO the
# evolutions (battle.gd _fuse). LEVELS[id][n] = what pick n+1 gives, one short line.
const LEVELS := {
	# offense
	"rapid_pulse": ["Fire rate +10%", "Fire rate +10%", "Fire rate +10%", "Fire rate +10%", "Fire rate +15%"],
	"heavy_bolts": ["Damage +15%", "Damage +15%", "Damage +15%", "Damage +15%", "Damage +20%"],
	"hair_trigger": ["Fire rate +16%, damage -6%", "Fire rate +16%, damage -6%", "Fire rate +16%, damage -6%", "Fire rate +16%, damage -6%", "Fire rate +25%"],
	"heavy_caliber": ["Damage +18%, fire rate -7%", "Damage +18%, fire rate -7%", "Damage +18%, fire rate -7%", "Damage +18%, fire rate -7%", "Damage +25%"],
	"killer_instinct": ["Crits +20%, crit rate +3%", "Crits +20%, crit rate +3%", "Crits +20%, crit rate +3%", "Crits +20%, crit rate +3%", "Crits +30%, crit rate +5%"],
	"focus_fire": ["Damage +6%", "Damage +6%", "Damage +6%", "Damage +6%", "Damage +10%"],
	"point_blank": ["Close bugs take +15%", "Close bugs take +30%", "Close bugs take +45%", "Close bugs take +55%", "Close bugs take +70%"],
	"far_reach": ["Far bugs take +12%", "Far bugs take +24%", "Far bugs take +36%", "Far bugs take +45%", "Far bugs take +60%"],
	"frost_rounds": ["Hits slow bugs 15%", "Hits slow bugs 30%", "Hits slow bugs 45%", "Hits slow bugs 50%", "Hits slow bugs 60%"],
	"burst_fire": ["2-shot bursts", "3-shot bursts", "Bursts fire closer together", "4-shot bursts", "5-shot bursts"],
	"piercing_rounds": ["Shots pierce 1 bug", "Shots pierce 2 bugs", "Shot damage +6%", "Shots pierce 3 bugs", "Shots pierce 4 bugs, damage +8%"],
	"chain_spark": ["Every 5th shot chains to 1 bug", "Chains to 2 bugs", "Every 4th shot chains", "Chains to 3 bugs", "Chains to 4 bugs, sparks +50%"],
	"split_shot": ["A side shot every 4th volley", "Every 3rd volley", "2 side shots", "Every 2nd volley", "Side shots hit almost as hard"],
	"seeker": ["Shots curve toward bugs, damage +5%", "Curve harder, damage +5%", "Curve harder, damage +5%", "Curve harder, damage +5%", "Curve hardest, damage +10%"],
	"drone_barrage": ["Drone damage x2", "Drone damage x3", "Drone damage x4", "Drone damage x5", "Drone damage x8"],
	"overdrive": ["30 kills charge 4 s of double-damage shots", "Charges in 25 kills", "Lasts 5.5 s", "Charges in 20 kills", "Lasts 7 s"],
	"ricochet": ["Shots bounce on to 1 more bug", "Bounce on to 2 bugs", "Bounces keep more of their hit", "Bounce on to 3 bugs", "Bounces lose no damage"],
	"shrapnel": ["A kill throws 4 shards", "Shards hit harder", "6 shards", "Shards hit harder", "8 shards, hit harder"],
	# defense
	"aegis": ["+30 HP and a light shield", "+30 HP", "+30 HP", "+30 HP", "+40 HP"],
	"reinforced_hull": ["Base shield +30, hull +20", "Base shield +30, hull +20", "Base shield +30, hull +20", "Base shield +30, hull +20", "Base shield +40, hull +25"],
	"shield_recharge": ["Shield heals 1% a second", "Shield heals 2% a second", "Shield heals 3% a second", "Shield heals 3.5% a second", "Shield heals 4.5% a second"],
	"mirror_shell": ["Stopped shots fly back (50%)", "Fly back at 65%", "Fly back at 80%", "Fly back at 90%", "Fly back at full damage"],
	"core_overload": ["Core Pulse recharges 15% faster", "15% faster", "15% faster", "15% faster", "20% faster"],
	# healing
	"field_medic": ["1% health back every 5 s", "Every 4 s", "Every 3 s", "Every 2 s", "Every 1.5 s"],
	"second_wind": ["Once a run: survive a killing hit at 50% HP", "Survive at 60% HP", "Survive at 75% HP", "Survive at 90% HP", "Survive at full HP"],
	# utility
	"magnet": ["Wider magnet, XP +10%", "Wider magnet, XP +10%", "Wider magnet, XP +10%", "Wider magnet, XP +10%", "Much wider magnet, XP +15%"],
	"salvage": ["Bugs drop +15% coins", "+15% coins", "+15% coins", "+15% coins", "+25% coins"],
	# hero cards
	"rook_twin": ["Every 4th shot fires twice", "Every 3rd shot fires twice", "Twins hit 40% harder", "Every 2nd shot fires twice", "Twins hit 80% harder"],
	"sparks_weld": ["Every 3rd shot arcs to 1 bug", "Arcs to 2 bugs", "Every 2nd shot arcs", "Arcs to 3 bugs", "Every shot arcs"],
	"frost_freeze": ["Hits slow bugs 12%", "Hits slow bugs 24%", "Hits slow bugs 36%", "Hits slow bugs 48%", "Hits slow bugs 60%"],
	"hollow_phase": ["Shots pierce 1 bug", "Shots pierce 2 bugs", "Shot damage +6%", "Shots pierce 3 bugs", "Shots pierce 4 bugs, damage +8%"],
	"nyx_mark": ["Crit rate +8%, crits 15% harder", "Crit rate +8%, crits 15% harder", "Crit rate +8%, crits 15% harder", "Crit rate +8%, crits 15% harder", "Crit rate +10%, crits 40% harder"],
	"ember_burn": ["Hits set bugs burning", "Burns longer and hotter", "Burns longer and hotter", "Burns longer and hotter", "Burns much longer and hotter"],
	"orbit_sight": ["Far bugs take +8% damage", "Far bugs take +16%", "Far bugs take +24%", "Far bugs take +32%", "Far bugs take +45%"],
	"gizmo_scrap": ["Every 5th shot throws a stray bolt", "Every 4th shot", "Stray bolts bounce to a second bug", "Every 3rd shot", "Stray bolts hit harder"],
	"tundra_paw": ["Every 5th shot hits twice as hard and shoves", "Every 4th shot", "Heavy shots slow their bug 40%", "Every 3rd shot", "Heavy shots hit 3x"],
	"inkwell_stain": ["Hits coat bugs: +8% damage taken", "Coated bugs take +16%", "Coated bugs are slowed 15%", "Coated bugs take +24%", "Coated bugs take +34%"],
	"mirage_wisp": ["Every 5th shot looses a seeking wisp", "Every 4th shot", "Wisps hit 25% harder", "Every 3rd shot", "Wisps hit 50% harder"],
	"blaze_fury": ["Close bugs take +10% damage", "Close bugs take +20%", "Close hits knock bugs back", "Close bugs take +30%", "Close bugs take +45%"],
}

# EVOLUTIONS (Rudy 2026-11-17; the table keeps its old name FUSIONS because the fight, the HUD row and the
# pause list already treat its entries as the special gold cards). "parts" = [MAIN card, PARTNER]. The main
# card at its top level plus ONE level of the partner puts EVOLVE in the next pick (battle.gd _fuse).
# PARTNERS RE-CHOSEN 2026-12-02 so each pair tells a small story (a beam that pierces far, a wall of flak
# close by...), and each hero's signature has its own partner instead of all twelve sharing Aegis. The
# trick each main card's old top level gave is now part of its evolution ("+ ..." at the end of the text).
const FUSIONS := {
	"storm_volley":  {"name": "Storm Volley",  "parts": ["burst_fire", "rapid_pulse"], "rarity": "fusion", "max": 1,
		"desc": "Bursts grow by one shot, the last shot of a burst pierces, and every 6 seconds a fan of bolts sweeps the sky"},
	"railstorm":     {"name": "Railshot",      "parts": ["piercing_rounds", "far_reach"], "rarity": "fusion", "max": 1,
		"desc": "Every 5 seconds he holds a beam that burns every bug in the column above him; pierced bugs take +25% for each one passed"},
	"thunder_lance": {"name": "Thunder Lance", "parts": ["chain_spark", "heavy_bolts"], "rarity": "fusion", "max": 1,
		"desc": "Hits plant a lightning rod in the bug that arcs to every bug around it, and sparks hit twice as hard"},
	"flak_wall":     {"name": "Flak Wall",     "parts": ["split_shot", "point_blank"], "rarity": "fusion", "max": 1,
		"desc": "Two more side shots, and a wall of flak hangs above him: bugs that cross it are hurt and slowed"},
	"gem_barrage":   {"name": "Hunter Swarm",  "parts": ["seeker", "magnet"], "rarity": "fusion", "max": 1,
		"desc": "Every 4th shot is a hunter: it latches on, drills, and jumps to the next bug"},
	"guardian_wing": {"name": "Guardian Wing", "parts": ["drone_barrage", "shield_recharge"], "rarity": "fusion", "max": 1,
		"desc": "Two wingmen fly beside him and shoot; the drone hits far harder and mends the shield"},
	"afterburner":   {"name": "Afterburner",   "parts": ["overdrive", "hair_trigger"], "rarity": "fusion", "max": 1,
		"desc": "Overdrive lasts longer, its shots pierce, and he leaves a burning wake: bugs that cross it catch fire"},
	"prism_shot":    {"name": "Prism Shot",    "parts": ["ricochet", "killer_instinct"], "rarity": "fusion", "max": 1,
		"desc": "A shot that bounces splits to two bugs at once, and each split bounces on once"},
	"cluster_storm": {"name": "Cluster Storm", "parts": ["shrapnel", "heavy_caliber"], "rarity": "fusion", "max": 1,
		"desc": "Dead bugs burst into shards that hunt the nearest bugs and burst them too, and hits shove bugs back"},
	# the twelve heroes: his own card at its top + his partner = his signature
	"sig_rook":   {"name": "Crossfire",     "parts": ["rook_twin", "rapid_pulse"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, and a ring of energy round him hurts every bug inside it"},
	"sig_sparks": {"name": "Storm Coil",    "parts": ["sparks_weld", "heavy_bolts"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, and a ring round him zaps the nearest bug inside it"},
	"sig_frost":  {"name": "Absolute Zero", "parts": ["frost_freeze", "frost_rounds"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring of cold round him slows every bug inside it, and a slowed bug that dies blasts its neighbours"},
	"sig_hollow": {"name": "Event Horizon", "parts": ["hollow_phase", "field_medic"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring round him drains the bugs inside it and feeds him, and shots hit +30% harder for each bug passed"},
	"sig_nyx":    {"name": "Blood Moon",    "parts": ["nyx_mark", "killer_instinct"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, and a ring round her marks the bugs inside it: every hit on them is a crit"},
	"sig_ember":  {"name": "Inferno",       "parts": ["ember_burn", "hair_trigger"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring of fire round her sets the bugs inside it alight, and a burning bug that dies spreads the fire"},
	"sig_orbit":  {"name": "Eclipse",       "parts": ["orbit_sight", "far_reach"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring round him pushes the bugs inside it back up the sky, and a shot at the far end of the sky always crits"},
	"sig_gizmo":  {"name": "Scrap Halo",    "parts": ["gizmo_scrap", "magnet"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring of whirling scrap hurts the bugs inside it and shakes coins loose, and stray bolts hit as hard as the shot"},
	"sig_tundra": {"name": "Permafrost",    "parts": ["tundra_paw", "heavy_caliber"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring of cold round him freezes the bugs inside it solid now and then, and heavy shots freeze their bug"},
	"sig_inkwell": {"name": "Deep Ink",     "parts": ["inkwell_stain", "aegis"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring round him coats the bugs inside it, and coated bugs cannot shoot"},
	"sig_mirage": {"name": "Fox Lights",    "parts": ["mirage_wisp", "seeker"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, a ring round him looses a seeking wisp at the nearest bug inside it, and each wisp jumps on to a second bug"},
	"sig_blaze":  {"name": "Corona",        "parts": ["blaze_fury", "point_blank"], "rarity": "fusion", "max": 1, "desc": "Damage +25%, every bug inside the ring round him makes him hit 5% harder, and close hits set bugs alight"},
}

# AN OFFENSIVE CARD READS DIFFERENTLY PER WEAPON (agreed with Rudy 2026-11-13). Keyed by the shot
# shape of the weapon in hand (Shots.SHAPE: ball = twin pistols, stream = rifle, boulder = launcher;
# the pistol s pellet uses the plain lines above). battle.gd does the same split in _fire.
const CLASS_STEPS := {
	"ricochet": {"stream": ["Every 3rd stream shot bounces to 1 more bug", "Bounces on to 2 bugs", "Bounces keep more of their hit", "Bounces on to 3 bugs", "Bounces lose no damage"]},
	"burst_fire": {
		"ball": ["Both pistols throw a 2nd ball", "A 3rd ball each volley", "Volleys come faster", "A 4th ball each volley", "A 5th ball each volley"],
		"stream": ["The stream surges: fire rate +48%", "Fire rate +19% more", "Fire rate +9% more", "Fire rate +13% more", "Fire rate +12% more"],
		"boulder": ["A small second shell", "A third small shell", "Small shells hit harder", "A fourth small shell", "A fifth small shell"],
	},
}

static func pick_text(id: String, picks_so_far: int, shape: String = "") -> String:
	if CLASS_STEPS.has(id) and CLASS_STEPS[id].has(shape):
		var sc: Array = CLASS_STEPS[id][shape]
		return String(sc[mini(picks_so_far, sc.size() - 1)])
	if LEVELS.has(id):
		var s: Array = LEVELS[id]
		return String(s[mini(picks_so_far, s.size() - 1)])
	return String(def(id).desc)

# every level of a card, in order (the card book lists them 1 to 5)
static func level_lines(id: String, shape: String = "") -> Array:
	var out: Array = []
	if not CARDS.has(id):
		return out
	for i in int(CARDS[id].max):
		out.append(pick_text(id, i, shape))
	return out

static func chain_of(id: String) -> String:
	for f in FUSIONS:
		if Array(FUSIONS[f].parts).has(id):
			return f
	return ""

# the TOP pick of a growing card (the fifth): it gets its own small moment in the fight and a gold frame
# in the card row, but no extra trick (the old "overcharge" names stay so the fight's calls read the same)
static func over_level(id: String) -> int:
	return int(CARDS[id].max)

static func overcharges(id: String, lvl: int) -> bool:
	return CARDS.has(id) and int(CARDS[id].max) > 1 and lvl + 1 == over_level(id)

static func overcharged(levels: Dictionary, id: String) -> bool:
	return CARDS.has(id) and int(CARDS[id].max) > 1 and int(levels.get(id, 0)) >= over_level(id)

# the line the top pick shows: its fifth level
static func over_text(id: String, shape: String = "") -> String:
	return pick_text(id, over_level(id) - 1, shape) if CARDS.has(id) else ""

# the partner of this hero's own signature is open to him from his first level (a hero must be able to
# reach his signature even when the partner opens later for everyone else)
static func sig_partner(hero: String) -> String:
	var f := "sig_" + hero
	return String(FUSIONS[f].parts[1]) if FUSIONS.has(f) else ""

static func open_for(id: String, hero: String, hero_level: int) -> bool:
	return unlock_level(id) <= hero_level or (hero != "" and id == sig_partner(hero))

# a card or a fusion
static func def(id: String) -> Dictionary:
	if is_bld(id):
		var b: Dictionary = Base.BUILDINGS[bld_id(id)]
		return {"name": String(b.name), "desc": String(b.kind) + " building", "max": BLD_MAX, "rarity": "uncommon", "pic": "res://base/bld_%s.png" % bld_id(id)}
	if is_bevo(id):
		return {"name": String(BEVO[bld_id(id)]), "desc": "Gives twice as much, and its special power is on", "max": 1, "rarity": "fusion", "pic": "res://base/bld_%s.png" % bld_id(id)}
	if BONDS.has(id):
		return {"name": String(BONDS[id].name), "desc": String(BONDS[id].desc), "max": 1, "rarity": "fusion", "pic": "res://base/bld_%s.png" % String(BONDS[id].building)}
	return CARDS[id] if CARDS.has(id) else FUSIONS[id]

# UNLOCKED OVER THE GAME (Rudy 2026-11-18): a new hero starts with a few basic cards and ONE
# evolution, his own; more open as HE levels up. A card not listed is open from level 1 (the
# hero s own card, and the base and talent cards, which have their own conditions).
const UNLOCK := {
	"point_blank": 4, "far_reach": 7, "burst_fire": 2, "magnet": 3, "reinforced_hull": 3, "piercing_rounds": 5, "field_medic": 8, "chain_spark": 8,
	"hair_trigger": 6, "heavy_caliber": 9, "overdrive": 14, "ricochet": 20, "shrapnel": 25,
	"split_shot": 10, "killer_instinct": 12, "shield_recharge": 12, "seeker": 15, "frost_rounds": 18, "drone_barrage": 18,
}
const EVO_UNLOCK := {"storm_volley": 5, "railstorm": 10, "thunder_lance": 15, "flak_wall": 20, "gem_barrage": 25, "afterburner": 22, "prism_shot": 26, "cluster_storm": 28, "guardian_wing": 30}
const EVO_EVERY := 3   # every third hero card taken in a fight earns an evolution pick

static func unlock_level(id: String) -> int:
	return int(EVO_UNLOCK.get(id, 1)) if FUSIONS.has(id) else int(UNLOCK.get(id, 1))

# a HERO card = anything that is not a building s card; three of them earn an evolution
static func is_hero_card(id: String) -> bool:
	return CARDS.has(id) and not CARDS[id].has("building") or id == "drone_barrage"

# the evolutions this hero can be offered now: unlocked at his level, his own signature only,
# the drone one only with a drone, none twice in a fight
static func evos_open(hero: String, hero_level: int, levels: Dictionary, has_drone: bool = true) -> Array:
	var out: Array = []
	for f in FUSIONS:
		if levels.has(f) or unlock_level(f) > hero_level:
			continue
		if String(f).begins_with("sig_") and String(f) != "sig_" + hero:
			continue
		if String(f) == "guardian_wing" and not has_drone:
			continue
		out.append(f)
	return out

# the evolution this card is the offensive part of ("" when none), and its partner
static func evolves_to(id: String) -> String:
	for f in FUSIONS:
		if String(FUSIONS[f].parts[0]) == id:
			return f
	return ""

static func partner_of(id: String) -> String:
	var f := evolves_to(id)
	return String(FUSIONS[f].parts[1]) if f != "" else ""

# evolutions on offer: the offensive card at its top level, one level of the partner, not taken yet
# what-if switches for the simulator (2026-12-02, the evolution balance decision): EVO_NEED_PARTNER false = the main card
# alone; SIG_SOLO true = a hero's own signature needs only his card at its top. The game keeps Rudy's rule (true / false).
static var EVO_NEED_PARTNER := true
static var SIG_SOLO := false
static var MAIN_TOP := 3      # an evolution is ready with its main card at this level (Rudy 2026-12-02: level 3 of 5; 0 = at its top)
static func evo_level(id: String) -> int:
	return mini(int(CARDS[id].max), MAIN_TOP) if MAIN_TOP > 0 and CARDS.has(id) else (int(CARDS[id].max) if CARDS.has(id) else 1)
static func fusions_ready(levels: Dictionary) -> Array:
	var out: Array = []
	for f in FUSIONS:
		var off: String = FUSIONS[f].parts[0]
		var partner_ok: bool = int(levels.get(FUSIONS[f].parts[1], 0)) >= 1 or not EVO_NEED_PARTNER or (SIG_SOLO and String(f).begins_with("sig_"))
		if not levels.has(f) and CARDS.has(off) and int(levels.get(off, 0)) >= evo_level(off) and partner_ok:
			out.append(f)
	return out

# evolutions READY for this hero (Rudy 2026-12-02, replacing "any three hero cards earn one"): one he has
# unlocked, its MAIN card at its top level and its PARTNER taken at least once. It is then offered in the
# middle slot of every pick until it is taken.
static func evos_ready(hero: String, hero_level: int, levels: Dictionary, has_drone: bool = true) -> Array:
	var ready := fusions_ready(levels)
	return evos_open(hero, hero_level, levels, has_drone).filter(func(f): return ready.has(f))

# the evolution a card is the PARTNER of, whose main card is already held ("" when none): the badge on a
# pick card that says "this pairs with what you have"
static func partner_for(id: String, levels: Dictionary) -> String:
	for f in FUSIONS:
		if String(FUSIONS[f].parts[1]) == id and not levels.has(f) and int(levels.get(String(FUSIONS[f].parts[0]), 0)) > 0:
			return f
	return ""

# A card you already hold comes up more often, and so does the partner of an offensive card you
# hold: with about 19 picks a stage, a build has to be able to come together.
static var EVO_MAIN_W := 3.0      # (dials for the simulator: SIM_EVO_MAIN_W / SIM_EVO_PARTNER_W)
static var EVO_PARTNER_W := 4.0
static func _weight(levels: Dictionary, id: String) -> float:
	var w := float(WEIGHTS[CARDS[id].rarity])
	# EVOLUTIONS WITHIN REACH (2026-12-02: with the main card + partner rule the test player took about 0.3 evolutions a
	# fight where the stages were tuned for 4 to 6): a main card he has started comes back more often, and so does
	# the partner of a main card he holds (battle _offer also deals that partner once the main card is at its top)
	if int(levels.get(id, 0)) > 0:
		w *= 3.0 if type_of(id) == "off" else 1.6
		var ev := evolves_to(id)
		if ev != "" and not levels.has(ev):
			w *= EVO_MAIN_W
	elif partner_for(id, levels) != "":
		w *= EVO_PARTNER_W
	return w

# Pick `count` distinct cards from the pool, weighted by rarity, skipping maxed ones.
# run_level: cards with "from_level" only show up from that run level on.
# mounted: the turret types on the base (turret cards need theirs). hero: the hero on duty
# (his own card only shows up for him).
static func draw(levels: Dictionary, count: int = 3, rng: RandomNumberGenerator = null, run_level: int = 99, has_turret: bool = true, mounted: Array = [], hero: String = "", talents: int = 99, hero_level: int = 99) -> Array:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var pool: Array = []
	for id in CARDS:
		if int(levels.get(id, 0)) < int(CARDS[id].max) and open_for(String(id), hero, hero_level) and run_level >= int(CARDS[id].get("from_level", 1)) and (has_turret or not CARDS[id].get("needs_turret", false)) and (not CARDS[id].has("building") or mounted.has(CARDS[id].building)) and (not CARDS[id].has("hero") or String(CARDS[id].hero) == hero) and talents >= int(CARDS[id].get("talent", 0)):   # talent cards: the map's node must be bought (dev197)
			pool.append(id)
	var picks: Array = []
	while picks.size() < count and pool.size() > 0:
		var total := 0.0
		for id in pool:
			total += _weight(levels, id)
		var r := rng.randf() * total
		var chosen: String = pool[pool.size() - 1]
		for id in pool:
			r -= _weight(levels, id)
			if r <= 0.0:
				chosen = id
				break
		picks.append(chosen)
		pool.erase(chosen)
		if CARDS[chosen].get("bcard", false):   # never two base cards in one pick
			pool = pool.filter(func(c): return not CARDS[c].get("bcard", false))
	return picks

# the hero's own card ("" when he has none)
static func hero_card(hero: String) -> String:
	for id in CARDS:
		if String(CARDS[id].get("hero", "")) == hero:
			return id
	return ""
