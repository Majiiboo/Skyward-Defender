class_name WeaponSteps
extends RefCounted
# WEAPON LEVEL MILESTONES (Rudy, 2026-11-14, weapons step 5). Every 5 levels a weapon earns a
# milestone that is ITS OWN, by class (the levels as they WERE; "THE SHAPES COME SOONER" below is the rule now):
#   Lv.5, 15, 25 = small ones that sharpen what the class is good at
#   Lv.10, 20    = the two SHAPE changes (GearData.WEAPON_FORMS: they change how it fires)
#   Lv.30        = a CAPSTONE that comes from the hero's ELEMENT (CAPSTONE; PEAK until an
#                  element's own is designed: only frost has them so far)
# A weapon levels as far as its hero's rarity step allows (Arsenal.CAPS: Common 10 .. Legendary 30),
# so a Common hero only ever sees the first shape change and only Legendary and up the capstone.
# This replaced the same "Crit rate +3%" every 5 levels on every weapon.
# battle reads bonus(); the Weapons screen reads step() / count() / next_level().

#
# THE SHAPES COME SOONER (DESIGN-DECISIONS 0.10 row 10.g, Rudy 10 Dec 2026; REVIEW-c1_weapon.md). The weapon changes
# how it fires at Lv.6 and Lv.14 (SHAPE_LEVELS; it was 10 and 20: the regular player's weapon is Lv.8 at stage 20, 11
# at 30 and 18 at 60, so he saw one change in sixty stages and never the second). The capstone stays at 30 and the
# small perks take the freed levels:
#   Lv.6, 14     = the two SHAPE changes
#   Lv.10, 20, 25 = the three small ones (they were at 5, 15, 25)
#   Lv.30        = the capstone
# The level a shape is EARNED at in the fight is the level of its chip (Chips.OWN_LEVEL / SLOT_LEVELS: the shapes are
# chips, battle.gd reads Chips.live). So this file FOLLOWS chips.gd: `moved()` is true once chips.gd says 6 and 14,
# and until then everything here is as it was (LEVELS_WAS), so the page, the perks and the fight never disagree.
const LEVELS_WAS := [5, 10, 15, 20, 25, 30]   # perk, shape II, perk, shape III, perk, capstone
const LEVELS_NOW := [6, 10, 14, 20, 25, 30]   # shape II, perk, shape III, perk, perk, capstone
const SHAPE_LEVELS := [6, 14]
# which row of STEPS (written in the old order) milestone i is
const ROWS_WAS := [0, 1, 2, 3, 4]
const ROWS_NOW := [1, 0, 3, 2, 4]
# where an old ladder row went (the NEW chips of a save that saw the old rows: news())
const ROW_MOVED := {10: 6, 20: 14}

# true once the shapes are earned at Lv.6 and Lv.14 in the fight (chips.gd)
static func moved() -> bool:
	return int(Chips.OWN_LEVEL.shape2) == int(SHAPE_LEVELS[0]) and int(Chips.OWN_LEVEL.shape3) == int(SHAPE_LEVELS[1])

static var LEVELS: Array = LEVELS_NOW if moved() else LEVELS_WAS

