class_name StageData
extends RefCounted
# Everything about stages in one place: areas and zones (the look and story per 10 and
# per 5 stages), enemy definitions, and the wave list for a stage. Tune numbers here,
# not in battle.gd.

# ---- areas (ROADMAP 1.0): a planet every 10 stages, ending with its boss. Each area has
# two zones of 5 stages (A in orbit, B down at the surface; a mini-boss ends zone A), so
# the painted world changes every 5 stages and the planet every 10. "brief" is the comms
# message shown the first time you reach the area. Later areas reuse the Hive bugs until
# their own enemy families are painted (LUNA-BRIEF-areas.md).
const AREAS := [
	{"name": "Hive World", "boss": "Hive Mother",
		"brief": "Pilot, the swarms come from this planet. Hold the base, thin the swarm, and find the Hive Mother."},
	{"name": "Scrap Belt", "boss": "Salvage Queen",
		"brief": "A ring of wrecked ships. Machines nest in the junk: watch for anything that moves in the debris."},
	{"name": "Magma World", "boss": "Caldera Queen",
		"brief": "The crust is cracking. Heat haze, ash and creatures that thrive in it. Keep your shield up."},
	{"name": "Crystal World", "boss": "Monolith Queen",
		"brief": "Frozen seas and crystal spires. Beautiful, and full of things that want you gone."},
	{"name": "Plasma Storm", "boss": "Stormheart",
		"brief": "A gas giant wrapped in lightning. The storm charges them up: stay sharp."},
	{"name": "Sentinel World", "boss": "Sentinel",
		"brief": "A dead machine planet. Something here is still awake, and it has been waiting for us."},
]
# what each planet is, in a few words (the Campaign's planet boxes; Rudy's phone notes 7 Dec, Modes 10)
const AREA_TAGS := ["Bug nests", "Ship graveyard", "Lava and ash", "Frozen crystal spires", "A lightning storm", "A dead machine world"]

# Zones: 5 stages each, two per area. Colours tint the sky, rim and shield (used only if a
# zone has no painting); "bg" is Luna's painted world (backdrops/<bg>.webp).
const SECTORS := [
	{"name": "Ember Reach", "stages": ["Ember Reach", "Nova Drift", "Cinder Belt", "Halo Verge", "Ion Fields"],
		"sky_top": Color(0.04, 0.07, 0.20), "sky_bot": Color(0.012, 0.016, 0.045), "rim": Color(0.15, 0.55, 0.95), "glow": Color(0.1, 0.4, 0.8), "bg": "hive_a"},
	{"name": "Glow Caverns", "stages": ["Shard Field", "Ring Gap", "Dust Veil", "Ashen Moon", "Broken Crown"],
		"sky_top": Color(0.10, 0.07, 0.18), "sky_bot": Color(0.02, 0.015, 0.04), "rim": Color(0.55, 0.45, 0.95), "glow": Color(0.35, 0.25, 0.7), "bg": "hive_b"},
	{"name": "Wreck Ring", "stages": ["Hull Drift", "Rust Field", "Torn Keel", "Salvage Gate", "Iron Graves"],
		"sky_top": Color(0.06, 0.06, 0.09), "sky_bot": Color(0.01, 0.01, 0.02), "rim": Color(0.8, 0.55, 0.3), "glow": Color(0.4, 0.3, 0.2), "bg": "scrap"},
	{"name": "Junk Tide", "stages": ["Scrap Wake", "Gear Storm", "Bent Spire", "Dead Dock", "Breaker Yard"],
		"sky_top": Color(0.06, 0.06, 0.09), "sky_bot": Color(0.01, 0.01, 0.02), "rim": Color(0.8, 0.55, 0.3), "glow": Color(0.4, 0.3, 0.2), "bg": "scrap"},
	{"name": "Cinder Belt", "stages": ["Lava Seam", "Ash Plain", "Pyre Ridge", "Smolder Deep", "Furnace Gate"],
		"sky_top": Color(0.20, 0.07, 0.04), "sky_bot": Color(0.04, 0.012, 0.01), "rim": Color(1.0, 0.5, 0.2), "glow": Color(0.8, 0.3, 0.1), "bg": "magma"},
	{"name": "Furnace Deep", "stages": ["Ember Vent", "Molten Run", "Slag Crown", "Caldera", "Heart of Fire"],
		"sky_top": Color(0.20, 0.07, 0.04), "sky_bot": Color(0.04, 0.012, 0.01), "rim": Color(1.0, 0.5, 0.2), "glow": Color(0.8, 0.3, 0.1), "bg": "magma"},
	{"name": "Halo Verge", "stages": ["Frost Spire", "Glass Sea", "Rime Hollow", "Crystal Reach", "White Ring"],
		"sky_top": Color(0.06, 0.14, 0.22), "sky_bot": Color(0.01, 0.03, 0.05), "rim": Color(0.6, 0.95, 1.0), "glow": Color(0.3, 0.7, 0.9), "bg": "crystal"},
	{"name": "Prism Depths", "stages": ["Shard Maze", "Mirror Lake", "Cold Light", "Facet Gorge", "Crystal Throne"],
		"sky_top": Color(0.06, 0.14, 0.22), "sky_bot": Color(0.01, 0.03, 0.05), "rim": Color(0.6, 0.95, 1.0), "glow": Color(0.3, 0.7, 0.9), "bg": "crystal"},
	{"name": "Ion Fields", "stages": ["Storm Edge", "Thunderhead", "Static Sea", "Charge Belt", "Eye of Ion"],
		"sky_top": Color(0.10, 0.05, 0.22), "sky_bot": Color(0.01, 0.03, 0.02), "rim": Color(0.6, 0.9, 0.5), "glow": Color(0.5, 0.2, 0.9), "bg": "plasma"},
	{"name": "Storm Crown", "stages": ["Arc Fall", "Pulse Line", "Volt Rift", "Sky Furnace", "Crown of Storms"],
		"sky_top": Color(0.10, 0.05, 0.22), "sky_bot": Color(0.01, 0.03, 0.02), "rim": Color(0.6, 0.9, 0.5), "glow": Color(0.5, 0.2, 0.9), "bg": "plasma"},
	{"name": "Null Reach", "stages": ["Dead Grid", "Silent Core", "Null Gate", "Last Array", "Cold Signal"],
		"sky_top": Color(0.02, 0.02, 0.05), "sky_bot": Color(0.0, 0.0, 0.01), "rim": Color(0.2, 1.0, 0.8), "glow": Color(0.1, 0.5, 0.5), "bg": "sentinel"},
	{"name": "Core Array", "stages": ["Black Lattice", "Echo Vault", "Prime Node", "Gate Zero", "The Sentinel"],
		"sky_top": Color(0.02, 0.02, 0.05), "sky_bot": Color(0.0, 0.0, 0.01), "rim": Color(0.2, 1.0, 0.8), "glow": Color(0.1, 0.5, 0.5), "bg": "sentinel"},
]
const MAX_STAGE := 60

