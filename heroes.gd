class_name Heroes
extends RefCounted
# HEROES (Rudy, 2026-11-05; DESIGN-heroes.md): the player collects complete characters
# instead of armour pieces. A hero has a RARITY (how rare he is to find: Common .. Legendary), an
# ELEMENT (what he shoots: strong or weak against enemy families), a signature weapon (the
# one gear slot that stays), a passive, a LEVEL (coins) and a TIER (shards: his evolved
# looks). Heroes are BOUGHT, not handed out by stage: coins + parts ("elements": Alloy,
# Cells, Cores), or crystals as the shortcut; a few are also gated by a stage; real-money
# packs come with Store 2.0. Element ids are the old set ids so every colour, weapon and
# thruster in GearData.SETS carries over.
# Save "hero": {"selected": id, "owned": [ids], "levels": {id: n}, "def": {id: n}, "tiers": {id: n},
# "shards": {id: n}}. An old save with no "hero" block is converted once (migrate): coins
# spent on the five armour pieces become Rook's level, armour copies become Rook shards.
# The old gear block stays untouched, so the change can be undone.

const ELEMENTS := {
	"ion":       {"name": "Laser",    "short": "LSR"},   # shown as Laser since 2026-12-03 (Rudy; was "Energy"); the id stays "ion" so saves keep working
	"scavenger": {"name": "Electric", "short": "ELC"},
	"frost":     {"name": "Ice",      "short": "ICE"},
	"void":      {"name": "Void",     "short": "VOID"},
	"nightmare": {"name": "Dark",     "short": "DARK"},
	"solar":     {"name": "Fire",     "short": "FIRE"},
}
# enemy families by planet (area index) until the real families exist (queue item 17)
const FAMILIES := [
	{"name": "Hive insects",    "weak": "solar",     "resist": "frost"},
	{"name": "Scrap machines",  "weak": "scavenger", "resist": "void"},
	{"name": "Magma creatures", "weak": "frost",     "resist": "solar"},
	{"name": "Crystal shards",  "weak": "void",      "resist": "scavenger"},
	{"name": "Plasma beings",   "weak": "nightmare", "resist": "ion"},   # (was frost until 2026-11-30: Ice was resisted on two planets and Energy on none; now each element is the weakness of one planet and resisted on one)
	{"name": "Sentinel AI",     "weak": "ion", "resist": "nightmare"},
]
const WEAK_MULT := 1.20     # (was 1.35 until 2026-12-01. Rudy: the right element is "a little bit of a boost"; a favourite hero who is levelled enough must still win everywhere)
const RESIST_MULT := 1.0    # NO "WEAK HERE" (Rudy + Luna 2026-12-07, SETTLED-2026-12-07.md): an element is a bonus or standard,
                            # never a tax on a favourite hero. Was 0.90 (0.75 before that); element_mult no longer reads it
                            # and FAMILIES' "resist" is unused data (tools/dev/elements_sim.gd still names it).

# RARITY AND STARS APART (HERO-PROGRESSION-PLAN.md sections 3, 4, 12; Rudy approved 2026-12-03).
# RARITY = how rare a hero is to FIND. Fixed per hero (ROSTER "rarity" 1..5), never changes. Shown as
# the colour of his roster ring and a chip on his page ("Rare hero"); never on the star ladder.
# A rarer hero ARRIVES a little further up the star ladder ("arrive": Rare and Epic at 2 stars,
# Legendary at 3; he still starts at Lv.1) and has a small EDGE to attack and health that is biggest
# when he arrives and falls in a straight line to red 5 ("edge" = [at his arrive star, at red 5]).
# "slots" = the hero chip slots he arrives with (hero chips are build step 6; kept here for it).
const RARITIES := [
	{"key": "common",    "name": "Common",    "color": Color(0.72, 0.78, 0.88), "arrive": 1, "edge": [0.0, 0.0],   "slots": 1},
	{"key": "uncommon",  "name": "Uncommon",  "color": Color(0.45, 0.95, 0.5),  "arrive": 1, "edge": [0.04, 0.01], "slots": 1},
	{"key": "rare",      "name": "Rare",      "color": Color(0.25, 0.75, 1.0),  "arrive": 2, "edge": [0.07, 0.02], "slots": 1},
	{"key": "epic",      "name": "Epic",      "color": Color(0.71, 0.55, 1.0),  "arrive": 2, "edge": [0.11, 0.04], "slots": 2},
	{"key": "legendary", "name": "Legendary", "color": Color(1.0, 0.8, 0.3),    "arrive": 3, "edge": [0.13, 0.05], "slots": 2},
]
# the start step each hero had BEFORE rarity and stars were split (the old ROSTER "grade"): only the
# old-save star step reads it (convert_stars, SaveIO save version 2)
const OLD_GRADE := {"rook": 1, "sparks": 1, "frost": 2, "hollow": 3, "nyx": 4, "ember": 4,
	"orbit": 1, "gizmo": 1, "tundra": 2, "inkwell": 3, "mirage": 4, "blaze": 4}
# THE STAR LADDER (section 4): shown as stars only, gold 1-5 then red 1-5 (Gates.step_name). Each star
# raises the level cap by 10 and the power (Gates), and some stars unlock a hero power-up:
#   2 stars    his passive x1.5          3 stars    +1 free card refresh every run
#   4 stars    starts every run with his hero card (level 1)
#   5 stars    the evolved look, passive x2          red 1-4  the red aura, +12% power a star
#   red 5      passive x3
const STEP_PERKS := {2: "Passive x1.5", 3: "+1 free card refresh every run", 4: "Starts each run with his hero card",
	5: "Evolved look  ·  passive x2", 6: "Red aura", 10: "Passive x3"}
const PASSIVES := {
	"rook":   {"stat": "gem_xp",      "base": 0.15, "text": "Gem XP +%d%%"},
	"sparks": {"stat": "coins",       "base": 0.20, "text": "Coins +%d%%"},
	"frost":  {"stat": "chill",       "base": 0.15, "text": "Shots chill %d%%"},
	"hollow": {"stat": "pierce",      "base": 5.0,  "text": "Every %s bolt pierces"},
	"nyx":    {"stat": "crit_rate",   "base": 0.05, "text": "Crit rate +%d%%"},
	"ember":  {"stat": "hp_mult",     "base": 0.20, "text": "Max HP +%d%%"},
	# THE SECOND SIX (2026-11-27): one more hero per element, each with his own way of fighting
	"orbit":   {"stat": "far_sight", "base": 0.20, "text": "+%d%% damage to enemies in the top half of the sky"},
	"gizmo":   {"stat": "coins",     "base": 0.10, "text": "Coins +%d%%; gems fly in from further and each one charges his ability"},   # (2026-11-30: was coins +15% and the wider pickup only, which read as Sparks' passive again; now he is the one who flies THROUGH the gems)
	"tundra":  {"stat": "def",       "base": 0.15, "text": "Damage taken -%d%%"},
	"inkwell": {"stat": "arms",      "base": 0.40, "text": "Every 4th volley: two side shots at %d%%"},
	"mirage":  {"stat": "dodge",     "base": 0.12, "text": "%d%% of enemy hits miss"},
	"blaze":   {"stat": "pride",     "base": 0.05, "text": "+%d%% damage per 10 kills in a streak (5 steps)"},
	# WAVE 1 OF THE NEW HEROES (SETTLED-2026-12-05.md; REVIEW-new-heroes-wave1.md)
	"cinder":  {"stat": "blast",     "base": 0.15, "text": "Blasts reach +%d%% further"},
	"tusk":    {"stat": "brawl",     "base": 0.12, "text": "Close enemies take +%d%% damage"},
	"prism":   {"stat": "facet",     "base": 0.12, "text": "Slowed, burning or dazzled enemies take +%d%%"},
	"arc":     {"stat": "shock",     "base": 0.15, "text": "His lightning slows what it jumps to %d%%"},
	"solstice": {"stat": "motes",    "base": 0.20, "text": "Her motes hit +%d%% harder"},
	"berg":    {"stat": "aura",      "base": 0.15, "text": "Enemies in his frost aura slowed %d%%"},
}
const ORDINAL := {2: "2nd", 3: "3rd", 4: "4th", 5: "5th"}
# HERO ABILITIES (2026-11-10): one big move each on a cooldown (battle _use_ability, the button
# bottom left). The cooldown shortens two seconds per rarity step.
const ABILITIES := {
	# WORDING (Rudy 2026-12-02): "text" = one short flavour line, "stats" = what you get with the numbers,
	# shown small under it (no upgrades bought; battle.gd _ability_effect / _hk_ability hold the numbers)
	"rook":   {"name": "Volley",      "text": "A burst of rapid fire", "stats": ["4 s at 2.5x fire rate"]},
	"sparks": {"name": "Overload",    "text": "Lightning leaps from enemy to enemy", "stats": ["Hits the 8 nearest enemies", "7x a shot's damage each"]},
	"frost":  {"name": "Whiteout",    "text": "Freezes the whole sky", "stats": ["Enemies frozen 3 s", "A boss is slowed instead"]},
	"hollow": {"name": "Phase Storm", "text": "Shots that pass through everything", "stats": ["5 s of shots that pierce every enemy", "+43% fire rate"]},
	"nyx":    {"name": "Execute",     "text": "Finishes the weak, marks the rest", "stats": ["Enemies under 40% health fall", "The rest are marked 6 s: every hit crits"]},
	"ember":  {"name": "Firestorm",   "text": "Sets the whole sky on fire", "stats": ["Every enemy burns for 4 s", "3 patches of burning ground"]},
	"orbit":   {"name": "Night Watch",  "text": "Every shot becomes a piercing ray", "stats": ["6 s of shots that pierce and always crit"]},
	"gizmo":   {"name": "Junk Storm",   "text": "Scrap rains over the whole sky", "stats": ["4 s of falling scrap"]},
	"tundra":  {"name": "Avalanche",    "text": "A wall of snow sweeps up the sky", "stats": ["Shoves enemies back", "3x a shot's damage each"]},
	"inkwell": {"name": "Ink Cloud",    "text": "A cloud that blinds every enemy", "stats": ["4 s: enemies cannot shoot (not bosses)", "Enemies slowed 35%"]},
	"mirage":  {"name": "Mirror Image", "text": "Two phantom copies fight beside him", "stats": ["6 s, 2 copies", "Each copy fires at half strength"]},
	"blaze":   {"name": "Roar",         "text": "A shockwave of fire", "stats": ["Shoves enemies back, stuns 1.5 s", "Sets them burning for 4 s"]},
	"cinder":  {"name": "Carpet Bomb",  "text": "A string of firebombs across the sky", "stats": ["8 bombs, 3x a shot's damage each", "Sets them burning for 3 s"]},
	"tusk":    {"name": "Tusk Charge",  "text": "An icy shoulder-barge up his lane", "stats": ["Knocks enemies back, stuns 1 s", "4x a shot's damage each"]},
	"prism":   {"name": "Kaleidoscope", "text": "Every hit splits into a fan of light", "stats": ["5 s: every hit splits into 3", "Splits dazzle what they hit"]},
	"arc":     {"name": "Storm Net",    "text": "A net of lightning holds the nearest enemies", "stats": ["The 10 nearest held 2 s (a boss slowed)", "5x a shot's damage each"]},
	"solstice": {"name": "Constellation", "text": "Every mote at once, firing twice as fast", "stats": ["6 s: all her motes, twice as fast"]},
	"berg":    {"name": "Glacier",      "text": "His aura doubles and turns shots to ice", "stats": ["5 s: the aura twice as wide", "Enemy shots in it shatter"]},
}
const ABILITY_CD := 40.0
const ABILITY_FLOOR := 0.5   # = battle.gd ABILITY_FLOOR (the base and the Lab at most halve the wait)
# the abilities that strike at once (no Volley-like run on battle.gd _ult_live): Long Burst (hero_chips.gd) makes
# theirs hit harder and their effects (freeze, burn, mark, stun, cloud, storm) last longer instead
const INSTANT_ABILITY := ["sparks", "frost", "nyx", "ember", "gizmo", "tundra", "inkwell", "blaze", "cinder", "tusk", "arc"]