# by class, the five before the capstone IN THE OLD ORDER (ROWS_NOW says which comes when); {"form": n} = that shape
# of the weapon (name and text come from GearData.form_info, its changes are laid over the weapon by battle _weapon())
const STEPS := {
	"sidearm": [
		{"name": "Sharp sights", "text": "Crit chance +3%", "fx": {"crit": 0.03}},
		{"form": 2},
		{"name": "Kill shot", "text": "Crits hit 20% harder", "fx": {"crit_dmg": 0.2}},
		{"form": 3},
		{"name": "Overcharge", "text": "Charged shots hit once more as hard", "fx": {"charge_mult_add": 1.0}},
	],
	"twin": [
		{"name": "Fast hands", "text": "Fire rate +5%", "fx": {"rate": 0.05}},
		{"form": 2},
		{"name": "Faster hands", "text": "Fire rate +5%", "fx": {"rate": 0.05}},
		{"form": 3},
		{"name": "Heavy rounds", "text": "Attack +10%", "fx": {"atk": 0.1}},
	],
	"main": [
		{"name": "Long nozzle", "text": "Reaches 10% further", "fx": {"range_x": 1.1}},
		{"form": 2},
		{"name": "High pressure", "text": "Reaches another 10% further", "fx": {"range_x": 1.1}},
		{"form": 3},
		{"name": "Wide spray", "text": "A wider stream that is harder to slip past", "fx": {"stream_wide": 1.3}},
	],
	"heavy": [
		{"name": "Big charge", "text": "The blast reaches 10% further", "fx": {"splash_x": 1.1}},
		{"form": 2},
		{"name": "Quick loader", "text": "Fire rate +10%", "fx": {"rate": 0.1}},
		{"form": 3},
		{"name": "Packed shells", "text": "Attack +10%", "fx": {"atk": 0.1}},
	],
}
# A HERO WHOSE CLASS FIRES ANOTHER WAY than the class default has his own five (2026-11-30): Orbit's
# "main" is a sniper rifle (one slow round through the whole line), so a longer nozzle and a wider
# spray mean nothing to it. Keyed like the capstones for the second six, by the hero (Heroes.style_of).
const STEPS_BY_HERO := {
	# (Rook keeps the shared sidearm five. A small Prism at his Lv.5, tried 2026-12-02, was taken back on 2026-12-03:
	# Rook is the hero every difficulty dial was measured with, and 24-fight runs had him at 75-96% at stage 15 and
	# 83% at 30, inside the 70-85% aim; the lift rested on 8-fight runs. REVIEW-heroes-balance.md "Review fixes".)
	"orbit": {"main": [
		{"name": "Steady breath", "text": "Crit chance +3%", "fx": {"crit": 0.03}},   # (+10% attack tried 2026-12-02 and taken back 2026-12-03: plain damage hit bosses too, and he was already the fastest boss killer)
		{"form": 2},
		{"name": "Heavy grain", "text": "Crits hit 20% harder", "fx": {"crit_dmg": 0.2}},
		{"form": 3},
		{"name": "Wide bore", "text": "A fatter round that is harder to slip past", "fx": {"stream_wide": 1.3}},
	]},
	"nightmare": {"main": [
		{"name": "Long throw", "text": "Reaches 10% further", "fx": {"range_x": 1.1}},
		{"form": 2},
		{"name": "Keen edge", "text": "Crits hit 20% harder", "fx": {"crit_dmg": 0.2}},
		{"form": 3},
		{"name": "Broad blades", "text": "Wider blades that are harder to slip past", "fx": {"stream_wide": 1.3}},
	]},
	# Prism (wave 1): his "main" is a quick beam that splits, not a stream: no nozzle, no spray
	"prism": {"main": [
		{"name": "Long barrel", "text": "Reaches 10% further", "fx": {"range_x": 1.1}},
		{"form": 2},
		{"name": "Keen facets", "text": "Crits hit 20% harder", "fx": {"crit_dmg": 0.2}},
		{"form": 3},
		{"name": "Clear crystal", "text": "Crit chance +3%", "fx": {"crit": 0.03}},
	]},
	# builder B: Arc's "main" is a chain bolt (no stream); Solstice's sidearm has no charged shot (it wakes motes);
	# Berg's launcher throws a spike with no blast (his aura is his area)
	"arc": {"main": [
		{"name": "Long coil", "text": "Reaches 10% further", "fx": {"range_x": 1.1}},
		{"form": 2},
		{"name": "Hot wire", "text": "Jumps hit 15% harder", "fx": {"chain_dmg": 0.15}},
		{"form": 3},
		{"name": "Live coil", "text": "Crit chance +3%", "fx": {"crit": 0.03}},
	]},
	"solstice": {"sidearm": [
		{"name": "Bright wand", "text": "Crit chance +3%", "fx": {"crit": 0.03}},
		{"form": 2},
		{"name": "Kindled motes", "text": "Motes hit 15% harder", "fx": {"mote_dmg": 0.15}},
		{"form": 3},
		{"name": "Kill spark", "text": "Crits hit 20% harder", "fx": {"crit_dmg": 0.2}},
	]},
	"berg": {"heavy": [
		{"name": "Cold core", "text": "The aura reaches 10% further", "fx": {"aura_add": 0.1}},
		{"form": 2},
		{"name": "Quick loader", "text": "Fire rate +10%", "fx": {"rate": 0.1}},
		{"form": 3},
		{"name": "Packed ice", "text": "Attack +10%", "fx": {"atk": 0.1}},
	]},
}

# the five steps before the capstone, for this class and hero key, in the order they are reached
static func _rows(cls: String, element: String) -> Array:
	var src: Array = STEPS_BY_HERO[element][cls] if STEPS_BY_HERO.has(element) and STEPS_BY_HERO[element].has(cls) else STEPS[cls]
	var out: Array = []
	for i in (ROWS_NOW if moved() else ROWS_WAS):
		out.append(src[int(i)])
	return out