# THE INCOME DIAL (REVIEW-pods.md part E, 2026-12-01; Rudy: "if you're getting 5,000 coins every time you do a
# run and you start unlocking stuff so easily, there's really no incentive"). What a fight's coins are
# multiplied by, by stage: [stage, share], read off in a straight line between two rows. The first planet is
# untouched (an upgrade nearly every fight in the first hour); it slides down from there. It touches COINS
# only, not parts, shards or pilot XP, and no price. EVERY COIN A FIGHT PAYS GOES THROUGH IT (2026-12-02,
# REVIEW-economy-2.md): the bugs and pickups, the salvage pile (salvage_coins), Boss Rush rounds
# (BossRush.round_coins) and Patrol; the Salvage card is a share of it. To undo it: one row, [1, 1.0].
# (2026-12-02: rows raised where the salvage pile, undialled until then, was a big part of a win, so a won
# fight pays what it did, within 4% a planet: was 0.5 / 0.3 / 0.25 / 0.42 / 0.42 / 0.25 / 0.25 / 0.17)
const COIN_PAY := [[8, 1.0], [20, 0.54], [30, 0.335], [40, 0.305], [41, 0.48], [45, 0.48], [46, 0.29], [55, 0.31], [56, 0.255], [60, 0.21]]
const SALVAGE_DIALLED := true   # (read by tools/dev/economy_check.gd: the salvage pile goes through the dial)

# the coins a salvage drop of `rarity` pays on `stage` (GearData.DROP_COINS through the dial)
static func salvage_coins(rarity: String, stage: int) -> int:
	return roundi(float(GearData.drop_coins(rarity)) * coin_pay(stage))
static func coin_pay(stage: int) -> float:
	if stage <= int(COIN_PAY[0][0]):
		return float(COIN_PAY[0][1])
	for i in COIN_PAY.size() - 1:
		if stage <= int(COIN_PAY[i + 1][0]):
			var k: float = float(stage - int(COIN_PAY[i][0])) / maxf(float(int(COIN_PAY[i + 1][0]) - int(COIN_PAY[i][0])), 1.0)
			return lerpf(float(COIN_PAY[i][1]), float(COIN_PAY[i + 1][1]), k)
	return float(COIN_PAY[-1][1])

# The highest Elite stage you may play (Rudy, dev168): Elite is its own ladder (save
# "elite_unlocked" = the next Elite stage, opened by Elite wins) but it never runs ahead of
# your Standard progress: Elite stage N needs Standard stage N cleared (stage_unlocked > N).
# the highest Standard stage you may pick (dev mode opens every stage in every mode, Rudy dev189)
static func stage_top(save: Dictionary) -> int:
	return MAX_STAGE if DevTools.on else clampi(int(save.get("stage_unlocked", 1)), 1, MAX_STAGE)

static func elite_top(save: Dictionary) -> int:
	if DevTools.on:
		return MAX_STAGE
	var ladder := clampi(int(save.get("elite_unlocked", 1)), 1, MAX_STAGE)
	var cleared := clampi(int(save.get("stage_unlocked", 1)) - 1, 1, MAX_STAGE)
	return mini(ladder, cleared)

# The zone a stage is in (5 stages each).
static func sector(stage: int) -> Dictionary:
	return SECTORS[clampi((stage - 1) / 5, 0, SECTORS.size() - 1)]

# The area (planet) a stage is in, 0-based, and the area data.
static func area_index(stage: int) -> int:
	return clampi((stage - 1) / 10, 0, AREAS.size() - 1)

static func area(stage: int) -> Dictionary:
	return AREAS[area_index(stage)]

# 1..10 inside the area
static func area_stage(stage: int) -> int:
	return (stage - 1) % 10 + 1

# "mini" ends zone A (stage 5 of an area), "boss" ends the area (stage 10), else "".
static func boss_kind(stage: int) -> String:
	var s := area_stage(stage)
	return "boss" if s == 10 else ("mini" if s == 5 else "")

static func stage_name(stage: int) -> String:
	var s := sector(stage)
	return s.stages[(stage - 1) % 5]