static func timed_ability(id: String) -> bool:
	return not INSTANT_ABILITY.has(id)

static func ability_cd(star: int) -> float:
	return maxf(ABILITY_CD - 2.0 * (star - 1), 22.0)

# COOLDOWNS FROM LEVELLING (Rudy 2026-12-02: "cooldown level ups ... from levelling up weapon, hero,
# buildings, drone ... I wouldn't want it as a card"). Small, readable cuts earned in the menus:
#   hero:   -2% ability wait at every 10th hero level (Lv.10, 20 ... 100: -20% at the top)
#   weapon: -5% ability wait once the weapon reaches Lv.15 (one milestone)
#   Reactor (Base): -2% Core Pulse wait a building level (Base.pulse_cut), on top of its ability line
#   drone:  -0.5% Core Pulse wait a drone level (DroneData.pulse_cut, -10% at Lv.20)
# Only these NEW levelling cuts are capped: CD_NEW_CAP off each wait at most (hero + weapon reach 25%,
# Reactor + drone 28%). What the Lab, the Star Chart, the Reactor's ability line and themes give is never taken back.
const CD_HERO_EVERY := 10
const CD_HERO_PER := 0.02
const CD_WEAPON_LV := 15
const CD_WEAPON := 0.05
const CD_NEW_CAP := 0.3

static func cd_cut_hero(lv: int) -> float:
	return CD_HERO_PER * float(floori(float(lv) / float(CD_HERO_EVERY)))

static func cd_cut_weapon(wlv: int) -> float:
	return CD_WEAPON if wlv >= CD_WEAPON_LV else 0.0

# "Ability wait -4%" (the line the pages show; "" when there is nothing yet)
static func cd_line(cut: float, what: String = "Ability wait") -> String:
	return "%s -%s%%" % [what, ("%.1f" % (cut * 100.0)).trim_suffix(".0")] if cut > 0.0 else ""

# THE TOTAL for the hero's Stats sheet: both waits in seconds as a fight starts, the way battle.gd works
# them out from the menu kit (the hero, his weapon, the base, the Lab, the Star Chart, the drone; not
# cards, Expedition boosts or twists). `pulse_cd` = battle.gd PULSE_CD. Returns {ability, ability_base,
# pulse, pulse_base}. (Starfall's Nova Burst waits longer on top: battle.gd NOVA_WAIT_K.)
static func cd_total(save: Dictionary, pulse_cd: float) -> Dictionary:
	var gs := stats(save)
	var bs := Base.stats(save)
	var b := Base.read(save)
	var fx := Base.theme_bonus_for(bs.on)
	var lab := Research.bonus(save)   # the Research Tree: Workshops (every building a little more) and the Core Pulse nodes, as the fight reads them
	# (one building has the "ability" stat; the fight's _bld_apply multiplies its amount by the Workshops before _ult_cd /= 1 + a)
	var ab := float(gs.ability_cd) / (1.0 + float(bs.ability) * (1.0 + float(lab.bld))) * (1.0 - clampf(float(fx.ult), 0.0, 0.6)) / (1.0 + float(lab.ability))
	ab = maxf(ab, float(gs.ability_cd) * ABILITY_FLOOR)   # as battle.gd: the buildings, their themes and the Lab never cut more than half
	var pm := 1.0
	for id in bs.on:
		pm *= 1.0 - clampf(Base.pulse_cut(String(id), maxi(Base.level(b, String(id)), 1)) * (1.0 + float(lab.bld)), 0.0, CD_NEW_CAP)
	pm /= 1.0 + float(lab.pulse)
	pm *= 1.0 - clampf(float(fx.pulse), 0.0, 0.6)
	if DroneData.open(save):
		pm *= 1.0 - DroneData.pulse_cut(int(DroneData.read(save).level))   # (the saved level, as the fight reads it; eff_level waits: REVIEW-sweep-data.md)
	var ab_base := float(gs.ability_base)
	return {"ability": ab, "ability_base": ab_base, "pulse": pulse_cd * pm, "pulse_base": pulse_cd}

# how much stronger the passive is at this step
static func passive_mult(star: int) -> float:
	return 3.0 if star >= Gates.MAX_STAR else (2.0 if star >= Gates.GOLD else (1.5 if star >= 2 else 1.0))

# Hollow's piercing bolt comes round sooner: every 5th, 4th, 3rd, 2nd
static func pierce_every(star: int) -> int:
	return 2 if star >= Gates.MAX_STAR else (3 if star >= Gates.GOLD else (4 if star >= 2 else 5))

# Frost's slow: 15%, then +5 / +10 / +20 points
static func chill_bonus(star: int) -> float:
	return 0.1 * (passive_mult(star) - 1.0)

# the passive in words at this step ("Gem XP +22%")
static func passive_text(id: String, star: int) -> String:
	if not PASSIVES.has(id):
		return ""
	var p: Dictionary = PASSIVES[id]
	if String(p.stat) == "pierce":
		return String(p.text) % String(ORDINAL[pierce_every(star)])
	if String(p.stat) == "chill":
		return String(p.text) % roundi((float(p.base) + chill_bonus(star)) * 100.0)
	return String(p.text) % roundi(float(p.base) * passive_mult(star) * 100.0)

# what reaching `star` unlocks, in a few words (every step: +10 levels and more power)
static func step_perk(star: int) -> String:
	return String(STEP_PERKS.get(star, "Power +%d%%" % roundi((Gates.RED_STEP if Gates.is_red(star) else Gates.GOLD_STEP) * 100.0)))