# the Lv.30 capstone, by the hero's element and the class
const CAPSTONE := {
	"frost": {
		"sidearm": {"name": "Shatter", "text": "An enemy killed by a charged shot bursts into ice shards", "fx": {"shatter": 6}},
		"twin": {"name": "Blizzard", "text": "Every 10th volley is a fan of five", "fx": {"fan_every": 10, "fan": 5}},
		"main": {"name": "Frostbite", "text": "Enemies the stream has slowed take 25% more damage", "fx": {"chill_dmg": 0.25}},
		"heavy": {"name": "Ice field", "text": "The blast leaves a patch of ice that slows enemies for 3 seconds", "fx": {"patch": 3.0}},
	},
	# Rook (energy): precise, builds up
	"ion": {
		"sidearm": {"name": "Prism", "text": "An enemy killed by a charged shot bursts into bolts", "fx": {"shatter": 6}},
		"twin": {"name": "Crossfire", "text": "Every 10th volley is a fan of five", "fx": {"fan_every": 10, "fan": 5}},
		"main": {"name": "Burn through", "text": "The beam builds up 20% further", "fx": {"ramp_max_add": 4}},
		"heavy": {"name": "Aftershock", "text": "The blast leaves a field that slows enemies for 3 seconds", "fx": {"patch": 3.0}},
	},
	# Sparks (electric): everything jumps
	"scavenger": {
		"sidearm": {"name": "Static", "text": "Charged shots arc to a second enemy", "fx": {"charged_spark": 1}},
		"twin": {"name": "Overvolt", "text": "Arcs jump to one more enemy", "fx": {"spark_add": 1}},
		"main": {"name": "Chain lightning", "text": "The arc hits as hard as the stream", "fx": {"arc_dmg": 0.5}},
		"heavy": {"name": "Charged ground", "text": "The blast leaves a field that slows enemies for 3 seconds", "fx": {"patch": 3.0}},
	},
	# Hollow (void): takes from the bugs
	"void": {
		"sidearm": {"name": "Splinter", "text": "An enemy killed by a charged shot bursts into needles", "fx": {"shatter": 6}},
		"twin": {"name": "Hunger", "text": "Every hit heals him a little", "fx": {"hit_heal": 0.001}},
		"main": {"name": "Devour", "text": "An enemy that dies in the beam heals him 2%", "fx": {"kill_heal": 0.02}},
		"heavy": {"name": "Singularity", "text": "The blast pulls enemies in three times as hard", "fx": {"pull_x": 2.0}},
	},
	# Nyx (nightmare): marks and finishes
	"nightmare": {
		"sidearm": {"name": "Execution", "text": "Charged shots hit 50% harder on enemies under half health", "fx": {"exec": 0.5}},
		"twin": {"name": "Flurry", "text": "Every 10th volley is a fan of five", "fx": {"fan_every": 10, "fan": 5}},
		"main": {"name": "Dread", "text": "Marked enemies are slowed", "fx": {"mark_slow": 0.3}},
		"heavy": {"name": "Terror", "text": "Enemies caught in the blast are marked for 2 seconds", "fx": {"blast_mark": 2.0}},
	},
	# Ember (2026-11-16): fire spreads and lingers
	"solar": {
		"sidearm": {"name": "Flare", "text": "An enemy killed by a charged shot bursts into embers", "fx": {"shatter": 6}},
		"twin": {"name": "Wildfire", "text": "Every fireball sets the enemy it hits burning", "fx": {"burn_hit": 1}},
		"main": {"name": "Scorch", "text": "Burning enemies take 25% more damage", "fx": {"burn_dmg": 0.25}},
		"heavy": {"name": "Lava pool", "text": "The blast leaves a pool of fire that burns enemies for 3 seconds", "fx": {"patch": 3.0, "patch_burn": 1}},
	},
	# THE SECOND SIX (2026-11-27): keyed by the HERO (Heroes.style_of), each his own
	"orbit": {
		"sidearm": {"name": "Dead eye", "text": "Critical hits land 35% harder", "fx": {"crit_dmg": 0.35}},
		"twin": {"name": "Sharp pair", "text": "Every pair flies on through an enemy", "fx": {"trick_all": 1}},
		"main": {"name": "Unblinking", "text": "Every 3rd round is a sure critical hit", "fx": {"sure_every": 3}},
		"heavy": {"name": "Moonlight", "text": "The disc leaves a field of light that slows enemies for 3 seconds", "fx": {"patch": 3.0}},
	},
	"gizmo": {
		"sidearm": {"name": "Jackpot", "text": "Every charged nut knocks a coin out of its enemy", "fx": {"charge_coin": 1}},
		"twin": {"name": "Pinball", "text": "Bolts bounce on once more", "fx": {"rico_add": 1}},
		"main": {"name": "Magnetised", "text": "Coins fall twice as often and rivets hit 10% harder", "fx": {"coin_x": 1.0, "atk": 0.1}},
		"heavy": {"name": "Scrapyard", "text": "The gear bursts into four more pieces of shrapnel", "fx": {"shrap_add": 4}},
	},
	"tundra": {
		"sidearm": {"name": "Deep pin", "text": "A charged icicle freezes its enemy twice as long", "fx": {"pin_add": 0.7}},
		"twin": {"name": "Snowed under", "text": "Every burst slows the enemies around it", "fx": {"trick_all": 1}},
		"main": {"name": "Long winter", "text": "The blizzard reaches 30% further", "fx": {"range_x": 1.3}},
		"heavy": {"name": "Glacier", "text": "The shell shatters into four more icicles", "fx": {"ring_add": 4}},
	},
	"inkwell": {
		"sidearm": {"name": "Splatter", "text": "An enemy killed by a charged blob bursts into droplets", "fx": {"shatter": 6}},
		"twin": {"name": "Slick", "text": "Puddles last twice as long", "fx": {"puddle_add": 2.5}},
		"main": {"name": "Tar", "text": "Coated enemies take another 10% more damage", "fx": {"coat_add": 0.1}},
		"heavy": {"name": "Deep pool", "text": "The pool stays 3 seconds longer", "fx": {"pool_add": 3.0}},
	},
	"mirage": {
		"sidearm": {"name": "Split tail", "text": "A charged wisp splits into two seekers when it lands", "fx": {"charged_wisps": 2}},
		"twin": {"name": "Twin flames", "text": "Every pair sets its enemy burning in ghost-flame", "fx": {"trick_all": 1}},
		"main": {"name": "Soul fire", "text": "Ghost-flame burns 50% harder", "fx": {"ghost_add": 0.5}},
		"heavy": {"name": "Five tails", "text": "The great wisp splits into two more seekers", "fx": {"wisp_add": 2}},
	},
	"blaze": {
		"sidearm": {"name": "Rend", "text": "A swipe cuts through one more enemy", "fx": {"claw_add": 1}},
		"twin": {"name": "Maul", "text": "Every claw sets its enemy alight and shoves it back", "fx": {"trick_all": 1}},
		"main": {"name": "Furnace", "text": "The haze hits harder still up close", "fx": {"haze_add": 0.4}},
		"heavy": {"name": "High noon", "text": "The sun scorches a path a third wider", "fx": {"sun_r_add": 0.33}},
	},
	# WAVE 1 (2026-12-05): one class each (Arsenal.SETS)
	"cinder": {"heavy": {"name": "Cluster", "text": "Each bomb throws three bomblets where it lands", "fx": {"bomblets": 3}}},
	"tusk": {"sidearm": {"name": "Cold kick", "text": "A charged slug freezes its enemy for a moment", "fx": {"slug_freeze": 0.8}}},
	"prism": {"main": {"name": "Prismatic", "text": "A split that strikes splits once more", "fx": {"refract_deep": 1}}},
	"arc": {"main": {"name": "Static hold", "text": "Every jump stops its enemy for a moment", "fx": {"chain_stun": 0.3}}},
	"solstice": {"sidearm": {"name": "Bright swarm", "text": "Motes fire 25% faster", "fx": {"mote_rate": 0.25}}},
	"berg": {"heavy": {"name": "Deep winter", "text": "The frost aura reaches a third further", "fx": {"aura_add": 0.33}}},
}
const PEAK := {"name": "Peak", "text": "Attack +12%", "fx": {"atk": 0.12}}   # an element with no capstone yet