# ---- enemies: how each one looks and behaves. "move" is handled in battle.gd. ----
# hp/coins are stage-1 values; xp_tier 0..3 = shard/prism/ember/star (1/3/6/10 XP), -1 = no gem.
# base_dmg = what it does to the shield/hull if it reaches the base. intro = the line on
# the "new enemy" card the first time a player meets it (empty = no card).
# Roles (Rudy, 2026-11-03): Scout = the swarm, Drifter = the tank that bursts into spores,
# Spitter = the shooter (the one bug that attacks the pilot), Diver = kamikaze on the base.
# ENEMY STYLES (ENEMY-VARIETY-PLAN.md, 2026-12-04): "move" is the ROLE and never changes (the fight, the
# autopilot, stage_intel.gd and the simulators read it: "dive" = a kamikaze, "hover" = a shooter). HOW a
# role is played is the family's own style, read inside that role's code in battle.gd (off with SIM_STYLES=0):
#   "rush" (a diver): "lock" = stop, red line, dive straight (today's; kept for the Sentinel Lancet), "darts" =
#     the Hive Stinger's three short darts, "missile" = the Scrap Dart's curve from a top corner, fixed at launch.
#     Still "lock" until their family is built: the Comet ("meteor"), the Dagger ("split"), the Flash ("zigzag").
#   "fire" (a shooter): "aimed" = a straight shot (today's), "lob" = the Hive Spitter's goo in an arc that hurts
#     only where it lands, "burst" = the Rivet Gun's three rivets on one line (lands at most once). To come:
#     "mortar", "fan3", "mine", "laser".
#   "way" (fodder and tanks): "drone" = the Mite's straight legs and hard stops, "conveyor" = the Hulk straight
#     down at an even pace (it stops only to Rebuild a Mite from a Junk Bolt). To come: "ember", "mirror", "march".
const ENEMIES := {
	"scout":   {"tex": "res://enemies/scout.png",   "size": 34.0, "hp": 1.6, "speed": 62.0, "move": "flit",
		"xp_tier": 0, "coins": 1, "traits": ["swarm"], "base_dmg": 10.0,
		"intro": "Fast swarm bug. They come in numbers: keep firing!"},
	"drifter": {"tex": "res://enemies/drifter.png", "size": 44.0, "hp": 4.0, "speed": 48.0, "move": "scurve",
		"xp_tier": 0, "coins": 1, "traits": ["swarm", "fast"], "base_dmg": 13.0, "spores": 1,
		"intro": "Tough. Bursts into a spore when it dies: shoot that too!", "line": "Tough; bursts into a spore"},
	"spitter": {"tex": "res://enemies/spitter.png", "size": 38.0, "hp": 4.0, "speed": 40.0, "move": "hover",
		"xp_tier": 0, "coins": 2, "traits": ["shooter"], "fire_every": 3.4, "base_dmg": 14.0, "fire": "lob",
		"intro": "Lobs goo where you stand. Step out of its shadow!", "line": "Spits goo at you"},
	"diver":   {"tex": "res://enemies/diver.png",   "size": 36.0, "hp": 3.0, "speed": 55.0, "move": "dive",
		"xp_tier": 1, "coins": 2, "traits": ["fast"], "base_dmg": 13.0, "dive_mult": 2.0, "rush": "darts",
		"intro": "Darts at your base in three hops. Shoot it while it stops!"},
	"hive_mother": {"tex": "res://enemies/hive_mother.png", "name": "Hive Mother", "size": 120.0, "hp": 60.0, "speed": 22.0, "move": "boss",
		"xp_tier": 3, "coins": 40, "traits": ["boss"], "lay_every": 6.0, "base_dmg": 0.0, "launch_every": 7.0,
		"intro": "Drops egg clutches that hatch Scouts. Shoot the eggs!"},
	# the Hive's own mini-boss (Rudy 2026-12-02: the Hive Mother was both its mini-boss and its boss): a hive
	# warrior with no sacs and no brood. It throws FANS of slow venom spines and breathes a WALL of poison mist
	# that drifts down the sky with one gap to fly through (battle.gd THORNWING block). Until Luna's own pieces
	# come (brief: Desktop "Luna to-do 3 Dec/2 hive mini-boss"), the fight draws it from the Diver's pieces and
	# the Hive Mother's claws, much bigger; "tex_stand_in" is the picture menus show until enemies/thornwing.png exists.
	"thornwing": {"tex": "res://enemies/thornwing.png", "tex_stand_in": "res://enemies/diver.png", "name": "Thornwing", "size": 120.0, "hit_size": 104.0, "hp": 70.0, "speed": 24.0, "move": "boss",
		"xp_tier": 2, "coins": 24, "traits": ["boss"], "base_dmg": 0.0,
		"intro": "Spits venom spines and walls of poison: fly through the gap! Hit it as it rears."},
	# spore pod from a dying Drifter: drifts down slowly; shoot it or it chips the shield
	# a supply drop (battle SUPPLIES): not a bug; shoot it open for a choice of two
	"crate":   {"tex": "", "size": 46.0, "hp": 5.0, "speed": 0.0, "move": "crate",
		"xp_tier": -1, "coins": 0, "traits": [], "base_dmg": 0.0, "intro": ""},
	"spore":   {"tex": "", "size": 16.0, "hp": 1.0, "speed": 34.0, "move": "spore",
		"xp_tier": -1, "coins": 0, "traits": ["swarm"], "base_dmg": 4.0, "intro": ""},
	# a Hive Mother's clutch (ENEMY STYLES): one of her own egg sacs (hive_sacs_full, a third of its size), dropped
	# from her back; it drifts down and hatches into her brood after battle.gd CLUTCH_T seconds unless it is shot
	"clutch":  {"tex": "", "size": 40.0, "hp": 2.0, "speed": 30.0, "move": "clutch",
		"xp_tier": -1, "coins": 0, "traits": [], "base_dmg": 0.0, "intro": ""},
	# THE SCRAP BELT FAMILY (Luna, dev198; queue 17 b): junk machines the bugs built, planet 2 on.
	# Each takes a Hive role so the moves carry over; "family" = drawn by EnemyRig.draw_machine
	# (no tex: whole pictures live in enemies/scrap/). Families stack: the bugs never leave.
	"mite":    {"tex": "", "family": "scrap", "size": 34.0, "hp": 1.8, "speed": 66.0, "move": "flit", "way": "drone",
		"xp_tier": 0, "coins": 1, "traits": ["swarm"], "base_dmg": 10.0,
		"intro": "A tin-can drone on two rotors. Straight lines, hard stops: keep firing!", "line": "Fast swarm"},
	"hulk":    {"tex": "", "family": "scrap", "size": 46.0, "hp": 5.0, "speed": 44.0, "move": "scurve", "way": "conveyor",
		"xp_tier": 0, "coins": 2, "traits": ["armoured"], "base_dmg": 14.0, "spores": 2, "spawns_on_death": "bolt",
		"intro": "Builds Mites from Junk Bolts it pulls in. Shoot the bolts, or the Hulk!", "line": "Tough; builds Mites from bolts"},
	"rivet":   {"tex": "", "family": "scrap", "size": 38.0, "hp": 4.2, "speed": 40.0, "move": "hover",
		"xp_tier": 0, "coins": 2, "traits": ["shooter"], "fire_every": 3.6, "base_dmg": 14.0, "shot": "rivet", "fire": "burst",
		"intro": "Slides, stops, fires three rivets in a line. Its pod glows first: move!"},
	"dart":    {"tex": "", "family": "scrap", "size": 40.0, "hp": 3.2, "speed": 58.0, "move": "dive",
		"xp_tier": 1, "coins": 2, "traits": ["fast"], "base_dmg": 14.0, "dive_mult": 2.3, "rush": "missile",
		"intro": "A missile from a corner. The pod it swoops at glows: shoot it first!", "line": "Swoops at your base"},
	"bolt":    {"tex": "", "family": "scrap", "size": 16.0, "hp": 1.2, "speed": 36.0, "move": "spore",
		"xp_tier": -1, "coins": 0, "traits": ["swarm"], "base_dmg": 5.0, "intro": ""},
	# the mini-boss: a crane-claw machine that grabs a turret's socket and must be shot off
	"wrecker": {"tex": "", "family": "scrap", "name": "Wrecker", "size": 96.0, "hp": 58.0, "speed": 26.0, "move": "wrecker",
		"xp_tier": 2, "coins": 24, "traits": ["boss", "armoured"], "base_dmg": 0.0, "grab_every": 7.0,
		"intro": "Grabs a pod and drains your shield. Throws rivets at you. Shoot it off!"},
	# the boss: a crane queen whose hold opens to release Mites; angry, she launches Darts
	"queen":   {"tex": "", "family": "scrap", "name": "Salvage Queen", "size": 120.0, "hp": 64.0, "speed": 22.0, "move": "boss",
		"xp_tier": 3, "coins": 40, "traits": ["boss", "armoured"], "lay_every": 6.0, "base_dmg": 0.0, "launch_every": 7.0,
		"spawns": "mite", "launches": "dart",
		"intro": "A crane on a rail. Her hold drops Mites and rebuilds bolts: hit her!"},
	# THE MAGMA WORLD FAMILY (Luna, 2026-11-10): creatures of black rock and lava, planet 3 on.
	# Each takes a role the game already knows (EnemyRig.MACHINES draws them from enemies/magma/).
	"cinder":  {"tex": "", "family": "magma", "name": "Cinder Fly", "size": 34.0, "hp": 1.7, "speed": 70.0, "move": "flit",
		"xp_tier": 0, "coins": 1, "traits": ["swarm", "fast"], "base_dmg": 10.0,
		"intro": "A lump of rock on wings of lava-glass. The fastest swarm yet: keep firing!", "line": "Fast swarm"},
	"crust":   {"tex": "", "family": "magma", "name": "Crust Back", "size": 48.0, "hp": 6.0, "speed": 40.0, "move": "scurve",
		"xp_tier": 0, "coins": 2, "traits": ["armoured"], "base_dmg": 15.0, "spores": 3, "spawns_on_death": "coal",
		"intro": "Slow and thick-shelled. Bursts into three Hot Coals when it dies: shoot those too!", "line": "Tough; bursts into small ones"},
	"spitfire": {"tex": "", "family": "magma", "name": "Spitfire", "size": 40.0, "hp": 4.4, "speed": 40.0, "move": "hover",
		"xp_tier": 0, "coins": 2, "traits": ["shooter"], "fire_every": 3.8, "base_dmg": 14.0, "shot": "lava", "fire": "aimed",
		"intro": "Spits lava; its back sac swells first: move! Drops lava where it dies."},
	"comet":   {"tex": "", "family": "magma", "name": "Comet", "size": 42.0, "hp": 3.4, "speed": 60.0, "move": "dive",
		"xp_tier": 1, "coins": 2, "traits": ["fast"], "base_dmg": 15.0, "dive_mult": 2.5, "rush": "lock",
		"intro": "A shard of white-hot rock. Locks on, then falls on your base. Shoot it first!", "line": "Falls on your base"},
	"coal":    {"tex": "", "family": "magma", "name": "Hot Coal", "size": 16.0, "hp": 1.3, "speed": 38.0, "move": "spore",
		"xp_tier": -1, "coins": 0, "traits": ["swarm"], "base_dmg": 5.0, "intro": ""},
	# the mini-boss: a furnace crab whose mouth opens to pour Hot Coals down on the base
	"smelter": {"tex": "", "family": "magma", "name": "Smelter", "size": 100.0, "hp": 60.0, "speed": 24.0, "move": "boss",
		"xp_tier": 2, "coins": 26, "traits": ["boss", "armoured"], "lay_every": 5.5, "base_dmg": 0.0, "launch_every": 8.0,
		"spawns": "coal", "launches": "comet",
		"intro": "Its furnace mouth opens to pour Hot Coals on your base. Hit it while it pours!"},
	# the boss: a living volcano whose crater opens to throw Cinder Flies; angry, she hurls Comets
	"caldera": {"tex": "", "family": "magma", "name": "Caldera Queen", "size": 124.0, "hp": 68.0, "speed": 22.0, "move": "boss",
		"xp_tier": 3, "coins": 44, "traits": ["boss", "armoured"], "lay_every": 6.0, "base_dmg": 0.0, "launch_every": 6.5,
		"spawns": "cinder", "launches": "comet",
		"intro": "Her crater erupts with Cinder Flies. Hit her while it is open!"},
	# THE CRYSTAL WORLD FAMILY (Luna, 2026-11-26): living violet crystal with a pink heart, planet 4 on.
	# Each takes a role the game already knows (EnemyRig.MACHINES draws them from enemies/crystal/).
	"sliver":  {"tex": "", "family": "crystal", "name": "Sliver", "size": 34.0, "hp": 1.8, "speed": 72.0, "move": "flit",
		"xp_tier": 0, "coins": 1, "traits": ["swarm", "fast"], "base_dmg": 10.0,
		"intro": "A small shard on two fins. Fast, weak and many: keep firing!", "line": "Fast swarm"},
	"geode":   {"tex": "", "family": "crystal", "name": "Geode", "size": 50.0, "hp": 6.6, "speed": 38.0, "move": "scurve",
		"xp_tier": 0, "coins": 2, "traits": ["armoured"], "base_dmg": 15.0, "spores": 3, "spawns_on_death": "shardling",
		"intro": "A stone ball that shields crystals near it. Bursts into Shardlings: break it first!"},
	"lancer":  {"tex": "", "family": "crystal", "name": "Lancer", "size": 42.0, "hp": 4.6, "speed": 40.0, "move": "hover",
		"xp_tier": 0, "coins": 2, "traits": ["shooter"], "fire_every": 3.8, "base_dmg": 14.0, "shot": "shard", "fire": "aimed",
		"intro": "Fires fast shards from its spike. The bud on its back opens before it shoots: move!"},
	"spike":   {"tex": "", "family": "crystal", "name": "Dagger", "size": 44.0, "hp": 3.6, "speed": 60.0, "move": "dive",
		"xp_tier": 1, "coins": 2, "traits": ["fast"], "base_dmg": 16.0, "dive_mult": 2.6, "rush": "lock",
		"intro": "A blade of crystal. Locks on, then falls on your base point first. Shoot it first!", "line": "Falls on your base"},
	"shardling": {"tex": "", "family": "crystal", "name": "Shardling", "size": 18.0, "hp": 1.4, "speed": 40.0, "move": "spore",
		"xp_tier": -1, "coins": 0, "traits": ["swarm"], "base_dmg": 5.0, "intro": ""},
	# the mini-boss: a core inside a turning ring of six plates; the core opens to pour Shardlings on the base
	"refractor": {"tex": "", "family": "crystal", "name": "Refractor", "size": 100.0, "hp": 62.0, "speed": 24.0, "move": "boss",
		"xp_tier": 2, "coins": 28, "traits": ["boss", "armoured"], "lay_every": 5.5, "base_dmg": 0.0, "launch_every": 8.0,
		"spawns": "shardling", "launches": "spike",
		"intro": "Its core opens to pour Shardlings on your base. Hit it while it is open!"},
	# the boss: the biggest crystal of the planet; her core opens to let Slivers out; angry, she throws Daggers
	"monolith": {"tex": "", "family": "crystal", "name": "Monolith Queen", "size": 122.0, "hp": 72.0, "speed": 22.0, "move": "boss",
		"xp_tier": 3, "coins": 48, "traits": ["boss", "armoured"], "lay_every": 6.0, "base_dmg": 0.0, "launch_every": 6.5,
		"spawns": "sliver", "launches": "spike",
		"intro": "Her core opens to let Slivers out. Hit her while it is open!"},
	# THE PLASMA STORM FAMILY (Luna, 2026-11-26): dark blue storm-glass and yellow-white lightning, planet 5
	# on. Each takes a role the game already knows (EnemyRig.MACHINES draws them from enemies/plasma/).
	"mote":    {"tex": "", "family": "plasma", "name": "Spark Mote", "size": 40.0, "hp": 1.8, "speed": 76.0, "move": "blink",
		"xp_tier": 0, "coins": 1, "traits": ["swarm", "fast"], "base_dmg": 10.0,
		"intro": "A glass ball on two bright fins. Fast, weak and many: keep firing!", "line": "Fast swarm"},
	"nimbus":  {"tex": "", "family": "plasma", "name": "Nimbus", "size": 52.0, "hp": 7.0, "speed": 36.0, "move": "scurve",
		"xp_tier": 0, "coins": 2, "traits": ["armoured"], "base_dmg": 15.0, "spores": 3, "spawns_on_death": "static",
		"intro": "A slow thundercloud. Stops to throw lightning straight down: step aside!", "line": "Throws lightning down at you"},
	"arcer":   {"tex": "", "family": "plasma", "name": "Arc Caster", "size": 46.0, "hp": 4.8, "speed": 40.0, "move": "hover",
		"xp_tier": 0, "coins": 2, "traits": ["shooter"], "fire_every": 3.6, "base_dmg": 14.0, "shot": "arc", "fire": "aimed",
		"intro": "Throws lightning from its prong. The bulb on its back swells before it throws: move!"},
	"flash":   {"tex": "", "family": "plasma", "name": "Flash", "size": 50.0, "hp": 3.6, "speed": 62.0, "move": "dive",
		"xp_tier": 1, "coins": 2, "traits": ["fast"], "base_dmg": 16.0, "dive_mult": 2.7, "rush": "lock",
		"intro": "A living lightning bolt. Locks on, then strikes your base. Shoot it first!", "line": "Strikes your base"},
	"static":  {"tex": "", "family": "plasma", "name": "Static Bead", "size": 24.0, "hp": 1.4, "speed": 40.0, "move": "spore",
		"xp_tier": -1, "coins": 0, "traits": ["swarm"], "base_dmg": 5.0, "intro": ""},
	# the mini-boss: six plates turning round the eye of the storm; the eye opens to throw Static Beads at the base
	"tempest": {"tex": "", "family": "plasma", "name": "Tempest", "size": 104.0, "hp": 66.0, "speed": 24.0, "move": "boss",
		"xp_tier": 2, "coins": 30, "traits": ["boss", "armoured"], "lay_every": 5.5, "base_dmg": 0.0, "launch_every": 8.0,
		"spawns": "static", "launches": "flash",
		"intro": "Its eye opens to throw Static Beads at your base. Hit it while it is open!"},
	# the boss: a ball of lightning in a cage of storm-glass; the cage opens to let Spark Motes out; angry, it throws Flashes
	"stormheart": {"tex": "", "family": "plasma", "name": "Stormheart", "size": 126.0, "hp": 78.0, "speed": 22.0, "move": "boss",
		"xp_tier": 3, "coins": 52, "traits": ["boss", "armoured"], "lay_every": 6.0, "base_dmg": 0.0, "launch_every": 6.5,
		"spawns": "mote", "launches": "flash",
		"intro": "Its cage opens to let Spark Motes out. Hit it while it is open!"},
	# THE SENTINEL WORLD FAMILY (Luna, 2026-11-26): white armour, matt black joints, one red eye, planet 6
	# (the last). Each takes a role the game already knows (EnemyRig.MACHINES draws them from enemies/sentinel/).
	"probe":   {"tex": "", "family": "sentinel", "name": "Probe", "size": 42.0, "hp": 1.9, "speed": 78.0, "move": "flit",
		"xp_tier": 0, "coins": 1, "traits": ["swarm", "fast"], "base_dmg": 10.0,
		"intro": "A small white pod on two swept wings. Fast, weak and many: keep firing!", "line": "Fast swarm"},
	"bulwark": {"tex": "", "family": "sentinel", "name": "Bulwark", "size": 54.0, "hp": 7.4, "speed": 34.0, "move": "scurve",
		"xp_tier": 0, "coins": 2, "traits": ["armoured"], "base_dmg": 15.0, "spores": 3, "spawns_on_death": "nanite",
		"intro": "A slow slab of white armour. Bursts into three Nanites: shoot those too!", "line": "Tough; bursts into small ones"},
	"gunner":  {"tex": "", "family": "sentinel", "name": "Gunner", "size": 48.0, "hp": 4.8, "speed": 40.0, "move": "hover",
		"xp_tier": 0, "coins": 2, "traits": ["shooter"], "fire_every": 3.5, "base_dmg": 14.0, "shot": "laser", "fire": "aimed",
		"intro": "A floating gun. The cell on its back lights up red before it fires: move!", "line": "Fires at your hero"},
	"lancet":  {"tex": "", "family": "sentinel", "name": "Lancet", "size": 52.0, "hp": 3.6, "speed": 62.0, "move": "dive",
		"xp_tier": 1, "coins": 2, "traits": ["fast"], "base_dmg": 16.0, "dive_mult": 2.8, "rush": "lock",
		"intro": "A white needle with a red tip. Locks on, then dives at your base. Shoot it first!", "line": "Dives at your base"},
	"nanite":  {"tex": "", "family": "sentinel", "name": "Nanite", "size": 24.0, "hp": 1.4, "speed": 40.0, "move": "spore",
		"xp_tier": -1, "coins": 0, "traits": ["swarm"], "base_dmg": 5.0, "intro": ""},
	# the mini-boss: a great white disc with one eye; the bay in its nose opens to let Nanites out
	"overseer": {"tex": "", "family": "sentinel", "name": "Overseer", "size": 106.0, "hp": 70.0, "speed": 24.0, "move": "boss",
		"xp_tier": 2, "coins": 32, "traits": ["boss", "armoured"], "lay_every": 5.5, "base_dmg": 0.0, "launch_every": 8.0,
		"spawns": "nanite", "launches": "lancet",
		"intro": "The bay in its nose opens to let Nanites out. Hit it while it is open!"},
	# the LAST boss: the machine mind itself; its dome opens on the red core to let Probes out; angry, it sends Lancets
	"prime":   {"tex": "", "family": "sentinel", "name": "Sentinel", "size": 130.0, "hp": 84.0, "speed": 22.0, "move": "boss",
		"xp_tier": 3, "coins": 56, "traits": ["boss", "armoured"], "lay_every": 6.0, "base_dmg": 0.0, "launch_every": 6.5,
		"spawns": "probe", "launches": "lancet",
		"intro": "Its dome opens on a red core to let Probes out. Hit it while it is open!"},
}
const SENTINEL := ["probe", "bulwark", "gunner", "lancet", "nanite", "overseer", "prime"]
const PLASMA := ["mote", "nimbus", "arcer", "flash", "static", "tempest", "stormheart"]
const SCRAP := ["mite", "hulk", "rivet", "dart", "bolt", "wrecker", "queen"]
const MAGMA := ["cinder", "crust", "spitfire", "comet", "coal", "smelter", "caldera"]
const CRYSTAL := ["sliver", "geode", "lancer", "spike", "shardling", "refractor", "monolith"]

