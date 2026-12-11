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
		"desc": "Your gun fires faster"},
	"heavy_bolts":     {"name": "Heavy Bolts",     "family": "pilot",  "rarity": "common",    "max": 5, "icon": "nav_battle",
		"desc": "Bigger, hotter shots"},
	"burst_fire":      {"name": "Burst Fire",      "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "nav_battle",
		"desc": "Shots come out in bursts"},
	"piercing_rounds": {"name": "Piercing Rounds", "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "nav_battle",
		"desc": "Shots punch through enemies"},
	"chain_spark":     {"name": "Chain Spark",     "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "event",
		"desc": "Sparks leap from enemy to enemy"},
	"frost_rounds":    {"name": "Frost Rounds",    "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "event",
		"desc": "Icy shots slow what they hit"},
	"split_shot":      {"name": "Split Shot",      "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_split.png",
		"desc": "Extra shots fly out to the sides"},
	"seeker":          {"name": "Seeker",          "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/st_aim.png",
		"desc": "Shots curve toward enemies"},
	"drone_barrage":   {"name": "Drone Barrage",   "family": "pilot",  "rarity": "uncommon",  "max": 5, "building": "*drone", "pic": "res://drone/body_scout.png",
		"desc": "Your drone hits harder"},
	# FIVE NEW CARDS (Rudy 2026-11-18, from his ideas): a kill meter, a bouncing shot, a bursting kill, and two trade-offs
	"overdrive":       {"name": "Overdrive",       "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_over.png",
		"desc": "Kills charge a burst of power shots"},
	"ricochet":        {"name": "Ricochet",        "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_arc.png",
		"desc": "Shots bounce on to the next enemy"},
	"shrapnel":        {"name": "Shrapnel",        "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/chip_frag.png",
		"desc": "Enemies burst into shards when they die"},
	"hair_trigger":    {"name": "Hair Trigger",    "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_rate.png",
		"desc": "Much faster fire, lighter shots"},
	"heavy_caliber":   {"name": "Heavy Caliber",   "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_atk.png",
		"desc": "Much bigger hits, slower fire"},
	# passive, open to everyone: the partner that evolves Piercing Rounds
	"killer_instinct": {"name": "Killer Instinct", "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_crit.png",
		"desc": "Critical hits strike harder"},
	# CLOSE AND FAR (Rudy 2026-12-02): two ways to fight, open to every hero. Point Blank pays for flying right up
	# to the bugs, Far Reach for hanging back along the bottom and shooting up the sky.
	"point_blank":     {"name": "Point Blank",     "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_atk.png",
		"desc": "Hit harder up close"},
	"far_reach":       {"name": "Far Reach",       "family": "pilot",  "rarity": "common",    "max": 5, "pic": "res://icons/st_aim.png",
		"desc": "Hit harder from far away"},
	# defence
	"aegis":           {"name": "Aegis",           "family": "pilot",  "rarity": "uncommon",  "max": 5, "icon": "nav_gear",
		"desc": "More health, wrapped in light"},
	"reinforced_hull": {"name": "Reinforced Hull", "family": "base",   "rarity": "common",    "max": 5, "icon": "chest",
		"desc": "A tougher base, repaired now"},
	"shield_recharge": {"name": "Shield Recharge", "family": "base",   "rarity": "uncommon",  "max": 5, "icon": "chest", "from_level": 4,
		"desc": "The base shield mends itself"},
	"field_medic":     {"name": "Field Medic",     "family": "pilot",  "rarity": "uncommon",  "max": 5, "pic": "res://icons/st_hp.png",
		"desc": "The hero slowly heals"},
	# utility
	"magnet":          {"name": "Magnet",          "family": "pilot",  "rarity": "common",    "max": 5, "icon": "gem",
		"desc": "Pickups fly to you from further"},
	# BASE CARDS (Rudy 2026-11-18): ONE per building, taken ONCE ("max": 1, "bcard"), offered only while
	# that building stands ("building"), from in-fight level 4 ("from_level"), never two in one pick
	# (draw). Each changes what the building DOES; no "+5%" filler. "*pulse" = the Core Pulse is open.
	"reflective_barrier": {"name": "Reflective Barrier", "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "shield_gen", "pic": "res://base/bld_shield_gen.png",
		"desc": "The shield strikes back", "stats": ["Each hit on the shield fires a bolt back"]},
	"field_repairs":      {"name": "Field Repairs",      "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "repair_bay", "pic": "res://base/bld_repair_bay.png",
		"desc": "Kills patch up the shield", "stats": ["2% shield back every 25 kills"]},
	"full_magazine":      {"name": "Full Magazine",      "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "armory", "pic": "res://base/bld_armory.png",
		"desc": "Hit harder while the shield holds", "stats": ["+15% damage while the shield is above 80%"]},
	"low_orbit_care":     {"name": "Low Orbit Care",     "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "medbay", "pic": "res://base/bld_medbay.png",
		"desc": "Heal close to the base", "stats": ["1% health every 2 s close to the base"]},
	"spiked_hull":        {"name": "Spiked Hull",        "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "plating", "pic": "res://base/bld_plating.png",
		"desc": "Enemies that ram the base get blasted", "stats": ["A hit on the base blasts the enemies near it"]},
	"guard_wing":         {"name": "Guard Wing",         "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "hangar", "pic": "res://base/bld_hangar.png",
		"desc": "The Hangar guards the base", "stats": ["The Hangar shoots enemies near the base"]},
	"arc_tether":         {"name": "Arc Tether",         "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "reactor", "pic": "res://base/bld_reactor.png",
		"desc": "Fire faster close to the base", "stats": ["+12% fire rate close to the base"]},
	"target_lock":        {"name": "Target Lock",        "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "radar", "pic": "res://base/bld_radar.png",
		"desc": "The first enemies of a wave are marked", "stats": ["First 3 enemies a wave: every hit crits"]},
	"coolant_vent":       {"name": "Coolant Vent",       "family": "base", "rarity": "epic", "max": 1, "bcard": true, "from_level": 4, "building": "refinery", "pic": "res://base/bld_refinery.png",
		"desc": "Cold air around the base", "stats": ["Enemies near the base slowed 25%"]},
	"core_overload":  {"name": "Core Overload",  "family": "base", "rarity": "epic", "max": 5, "building": "*pulse", "pic": "res://base/core_light.png",
		"desc": "The Core Pulse charges faster"},
	# talent cards (dev197, Talents.CARD_AT): the talent map's 10th / 20th / 30th / 40th node
	# unlocks one each ("talent" = the node); pictures borrow the stat icons until Luna paints them
	"focus_fire":   {"name": "Focus Fire",   "family": "pilot", "rarity": "uncommon", "max": 5, "talent": 10, "pic": "res://icons/st_atk.png",
		"desc": "Steadier, harder shots"},
	"salvage":      {"name": "Salvage",      "family": "pilot", "rarity": "uncommon", "max": 5, "talent": 20, "pic": "res://icons/ic_coin.png",
		"desc": "Enemies drop more coins"},
	"second_wind":  {"name": "Second Wind",  "family": "pilot", "rarity": "epic", "max": 5, "talent": 30, "pic": "res://icons/st_hp.png",
		"desc": "Cheat death once a run"},
	"mirror_shell": {"name": "Mirror Shell", "family": "pilot", "rarity": "epic", "max": 5, "talent": 40, "pic": "res://icons/st_def.png",
		"desc": "Your shots knock enemy fire back"},
	# hero cards (Rudy, dev172): one per hero, offered only while he is on duty ("hero" key).
	# They BUILD UP like every card: pick 1 the basic form, pick 2 more of it, pick 3 (the
	# overcharge) his max specialty. Not a legendary handed over: earned in the run.
	"rook_twin":    {"name": "Twin Trigger",  "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "rook", "pic": "res://gear/ion_weapon_t1.png",
		"desc": "Every few shots fires a twin"},
	"sparks_weld":  {"name": "Arc Weld",      "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "sparks", "pic": "res://gear/scavenger_weapon_t1.png",
		"desc": "Shots arc to nearby enemies"},
	"frost_freeze": {"name": "Deep Freeze",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "frost", "pic": "res://gear/frost_weapon_t1.png",
		"desc": "Icy shots slow enemies down"},
	"hollow_phase": {"name": "Phase Bolts",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "hollow", "pic": "res://gear/void_weapon_t1.png",
		"desc": "Shots phase through enemies"},
	"nyx_mark":     {"name": "Marked Prey",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "nyx", "pic": "res://gear/nightmare_weapon_t1.png",
		"desc": "Sharper crits, more often"},
	"ember_burn":   {"name": "Afterburn",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "ember", "pic": "res://gear/solar_weapon_t1.png",
		"desc": "Shots set enemies burning"},
	# the second six (2026-11-27): one each, built up the same way (battle.gd "THE SECOND SIX")
	"orbit_sight":  {"name": "Long Shot",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "orbit", "pic": "res://gear/ion_weapon_t1.png",
		"desc": "Far-off enemies take more damage"},
	"gizmo_scrap":  {"name": "Loose Screws",  "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "gizmo", "pic": "res://gear/scavenger_weapon_t1.png",
		"desc": "Stray bolts fly off to the side"},
	"tundra_paw":   {"name": "Heavy Paw",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "tundra", "pic": "res://gear/frost_weapon_t1.png",
		"desc": "Heavy shots shove enemies back"},
	"inkwell_stain": {"name": "Ink Stain",    "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "inkwell", "pic": "res://gear/void_weapon_t1.png",
		"desc": "Ink makes enemies take more damage"},
	"mirage_wisp":  {"name": "Fox Wisps",     "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "mirage", "pic": "res://gear/nightmare_weapon_t1.png",
		"desc": "Wisps fly off to hunt enemies"},
	"blaze_fury":   {"name": "Fury",          "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "blaze", "pic": "res://gear/solar_weapon_t1.png",
		"desc": "Close-up enemies take more damage"},
	# wave 1 (2026-12-05): one each, built up the same way (battle.gd "WAVE 1")
	"cinder_salvo": {"name": "Salvo",        "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "cinder", "pic": "res://gear/solar_weapon_t1.png",
		"desc": "Extra bombs for other enemies"},
	"tusk_brr":     {"name": "Snow Tusks",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "tusk", "pic": "res://gear/frost_weapon_t1.png",
		"desc": "Close hits chill and hurt more"},
	"prism_split":  {"name": "Split Beam",   "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "prism", "pic": "res://gear/ion_weapon_t1.png",
		"desc": "More light from every split"},
	"arc_fork":     {"name": "Forked Bolt",  "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "arc", "pic": "res://gear/scavenger_weapon_t1.png",
		"desc": "Lightning jumps further on"},
	"solstice_swarm": {"name": "Star Swarm", "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "solstice", "pic": "res://gear/scavenger_weapon_t1.png",
		"desc": "More motes, quicker"},
	"berg_cold":    {"name": "Glacial Aura", "family": "pilot", "rarity": "uncommon", "max": 5, "hero": "berg", "pic": "res://gear/frost_weapon_t1.png",
		"desc": "A wider, colder aura"},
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
const KIND_NAME := {"off": "Offence", "def": "Defence", "heal": "Healing", "util": "Utility", "hero": "Hero", "base": "Base", "evo": "Evolutions"}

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
	"cinder_salvo": "off", "tusk_brr": "off", "prism_split": "off", "arc_fork": "off", "solstice_swarm": "off", "berg_cold": "off",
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
# "desc" = one short flavour line (what it feels like); "stats" = what you get, with the numbers (WORDING 2026-12-02)
const BONDS := {
	"mirror_dome":    {"name": "Mirror Dome",    "building": "shield_gen", "card": "ricochet",        "desc": "The shield's bolts bounce around", "stats": ["Shield bolts bounce to 3 more enemies"]},
	"overhaul":       {"name": "Overhaul",       "building": "repair_bay", "card": "overdrive",       "desc": "Overdrive repairs the base", "stats": ["5% shield back each time Overdrive fires"]},
	"arsenal_volley": {"name": "Arsenal Volley", "building": "armory",     "card": "burst_fire",      "desc": "The Armory doubles up your fire", "stats": ["Every 4th shot fires twice"]},
	"mending_volley": {"name": "Mending Volley", "building": "medbay",     "card": "split_shot",      "desc": "Side shots heal you", "stats": ["A little health back on each side-shot hit"]},
	"bastion_rounds": {"name": "Bastion Rounds", "building": "plating",    "card": "piercing_rounds", "desc": "Piercing shots push enemies away", "stats": ["Every enemy a shot passes is shoved back"]},
	"carrier_strike": {"name": "Carrier Strike", "building": "hangar",     "card": "drone_barrage",   "desc": "The Hangar launches missiles", "stats": ["4 missiles every 6 s"]},
	"lightning_rod":  {"name": "Lightning Rod",  "building": "reactor",    "card": "chain_spark",     "desc": "Lightning links you to the base", "stats": ["Every 10th shot arcs to the base, hitting all between"]},
	"hunter_net":     {"name": "Hunter Net",     "building": "radar",      "card": "seeker",          "desc": "Marks pass from prey to prey", "stats": ["A marked enemy that dies passes its mark on"]},
	"fallout":        {"name": "Fallout",        "building": "refinery",   "card": "shrapnel",        "desc": "Shards carry fire and frost", "stats": ["Shards pass on the dead enemy's burn or chill"]},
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
	"point_blank": ["Close enemies take +15%", "Close enemies take +30%", "Close enemies take +45%", "Close enemies take +55%", "Close enemies take +70%"],
	"far_reach": ["Far enemies take +12%", "Far enemies take +24%", "Far enemies take +36%", "Far enemies take +45%", "Far enemies take +60%"],
	"frost_rounds": ["Hits slow enemies 15%", "Hits slow enemies 30%", "Hits slow enemies 45%", "Hits slow enemies 50%", "Hits slow enemies 60%"],
	"burst_fire": ["2-shot bursts", "3-shot bursts", "Bursts come faster", "4-shot bursts", "5-shot bursts"],
	"piercing_rounds": ["Shots pierce 1 enemy", "Shots pierce 2 enemies", "Shot damage +6%", "Shots pierce 3 enemies", "Shots pierce 4 enemies, damage +8%"],
	"chain_spark": ["Every 5th shot chains to 1 enemy", "Chains to 2 enemies", "Every 4th shot chains", "Chains to 3 enemies", "Chains to 4 enemies, sparks +50%"],
	"split_shot": ["A side shot every 4th volley", "Every 3rd volley", "2 side shots", "Every 2nd volley", "Side shots hit almost as hard"],
	"seeker": ["Shots curve toward enemies, damage +5%", "Curve harder, damage +5%", "Curve harder, damage +5%", "Curve harder, damage +5%", "Curve hardest, damage +10%"],
	"drone_barrage": ["Drone damage x2", "Drone damage x3", "Drone damage x4", "Drone damage x5", "Drone damage x8"],
	"overdrive": ["30 kills charge 4 s of double-damage shots", "Charges in 25 kills", "Lasts 5.5 s", "Charges in 20 kills", "Lasts 7 s"],
	"ricochet": ["Shots bounce on to 1 more enemy", "Bounce on to 2 enemies", "Bounces keep more of their hit", "Bounce on to 3 enemies", "Bounces lose no damage"],
	"shrapnel": ["A kill throws 4 shards", "Shards hit harder", "6 shards", "Shards hit harder", "8 shards, hit harder"],
	# defense
	"aegis": ["+30 HP", "+30 HP", "+30 HP", "+30 HP", "+40 HP"],
	"reinforced_hull": ["Base shield +30, hull +20", "Base shield +30, hull +20", "Base shield +30, hull +20", "Base shield +30, hull +20", "Base shield +40, hull +25"],
	"shield_recharge": ["Shield heals 1% a second", "Shield heals 2% a second", "Shield heals 3% a second", "Shield heals 3.5% a second", "Shield heals 4.5% a second"],
	"mirror_shell": ["Stopped shots fly back (50%)", "Fly back at 65%", "Fly back at 80%", "Fly back at 90%", "Fly back at full damage"],
	"core_overload": ["Core Pulse recharges 15% faster", "15% faster", "15% faster", "15% faster", "20% faster"],
	# healing
	"field_medic": ["1% health back every 5 s", "Every 4 s", "Every 3 s", "Every 2 s", "Every 1.5 s"],
	"second_wind": ["Once a run: survive a killing hit at 50% HP", "Survive at 60% HP", "Survive at 75% HP", "Survive at 90% HP", "Survive at full HP"],
	# utility
	"magnet": ["Wider magnet, XP +10%", "Wider magnet, XP +10%", "Wider magnet, XP +10%", "Wider magnet, XP +10%", "Much wider magnet, XP +15%"],
	"salvage": ["Enemies drop +15% coins", "+15% coins", "+15% coins", "+15% coins", "+25% coins"],
	# hero cards
	"rook_twin": ["Every 4th shot fires twice", "Every 3rd shot fires twice", "Twins hit 40% harder", "Every 2nd shot fires twice", "Twins hit 80% harder"],
	"sparks_weld": ["Every 3rd shot arcs to 1 enemy", "Arcs to 2 enemies", "Every 2nd shot arcs", "Arcs to 3 enemies", "Every shot arcs"],
	"frost_freeze": ["Hits slow enemies at least 12%", "Hits slow enemies at least 24%", "Hits slow enemies at least 36%", "Hits slow enemies at least 48%", "Hits slow enemies 60%"],
	"hollow_phase": ["Shots pierce 1 enemy", "Shots pierce 2 enemies", "Shot damage +6%", "Shots pierce 3 enemies", "Shots pierce 4 enemies, damage +8%"],
	"nyx_mark": ["Crit rate +8%, crits 15% harder", "Crit rate +8%, crits 15% harder", "Crit rate +8%, crits 15% harder", "Crit rate +8%, crits 15% harder", "Crit rate +10%, crits 40% harder"],
	"ember_burn": ["Hits set enemies burning", "Burns longer and hotter", "Burns longer and hotter", "Burns longer and hotter", "Burns much longer and hotter"],
	"orbit_sight": ["Far enemies take +8% damage", "Far enemies take +16%", "Far enemies take +24%", "Far enemies take +32%", "Far enemies take +45%"],
	"gizmo_scrap": ["Every 5th shot throws a stray bolt", "Every 4th shot", "Stray bolts bounce to a second enemy", "Every 3rd shot", "Stray bolts hit harder"],
	"tundra_paw": ["Every 5th shot hits twice as hard and shoves", "Every 4th shot", "Heavy shots slow their enemy 40%", "Every 3rd shot", "Heavy shots hit 3x"],
	"inkwell_stain": ["Hits coat enemies: +8% damage taken", "Coated enemies take +16%", "Coated enemies slowed at least 15%", "Coated enemies take +24%", "Coated enemies take +34%"],
	"mirage_wisp": ["Every 5th shot looses a seeking wisp", "Every 4th shot", "Wisps hit 25% harder", "Every 3rd shot", "Wisps hit 50% harder"],
	"blaze_fury": ["Close enemies take +10% damage", "Close enemies take +20%", "Close hits knock enemies back", "Close enemies take +30%", "Close enemies take +45%"],
	"cinder_salvo": ["Every 5th shot lobs a second bomb", "Every 4th shot", "Second bombs set enemies burning", "Every 3rd shot", "Second bombs hit as hard"],
	"tusk_brr": ["Close hits slow enemies 15%", "Close hits slow 25%", "Slowed close enemies take +15%", "Close hits slow 35%", "Close hits slow 45%; +25% damage"],
	"prism_split": ["Splits hit 20% harder", "Every hit splits into one more", "Splits fly on through an enemy", "Splits hit 40% harder", "Every hit splits into two more"],
	"arc_fork": ["Lightning jumps to one more enemy", "Jumps hit 20% harder", "Jumps reach 30% further", "Jumps to two more", "Jumps hit 40% harder"],
	"solstice_swarm": ["Every 4th shot wakes a mote", "Motes fire 20% faster", "One more mote at a time (4)", "Every 3rd shot", "Motes hit 40% harder"],
	"berg_cold": ["The aura reaches 15% further", "Enemies in it take +10%", "Enemy shots in it slow down", "The aura reaches 30% further", "Enemies in it take +25%"],
}