# The two SHAPE changes (Lv.10, Lv.20) are GearData.WEAPON_FORMS by class, written for the first
# hero who had them (ice). Where an element needs its own (a fire stream burns, it does not chill),
# FORMS_BY_ELEMENT replaces them: {element: {class: [form II, form III]}}.
const FORMS_BY_ELEMENT := {
	"ion": {"main": [
		{"name": "Tight beam", "text": "Builds up to +50% on one enemy", "mods": {"ramp_max": 10}},
		{"name": "Overdrive", "text": "At full build-up the beam flies on through", "mods": {"ramp_max": 10, "ramp_pierce": true}}]},
	"scavenger": {"main": [
		{"name": "Live wire", "text": "Arcs twice as often", "mods": {"arc_every": 3}},
		{"name": "Forked", "text": "Arcs jump to two enemies", "mods": {"arc_every": 3, "arc_n": 2}}],
		# Sparks' welders: the shared twin shapes (GearData dual_minis), plus his STATIC (BUILD_UP below)
		"twin": [
			{"name": "Packed shots", "text": "Shots burst and slow the enemies around; bolts on one enemy build up static", "mods": {"splash": 36.0, "splash_share": 0.3, "splash_slow": 0.25}},
			{"name": "Third hand", "text": "Every other volley a third shot; the static builds twice as high", "mods": {"splash": 36.0, "splash_share": 0.3, "splash_slow": 0.25, "extra_every": 2}}]},
	"void": {"main": [
		{"name": "Deep drain", "text": "Heals twice as much", "mods": {"drain_x": 2.0}},
		{"name": "Leech", "text": "Drained enemies are slowed", "mods": {"drain_x": 2.0, "drain_slow": 0.25}}]},
	"nightmare": {"main": [
		{"name": "Four blades", "text": "Bursts of four; blades on one enemy cut deeper and deeper", "mods": {"burst": 4, "damage": 0.62, "mark_every": 16}},
		{"name": "Long blades", "text": "Blades fly on through an enemy, a mark lasts longer, they cut deeper still", "mods": {"burst": 4, "damage": 0.62, "mark_every": 16, "mark_t": 0.4, "blade_pierce": 1}}]},
	"solar": {
		"twin": [
			{"name": "Packed shots", "text": "Shots burst and scorch the enemies around the one they hit", "mods": {"splash": 36.0, "splash_share": 0.5}},
			{"name": "Third hand", "text": "Every other volley throws a third shot", "mods": {"splash": 36.0, "splash_share": 0.5, "extra_every": 2}}],
		"main": [
			{"name": "Hotter flame", "text": "Burns three times as hard (not bosses)", "mods": {"burn_x": 3.0}},   # (x3, was x2 until 2026-12-02: Ember lost the stage 60 waves early, 9 of 24; REVIEW-heroes-balance.md)
			{"name": "Flashover", "text": "The fire now and then leaps to an enemy nearby", "mods": {"burn_x": 3.0, "leap_every": 12}}],
	},
	# THE SECOND SIX (2026-11-27), keyed by the hero: twins, rifle and launcher each change HIS way
	# (the pistol's two shapes are the shared ones: a quicker charge, then a charged shot that flies on)
	"orbit": {
		"twin": [
			{"name": "Long quills", "text": "Feathers fly faster and hit 10% harder", "mods": {"speed": 860.0, "damage": 0.57}},
			{"name": "Third feather", "text": "Every other volley throws a third feather", "mods": {"speed": 860.0, "damage": 0.57, "extra_every": 2}}],
		"main": [
			{"name": "Steady hand", "text": "Every 4th round is charged: it hits 60% harder; the first enemy a round strikes bursts into six feathers", "mods": {"charge": 4, "charge_mult": 1.6, "splinter": 6}},   # (feathers from shape II since 2026-12-02; six, was three until 12-03, when his plain +10% attack and +30% far sight were taken back: 48 fights, stage 30 48% -> 69%; REVIEW-heroes-balance.md)
			{"name": "Splinter round", "text": "The first enemy a round strikes bursts into twelve feathers of light", "mods": {"charge": 4, "charge_mult": 1.6, "splinter": 12}}],   # (twelve: five until 2026-12-02, eight until 12-03; 48 fights, stage 60 60% -> 79%; the feathers only touch the bugs round the one struck, REVIEW-heroes-balance.md)
		"heavy": [
			{"name": "Wide moon", "text": "The blast reaches a third further", "mods": {"splash": 82.0}},
			{"name": "Twin moons", "text": "A second, smaller disc drops on another enemy", "mods": {"splash": 82.0, "moon2": true}}],
	},
	"gizmo": {
		"twin": [
			{"name": "Rubber bolts", "text": "A bolt that bounces still hits at 80% strength", "mods": {"rico_keep": 0.8}},
			{"name": "Double bounce", "text": "Bolts bounce twice", "mods": {"rico_keep": 0.8, "rico": 2}}],
		"main": [
			{"name": "Loose change", "text": "Coins drop 50% more often", "mods": {"coin_every": 11}},
			{"name": "Hot rivets", "text": "Every 8th rivet bursts", "mods": {"coin_every": 11, "rivet_burst": 8}}],
		"heavy": [
			{"name": "Big gear", "text": "Rolls through two enemies before it bursts", "mods": {"gear": 2}},
			{"name": "Saw teeth", "text": "Enemies the gear rolls through take 50% more damage", "mods": {"gear": 2, "gear_dmg": 1.5}}],
	},
	"tundra": {
		"twin": [
			{"name": "Packed lumps", "text": "The burst reaches further", "mods": {"splash": 42.0}},
			{"name": "Third lump", "text": "Every other volley throws a third lump", "mods": {"splash": 42.0, "extra_every": 2}}],
		"main": [
			{"name": "Bitter wind", "text": "Slows harder still", "mods": {"frost_slow": 0.5}},
			{"name": "Hard freeze", "text": "The blizzard now and then freezes an enemy solid", "mods": {"frost_slow": 0.5, "freeze_every": 20}}],
		"heavy": [
			{"name": "More icicles", "text": "The shell bursts into a ring of 12 icicles", "mods": {"ring": 12}},
			{"name": "Long icicles", "text": "The icicles fly on through an enemy", "mods": {"ring": 12, "ring_pierce": true}}],
	},
	"inkwell": {
		"twin": [
			{"name": "Wide puddles", "text": "Puddles are 50% wider", "mods": {"puddle_r": 58.0}},
			{"name": "Third blob", "text": "Every other volley throws a third blob", "mods": {"puddle_r": 58.0, "extra_every": 2}}],
		"main": [
			{"name": "Thick ink", "text": "Coated enemies slow 40%; puddles a little more often and wider", "mods": {"coat_slow": 0.4, "puddle_every": 9, "puddle_r": 46.0}},
			{"name": "Blinding", "text": "A coated enemy cannot shoot (not a boss)", "mods": {"coat_slow": 0.4, "puddle_every": 9, "puddle_r": 46.0, "coat_blind": true}}],
		"heavy": [
			{"name": "Wide pool", "text": "The pool is a third wider", "mods": {"pool_r": 1.35}},
			{"name": "Acid ink", "text": "Enemies standing in the pool are hurt", "mods": {"pool_r": 1.35, "pool_hurt": true}}],
	},
	"mirage": {
		"sidearm": [
			{"name": "Quick decoy", "text": "The decoy copies every 2nd shot", "mods": {"echo_every": 2}},
			{"name": "Two decoys", "text": "A decoy on each side fires it again", "mods": {"echo_every": 2, "echo_n": 2, "echo_dmg": 0.7}}],   # (0.7, was 0.4 until 2026-12-02: Mirage lost the stage 60 waves, REVIEW-heroes-balance.md)
		"twin": [
			{"name": "Sharp turn", "text": "Wisps home in harder", "mods": {"seek": 3.4}},
			{"name": "Third wisp", "text": "Every other volley throws a third wisp", "mods": {"seek": 3.4, "extra_every": 2}}],
		"main": [
			{"name": "Lingering flame", "text": "Ghost-flame burns twice as long", "mods": {"ghost_t": 2.0}},
			{"name": "Will-o'-the-wisp", "text": "An enemy that dies in ghost-flame passes it to its neighbour", "mods": {"ghost_t": 2.0, "ghost_spread": true}}],
		"heavy": [
			{"name": "Four tails", "text": "Splits into four seekers", "mods": {"wisps": 4}},
			{"name": "Hungry wisps", "text": "The seekers hit 50% harder", "mods": {"wisps": 4, "wisp_dmg": 0.45}}],
	},
	"blaze": {
		"twin": [
			{"name": "Long claws", "text": "The flame-claws reach a little further", "mods": {"range": 410.0}},
			{"name": "Fifth claw", "text": "Every other swipe adds a fifth flame-claw", "mods": {"range": 410.0, "extra_every": 2}}],
		"main": [
			{"name": "Wide haze", "text": "Four waves of heat in a fan", "mods": {"projectiles": 4, "damage": 0.25, "spread": 0.66}},
			{"name": "Furnace breath", "text": "Up close the haze sets enemies alight", "mods": {"projectiles": 4, "damage": 0.25, "spread": 0.66, "haze_burn": true}}],
		"heavy": [
			{"name": "Bigger sun", "text": "Scorches a wider path", "mods": {"sun_r": 80.0}},
			{"name": "Noon", "text": "The sun burns hotter the longer it flies", "mods": {"sun_r": 80.0, "sun_grow": true}}],
	},
	# WAVE 1 (2026-12-05)
	"cinder": {
		"heavy": [
			{"name": "Wide blast", "text": "The blast reaches a fifth further", "mods": {"splash": 66.0}},
			{"name": "Sticky fire", "text": "Every 3rd bomb leaves burning ground", "mods": {"splash": 66.0, "fire_every": 3}}],
	},
	"tusk": {
		"sidearm": [
			{"name": "Big kick", "text": "A charged slug shoves its enemy twice as far", "mods": {"charge_shove": 56.0}},
			{"name": "Double tap", "text": "Every other volley fires a second slug", "mods": {"charge_shove": 56.0, "extra_every": 2}}],
	},
	"prism": {
		"main": [
			{"name": "Sharp facets", "text": "Splits hit harder", "mods": {"refract_dmg": 0.5}},
			{"name": "Third ray", "text": "The beam splits into three", "mods": {"refract_dmg": 0.5, "refract": 3}}],
	},
	"arc": {
		"main": [
			{"name": "Long arc", "text": "Lightning jumps 30% further", "mods": {"chain_r": 195.0}},
			{"name": "Fork", "text": "A bolt jumps on to three enemies", "mods": {"chain_r": 195.0, "chain": 3}}],
	},
	"solstice": {
		"sidearm": [
			{"name": "Long-lived", "text": "Motes last half again as long", "mods": {"mote_life": 12.0}},
			{"name": "Quick wake", "text": "Every 4th shot wakes a mote", "mods": {"mote_life": 12.0, "mote_every": 4}}],
	},
	"berg": {
		"heavy": [
			{"name": "Long spike", "text": "A spike runs through one more enemy", "mods": {"pierce1": 3}},
			{"name": "Rime spike", "text": "Spikes freeze what they run through for a moment", "mods": {"pierce1": 3, "spike_freeze": 0.4}}],
	},
}