static var _is_boss := {}   # the answer per id, kept: the fight asks this many times a bug a frame

static func is_boss(id: String) -> bool:
	var known: Variant = _is_boss.get(id)
	if known != null:
		return known
	var yes: bool = ENEMIES.has(id) and Array(ENEMIES[id].traits).has("boss")
	_is_boss[id] = yes
	return yes

# the boss of a stage's planet: the Salvage Queen on the Scrap Belt (planet 2), else the Hive
# Mother (the later planets get their own with their families); `mini` = the zone-A mini-boss
static func boss_id(stage: int, mini: bool) -> String:
	if area_index(stage) == 1:
		return "wrecker" if mini else "queen"
	if area_index(stage) == 2:   # the Magma World
		return "smelter" if mini else "caldera"
	if area_index(stage) == 3 and CRYSTAL_ON:   # the Crystal World
		return "refractor" if mini else "monolith"
	if area_index(stage) == 4 and PLASMA_ON:   # the Plasma Storm
		return "tempest" if mini else "stormheart"
	if area_index(stage) == 5 and SENTINEL_ON:   # the Sentinel World
		return "overseer" if mini else "prime"
	return "thornwing" if mini and not HIVE_MINI_OLD else "hive_mother"   # the Hive: the Thornwing at stage 5, the Hive Mother at 10