# "cost" / "crystals" / "premium" = the old coin and crystal prices, unused since heroes unlock by shards (UNLOCK_SHARDS);
# "stage" (optional) = must have cleared that stage first (a few are gated, most are not);
# "build" (Rudy): small heroes are drawn smaller and move faster, bulky ones slower but
# tougher ("tough" = hit recovery now; a DEF stat once the pilot is on HP, DESIGN-heroes.md)
const ROSTER := {
	"rook":   {"name": "Rook", "title": "Cadet of the Starhold Guard", "element": "ion", "rarity": 1,
		"weapon": "ion_weapon", "passive": "Gem XP +15%", "look": "pilot",
		"cost": {}, "crystals": 0, "build": {"scale": 1.0, "speed": 1.0, "tough": 1.0},
		"blurb": "The pilot who held the first dome. Learns fast."},
	"sparks": {"name": "Sparks", "title": "Junkyard maintenance unit", "element": "scavenger", "rarity": 1,
		"weapon": "scavenger_weapon", "passive": "Coins +20%", "look": "sparks",
		"cost": {"coins": 2500, "alloy": 12}, "crystals": 60, "build": {"scale": 0.9, "speed": 1.15, "tough": 0.9},
		"blurb": "A scrap-belt robot that fixes things by welding them to other things."},
	"frost":  {"name": "Cpt. Frost", "title": "Captain Frost, penguin, decorated", "element": "frost", "rarity": 3,
		"weapon": "frost_weapon", "passive": "Shots chill", "look": "frost",
		"cost": {"coins": 8000, "alloy": 20, "cell": 6}, "crystals": 160, "build": {"scale": 1.12, "speed": 0.88, "tough": 1.25},
		"blurb": "Took the suit from a bigger pilot. Keeps the medals."},
	"hollow": {"name": "Hollow", "title": "What is left of a pilot", "element": "void", "rarity": 4,
		"weapon": "void_weapon", "passive": "Every 5th bolt pierces", "look": "hollow",
		"cost": {"coins": 18000, "cell": 12, "core": 2, "ess_void": 3}, "crystals": 320, "build": {"scale": 0.95, "speed": 1.1, "tough": 0.85},
		"blurb": "Nobody remembers his ship. He does not either."},
	"nyx":    {"name": "Nyx", "title": "Night huntress", "element": "nightmare", "rarity": 4,
		"weapon": "nightmare_weapon", "passive": "Crit rate +5%", "look": "nyx",
		"cost": {"coins": 40000, "cell": 20, "core": 6, "ess_nightmare": 6}, "crystals": 650, "stage": 20, "build": {"scale": 0.9, "speed": 1.2, "tough": 0.9},
		"blurb": "Sees the weak spot before the enemy knows it has one."},
	"ember":  {"name": "Ember", "title": "Dragon-kin, flight harness", "element": "solar", "rarity": 5,
		"weapon": "solar_weapon", "passive": "Max HP +20%", "look": "ember",
		"cost": {"coins": 40000, "alloy": 40, "cell": 20, "core": 6, "ess_solar": 6}, "crystals": 650, "stage": 30, "premium": true, "build": {"scale": 1.15, "speed": 0.85, "tough": 1.3},   # premium (Gates): crystals only
		"blurb": "Breathes fire instead of carrying a jetpack. Cheaper."},
	# THE SECOND SIX (2026-11-27): one more per element, so every element has two heroes who fight
	# differently. "color" = his OWN colour (shots, the tint on his stand-in figure); "role" = one word.
	# No art yet: each borrows the figure of the first hero of his element (ART_OF) until Luna paints him. (PATCH: the raccoon, id "gizmo" in code and file names; renamed 2026-11-28 so he shares no name with a film creature.)
	"orbit":  {"name": "Orbit", "title": "Owl, long-range scout", "element": "ion", "rarity": 3, "role": "Sniper",
		"weapon": "ion_weapon", "passive": "Far enemies take +20% damage", "look": "orbit", "color": Color(1.0, 0.9, 0.5),
		"cost": {"coins": 3000, "alloy": 14}, "crystals": 70, "build": {"scale": 0.95, "speed": 1.0, "tough": 0.85},
		"blurb": "Sees the whole sky at once and picks the one enemy that matters."},
	"gizmo":  {"name": "Patch", "title": "Raccoon tinkerer", "element": "scavenger", "rarity": 2, "role": "Collector",
		"weapon": "scavenger_weapon", "passive": "Gems charge his ability", "look": "gizmo", "color": Color(1.0, 0.62, 0.28),
		"cost": {"coins": 4500, "alloy": 18}, "crystals": 90, "build": {"scale": 0.9, "speed": 1.15, "tough": 0.9},
		"blurb": "Throws whatever is in the pack. Picks it all up again afterwards."},
	"tundra": {"name": "Tundra", "title": "Polar bear in heavy plate", "element": "frost", "rarity": 2, "role": "Tank",
		"weapon": "frost_weapon", "passive": "Damage taken -15%", "look": "tundra", "color": Color(0.6, 0.76, 1.0),
		"cost": {"coins": 10000, "alloy": 24, "cell": 8}, "crystals": 190, "build": {"scale": 1.25, "speed": 0.8, "tough": 1.45},
		"blurb": "Slow to get anywhere. Slower to move once he is there."},
	"inkwell": {"name": "Inkwell", "title": "Octopus in a glass-domed walker", "element": "void", "rarity": 2, "role": "Controller",
		"weapon": "void_weapon", "passive": "Side shots every 4th volley", "look": "inkwell", "color": Color(0.25, 0.88, 0.8),
		"cost": {"coins": 20000, "cell": 14, "core": 2, "ess_void": 3}, "crystals": 340, "build": {"scale": 0.95, "speed": 1.0, "tough": 0.95},
		"blurb": "Eight arms, one suit, and ink on everything."},
	"mirage": {"name": "Mirage", "title": "Fox in a cloak-suit", "element": "nightmare", "rarity": 3, "role": "Trickster",
		"weapon": "nightmare_weapon", "passive": "12% of hits miss him", "look": "mirage", "color": Color(0.5, 0.8, 1.0),
		"cost": {"coins": 42000, "cell": 20, "core": 6, "ess_nightmare": 6}, "crystals": 680, "stage": 25, "build": {"scale": 0.9, "speed": 1.25, "tough": 0.8},
		"blurb": "The one you are aiming at is never the real one."},
	"blaze":  {"name": "Blaze", "title": "Lion in gold-and-red armour", "element": "solar", "rarity": 3, "role": "Brawler",
		"weapon": "solar_weapon", "passive": "Kill streaks add damage", "look": "blaze", "color": Color(1.0, 0.78, 0.25), "tint": Color(1.4, 1.2, 0.62),   # (his stand-in is an orange dragon: gold alone left it looking the same)
		"cost": {"coins": 42000, "alloy": 40, "cell": 20, "core": 6, "ess_solar": 6}, "crystals": 680, "stage": 35, "build": {"scale": 1.15, "speed": 0.95, "tough": 1.2},
		"blurb": "Fights from close up, and louder with every enemy that falls."},
	# WAVE 1 OF THE NEW HEROES (Rudy's yes, SETTLED-2026-12-05.md; rarity by looks: Prism is Epic). Each is a sideways
	# choice inside his rarity's band (REVIEW-new-heroes-wave1.md); the balance pass tunes them with the rest.
	# They stay out of every list a player sees until Luna's fight pieces land (RELEASE SWITCH below).
	"cinder": {"name": "Cinder", "title": "Salamander bomber", "element": "solar", "rarity": 1, "role": "Bomber",
		"weapon": "solar_weapon", "passive": "Blasts reach further", "look": "cinder", "color": Color(1.0, 0.55, 0.2),
		"cost": {}, "crystals": 0, "build": {"scale": 0.95, "speed": 1.0, "tough": 1.0},
		"blurb": "Lobs it over the front line. Waits for the bang."},
	"tusk":   {"name": "Tusk", "title": "Walrus pup in frosted plate", "element": "frost", "rarity": 1, "role": "Brawler",
		"weapon": "frost_weapon", "passive": "Close enemies take more", "look": "tusk", "color": Color(0.62, 0.9, 1.0),
		"cost": {}, "crystals": 0, "build": {"scale": 1.08, "speed": 0.95, "tough": 1.15},
		"blurb": "Small, round and very hard to move."},
	"prism":  {"name": "Prism", "title": "Living crystal from deep space", "element": "ion", "rarity": 4, "role": "Trickster",
		"weapon": "ion_weapon", "passive": "Hurt enemies take more", "look": "prism", "color": Color(0.78, 0.86, 1.0),
		"cost": {}, "crystals": 0, "build": {"scale": 0.9, "speed": 1.1, "tough": 0.85},
		"blurb": "Every beam that goes in comes out as three."},
	# (builder B, 2026-12-05: Arc's chain lightning, Solstice's motes, Berg's frost aura; battle.gd "WAVE 1, B")
	"arc":    {"name": "Arc", "title": "Eel knight", "element": "scavenger", "rarity": 3, "role": "Controller",
		"weapon": "scavenger_weapon", "passive": "Lightning slows", "look": "arc", "color": Color(0.45, 0.85, 1.0),
		"cost": {}, "crystals": 0, "build": {"scale": 0.95, "speed": 1.05, "tough": 0.95},
		"blurb": "Lightning never strikes just once."},
	"solstice": {"name": "Solstice", "title": "Nebula star-moth spirit", "element": "scavenger", "rarity": 4, "role": "Summoner",
		"weapon": "scavenger_weapon", "passive": "Motes hit harder", "look": "solstice", "color": Color(0.72, 0.62, 1.0),
		"cost": {}, "crystals": 0, "build": {"scale": 0.9, "speed": 1.1, "tough": 0.85},
		"blurb": "Where she flies, small stars follow."},
	# (Berg is a tank by his AURA, not by more health: less tough than Tundra, who also takes 15% less)
	"berg":   {"name": "Berg", "title": "The Walking Glacier", "element": "frost", "rarity": 5, "role": "Tank",
		"weapon": "frost_weapon", "passive": "Frost aura slows", "look": "berg", "color": Color(0.55, 0.8, 1.0),
		"cost": {}, "crystals": 0, "build": {"scale": 1.25, "speed": 0.8, "tough": 1.35},
		"blurb": "Older than the ice on his back. Just as patient."},
}
const ORDER := ["rook", "sparks", "frost", "hollow", "nyx", "ember", "orbit", "gizmo", "tundra", "inkwell", "mirage", "blaze"]
const SECOND := ["orbit", "gizmo", "tundra", "inkwell", "mirage", "blaze"]

# THE RELEASE SWITCH (wave 1, 2026-12-05). The new heroes are in ROSTER (every lookup works) but NOT in ORDER, the
# twelve every player list walks. A new hero is RELEASED the day Luna's fight body lands (heroes/<id>/fight/body.png,
# has_fight_art): from then on he is in the beacon pools, the Marks shop, the roster, quests, the codex and the
# hero counts, with no code change. Until then only DEV MODE shows him (roster, Try, a fight with the stand-in
# figure), so a player's save, and Rudy's, never meets him. KIT_DONE = the ones whose fight kit is built; a hero not
# in it is never shown, even in dev mode (all six built and released since 2026-12-05).
const WAVE1 := ["cinder", "tusk", "prism", "arc", "solstice", "berg"]
const KIT_DONE := ["cinder", "tusk", "prism", "arc", "solstice", "berg"]

static func is_new(id: String) -> bool:
	return WAVE1.has(id)

# in every player list and pool (the twelve always; a new hero once his fight art is in and his kit is built)
static func released(id: String) -> bool:
	if not WAVE1.has(id):
		return ROSTER.has(id)
	return KIT_DONE.has(id) and has_fight_art(id)

# on the pages a player (or dev mode) sees: released, or built and dev mode is on
static func shown(id: String) -> bool:
	return released(id) or (DevTools.on and KIT_DONE.has(id))

# the roster pages walk (dev mode: the built new heroes too, after the twelve)
static func list() -> Array:
	var out: Array = ORDER.duplicate()
	for id in WAVE1:
		if shown(String(id)):
			out.append(String(id))
	return out

# the pools, quests, codex counts and shops walk (released only: never a hero still waiting for his art)
static func pool() -> Array:
	var out: Array = ORDER.duplicate()
	for id in WAVE1:
		if released(String(id)):
			out.append(String(id))
	return out

# STAND-IN ART (2026-11-27): until Luna paints a new hero he borrows the pictures of the first hero of
# his element, tinted in his own colour. art_id() is the one place every picture lookup goes through:
# the day res://heroes/<id>/ holds his own frames (turn_1.png), portrait or fight pieces, they are used
# by name and the tint and the ART COMING chip go away, with no code change.
const ART_OF := {"orbit": "rook", "gizmo": "sparks", "tundra": "frost", "inkwell": "hollow", "mirage": "nyx", "blaze": "ember",
	"cinder": "ember", "tusk": "frost", "prism": "rook", "arc": "sparks", "solstice": "sparks", "berg": "frost"}   # (wave 1: the fight stand-in until Luna's pieces)
static var _own_art := {}

static func has_own_art(id: String) -> bool:
	if not ART_OF.has(id):
		return true
	if not _own_art.has(id):
		_own_art[id] = ResourceLoader.exists("res://heroes/%s/turn_1.png" % id) or ResourceLoader.exists("res://heroes/%s/portrait.png" % id)
	return bool(_own_art[id])

# THE FIGHT IS ITS OWN SET (2026-11-28): a new hero s first picture from Luna (his reference) gives him his own
# figure and face in the MENUS at once; in the fight he flies as pieces seen from above, and until those
# are painted (heroes/<id>/fight/body.png) he keeps the borrowed, tinted pieces and weapons there.
static var _own_fight := {}
static func has_fight_art(id: String) -> bool:
	if not ART_OF.has(id):
		return true
	if not _own_fight.has(id):
		_own_fight[id] = ResourceLoader.exists("res://heroes/%s/fight/body.png" % id)
	return bool(_own_fight[id])

static func fight_art_id(id: String) -> String:
	return id if has_fight_art(id) else String(ART_OF[id])

# anything of his still borrowed (the ART COMING chip)
static func art_pending(id: String) -> bool:
	return not has_own_art(id) or not has_fight_art(id)