# {name, text, mods} of shape `f` (2 or 3) of a weapon item for a hero's element
static func form(item: String, element: String, f: int) -> Dictionary:
	var cls := GearData.weapon_class(item)
	var own: Dictionary = FORMS_BY_ELEMENT.get(element, {})
	if own.has(cls) and f >= 2 and f <= 3:
		return own[cls][f - 2]
	var fi: Dictionary = GearData.form_info(item, f)
	if fi.is_empty():
		return {}
	return {"name": String(fi.get("name", "")), "text": String(fi.get("text", "")), "mods": fi.get("mods", {})}

# ONE BIG TARGET (2026-12-02, REVIEW-sparks-nyx.md, CLAUDE.md known open 3). At stage 60 Sparks took the
# Sentinel about three times as long as Rook and Nyx about twice: their tricks (arcs to a second bug, the
# burst on bugs around) do nothing on a lone boss, Rook's charged shot and build-up do. So both now BUILD UP
# on one bug like Rook's pistol (battle reads ramp_hit / ramp_max / ramp_hold from the weapon row; the ring
# round the bug shows it). Sparks: static gathers on the bug his bolts keep hitting; Nyx: her blades cut
# deeper the longer she stays on her prey. It counts only while the same bug is hit again within ramp_hold,
# so a crowd of small bugs (dead in a few hits) gains little: it is a big-target lift. Half as high at
# the first shape (Lv.10), full at the second (Lv.20). static var: tools/balance_sim.gd SIM_BUILD_UP tunes it.
static var BUILD_UP := {
	"scavenger": {"twin": {"ramp_hit": 0.02, "ramp_max": 80, "ramp_hold": 1.2}},   # +2% a bolt, up to +160% after 80 bolts (about 9 s on one bug: a boss, rarely a crowd bug)
	"nightmare": {"main": {"ramp_hit": 0.04, "ramp_max": 32, "ramp_hold": 0.8}},   # +4% a blade, up to +128% after 32 blades (about 3.5 s)
	# THE SLOW FIVE ON A BOSS (2026-12-02, REVIEW-heroes-balance.md): with the expected kit at stage 60 Frost, Patch and
	# Inkwell took about twice the median time to kill the Sentinel (297 / 356 / 277 s against about 150), Hollow 1.7x;
	# at stage 30 Patch and Hollow were the slowest too. Same machinery (the ring shows it), only on the bug hit, never
	# on the blast around it: a crowd gains next to nothing.
	"frost": {"main": {"ramp_hit": 0.012, "ramp_max": 100, "ramp_hold": 0.6}},     # the stream: +1.2% a hit, up to +120% (about 10 s on one bug)
	"inkwell": {"main": {"ramp_hit": 0.01, "ramp_max": 80, "ramp_hold": 0.6}},     # the ink stream: +1% a hit, up to +80% (first try 1.2% x 100 made him the fastest boss killer but Orbit)
	"gizmo": {"heavy": {"ramp_hit": 0.06, "ramp_max": 16, "ramp_hold": 1.6}},     # the gear: +6% a hit, up to +96% (about 8 s; 6% x 24 was too much, 5% x 16 left him the slowest but Tundra)
	"void": {"heavy": {"ramp_hit": 0.04, "ramp_max": 16, "ramp_hold": 1.6}},      # Hollow's shell: +4% a hit, up to +64% (about 8 s; he already won the most of the four)
	"mirage": {"sidearm": {"ramp_hit": 0.03, "ramp_max": 20, "ramp_hold": 1.0}},  # Mirage's wisps: +3% a hit, up to +60% (about 4 s; stage 60 boss 237-266 s against about 140)
	# wave 1 (2026-12-05; not measured yet): the two whose trick does little on one big target, like the four above
	"cinder": {"heavy": {"ramp_hit": 0.04, "ramp_max": 16, "ramp_hold": 1.6}},    # the bomb: as Hollow's shell (its blast is for crowds)
	"prism": {"main": {"ramp_hit": 0.03, "ramp_max": 20, "ramp_hold": 1.0}},     # the beam: splits find nothing round a lone boss
	"arc": {"main": {"ramp_hit": 0.03, "ramp_max": 20, "ramp_hold": 1.0}},       # the chain bolt: nothing to jump to round a lone boss (builder B)
}