# EVOLUTIONS (Rudy 2026-11-17; the table keeps its old name FUSIONS because the fight, the HUD row and the
# pause list already treat its entries as the special gold cards). "parts" = [MAIN card, PARTNER]. The main
# card at its top level plus ONE level of the partner puts EVOLVE in the next pick (battle.gd _fuse).
# PARTNERS RE-CHOSEN 2026-12-02 so each pair tells a small story (a beam that pierces far, a wall of flak
# close by...), and each hero's signature has its own partner instead of all twelve sharing Aegis. The
# trick each main card's old top level gave is now part of its evolution ("+ ..." at the end of the text).
const FUSIONS := {
	"storm_volley":  {"name": "Storm Volley",  "parts": ["burst_fire", "rapid_pulse"], "rarity": "fusion", "max": 1,
		"desc": "A storm of bursts and sweeping bolts", "stats": ["Bursts +1 shot, the last one pierces", "A fan of 11 bolts every 6 s"],
		"stats_shape": {"ball": ["Bursts +1 shot, the last one pierces", "A fan of 11 bolts every 6 s", "+10% fire rate"],
			"boulder": ["Bursts +1 half-strength shell, the last one pierces", "A fan of 11 bolts every 6 s"]}},
	"railstorm":     {"name": "Railshot",      "parts": ["piercing_rounds", "far_reach"], "rarity": "fusion", "max": 1,
		"desc": "A burning beam straight up the sky", "stats": ["A beam every 5 s, held 1.3 s", "Shots +25% for each enemy passed"]},
	"thunder_lance": {"name": "Thunder Lance", "parts": ["chain_spark", "heavy_bolts"], "rarity": "fusion", "max": 1,
		"desc": "Lightning rods that zap everything near", "stats": ["Rods arc to nearby enemies for 2.2 s", "Sparks hit 2x", "Shots pierce 1 more enemy"]},
	"flak_wall":     {"name": "Flak Wall",     "parts": ["split_shot", "point_blank"], "rarity": "fusion", "max": 1,
		"desc": "A wall of flak hangs above you", "stats": ["+2 side shots", "A wall every 8 s for 3.5 s", "Enemies crossing it are hurt and slowed 50%", "Stopped shots fly back at full damage"]},
	"gem_barrage":   {"name": "Hunter Swarm",  "parts": ["seeker", "magnet"], "rarity": "fusion", "max": 1,
		"desc": "Hunters that latch on and drill", "stats": ["Every 4th shot is a hunter", "It drills, then jumps to the next enemy"],
		"stats_shape": {"stream": ["Every 10th shot is a hunter", "It drills, then jumps to the next enemy"]}},
	"guardian_wing": {"name": "Guardian Wing", "parts": ["drone_barrage", "shield_recharge"], "rarity": "fusion", "max": 1,
		"desc": "Two wingmen fly at your side", "stats": ["2 wingmen shoot with you", "Drone damage x1.6", "Shield mends 0.5% a second"]},
	"afterburner":   {"name": "Afterburner",   "parts": ["overdrive", "hair_trigger"], "rarity": "fusion", "max": 1,
		"desc": "A trail of fire behind you", "stats": ["Overdrive +1.5 s, its shots pierce", "Enemies crossing the trail catch fire"]},
	"prism_shot":    {"name": "Prism Shot",    "parts": ["ricochet", "killer_instinct"], "rarity": "fusion", "max": 1,
		"desc": "Bounces split like light", "stats": ["A bounce splits to 2 enemies", "Each split bounces once more"]},
	"cluster_storm": {"name": "Cluster Storm", "parts": ["shrapnel", "heavy_caliber"], "rarity": "fusion", "max": 1,
		"desc": "Shards that hunt and burst", "stats": ["Shards home in on enemies", "Enemies they kill burst too", "Hits shove enemies back"]},
	# the twelve heroes: his own card at its top + his partner = his signature. Each brings a POWER OF HIS OWN (battle.gd
	# SIGNATURE POWERS, SIGP_*; LONGEVITY-MAP.md item 4a, 2026-12-04: it was the same +25% damage, -15% damage taken for all)
	"sig_rook":   {"name": "Crossfire",     "parts": ["rook_twin", "rapid_pulse"], "rarity": "fusion", "max": 1, "desc": "A ring of energy around you", "stats": ["A free 2 s Volley every 5 s", "The ring hurts every enemy inside"]},
	"sig_sparks": {"name": "Storm Coil",    "parts": ["sparks_weld", "heavy_bolts"], "rarity": "fusion", "max": 1, "desc": "A crackling coil around you", "stats": ["Lightning hits 6 enemies every 2 s", "The ring zaps the nearest enemy"]},
	"sig_frost":  {"name": "Absolute Zero", "parts": ["frost_freeze", "frost_rounds"], "rarity": "fusion", "max": 1, "desc": "A ring of deep cold", "stats": ["Slowed enemies take +35% damage", "The ring slows every enemy inside", "Slowed enemies blast when they die"]},
	"sig_hollow": {"name": "Event Horizon", "parts": ["hollow_phase", "field_medic"], "rarity": "fusion", "max": 1, "desc": "A ring that drains enemies to feed you", "stats": ["Every shell bursts twice", "Shots +30% for each enemy passed"]},
	"sig_nyx":    {"name": "Blood Moon",    "parts": ["nyx_mark", "killer_instinct"], "rarity": "fusion", "max": 1, "desc": "A ring that marks your prey", "stats": ["Finishes enemies under 30% health", "Crits hit 25% harder", "Every hit on a marked enemy crits"]},
	"sig_ember":  {"name": "Inferno",       "parts": ["ember_burn", "hair_trigger"], "rarity": "fusion", "max": 1, "desc": "A ring of fire around you", "stats": ["Burning ground on a crowd every 5 s", "Burning enemies spread the fire when they die"]},
	"sig_orbit":  {"name": "Eclipse",       "parts": ["orbit_sight", "far_reach"], "rarity": "fusion", "max": 1, "desc": "A ring that pushes enemies away", "stats": ["Every 4th shot: 2.3x, pierces all", "Shots at the top of the sky always crit"]},
	"sig_gizmo":  {"name": "Scrap Halo",    "parts": ["gizmo_scrap", "magnet"], "rarity": "fusion", "max": 1, "desc": "A whirl of scrap around you", "stats": ["Each gem grabbed flings a bolt", "The ring shakes coins loose", "Stray bolts hit full strength"]},
	"sig_tundra": {"name": "Permafrost",    "parts": ["tundra_paw", "heavy_caliber"], "rarity": "fusion", "max": 1, "desc": "A ring of freezing cold", "stats": ["Ice shell blocks a hit; +30% while up", "The ring freezes enemies now and then", "Heavy shots freeze what they hit"]},
	"sig_inkwell": {"name": "Deep Ink",     "parts": ["inkwell_stain", "aegis"], "rarity": "fusion", "max": 1, "desc": "A ring of ink around you", "stats": ["Coated enemies burst when they die", "Coated enemies cannot shoot (not bosses)"]},
	"sig_mirage": {"name": "Fox Lights",    "parts": ["mirage_wisp", "seeker"], "rarity": "fusion", "max": 1, "desc": "A ring of fox fire around you", "stats": ["A fox-fire twin fires at 60%", "The ring sends wisps at enemies", "Each wisp jumps to a second enemy"]},
	"sig_blaze":  {"name": "Corona",        "parts": ["blaze_fury", "point_blank"], "rarity": "fusion", "max": 1, "desc": "A blazing ring of pride", "stats": ["Every 15 kills: a free Roar", "+5% damage per enemy in the ring (up to +25%)", "Close hits set enemies alight"]},
	# wave 1 (2026-12-05; battle.gd SIGP_CINDER / SIGP_TUSK / SIGP_PRISM)
	"sig_cinder": {"name": "Bombardment",   "parts": ["cinder_salvo", "shrapnel"], "rarity": "fusion", "max": 1, "desc": "A ring of smouldering fire", "stats": ["A big firebomb on the thickest crowd every 6 s", "The ring sets enemies smouldering", "Second bombs hit full strength"]},
	"sig_tusk":   {"name": "Iceberg",       "parts": ["tusk_brr", "reinforced_hull"], "rarity": "fusion", "max": 1, "desc": "A ring of hard cold", "stats": ["A free small barge every 8 s", "The ring shoves enemies back", "Close hits freeze now and then"]},
	"sig_prism":  {"name": "Spectrum",      "parts": ["prism_split", "split_shot"], "rarity": "fusion", "max": 1, "desc": "A ring of broken light", "stats": ["Every 5th shot splits into five", "The ring dazzles enemies inside", "Splits fly on through an enemy"]},
	# (builder B; battle.gd SIGP_ARC / SIGP_SOLSTICE / SIGP_BERG)
	"sig_arc":    {"name": "Thunderhead",   "parts": ["arc_fork", "chain_spark"], "rarity": "fusion", "max": 1, "desc": "A crackling storm ring", "stats": ["Every 7 s lightning strikes the toughest enemy and jumps on", "The ring slows enemies inside", "His bolts jump to one more enemy"]},
	"sig_solstice": {"name": "Nebula",      "parts": ["solstice_swarm", "burst_fire"], "rarity": "fusion", "max": 1, "desc": "A ring of drifting starlight", "stats": ["A mote wakes by itself every 5 s", "The ring slows enemies inside", "Mote sparks jump to a second enemy"]},
	"sig_berg":   {"name": "Ice Age",       "parts": ["berg_cold", "piercing_rounds"], "rarity": "fusion", "max": 1, "desc": "A ring of ancient cold", "stats": ["Every 9 s the aura freezes what is in it", "The ring chills enemies inside", "The aura reaches 20% further"]},
}