static func fight_tint(id: String) -> Color:
	return Color.WHITE if has_fight_art(id) else _borrow_tint(id)

# whose pictures to load for this hero (his own once they exist)
static func art_id(id: String) -> String:
	return id if has_own_art(id) else String(ART_OF[id])

static func stand_in(id: String) -> bool:
	return not has_own_art(id)

# a hero's OWN colour (the second six), else his element's
static func hero_color(id: String) -> Color:
	if ROSTER.has(id) and ROSTER[id].has("color"):
		return ROSTER[id].color
	return element_color(element_of(id))

# what a borrowed figure is multiplied by, so it reads as another hero (white = his own art)
static func tint(id: String) -> Color:
	if not stand_in(id):
		return Color.WHITE
	return _borrow_tint(id)

static func _borrow_tint(id: String) -> Color:
	if ROSTER[id].has("tint"):   # a stand-in whose borrowed figure is already close to his colour gets its own tint
		return ROSTER[id].tint
	var c := hero_color(id)
	return Color(0.25 + 0.95 * c.r, 0.25 + 0.95 * c.g, 0.25 + 0.95 * c.b)

# a picture path under res://heroes/<id>/, borrowed when he has no art of his own
static func art_path(id: String, rel: String) -> String:
	return "res://heroes/%s/%s" % [art_id(id), rel]

# the key his SHOTS, weapon steps and signature are looked up under: his own id when he has his own
# firing style (the second six), else his element (the first six share theirs with nobody anyway)
static func style_of(id: String) -> String:
	return id if SECOND.has(id) or KIT_DONE.has(id) else element_of(id)   # (wave 1: once his kit is built)
const DEFAULT := "rook"

const MAX_LEVEL := 100   # 10 a star: 50 at five gold stars, 100 at red 5 (Gates, DESIGN-stars.md)
# per hero level (level 1 = nothing yet)
const PER_LEVEL := {"atk": 0.03, "rate": 0.01, "aim": 0.015, "recovery": 0.02, "magnet": 2.0, "auto_fire": 0.01}
# milestones every 5 levels, rotating (the old gear milestones, now on the hero)
const MILESTONES := [
	# (Rudy, dev186): milestones are PERKS, not only numbers: a new way of shooting on the way up
	{"stat": "crit_rate", "per": 0.03, "text": "Crit rate +3%"},
	{"stat": "hp_mult",   "per": 0.15, "text": "Max HP +15%"},
	{"stat": "crit_dmg",  "per": 0.15, "text": "Crit damage +15%"},
	{"stat": "dmg_boost", "per": 0.04, "text": "Damage boost +4%"},
	{"stat": "base_dr",   "per": 0.04, "text": "Base damage taken -4%"},
	{"stat": "fortress",  "per": 0.06, "text": "Fortress HP +6%"},
	{"stat": "twin_shot", "per": 1.0,  "text": "Every 6th shot fires a twin"},
	{"stat": "crit_rate", "per": 0.03, "text": "Crit rate +3%"},
	{"stat": "hp_mult",   "per": 0.15, "text": "Max HP +15%"},
	{"stat": "pierce1",   "per": 1.0,  "text": "Bolts pass through 1 enemy"},
	{"stat": "dmg_boost", "per": 0.05, "text": "Damage boost +5%"},
	{"stat": "burst2",    "per": 1.0,  "text": "Fires in bursts of 2"},
]
const MILESTONE_EVERY := 5
# THE LV.95 MILESTONE (LONGEVITY-MAP.md item 3c, 2026-12-04): the rotation above gave Lv.95 index 6 again (the twin shot
# he has had since Lv.35, a flag: nothing new). Lv.95 is now his VETERAN EDGE: one weapon chip in his own style, built
# into him (not into a slot), firing half again as seldom as that chip fitted (VETERAN_EVERY_K). The fight reads the
# "veteran" stat (battle.gd _veteran_edge) and adds the chip to the ones in his weapon: the chip's own effect and
# flash, nothing new drawn. Small on purpose (one more every-Nth trigger at the top of a 100-level climb).
const MILESTONE_TOP := {95: {"stat": "veteran", "per": 1.0, "text": "Veteran edge: his own chip, built in"}}
const VETERAN_EVERY_K := 1.5
const VETERAN_CHIP := {
	"rook": "sure",      # cadet of the Guard: the sure shot
	"sparks": "arc",     # junkyard sparks jump on
	"frost": "cryo",     # the captain's cold
	"hollow": "stun",    # the void grips
	"nyx": "mark",       # the huntress marks her prey
	"ember": "fire",     # dragon fire
	"orbit": "drill",    # the long round flies through
	"gizmo": "bounty",   # the collector knocks coins loose
	"tundra": "frag",    # heavy plate, heavy shells
	"inkwell": "cryo",   # ink slows
	"mirage": "split",   # the trickster's extra shots
	"blaze": "over",     # the brawler hits hard
	"cinder": "fire",    # the bomber's bombs burn
	"tusk": "stun",      # a barge that stuns
	"prism": "split",    # light that splits
	"arc": "stun",       # the controller holds them
	"solstice": "arc",   # her sparks jump on
	"berg": "guard",     # the old tank minds the base
}

static func veteran_chip(id: String) -> String:
	return String(VETERAN_CHIP.get(id, "sure"))

# the milestone of number m (0 = Lv.5); MILESTONE_TOP stands in for the rotation where it says
static func milestone_n(m: int) -> Dictionary:
	var lv := (m + 1) * MILESTONE_EVERY
	if MILESTONE_TOP.has(lv):
		return MILESTONE_TOP[lv]
	return MILESTONES[m % MILESTONES.size()]
# pilot HP (instead of three hearts, dev172). DEF (Rudy, dev186): ONE level track: every level
# adds ATK, HP and DEF together (DEF_PER a level, capped); no separate DEF button
const BASE_HP := 100.0
const HP_PER_LEVEL := 0.02
const DEF_PER := 0.008
const DEF_CAP := 0.5
const MAX_DEF_LEVEL := 40
# STARS (Rudy 2026-11-06, Gates / DESIGN-stars.md): save "tiers" holds the hero's STAR (1-5 gold,
# 6-10 red). A star needs the hero at his level cap plus shards, essences and coins (Gates.need);
# each star raises the cap by 10 and the power (Gates.power_mult). The LOOKS (Rudy, 2026-11-06): base at 1 star, a minor change at
# 2-4 (tier 2 portrait, rim and halo in code), Luna's tier 3 frames at 5 stars (PilotRig.LOOK_AT_STARS). TIER_BONUS stays for the Gear page's ATK line.
const TIER_BONUS := Gates.GOLD_STEP
const MAX_TIER := Gates.MAX_STAR
# armour copies -> shards when an old save is converted (their merge value)
const SHARD_VALUE := {"common": 1, "uncommon": 3, "rare": 9, "epic": 27, "legendary": 81}

static func def_cost(level: int) -> int:
	return 50 + 25 * level

# THE LONGER GAME (2026-12-01, REVIEW-economy.md): was 60 + 30 x level (every level to 50 cost 39,690 coins in
# all, less than the first clears pay). The first ten levels are as cheap as before; from there each costs
# clearly more than the last (LEVEL_CUBE x level cubed on top), so a stronger hero takes real play.
const LEVEL_CUBE := 0.2
static func level_cost(level: int) -> int:
	return 60 + 30 * level + int(round(LEVEL_CUBE * level * level * level / 10.0)) * 10

# ------------------------------------------------------------------ save

static func read(save: Dictionary) -> Dictionary:
	var h = save.get("hero", null)
	if typeof(h) != TYPE_DICTIONARY:
		return migrate(save)
	var out := {"selected": DEFAULT, "owned": [DEFAULT], "levels": {}, "def": {}, "tiers": {}, "shards": {}, "ability": {}}
	var ow = h.get("owned", [])
	if typeof(ow) == TYPE_ARRAY:
		for id in ow:
			if ROSTER.has(String(id)) and not out.owned.has(String(id)):
				out.owned.append(String(id))
	if ROSTER.has(String(h.get("selected", ""))) and (out.owned.has(String(h.selected)) or DevTools.on) and shown(String(h.selected)):   # (a new hero picked in dev mode falls back once dev mode is off and he is not released)   # (dev mode owns everyone: the pick used to fall back to Rook)
		out.selected = String(h.selected)
	for key in ["levels", "def", "tiers", "shards", "ability"]:
		var src = h.get(key, {})
		if typeof(src) == TYPE_DICTIONARY:
			for id in src:
				if ROSTER.has(id):
					out[key][id] = int(src[id])
	out["wing"] = String(h.get("wing", ""))   # the wingmate (checked when read: Heroes.wing)
	return out

static func write(h: Dictionary) -> Dictionary:
	return {"selected": h.selected, "owned": h.owned, "levels": h.levels, "def": h.def, "tiers": h.tiers, "shards": h.shards, "wing": String(h.get("wing", "")), "ability": h.get("ability", {})}

# the hero block an old save gets the first time: spent armour coins -> Rook's level,
# armour copies -> Rook shards (the weapon keeps everything it had)
static func migrate(save: Dictionary) -> Dictionary:
	var out := {"selected": DEFAULT, "owned": [DEFAULT], "levels": {}, "def": {}, "tiers": {}, "shards": {}, "ability": {}}
	var g := GearData.read(save)
	var spent := 0
	var shards := 0
	for id in GearData.ITEMS:
		if String(GearData.ITEMS[id].slot) == "Weapon":
			continue
		var lv := int(g.levels.get(id, 1))
		for l in range(1, lv):
			spent += GearData.upgrade_cost_old(l)
		if g.copies.has(id):
			for r in g.copies[id]:
				var n := int(g.copies[id][r])
				if GearData.set_unlocked(GearData.ITEMS[id].set, int(save.get("stage_unlocked", 1))) and r == "common":
					n -= 1   # the one free copy every unlocked piece counts as
				shards += maxi(n, 0) * int(SHARD_VALUE.get(r, 1))
	var lv := 1
	while lv < MAX_LEVEL and spent >= level_cost(lv):
		spent -= level_cost(lv)
		lv += 1
	out.levels[DEFAULT] = lv
	out.tiers[DEFAULT] = 1   # stars are earned from here on (Gates): the shards stay his
	out.shards[DEFAULT] = shards
	return out

# ------------------------------------------------------------------ queries

static func level(h: Dictionary, id: String) -> int:
	return clampi(int(h.levels.get(id, 1)), 1, MAX_LEVEL)