# what battle lays over the weapon's row for its shape (weapon kind `wk`, e.g. "frost_rifle")
static func form_mods(wk: String, element: String, f: int) -> Dictionary:
	if f <= 1:
		return {}
	var cls := String(GearData.WEAPON_CLASS.get(wk, ""))
	var own: Dictionary = FORMS_BY_ELEMENT.get(element, {})
	var out: Dictionary = own[cls][clampi(f, 2, 3) - 2].mods if own.has(cls) else GearData.form_mods(wk, f)
	var bu: Dictionary = Dictionary(BUILD_UP.get(element, {})).get(cls, {})
	if not bu.is_empty():
		out = out.duplicate()
		out.merge(bu, true)
		if f == 2:
			out["ramp_max"] = maxi(int(int(bu.ramp_max) / 2.0), 1)
	return out

static func count(lv: int) -> int:
	var n := 0
	for l in LEVELS:
		if lv >= int(l):
			n += 1
	return n

# the level of the next milestone (0 = all six reached)
static func next_level(lv: int) -> int:
	var n := count(lv)
	return int(LEVELS[n]) if n < LEVELS.size() else 0

# milestone i (0..5) of a weapon ITEM for a hero's element: {name, text, fx}
static func step(item: String, element: String, i: int) -> Dictionary:
	var cls := GearData.weapon_class(item)
	if not STEPS.has(cls) or i < 0 or i >= LEVELS.size():
		return {}
	if i == LEVELS.size() - 1:
		return Dictionary(CAPSTONE.get(element, {})).get(cls, PEAK)
	var row: Dictionary = _rows(cls, element)[i]
	if row.has("form"):
		var fi: Dictionary = form(item, element, int(row.form))
		return {"name": String(fi.get("name", "")), "text": String(fi.get("text", "")), "fx": {}, "form": int(row.form)}
	return row