static var HIVE_MINI_OLD: bool = OS.get_environment("SIM_HIVE_MINI") == "old"   # a dial for the simulator: the young Hive Mother at stage 5, as before the Thornwing

const GEM_XP := [2, 4, 7, 12]
const GEM_COLORS := [Color(0.29, 0.66, 1.0), Color(0.71, 0.55, 1.0), Color(1.0, 0.35, 0.42), Color(1.0, 0.83, 0.3)]

# ---- difficulty scaling per stage ----
# Elite health eased in (dev189): the x1.85 lands in full from wave 5; the first waves carry
# 60%, 70%... of it in the exponent, so a run has time to build its cards before the bugs
# are at full Elite toughness (the sweep lost Elite 25-40 only by a hull collapse in waves 4-7)
static func elite_mult(wave_index: int) -> float:
	return pow(ELITE_HP, clampf(0.6 + 0.1 * wave_index, 0.0, 1.0))

static func hp_mult(stage: int, elite: bool) -> float:
	# gentle through the first planet (+7% a stage), a little steeper after it (+8%), when
	# the player has turrets and upgrades to answer with
	# (beyond the first planet +6% a stage; gear and turret upgrades carry the player there)
	# Balance pass 2 (dev127, SIM_KIT=auto): +5% a stage through stage 30, then +2%, so the
	# typical player's gear and turrets keep up through planets 4-6 instead of hitting a wall at 45
	return pow(1.07, mini(stage, 5) - 1) * pow(1.08, clampi(stage - 5, 0, 5)) * pow(HP_A, clampi(stage - 10, 0, 20)) * pow(HP_B, maxi(stage - 30, 0)) * (ELITE_HP if elite else 1.0) * early_bump(stage)