# CATCH-UP FOR SECOND HEROES (LONGEVITY-MAP.md item 4b, 2026-12-04): a hero more than CATCHUP_GAP levels below your
# best hero pays CATCHUP_K of the COINS for his own levels and for his weapon's levels. His hero parts, the weapon's
# materials, stars and mastery are not part of it. It ends by itself once he is within CATCHUP_GAP levels of the best.
const CATCHUP_GAP := 10
const CATCHUP_K := 0.5

# the highest level among the heroes he owns
static func best_level(h: Dictionary) -> int:
	var best := level(h, DEFAULT)
	for id in Array(h.get("owned", [])):
		best = maxi(best, level(h, String(id)))
	return best

static func catch_up(h: Dictionary, id: String) -> bool:
	return ROSTER.has(id) and best_level(h) - level(h, id) > CATCHUP_GAP

# the coins his next level costs (the catch-up price while he is far behind)
static func level_price(h: Dictionary, id: String) -> int:
	var c := level_cost(level(h, id))
	return roundi(c * CATCHUP_K) if catch_up(h, id) else c

# the coins his weapon's next level (from wlv) costs
static func weapon_price(h: Dictionary, id: String, wlv: int) -> int:
	var c := GearData.upgrade_cost(wlv)
	return roundi(c * CATCHUP_K) if catch_up(h, id) else c

static func def_level(h: Dictionary, id: String) -> int:
	return clampi(int(h.def.get(id, 1)), 1, MAX_DEF_LEVEL)

# the hero's STAR (the save key is still "tiers"; 1-5 gold, 6-10 red)
static func tier(h: Dictionary, id: String) -> int:
	return clampi(ascends(h, id) + arrive_star(id) - 1, 1, MAX_TIER)   # the star he arrived at + the stars he earned

# the saved count: 1 = not ascended yet
static func ascends(h: Dictionary, id: String) -> int:
	return clampi(int(h.tiers.get(id, 1)), 1, MAX_TIER)

static func star(h: Dictionary, id: String) -> int:
	return tier(h, id)

# the highest level his star allows (Gates: 10 a star)
static func level_cap(h: Dictionary, id: String) -> int:
	return Gates.level_cap("hero", tier(h, id))

static func shards(h: Dictionary, id: String) -> int:
	return maxi(int(h.shards.get(id, 0)), 0)

static func selected(h: Dictionary) -> String:
	return String(h.selected) if ROSTER.has(String(h.selected)) else DEFAULT

static func owned(h: Dictionary, id: String) -> bool:
	return id == DEFAULT or h.owned.has(id) or DevTools.on

# "unlocked" = owned (loadouts, the rig)
static func unlocked(save: Dictionary, id: String) -> bool:
	return ROSTER.has(id) and owned(read(save), id)

# his rarity, 1 Common .. 5 Legendary (how rare he is to find; never changes)
static func rarity(id: String) -> int:
	return clampi(int(ROSTER[id].get("rarity", 1)), 1, RARITIES.size()) if ROSTER.has(id) else 1

static func rarity_key(id: String) -> String:
	return String(RARITIES[rarity(id) - 1].key)

static func rarity_name(id: String) -> String:
	return String(RARITIES[rarity(id) - 1].name)

static func rarity_color(id: String) -> Color:
	return RARITIES[rarity(id) - 1].color

# Luna's rarity frame for the roster (icons/hero_frame_<rarity key>.png, tools/cut_beacons.gd); null = not painted yet
static func frame_tex(key: String) -> Texture2D:
	return UIKit.ic("hero_frame_" + key)

# the star he arrives at when he joins (Rare and Epic 2, Legendary 3)
static func arrive_star(id: String) -> int:
	return int(RARITIES[rarity(id) - 1].arrive)

# the hero chip slots he arrives with (build step 6 reads it)
static func arrive_slots(id: String) -> int:
	return int(RARITIES[rarity(id) - 1].slots)

# his rarity's small edge to attack and health at `star`: the most at his arrive star, falling in a
# straight line to red 5 (0.13 = +13%)
static func edge(id: String, star: int) -> float:
	var e: Array = RARITIES[rarity(id) - 1].edge
	var a := arrive_star(id)
	var t := clampf(float(star - a) / float(maxi(MAX_TIER - a, 1)), 0.0, 1.0)
	return lerpf(float(e[0]), float(e[1]), t)

# OLD SAVES (plan section 12; SaveIO save version 2): a hero's saved count used to sit on top of his old
# start step (OLD_GRADE); now it sits on his arrive star. Rewrites the count so his STAR stays the same
# (never lower: a hero whose arrive star is above his old star, Orbit, gains it). Every owned hero and
# every hero with a saved count. A save with no hero block is left alone. True = something was changed.
static func convert_stars(save: Dictionary) -> bool:
	var h = save.get("hero", null)
	if typeof(h) != TYPE_DICTIONARY:
		return false
	var tiers = h.get("tiers", {})
	if typeof(tiers) != TYPE_DICTIONARY:
		tiers = {}
	var ids: Array = [DEFAULT]
	var ow = h.get("owned", [])
	if typeof(ow) == TYPE_ARRAY:
		for x in ow:
			if not ids.has(String(x)):
				ids.append(String(x))
	for x in tiers:
		if not ids.has(String(x)):
			ids.append(String(x))
	var out := {}
	for x in tiers:   # anything not a hero of today is kept as it was
		out[String(x)] = tiers[x]
	for id in ids:
		if not ROSTER.has(id):
			continue
		var steps := clampi(int(tiers.get(id, 1)), 1, MAX_TIER)
		var old_star := clampi(steps + int(OLD_GRADE.get(id, 1)) - 1, 1, MAX_TIER)
		var new_steps := maxi(old_star - arrive_star(id) + 1, 1)
		if new_steps != 1 or tiers.has(id):
			out[id] = new_steps
	h["tiers"] = out
	save["hero"] = h
	return true

# no stage gates (Rudy, 2026-11-06: stars are earned by building the hero, never by reaching a
# stage); the ROSTER "stage" keys are kept but unused
static func gate(id: String) -> int:
	return GIFT_STAGE if id == GIFT_HERO else 0

static func gate_open(save: Dictionary, id: String) -> bool:
	return id != GIFT_HERO or DevTools.on or int(save.get("stage_unlocked", 1)) > GIFT_STAGE or read(save).owned.has(id)

# THE SECOND HERO IS THE REWARD FOR THE FIRST BOSS (Rudy 2026-11-30: "make the first hero unlock after
# you beat the first boss"; the planet 1 boss, stage 10). Sparks is given FREE, once, the first time
# stage GIFT_STAGE is won, and until then he cannot be bought (the roster shows him locked: "Beat the
# first boss"). He arrives at GIFT_LEVEL, the top of his first step, so that on the planet that opens
# with him (Scrap Belt, weak to his element) he is worth flying the same evening: the element bonus there (Heroes.WEAK_MULT, x1.2 since 2026-12-01; it was x1.35) puts him
# near a Rook at Lv.20. A save that already owns him is left alone; a save past the stage without
# him gets him on its next Home visit. Save "boss_gift": 1 = given, the moment not shown yet; 2 = shown.
const GIFT_HERO := "sparks"
const GIFT_STAGE := 10
const GIFT_LEVEL := 1   # (was 10, the top of his first step; Rudy 2026-12-02: "I would rather Sparks start fresh")

# call after a win and on Home: gives the hero when he is due. True = just given (write the save).
static func boss_gift(save: Dictionary) -> bool:
	if int(save.get("boss_gift", 0)) > 0:
		return false
	var h := read(save)
	if h.owned.has(GIFT_HERO):   # bought before this rule: nothing to give, nothing to show
		save["boss_gift"] = 2
		return false
	if int(save.get("stage_unlocked", 1)) <= GIFT_STAGE:
		return false
	h.owned.append(GIFT_HERO)
	h.levels[GIFT_HERO] = maxi(int(h.levels.get(GIFT_HERO, 1)), GIFT_LEVEL)
	save["hero"] = write(h)
	save["boss_gift"] = 1
	return true

# is the big moment for him still owed? (hub shows it once, then boss_gift_seen)
static func boss_gift_moment(save: Dictionary) -> bool:
	return int(save.get("boss_gift", 0)) == 1

static func boss_gift_seen(save: Dictionary) -> void:
	save["boss_gift"] = 2

# before the first boss falls the gift hero is not for sale
static func gift_locked(save: Dictionary, id: String) -> bool:
	return id == GIFT_HERO and not gate_open(save, id)

# HEROES ARE FOUND, NOT BOUGHT (HERO-PROGRESSION-PLAN.md section 7, build step 4): a hero you do not
# own is unlocked with HIS shards, UNLOCK_SHARDS by his rarity (Common 40 .. Legendary 160). Shards
# of a hero you do not own wait for him; once he joins, the rest go to his stars. Coins, parts and
# crystals no longer buy a hero (the ROSTER "cost" / "crystals" / "premium" keys are kept, unused).
# Sparks stays the gift of the first boss (boss_gift) and has no shard price before it.
const UNLOCK_SHARDS := [40, 50, 75, 100, 160]

# the shards that unlock him
static func unlock_shards(id: String) -> int:
	return int(UNLOCK_SHARDS[rarity(id) - 1])

# "75 shards"
static func cost_text(id: String) -> String:
	return "%d shards" % unlock_shards(id)

# his shards against the unlock price, 0..1 (1 = he can join)
static func unlock_fill(h: Dictionary, id: String) -> float:
	return clampf(float(shards(h, id)) / float(maxi(unlock_shards(id), 1)), 0.0, 1.0)

# can he be unlocked right now? (enough of his shards; never the gift hero before the first boss)
static func can_afford(save: Dictionary, id: String) -> bool:
	return ROSTER.has(id) and not gift_locked(save, id) and shards(read(save), id) >= unlock_shards(id)

# Unlock a hero with his shards. Changes `save` (only the gift check reads it) and `h` in place;
# returns "" on success or why it failed. The new hero goes on duty when `duty`.
static func unlock(save: Dictionary, h: Dictionary, id: String, duty: bool = true) -> String:
	if not ROSTER.has(id):
		return "No such hero"
	if h.owned.has(id) or id == DEFAULT:
		return "Already yours"
	if gift_locked(save, id):
		return "Beat the first boss"
	var need := unlock_shards(id)
	if shards(h, id) < need:
		return "%d more shards" % (need - shards(h, id))
	h.shards[id] = shards(h, id) - need
	h.owned.append(id)
	if duty:
		h.selected = id
	return ""

# shards won for a hero (any hero: owned or not); when they complete a hero you do not own he joins
# at once (not put on duty). True = he joined. (Day 30's pick; the beacons of step 5.)
static func gain_shards(save: Dictionary, h: Dictionary, id: String, n: int) -> bool:
	add_shards(h, id, n)
	if h.owned.has(id) or id == DEFAULT or not can_afford_h(save, h, id):
		return false
	return unlock(save, h, id, false) == ""