# AN OFFENSIVE CARD READS DIFFERENTLY PER WEAPON (agreed with Rudy 2026-11-13). Keyed by the shot
# shape of the weapon in hand (Shots.SHAPE: ball = twin pistols, stream = rifle, boulder = launcher;
# the pistol s pellet uses the plain lines above). battle.gd does the same split in _fire.
const CLASS_STEPS := {
	"ricochet": {"stream": ["Every 3rd stream shot bounces to 1 more enemy", "Bounces on to 2 enemies", "Bounces keep more of their hit", "Bounces on to 3 enemies", "Bounces lose no damage"]},
	"burst_fire": {
		"ball": ["Both pistols throw a 2nd ball", "A 3rd ball each volley", "Volleys come faster", "A 4th ball each volley", "A 5th ball each volley"],
		"stream": ["The stream surges: fire rate +48%", "Fire rate +19% more", "Fire rate +9% more", "Fire rate +13% more", "Fire rate +8% more"],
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

# FLAVOUR + NUMBERS (Rudy 2026-12-02): every card shows ONE short line saying what it is in feel ("desc",
# no numbers), and under it a small, quiet list of what you actually get, with the real numbers.
static func flavour(id: String) -> String:
	return String(def(id).get("desc", ""))

# what this pick gives (lvl = the level the card has now, so the pick takes it to lvl + 1); an
# evolution, a bond or a once-only card lists its own "stats"
static func stats(id: String, lvl: int = 0, shape: String = "") -> Array:
	var d := def(id)
	if d.has("stats_shape") and Dictionary(d.stats_shape).has(shape):   # an evolution that works differently on this weapon
		return Array(d.stats_shape[shape])
	if d.has("stats"):
		return Array(d.stats)
	if is_bld(id) or is_bevo(id):
		return []
	if LEVELS.has(id) or CLASS_STEPS.has(id):
		return [pick_text(id, lvl, shape)]
	return []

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

# an evolution this hero can work toward now: open at his level and, a signature, his own. No hero named
# (hero "") = any hero, as before. (Sweep 2026-12-02: the partner badge and the extra draw weight used to
# point at evolutions still locked for his level, e.g. Flak Wall for a Lv.12 Rook, which evos_ready never offers.)
static func within_reach(f: String, hero: String, hero_level: int) -> bool:
	if unlock_level(f) > hero_level:
		return false
	return hero == "" or not f.begins_with("sig_") or f == "sig_" + hero

# the evolution a card is the PARTNER of, whose main card is already held ("" when none): the badge on a
# pick card that says "this pairs with what you have"
static func partner_for(id: String, levels: Dictionary, hero: String = "", hero_level: int = 99) -> String:
	for f in FUSIONS:
		if String(FUSIONS[f].parts[1]) == id and not levels.has(f) and int(levels.get(String(FUSIONS[f].parts[0]), 0)) > 0 and within_reach(String(f), hero, hero_level):
			return f
	return ""

# A card you already hold comes up more often, and so does the partner of an offensive card you
# hold: with about 19 picks a stage, a build has to be able to come together.
static var EVO_MAIN_W := 3.0      # (dials for the simulator: SIM_EVO_MAIN_W / SIM_EVO_PARTNER_W)
static var EVO_PARTNER_W := 4.0
# ---- AIM FOR THIS (DECISION 10.i, 10 Dec; REVIEW-q_aim.md). ONE evolution a hero can be marked as the player's aim in
# the card book (hero_cards.gd). In a fight the two cards of that recipe, its MAIN card and its PARTNER, are offered
# more often: their draw weight x AIM_W, on top of everything else (EVO_MAIN_W, EVO_PARTNER_W and the rest stay as
# they are). A PREFERENCE, NEVER A GUARANTEE: nothing is dealt into a slot, no level or rule is skipped; the weight
# only counts while the card is still NEEDED for the recipe (the main card under its evolution level, the partner
# not yet taken) and the evolution is one this hero can be offered now (within_reach) and has not taken.
# Save "evo_aim": {<hero id>: <evolution id>}.
static var AIM_W := 1.6           # how much more often the aimed recipe's two cards come up (simulator: SIM_AIM_W)
const AIM_KEY := "evo_aim"
static var AIM_TEST := ""         # the simulator's aim (SIM_AIM; "sig" = the hero's own signature): read instead of the save when set

# may this hero aim at this evolution: a shared one, or his own signature
static func aim_ok(id: String, hero: String) -> bool:
	return FUSIONS.has(id) and (not id.begins_with("sig_") or id == "sig_" + hero)

# the evolution this hero aims for ("" = none)
static func aim_of(save: Dictionary, hero: String) -> String:
	if AIM_TEST != "":
		var t: String = ("sig_" + hero) if AIM_TEST == "sig" else AIM_TEST
		return t if aim_ok(t, hero) else ""
	var all = save.get(AIM_KEY, {})
	if typeof(all) != TYPE_DICTIONARY:
		return ""
	var got = (all as Dictionary).get(hero, "")   # (rv_q_aim: a record that is not a name, e.g. a number in a damaged save, is no aim: String(7) is a script error, and this is read at a fight's start)
	var id: String = got if typeof(got) == TYPE_STRING else ""
	return id if aim_ok(id, hero) else ""

# the save's aims with this hero's set to `id` ("" or the one he already has = cleared: one aim a hero, a toggle),
# for the caller to write back under AIM_KEY
static func aim_put(save: Dictionary, hero: String, id: String) -> Dictionary:
	var v = save.get(AIM_KEY, {})
	var all: Dictionary = (v as Dictionary).duplicate() if typeof(v) == TYPE_DICTIONARY else {}
	var had = all.get(hero, "")
	if id == "" or (typeof(had) == TYPE_STRING and String(had) == id) or not aim_ok(id, hero):
		all.erase(hero)
	else:
		all[hero] = id
	return all

# is `id` a card of the aimed recipe that the recipe still needs (the main card under its level, the partner not taken)
static func aim_needs(id: String, aim: String, levels: Dictionary) -> bool:
	if aim == "" or not FUSIONS.has(aim) or levels.has(aim):
		return false
	var parts: Array = FUSIONS[aim].parts
	if id == String(parts[0]):
		return CARDS.has(id) and int(levels.get(id, 0)) < evo_level(id)
	return id == String(parts[1]) and int(levels.get(id, 0)) == 0

static func _weight(levels: Dictionary, id: String, hero: String = "", hero_level: int = 99, aim: String = "") -> float:
	var w := float(WEIGHTS[CARDS[id].rarity])
	if aim != "" and within_reach(aim, hero, hero_level) and aim_needs(id, aim, levels):
		w *= AIM_W
	# EVOLUTIONS WITHIN REACH (2026-12-02: with the main card + partner rule the test player took about 0.3 evolutions a
	# fight where the stages were tuned for 4 to 6): a main card he has started comes back more often, and so does
	# the partner of a main card he holds (battle _offer also deals that partner once the main card is at its top).
	# Only for an evolution he can be offered at his level (within_reach).
	if int(levels.get(id, 0)) > 0:
		w *= 3.0 if type_of(id) == "off" else 1.6
		var ev := evolves_to(id)
		if ev != "" and not levels.has(ev) and within_reach(ev, hero, hero_level):
			w *= EVO_MAIN_W
	elif partner_for(id, levels, hero, hero_level) != "":
		w *= EVO_PARTNER_W
	return w

# Pick `count` distinct cards from the pool, weighted by rarity, skipping maxed ones.
# run_level: cards with "from_level" only show up from that run level on.
# mounted: the turret types on the base (turret cards need theirs). hero: the hero on duty
# (his own card only shows up for him).
static func draw(levels: Dictionary, count: int = 3, rng: RandomNumberGenerator = null, run_level: int = 99, has_turret: bool = true, mounted: Array = [], hero: String = "", talents: int = 99, hero_level: int = 99, aim: String = "") -> Array:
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
			total += _weight(levels, id, hero, hero_level, aim)
		var r := rng.randf() * total
		var chosen: String = pool[pool.size() - 1]
		for id in pool:
			r -= _weight(levels, id, hero, hero_level, aim)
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

# ------------------------------------------------------------------ THE EVOLUTION COLLECTION (key evobook, 9 Dec;
# DESIGN-DECISIONS N1, REVIEW-evobook.md). A RECORD only: which evolutions the player has taken in a fight, how
# often, and with which hero. Save "evo_found": {<evolution id>: {<hero id>: times}}. No reward, no currency, no
# unlock hangs on it; the card book (hero_cards.gd) shows it. An old save has no such record (it only ever counted
# evolutions, stats.evolutions, never which ones), so its collection starts empty.
const EVO_FOUND := "evo_found"

# the record as it stands in a save (a copy, safe to change)
static func evo_found(save: Dictionary) -> Dictionary:
	var v = save.get(EVO_FOUND, {})
	return (v as Dictionary).duplicate(true) if typeof(v) == TYPE_DICTIONARY else {}

# the fight took evolution `id` with `hero`: the record with that take added, for the caller to write back
static func evo_note(save: Dictionary, id: String, hero: String) -> Dictionary:
	var rec := evo_found(save)
	if not FUSIONS.has(id):
		return rec
	var by: Dictionary = {}
	if typeof(rec.get(id)) == TYPE_DICTIONARY:
		by = rec[id]
	var who := hero if hero != "" else "?"
	by[who] = int(by.get(who, 0)) + 1
	rec[id] = by
	return rec

# how many times `id` was taken: by anyone (hero ""), or by that hero
static func evo_times(rec: Dictionary, id: String, hero: String = "") -> int:
	var by = rec.get(id)
	if typeof(by) != TYPE_DICTIONARY:
		return 0
	var d: Dictionary = by
	if hero != "":
		return int(d.get(hero, 0))
	var n := 0
	for k in d:
		n += int(d[k])
	return n

# how many of `ids` (none given = every evolution in the game) are discovered: by anyone, or by that hero
static func evo_count(rec: Dictionary, ids: Array = [], hero: String = "") -> int:
	var all: Array = ids if not ids.is_empty() else FUSIONS.keys()
	var n := 0
	for id in all:
		if FUSIONS.has(String(id)) and evo_times(rec, String(id), hero) > 0:
			n += 1
	return n