# A WHAT-IF DIAL, OFF IN THE GAME (first-30-minutes review, 2026-11-30): extra bug health on stages
# 6 to 9 only (half of it at 6, most at 7, all at 8 and 9; stage 10, the boss, and everything after
# are untouched). 1.0 = no change. REVIEW-first-30-minutes.md has what 1.25 and 1.5 measured; whether
# the first resistance should come at stage 6-8 is Rudy's call, so the game ships it at 1.0.
static var EARLY_HP: float = _knob("SIM_EARLY_HP", 1.0)

static func early_bump(stage: int) -> float:
	if stage < 6 or stage > 9 or EARLY_HP == 1.0:
		return 1.0
	return 1.0 + (EARLY_HP - 1.0) * float([0.5, 0.8, 1.0, 1.0][stage - 6])

# the long-game knobs (16 g): bug health per stage 11-30, per stage after 30, and the Elite
# factor; the balance simulator can override them (SIM_HP_A, SIM_HP_B, SIM_ELITE)
static var HP_A: float = _knob("SIM_HP_A", 1.05)   # (difficulty pass 2: was 1.06) 2026-11-10 (MANUAL / AUTO sweep): 1.05 left even the autopilot untouched; 1.06 scratches AUTO, a manual player stays clean; 1.06 + HP_B 1.04 is a wall at 60
static var HP_B: float = _knob("SIM_HP_B", 1.03)   # (difficulty pass 2: was 1.035) dev198 sweep (stars + talents + turrets 2): 1-60 never threatened at 1.02
static var ELITE_HP: float = _knob("SIM_ELITE", 2.0)   # was 1.85 (difficulty sweep 2026-11-30): Elite sat about half a planet above Standard; 2.15 measured as a full planet, 2.0 taken (Elite 50 is the tight rung)