# can_afford against a hero block already read (the save only for the gift check)
static func can_afford_h(save: Dictionary, h: Dictionary, id: String) -> bool:
	return ROSTER.has(id) and not gift_locked(save, id) and shards(h, id) >= unlock_shards(id)

# OLD SAVES (plan section 12; SaveIO save version 5): heroes you own stay owned; shards of heroes you
# do not own start at 0 (only owned-hero sources paid shards before, so this only clears strays).
static func convert_unlocks(save: Dictionary) -> void:
	var hb = save.get("hero", null)
	if typeof(hb) != TYPE_DICTIONARY:
		return
	var h := read(save)
	for id in h.shards.keys():
		var sid := String(id)
		if sid != DEFAULT and not h.owned.has(sid) and ROSTER.has(sid):
			h.shards.erase(id)
	save["hero"] = write(h)

static func milestones(lv: int) -> int:
	return lv / MILESTONE_EVERY

# the milestone a hero gets at `lv` (an empty dict when none); with `hid`, the Lv.95 veteran edge names his chip
static func milestone_at(lv: int, hid: String = "") -> Dictionary:
	if lv % MILESTONE_EVERY != 0 or lv <= 0:
		return {}
	var ms: Dictionary = milestone_n(lv / MILESTONE_EVERY - 1)
	if String(ms.stat) == "veteran" and ROSTER.has(hid):
		ms = ms.duplicate()
		ms["text"] = "Veteran edge: a %s chip, built in" % String(Chips.def(veteran_chip(hid)).get("name", "Sure Shot"))
	return ms

# what the next star asks for (Gates.need): {"coins", "shards", "mats"}
static func star_need(h: Dictionary, id: String) -> Dictionary:
	return Gates.need("hero", tier(h, id) + 1, element_of(id))

# the shards the next star asks for (0 at max)
static func next_tier_cost(h: Dictionary, id: String) -> int:
	return int(star_need(h, id).shards) if tier(h, id) < MAX_TIER else 0

# the materials the next star asks for on top of the shards (essences, coils)
static func tier_need(h: Dictionary, id: String) -> Dictionary:
	return Dictionary(star_need(h, id).mats) if tier(h, id) < MAX_TIER else {}

# why the next star cannot be taken now ("" = it can): the pilot-level door, the level cap, the
# shards, the materials, the coins, in that order (Gates.why_not)
static func why_not_evolve(h: Dictionary, id: String, save: Dictionary) -> String:
	return Gates.why_not(save, "hero", tier(h, id), level(h, id), shards(h, id), element_of(id))

# with `save`, the door, the level cap, the materials and the coins are checked too (the page
# passes it; without it only the shards count, as the old tests do)
static func can_evolve(h: Dictionary, id: String, save: Dictionary = {}) -> bool:
	if tier(h, id) >= MAX_TIER:
		return false
	if save.is_empty():
		return DevTools.on or shards(h, id) >= next_tier_cost(h, id)
	return why_not_evolve(h, id, save) == ""

# READY TO ASCEND (Home tidy, 2026-12-05): an owned hero at his level cap with everything for the next star in hand.
# The Home goal line no longer says it: the Heroes button of the bar and his face in the roster wear the gold
# up-arrow badge (UIKit.ascend_badge) instead.
static func ascend_ready(save: Dictionary, h: Dictionary, id: String) -> bool:
	return ROSTER.has(id) and owned(h, id) and level(h, id) >= level_cap(h, id) and tier(h, id) < MAX_TIER and why_not_evolve(h, id, save) == ""

# the hero the badge is for: the one on duty first, then the roster's order ("" = nobody can ascend)
static func ascend_hero(save: Dictionary) -> String:
	var h := read(save)
	var on := selected(h)
	if ascend_ready(save, h, on):
		return on
	for id in pool():   # (the released heroes: a new one too once he is out)
		if String(id) != on and h.owned.has(String(id)) and ascend_ready(save, h, String(id)):   # (owned for real: dev mode "owns" everyone)
			return String(id)
	return ""

# ------------------------------------------------------------------ actions

# THE HERO PART LINE (HERO-PROGRESSION-PLAN.md section 5, 2026-12-04): from Lv.5 a level also asks for hero
# parts (Materials.hero_need: Suit Patch, Servo Joint, Hero Core) on top of its coins.
static func level_parts(level: int) -> Dictionary:
	return Materials.hero_need(level)

# why the next level cannot be bought now ("" = it can): his star's cap, the coins, then the parts
static func why_not_level(save: Dictionary, h: Dictionary, id: String) -> String:
	var lv := level(h, id)
	if lv >= level_cap(h, id):
		return "Lv.%d cap" % level_cap(h, id)
	if DevTools.on:
		return ""
	if int(save.get("coins", 0)) < level_price(h, id):   # (the catch-up price while he is far behind)
		return "Not enough coins"
	var pn := level_parts(lv)
	if not Parts.has_all(Parts.read(save), pn):
		return "Short of %s" % Parts.text(pn)
	return ""

# THE OLD-SAVE STEP OF THE HERO LINE (HERO-PROGRESSION-PLAN.md section 12, 2026-12-04; SaveIO._migrate v3, only for
# a save brought over by step 1, "hp_convert"): the Prime Coils he holds become as many Hero Cores (the Coils stay,
# weapons use them), and his highest hero gets the hero parts of his next 10 levels, so the line never stops him
# the day it arrives. Once ("hp_stock"). Returns what was given.
const WELCOME_LEVELS := 10
static func welcome_parts(save: Dictionary) -> Dictionary:
	if int(save.get("hp_stock", 0)) > 0:
		return {}
	var h := read(save)
	var best := ""
	for oid in h.owned:
		if best == "" or level(h, String(oid)) > level(h, best):
			best = String(oid)
	var give := {}
	if best != "":
		var lv := level(h, best)
		for l in range(lv, mini(lv + WELCOME_LEVELS, MAX_LEVEL)):
			var pn := level_parts(l)
			for k in pn:
				give[k] = int(give.get(k, 0)) + int(pn[k])
	var coils := int(Materials.read(save).get("coil", 0))
	if coils > 0:
		give["herocore"] = int(give.get("herocore", 0)) + coils
	for k in give:
		Materials.add(save, String(k), int(give[k]))
	save["hp_stock"] = 1
	return give

static func can_level(save: Dictionary, h: Dictionary, id: String) -> bool:
	return why_not_level(save, h, id) == ""

static func level_up(save: Dictionary, h: Dictionary, id: String) -> bool:
	var lv := level(h, id)
	if not can_level(save, h, id):   # capped by his star (Gates), short of coins or parts
		return false
	if not DevTools.on and Parts.pay(save, level_price(h, id), level_parts(lv), false) != "":   # (dev mode: free; the catch-up price while he is far behind)
		return false
	h.levels[id] = lv + 1
	return true

static func def_up(save: Dictionary, h: Dictionary, id: String) -> bool:
	var lv := def_level(h, id)
	var cost := def_cost(lv)
	if DevTools.on:
		cost = 0
	if lv >= MAX_DEF_LEVEL or int(save.get("coins", 0)) < cost:
		return false
	save["coins"] = int(save.get("coins", 0)) - cost
	h.def[id] = lv + 1
	return true

static func evolve(h: Dictionary, id: String, save: Dictionary = {}) -> bool:
	if not can_evolve(h, id, save):
		return false
	if not save.is_empty() and Gates.pay(save, "hero", tier(h, id), element_of(id)) != "":
		return false
	h.shards[id] = maxi(shards(h, id) - next_tier_cost(h, id), 0)
	h.tiers[id] = ascends(h, id) + 1
	return true

static func add_shards(h: Dictionary, id: String, n: int) -> void:
	if ROSTER.has(id) and n > 0:
		h.shards[id] = shards(h, id) + n

# ------------------------------------------------------------------ elements

static func element_of(id: String) -> String:
	return String(ROSTER[id].element) if ROSTER.has(id) else "ion"

static func element_name(el: String) -> String:
	return String(ELEMENTS.get(el, {}).get("name", "Laser"))

static func element_color(el: String) -> Color:
	return GearData.SETS[el].color if GearData.SETS.has(el) else GearData.SETS["ion"].color

static var TEST_FAMILY := {}   # test tools only (tools/dev/elements_sim.gd): a forced weakness pair; the game never sets it

static func family(stage: int) -> Dictionary:
	if not TEST_FAMILY.is_empty():
		return TEST_FAMILY
	return FAMILIES[StageData.area_index(stage)]

# damage multiplier of an element on this stage's family: WEAK_MULT for the planet's element, else 1.0 (no
# element is resisted since 2026-12-07)
static func element_mult(el: String, stage: int) -> float:
	var f := family(stage)
	if el == String(f.weak):
		return WEAK_MULT
	return 1.0

# "Strong here: Fire" for Home's info text
static func family_text(stage: int) -> String:
	var f := family(stage)
	return "Strong here: %s" % element_name(f.weak)

# the hero whose element is this planet's weakness (shards drop for him there)
static func hero_for_planet(stage: int) -> String:
	return hero_for_planet_of(stage, "")

# the same, but when the hero ON DUTY is of that element the shards are HIS (two heroes share an element now)
static func hero_for_planet_of(stage: int, duty: String) -> String:
	var weak: String = family(stage).weak
	if duty != "" and ROSTER.has(duty) and String(ROSTER[duty].element) == weak:
		return duty
	for id in ORDER:
		if String(ROSTER[id].element) == weak:
			return id
	return DEFAULT

# the same again, but a hero of that element the player OWNS comes before one he does not (a player who
# bought Tundra and not Cpt. Frost used to see every Magma boss pay shards to the penguin he does not have)
static func hero_for_planet_owned(h: Dictionary, stage: int, duty: String) -> String:
	var weak: String = family(stage).weak
	if duty != "" and released(duty) and String(ROSTER[duty].element) == weak:   # (released: a dev-mode fight with a new hero not out yet pays no shards of his into the save)
		return duty
	for id in pool():   # (pool: the twelve first, then each released new hero, so an owned Cinder or Tusk takes his element's boss shards too)
		if String(ROSTER[id].element) == weak and (String(id) == DEFAULT or h.owned.has(id)):
			return id
	return duty if released(duty) else DEFAULT   # he owns nobody of that element: the shards are for the hero he is flying (the stage 5 boss paid a new player "2 Ember shards", a hero he does not have and cannot buy for a long time)