# everything a weapon of class `cls` has earned at level `lv`, for a hero of `element`
static func bonus(cls: String, element: String, lv: int, with_cap: bool = true) -> Dictionary:   # with_cap false = the capstone chip is not in a slot (Chips)
	var out := {"atk": 0.0, "rate": 0.0, "crit": 0.0, "crit_dmg": 0.0, "charge_mult_add": 0.0, "range_x": 1.0,
		"splash_x": 1.0, "stream_wide": 1.0, "shatter": 0, "fan_every": 0, "fan": 0, "chill_dmg": 0.0, "patch": 0.0, "burn_hit": 0, "burn_dmg": 0.0, "patch_burn": 0,
		"ramp_max_add": 0, "charged_spark": 0, "spark_add": 0, "arc_dmg": 0.0, "hit_heal": 0.0, "kill_heal": 0.0, "pull_x": 0.0, "exec": 0.0, "mark_slow": 0.0, "blast_mark": 0.0,
		# the second six (keyed by the hero)
		"trick_all": 0, "focus_add": 0, "charge_coin": 0, "rico_add": 0, "coin_x": 0.0, "shrap_add": 0, "pin_add": 0.0, "ring_add": 0, "puddle_add": 0.0,
		"coat_add": 0.0, "pool_add": 0.0, "charged_wisps": 0, "ghost_add": 0.0, "wisp_add": 0, "claw_add": 0, "haze_add": 0.0, "sun_r_add": 0.0, "sure_every": 0,
		"bomblets": 0, "slug_freeze": 0.0, "refract_deep": 0,   # (wave 1)
		"chain_dmg": 0.0, "chain_stun": 0.0, "mote_dmg": 0.0, "mote_rate": 0.0, "aura_add": 0.0}   # (wave 1, builder B)
	if not STEPS.has(cls):
		return out
	for i in count(lv):
		if i == LEVELS.size() - 1 and not with_cap:
			continue
		var row: Dictionary = Dictionary(CAPSTONE.get(element, {})).get(cls, PEAK) if i == LEVELS.size() - 1 else _rows(cls, element)[i]
		var fx: Dictionary = row.get("fx", {})
		for k in fx:
			if k == "range_x" or k == "splash_x" or k == "stream_wide":
				out[k] = float(out[k]) * float(fx[k])
			elif out[k] is int:
				out[k] = int(fx[k])
			else:
				out[k] = float(out[k]) + float(fx[k])
	return out