static func _knobs(env: String, dflt: Array) -> Array:   # a list dial for the simulator: "1,0.9,0.85"
	var v := OS.get_environment(env)
	if v == "":
		return dflt
	var out: Array = []
	for x in v.split(","):
		out.append(float(x))
	return out

static func _knob(env: String, dflt: float) -> float:
	var v := OS.get_environment(env)
	return float(v) if v != "" else dflt

static func speed_mult(stage: int) -> float:
	# stages 1-3 are the tutorial: slower bugs, building up to normal speed at stage 4
	var tutorial: float = [0.75, 0.85, 0.95][stage - 1] if stage <= 3 else 1.0
	return minf(1.0 + 0.03 * (stage - 1), 1.6) * tutorial

# How many enemies arrive together, and how often, while a wave is spawning.
static func group_size(stage: int) -> int:
	# one at a time in stage 1, pairs through the first planet, threes from stage 6
	return 1 if stage == 1 else (2 if stage <= 5 else 3)

static func spawn_gap(stage: int) -> float:
	return 2.0 if stage == 1 else (1.8 if stage <= 5 else 1.7)

static var WAVE_MULT := 1.0   # a dial for the simulator (SIM_WAVES): what if a stage had more waves?

static func wave_count(stage: int) -> int:
	return maxi(1, roundi(_wave_count(stage) * WAVE_MULT))

static func _wave_count(stage: int) -> int:
	# LONGER STAGES (Rudy 2026-11-17, for the card rework: about a third more waves, so a five-level
	# card has time to evolve). Stages 1-3 stay the short tutorial; then 7, 11 on the rest of planet 1;
	# later planets 13 waves in zone A and 16 in zone B (were 5 / 8 / 10 / 12).
	if stage <= 3:
		return 5
	if stage <= 5:
		return 7
	if stage <= 10:
		return 11
	return 13 if area_stage(stage) <= 5 else 16
# A wave = list of [enemy_id, count]. Enemies arrive one at a time over the wave.
static func waves(stage: int) -> Array:
	var out: Array = []
	var n := wave_count(stage)
	for w in range(1, n + 1):
		var wave: Array = []
		# more bugs every other stage up to 30, every fourth after it (balance pass 2)
		var extra: int = (mini(stage, 30) - 1) / 2 + maxi(stage - 30, 0) / 4
		# from planet 3 the extra bugs build up over the first waves (60% in wave 1, all of
		# them from wave 5): early in a stage the player has no power cards yet
		if stage > 20:
			extra = int(extra * minf(1.0, 0.5 + 0.1 * w))
		# tutorial stages start small: 3 scouts in stage 1 wave 1, growing each wave
		# later waves grow by about two bugs every three waves, so long stages stay fair
		wave.append(["scout", (2 + w) if stage == 1 else ((4 + w) if stage == 2 else 4 + (w * 2) / 3 + extra / 2)])
		if stage >= 2 and w >= 2:
			wave.append(["drifter", 1 + w / 3 + extra / 3])
		# Spitters make you move: from wave 3 of stage 3, more later
		if stage >= 3 and w >= (3 if stage == 3 else 2):
			wave.append(["spitter", 1 + (w - 1) / (4 if stage == 3 else 3) + extra / 6])
		if stage >= 4 and w >= 4:
			wave.append(["diver", 1 + (w - 3) / 4 + extra / 5])   # kamikazes: few, but they hit hard
		# ONE FAMILY A PLANET (Rudy 2026-12-02, replacing the stacked shares): a planet's own family is eased in
		# over its first stages while the PREVIOUS family fades out (half and half on its first stage, the new
		# family alone from its fifth); older families are gone. family_mix() holds the curve.
		if stage > 10:
			var fm: Array = family_mix(stage)
			var fam: int = int(fm[0])
			var cur_k: float = float(fm[1])
			var mixed: Array = []
			for spec in wave:
				var id: String = spec[0]
				var total: int = int(spec[1])
				if stage > MIX_ALL_FROM and HIVE_FOR.has(id):   # THE ENDGAME: every family shares each role
					var nf: int = FAMILY_ROLES.size()
					for f in nf:
						var part: int = total / nf + (1 if f < total % nf else 0)
						if part > 0:
							mixed.append([family_unit_at(f, id, stage), part])
					continue
				var cur: String = family_unit_at(fam, id, stage)
				var prev: String = ""
				for back in range(fam - 1, -1, -1):   # the previous family (or an older one if it has no such bug)
					prev = family_unit_at(back, id, stage)
					if prev != "":
						break
				if cur == "" and prev == "":
					mixed.append(spec)
					continue
				var k: int = total if prev == "" else (0 if cur == "" else mini(roundi(total * cur_k), total))
				if k > 0:   # tougher families come in smaller numbers (FAMILY_COUNT): one family alone must not outweigh the old mix
					mixed.append([cur, maxi(roundi(k * float(FAMILY_COUNT[fam])), 1)])
				if total - k > 0:
					mixed.append([prev, total - k])
			wave = mixed
		if stage % 5 == 0 and w == n:
			wave.append([boss_id(stage, stage % 10 == 5), 1])
		# from planet 3 (stage 22): a young boss turns up halfway through, every other stage; the
		# planet s OWN family boss as a young one (Rudy 2026-12-02: one family a planet; it was a mix of the old bosses)
		if stage >= 22 and stage % 2 == 0 and stage % 5 != 0 and w == n / 2:
			wave.append([family_boss(int(family_mix(stage)[0]), true), 1])   # its mini-boss (the planet s own boss is kept for its 10th stage)
		out.append(wave)
	return out

const MACHINE_FOR := {"scout": "mite", "drifter": "hulk", "spitter": "rivet", "diver": "dart"}
const MAGMA_FOR := {"scout": "cinder", "drifter": "crust", "spitter": "spitfire", "diver": "comet"}
const CRYSTAL_FOR := {"scout": "sliver", "drifter": "geode", "spitter": "lancer", "diver": "spike"}
const PLASMA_FOR := {"scout": "mote", "drifter": "nimbus", "spitter": "arcer", "diver": "flash"}