# ------------------------------------------------------------------ battle stats
# The same keys GearData.stats gave battle, now from the hero + the one weapon slot.
static func stats(save: Dictionary) -> Dictionary:
	var h := read(save)
	var id := selected(h)
	var hero: Dictionary = ROSTER[id]
	var gear := GearData.read(save)
	var st := {"damage": 1.0, "fire_rate": 1.0, "aim": 1.0, "recovery": 1.0, "magnet": 0.0,
		"auto_fire": 1.0, "gem_xp": 1.0, "coins": 1.0, "shield_regen": 1.0, "refreshes": 0, "pierce5": false,
		"turret_dmg": 1.0, "turret_rate": 1.0, "pilot_xp": 1.0, "shield": 1.0, "chill": false,
		"crit_rate": GearData.BASE_CRIT_RATE, "crit_dmg": GearData.BASE_CRIT_DMG, "dmg_boost": 0.0, "base_dr": 0.0, "fortress": 1.0,
		"weapon": "laser_pistol", "thruster": String(GearData.SETS[hero.element].thruster),
		"hero": id, "element": String(hero.element), "hp": BASE_HP, "hp_mult": 1.0, "def": 0.0, "twin_shot": 0.0, "pierce1": 0.0, "burst2": 0.0, "veteran": 0.0,
		"scale": float(hero.build.scale), "speed": float(hero.build.speed), "tough": float(hero.build.tough)}
	# (no grade multiplier since ASCEND: a rarer hero starts on a higher step instead)
	# the hero's level
	var lv := level(h, id)
	var steps := lv - 1
	st.damage *= 1.0 + float(PER_LEVEL.atk) * steps
	st.fire_rate *= 1.0 + float(PER_LEVEL.rate) * steps
	st.aim = 1.0 + float(PER_LEVEL.aim) * steps
	st.recovery = (1.0 + float(PER_LEVEL.recovery) * steps) * float(hero.build.tough)   # bulky heroes shrug hits off longer
	st.magnet = float(PER_LEVEL.magnet) * steps
	st.auto_fire = 1.0 + float(PER_LEVEL.auto_fire) * steps
	for m in milestones(lv):
		var ms: Dictionary = milestone_n(m)   # (Lv.95 = MILESTONE_TOP: the veteran edge)
		st[ms.stat] = float(st[ms.stat]) + float(ms.per)
	# HP and DEF (Rudy: HP instead of three hearts, so defence can be a stat): HP grows with the
	# level and the tier, DEF with its own upgrade track; bulky builds start with more HP
	st.hp = BASE_HP * float(hero.build.tough) * (1.0 + HP_PER_LEVEL * steps)
	st.def = minf(DEF_PER * steps + DEF_PER * 0.5 * (def_level(h, id) - 1), DEF_CAP)   # the level (and any old DEF levels bought before dev186)
	# his star (Gates: +8% a gold star, +12% a red one)
	var star := tier(h, id)
	var sm := Gates.power_mult(star)
	st.damage *= sm
	st.fortress *= sm
	st.hp *= sm
	# his rarity's small edge (attack and health), the most when he arrives, shrinking to red 5
	var eg := 1.0 + edge(id, star)
	st.damage *= eg
	st.hp *= eg
	# the passive, stronger on the named steps (ASCEND: x1.5 Uncommon, x2 Legendary, x3 Mythic V)
	st["pierce_every"] = 0
	st["chill_bonus"] = 0.0
	_apply_passive(st, id, star, 1.0)
	# the wingmate (2026-11-10): a second owned hero lends his passive at half strength; the battle
	# fires his ability by itself now and then (battle _update_wing)
	var wid := wing(h)
	st["wing"] = wid
	if wid != "":
		_apply_passive(st, wid, tier(h, wid), WING_SHARE)
	# the step power-ups: a free refresh from Rare, his hero card in hand from Epic
	if star >= 3:
		st.refreshes += 1
	st["start_card"] = star >= 4
	st["ability_cd"] = ability_cd(star)
	st["ability_base"] = ability_cd(star)   # the step s own wait, before any cut (the Stats sheet s "-x%")
	st["ability_ups"] = ability_ups(h, id)
	st["wing_ups"] = ability_ups(h, wid) if wid != "" else 0
	# the one gear slot: the weapon (its level, its type)
	var wpn: String = gear.equipped["Weapon"]
	var wlv := GearData.level(gear, wpn)
	st.damage *= 1.0 + float(GearData.SLOT_STAT["Weapon"].per) * wlv
	st.weapon = GearData.SETS[GearData.ITEMS[wpn].set].weapon
	st["weapon_form"] = GearData.weapon_form(wlv)   # its shape: II and III from the levels its shape chips are earned at (Lv.6 and Lv.14 by decision 10.g)
	st["weapon_level"] = wlv
	# COOLDOWNS FROM LEVELLING: the hero s level and the weapon s Lv.15 milestone cut the ability wait
	st["cd_cut_hero"] = cd_cut_hero(lv)
	st["cd_cut_weapon"] = cd_cut_weapon(wlv)
	st.ability_cd = float(st.ability_cd) * (1.0 - minf(float(st.cd_cut_hero) + float(st.cd_cut_weapon), CD_NEW_CAP))
	# (the weapon's level milestones are its own now: WeaponSteps, applied in battle)
	# the star chart (Talents; four constellations since 2026-11-25): small permanent bonuses for every hero
	var tb := Talents.bonus(save)
	st.damage *= float(tb.damage)
	st.fortress *= float(tb.fortress)
	st.fire_rate *= float(tb.fire_rate)
	st.hp_mult += float(tb.hp_mult)
	st.crit_rate += float(tb.crit_rate)
	st.coins += float(tb.coins)
	st.gem_xp += float(tb.gem_xp)
	st.crit_dmg += float(tb.crit_dmg)
	st.magnet += float(tb.magnet)
	st.ability_cd = float(st.ability_cd) * (1.0 - float(tb.ability_haste))   # THE WATCHER: the ability recharges sooner
	# pilot rank (Promotion)
	st.hp = roundf(float(st.hp) * float(st.hp_mult))   # milestones and Ember's passive
	var pr := Promotion.rank(save)
	st.damage *= Promotion.bonus(pr)
	st.fortress *= Promotion.bonus(pr)
	return st

# a hero's passive on the stats, at `share` of its strength (1 = the hero on duty, WING_SHARE = a wingmate)
const WING_SHARE := 0.5
const STICKY_S := 0.15   # Patch (gizmo): a gem picked up takes this many seconds off the ability cooldown (x1.5 Uncommon, x2 Legendary, x3 Mythic V)

static func _apply_passive(st: Dictionary, id: String, star: int, share: float) -> void:
	var pm := passive_mult(star) * share
	match id:
		"rook": st.gem_xp += 0.15 * pm
		"sparks": st.coins += 0.20 * pm
		"frost":
			# the battle slows 15% + this bonus; a wingmate's chill is half of what he gives on duty
			st.chill = true
			st.chill_bonus = chill_bonus(star) if share >= 1.0 else (0.15 + chill_bonus(star)) * share - 0.15
		"hollow":
			st.pierce5 = true
			var ev := pierce_every(star) * (1 if share >= 1.0 else 2)
			st.pierce_every = ev if int(st.pierce_every) == 0 else mini(int(st.pierce_every), ev)
		"nyx": st.crit_rate += 0.05 * pm
		"ember": st.hp_mult += 0.2 * pm
		# the second six: the battle reads these keys (far_sight, arms, dodge, pride)
		"orbit": st["far_sight"] = float(st.get("far_sight", 0.0)) + 0.2 * pm   # (+30% tried 2026-12-02 and taken back 2026-12-03: it hit bosses too, and he was already the fastest boss killer; his crowd help is the feathers, REVIEW-heroes-balance.md)
		"gizmo":
			st.coins += 0.10 * pm
			st.magnet += 45.0 * pm
			st["sticky"] = float(st.get("sticky", 0.0)) + STICKY_S * pm   # seconds off his ability s cooldown per gem picked up (battle _sticky)
		"tundra":
			# Thick Hide takes its share off what is LEFT after his levels' DEF (2026-11-30: it used to be added to
			# the DEF, which the battle caps at 60%: from about Lv.50 the cap ate it, and at Lv.64 a "-45%" hide was
			# worth 10 points). "def_cap" lets the battle keep the whole of it.
			st.def = 1.0 - (1.0 - float(st.def)) * (1.0 - 0.15 * pm)
			st["def_cap"] = 0.75
		"inkwell": st["arms"] = float(st.get("arms", 0.0)) + 0.4 * pm   # (was 0.25 until 2026-12-02: he lost the waves at stage 60, REVIEW-heroes-balance.md)
		"mirage": st["dodge"] = float(st.get("dodge", 0.0)) + 0.12 * pm
		"blaze": st["pride"] = float(st.get("pride", 0.0)) + 0.05 * pm   # (was 0.03 until 2026-12-02: he lost the waves at stages 45-60, REVIEW-heroes-balance.md)
		# wave 1 (battle.gd "WAVE 1" reads blast, brawl, facet)
		"cinder": st["blast"] = float(st.get("blast", 0.0)) + 0.15 * pm
		"tusk": st["brawl"] = float(st.get("brawl", 0.0)) + 0.12 * pm
		"prism": st["facet"] = float(st.get("facet", 0.0)) + 0.12 * pm
		"arc": st["shock"] = float(st.get("shock", 0.0)) + 0.15 * pm
		"solstice": st["motes"] = float(st.get("motes", 0.0)) + 0.20 * pm
		"berg": st["aura"] = float(st.get("aura", 0.0)) + 0.15 * pm

# THE WINGMATE IS SWITCHED OFF (Rudy 2026-11-25: "I don't want to put that in now ... save it as a thing
# that maybe later we can implement"). Everything about it is kept: the save key hero.wing, the half-strength
# passive, his ability firing by itself in the fight, the Wingmate square on the hero page. While WINGMATE is
# false nobody rides along: wing() answers "" and wing_choices() answers nothing, so the square, its hint and
# the chip in the fight never show. Set it true to bring the whole thing back.
static var WINGMATE := false

# the wingmate: an owned hero other than the one on duty ("" = none)
static func wing(h: Dictionary) -> String:
	if not WINGMATE:
		return ""
	var w := String(h.get("wing", ""))
	return w if w != "" and ROSTER.has(w) and w != selected(h) and owned(h, w) else ""

# the heroes that can ride along: owned, not on duty
static func wing_choices(h: Dictionary) -> Array:
	var out: Array = []
	if not WINGMATE:
		return out
	for id in ORDER:
		if owned(h, String(id)) and String(id) != selected(h):
			out.append(String(id))
	return out

# tap = the next choice, then none
static func wing_next(h: Dictionary) -> String:
	var ch := wing_choices(h)
	if ch.is_empty():
		return ""
	var i := ch.find(wing(h))
	return String(ch[i + 1]) if i + 1 < ch.size() else ""