# ------------------------------------------------------------------ NEW CHIPS (2026-12-02 sweep; REVIEW-unlocks.md)
# A row of the Weapons page's ladder that a hero's weapon has just reached (Lv.10, 15, 20, 30, and his Specialty
# at Legendary) wears the gold NEW chip on that page, and the Weapon tile of the Heroes page wears one, until the
# page is opened. Save "new_seen" (Unlocks.news), category "wstep", keys "<hero>:<level>" and "<hero>:sp"; the
# first look takes what every hero has reached then as seen, so an old save gets no flood of chips.
const NEW_CAT := "wstep"

# the levels of the ladder's rows: the weapon's own chips (Chips.SLOT_LEVELS) and its Fast recharge (Heroes.CD_WEAPON_LV)
static func row_levels() -> Array:
	var out: Array = Array(Chips.SLOT_LEVELS).duplicate()
	if not out.has(Heroes.CD_WEAPON_LV):
		out.append(Heroes.CD_WEAPON_LV)
	out.sort()
	return out

# the key of a ladder row (lv 0 = his Specialty)
static func new_key(hid: String, lv: int) -> String:
	return "%s:%s" % [hid, "sp" if lv <= 0 else str(lv)]

# every row reached by the weapon of every hero he has
static func reached(save: Dictionary) -> Array:
	var out: Array = []
	var a := Arsenal.read(save)
	for hid in Heroes.read(save).owned:
		var h := String(hid)
		if not a.has(h):
			continue
		var lv := Arsenal.level(a, h, Arsenal.equipped(a, h))
		for at in row_levels():
			if lv >= int(at):
				out.append(new_key(h, int(at)))
		if not Arsenal.special(h).is_empty() and Arsenal.special_earned(save, h):
			out.append(new_key(h, 0))
	return out

# the reached rows that are NEW (not opened yet); none in dev mode. The first ask writes the list of what is
# reached now into `save` (Unlocks.news): the caller keeps it.
static func news(save: Dictionary) -> Array:
	if DevTools.on:
		return []
	_carry_seen(save)
	return Unlocks.news(save, NEW_CAT, reached(save))

# A save that had SEEN the old rows (shape II at Lv.10, shape III at Lv.20) has seen those shapes: their rows are now
# at Lv.6 and Lv.14 (ROW_MOVED), so they are taken as seen too. A weapon at Lv.6-9 or Lv.14-19 has a shape it never
# had: its row is new, and wears the NEW chip once.
static func _carry_seen(save: Dictionary) -> void:
	if not moved():
		return
	var all = save.get("new_seen", {})
	if not (all is Dictionary) or not (all.get(NEW_CAT, null) is Array):
		return
	var seen: Array = all[NEW_CAT]
	for k in seen.duplicate():
		var parts := String(k).split(":")
		if parts.size() == 2 and ROW_MOVED.has(int(parts[1])):
			var to := "%s:%d" % [parts[0], int(ROW_MOVED[int(parts[1])])]
			if not seen.has(to):
				seen.append(to)

# ------------------------------------------------------------------ AN OLD SAVE'S HAND-FILLED SLOTS (review of c1_weapon)
# A weapon nobody touched wears its newest shape by itself (Chips.defaults). But a player who once put ANY chip into
# a slot by hand (a bought chip into the round socket at Lv.10 is the usual case) has a written row, and that row
# holds "shape2": at Lv.14-19 he would keep the second shape until he found FIT on the Lv.14 step. He never chose
# shape II over shape III (III did not exist for him below Lv.20), so ONCE, when the shapes have moved, a written row
# of a weapon at Lv.14-19 has its "shape2" turned into "shape3". Nothing else in the row changes; a weapon at Lv.20
# or more is left alone (there he did have the choice); after this one time his choice is his again.
# Called by SaveIO._migrate on every read; does nothing until chips.gd says 6 and 14 (moved()), then once ("c1w_fit").
const FIT_FLAG := "c1w_fit"
const FIT_OLD_TOP := 20   # the level shape III was earned at before the move: from here he had the choice already

static func settle_fit(save: Dictionary) -> int:
	if save.is_empty() or not moved() or save.has(FIT_FLAG):
		return 0
	var ch = save.get("chips", null)
	if not (ch is Dictionary) or not (ch.get("fit", null) is Dictionary) or Dictionary(ch["fit"]).is_empty():
		return 0   # (no written row: nothing to settle; the mark is set when the save is next written, mark_fit)
	save[FIT_FLAG] = 1
	var fit: Dictionary = ch["fit"]
	var a := Arsenal.read(save)
	var n := 0
	for k in fit:
		var parts := String(k).split(":")
		if parts.size() != 2 or not a.has(parts[0]) or not (fit[k] is Array):
			continue
		var lv := Arsenal.level(a, parts[0], parts[1])
		if lv < int(SHAPE_LEVELS[1]) or lv >= FIT_OLD_TOP:
			continue
		var row: Array = fit[k]
		for i in row.size():
			if String(row[i]) == "shape2":
				row[i] = "shape3"
				n += 1
	return n

# the one-time mark on a save that is being WRITTEN (SaveIO.write): whatever rows he makes from now on are his choice.
# (A save with written rows was settled and marked when it was read; one without rows has nothing to settle and is
# not changed by a mere read, so an unchanged save is still never written again.)
static func mark_fit(save: Dictionary) -> void:
	if moved() and not save.is_empty() and not save.has(FIT_FLAG):
		save[FIT_FLAG] = 1