const SENTINEL_FOR := {"scout": "probe", "drifter": "bulwark", "spitter": "gunner", "diver": "lancet"}

# dials for the simulator (SIM_SENTINEL / SIM_PLASMA / SIM_CRYSTAL = 0: that planet keeps its old bosses)
static var SENTINEL_ON: bool = OS.get_environment("SIM_SENTINEL") != "0"
static var PLASMA_ON: bool = OS.get_environment("SIM_PLASMA") != "0"
static var CRYSTAL_ON: bool = OS.get_environment("SIM_CRYSTAL") != "0"

# ------------------------------------------------------------------ RUN MODE (Runs, the Expedition)
# An Expedition fight separates WHO he faces from HOW TOUGH it is: Runs rolls the families and gives
# each role to them; the numbers come from a difficulty stage. Nothing above calls these: the
# campaign's waves() is untouched.
# The six families' role maps, in planet order (0 the Hive itself), and their mini-boss and boss.
const HIVE_FOR := {"scout": "scout", "drifter": "drifter", "spitter": "spitter", "diver": "diver"}
const FAMILY_ROLES := [HIVE_FOR, MACHINE_FOR, MAGMA_FOR, CRYSTAL_FOR, PLASMA_FOR, SENTINEL_FOR]
const FAMILY_BOSS := [["thornwing", "hive_mother"], ["wrecker", "queen"], ["smelter", "caldera"], ["refractor", "monolith"], ["tempest", "stormheart"], ["overseer", "prime"]]

# ONE FAMILY A PLANET (Rudy 2026-12-02): [the planet's family (0 Hive .. 5 Sentinel), the share of each role it
# takes]. Its first stage is half and half with the family before; from the fifth stage it is alone.
const FAMILY_EASE := [0.5, 0.65, 0.8, 0.9]   # the new family's share on a planet's stages 1-4; 1.0 after
const MIX_ALL_FROM := 60   # past the last planet (the endgame: Elite, Boss Rush, Horde climbs) every family mixes
static var FAMILY_COUNT: Array = _knobs("SIM_FAMILY_COUNT", [1.0, 0.85, 0.78, 0.68, 0.62, 0.9])   # (difficulty pass 2: was 1, 0.9, 0.85, 0.8, 0.8, 0.78; round 2: Sentinel 0.78 -> 0.9, stage 55 won 23 of 24 by hand; Machine, Magma, Crystal, Plasma stages lost the base in waves 6-10; each planet's 5th stage brings its new diver) the share of the Hive count each family sends (its bugs are tougher: StageData.ENEMIES hp)
const UNIT_FROM := {"rivet": 13, "dart": 15, "spitfire": 23, "comet": 25, "lancer": 32, "spike": 35, "arcer": 42, "flash": 45, "gunner": 52, "lancet": 55}
# ENEMY STYLES (Rudy 2026-12-04, question 4 of ENEMY-VARIETY-PLAN.md): the Rivet Gun from stage 12 and the Dart from
# 14, a stage earlier each, so the Scrap planet stops looking like the Hive in its first stages. SIM_STYLES=0 = as before.
const UNIT_FROM_STYLES := {"rivet": 12, "dart": 14}
static var STYLES_ON: bool = OS.get_environment("SIM_STYLES") != "0"
static func unit_from(u: String) -> int:
	if STYLES_ON and UNIT_FROM_STYLES.has(u):
		return int(UNIT_FROM_STYLES[u])
	return int(UNIT_FROM.get(u, 0))

static func family_mix(stage: int) -> Array:
	var fam: int = clampi((stage - 1) / 10, 0, FAMILY_ROLES.size() - 1)
	if fam == 0:
		return [0, 1.0]
	var pos: int = stage - fam * 10   # 1..10 on its own planet (past stage 60: the last family alone)
	return [fam, float(FAMILY_EASE[pos - 1]) if pos >= 1 and pos <= FAMILY_EASE.size() else 1.0]

# a Hive role's bug in family `fam` at this stage ("" = the family has none, or not yet: UNIT_FROM)
static func family_unit_at(fam: int, hive_id: String, stage: int) -> String:
	if not HIVE_FOR.has(hive_id):
		return ""
	var u: String = family_unit(fam, hive_id) if fam > 0 else hive_id
	if stage < unit_from(u):
		return ""
	return u

# the family a bug belongs to (0 Hive .. 5 Sentinel), by its own "family" key (the Hive's bugs have none). ENEMY
# STYLES read this per bug, never the planet: an Expedition, a Horde or a sky past MIX_ALL_FROM mixes families.
const FAMILY_INDEX := {"scrap": 1, "magma": 2, "crystal": 3, "plasma": 4, "sentinel": 5}
static func family_of(id: String) -> int:
	if not ENEMIES.has(id):
		return 0
	return int(FAMILY_INDEX.get(String(ENEMIES[id].get("family", "")), 0))

static func family_unit(fam: int, role: String) -> String:
	return String(FAMILY_ROLES[clampi(fam, 0, FAMILY_ROLES.size() - 1)].get(role, role))

static func family_boss(fam: int, mini: bool) -> String:
	return String(FAMILY_BOSS[clampi(fam, 0, FAMILY_BOSS.size() - 1)][0 if mini else 1])

# the waves of a stage by ROLE only (scout / drifter / spitter / diver and how many): the same counts
# waves() starts from, before any family takes its share, with no boss and no young boss
static func role_waves(stage: int) -> Array:
	var out: Array = []
	var n := wave_count(stage)
	for w in range(1, n + 1):
		var wave: Array = []
		var extra: int = (mini(stage, 30) - 1) / 2 + maxi(stage - 30, 0) / 4
		if stage > 20:
			extra = int(extra * minf(1.0, 0.5 + 0.1 * w))
		wave.append(["scout", (2 + w) if stage == 1 else ((4 + w) if stage == 2 else 4 + (w * 2) / 3 + extra / 2)])
		if stage >= 2 and w >= 2:
			wave.append(["drifter", 1 + w / 3 + extra / 3])
		if stage >= 3 and w >= (3 if stage == 3 else 2):
			wave.append(["spitter", 1 + (w - 1) / (4 if stage == 3 else 3) + extra / 6])
		if stage >= 4 and w >= 4:
			wave.append(["diver", 1 + (w - 3) / 4 + extra / 5])
		out.append(wave)
	return out