# a single number for the Heroes page: level, star and the weapon, weighted
static func power(save: Dictionary) -> int:
	var h := read(save)
	var id := selected(h)
	var gear := GearData.read(save)
	return roundi((40 + 18 * (level(h, id) - 1) + 80 * (tier(h, id) - 1) + 18 * (GearData.level(gear, gear.equipped["Weapon"]) - 1)) * (1.0 + edge(id, tier(h, id))))   # (with his rarity edge)

# ABILITY UPGRADES (2026-11-10): three per hero, bought IN ORDER with his own shards. The first
# two make the move bigger, the third changes what it does. Shards also pay for Ascend, so this is
# a real choice: a stronger button now, or the next rarity step sooner. Save hero.ability {id: n}
# = how many he has. The battle reads the count (stats "ability_ups"; the wingmate's "wing_ups").
const ABILITY_UP_COST := [10, 25, 45]
const ABILITY_UPS := {
	"rook":   [{"name": "Long Volley",   "text": "Volley lasts 6 seconds"},
			   {"name": "Heavy Volley",  "text": "Volley bolts hit 30% harder"},
			   {"name": "Piercing Volley", "text": "Volley bolts pass through enemies"}],
	"sparks": [{"name": "Wide Overload", "text": "Lightning jumps through 12 enemies"},
			   {"name": "High Voltage",  "text": "Overload hits about 30% harder"},
			   {"name": "Short Circuit", "text": "Enemies hit by Overload are stunned for 1.5 seconds"}],
	"frost":  [{"name": "Deep Freeze",   "text": "Whiteout holds for 4.5 seconds"},
			   {"name": "Bitter Cold",   "text": "Whiteout hits twice as hard"},
			   {"name": "Ice Wall",      "text": "Whiteout also mends 10% of the base shield"}],
	"hollow": [{"name": "Long Storm",    "text": "Phase Storm lasts 7 seconds"},
			   {"name": "Heavy Storm",   "text": "Phase Storm bolts hit 30% harder"},
			   {"name": "Out of Phase",  "text": "Nothing can hurt him during Phase Storm"}],
	"nyx":    [{"name": "Sharper Edge",  "text": "Execute finishes enemies below half health"},
			   {"name": "Long Mark",     "text": "The mark lasts 10 seconds"},
			   {"name": "Reaper",        "text": "Every enemy Execute puts down takes a second off its cooldown"}],
	"ember":  [{"name": "Slow Burn",     "text": "Firestorm burns for 6 seconds"},
			   {"name": "Scorched Sky",  "text": "Firestorm leaves five patches of burning ground"},
			   {"name": "Backdraft",     "text": "Firestorm opens with a blast that hits every enemy"}],
	"orbit":  [{"name": "Long Watch",    "text": "Night Watch lasts 8 seconds"},
			   {"name": "Keen Talons",   "text": "Night Watch rays hit 30% harder"},
			   {"name": "Moonlit",       "text": "Enemies a ray passes through are marked: every hit on them crits"}],
	"gizmo":  [{"name": "Long Storm",    "text": "Junk Storm lasts 6 seconds"},
			   {"name": "Heavy Scrap",   "text": "Falling scrap hits 30% harder"},
			   {"name": "Loose Change",  "text": "About one enemy in three the scrap hits drops a coin"}],
	"tundra": [{"name": "Big Slide",     "text": "Avalanche shoves the enemies half again as far"},
			   {"name": "Packed Snow",   "text": "Avalanche hits twice as hard"},
			   {"name": "Snowed In",     "text": "Enemies it hit stay slowed for 4 seconds"}],
	"inkwell": [{"name": "Thick Cloud",  "text": "Ink Cloud lasts 6 seconds"},
			   {"name": "Tar",           "text": "Enemies in the cloud are slowed far more"},
			   {"name": "Blind Spot",    "text": "Enemies in the cloud take 20% more damage"}],
	"mirage": [{"name": "Long Mirage",   "text": "Mirror Image lasts 8 seconds"},
			   {"name": "Sharp Copies",  "text": "Shots hit 30% harder while the phantoms fly"},
			   {"name": "Third Tail",    "text": "A third phantom joins them"}],
	"blaze":  [{"name": "Stagger",       "text": "Roar stuns for 2.5 seconds"},
			   {"name": "Searing Roar",  "text": "The fire Roar sets burns twice as hard"},
			   {"name": "Thunderclap",   "text": "Roar also hits every enemy hard"}],
	"cinder": [{"name": "Big Payload",   "text": "Carpet Bomb drops 12 bombs"},
			   {"name": "Heavy Bombs",   "text": "The bombs hit twice as hard"},
			   {"name": "Napalm",        "text": "The bombs leave burning ground"}],
	"tusk":   [{"name": "Wide Barge",    "text": "Tusk Charge clears a lane half again as wide"},
			   {"name": "Heavy Barge",   "text": "Tusk Charge hits twice as hard"},
			   {"name": "Cold Shoulder", "text": "Enemies it hits are frozen for 2 seconds"}],
	"prism":  [{"name": "Long Glare",    "text": "Kaleidoscope lasts 7 seconds"},
			   {"name": "Bright Light",  "text": "Shots hit 30% harder while it lasts"},
			   {"name": "Full Spectrum", "text": "Every hit splits into 5"}],
	"arc":    [{"name": "Wide Net",      "text": "Storm Net catches 14 enemies"},
			   {"name": "Live Wire",     "text": "Storm Net hits twice as hard"},
			   {"name": "Lockdown",      "text": "Enemies are held 3.5 seconds"}],
	"solstice": [{"name": "Long Night",  "text": "Constellation lasts 8 seconds"},
			   {"name": "Bright Stars",  "text": "Motes hit twice as hard while it lasts"},
			   {"name": "Supernova",     "text": "At the end each mote bursts on an enemy"}],
	"berg":   [{"name": "Long Winter",   "text": "Glacier lasts 7 seconds"},
			   {"name": "Flash Freeze",  "text": "Enemies in the aura freeze 2 s as it starts"},
			   {"name": "Calving",       "text": "At the end the ice bursts on all in it"}],
}


# THE MOVE'S NUMBERS WITH THE UPGRADES BOUGHT (`ups` = 0..3, Heroes.ability_ups): the same numbers
# battle.gd _ability_effect / _hk_ability use, so the sheet never says 4 s above a ticked "lasts 6 s".
static func ability_stats(id: String, ups: int) -> Array:
	var u1 := ups >= 1
	var u2 := ups >= 2
	match id:
		"rook":
			return ["%d s at 2.5x fire rate" % (6 if u1 else 4)]
		"sparks":
			return ["Hits the %d nearest enemies" % (12 if u1 else 8), "%dx a shot's damage each" % (9 if u2 else 7)]
		"frost":
			return ["Enemies frozen %s s" % ("4.5" if u1 else "3"), "A boss is slowed instead"]
		"hollow":
			return ["%d s of shots that pierce every enemy" % (7 if u1 else 5), "+43% fire rate"]
		"nyx":
			return ["Enemies under %d%% health fall" % (50 if u1 else 40), "The rest are marked %d s: every hit crits" % (10 if u2 else 6)]
		"ember":
			return ["Every enemy burns for %d s" % (6 if u1 else 4), "%d patches of burning ground" % (5 if u2 else 3)]
		"orbit":
			return ["%d s of shots that pierce and always crit" % (8 if u1 else 6)]
		"gizmo":
			return ["%d s of falling scrap" % (6 if u1 else 4)]
		"tundra":
			return ["Shoves enemies back", "%dx a shot's damage each" % (6 if u2 else 3)]
		"inkwell":
			return ["%d s: enemies cannot shoot (not bosses)" % (6 if u1 else 4), "Enemies slowed %d%%" % (60 if u2 else 35)]
		"mirage":
			return ["%d s, %d copies" % [8 if u1 else 6, 3 if ups >= 3 else 2], "Each copy fires at half strength"]
		"blaze":
			return ["Shoves enemies back, stuns %s s" % ("2.5" if u1 else "1.5"), "Sets them burning for 4 s"]
		"cinder":
			return ["%d bombs, %dx a shot's damage each" % [12 if u1 else 8, 6 if u2 else 3], "Sets them burning for 3 s"]
		"tusk":
			return ["Knocks enemies back, %s" % ("frozen 2 s" if ups >= 3 else "stuns 1 s"), "%dx a shot's damage each" % (8 if u2 else 4)]
		"prism":
			return ["%d s: every hit splits into %d" % [7 if u1 else 5, 5 if ups >= 3 else 3], "Splits dazzle what they hit"]
		"arc":
			return ["The %d nearest held %s s (a boss slowed)" % [14 if u1 else 10, "3.5" if ups >= 3 else "2"], "%dx a shot's damage each" % (10 if u2 else 5)]
		"solstice":
			var sl: Array = ["%d s: all her motes, twice as fast" % (8 if u1 else 6)]
			if u2:
				sl.append("Motes hit twice as hard")
			if ups >= 3:
				sl.append("At the end each mote bursts")
			return sl
		"berg":
			var bl: Array = ["%d s: the aura twice as wide" % (7 if u1 else 5), "Enemy shots in it shatter"]
			if u2:
				bl.append("Enemies in it freeze 2 s as it starts")
			if ups >= 3:
				bl.append("At the end it bursts: 5x a shot")
			return bl
	return Array(ABILITIES.get(id, {}).get("stats", []))
static func ability_ups(h: Dictionary, id: String) -> int:
	var a = h.get("ability", {})
	if typeof(a) != TYPE_DICTIONARY:
		return 0
	return clampi(int(a.get(id, 0)), 0, 3)

# shards for his next ability upgrade (0 = he has all three)
static func ability_up_cost(h: Dictionary, id: String) -> int:
	var n := ability_ups(h, id)
	return int(ABILITY_UP_COST[n]) if n < 3 else 0

static func why_not_ability_up(h: Dictionary, id: String) -> String:
	if not owned(h, id):
		return "Unlock him first"
	if ability_ups(h, id) >= 3:
		return "All three bought"
	if DevTools.on:
		return ""
	var short := ability_up_cost(h, id) - shards(h, id)
	return "" if short <= 0 else "%d more shards" % short

static func ability_up(h: Dictionary, id: String) -> String:
	var why := why_not_ability_up(h, id)
	if why != "":
		return why
	if not DevTools.on:
		h.shards[id] = shards(h, id) - ability_up_cost(h, id)
	if typeof(h.get("ability", null)) != TYPE_DICTIONARY:
		h["ability"] = {}
	h.ability[id] = ability_ups(h, id) + 1
	return ""
